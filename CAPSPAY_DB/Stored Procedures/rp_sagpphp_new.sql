CREATE PROCEDURE [CapsPay].[rp_sagpphp_new] @P_Office_Id              TINYINT,
                                       @P_Client_Id              VARCHAR(Max),
                                       @P_Union_Local_Id         VARCHAR(Max),
                                       @P_Contract_Id            VARCHAR(Max),
                                       @P_Project_Id             VARCHAR(Max),
                                       @P_Client_Prod_Job_Num_Id VARCHAR(Max),
                                       @P_Invoice_From           BIGINT,
                                       @P_Invoice_To             BIGINT,
                                       @P_Batch_From             BIGINT,
                                       @P_Batch_To               BIGINT,
                                       @P_Invoicedate_From       DATE,
                                       @P_Invoicedate_To         DATE,
                                       @P_Checkdate_From         DATE,
                                       @P_Checkdate_To           DATE,
                                       @P_Period_End_Date        DATE,
                                       @P_Rptfmt                 VARCHAR(50),
                                       @P_User_Id                BIGINT,
                                       @P_Eor_Id                 TINYINT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @Sql NVARCHAR(Max);

      IF isnull(CONVERT(VARCHAR, @P_Eor_Id), '') = '' -- running from CR, not Application
        BEGIN
            SET @P_Office_Id = NULL
            SET @P_Client_Id = NULL
            SET @P_Union_Local_Id = NULL
            SET @P_Contract_Id = NULL
            SET @P_Project_Id = NULL
            SET @P_Client_Prod_Job_Num_Id = NULL
            SET @P_Invoice_From = NULL
            SET @P_Invoice_To = NULL
            SET @P_Batch_From = NULL
            SET @P_Batch_To = NULL
            SET @P_Invoicedate_From = '2013-02-01'
            SET @P_Invoicedate_To = '2013-03-31'
            SET @P_Checkdate_From = NULL
            SET @P_Checkdate_To = NULL
            SET @P_Period_End_Date = NULL
            --    SET pShowAdjustment = 1;    -- 0 - exclude, 1 - include (default), 2 - adjustments only
            SET @P_Eor_Id = 57 -- set to 57 when finished Dev - used for faster 'Database Verify'    
            SET @P_User_Id = 8
        END

      IF OBJECT_ID('tempdb..#tmp_client_prod_job_num_id') IS NOT NULL
        DROP TABLE #tmp_client_prod_job_num_id

      IF OBJECT_ID('tempdb..#tmp_union_id') IS NOT NULL
        DROP TABLE #tmp_union_id

      CREATE TABLE #tmp_client_prod_job_num_id
        (
           client_prod_job_num_id VARCHAR(100)
        )

      SET @Sql = 'INSERT INTO #tmp_Client_Prod_Job_Num_Id Select '''
                 + REPLACE(@P_Client_Prod_Job_Num_Id, ',', ''' UNION ALL Select ''')
                 + '''';

      EXEC sp_executesql
        @Sql

      /*Read union*/
      CREATE TABLE #tmp_union_id
        (
           union_local_id VARCHAR(20)
        );

      SET @Sql = 'INSERT INTO #tmp_union_id Select '''
                 + REPLACE(@P_Union_Local_Id, ',', ''' UNION ALL Select ''')
                 + '''';

      EXEC sp_executesql
        @Sql;

      SELECT     NULL AS Contribution_Report,
                 --NULL AS Hash_Totals,/*Tag*/
                 unContBenefit.union_code AS [Union],
                 CONVERT(DATE, GETDATE()) AS File_Date,
                 'CAPS' AS Payor_Name,
                 166245 AS Payor_ID,
                 NULL AS Payor_State,
                 --NULL AS Contract_Information,/*Tag*/
                 NULL AS Total_Signatories,
                 NULL AS Total_Projects,
                 NULL AS Total_Performers,
                 NULL AS Total_Number_Payments,
                 NULL AS Gross_Amount_Paid,
                 1 AS Total_Checks,
                 NULL AS Gross_Subject,
                 bg.benefit_group AS Signatory_Name,
                 cbg.benefit_grp_id AS Signatory_ID,
                 NULL AS Signatory_Employer_Type,
                 cont_type.contract_type AS [Contract],
                 NULL AS Subcontract,
                 NULL AS Contract_Year,
                 NULL AS Contract_Range,
                 --NULL AS Product_Information,/*Tag*/
                 proj.job_number AS Product_Number,
                 NULL AS ISAN,
                 NULL AS EIDR,
                 NULL AS SAG_ID,
                 proj.proj_name AS Title,
                 NULL AS Episode_Number,
                 NULL AS Episode_Title,
                 NULL AS Episode_Season,
                 NULL AS [Pilot/Presentation Status],
                 NULL AS TV_Type,
                 isnull(proj.principal_photo_start_date, pb.work_start_date) AS Principal_Photo_Date,
                 NULL AS Made_For,
                 NULL AS [Length],
                 ig.pay_date AS PPE,
                 NULL AS Session_Date_TV,
                 NULL AS Reuse_Date_TV,
                 NULL AS Market_Paid,
                 NULL AS PayTV_Initial_Exhibition,
                 NULL AS PayTV_Payment_Trigger_Date,
                 NULL AS Side_Letter,
                 --NULL AS Commercials_Information,/*Tag*/
                 NULL AS ADID,
                 NULL AS ISCI,
                 cl.client_name AS Sponsor,
                 NULL AS Sponsor_code,
                 NULL AS Product,
                 proj.job_number AS Product_Code,
                 proj.proj_name AS Commercial_Title,
                 NULL AS MSC,
                 ig.pay_date AS PPE,
                 isnull(proj.principal_photo_start_date, pb.work_start_date) AS Session_Date,
                 NULL AS Renegotiated_Date,
                 NULL AS Cycle_Period,
                 NULL AS Cycle_Period_Unit,
                 NULL AS Cycle_Begin,
                 NULL AS Cycle_End,
                 NULL AS First_Fixed,
                 NULL AS First_Air,
                 NULL AS Media_Code,
                 NULL AS Media_Type,
                 NULL AS Com_Length,
                 NULL AS Lift_ID,
                 NULL AS Lift_Length,
                 NULL AS Dub_Date,
                 NULL AS Major_Cities,
                 NULL AS Units,
                 NULL AS Units_Upgrade,
                 NULL AS Upgrade_Code,
                 NULL AS Film_Date,
                 NULL AS Film_City,
                 NULL AS Film_State,
                 NULL AS Film_Studio,
                 NULL AS Record_Date,
                 NULL AS Record_City,
                 NULL AS Record_State,
                 NULL AS Record_Studio,
                 NULL AS Addendum_State,
                 NULL AS Location_UK,
                 NULL AS Location_Ireland,
                 NULL AS Location_Europe,
                 NULL AS Location_Japan,
                 NULL AS Location_Asia,
                 NULL AS Location_World,
                 NULL AS Spanish,
                 NULL AS Use_Type,
                 NULL AS Use_Detail,
                 NULL AS Track_ID,
                 NULL AS Track_Length,
                 NULL AS ClassA_From,
                 NULL AS ClassA_To,
                 NULL AS From_Use,
                 NULL AS To_Use,
                 NULL AS ClassA_Number,
                 NULL AS ClassA_Date,
                 NULL AS Program_Code,
                 NULL AS [Program_Name],
                 NULL AS Network_Code,
                 NULL AS Cast_Lift,
                 NULL AS DMA_City_Code,
                 NULL AS DMA_City,
                 NULL AS Cable_Code,
                 NULL AS Cable_Name,
                 NULL AS Payroll_Taxes,
                 NULL AS Handling,
                 NULL AS Canadian_Tax,
                 NULL AS Estimate_Number,
                 NULL AS PO,
                 NULL AS AFM1,
                 NULL AS AFM2,
                 NULL AS Cast_Version,
                 NULL AS MultiTracking,
                 NULL AS Sweetening,
                 NULL AS Spots,
                 --NULL AS Performer_Information,/*Tag*/
                 ps.ssn AS Employee_Number,
                 ps.ssn AS SSN,
                 ps.first_name AS First_name,
                 ps.middle_initial AS Middle_Name,
                 ps.last_name AS Last_Name,
                 loc.fed_id AS Loan_Out_Number,
                 loc.corp_name AS Loan_Out_Name,
                 sched_occ.occ_code AS Performer_Type,
                 NULL AS Performer_Category,
                 NULL AS Camera_Code,
                 NULL AS Use_From,
                 NULL AS Use_To,
                 NULL AS Minor,
                 NULL AS State_Code,
                 NULL AS Local_Code,
                 NULL AS Agent_Code,
                 NULL AS Beneficiary_Name,
                 NULL AS Beneficiary_ID,
                 NULL AS Beneficiary_Entity_Name,
                 NULL AS Beneficiary_Entity_Number,
                 NULL AS MSC,
                 --NULL AS Payment_Information,/*Tag*/
                 inv.invoice_num AS Invoice_Number,
                 ig.pay_date AS Invoice_Date,
                 NULL AS Invoice_Type,
                 NULL AS Credit_Invoice,
                 NULL AS Invoice_Comments,
                 NULL AS Apply,
                 NULL AS [Include],
                 NULL AS Hours_Worked,
                 NULL AS Days_Worked,
                 NULL AS Payment_Code,
                 NULL AS Payment_Description,
                 NULL AS Number_Tags,
                 '1' AS Payment_Type,
                 '3' AS Activity_Code,
                 tcf.fringe_quantity AS Wages,
                 NULL AS Misc_Amount,
                 NULL AS Percentage_Over_Scale,
                 NULL AS Subject_to_PH,
                 NULL AS PH_Contrib,
                 NULL AS Contrib_Percent,
                 NULL AS Pension_Contrib,
                 NULL AS Pension_Percent,
                 NULL AS Health_Contrib,
                 NULL AS Health_Percent,
                 NULL AS IAC_Contrib,
                 NULL AS IAC_Percent,
                 NULL AS AMF_Contrib,
                 NULL AS AMF_Percent,
                 NULL AS LD_Percent,
                 NULL AS LD_Amount
      FROM       Capspay.Pr_Invoice_Group ig
      INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                        AND pb.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Tc_Fringe tcf ON tcf.timecard_header_id = tch.timecard_header_id
                                          AND tcf.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                            AND ps.is_deleted = 0
      LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loc ON loc.eor_loan_out_corp_id = ps.eor_loan_out_corp_id
                                                     AND loc.is_deleted = 0
      INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = tcf.schedule_occupation_id
                                                             AND sched_occ.is_deleted = 0
      INNER JOIN Capspay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                              AND sched.is_deleted = 0
      INNER JOIN Capspay.Hg_Union_Contract uncont ON uncont.union_contract_id = sched.union_contract_id
                                                     AND uncont.is_deleted = 0
      INNER JOIN Capspay.Hg_Contract cont ON cont.contract_id = uncont.contract_id
                                             AND cont.is_deleted = 0
                                             AND (@P_Contract_Id IS NULL
                                                   OR (cont.contract_id IN (@P_Contract_Id)))
      INNER JOIN Capspay.Ax_Union_Local un ON un.union_local_id = uncont.union_local_id
                                              AND un.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                            AND proj.is_deleted = 0
                                            AND (@P_Project_Id IS NULL
                                                  OR (proj.project_id IN (@P_Project_Id)))
      INNER JOIN Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                         AND cl.is_deleted = 0
                                         AND (@P_Client_Id IS NULL
                                               OR (cl.client_id IN (@P_Client_Id)))
      LEFT JOIN  Capspay.Cl_Client_Benefit_Grp cbg ON cbg.client_id = cl.client_id
                                                      AND cbg.is_deleted = 0
      LEFT JOIN  Capspay.Cc_Benefit_Group bg ON bg.benefit_group_id = cbg.benefit_group_id
                                                AND bg.is_deleted = 0
      INNER JOIN Capspay.Hg_Contract_Type cont_type ON cont_type.contract_type_id = cont.contract_type_id
                                                       AND cont_type.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Type tt ON tt.timecard_type_id = tch.timecard_type_id
                                                AND tt.is_deleted = 0
      LEFT JOIN  Capspay.Hg_Union_Contract_Benefit_Group unContBenefit ON unCont.union_contract_id = unContBenefit.union_contract_id
                                                                          AND unContBenefit.is_deleted = 0
                                                                          AND unContBenefit.benefit_group_id = (SELECT TOP(1) benefit_group_id
                                                                                                                FROM   Capspay.Cc_Benefit_Group
                                                                                                                WHERE  benefit_group = 'SAGPPHP'
                                                                                                                       AND is_deleted = 0)
      INNER JOIN Capspay.Ax_Office ofc ON ofc.office_id = ig.office_id
                                          AND ofc.is_deleted = 0
      WHERE      ig.is_deleted = 0
                 AND ig.eor_id = @P_Eor_Id
                 AND (@P_Office_Id IS NULL
                       OR ofc.office_id = @P_Office_Id)
                 AND (@P_Client_Id IS NULL
                       OR (cl.client_id IN (@P_Client_Id)))
                 AND (@P_Contract_Id IS NULL
                       OR (cont.contract_id IN (@P_Contract_Id)))
                 AND (@P_Union_Local_Id IS NULL
                       OR (un.union_id IN (SELECT *
                                           FROM   #tmp_union_id)))
                 AND (@P_Project_Id IS NULL
                       OR (proj.project_id IN (@P_Project_Id)))
                 AND (@P_Client_Prod_Job_Num_Id IS NULL
                       OR (proj.job_number IN (SELECT *
                                               FROM   #tmp_client_prod_job_num_id)))
                 AND (@P_Invoice_From IS NULL
                       OR (inv.invoice_num >= @P_Invoice_From
                           AND inv.invoice_num <= @P_Invoice_To))
                 AND (@P_Batch_From IS NULL
                       OR (tch.batch_id >= @P_Batch_From
                           AND tch.batch_id <= @P_Batch_To))
                 AND (@P_Invoicedate_From IS NULL
                       OR (ig.pay_date >= @P_Invoicedate_From
                           AND ig.pay_date <= @P_Invoicedate_To))
                 AND (@P_Checkdate_From IS NULL
                       OR (ps.pay_date >= @P_Checkdate_From
                           AND ps.pay_date <= @P_Checkdate_To))
                 AND ig.is_sent_to_accounting = 1
                 AND (cont.contract_name LIKE '%SAG%'
                       OR un.union_id LIKE '%SAG%'
                       OR un.description LIKE '%SAG%')

      IF OBJECT_ID('tempdb..#tmp_client_prod_job_num_id') IS NOT NULL
        DROP TABLE #tmp_client_prod_job_num_id

      IF OBJECT_ID('tempdb..#tmp_union_id') IS NOT NULL
        DROP TABLE #tmp_union_id
  END 
