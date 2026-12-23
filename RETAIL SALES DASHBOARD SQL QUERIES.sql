-- ============================================================
-- RETAILMART SALES & BUSINESS PERFORMANCE ANALYTICS (MySQL)
-- ============================================================
-- Schema Tables: Customers, Products, Sales
-- ============================================================


-- ============================================================
-- SECTION 1: OVERALL BUSINESS KPIs & TRANSACTION DETAILS
-- ============================================================

-- Q1: What are the overall sales KPIs (Total Orders, Units Sold, Revenue, AOV, Min/Max Transaction)?
SELECT
    COUNT(DISTINCT S.Sale_ID) AS Total_Orders,
    SUM(S.Quantity) AS Total_Units_Sold,
    SUM(S.Quantity * P.Price) AS Total_Revenue,
    ROUND(
        SUM(S.Quantity * P.Price) / COUNT(DISTINCT S.Sale_ID),
        2
    ) AS Average_Order_Value,
    MAX(S.Quantity * P.Price) AS Highest_Transaction_Revenue,
    MIN(S.Quantity * P.Price) AS Lowest_Transaction_Revenue
FROM Sales S
JOIN Products P
    ON S.Product_ID = P.Product_ID;


-- Q2: What is the detailed line-item revenue for every customer purchase?
SELECT
    C.Customer_Name,
    P.Product_Name,
    S.Quantity,
    P.Price,
    (S.Quantity * P.Price) AS Revenue
FROM Sales S
JOIN Customers C
    ON S.Customer_ID = C.Customer_ID
JOIN Products P
    ON S.Product_ID = P.Product_ID
ORDER BY C.Customer_Name;


-- Q3: Data Integrity Check - Verify all sales match a valid customer record.
SELECT
    S.Sale_ID,
    S.Customer_ID AS Sales_Customer_ID,
    C.Customer_ID AS Master_Customer_ID,
    C.Customer_Name
FROM Sales S
JOIN Customers C
    ON S.Customer_ID = C.Customer_ID
ORDER BY S.Sale_ID;


-- ============================================================
-- SECTION 2: PRODUCT & CATEGORY PERFORMANCE
-- ============================================================

-- Q4: How much revenue does each category generate, what is its % share, and how does it rank?
WITH CategoryRevenue AS (
    SELECT
        P.Category,
        SUM(S.Quantity * P.Price) AS Total_Revenue
    FROM Sales S
    JOIN Products P
        ON S.Product_ID = P.Product_ID
    GROUP BY P.Category
)
SELECT
    Category,
    Total_Revenue,
    ROUND(
        (Total_Revenue / SUM(Total_Revenue) OVER ()) * 100,
        2
    ) AS Revenue_Contribution_Percentage,
    DENSE_RANK() OVER (
        ORDER BY Total_Revenue DESC
    ) AS Category_Rank
FROM CategoryRevenue
ORDER BY Total_Revenue DESC;


-- Q5: Which are the Top 3 products by total revenue and their % contribution?
WITH ProductRevenue AS (
    SELECT
        P.Product_Name,
        SUM(S.Quantity * P.Price) AS Total_Revenue
    FROM Sales S
    JOIN Products P
        ON S.Product_ID = P.Product_ID
    GROUP BY
        P.Product_ID,
        P.Product_Name
),
RankedProducts AS (
    SELECT
        Product_Name,
        Total_Revenue,
        ROUND(
            (Total_Revenue / SUM(Total_Revenue) OVER ()) * 100,
            2
        ) AS Revenue_Contribution_Percentage,
        DENSE_RANK() OVER (
            ORDER BY Total_Revenue DESC
        ) AS Product_Rank
    FROM ProductRevenue
)
SELECT
    Product_Name,
    Total_Revenue,
    Revenue_Contribution_Percentage,
    Product_Rank
FROM RankedProducts
WHERE Product_Rank <= 3
ORDER BY Product_Rank;


-- Q6: Which products generate above-average revenue compared to all products?
SELECT
    Product_Name,
    Total_Revenue
FROM (
    SELECT
        P.Product_Name,
        SUM(S.Quantity * P.Price) AS Total_Revenue
    FROM Sales S
    JOIN Products P
        ON S.Product_ID = P.Product_ID
    GROUP BY P.Product_Name
) AS ProductData
WHERE Total_Revenue > (
    SELECT AVG(Total_Revenue)
    FROM (
        SELECT
            SUM(S.Quantity * P.Price) AS Total_Revenue
        FROM Sales S
        JOIN Products P
            ON S.Product_ID = P.Product_ID
        GROUP BY P.Product_Name
    ) AS AverageData
)
ORDER BY Total_Revenue DESC;


