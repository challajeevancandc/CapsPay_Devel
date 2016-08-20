IF EXISTS(SELECT 1
          FROM   sys.tables WHERE name='eo_eor_employee_master')
  BEGIN
   --   ALTER TABLE dbo.eo_eor_employee
   --     DROP CONSTRAINT FK_eo_eor_employee_Eor_Employee_Master_Id
	  --GO

      DROP TABLE dbo.eo_eor_employee_master
	  
  END
GO
CREATE TABLE dbo.[Eo_Eor_Employee_Master]
  (
     [Eor_Employee_Master_Id] [INT] IDENTITY(1526263, 1),
     [Last_Name]             [VARCHAR](50) NOT NULL,
     [First_Name]            [VARCHAR](50) NOT NULL,
     [Middle_Initial]        [VARCHAR](2) NOT NULL,
     [SSN]                   [VARCHAR](10) NOT NULL,
     --[Status]                [VARCHAR](2) NOT NULL,
     [Gender]                [VARCHAR](1) NULL,
     [Ethnicity]             [VARCHAR](1) NULL,
     [Citizen_Status]        [VARCHAR](2) NULL,
     [Birth_Date]            [DATE] NULL,
     [Email]                 [VARCHAR](100) NULL,
     [Phone1]                [VARCHAR](20) NULL,
     [Phone2]                [VARCHAR](20) NULL,
     [Home_Venue]            [VARCHAR](10) NULL,
     [Home_Division]         [VARCHAR](10) NULL,
     [Home_Department]       [VARCHAR](10) NULL,
	 --[Ssn_Last_4]			 VARCHAR(4) NOT NULL,
	 Is_Ssn_Verified		 BIT,
	 --Ssn_1					 SMALLINT,
	 --Ssn_2					 SMALLINT,
	 --Ssn_3					 SMALLINT,
	 --Ssn_4					 SMALLINT,
	 --Ssn_5					 SMALLINT,
	 --Ssn_6					 SMALLINT,
	 --Ssn_7					 SMALLINT,
	 --Ssn_8					 SMALLINT,
	 --Ssn_9					 SMALLINT,
	 --[Nra_Expiry_Date]       [DATE],
     [Is_Deleted]            [BIT] NOT NULL,
     [Update_Count]          [INT] NOT NULL,
     [Created_On]            [DATETIME] NULL,
     [Updated_On]            [DATETIME] NULL,
     [Updated_By]            [INT] NULL
     PRIMARY KEY CLUSTERED ( [Eor_Employee_Master_Id] ASC )WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
  )
ON [PRIMARY]

GO


SET ANSI_PADDING OFF

GO

INSERT INTO dbo.eo_eor_employee_master
SELECT DISTINCT
       last_name,
       first_name,
       middle_initial,
       EMP.SSN,
       --status,
       gender,
       ethnicity,
       citizen_status,
       birth_date,
       email,
       phone1,
       phone2,
       home_venue,
       home_division,
       home_department,
	   --SSN_last_4,
	   is_ssn_verified,
	   --ssn_1,
	   --ssn_2,
	   --ssn_3,
	   --ssn_4,
	   --ssn_5,
	   --ssn_6,
	   --ssn_7,
	   --ssn_8,
	   --ssn_9,
	   --NRA_Expiry_Date,
       Deleted,
       update_count,
       create_datetime,
       update_datetime,
       update_user
FROM   dbo.eo_eor_employee emp
JOIN   (SELECT ssn,
               MAX(ideor_employee) AS ideor_employee
        FROM   dbo.eo_eor_employee Where deleted=0
        GROUP  BY
         ssn) AS a ON emp.ideor_employee = a.ideor_employee

GO

ALTER TABLE dbo.eo_eor_employee
  ADD Eor_Employee_Master_Id INT

GO

--ALTER TABLE dbo.eo_eor_employee
--  ADD CONSTRAINT FK_eo_eor_employee_Eor_Employee_Master_Id FOREIGN KEY (Eor_Employee_Master_Id) REFERENCES dbo.eo_eor_employee_master(Eor_Employee_Master_Id)

--GO

UPDATE dbo.eo_eor_employee
SET    Eor_Employee_Master_Id = f.Eor_Employee_Master_Id
FROM   dbo.eo_eor_employee e
       JOIN dbo.eo_eor_employee_master f ON e.SSN = f.SSN

GO