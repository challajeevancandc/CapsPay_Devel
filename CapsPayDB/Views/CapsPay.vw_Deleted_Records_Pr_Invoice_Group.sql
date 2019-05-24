SET QUOTED_IDENTIFIER ON

GO

SET ANSI_NULLS ON

GO

CREATE VIEW [CapsPay].[vw_Deleted_Records_Pr_Invoice_Group]
AS
  SELECT ig.Invoice_Group_Id,Is_Deleted,Updated_On AS Last_Updated_On
  FROM   CapsPay.Pr_Invoice_Group ig WITH (NOLOCK)
  WHERE  ig.is_deleted >= 1
         AND ig.invoice_group_id NOT IN (SELECT invoice_group_id
                                         FROM   CapsPay.Ps_Pay_Sheet WITH (NOLOCK)
                                         WHERE  invoice_group_id IS NOT NULL
                                         UNION ALL
                                         SELECT invoice_group_id
                                         FROM   CapsPay.Pr_Invoice WITH (NOLOCK)
                                         WHERE  invoice_group_id IS NOT NULL
                                         UNION ALL
                                         SELECT invoice_group_id
                                         FROM   CapsPay.Aa_Bank_Check_Num_Audit WITH (NOLOCK)
                                         WHERE  invoice_group_id IS NOT NULL
                                         UNION ALL
                                         SELECT invoice_group_id
                                         FROM   CapsPay.Rp_Print_Audit WITH (NOLOCK)
                                         WHERE  invoice_group_id IS NOT NULL
                                         UNION ALL
                                         SELECT invoice_group_id
                                         FROM   CapsPay.Eo_Eor_Employee_Deduction WITH (NOLOCK)
                                         WHERE  invoice_group_id IS NOT NULL
                                         UNION ALL
                                         SELECT invoice_group_id
                                         FROM   CapsPay.Eo_Eor_Employee_Minor_Trust_Fund_Credit WITH (NOLOCK)
                                         WHERE  invoice_group_id IS NOT NULL
                                         UNION ALL
                                         SELECT invoice_group_id
                                         FROM   CapsPay.Eo_Eor_Employee_Garnishment_Credit WITH (NOLOCK)
                                         WHERE  invoice_group_id IS NOT NULL
                                         UNION ALL
                                         SELECT invoice_group_id
                                         FROM   CapsPay.Pr_Invoice_Messages WITH (NOLOCK)
                                         WHERE  invoice_group_id IS NOT NULL
                                         UNION ALL
                                         SELECT invoice_group_id
                                         FROM   CapsPay.Rp_Submit_Report_Audit WITH (NOLOCK)
                                         WHERE  invoice_group_id IS NOT NULL
                                         UNION ALL
                                         SELECT invoice_group_id
                                         FROM   CapsPay.Ps_Gtn_Messages WITH (NOLOCK)
                                         WHERE  invoice_group_id IS NOT NULL)

GO