-- Q7: Which products outperform the average product revenue within their own category?
SELECT
    P1.Product_Name,
    P1.Category,
    SUM(S1.Quantity * P1.Price) AS Total_Revenue
FROM Sales S1
JOIN Products P1
    ON S1.Product_ID = P1.Product_ID
GROUP BY
    P1.Product_ID,
    P1.Product_Name,
    P1.Category
HAVING SUM(S1.Quantity * P1.Price) > (
    SELECT AVG(CategoryRevenue.Product_Revenue)
    FROM (
        SELECT
            P2.Product_ID,
            P2.Category,
            SUM(S2.Quantity * P2.Price) AS Product_Revenue
        FROM Sales S2
        JOIN Products P2
            ON S2.Product_ID = P2.Product_ID
        GROUP BY
            P2.Product_ID,
            P2.Category
    ) AS CategoryRevenue
    WHERE CategoryRevenue.Category = P1.Category
)
ORDER BY Total_Revenue DESC;


-- Q8: How are products categorized into High, Medium, and Low revenue tiers?
SELECT
    P.Product_Name,
    SUM(S.Quantity * P.Price) AS Total_Revenue,
    CASE
        WHEN SUM(S.Quantity * P.Price) >= 30000 THEN 'High'
        WHEN SUM(S.Quantity * P.Price) >= 5000 THEN 'Medium'
        ELSE 'Low'
    END AS Revenue_Category
FROM Sales S
JOIN Products P
    ON S.Product_ID = P.Product_ID
GROUP BY
    P.Product_ID,
    P.Product_Name
ORDER BY Total_Revenue DESC;


-- ============================================================
-- SECTION 3: CUSTOMER SEGMENTATION & VALUE ANALYSIS
-- ============================================================

-- Q9: How many orders and how much total revenue does each customer generate?
SELECT
    C.Customer_ID,
    C.Customer_Name,
    COUNT(DISTINCT S.Sale_ID) AS Total_Orders,
    SUM(S.Quantity * P.Price) AS Total_Spending
FROM Customers C
JOIN Sales S
    ON C.Customer_ID = S.Customer_ID
JOIN Products P
    ON S.Product_ID = P.Product_ID
GROUP BY
    C.Customer_ID,
    C.Customer_Name
ORDER BY Total_Spending DESC;


-- Q10: Which customers spend more than the average customer revenue?
SELECT
    C.Customer_Name,
    SUM(S.Quantity * P.Price) AS Total_Revenue
FROM Customers C
JOIN Sales S
    ON C.Customer_ID = S.Customer_ID
JOIN Products P
    ON S.Product_ID = P.Product_ID
GROUP BY
    C.Customer_ID,
    C.Customer_Name
HAVING SUM(S.Quantity * P.Price) > (
    SELECT AVG(Customer_Revenue)
    FROM (
        SELECT
            SUM(S2.Quantity * P2.Price) AS Customer_Revenue
        FROM Sales S2
        JOIN Products P2
            ON S2.Product_ID = P2.Product_ID
        GROUP BY S2.Customer_ID
    ) AS AverageCustomerRevenue
)
ORDER BY Total_Revenue DESC;


-- Q11: How are customers segmented into High, Medium, and Low Value tiers?
SELECT
    C.Customer_Name,
    SUM(S.Quantity * P.Price) AS Total_Spending,
    CASE
        WHEN SUM(S.Quantity * P.Price) >= 70000 THEN 'High Value'
        WHEN SUM(S.Quantity * P.Price) >= 50000 THEN 'Medium Value'
        ELSE 'Low Value'
    END AS Customer_Segment
FROM Customers C
JOIN Sales S
    ON C.Customer_ID = S.Customer_ID
JOIN Products P
    ON S.Product_ID = P.Product_ID
GROUP BY
    C.Customer_ID,
    C.Customer_Name
ORDER BY Total_Spending DESC;


-- Q12: How do customers rank by total spending along with their order count and segment?
WITH CustomerRevenue AS (
    SELECT
        C.Customer_ID,
        C.Customer_Name,
        COUNT(DISTINCT S.Sale_ID) AS Total_Orders,
        SUM(S.Quantity * P.Price) AS Total_Spending,
        CASE
            WHEN SUM(S.Quantity * P.Price) >= 70000 THEN 'High Value'
            WHEN SUM(S.Quantity * P.Price) >= 50000 THEN 'Medium Value'
            ELSE 'Low Value'
        END AS Customer_Segment
    FROM Customers C
    JOIN Sales S
        ON C.Customer_ID = S.Customer_ID
    JOIN Products P
        ON S.Product_ID = P.Product_ID
    GROUP BY
        C.Customer_ID,
        C.Customer_Name
)
SELECT
    Customer_Name,
    Total_Orders,
    Total_Spending,
    Customer_Segment,
    DENSE_RANK() OVER (
        ORDER BY Total_Spending DESC
    ) AS Customer_Rank
