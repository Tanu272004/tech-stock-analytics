CREATE DATABASE IF NOT EXISTS finance_db;
USE finance_db;

-- Microsoft Stock Data
CREATE TABLE msft_stock (
    Date DATE NOT NULL,
    Open DECIMAL(10,2),
    High DECIMAL(10,2),
    Low DECIMAL(10,2),
    Close DECIMAL(10,2),
	Volume BIGINT,
    PRIMARY KEY (Date)
);

-- Apple Stock Data
CREATE TABLE aapl_stock (
    Date DATE NOT NULL,
    Open DECIMAL(10,2),
    High DECIMAL(10,2),
    Low DECIMAL(10,2),
    Close DECIMAL(10,2),
    Volume BIGINT,
    PRIMARY KEY (Date)
);




-- Google Stock Data
CREATE TABLE goog_stock (
    Date DATE NOT NULL,
    Open DECIMAL(10,2),
    High DECIMAL(10,2),
    Low DECIMAL(10,2),
    Close DECIMAL(10,2),
    Volume BIGINT,
    PRIMARY KEY (Date)
);
-- Last 5 years ka average closing price for each stock
select Round(Avg(Close),2) as Avg_Closing_Price
from msft_stock
Where Date >= date_sub(curdate(),interval 5 year)

union All

select Round(Avg(Close),2) as Avg_Closing_Price
from aapl_stock
Where Date >= date_sub(curdate(),interval 5 year)

Union All
select Round(Avg(Close),2) as Avg_Closing_Price
from goog_stock
Where Date >= date_sub(curdate(),interval 5 year);


-- Highest stock price (all-time high) for each stock
SELECT 'MSFT' AS Stock, ROUND(MAX(High),2) AS Highest_Price 
FROM msft_stock

UNION ALL

SELECT 'AAPL' AS Stock, ROUND(MAX(High),2) AS Highest_Price 
FROM aapl_stock

UNION ALL

SELECT 'GOOG' AS Stock, ROUND(MAX(High),2) AS Highest_Price 
FROM goog_stock;


-- Top 10 trading volume days for Apple
Select  Date , Volume as trading_Volume
from aapl_stock
group by Date
Order by trading_Volume DESC
Limit 10;


-- Yearly average closing price of Microsoft
SELECT YEAR(Date) AS Year, 
       ROUND(AVG(Close), 2) AS Yearly_Average_Closing_Price
FROM msft_stock
GROUP BY YEAR(Date)
ORDER BY Year DESC;

-- Best performing year (highest YoY % increase) for Google
WITH yearly AS (
    SELECT YEAR(Date) AS Year, AVG(Close) AS Avg_Close
    FROM goog_stock
    GROUP BY YEAR(Date)
)
SELECT t1.Year, 
       ROUND(((t1.Avg_Close - t0.Avg_Close) / t0.Avg_Close) * 100, 2) AS YoY_Growth_Percent
FROM yearly t1
JOIN yearly t0 ON t1.Year = t0.Year + 1
ORDER BY YoY_Growth_Percent DESC
LIMIT 1;

-- SELECT Date,
--        ROUND(AVG(Close) OVER (ORDER BY Date ROWS BETWEEN 6 PRECEDING AND CURRENT ROW), 2) AS Moving_Avg
-- FROM msft_stock
-- ORDER BY Date;

-- 7 day Moving_Average for Microsoft; 
Select Date,
Round(Avg(Close) Over (Order by Date Rows Between 6 Preceding And Current Row ),2) as Moving_Avg
from msft_stock
Order by Date;



-- Compare average monthly returns of all three stocks
Select 'Microsoft' , Year(Date), Month(Date) , 
Round(Avg(Close),2) as Monthly_Return
from msft_stock
Group by Year(Date), Month(Date)

Union All

Select 'Google' , Year(Date), Month(Date) , 
Round(Avg(Close),2) as Monthly_Return
from goog_stock
Group by Year(Date), Month(Date)

Union All

Select 'Apple' , Year(Date), Month(Date) , 
Round(Avg(Close),2) as Monthly_Return
from aapl_stock
Group by Year(Date), Month(Date);

-- Find the most volatile stock (based on standard deviation of daily returns)
WITH returns AS (
    SELECT 'Microsoft' AS Stock,
           STDDEV_SAMP((Close - LAG(Close) OVER (ORDER BY Date)) / LAG(Close) OVER (ORDER BY Date)) AS Volatility
    FROM msft_stock
    UNION ALL
    SELECT 'Apple',
           STDDEV_SAMP((Close - LAG(Close) OVER (ORDER BY Date)) / LAG(Close) OVER (ORDER BY Date))
    FROM aapl_stock
    UNION ALL
    SELECT 'Google',
           STDDEV_SAMP((Close - LAG(Close) OVER (ORDER BY Date)) / LAG(Close) OVER (ORDER BY Date))
    FROM goog_stock
)
SELECT Stock, MAX(Volatility) AS Volatility
FROM returns
GROUP BY Stock
ORDER BY Volatility DESC
LIMIT 1;

-- Find the most volatile stock (based on standard deviation of daily returns)
WITH msft_returns AS (
    SELECT (Close - LAG(Close) OVER (ORDER BY Date)) / LAG(Close) OVER (ORDER BY Date) AS daily_return
    FROM msft_stock
),
aapl_returns AS (
    SELECT (Close - LAG(Close) OVER (ORDER BY Date)) / LAG(Close) OVER (ORDER BY Date) AS daily_return
    FROM aapl_stock
),
goog_returns AS (
    SELECT (Close - LAG(Close) OVER (ORDER BY Date)) / LAG(Close) OVER (ORDER BY Date) AS daily_return
    FROM goog_stock
),
volatility AS (
    SELECT 'Microsoft' AS Stock, STDDEV_SAMP(daily_return) AS Volatility FROM msft_returns
    UNION ALL
    SELECT 'Apple', STDDEV_SAMP(daily_return) FROM aapl_returns
    UNION ALL
    SELECT 'Google', STDDEV_SAMP(daily_return) FROM goog_returns
)
SELECT Stock, Volatility
FROM volatility
ORDER BY Volatility DESC
LIMIT 1;


-- Find correlation between Apple and Microsoft stock prices
SELECT 
    ROUND(
        (AVG(a.Close * m.Close) - AVG(a.Close) * AVG(m.Close)) /
        (STDDEV_POP(a.Close) * STDDEV_POP(m.Close))
    , 2) AS Correlation
FROM aapl_stock a
JOIN msft_stock m ON a.Date = m.Date;


-- Apple’s worst 10 daily drops (day-to-day % change)
SELECT Date,
       Close,
       LAG(Close) OVER (ORDER BY Date) AS Prev_Close,
       ROUND(((Close - LAG(Close) OVER (ORDER BY Date)) / LAG(Close) OVER (ORDER BY Date)) * 100, 2) AS Daily_Change
FROM aapl_stock
ORDER BY Daily_Change ASC
LIMIT 10;
-- Worst Apple drops per year
WITH daily_changes AS (
    SELECT 
        Date,
        Close,
        ROUND(((Close - LAG(Close) OVER (ORDER BY Date)) / LAG(Close) OVER (ORDER BY Date)) * 100, 2) AS Daily_Change,
        EXTRACT(YEAR FROM Date) AS Year
    FROM aapl_stock
)
SELECT Year, Date, Close, Daily_Change
FROM (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY Year ORDER BY Daily_Change ASC) AS rn
    FROM daily_changes
) t
WHERE rn <= 3  -- top 3 worst drops per year
ORDER BY Year, Daily_Change ASC;
