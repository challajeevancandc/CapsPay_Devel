SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_get_batches_list] (@P_Client_Id      INT,
                                                   @P_Proj_Id        INT,
                                                   @P_Batch_Status   VARCHAR(15),
                                                   @P_Is_Client_User BIT)
AS
  BEGIN
  SET NOCOUNT ON;
  SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
  DROP TABLE IF EXISTS #batches;
      WITH Batch_notes_count(batchid, notes)
           AS (SELECT     Txt.parent_key AS Batchid,
                          COUNT(*) AS Notes
               FROM       Capspay.Su_Text txt
               INNER JOIN (SELECT DISTINCT
                                  batch_id,
                                  is_deleted,
                                  project_id
                           FROM   Capspay.Pa_Batch
					  WHERE Project_Id = @P_Proj_Id
                           ORDER BY Batch_id Offset 0 Rows FETCH Next 1000 Rows Only
                          ) Pb ON Pb.batch_id = Txt.parent_key
                                  AND Pb.is_deleted = 0
               JOIN       Capspay.Cl_Project Proj ON Proj.project_id = Pb.project_id
                                                     AND Proj.is_deleted = 0
               WHERE      Txt.is_deleted = 0
                          AND Txt.parent_table = 'BAT'
                          AND Proj.client_id = @P_Client_Id
               GROUP      BY
                Txt.parent_key)
      SELECT          Pb.batch_id AS Batchid,
                      Pb.batch_type AS Batchtype,
                      Pb.batch_description AS Batchdescription,
                      CASE
                        WHEN 0 = 1
                             AND Pb.is_rxd_from_client = 1
                             AND Pb.batch_status = 'Open' THEN
                          'Submitted'
					          	   WHEN @P_Is_Client_User =1 AND pb.Batch_Status LIKE '%-ING' THEN
						            'Submitted'
                        WHEN Ig.is_finalized IS NULL THEN
                          Pb.batch_status
                        WHEN Ig.is_finalized = 0 THEN
                          'Pre-Invoiced'
                        WHEN Ig.is_sent_to_accounting = 1 THEN
                          'Sent to GL'
						WHEN ig.is_ready_to_print =1 THEN
						'READY TO PRINT'
                        WHEN Ig.is_checks_printed = 1 THEN
                          'Invoiced-cp'
                        WHEN Ig.is_finalized = 1 THEN
                          'Invoiced'
                        ELSE
                          Ig.status
                      END AS Batchstatus,
                      format(Pb.work_start_date, 'yyyy-MM-dd') AS Workstartdate,
                      format(Pb.due_date, 'yyyy-MM-dd') AS Duedate,
                      format(isnull(Pb.created_on, '2001-01-01'), 'yyyy-MM-dd') AS Createdatetime,
                      Pb.location_id AS Locationid,
                      isnull(Pb.project_location_id, -1) AS Projectlocationid,
                      Pb.pay_date AS Paydate,
                      Pb.office_id AS Officeid,
                      Pb.is_waive_mp AS Iswaivemp,
                      Pb.is_use_french_hours AS Isusefrenchhours,
                      Pb.french_hours_day_1 AS Frenchhoursday1,
                      Pb.french_hours_day_2 AS Frenchhoursday2,
                      Pb.french_hours_day_3 AS Frenchhoursday3,
                      Pb.french_hours_day_4 AS Frenchhoursday4,
                      Pb.french_hours_day_5 AS Frenchhoursday5,
                      Pb.french_hours_day_6 AS Frenchhoursday6,
                      Pb.french_hours_day_7 AS Frenchhoursday7,
                      isnull(Pb.default_work_zone, '') AS Defaultworkzone,
                      isnull(Pb.is_default_on_prod, '0') AS Isdefaultonprod,
                      Pb.is_allow_premium_ot AS Isallowpremiumot,
                      Pb.is_ignore_premium_ot AS Isignorepremiumot,
                      Pb.is_allow_walking_meals AS Isallowwalkingmeals,
                      Pb.project_id AS Projectid,
                      Proj.proj_name AS Projectname,
                      Pb.is_deleted AS Deleted,
                      Pb.update_count AS Updatecount,
                      Pb.updated_by AS Updateuser,
                      0 AS Numcards,
                      isnull(Nt.notes, 0) AS Notes,
                      Psr.project_special_rule_id AS Projectspecialruleid,
                      Psr.project_special_rule AS Projectspecialrule,
                      Pb.is_suppress_reg_pay AS Issuppressregpay,
                      Pb.is_ignore_producers_week AS Isignoreproducersweek,
                      Pb.is_travel_at_ot_prem_rate AS Istravelatotpremrate,
                      isnull(Pb.invoice_office_id, '') AS Officeinvoiceid,
                      Pb.check_memo AS Checkmemo,
                      isnull(Cpjn.client_prod_job_num_id, 0) AS Clientproductionjobnumberid,
                      Pb.signatory_number AS Signatorynumber,
                      Pb.signatory_account AS Signatoryaccount,
                      isnull(Ig.is_check_numbers_assigned, 0) AS Checknumbersassigned,
                      isnull(Ig.is_checks_printed, 0) AS Checksprinted,
                      isnull(Ig.is_sent_to_accounting, 0) AS Senttoaccounting,
                      CASE
                        WHEN Pb.batch_type = 'Adjustment'
                              OR Pb.batch_type = 'Reissue-Checks' THEN
                          1
                        ELSE
                          0
                      END AS Isadjustment,
                      Pb.is_internal_use AS Isinternaluse,
                      isnull(Ofc.office_abrev, '') AS Officeabbreviation,
                      isnull(Pb.check_pay_period_override, '') AS Checkpayperiodoverride,
                      Usr.[user_id] AS Userid,
					  cusr.[user_id] AS createdBy,
                      Pb.updated_on AS Updatedatetime,
                      Pb.is_etc_batch AS Isetcbatch,
                      Pb.is_reviewed AS Isreviewed,
                      Pb.is_cfwt_exempt AS Iscfwtexempt,
					  format(Pb.Submitted_Date_Time, 'yyyy-MM-dd HH:mm:ss') AS submittedDate,
					  CASE
                        WHEN ofc.Office_Abrev = 'NY' THEN
                          format(DATEADD(HOUR, +3, CONVERT(DATETIME,CONCAT(CONVERT(DATE,pb.Arrival_Date_Time),' ',pb.Arrival_Time))), 'yyyy-MM-dd HH:mm:ss')
                        ELSE
                          format(pb.Arrival_Date_Time, 'yyyy-MM-dd HH:mm:ss')
                      END AS arrivalDate,
					  pb.Payroll_Soruce_Id AS payrollSourceId,
					  ps.Payroll_Source AS payrollSource,
					  pb.Is_Do_Not_Display_Checks AS isDoNotDisplayChecks,
					  pb.ECAD AS eCAD,
					  ig.Net_Amount AS netAmount,
					  IIF(ig.Status='Errored',1,0) AS isErrored,
					  pb.Is_Live_Checks_Only AS liveChecksOnly,
					  pb.Source AS source,
					  CASE
                       WHEN ofc.Office_Abrev = 'NY' THEN
					   FORMAT(DATEADD(HOUR, +3, CONVERT(DATETIME, pb.Arrival_Time)), 'HH:mm') 
					    ELSE
					     pb.Arrival_Time 
					  END AS arrivalTime,
					  IIF(pb.Due_Date IS NULL,1,0) AS isDueDateNull,
					  pb.Payroll_Input_Id AS payrollInputId,
                      pb.Report_Group_Id AS reportGroupId,
					  isnull(Pb.Is_Pay_Sheet_Per_Timecard, '0') AS isPaySheetPerTimecard,
					  inv.Invoice_Num as invoiceNum,
					  pb.Arrival_Method_Id as arrivalMethodId,
					  format(Pb.Check_Print_Date, 'yyyy-MM-dd') AS checkPrintDate,
					  isnull(Pb.Tax_Frequency, '') AS taxFrequency,
					  FORMAT(Pb.Client_Requested_CheckPrint_Date, 'yyyy-MM-dd') AS clientReqCheckPrintedDate,
					  ISNULL(pb.Is_Standard_Time, 0)  AS isStandardTime,
					  ISNULL(pb.Estimated_Gross, 0) AS estimatedGross,
					  ISNULL(pb.Expected_Timecard_Count, 0) AS expectedTimecardCount,
					  ISNULL(pb.Is_111_Line_Producer_OT_Approved, 0) AS is111LineProducerOtApproved,
					  ISNULL(pb.Is_111_MP_Approved, 0) AS is111MpApproved
					  INTO #batches
      FROM            Capspay.Pa_Batch pb
      LEFT JOIN       Capspay.Cl_Project_Special_Rule psr ON Pb.project_special_rule_id = Psr.project_special_rule_id
                                                             AND Psr.is_deleted = 0
      INNER JOIN      Capspay.Cl_Project proj ON Pb.project_id = Proj.project_id
                                                 AND Proj.is_deleted = 0
      LEFT OUTER JOIN Capspay.Cl_Client_Prod_Job_Num cpjn ON Cpjn.client_prod_job_num_id = Pb.client_prod_job_num_id
                                                             AND Cpjn.is_deleted = 0
      left JOIN      Capspay.Sys_Security_User usr ON Usr.security_user_id = Pb.updated_by
	  left JOIN   Capspay.Sys_Security_User cusr ON cusr.security_user_id =Pb.created_by
      --LEFT OUTER JOIN Batch_tc_count tc ON Tc.batch_id = Pb.batch_id
      LEFT OUTER JOIN Batch_notes_count nt ON Nt.batchid = Pb.batch_id
      LEFT OUTER JOIN Capspay.Pr_Invoice inv ON Pb.invoice_id = Inv.invoice_id
                                                AND Inv.is_deleted = 0
      LEFT OUTER JOIN Capspay.Pr_Invoice_Group ig ON Ig.invoice_group_id = Inv.invoice_group_id AND ig.Is_Deleted = 0
      LEFT OUTER JOIN Capspay.Ax_Office ofc ON Ofc.office_id = Pb.office_id AND ofc.Is_Deleted = 0
	  LEFT OUTER JOIN CapsPay.Payroll_Source ps ON ps.Payroll_Source_Id = pb.Payroll_Soruce_Id AND ps.Is_Deleted = 0
	  LEFT OUTER JOIN Capspay.Cl_Client clc WITH ( Nolock ) ON proj.client_id = clc.client_id AND (@P_Client_Id IS NULL OR clc.Client_Id=@P_Client_Id)
      WHERE           Pb.is_deleted = 0
                      AND Proj.client_id = @P_Client_Id
                      AND (@P_Proj_Id IS NULL
                            OR Pb.project_id = @P_Proj_Id)
                      AND (@P_Batch_Status IS NULL
                            OR @P_Batch_Status = CASE
                                                   WHEN Ig.is_finalized IS NULL AND @P_Is_Client_User =0 THEN
                                                      Pb.batch_status
													                         WHEN @P_Is_Client_User =1 AND pb.Batch_Status LIKE '%-ING' THEN
													                           'Submitted'
												                           WHEN @P_Is_Client_User =1 AND Ig.is_finalized IS NULL THEN
														                          Pb.batch_status
                                                   WHEN Ig.is_finalized = 0 THEN
                                                     'Pre-Invoiced'
                                                   WHEN Ig.is_sent_to_accounting = 1 THEN
                                                     'Sent to GL'
                                                   WHEN Ig.is_check_numbers_assigned = 1 THEN
                                                     'Invoiced-cp'
                                                   WHEN Ig.is_finalized = 1 THEN
                                                     'Invoiced'
                                                   ELSE
                                                     Ig.status
                                                 END)
                      AND (@P_Is_Client_User = 0
                            OR Pb.is_internal_use = 0)
		AND Pb.Batch_Status != 'Unclaimed'
  ORDER           BY
    Pb.Batch_id DESC Offset 0 Rows FETCH Next 1000 Rows ONLY
    
           ;WITH Batch_tc_count(batch_id, num_cards)
           AS (SELECT Tch.batch_id,
                      COUNT(*) AS Num_cards
               FROM   #batches pb
			   JOIN Capspay.Tc_Timecard_Header tch ON tch.Batch_Id = pb.Batchid
               WHERE  Tch.is_deleted = 0
               GROUP  BY
                Tch.batch_id)

				UPDATE pb SET pb.Numcards=tc.num_cards
				FROM #batches pb
				JOIN Batch_tc_count tc ON pb.Batchid=tc.batch_id

SELECT *
FROM #batches
ORDER BY Batchid DESC
  END

GO