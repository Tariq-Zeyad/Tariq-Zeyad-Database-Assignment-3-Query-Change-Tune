

INSERT INTO [academic].[Departments]
([Name],
[Code])
VALUES
(
'Data Science & Artificial Intelligence',
'DSAI'
)
INSERT INTO [academic].[Courses]
([DepartmentId],
[Code],
[Title],
[CreditHours],
[PassingScore]
)
VALUES(
'18',
'DSAI-101',
'Introduction to Data Analysis',
'3',
'60'
);

--2.3
INSERT INTO [delivery].[AcademicTerms]
([AcademicYear],
[TermCode],
[Name],
[StartDate],
[EndDate],
[RegistrationStartDate],
[RegistrationEndDate]
)
VALUES(
'2027',
'Summer',
'Summer 2027',
'2027-06-15',
'2027-08-31',
'2027-05-01',
'2027-08-30'

)

--2.4
INSERT INTO [communication].[Announcements]
(
    [Title],
    [Body],
    [PublishedAtUtc],
    [ExpiresAtUtc],
    [CreatedByUserId]
)
VALUES
(
    'Summer 2027 Registration Opens',
    'Registration for Summer 2027 opens on May 1, 2027. All users are invited to register.',
    '2027-05-01T00:00:00',
    '2027-06-10T23:59:59',
    1
);
--2.5
INSERT INTO [identity].[Roles]
(
[Code],
[Name],
[Description]
)
VALUES(
'DSAI-101',
'Teaching Assistants',
' Assistants Teaching of Data Analysis'
)