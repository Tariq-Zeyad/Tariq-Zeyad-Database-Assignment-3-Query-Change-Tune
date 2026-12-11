
INSERT INTO [delivery].[Sections]
(
    CourseId,
    TermId,
    SectionCode,
    Capacity,
    Location,
    CreatedAtUtc,
    DeliveryMode,
    Status
)
SELECT
    CourseId,
    13,
    SectionCode,
    Capacity,
    Location,
    SYSUTCDATETIME(),
    DeliveryMode,
    Status
FROM [delivery].[Sections]
WHERE TermId  = 12;

SELECT *
FROM [delivery].[Sections]
WHERE TermId  = 13;
