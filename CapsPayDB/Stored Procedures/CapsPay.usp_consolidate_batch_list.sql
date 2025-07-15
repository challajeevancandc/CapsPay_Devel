
SET QUOTED_IDENTIFIER ON

GO

SET ANSI_NULLS ON

GO

CREATE PROCEDURE [CapsPay].[usp_consolidate_batch_list] (@P_Eor_Id                 TINYINT,
                                                         @P_Batch_Id               BIGINT,
                                                         @P_Office_Id              TINYINT,
                                                         @P_Client_Id              INT,
                                                         @P_Project_Id             INT,
                                                         @P_Parent_Client_Id       INT,
                                                         @P_Client_Billing_Pool_Id SMALLINT,
                                                         @P_User_Id                INT,
                                                         @P_Batch_Due_Date_From    DATE,
                                                         @P_Batch_Due_Date_To      DATE,
                                                         @P_Order_By               VARCHAR(100),
                                                         @P_Pageoffset             SMALLINT,
                                                         @P_Pagelimit              SMALLINT)
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      /*Consolidate Approved Batches List*/
      DECLARE @Sql NVARCHAR(4000);
	  DROP TABLE IF EXISTS #tmp_pre_result
      CREATE TABLE #tmp_pre_result
        (
           clientname          VARCHAR(100),
           clientid            INT,
           projectname         VARCHAR(100),
           projectid           INT,
           batchid             BIGINT,
           batchtype           VARCHAR(50),
           batchdescription    VARCHAR(500),
           batchstatus         VARCHAR(50),
           workstartdate       DATE,
           officeid            TINYINT,
           officeinvoiceid     TINYINT,
           officename          VARCHAR(100),
           clientparentid      INT,
           clientparentname    VARCHAR(100),
           clientbillingpoolid INT,
           billingpoolname     VARCHAR(100),
           updatecount         INT,
           wagebaseperclient   BIT,
           reportGroupId       INT,
		   isPaySheetPerTimecard BIT,
		   projectType         VARCHAR(30),
		   batchCheckPrintDate DATE	
        )

      INSERT INTO #tmp_pre_result
      SELECT     DISTINCT
                 Cl.client_name AS Clientname,
                 Cl.client_id AS Clientid,
                 Proj.proj_name AS Projectname,
                 Proj.project_id AS Projectid,
                 Pb.batch_id AS Batchid,
                 Pb.batch_type AS Batchtype,
                 Pb.batch_description AS Batchdescription,
                 Pb.batch_status AS Batchstatus,
                 FORMAT(Pb.work_start_date, 'MM/dd/yyyy') AS Workstartdate,
                 Pb.office_id AS Officeid,
                 ISNULL(Pb.invoice_office_id, Pb.office_id) AS Officeinvoiceid,
                 Ofc.office_abrev AS Officename,
                 Cl.client_parent_id AS Clientparentid,
                 CONCAT(Cl_parent.client_name, ' - ', Cl_parent.am_customer_num) AS Clientparentname,
                 Cl.client_billing_pool_id AS Clientbillingpoolid,
                 Billpool.pool_name AS Billingpoolname,
                 Pb.update_count AS Updatecount,
                 Cl.is_wage_base_per_client AS Wagebaseperclient,

                 pb.Report_Group_Id AS reportGroupId,				 
				 ISNULL(pb.is_pay_sheet_per_timecard,0) AS isPaySheetPerTimecard,
				 hgcon.Contract_Type AS projectType,
				 FORMAT(Pb.Check_Print_Date, 'MM/dd/yyyy') AS  batchCheckPrintDate
      FROM       Capspay.Pa_Batch pb
      INNER JOIN Capspay.Ax_Office ofc ON Ofc.office_id = Pb.office_id
                                          AND Ofc.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON Pb.project_id = Proj.project_id
                                            AND Proj.is_deleted = 0
 	  INNER JOIN CapsPay.Hg_Contract_Type hgcon
	  ON hgcon.Contract_Type_Id = proj.Contract_Type_Id
	  AND hgcon.Is_Deleted=0
      INNER JOIN Capspay.Cl_Client cl ON Proj.client_id = Cl.client_id
                                         AND Cl.is_deleted = 0
      LEFT JOIN  Capspay.Cl_Client cl_parent ON Cl_parent.client_id = Cl.client_parent_id
                                                AND Cl_parent.is_deleted = 0
      LEFT JOIN  Capspay.Cl_Client_Billing_Pool billPool ON Billpool.client_billing_pool_id = Cl.client_billing_pool_id
                                                            AND Billpool.is_deleted = 0
      WHERE      Pb.is_deleted = 0
                 AND Cl.eor_id = @P_Eor_Id
                 AND Pb.batch_status = 'Approved'
                 AND (@P_Client_Id IS NULL
                       OR Proj.client_id = @P_Client_Id)
                 AND (@P_Office_Id IS NULL
                       OR Pb.invoice_office_id = @P_Office_Id)
                 AND (@P_Project_Id IS NULL
                       OR Pb.project_id = @P_Project_Id)
                 AND (@P_Parent_Client_Id IS NULL
                       OR Cl.client_parent_id = @P_Parent_Client_Id)
                 AND (@P_Client_Billing_Pool_Id IS NULL
                       OR Cl.client_billing_pool_id = @P_Client_Billing_Pool_Id)
                 AND (@P_User_Id IS NULL
                       OR @P_User_Id = Pb.updated_by)
                 AND (@P_Batch_Due_Date_From IS NULL
                       OR Pb.due_date BETWEEN @P_Batch_Due_Date_From AND @P_Batch_Due_Date_To)

      DROP TABLE IF EXISTS #tmp_result
      SELECT TOP 0 *,
                   NULL AS offsetRecordCount,
                   '01-details' AS Detail_type
      INTO   #tmp_result
      FROM   #tmp_pre_result

      ALTER TABLE #tmp_result
        ADD id INT IDENTITY

      SET @P_Order_By = ISNULL(@P_Order_By, 'Projectname')
      SET @Sql = 'Insert Into #tmp_result Select *, null as offsetRecordCount,''01-details'' AS detail_type From #tmp_pre_result ORDER BY '
                 + @P_Order_By + ' OFFSET '
                 + CONVERT(VARCHAR, @P_Pageoffset)
                 + ' ROWS FETCH NEXT '
                 + CONVERT(VARCHAR, @P_Pagelimit)
                 + ' ROWS ONLY'

      EXEC sp_executesql
        @Sql

      INSERT INTO #tmp_result
      SELECT '' AS Clientname,
             0 AS Clientid,
             '' AS Projectname,
             0 AS Projectid,
			 '' AS projectType,
             0 AS Batchid,
             '' AS Batchtype,
             '' AS Batchdescription,
             '' AS Batchstatus,
             '' AS Workstartdate,
             0 AS Officeid,
             0 AS Officeinvoiceid,
             '' AS Officename,
             0 AS Clientparentid,
             '' AS Clientparentname,
             0 AS Clientbillingpoolid,
             '' AS Billingpoolname,
             0 AS Updatecount,
             0 AS Wagebaseperclient,
             COUNT(*) AS offsetRecordCount,
             0 AS reportGroupId,
			 '' batchCheckPrintDate,
			 0 AS isPaySheetPerTimecard,
             '02-Totals' AS Detail_type
      FROM   #tmp_pre_result

      BEGIN
          WITH Appr_batch_tc_count(batch_id, tc_count)
               AS (SELECT     Tch.batch_id,
                              COUNT(*) AS Tc_count
                   FROM       #tmp_pre_result tmp_batch
                   INNER JOIN Capspay.Tc_Timecard_Header tch ON tmp_batch.batchid = Tch.batch_id
                                                                AND Tch.is_deleted = 0
                   GROUP      BY
                    Tch.batch_id),
               --batch notes count
               Batch_notes_count(batch_id, nt_count)
               AS (SELECT     parent_key AS Batch_id,
                              COUNT(*) AS Notes
                   FROM       #tmp_pre_result tmp_batch
                   INNER JOIN Capspay.Su_Text txt ON tmp_batch.batchid = Txt.parent_key
                                                     AND Txt.is_deleted = 0
                                                     AND Txt.parent_table = 'BAT'
                   GROUP      BY
                    parent_key)
          --Result
          SELECT          *,
                          ISNULL(Atc.tc_count, 0) AS Nooftimecards,
                          ISNULL(Bnc.nt_count, 0) AS Notes
          FROM            #tmp_result tmpr
          LEFT OUTER JOIN Appr_batch_tc_count atc ON Atc.batch_id = tmpr.batchid
          LEFT OUTER JOIN Batch_notes_count bnc ON Bnc.batch_id = tmpr.batchid
          ORDER           BY
            id

          IF OBJECT_ID('tempdb..#tmp_result') IS NOT NULL
            DROP TABLE #tmp_result;

          IF OBJECT_ID('tempdb..#tmp_pre_result') IS NOT NULL
            DROP TABLE #tmp_pre_result;
      END
  END

GO 