FROM CustomerRevenue
ORDER BY Customer_Rank;


-- ============================================================
-- SECTION 4: REGIONAL (CITY-LEVEL) PERFORMANCE
-- ============================================================

-- Q13: How do cities rank by orders, total revenue, and revenue contribution percentage?
WITH CityRevenue AS (
    SELECT
        C.City,
        COUNT(DISTINCT S.Sale_ID) AS Total_Orders,
        SUM(S.Quantity * P.Price) AS Total_Revenue
    FROM Customers C
    JOIN Sales S
        ON C.Customer_ID = S.Customer_ID
    JOIN Products P
        ON S.Product_ID = P.Product_ID
    GROUP BY C.City
)
SELECT
    City,
    Total_Orders,
    Total_Revenue,
    ROUND(
        (Total_Revenue / SUM(Total_Revenue) OVER ()) * 100,
        2
    ) AS Revenue_Contribution_Percentage,
    DENSE_RANK() OVER (
        ORDER BY Total_Revenue DESC
    ) AS City_Rank
FROM CityRevenue
ORDER BY City_Rank;


-- ============================================================
-- SECTION 5: TIME-SERIES & WINDOW FUNCTION ANALYSIS
-- ============================================================

-- Q14: Extract Year, Month, and Quarter from every sale date for time-based analysis.
SELECT
    Sale_ID,
    Sale_Date,
    YEAR(Sale_Date) AS Sales_Year,
    MONTH(Sale_Date) AS Sales_Month,
    QUARTER(Sale_Date) AS Sales_Quarter
FROM Sales
ORDER BY Sale_Date;


-- Q15: What is the monthly trend of total orders and units sold?
SELECT
    DATE_FORMAT(Sale_Date, '%M %Y') AS Sales_Month,
    COUNT(DISTINCT Sale_ID) AS Total_Orders,
    SUM(Quantity) AS Units_Sold
FROM Sales
GROUP BY
    DATE_FORMAT(Sale_Date, '%Y-%m'),
    DATE_FORMAT(Sale_Date, '%M %Y')
ORDER BY DATE_FORMAT(Sale_Date, '%Y-%m');


-- Q16: Which days of the week generate the most orders and revenue?
SELECT
    DAYNAME(S.Sale_Date) AS Sales_Day,
    COUNT(DISTINCT S.Sale_ID) AS Total_Orders,
    SUM(S.Quantity * P.Price) AS Total_Revenue
FROM Sales S
JOIN Products P
    ON S.Product_ID = P.Product_ID
GROUP BY
    DAYOFWEEK(S.Sale_Date),
    DAYNAME(S.Sale_Date)
ORDER BY DAYOFWEEK(S.Sale_Date);


-- Q17: What is the cumulative (running total) revenue over time?
SELECT
    S.Sale_Date,
    S.Sale_ID,
    (S.Quantity * P.Price) AS Daily_Revenue,
    SUM(S.Quantity * P.Price) OVER (
        ORDER BY S.Sale_Date, S.Sale_ID
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS Running_Total_Revenue
FROM Sales S
JOIN Products P
    ON S.Product_ID = P.Product_ID
ORDER BY
    S.Sale_Date,
    S.Sale_ID;


-- Q18: How does each transaction's revenue compare to the previous transaction (LAG)?
SELECT
    S.Sale_ID,
    S.Sale_Date,
    (S.Quantity * P.Price) AS Current_Revenue,
    LAG(S.Quantity * P.Price, 1, 0) OVER (
        ORDER BY S.Sale_Date, S.Sale_ID
    ) AS Previous_Revenue
FROM Sales S
JOIN Products P
    ON S.Product_ID = P.Product_ID
ORDER BY
    S.Sale_Date,
    S.Sale_ID;


-- Q19: How does each transaction's revenue compare to the next transaction (LEAD)?
SELECT
    S.Sale_ID,
    S.Sale_Date,
    (S.Quantity * P.Price) AS Current_Revenue,
    LEAD(S.Quantity * P.Price, 1, 0) OVER (
        ORDER BY S.Sale_Date, S.Sale_ID
    ) AS Next_Revenue
FROM Sales S
JOIN Products P
    ON S.Product_ID = P.Product_ID
ORDER BY
    S.Sale_Date,
    S.Sale_ID;
