--5.1

SELECT 
Code AS CoueseCode ,
Title AS CourseName ,
CreditHours As DurationOfTheSessionEachWeek
FROM [academic].[Courses] 
ORDER BY CreditHours DESC , Title ASC 

--5.2

SELECT 
TOP 5 *
FROM [identity].[StudentProfiles]
order by newid() 


--5.3

SELECT 
Email
FROM [identity].[Users]
WHERE DATALENGTH([Email]) <> DATALENGTH(RTRIM(LTRIM([Email])))



-- 5.4
SELECT Email
FROM [identity].[Users]
WHERE Email COLLATE Latin1_General_100_CS_AS
      <> LOWER(Email) COLLATE Latin1_General_100_CS_AS;


-- 5.5
SELECT Email
FROM [identity].[Users]
WHERE
    Email NOT LIKE '%@%'
    OR Email LIKE '@%'
    OR Email NOT LIKE '%@%.%';

 -- 5.6

SELECT DISTINCT
    SUBSTRING(Email, CHARINDEX('@', Email) + 1) AS EmailProvider
FROM [identity].[Users]
WHERE Email IS NOT NULL
  AND Email LIKE '%@%'
ORDER BY EmailProvider ASC;


--5.7

SELECT
    *
FROM [identity].[Users]
order by 
    case 
    when LastLoginAtUtc is null then 1 
    else 0 
    end asc ,
    LastLoginAtUtc DESC;



--5.8

SELECT 
[PaidAtUtc]
FROM [finance].[Payments]
WHERE [PaidAtUtc] >= '2026-10-01'
  AND [PaidAtUtc] < '2026-11-01'
ORDER BY [PaidAtUtc] ASC;



--5.9
SELECT 
[Id],
[InvoiceId],
[PaidAtUtc]  AT TIME ZONE 'UTC'
                AT TIME ZONE 'Egypt Standard Time' AS CairoPaymentDate
FROM [finance].[Payments]
WHERE DATEPART(HOUR,
    PaidAtUtc AT TIME ZONE 'UTC'
                AT TIME ZONE 'Egypt Standard Time'
                ) BETWEEN 0 AND 4;


-- 5.10
SET DATEFIRST 7;

SELECT *
FROM [attendance].[AttendanceSessions]
WHERE DATEPART(WEEKDAY, SessionDate) = 6;


-- 5.11
SELECT *
FROM [identity].[Users]
WHERE PhoneNumber LIKE '010%'
   OR PhoneNumber LIKE '011%'
   OR PhoneNumber LIKE '012%'
   OR PhoneNumber LIKE '015%';




--5.12

SELECT
    PhoneNumber,
    CONCAT(
        LEFT(PhoneNumber, 3),
        REPLICATE('*', LEN(PhoneNumber) - 5),
        RIGHT(PhoneNumber, 2)
    ) AS MaskedPhoneNumber
FROM [identity].[Users];


--5.13

SELECT
    InvoiceNumber,
    TRY_CAST(
        RIGHT(
            InvoiceNumber,
            CHARINDEX('-', REVERSE(InvoiceNumber)) - 1
        ) AS BIGINT
    ) AS InvoiceSerialNumber
FROM [finance].[Invoices];


--5.14

SELECT
    Title,
    CASE
        WHEN [EstimatedMinutes] IS NULL THEN 'Not set'
        ELSE CONCAT(
            [EstimatedMinutes] / 60,
            ' h ',
            [EstimatedMinutes] % 60,
            ' min'
        )
    END AS FormattedDuration
FROM [content].[Lessons];


--5.15

SELECT *
FROM [communication].[Announcements]
WHERE Title LIKE '%[%]%'
   OR Body LIKE '%[%]%';


--5.16

SELECT TOP 5 WITH TIES
    *
FROM [finance].[Invoices]
ORDER BY TotalAmount DESC;


--5.17

SELECT TOP 10 PERCENT
    *
FROM [finance].[Payments]
ORDER BY Amount DESC;


--5.18

SELECT *
FROM [delivery].[Sections]
WHERE Location  <> 'A'
   OR Location IS NULL;


--5.19

SELECT
    Id,
    TotalAmount,
    PaidAmount,
    TotalAmount - PaidAmount AS RemainingAmount,

    CASE
        WHEN PaidAmount > 0 THEN 'Partially Paid'
        ELSE 'Not Paid'
    END AS PaymentStatus,

    CASE
        WHEN [DueAtUtc] < CAST(GETDATE() AS DATE)
            THEN 'Overdue'
        ELSE 'Not Overdue'
    END AS DueStatus,

    CAST(
        PaidAmount * 100.0 / NULLIF(TotalAmount, 0)
        AS DECIMAL(10, 1)
    ) AS PaidPercentage

FROM [finance].[Invoices]
WHERE TotalAmount - PaidAmount > 0
ORDER BY RemainingAmount DESC;


--5.20

SELECT *
FROM [identity].[Users]
ORDER BY CreatedAtUtc DESC, Id DESC
OFFSET 40 ROWS
FETCH NEXT 20 ROWS ONLY;

--5.21

DECLARE @LastSeenID BIGINT = 1000;

SELECT TOP 50
    *
FROM [operations].[AuditLogs]
WHERE Id > @LastSeenID
ORDER BY Id ASC;


--5.22

SELECT TOP 10
    *
FROM [finance].[Payments]
ORDER BY PaidAtUtc DESC;


--5.23

WITH CleanLessons AS
(
    SELECT
        Id,
        UPPER(TRIM(Title)) AS LessonTitle,
        l.EstimatedMinutes,

        ROW_NUMBER() OVER (
            PARTITION BY UPPER(TRIM(Title))
            ORDER BY PublishedAtUtc DESC, Id DESC
        ) AS rn

    FROM [content].[Lessons] AS l
    WHERE l.SortOrder = 1
),
LongTitles AS
(
    SELECT
        LessonTitle,
        LEN(LessonTitle) AS TitleLength,

        CASE
            WHEN EstimatedMinutes IS NULL THEN 'Not set'
            WHEN EstimatedMinutes <= 15 THEN 'Quick'
            WHEN EstimatedMinutes <= 45 THEN 'Standard'
            ELSE 'Long'
        END AS DurationCategory

    FROM CleanLessons
    WHERE rn = 1
      AND LEN(LessonTitle) > 40
)

SELECT TOP 10
    LessonTitle,
    TitleLength,
    DurationCategory
FROM LongTitles
ORDER BY TitleLength DESC, LessonTitle ASC;


--5.24

SELECT TOP 12
    CONVERT(CHAR(7), [DueAtUtc], 126) AS DueMonth,
    [CurrencyCode],

    CASE
        WHEN PaidAmount > 0 THEN 'Partially Paid'
        ELSE 'Not Paid'
    END AS PaymentStatus

FROM [finance].[Invoices]

WHERE [DueAtUtc] < CAST(GETDATE() AS DATE)
  AND TotalAmount - PaidAmount > 0

GROUP BY
    CONVERT(CHAR(7), [DueAtUtc], 126),
    [CurrencyCode],
    CASE
        WHEN PaidAmount > 0 THEN 'Partially Paid'
        ELSE 'Not Paid'
    END

ORDER BY
    DueMonth DESC,
    [CurrencyCode] ASC,
    PaymentStatus ASC;
