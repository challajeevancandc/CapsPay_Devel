CREATE PROCEDURE CapsPay.usp_checkstub_upload_metadata_fms @P_Check_Number VARCHAR(100)
WITH RECOMPILE
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	  DECLARE @sql NVARCHAR(MAX);
	  DECLARE @halfhour INT = DATEPART(MINUTE, GETDATE());
      DECLARE @orderby VARCHAR(10) = IIF(@halfhour < 30, 'asc', 'desc');

      IF OBJECT_ID('tempdb..#tmp_results') IS NOT NULL
        DROP TABLE #tmp_results;

      CREATE TABLE #tmp_results
        (
           checknumber    BIGINT,
           eorid          TINYINT,
           ssn            VARCHAR(15),
           paydate        DATE,
           clientid       INT,
           projectid      INT,
           updatedby      BIGINT,
           firstname      VARCHAR(50),
           lastname       VARCHAR(50),
           workstartdate  DATE,
           workEndDate    DATE,
           taxyear        SMALLINT,
           checkamount    DECIMAL(18, 2),
           checkgross     DECIMAL(20, 6),
           isvoided       VARCHAR(10),
           employeeid     BIGINT,
           paysheetid     BIGINT,
           checkstatus    VARCHAR(50),
           prodconame     VARCHAR(100),
           projecttitle   VARCHAR(50),
           weekEndingDate DATE,
		   fileRefId VARCHAR(200),
		   Fms_File_Uploaded_On	DATETIME	NULL,
		   isOverride	BIT	NULL,
		   Is_Display_Check BIT	NULL,
		   Check_Effective_Date DATETIME NULL,
		   isSentToGL BIT	NULL,
		   projectOrgId VARCHAR(50),
	       clientOrgId VARCHAR(50),
		   parentClientId INT NULL,
		   clientName VARCHAR(500) null,
		   parentClientOrgId INT NULL,
		   parentClientName VARCHAR(500) NULL,
		   batchId BIGINT


        );
      IF (@P_Check_Number IS NOT NULL)
        BEGIN
            SET @sql='INSERT INTO #tmp_results
            SELECT     DISTINCT ps.check_number AS checkNumber,
                       ig.eor_id AS eorId,
                       ps.ssn AS ssn,
                       ps.pay_date AS payDate,
                       ig.client_id AS clientId,
                       ig.project_id AS projectId,
                       ps.updated_by AS updatedBy,
                       ps.first_name AS firstName,
                       ps.last_name AS lastName,
                       CONVERT(DATE, NULL) AS workStartDate,
                       CONVERT(DATE, NULL) AS workEndDate,
                       YEAR(ps.pay_date) AS taxYear,
                       ps.net_amount AS checkAmount,
                       0.00 AS checkGross,
                       iif(pp.payment_status = ''V'', ''true'', ''false'') AS isVoided,
                       ps.eor_employee_id AS employeeId,
                       ps.pay_sheet_id AS paySheetId,
                       iif (pp.payment_status IS NULL , '''', pp.payment_status)  AS checkStatus,
                       tca.production_company_name AS prodcoName,
                       proj.proj_name AS projectTitle,
                       CONVERT(DATE, NULL) AS weekEndingDate,
					   ps.File_Reference_Id AS fileRefId,
					   ps.Fms_File_Uploaded_On,
					   ps.Is_Override AS isOverride,
					   CASE WHEN ps.Is_Do_Not_Display_Checks=1 THEN 0 
					        WHEN pb.Batch_Type=''Adjustment'' AND ps.Net_Amount=0 THEN 0 ELSE 1 END Is_Display_Check,
					   ps.ECAD AS Check_Effective_Date,
					   ig.Is_Sent_To_Accounting AS isSentToGL,
					   proj.project_org_id AS projectOrgId,
					   cl.client_org_id AS clientOrgId,
					   iif(cl.Client_Parent_Id=cl.Client_Id,null,cl.client_parent_id) as parentClientId,
					   cl.client_name as clientName,
					   iif(cl.Client_Parent_Id=cl.Client_Id,null,cl.parent_client_org_id) as parentClientOrgId,
					   iff(cl.Client_Parent_Id=cl.Client_Id,null,pcl.client_name) as parentClientName,
					   tch.Batch_Id as batchId
            FROM       CapsPay.Pr_Invoice_Group ig
            INNER JOIN CapsPay.Ps_Pay_Sheet AS ps ON ps.invoice_group_id = ig.invoice_group_id
            INNER JOIN CapsPay.Ps_Payment pp ON ps.pay_sheet_id = pp.pay_sheet_id
            INNER JOIN CapsPay.Cl_Project AS proj ON ig.project_id = proj.project_id
            INNER JOIN CapsPay.Cl_Client AS cl ON cl.client_id = proj.client_id
            left join capspay.cl_client as pcl on cl.client_parent_id=pcl.client_id and pcl.is_deleted=0
			LEFT JOIN CapsPay.Aa_Tca_Hierarchy AS tca ON tca.cc_prodco = cl.cc_prodco
			INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted=0
			INNER JOIN CapsPay.Pa_Batch pb ON pb.Batch_Id = tch.Batch_Id AND pb.Is_Deleted=0
			LEFT JOIN CapsPay.Ps_Pay_Sheet ops ON ops.Pay_Sheet_Reprint_Id = ps.Pay_Sheet_Id AND ops.Is_Deleted=0
            WHERE       ig.Is_Sent_To_Accounting = 1
                       AND ps.is_deleted = 0
					   AND ops.Pay_Sheet_Id IS NULL
					   AND ISNULL(pp.payment_status,'''')!=''V''
                       AND ig.is_deleted = 0
                       AND pp.is_deleted = 0
					   AND ps.Check_Number IS NOT NULL
					   AND proj.project_org_id IS NOT NULL
					   AND cl.client_org_id IS NOT NULL
					   AND ((cl.Client_Parent_Id IS NOT NULL AND cl.Parent_Client_Org_Id IS NOT NULL) or (cl.Parent_Client_Org_Id IS NULL AND cl.Client_Parent_Id IS NULL))
                       AND ps.check_number = '+@P_Check_Number;
					   

				--PRINT @sql;
				EXEC sp_executesql @sql;
        END;
      ELSE
        BEGIN
            SET @sql='INSERT INTO #tmp_results
            SELECT     DISTINCT 
                       ps.check_number AS checkNumber,
                       ig.eor_id AS eorId,
                       ps.ssn AS ssn,
                       ps.pay_date AS payDate,
                       ig.client_id AS clientId,
                       ig.project_id AS projectId,
                       ps.updated_by AS updatedBy,
                       ps.first_name AS firstName,
                       ps.last_name AS lastName,
                       CONVERT(DATE, NULL) AS workStartDate,
                       CONVERT(DATE, NULL) AS workEndDate,
                       YEAR(ps.pay_date) AS taxYear,
                       ps.net_amount AS checkAmount,
                       0.00 AS checkGross,
                       iif(pp.payment_status = ''V'', ''true'', ''false'') AS isVoided,
                       ps.eor_employee_id AS employeeId,
                       ps.pay_sheet_id AS paySheetId,
                       iif (pp.payment_status IS NULL , '''', pp.payment_status)  AS checkStatus,
                       tca.production_company_name AS prodcoName,
                       proj.proj_name AS projectTitle,
                       CONVERT(DATE, NULL) AS weekEndingDate,
					   ps.File_Reference_Id AS fileRefId,
					   ps.Fms_File_Uploaded_On,
					   ps.Is_Override AS isOverride,
					   CASE WHEN ps.Is_Do_Not_Display_Checks=1 THEN 0 
					        WHEN pb.Batch_Type=''Adjustment'' AND ps.Net_Amount=0 THEN 0 ELSE 1 END Is_Display_Check,
					   ps.ECAD AS Check_Effective_Date,
					   ig.Is_Sent_To_Accounting AS isSentToGL,
					   ISNULL(proj.project_org_id,0) AS projectOrgId,
					   ISNULL(cl.client_org_id,0) AS clientOrgId,
					   iif(cl.Client_Parent_Id=cl.Client_Id,null,cl.client_parent_id) as parentClientId,
					   CONCAT(COALESCE(cl.client_name, ''''),IIF(cl.Client_Name IS NULL,'''','' - ''), COALESCE(cl.am_customer_num, '''')) AS clientName,
					   iif(cl.Client_Parent_Id=cl.Client_Id,null,cl.parent_client_org_id) as parentClientOrgId,
					   iif(cl.Client_Parent_Id=cl.Client_Id,null,CONCAT(COALESCE(pcl.Client_Name, ''''), IIF(pcl.Client_Name IS NULL,'''','' - ''), COALESCE(pcl.am_customer_num, ''''))) AS parentClientName,
					   tch.Batch_Id as batchId
            FROM       CapsPay.Pr_Invoice_Group ig
            INNER JOIN CapsPay.Ps_Pay_Sheet AS ps ON ps.invoice_group_id = ig.invoice_group_id
            INNER JOIN CapsPay.Ps_Payment pp ON ps.pay_sheet_id = pp.pay_sheet_id
            INNER JOIN CapsPay.Cl_Project AS proj ON ig.project_id = proj.project_id
            INNER JOIN CapsPay.Cl_Client AS cl ON cl.client_id = proj.client_id
            left join capspay.cl_client as pcl on cl.client_parent_id=pcl.client_id and pcl.is_deleted=0
            LEFT JOIN CapsPay.Aa_Tca_Hierarchy AS tca ON tca.cc_prodco = cl.cc_prodco
			INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted=0
			INNER JOIN CapsPay.Pa_Batch pb ON pb.Batch_Id = tch.Batch_Id AND pb.Is_Deleted=0
            WHERE      ig.Is_Sent_To_Accounting = 1
                       AND ps.file_reference_id IS NULL
                       AND ps.is_deleted = 0
                       AND ig.is_deleted = 0
                       AND pp.is_deleted = 0
					   AND ps.Pay_Date>=''12/05/2019''			   
					   AND ps.Check_Number IS NOT NULL
					   and ps.FMS_Upload_Initiated_On is null
					   AND ISNULL(pp.payment_status,'''')!=''V''
					   AND proj.project_org_id IS NOT NULL
					   AND cl.client_org_id IS NOT NULL
					   AND ((cl.Client_Parent_Id IS NOT NULL AND cl.Parent_Client_Org_Id IS NOT NULL) or (cl.Parent_Client_Org_Id IS NULL AND cl.Client_Parent_Id IS NULL))
					   ORDER BY payDate '+@orderby+' Offset 0 rows fetch next 1000 rows only';

					   --PRINT @sql;
					   EXEC sp_executesql @sql;

            SET @sql='INSERT INTO #tmp_results
            SELECT     DISTINCT 
                       ps.check_number AS checkNumber,
                       ig.eor_id AS eorId,
                       ps.ssn AS ssn,
                       ps.pay_date AS payDate,
                       ig.client_id AS clientId,
                       ig.project_id AS projectId,
                       ps.updated_by AS updatedBy,
                       ps.first_name AS firstName,
                       ps.last_name AS lastName,
                       CONVERT(DATE, NULL) AS workStartDate,
                       CONVERT(DATE, NULL) AS workEndDate,
                       YEAR(ps.pay_date) AS taxYear,
                       ps.net_amount AS checkAmount,
                       0.00 AS checkGross,
                       iif(pp.payment_status = ''V'', ''true'', ''false'') AS isVoided,
                       ps.eor_employee_id AS employeeId,
                       ps.pay_sheet_id AS paySheetId,
                       iif (pp.payment_status IS NULL , '''', pp.payment_status)  AS checkStatus,
                       tca.production_company_name AS prodcoName,
                       proj.proj_name AS projectTitle,
                       CONVERT(DATE, NULL) AS weekEndingDate,
					   ps.File_Reference_Id AS fileRefId,
					   ps.Fms_File_Uploaded_On,
					   ps.Is_Override AS isOverride,
					   CASE WHEN ps.Is_Do_Not_Display_Checks=1 THEN 0 
					        WHEN pb.Batch_Type=''Adjustment'' AND ps.Net_Amount=0 THEN 0 ELSE 1 END Is_Display_Check,
					   ps.ECAD AS Check_Effective_Date,
					   ig.Is_Sent_To_Accounting AS isSentToGL,
					   ISNULL(proj.project_org_id,0) AS projectOrgId,
					   ISNULL(cl.client_org_id,0) AS clientOrgId,
					   iif(cl.Client_Parent_Id=cl.Client_Id,null,cl.client_parent_id) as parentClientId,
					   CONCAT(COALESCE(cl.client_name, ''''),IIF(cl.Client_Name IS NULL,'''','' - ''), COALESCE(cl.am_customer_num, '''')) AS clientName,
					   iif(cl.Client_Parent_Id=cl.Client_Id,null,cl.parent_client_org_id) as parentClientOrgId,
					   iif(cl.Client_Parent_Id=cl.Client_Id,null,CONCAT(COALESCE(pcl.Client_Name, ''''), IIF(pcl.Client_Name IS NULL,'''','' - ''), COALESCE(pcl.am_customer_num, ''''))) AS parentClientName,
					   tch.Batch_Id as batchId
            FROM       CapsPay.Pr_Invoice_Group ig
            INNER JOIN CapsPay.Ps_Pay_Sheet AS ps ON ps.invoice_group_id = ig.invoice_group_id
            INNER JOIN CapsPay.Ps_Payment pp ON ps.pay_sheet_id = pp.pay_sheet_id
            INNER JOIN CapsPay.Cl_Project AS proj ON ig.project_id = proj.project_id
            INNER JOIN CapsPay.Cl_Client AS cl ON cl.client_id = proj.client_id
            left join capspay.cl_client as pcl on cl.client_parent_id=pcl.client_id and pcl.is_deleted=0
            LEFT JOIN CapsPay.Aa_Tca_Hierarchy AS tca ON tca.cc_prodco = cl.cc_prodco
			INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted=0
			INNER JOIN CapsPay.Pa_Batch pb ON pb.Batch_Id = tch.Batch_Id AND pb.Is_Deleted=0
            WHERE      ig.Is_Sent_To_Accounting = 1
                       AND ps.is_override = 1
                       AND ps.is_deleted = 0
                       AND ig.is_deleted = 0
                       AND pp.is_deleted = 0
					   AND ps.Pay_Date>=''12/05/2019''			   
					   AND ps.Check_Number IS NOT NULL
					   and ps.FMS_Upload_Initiated_On is null
					   AND ISNULL(pp.payment_status,'''')!=''V''
					   AND proj.project_org_id IS NOT NULL
					   AND cl.client_org_id IS NOT NULL
					   AND ((cl.Client_Parent_Id IS NOT NULL AND cl.Parent_Client_Org_Id IS NOT NULL) or (cl.Parent_Client_Org_Id IS NULL AND cl.Client_Parent_Id IS NULL))
					   ORDER BY payDate '+@orderby+' Offset 0 rows fetch next 1000 rows only';

					   PRINT @sql;
					   EXEC sp_executesql @sql;
        END;

		CREATE CLUSTERED INDEX IX_tempPaysheetId ON #tmp_results ([paysheetid]);

            UPDATE Rs
            SET    rs.workstartdate = a.work_start_date,
                   rs.workEndDate = a.work_end_date,
                   rs.weekEndingDate = DATEADD(DAY, 7 - DATEPART(WEEKDAY, a.work_end_date), a.work_end_date)
            FROM   #tmp_results rs
                   JOIN (SELECT res.paysheetid,
                                MIN(tcg.work_start_date) AS Work_Start_Date,
                                MAX(tcg.work_end_date) AS Work_End_Date
                         FROM   #tmp_results res
                         JOIN   CapsPay.Tc_Timecard_Header tch ON res.paysheetid = tch.pay_sheet_id
                                                                  AND tch.is_deleted = 0
                         JOIN   CapsPay.vw_tc_timecard_gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                                 AND tcg.is_deleted = 0
                         GROUP  BY
                          res.paysheetid) AS a ON a.paysheetid = rs.paysheetid;

			UPDATE #tmp_results
			SET weekEndingDate=paydate
			WHERE weekEndingDate IS NULL;

      SELECT tmp_tcg.pay_sheet_id AS pay_sheet_id,
             SUM(tmp_tcg.pay_amount) AS pay_amount
      INTO   #tmp_gross
      FROM   (SELECT     tcg.g_gross AS pay_amount,
                         res.paysheetid AS pay_sheet_id
              FROM       #tmp_results res
              INNER JOIN CapsPay.Tc_Timecard_Header tch (NOLOCK) ON res.paysheetid = tch.pay_sheet_id
                                                                    AND tch.is_deleted = 0
              JOIN       CapsPay.vw_tc_timecard_gross tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                          AND tcg.is_deleted = 0
              UNION ALL
              SELECT     tce.expense_amount AS pay_amount,
                         tch.pay_sheet_id
              FROM       #tmp_results res
              INNER JOIN CapsPay.Tc_Timecard_Header tch (NOLOCK) ON res.paysheetid = tch.pay_sheet_id
                                                                    AND tch.is_deleted = 0
              JOIN       CapsPay.vw_tc_expense tce (NOLOCK) ON tch.timecard_header_id = tce.timecard_header_id
                                                            AND tce.is_deleted = 0
              WHERE      isnull(tch.timecard_type_id, 0) != 5
              UNION ALL
              SELECT     tco.other_pay_total_gross AS pay_amount,
                         tch.pay_sheet_id
              FROM       #tmp_results res
              INNER JOIN CapsPay.Tc_Timecard_Header tch (NOLOCK) ON res.paysheetid = tch.pay_sheet_id
                                                                    AND tch.is_deleted = 0
              JOIN       CapsPay.vw_Tc_Other_Pay tco (NOLOCK) ON tch.timecard_header_id = tco.timecard_header_id
                                                              AND tco.is_deleted = 0
              WHERE      isnull(tch.timecard_type_id, 0) != 5) AS tmp_tcg
      GROUP  BY
        pay_sheet_id

      UPDATE Res
      SET    res.checkgross = tcg.pay_amount
      FROM   #tmp_results res
             INNER JOIN #tmp_gross tcg ON res.paysheetid = tcg.pay_sheet_id
		BEGIN TRY
			BEGIN TRAN updatepaysheet

			UPDATE CapsPay.Ps_Pay_Sheet
			SET FMS_Upload_Initiated_On=NULL
			WHERE DATEDIFF(HOUR,FMS_Upload_Initiated_On,GETDATE())>=2
			AND (File_Reference_Id IS NULL OR Is_Override=1);

			UPDATE ps SET FMS_Upload_Initiated_On=GETDATE()
			FROM #tmp_results t
			JOIN CapsPay.Ps_Pay_Sheet ps ON t.paysheetid=ps.Pay_Sheet_Id;

			COMMIT TRAN updatepaysheet;
		END TRY
		BEGIN CATCH
			ROLLBACK TRAN updatepaysheet;
		THROW;

		END CATCH
	  
      SELECT *
      FROM   #tmp_results
	  ORDER BY paydate DESC

      IF OBJECT_ID('tempdb..#tmp_results') IS NOT NULL
        DROP TABLE #tmp_results;

      IF OBJECT_ID('tempdb..#tmp_gross') IS NOT NULL
        DROP TABLE #tmp_gross;
  END;