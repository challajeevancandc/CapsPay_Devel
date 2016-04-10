CREATE TABLE Tc_Timecard_Type
(Timecard_Type_Id TINYINT IDENTITY PRIMARY KEY,
 Timecard_Type VARCHAR(5) NOT NULL,
 Is_Deleted BIT,
 Created_By INT,
 Updated_By INT,
 Created_On DATETIME,
 Updated_On DATETIME)


INSERT INTO Tc_Timecard_Type
SELECT DISTINCT
     a.Timecard_Type , -- Timecard_Type - varchar(15)
           0 , -- Is_Deleted - bit
           214 , -- Created_By - int
           214 , -- Updated_By - int
           GETDATE() , -- Created_On - datetime
           GETDATE()  -- Updated_On - datetime
FROM (
SELECT DISTINCT Timecard_Type FROM dbo.tc_timecard_header WHERE Timecard_Type IS NOT NULL AND Timecard_Type <> ''
UNION
SELECT DISTINCT Timecard_Type FROM dbo.hg_schedule WHERE Timecard_Type IS NOT NULL AND Timecard_Type <> '') AS a

ALTER TABLE dbo.tc_timecard_header ADD Timecard_Type_Id TINYINT
GO
ALTER TABLE dbo.tc_timecard_header ADD Prev_Timecard_Type_Id TINYINT
GO
ALTER TABLE dbo.hg_schedule ADD Timecard_Type_Id TINYINT
GO

UPDATE dbo.tc_timecard_header
SET timecard_type_id = tp.Timecard_Type_Id
FROM dbo.tc_timecard_header t JOIN tc_timecard_type tp ON tp.Timecard_Type = t.timecard_type
GO

UPDATE dbo.tc_timecard_header
SET Prev_Timecard_Type_Id = tp.Timecard_Type_Id
FROM dbo.tc_timecard_header t JOIN tc_timecard_type tp ON tp.Timecard_Type = t.Prev_timecard_type
GO

UPDATE dbo.hg_schedule
SET timecard_type_id = tp.Timecard_Type_Id
FROM dbo.hg_schedule t JOIN tc_timecard_type tp ON tp.Timecard_Type = t.timecard_type
GO

--ALTER TABLE dbo.tc_timecard_header DROP COLUMN timecard_type
--GO
--ALTER TABLE dbo.hg_schedule DROP COLUMN timecard_type
--GO