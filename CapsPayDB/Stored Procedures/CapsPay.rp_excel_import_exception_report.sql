SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO
CREATE PROCEDURE [CapsPay].[rp_excel_import_exception_report] @P_Report_Date DATE
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

  BEGIN TRY
    DROP TABLE IF EXISTS #tmpresults;
    CREATE TABLE #tmpresults
(
    eor TINYINT,
    parent_client_number VARCHAR(15),
    parent_client_name VARCHAR(100),
    client_number VARCHAR(15),
    client_name VARCHAR(100),
    project_name VARCHAR(45),
    batch_number BIGINT,
    timecardid BIGINT,
    employee_name VARCHAR(250),
    is_error_mapping VARCHAR(50),
    err_message VARCHAR(MAX),
    work_start_date DATE,
    work_end_date DATE,
    batch_created_by INT,
    file_import_date DATE,
    excel_file_name VARCHAR(250),
    worksheet_name VARCHAR(50),
    packageid VARCHAR(200),
    external_referenceid VARCHAR(100)
);



INSERT INTO #tmpresults
(
    eor,
    parent_client_number,
    parent_client_name,
    client_number,
    client_name,
    project_name,
    batch_number,
    timecardid,
    employee_name,
    is_error_mapping,
    err_message,
    work_start_date,
    work_end_date,
    batch_created_by,
    file_import_date,
    excel_file_name,
    worksheet_name,
    packageid,
    external_referenceid
)
SELECT cli.Eor_Id,
       ISNULL(pcl.Am_Customer_Num,'') AS parent_client_number,
       ISNULL(pcl.Client_Name,'') AS parent_client_name,
       cli.Am_Customer_Num,
       cli.Client_Name,
       proj.Proj_Name,
       batch.Batch_Id,
       ISNULL(tch.Timecard_Header_Id,0) AS timecardid,
	   concat(empm.last_name,'-',empm.first_name) as employee_name,
       (
           SELECT TOP 1
                  JSON_VALUE(Msg, '$.isMappingError')
           FROM CapsPay.Import_Errors impe_sub
           WHERE ISJSON(impe_sub.Msg) = 1
                 AND impe_sub.File_Input_Id = fip.File_Input_Id
       ) AS is_error_mapping,
       impe.Msg,
       tcg.Work_Start_Date,
       tcg.Work_End_Date,
       impe.Created_By,
       '',
       '',
       '',
       ISNULL(inp.Package_Tracking_Id,'')AS packageid,
       ISNULL(tch.Tc_Automation_Tracking_Id,'') AS external_referenceid
FROM CapsPay.Pa_Batch batch
    LEFT JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Batch_Id = batch.Batch_Id
           AND tch.Is_Deleted = 0
    INNER JOIN CapsPay.Cl_Project proj
        ON batch.Project_Id = proj.Project_Id
           AND proj.Is_Deleted = 0
    INNER JOIN CapsPay.Cl_Client cli
        ON proj.Client_Id = cli.Client_Id
           AND cli.Is_Deleted = 0
    LEFT JOIN CapsPay.Cl_Client pcl
        ON pcl.Client_Id = cli.Client_Parent_Id
           AND pcl.Is_Deleted = 0
    LEFT JOIN CapsPay.Tc_Timecard_Gross tcg
        ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcg.Is_Deleted = 0
    LEFT JOIN CapsPay.Eo_Eor_Employee emp
        ON tch.Eor_Employee_Id = emp.Eor_Employee_Id
           AND emp.Is_Deleted = 0
    LEFT JOIN CapsPay.Eo_Eor_Employee_Master empm
        ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
           AND empm.Is_Deleted = 0
    INNER JOIN CapsPay.Payroll_Input inp
        ON inp.Payroll_Input_Id = batch.Payroll_Input_Id
           AND inp.Is_Deleted = 0
    INNER JOIN CapsPay.File_Input fip
        ON fip.Batch_Id = batch.Batch_Id
           AND fip.Is_Deleted = 0
    INNER JOIN CapsPay.Import_Errors impe
        ON fip.File_Input_Id = impe.File_Input_Id
           AND impe.Is_Deleted = 0
    WHERE batch.Is_Deleted = 0
      AND CONVERT(VARCHAR(10), impe.Created_On, 121) =  @P_Report_Date
      AND impe.Severity = 'E';

SELECT *
FROM #tmpresults;


 END TRY

      BEGIN CATCH
           DECLARE @ErrorMessage NVARCHAR(4000);
            DECLARE @ErrorSeverity INT;
            DECLARE @ErrorState INT;

            SET @ErrorMessage
                = CONCAT(
                            'Error occured in procedure ', ISNULL(ERROR_PROCEDURE(), 'no sproc'), ' at line number ',
                            ISNULL(ERROR_LINE(), '0'), ' and error message is ', ERROR_MESSAGE()
                        );
            SET @ErrorSeverity = ERROR_SEVERITY();
            SET @ErrorState = ERROR_STATE();

            RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);
      END CATCH

END;
GO
















