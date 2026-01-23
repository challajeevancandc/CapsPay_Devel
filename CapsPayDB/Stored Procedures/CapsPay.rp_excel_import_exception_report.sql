SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO
CREATE PROCEDURE [CapsPay].[rp_excel_import_exception_report]  @P_Created_Date_From DATE,
                                                               @P_Created_Date_To DATE
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
 
    SET @P_Created_Date_To=DATEADD(d,1,ISNULL(@P_Created_Date_To,@P_Created_Date_From))
 
    BEGIN TRY
 
        DROP TABLE IF EXISTS #tmpresults;
        CREATE TABLE #tmpresults
            (
                eor                  VARCHAR(45),
                parent_client_number VARCHAR(15),
                parent_client_name   VARCHAR(100),
                client_number        VARCHAR(15),
                client_name          VARCHAR(100),
                project_name         VARCHAR(45),
                batch_number         BIGINT,
                timecardid           BIGINT,
                employee_name        VARCHAR(250),
				Severity             VARCHAR(5),
                err_message          VARCHAR(MAX),
                work_start_date      DATE,
                work_end_date        DATE,
                batch_created_by     VARCHAR(150),
                file_import_date     DATE,
                excel_file_name      VARCHAR(250),
                worksheet_name       VARCHAR(50),
                packageid            VARCHAR(200),
                external_referenceid VARCHAR(100)
            ); 
 
        DROP TABLE IF EXISTS #tmpkeys;
        DROP TABLE IF EXISTS #tmp_payload_filed_detail;
 
        SELECT
            ie.Source_Id,
            ie.Source_Type,
            ie.Msg,
            ie.File_Input_Id,
			ie.Severity
        INTO
            #tmpkeys
        FROM
            CapsPay.Import_Errors ie
        WHERE
            ie.Created_On
            BETWEEN @P_Created_Date_From AND @P_Created_Date_To
            AND ie.Is_Deleted = 0;

		
DROP TABLE IF EXISTS #tmp_payload_filed_detail 
SELECT 
    pin.Source_Id,
    pin.Source_Type,
    pin.Msg,
    pin.File_Input_Id,
    jsn.message,
    jsn.fieldname,
    jsn.isMappingError,
	pin.Severity
    INTO #tmp_payload_filed_detail
