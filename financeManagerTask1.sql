-- 1.1

SELECT 
fi.InvoiceNumber ,
fi.TotalAmount , 
fi.PaidAmount,
fi.TotalAmount - fi.PaidAmount AS RemainingAmount ,
DATEDIFF(MONTH, fi.IssuedAtUtc, fi.DueAtUtc) AS RemainingDate
FROM [finance].[Invoices] AS fi

 -- 1.2 


SELECT
    fi.TotalAmount,
    fi.PaidAmount,
    fi.TotalAmount - fi.PaidAmount AS RemainingAmount ,
    DATEDIFF(MONTH, fi.DueAtUtc, GETUTCDATE()) AS RemainingDate,

    CASE
        WHEN DATEDIFF(MONTH, fi.DueAtUtc, GETUTCDATE()) > 2
             OR (fi.TotalAmount - fi.PaidAmount) > 10000
        THEN 'Urgent'

        WHEN DATEDIFF(MONTH, fi.DueAtUtc, GETUTCDATE()) > 1
             AND DATEDIFF(MONTH, fi.DueAtUtc, GETUTCDATE()) <= 2
        THEN 'Medium'

        ELSE 'Low'
    END AS Priority

FROM [finance].[Invoices] AS fi

WHERE fi.DueAtUtc is NOT NULL 




-- 1.3 




SELECT
    fi.TotalAmount,
    fi.PaidAmount,
    (fi.TotalAmount - fi.PaidAmount) AS RemainingAmount,

    DATEDIFF(MONTH, fi.DueAtUtc, GETUTCDATE()) AS RemainingDate,

    CASE
        WHEN DATEDIFF(MONTH, fi.DueAtUtc, GETUTCDATE()) > 2
             OR (fi.TotalAmount - fi.PaidAmount) > 10000
        THEN 'Urgent'

        WHEN DATEDIFF(MONTH, fi.DueAtUtc, GETUTCDATE()) > 1
             AND DATEDIFF(MONTH, fi.DueAtUtc, GETUTCDATE()) <= 2
        THEN 'Medium'

        ELSE 'Low'
    END AS Priority

FROM [finance].[Invoices] AS fi
WHERE fi.DueAtUtc is NOT NULL

ORDER BY
    CASE
        WHEN DATEDIFF(MONTH, fi.DueAtUtc, GETUTCDATE()) > 2
             OR (fi.TotalAmount - fi.PaidAmount) > 10000
        THEN 1

        WHEN DATEDIFF(MONTH, fi.DueAtUtc, GETUTCDATE()) > 1
             AND DATEDIFF(MONTH, fi.DueAtUtc, GETUTCDATE()) <= 2
        THEN 2

        ELSE 3
    END ASC,

    RemainingAmount DESC;
