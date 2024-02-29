SET ANSI_NULLS ON;
GO

SET QUOTED_IDENTIFIER ON;
GO

CREATE PROCEDURE [CapsPay].[usp_get_payroll_input_batch_details]
    (@Payroll_Input_Id BIGINT,
	@P_User_Id INT)
AS
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    BEGIN
        DECLARE @json VARCHAR(MAX) =
                    (
                        SELECT
                            Payroll_Input
                        FROM
                            CapsPay.Payroll_Input WITH (NOLOCK)
                        WHERE
                            Payroll_Input_Id = @Payroll_Input_Id
                    );
        DECLARE @Project_Id INT;
        DECLARE @Project_Loc_Id INT;
        DECLARE @Loc_Id INT;
        DECLARE @Week_Start_Date DATE;
        DECLARE @Package_Name VARCHAR(2000);
        DECLARE @TCCount VARCHAR(100);
        DECLARE @DCCount VARCHAR(100);
		DECLARE @Report_Group_Id INT;

        IF ISNULL(@json, '') = ''
            BEGIN
                SELECT
                    NULL                                                                                       AS batchdescription,
                    NULL                                                                                       AS payrollSource,
                    NULL                                                                                       AS workStartDate,
                    NULL                                                                                       AS arrivalDate,
                    NULL                                                                                       AS arrivalTime,
                    NULL                                                                                       AS projectLocationId,
                    NULL                                                                                       AS processingOffice,
                    NULL                                                                                       AS officeId,
                    NULL                                                                                       batchType,
                    NULL                                                                                       AS isAllowWalkingMeals,
                    NULL                                                                                       AS isInternalUse,
                    NULL                                                                                       AS projectId,
                    NULL                                                                                       AS payrollInputId,
                    'Empty or No JSON found for given payroll input id ' + CONVERT(VARCHAR, @Payroll_Input_Id) AS errorMessage,
                    NULL                                                                                       AS locationId;

                RETURN;
            END;

        SELECT
            @Project_Id
                          = (SUBSTRING(
                                          SUBSTRING(Project, CHARINDEX('|', Project, 1) + 1, LEN(Project)),
                                          CHARINDEX('|', SUBSTRING(Project, CHARINDEX('|', Project, 1) + 1, LEN(Project)), 1) + 1,
                                          LEN(Project)
                                      )
                            ),
            @Package_Name = PackageName,
            @TCCount      = NumberOfTimecards,
            @DCCount      = NumberOfDocuments
        FROM
            OPENJSON(@json, '$.PackageHeader')
                WITH
                    (
                        Project VARCHAR(100) '$.Project',
                        PackageName VARCHAR(2000) '$.PackageName',
                        NumberOfDocuments VARCHAR(100) '$.NumberOfDocuments',
                        NumberOfTimecards VARCHAR(100) '$.NumberOfTimecards'
                    );

        DROP TABLE IF EXISTS #tmpZip;
        SELECT  DISTINCT
                Zip
        INTO
                #tmpZip
        FROM
                OPENJSON(@json, '$.Timecards')
                    WITH
                        (
                            timecardDetails NVARCHAR(MAX) '$.TimecardDetails' AS JSON
                        )
            CROSS APPLY
                OPENJSON(timecardDetails)
                    WITH
                        (
                            Zip VARCHAR(10) '$.WorkState'
                        );

        SELECT  DISTINCT
                @Week_Start_Date = MIN(DATEADD(DAY, -6, weekEndingDate))
        FROM
                OPENJSON(@json, '$.Timecards')
                    WITH
                        (
                            weekEndingDate DATE '$.WeekEndingDate'
                        );

        INSERT INTO CapsPay.Tc_Timecard_Msgs
            (
                Batch_Id,
                Timecard_Header_Id,
                SSN,
                Created_On,
                Process_Type,
                Severity,
                Compute_Msg,
                Is_Deleted,
                Updated_By
            )
                    SELECT
                        NULL,                   -- Batch_Id - bigint
                        NULL,                   -- Timecard_Header_Id - bigint
                        '',                     -- SSN - varchar(10)
                        GETDATE(),              -- Created_On - datetime
                        'AutoImportDefaults',   -- Process_Type - varchar(20)
                        'E',                    -- Severity - varchar(3)
                        CONCAT(
                                  'PayrollInputId - ', CONVERT(VARCHAR(50), @Payroll_Input_Id),
                                  'Batch Week Start Date is defaulted to current date'
                              ),                -- Compute_Msg - varchar(255)
                        0,                      -- Is_Deleted - smallint
                        @P_User_Id                   -- Updated_By - int
                    WHERE
                        @Week_Start_Date IS NULL;


        SET @Week_Start_Date = ISNULL(@Week_Start_Date, GETDATE());

        /*****finding location id**************************************************/
        SELECT  TOP 1
                @Project_Loc_Id = t1.Project_Location_Id,
                @Loc_Id         = t1.Location_Id
        FROM
                #tmpZip                     zip
            JOIN
                CapsPay.Cl_Project_Location t1 WITH (NOLOCK)
                    ON zip.Zip        = t1.Zip
            INNER JOIN
                CapsPay.Su_Location         t2 WITH (NOLOCK)
                    ON t1.Location_Id = t2.Location_Id
        WHERE
                t1.Is_Deleted     = 0
                AND t1.Project_Id = @Project_Id
                AND t1.Zip IS NOT NULL
        ORDER BY
                t2.Loc_Code,
                t2.Loc_Name;

        INSERT INTO CapsPay.Tc_Timecard_Msgs
            (
                Batch_Id,
                Timecard_Header_Id,
                SSN,
                Created_On,
                Process_Type,
                Severity,
                Compute_Msg,
                Is_Deleted,
                Updated_By
            )
                    SELECT
                        NULL,                   -- Batch_Id - bigint
                        NULL,                   -- Timecard_Header_Id - bigint
                        '',                     -- SSN - varchar(10)
                        GETDATE(),              -- Created_On - datetime
                        'AutoImportDefaults',   -- Process_Type - varchar(20)
                        'E',                    -- Severity - varchar(3)
                        CONCAT(
                                  'PayrollInputId - ', CONVERT(VARCHAR(50), @Payroll_Input_Id),
                                  'Batch Location is defaulted'
                              ),                -- Compute_Msg - varchar(255)
                        0,                      -- Is_Deleted - smallint
                        @P_User_Id                   -- Updated_By - int
                    WHERE
                        @Project_Loc_Id IS NULL;

        /*****default location***********************************************************/
        SELECT  TOP 1
                @Project_Loc_Id = t1.Project_Location_Id,
                @Loc_Id         = t1.Location_Id
        FROM
                CapsPay.Cl_Project_Location t1 WITH (NOLOCK)
            INNER JOIN
                CapsPay.Su_Location         t2 WITH (NOLOCK)
                    ON t1.Location_Id = t2.Location_Id
        WHERE
                t1.Is_Deleted     = 0
                AND t1.Project_Id = @Project_Id
                AND t1.Zip IS NOT NULL
                AND t1.Country    = 'US'
                AND @Project_Loc_Id IS NULL
        ORDER BY
                t2.Loc_Code,
                t2.Loc_Name;
				
		/*****default Report Group Id***********************************************************/
 
        SELECT  
                @Report_Group_Id = Report_Group_Id
        FROM
                CapsPay.Cl_Project
        WHERE
                Project_Id = @Project_Id
                AND Is_Deleted = 0

        SELECT  DISTINCT
                'Batch Created by Automation process. ' + CHAR(10) + 'Imported file name is ' + @Package_Name + CHAR(10)
                + 'Number of Timecards in the file ' + @TCCount + CHAR(10) + 'Number of Documents in the file ' + @DCCount AS batchdescription,
                10                                                                                                         AS payrollSourceId,
                @Week_Start_Date                                                                                           AS workStartDate,
                --, null as dueDate
                CONVERT(DATE, GETDATE())                                                                                   AS arrivalDate,
                FORMAT(GETDATE(), 'HH:mm')                                                                                 AS arrivalTime,
                @Project_Loc_Id                                                                                            AS projectLocationId,
                1                                                                                                          AS processingOffice,
                1                                                                                                          AS officeId,
                'CREW'                                                                                                     batchType,
                0                                                                                                          AS isAllowWalkingMeals,
                1                                                                                                          AS isInternalUse,
                @Project_Id                                                                                                AS projectId,
                @Payroll_Input_Id                                                                                          AS payrollInputId,
                ''                                                                                                         AS errorMessage,
                @Loc_Id                                                                                                    AS locationId,
                @Report_Group_Id                                                                                           AS reportGroupId;
    END;