FROM CapsPay.Import_Errors pin
CROSS APPLY OPENJSON(pin.msg)
WITH (
    message NVARCHAR(MAX) '$.message',
    fieldname   NVARCHAR(100) '$.fieldName',
    isMappingError INT '$.isMappingError',
	Severity VARCHAR(5) '$.Severity'
) jsn
WHERE 
    pin.Created_On BETWEEN @P_Created_Date_From  AND @P_Created_Date_To
    AND pin.Is_Deleted = 0
	AND ISJSON(pin.Msg) = 1; -- To ignore Non-JSON messages ( Valid JSON must start with: { -JSON object Or [ - JSON array )
    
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
				Severity,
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
                    SELECT DISTINCT 
                            eor.Corp_Name,
                            ISNULL(pcl.Am_Customer_Num, ''),
                            ISNULL(pcl.Client_Name, ''),
                            cl.Am_Customer_Num,
                            cl.Client_Name,
                            proj.Proj_Name,
                            pb.Batch_Id,
                            '',
                            '',
							tk.Severity,
                            tk.Msg,
                            '',
                            '',
                            CONCAT(usr.Last_Name, '-', usr.First_Name) AS batch_created_by,
                            pb.Created_On,
                            ISNULL(fip.Upload_File_Name,'') AS excel_file_name,
                            ISNULL(fip.Work_Sheet_Name,'') AS worksheet_name,
                            ISNULL(fip.Package_Tracking_Id,'') AS packageid,
                            '' 
                    FROM
                            #tmpkeys                  tk
                        JOIN
                            CapsPay.Pa_Batch          pb
                                ON pb.Batch_Id = tk.Source_Id
                                   AND pb.Is_Deleted = 0
                        JOIN
                            CapsPay.Cl_Project        proj
                                ON proj.Project_Id = pb.Project_Id
                                   AND proj.Is_Deleted = 0
                        JOIN
                            CapsPay.Cl_Client         cl
                                ON cl.Client_Id = proj.Client_Id
                                   AND cl.Is_Deleted = 0
                        LEFT JOIN
                            CapsPay.Cl_Client         pcl
                                ON pcl.Client_Id = cl.Client_Parent_Id
                                   AND pcl.Is_Deleted = 0
                        JOIN
                            CapsPay.Aa_Eor            eor
                                ON eor.Eor_Id = cl.Eor_Id
                                   AND eor.Is_Deleted = 0
                        LEFT JOIN
                            CapsPay.File_Input        fip
                                ON fip.Batch_Id = pb.Batch_Id
                                   AND fip.Is_Deleted = 0
                        LEFT JOIN
                            CapsPay.Sys_Security_User usr
                                ON usr.Security_User_Id = pb.Created_By
                                   AND usr.Is_Deleted = 0
                    WHERE
                            tk.Source_Type = 'BATCH'
 
                    UNION ALL
                    SELECT DISTINCT
                            eor.Corp_Name,
                            ISNULL(pcl.Am_Customer_Num, ''),
                            ISNULL(pcl.Client_Name, ''),
                            cl.Am_Customer_Num,
                            cl.Client_Name,
                            proj.Proj_Name,
                            pb.Batch_Id,
                            tch.Timecard_Header_Id,
                            CONCAT(tch.Last_Name, '-', tch.First_Name),
                           -- tk.Msg,
						   payload_field.Severity,
                           CONCAT('Field Name is :',payload_field.fieldname,', error message is :',payload_field.message),
                            '',
                            '',
                            CONCAT(usr.Last_Name, '-', usr.First_Name),
                            pb.Created_On,
                            ISNULL(fip.Upload_File_Name,'') AS excel_file_name,
                            ISNULL(fip.Work_Sheet_Name,'') AS worksheet_name,
                            ISNULL(fip.Package_Tracking_Id ,'')                 AS packageid,
                            ISNULL(tch.Tc_Automation_Tracking_Id, '') AS external_referenceid
                    FROM
                            #tmp_payload_filed_detail  payload_field  
                        JOIN
                            CapsPay.Tc_Timecard_Header tch
                                ON payload_field.Source_Id = tch.Timecard_Header_Id
                                   AND tch.Is_Deleted = 0
                        JOIN
                            CapsPay.Pa_Batch           pb
                                ON pb.Batch_Id = tch.Batch_Id
                                   AND pb.Is_Deleted = 0
                        JOIN
                            CapsPay.Cl_Project         proj
                                ON proj.Project_Id = pb.Project_Id
                                   AND proj.Is_Deleted = 0
                        JOIN
                            CapsPay.Cl_Client          cl
                                ON cl.Client_Id = proj.Client_Id
                                   AND cl.Is_Deleted = 0
                        LEFT JOIN
                            CapsPay.Cl_Client          pcl
                                ON pcl.Client_Id = cl.Client_Parent_Id
                                   AND pcl.Is_Deleted = 0
                        JOIN
                            CapsPay.Aa_Eor             eor
                                ON eor.Eor_Id = cl.Eor_Id
                                   AND eor.Is_Deleted = 0
                        LEFT JOIN
                            CapsPay.File_Input         fip
                                ON fip.Batch_Id = pb.Batch_Id
                                   AND fip.Is_Deleted = 0
                        LEFT JOIN
                            CapsPay.Sys_Security_User  usr
                                ON usr.Security_User_Id = pb.Created_By
                                   AND usr.Is_Deleted = 0
                    WHERE
                            payload_field.Source_Type = 'TIMECARD_HEADER'
                    UNION ALL
                    SELECT DISTINCT
                            eor.Corp_Name,
                            ISNULL(pcl.Am_Customer_Num, ''),
                            ISNULL(pcl.Client_Name, ''),
                            cl.Am_Customer_Num,
                            cl.Client_Name,
                            proj.Proj_Name,
                            pb.Batch_Id,
                            tch.Timecard_Header_Id,
                            CONCAT(tch.Last_Name, '-', tch.First_Name),
                           -- tk.Msg,
						   payload_field.Severity,
                            CONCAT('Field Name is :',payload_field.fieldname,', error message is :',payload_field.message),
                            tcg.Work_Start_Date,
                            tcg.Work_End_Date,
                            CONCAT(usr.Last_Name, '-', usr.First_Name),
                            pb.Created_On,
                            ISNULL(fip.Upload_File_Name,'') AS excel_file_name,
                            ISNULL(fip.Work_Sheet_Name,'') AS worksheet_name,
                            ISNULL(fip.Package_Tracking_Id, '')       AS packageid,
                            ISNULL(tch.Tc_Automation_Tracking_Id, '') AS external_referenceid
                    FROM
                            #tmp_payload_filed_detail   payload_field
                        JOIN
                            CapsPay.Tc_Timecard_Day    tcd
                                ON payload_field.Source_Id = tcd.Timecard_Day_Id
                                   AND tcd.Is_Deleted = 0
                        JOIN
                            CapsPay.Tc_Timecard_Header tch
                                ON tch.Timecard_Header_Id = tcd.Timecard_Header_Id
                                   AND tch.Is_Deleted = 0
                        JOIN
                            CapsPay.Pa_Batch           pb
                                ON pb.Batch_Id = tch.Batch_Id
                                   AND pb.Is_Deleted = 0
                        JOIN
                            CapsPay.Tc_Timecard_Gross  tcg
                                ON tcg.Timecard_Day_Id = tcd.Timecard_Day_Id
                                   AND tcg.Is_Deleted = 0
                        JOIN
                            CapsPay.Cl_Project         proj
                                ON proj.Project_Id = pb.Project_Id
                                   AND proj.Is_Deleted = 0
                        JOIN
                            CapsPay.Cl_Client          cl
                                ON cl.Client_Id = proj.Client_Id
                                   AND cl.Is_Deleted = 0
                        LEFT JOIN
                            CapsPay.Cl_Client          pcl
                                ON pcl.Client_Id = cl.Client_Parent_Id
                                   AND pcl.Is_Deleted = 0
                        JOIN
                            CapsPay.Aa_Eor             eor
                                ON eor.Eor_Id = cl.Eor_Id
                                   AND eor.Is_Deleted = 0
                        LEFT JOIN
                            CapsPay.File_Input         fip
                                ON fip.Batch_Id = pb.Batch_Id
                                   AND fip.Is_Deleted = 0
                        LEFT JOIN
                            CapsPay.Sys_Security_User  usr
                                ON usr.Security_User_Id = pb.Created_By
                                   AND usr.Is_Deleted = 0
                    WHERE
                            payload_field.Source_Type = 'TIMECARD_DAY'

					UNION ALL
                    SELECT DISTINCT
                            eor.Corp_Name,
                            ISNULL(pcl.Am_Customer_Num, ''),
                            ISNULL(pcl.Client_Name, ''),
                            cl.Am_Customer_Num,
                            cl.Client_Name,
                            proj.Proj_Name,
                            pb.Batch_Id,
                            tch.Timecard_Header_Id,
                            CONCAT(tch.Last_Name, '-', tch.First_Name),
                           -- tk.Msg,
						   payload_field.Severity,
                            --CONCAT('Field Name is :',payload_field.fieldname,', error message is :',payload_field.message),
							payload_field.message,
                            tcg.Work_Start_Date,
                            tcg.Work_End_Date,
                            CONCAT(usr.Last_Name, '-', usr.First_Name),
                            pb.Created_On,
                            ISNULL(fip.Upload_File_Name,'') AS excel_file_name,
                            ISNULL(fip.Work_Sheet_Name,'') AS worksheet_name,
                            ISNULL(fip.Package_Tracking_Id, '')       AS packageid,
                            ISNULL(tch.Tc_Automation_Tracking_Id, '') AS external_referenceid
                    FROM
                            #tmp_payload_filed_detail   payload_field
                        JOIN
                            CapsPay.Tc_Timecard_gross    tcg
                                ON payload_field.Source_Id = tcg.Timecard_Gross_Id
                                   AND tcg.Is_Deleted = 0
                        JOIN
                            CapsPay.Tc_Timecard_Header tch
                                ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
                                   AND tch.Is_Deleted = 0
                        JOIN
                            CapsPay.Pa_Batch           pb
                                ON pb.Batch_Id = tch.Batch_Id
                                   AND pb.Is_Deleted = 0
                        JOIN
                            CapsPay.Cl_Project         proj
                                ON proj.Project_Id = pb.Project_Id
                                   AND proj.Is_Deleted = 0
                        JOIN
                            CapsPay.Cl_Client          cl
                                ON cl.Client_Id = proj.Client_Id
                                   AND cl.Is_Deleted = 0
                        LEFT JOIN
                            CapsPay.Cl_Client          pcl
                                ON pcl.Client_Id = cl.Client_Parent_Id
                                   AND pcl.Is_Deleted = 0
                        LEFT JOIN
                            CapsPay.Aa_Eor             eor
                                ON eor.Eor_Id = cl.Eor_Id
                                   AND eor.Is_Deleted = 0
                        LEFT JOIN
                            CapsPay.File_Input         fip
                                ON fip.Batch_Id = pb.Batch_Id
                                   AND fip.Is_Deleted = 0
                        LEFT JOIN
                            CapsPay.Sys_Security_User  usr
                                ON usr.Security_User_Id = pb.Created_By
                                   AND usr.Is_Deleted = 0
                    WHERE
                            payload_field.Source_Type = 'TIMECARD_DAY'


							UNION ALL
                         /* Soft deletd batches related to excel import  */
							SELECT  
                            eor.Corp_Name,
                            ISNULL(pcl.Am_Customer_Num, ''),
                            ISNULL(pcl.Client_Name, ''),
                            cl.Am_Customer_Num,
                            cl.Client_Name,
                            proj.Proj_Name,
                            pb.Batch_Id,
                            '',
                            '',
							'',
                            'Batch was soft deleted.',
                            '',
                            '',
                            CONCAT(usr.Last_Name, '-', usr.First_Name) AS batch_created_by,
                            pb.Created_On,
                            ISNULL(fip.Upload_File_Name,'') AS excel_file_name,
                            ISNULL(fip.Work_Sheet_Name,'') AS worksheet_name,
                            ISNULL(fip.Package_Tracking_Id,'') AS packageid,
                            ''
                    FROM
                            CapsPay.Pa_Batch          pb
						JOIN 
							CapsPay.Payroll_Source AS ps
								ON	pb.Payroll_Soruce_Id	=	ps.Payroll_Source_Id
									and pb.Is_Deleted   = 1
                        JOIN
                            CapsPay.Cl_Project        proj
                                ON proj.Project_Id = pb.Project_Id
                                   AND proj.Is_Deleted = 0
                        JOIN
                            CapsPay.Cl_Client         cl
                                ON cl.Client_Id = proj.Client_Id
                                   AND cl.Is_Deleted = 0
                        LEFT JOIN
                            CapsPay.Cl_Client         pcl
                                ON pcl.Client_Id = cl.Client_Parent_Id
                                   AND pcl.Is_Deleted = 0
                        JOIN
                            CapsPay.Aa_Eor            eor
                                ON eor.Eor_Id = cl.Eor_Id
                                   AND eor.Is_Deleted = 0
						LEFT JOIN
                            CapsPay.File_Input         fip
                                ON fip.Batch_Id = pb.Batch_Id
                                   AND fip.Is_Deleted = 0
                        INNER  JOIN
                            CapsPay.Sys_Security_User usr
                                ON  usr.Security_User_Id = pb.Updated_By 
                                   AND usr.Is_Deleted = 0
                    WHERE
                            pb.Payroll_Soruce_Id	=	13
							AND pb.Updated_On
									BETWEEN @P_Created_Date_From AND @P_Created_Date_To
							UNION ALL
                         /* Time card msgs generted by System along with related deleted bacthes & timecards */ 

					SELECT DISTINCT
                            eor.Corp_Name,
                            ISNULL(pcl.Am_Customer_Num, ''),
                            ISNULL(pcl.Client_Name, ''),
                            cl.Am_Customer_Num,
                            cl.Client_Name,
                            proj.Proj_Name,
                            pb.Batch_Id,
                            tch.Timecard_Header_Id,
                            CONCAT(tch.Last_Name, '-', tch.First_Name),
                           -- tk.Msg,
						   tc_msg.Severity,
                           tc_msg.Compute_Msg,
                            '',
                            '',
                            CONCAT(usr.Last_Name, '-', usr.First_Name),
                            pb.Created_On,
                            ISNULL(fip.Upload_File_Name,'') AS excel_file_name,
                            ISNULL(fip.Work_Sheet_Name,'') AS worksheet_name,
                            ISNULL(fip.Package_Tracking_Id ,'')                 AS packageid,
                            ISNULL(tch.Tc_Automation_Tracking_Id, '') AS external_referenceid
                    FROM
						 CapsPay.Tc_Timecard_Msgs tc_msg
                         JOIN    
							CapsPay.Tc_Timecard_Header tch
								ON	tc_msg.Timecard_Header_Id	= tch.Timecard_Header_Id
                        JOIN
                            CapsPay.Pa_Batch           pb
                                ON pb.Batch_Id = tch.Batch_Id
                        JOIN
                            CapsPay.Cl_Project         proj
                                ON proj.Project_Id = pb.Project_Id
                                   AND proj.Is_Deleted = 0
                        JOIN
                            CapsPay.Cl_Client          cl
                                ON cl.Client_Id = proj.Client_Id
                                   AND cl.Is_Deleted = 0
                        LEFT JOIN
                            CapsPay.Cl_Client          pcl
                                ON pcl.Client_Id = cl.Client_Parent_Id
                                   AND pcl.Is_Deleted = 0
                        JOIN
                            CapsPay.Aa_Eor             eor
                                ON eor.Eor_Id = cl.Eor_Id
                                   AND eor.Is_Deleted = 0
                        LEFT JOIN
                            CapsPay.File_Input         fip
                                ON fip.Batch_Id = pb.Batch_Id
                                   AND fip.Is_Deleted = 0
                        LEFT JOIN
                            CapsPay.Sys_Security_User  usr
                                ON usr.Security_User_Id = pb.Created_By
                                   AND usr.Is_Deleted = 0
                    WHERE
                            tc_msg.Created_On
									BETWEEN @P_Created_Date_From AND @P_Created_Date_To

                  
        SELECT
            eor,
            parent_client_number,
            parent_client_name,
            client_number,
            client_name,
            project_name,
            batch_number,
            timecardid,
            employee_name,
            Severity,
            err_message,
            work_start_date,
            work_end_date,
            batch_created_by,
            file_import_date,
            excel_file_name,
            worksheet_name,
            packageid,
            external_referenceid
        FROM
            #tmpresults
		WHERE ISNULL(err_message,'') <> ''
        ORDER BY
            client_number,
            project_name,
            batch_number,
            employee_name,			
            err_message

 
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
    END CATCH;
 
END;
GO





