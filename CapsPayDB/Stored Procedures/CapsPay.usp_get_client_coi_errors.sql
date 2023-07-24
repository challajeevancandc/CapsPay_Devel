SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [CapsPay].[usp_get_client_coi_errors]
(@P_Timecard_Header_Id BIGINT,
@P_Batch_Id BIGINT)
AS
  BEGIN
  
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	  BEGIN TRY
  
    DROP TABLE IF EXISTS #tmp_gross_lines
	CREATE TABLE #tmp_gross_lines
	(
		 [timecard_header_id] bigint,
		 [Work_Start_Date] date NULL,
		 [Work_End_Date] date NULL,
		 coiExpireEmailSent TINYINT 
     )
	  
	 INSERT INTO #tmp_gross_lines
	 (
	     timecard_header_id,
	     Work_Start_Date,
	     Work_End_Date,
	     coiExpireEmailSent
	 )
	 SELECT tch.Timecard_Header_Id,
	        tcg.Work_Start_Date,
	        tcg.Work_End_Date,
	        0 AS coiExpireEmailSent
     FROM Capspay.Tc_Timecard_Header tch 
     INNER JOIN CapsPay.vw_tc_timecard_gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                     AND tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                     AND tcg.is_deleted = 0    
     WHERE  tch.is_deleted = 0
			AND tch.Timecard_Header_Id=@P_Timecard_Header_Id
                          
   --Expenses

	  INSERT INTO #tmp_gross_lines
	  (
	      timecard_header_id,
	      Work_Start_Date,
	      Work_End_Date,
	      coiExpireEmailSent
	  )
        SELECT tch.Timecard_Header_Id,
		       tce.Expense_Date AS Work_Start_Date,
		       tce.Expense_Date AS Work_End_Date,
		       0 AS coiExpireEmailSent
        FROM Capspay.Tc_Timecard_Header tch
        INNER JOIN CapsPay.vw_tc_expense tce ON tce.timecard_header_id = tch.timecard_header_id
                     AND tce.is_deleted = 0
        WHERE  TCH.is_deleted = 0
			  AND tch.Timecard_Header_Id=@P_Timecard_Header_Id
   --Other Pay
	INSERT INTO #tmp_gross_lines
	(
	    timecard_header_id,
	    Work_Start_Date,
	    Work_End_Date,
	    coiExpireEmailSent
	)
	SELECT tch.Timecard_Header_Id,
			tco.Other_Pay_Date AS Work_Start_Date,
			tco.Other_Pay_Date AS  Work_End_Date,
			0 AS coiExpireEmailSent
         FROM     Capspay.Tc_Timecard_Header tch 
       INNER JOIN CapsPay.vw_Tc_Other_Pay tco ON tco.timecard_header_id = tch.timecard_header_id
                  AND tco.is_deleted = 0
       WHERE tch.Is_Deleted=0
			AND tch.Timecard_Header_Id=@P_Timecard_Header_Id 
		  
	UPDATE tcg
		  SET tcg.coiExpireEmailSent=1
	FROM #tmp_gross_lines tcg
		   WHERE EXISTS(
		           SELECT 1
		           FROM CapsPay.Tc_Timecard_Header tch
			       WHERE tch.Batch_Id=@P_Batch_Id
			       AND tch.COI_Expire_Email_sent_on IS NOT NULL
		   )
		 DROP TABLE IF EXISTS #tmpresult
		 CREATE TABLE #tmpresult
		 (
		 batchId BIGINT,
		 timecardHeaderId BIGINT,
		 coiWarningMsg VARCHAR(8000),
		 coiExpireEmailSent TINYINT,
		 amCustomerNum VARCHAR(15)
		 )
		   INSERT INTO #tmpresult
		   (
		       batchId,
		       timecardHeaderId,
		       coiWarningMsg,
		       coiExpireEmailSent,
			   amCustomerNum
		   )
		   SELECT * FROM 
		   (SELECT  DISTINCT   tch.Batch_Id,
				   tch.Timecard_Header_Id,
                   'Client COI is expired and an email was sent to client services' AS coiWarningMsg,
                   tcg.coiExpireEmailSent  AS coiExpireEmailSent ,
				   cl.Am_Customer_Num AS amCustomerNum
           FROM Capspay.Tc_Timecard_Header tch 
           INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                             AND pb.is_deleted = 0
           INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                 AND proj.is_deleted = 0
           INNER JOIN Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                              AND cl.is_deleted = 0
           INNER JOIN CapsPay.Cl_Client_Coi coi ON coi.client_id = cl.client_id
                                                   AND coi.is_deleted = 0
           INNER JOIN #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
           WHERE tch.is_deleted = 0
                   AND tch.Timecard_Header_Id=@P_Timecard_Header_Id
                   AND (coi.is_gl_expiration = 1)
                   AND NOT EXISTS (SELECT 1
                                   FROM   CapsPay.Cl_Client_Coi icoi
                                   WHERE  icoi.client_id = cl.client_id
                                          AND icoi.is_deleted = 0
                                          AND (icoi.is_gl_expiration = 1
                                        AND (tcg.work_start_date BETWEEN COALESCE(icoi.gl_expiration_start_date, '1900-01-01') AND COALESCE(icoi.gl_expiration_date, '2099-12-31')
                                              AND tcg.work_end_date BETWEEN COALESCE(icoi.gl_expiration_start_date, '1900-01-01') AND COALESCE(icoi.gl_expiration_date, '2099-12-31'))))
           UNION ALL
           SELECT DISTINCT tch.Batch_Id,
					tch.Timecard_Header_Id, 
                    'Client COI is expired and an email was sent to client services' AS coiWarningMsg,
                    TCG.coiExpireEmailSent AS coiExpireEmailSent,
					cl.Am_Customer_Num AS amCustomerNum
           FROM     Capspay.Tc_Timecard_Header tch 
           INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                             AND pb.is_deleted = 0
           INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                 AND proj.is_deleted = 0
           INNER JOIN Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                              AND cl.is_deleted = 0
           INNER JOIN CapsPay.Cl_Client_Coi coi ON coi.client_id = cl.client_id
                                                   AND coi.is_deleted = 0
           INNER JOIN #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
           WHERE      tch.is_deleted = 0
                      AND tch.Timecard_Header_Id=@P_Timecard_Header_Id
                      AND (coi.is_auto_expiration = 1)
                      AND NOT EXISTS (SELECT 1
                                      FROM   CapsPay.Cl_Client_Coi icoi
                                      WHERE  icoi.client_id = cl.client_id
                                             AND icoi.is_deleted = 0
                                             AND (icoi.is_auto_expiration = 1
                                                  AND (tcg.work_start_date BETWEEN COALESCE(icoi.auto_expiration_start_date, '1900-01-01') AND COALESCE(icoi.auto_expiration_date, '2099-12-31')
                                                        AND tcg.work_end_date BETWEEN COALESCE(icoi.auto_expiration_start_date, '1900-01-01') AND COALESCE(icoi.auto_expiration_date, '2099-12-31'))))
           UNION ALL
           SELECT     DISTINCT
                             tch.Batch_Id,
							 tch.Timecard_Header_Id,
                             'Client COI is expired and an email was sent to client services' AS coiWarningMsg,
                            tcg.coiExpireEmailSent AS coiExpireEmailSent,
							cl.Am_Customer_Num AS amCustomerNum
          FROM    Capspay.Tc_Timecard_Header tch
          INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                            AND pb.is_deleted = 0
          INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                AND proj.is_deleted = 0
          INNER JOIN Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                             AND cl.is_deleted = 0
          INNER JOIN CapsPay.Cl_Client_Coi coi ON coi.client_id = cl.client_id
                                                  AND coi.is_deleted = 0
          INNER JOIN #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
          WHERE      tch.is_deleted = 0
                     AND tch.Timecard_Header_Id=@P_Timecard_Header_Id
                     AND (coi.is_umbrella_expiration = 1)
                     AND NOT EXISTS (SELECT 1
                                     FROM   CapsPay.Cl_Client_Coi icoi
                                     WHERE  icoi.client_id = cl.client_id
                                            AND icoi.is_deleted = 0
                                            AND (icoi.is_umbrella_expiration = 1
                                                 AND (tcg.work_start_date BETWEEN COALESCE(icoi.umbrella_expiration_start_date, '1900-01-01') AND COALESCE(icoi.umbrella_expiration_date, '2099-12-31')
                                                       AND tcg.work_end_date BETWEEN COALESCE(icoi.umbrella_expiration_start_date, '1900-01-01') AND COALESCE(icoi.umbrella_expiration_date, '2099-12-31'))))
		  UNION ALL
		  SELECT     DISTINCT
                    tch.Batch_Id,
					tch.Timecard_Header_Id,
                    'Client COI is expired and an email was sent to client services' AS coiWarningMsg,
                    tcg.coiExpireEmailSent AS  coiExpireEmailSent,
					cl.Am_Customer_Num AS amCustomerNum
           FROM      Capspay.Tc_Timecard_Header tch
           INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                             AND pb.is_deleted = 0
           INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                 AND proj.is_deleted = 0
           INNER JOIN Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                              AND cl.is_deleted = 0
           INNER JOIN CapsPay.Cl_Client_Coi coi ON coi.client_id = cl.client_id
                                                   AND coi.is_deleted = 0
           INNER JOIN #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
           WHERE      tch.is_deleted = 0
                      AND tch.Timecard_Header_Id=@P_Timecard_Header_Id
                      AND (coi.is_wcomp_expiration = 1)
                      AND NOT EXISTS (SELECT 1
                                      FROM   CapsPay.Cl_Client_Coi icoi
                                      WHERE  icoi.client_id = cl.client_id
                                             AND icoi.is_deleted = 0
                                             AND (icoi.is_wcomp_expiration = 1
                                                  AND (tcg.work_start_date BETWEEN COALESCE(icoi.wcomp_expiration_start_date, '1900-01-01') AND COALESCE(icoi.wcomp_expiration_end_date, '2099-12-31')
                                                        AND tcg.work_end_date BETWEEN COALESCE(icoi.wcomp_expiration_start_date, '1900-01-01') AND COALESCE(icoi.wcomp_expiration_end_date, '2099-12-31'))
                                                 ))) AS a
     
	SELECT DISTINCT batchId,
		  timecardHeaderId,
		  coiWarningMsg,
		  coiExpireEmailSent,
		  amCustomerNum
	FROM #tmpresult
								
	  END TRY

      BEGIN CATCH
          THROW;
      END CATCH
	  END;
	  GO
      																	  
