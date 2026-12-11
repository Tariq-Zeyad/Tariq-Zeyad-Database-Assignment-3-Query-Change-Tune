
--3.1

CREATE SEQUENCE finance.InvoiceNumberSequence
AS BIGINT
START WITH 1
INCREMENT BY 1
NO CYCLE;

SELECT
    'LAB-INV-' +
    CAST(YEAR(GETDATE()) AS VARCHAR(4)) +
    '-' +
    RIGHT(
        '000000' +
        CAST(NEXT VALUE FOR Finance.InvoiceNumberSequence AS VARCHAR(20)),
        6
    ) AS InvoiceNumber;

--3.2
    INSERT INTO [finance].[Invoices]
(
    [StudentId],
    [TermId],
    [InvoiceNumber],
    [TotalAmount],
    [DueAtUtc],
    [PaidAmount]
)
VALUES
(
    1,
    1,
    'LAB-INV-' +
    CAST(YEAR(GETDATE()) AS VARCHAR(4)) +
    '-' +
    RIGHT(
        '000000' +
        CAST(NEXT VALUE FOR Finance.InvoiceNumberSequence AS VARCHAR(20)),
        6
    ),
    4500,
    DATEADD(DAY, 30, GETUTCDATE()),
    0
);
SELECT TOP 5
    StudentId,
    TermId,
    InvoiceNumber,
    TotalAmount,
    DueAtUtc,
    PaidAmount
FROM [finance].[Invoices]
ORDER BY InvoiceNumber DESC;

SELECT
    StudentId,
    TermId,
    InvoiceNumber,
    TotalAmount,
    DueAtUtc,
    PaidAmount
FROM [finance].[Invoices]
WHERE InvoiceNumber = 'LAB-INV-2026-000004';



BEGIN TRANSACTION;

SELECT NEXT VALUE FOR Finance.InvoiceNumberSequence
AS CancelledInvoiceNumber;

ROLLBACK TRANSACTION;

SELECT NEXT VALUE FOR Finance.InvoiceNumberSequence
AS NextInvoiceNumber;

--In the last step, I started a transaction and generated invoice number 6
--Then, I used ROLLBACK to cancel the transaction.
--After that  I requested another number, and SQL Server gave me 7 instead of 6
--This means that even if we cancel a transaction
--the SEQUENCE number is not returned It keeps increasing, 
--so some numbers may be skipped.