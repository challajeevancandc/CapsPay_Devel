SET Quoted_identifier ON

Go

SET Ansi_nulls ON

Go

CREATE PROCEDURE [CapsPay].[rp_mpiphp_validation_report] @P_Check_Date_From DATE,
                                                         @P_Check_Date_To   DATE,
                                                         @P_Rpt_Fmt         VARCHAR(50),
                                                         @P_User_Id         INT,
                                                         @P_Eor_Id          TINYINT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      --  ---------------------------------
      --  check parameters/variables
      --  ---------------------------------
      DECLARE @V_Field_Delimiter VARCHAR(2)

      SET @V_Field_Delimiter = ','

      CREATE TABLE #mpiphp_file
        (
           ernumber    VARCHAR(56),
           clientname  VARCHAR(200),
           tid         VARCHAR(10),
           projectname VARCHAR(100),
           batchid     VARCHAR(20),
           rate_group  VARCHAR(20)
        )

      INSERT INTO #mpiphp_file
                  (ernumber,
                   clientname,
                   tid,
                   projectname,
                   batchid,
                   rate_group)
      VALUES      ( 'ER #',-- erNumber - 
                    'Client Id',-- clientName - varchar(100)
                    'TID',-- tid - 
                    'Project Name',-- projectName - varchar(45)
                    'Batch',-- batchId - bigint
                    'Rate Group' );

      INSERT INTO #mpiphp_file
      SELECT     isnull(cl_benefit_gp.benefit_grp_id, '') AS erNumber,
                 cl.client_name AS clientName,
                 '' AS tid,
                 proj.proj_name AS projectName,
                 MAX(concat(pb.batch_id, '')) AS batchId,
                 isnull(hucg.rate_group, '') AS rate_group
      FROM       Capspay.Cl_Client cl
      INNER JOIN Capspay.Cl_Project proj ON proj.client_id = cl.client_id
      INNER JOIN Capspay.Pr_Invoice_Group ig ON ig.client_id = cl.client_id
                                                AND ig.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch pb ON pb.project_id = proj.project_id
                                        AND pb.invoice_id = inv.invoice_id
                                        AND pb.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Tc_Fringe billing ON tch.timecard_header_id = billing.timecard_header_id
                                              AND billing.is_deleted = 0
      INNER JOIN Capspay.Fr_Fringe_Line frLine ON billing.fr_fringe_line_id = frLine.fr_fringe_line_id AND frLine.Is_Info_Only=0
      INNER JOIN Capspay.Fr_Fringe_Type frType ON frLine.fr_fringe_type_id = frType.fr_fringe_type_id
                                                  AND frType.fringe_sub_type LIKE '%IAP%'
      INNER JOIN Capspay.Hg_Contract cont ON cont.contract_id = tch.contract_id
      INNER JOIN Capspay.Hg_Union_Contract un_cont ON un_cont.contract_id = cont.contract_id
      INNER JOIN Capspay.Hg_Union_Contract_Benefit_Group hucg ON hucg.union_contract_id = un_cont.union_contract_id
                                                                 AND hucg.benefit_group_id = 1
      INNER JOIN Capspay.Cl_Client_Benefit_Grp cl_benefit_gp ON cl_benefit_gp.client_id = cl.client_id
                                                                AND cl_benefit_gp.benefit_group_id = 1
                                                                AND cl_benefit_gp.is_deleted = 0
      LEFT JOIN  Capspay.Cl_Project_Benefit_Grp proj_benefit_gp ON proj_benefit_gp.project_id = proj.project_id
                                                                   AND proj_benefit_gp.is_deleted = 0
                                                                   AND proj_benefit_gp.benefit_group_id = 1
      WHERE      cl.is_deleted = 0
                 AND proj.is_deleted = 0
                 AND ig.is_deleted = 0
                 AND pb.is_deleted = 0
                 AND ig.is_sent_to_accounting = 1
                 AND proj_benefit_gp.project_benefit_grp_id IS NULL
                 AND ig.eor_id = @P_Eor_Id
                 AND (@P_Check_Date_From IS NULL
                       OR (ig.pay_date >= @P_Check_Date_From
                           AND ig.pay_date <= @P_Check_Date_To))
      GROUP      BY
        isnull(cl_benefit_gp.benefit_grp_id, ''),
        cl.client_name,
        proj.proj_name,
        isnull(hucg.rate_group, ''),
        hucg.benefit_group_id;

      SELECT concat(t1.rate_group, @V_Field_Delimiter, t1.ernumber, @V_Field_Delimiter, REPLACE(t1.clientname, ',', ' '), @V_Field_Delimiter, t1.tid, @V_Field_Delimiter,
             REPLACE(t1.projectname, ',', ' '),
                    @V_Field_Delimiter, t1.batchid)
      FROM   #mpiphp_file t1
      WHERE  isnull(t1.rate_group, '') != '';
  END

Go 
