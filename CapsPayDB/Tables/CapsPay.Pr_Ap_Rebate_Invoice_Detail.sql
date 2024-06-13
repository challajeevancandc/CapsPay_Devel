CREATE TABLE [CapsPay].[Pr_Ap_Rebate_Invoice_Detail]
(
	[Ap_Rebate_Invoice_Detail_Id]      [bigint] IDENTITY(1,1) NOT FOR REPLICATION NOT NULL,
	[Ap_Rebate_Invoice_Id]			  [bigint] NULL,
    [accountmate_db]                   [VARCHAR](45) NULL,
    [invoice_num]                      [CHAR](10) NULL,
	[pay_date]                         [DATE] NULL,
    [ar_date]                          [DATETIME] NULL,
    [min_work_date]                    [DATETIME] NULL,
    [max_work_date]                    [DATETIME] NULL,
    [cc_prodco]                        [VARCHAR] (10) NULL,
    [cc_project]                       [VARCHAR] (10) NULL,
    [am_customer_num]                  [CHAR](15) NULL,
    [invoice_group]                    [INT] NULL,
    [batch]                            [BIGINT] NULL,
    [proj_name]                        [VARCHAR](45) NULL,
    [client_name]                      [VARCHAR](100) NULL,
    [remit_process_center_name]        [CHAR](45) NULL,
    [client_type]                      [CHAR](20) NULL,
    [type]                             [CHAR](20) NULL,
    [employee_name]                    [VARCHAR](100) NULL,
    [ssn]                              [VARCHAR](11) NULL,
    [amount]                           [DECIMAL](18, 2) NULL,
    [vendor_no]                        [VARCHAR] (15) NULL,
    [vendor_name]                      [VARCHAR] (50) NULL,
    [vendor_no2]                       [VARCHAR] (30) NULL,
    [vendor_name2]                     [VARCHAR] (50) NULL,
    [additional_info]                  [CHAR](50) NULL,
    [state]                            [CHAR](15) NULL,
    [lia_gl_acct]                      [CHAR](30) NULL,
    [exp_gl_acct]                      [CHAR](30) NULL,
    [eor_id]                           INT NULL,
    [invoice_group_id]                 BIGINT NULL,
    [pay_sheet_id]                     BIGINT NULL,
    [eor_employee_id]                  BIGINT NULL,
    [check_number]                     BIGINT NULL,
    [timecard_header_id]               BIGINT NULL,
    [timecard_deduction_id]            BIGINT NULL,
    [ps_deduction_id]                  BIGINT NULL,
    [ps_eor_tax_id]                    BIGINT NULL,
    [timecard_billing_tax_id]          BIGINT NULL,
    [timecard_billing_deduction_id]    BIGINT NULL,
    [timecard_billing_workers_comp_id] BIGINT NULL,
    [eor_employee_minor_trust_fund_id] BIGINT NULL,
    [eor_employee_garnishment_id]      BIGINT NULL,
    [eor_employee_deduction_id]        BIGINT NULL,
    [tc_fringe_id]                     BIGINT NULL,
    [invoice_id]                       BIGINT NULL,
	[project_id]					      BIGINT NULL,
	[idproduct_line]					  BIGINT NULL,
	[product_line]					  [VARCHAR] (10) NULL,
	[acct_mask]						  [VARCHAR] (30) NULL,
    [item_type]						  [VARCHAR] (50) NULL,
	[Pay_Code]						  [VARCHAR] (50) NULL,
	[Rebate]                           DECIMAL (16, 2) NULL,
	[Pay_Code_Type]                    [VARCHAR](20) NULL,
	[AP_Invoice_Id]                    [BIGINT] NULL,
	[AP_Invoice_Row_Number]            [BIGINT] NULL,
	[AP_Invoice_Detail_Line_Id]        [BIGINT] NULL,
	[Is_Deleted]						  [bit] NULL,
	[Created_By]						  [int] NULL,
	[Created_On]						  [datetime] NULL,
	[Updated_By]						  [int] NULL,
	[Updated_On]					      [datetime] NULL
);
GO
ALTER TABLE [CapsPay].[Pr_AP_Rebate_Invoice_Detail] ADD CONSTRAINT [PK_PR_AP_Rebate_Invoice_Detail] PRIMARY KEY CLUSTERED  ([Ap_Rebate_Invoice_Detail_Id]) ON [PRIMARY]
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Pr_Ap_Rebate_Invoice_Detail]
ON [CapsPay].[Pr_Ap_Rebate_Invoice_Detail]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Pr_Ap_Rebate_Invoice_Detail
    (
        Ap_Rebate_Invoice_Detail_Id,
        Ap_Rebate_Invoice_Id,
        accountmate_db,
        invoice_num,
        pay_date,
        ar_date,
        min_work_date,
        max_work_date,
        cc_prodco,
        cc_project,
        am_customer_num,
        invoice_group,
        batch,
        proj_name,
        client_name,
        remit_process_center_name,
        client_type,
        type,
        employee_name,
        ssn,
        amount,
        vendor_no,
        vendor_name,
        vendor_no2,
        vendor_name2,
        additional_info,
        state,
        lia_gl_acct,
        exp_gl_acct,
        eor_id,
        invoice_group_id,
        pay_sheet_id,
        eor_employee_id,
        check_number,
        timecard_header_id,
        timecard_deduction_id,
        ps_deduction_id,
        ps_eor_tax_id,
        timecard_billing_tax_id,
        timecard_billing_deduction_id,
        timecard_billing_workers_comp_id,
        eor_employee_minor_trust_fund_id,
        eor_employee_garnishment_id,
        eor_employee_deduction_id,
        tc_fringe_id,
        invoice_id,
        project_id,
        idproduct_line,
        product_line,
        acct_mask,
        item_type,
        Pay_Code,
        Rebate,
        Pay_Code_Type,
        AP_Invoice_Id,
        AP_Invoice_Row_Number,
        AP_Invoice_Detail_Line_Id,
        Is_Deleted,
        Created_By,
        Created_On,
        Updated_By,
        Updated_On
    )
    SELECT dd.Ap_Rebate_Invoice_Detail_Id,
           dd.Ap_Rebate_Invoice_Id,
           dd.accountmate_db,
           dd.invoice_num,
           dd.pay_date,
           dd.ar_date,
           dd.min_work_date,
           dd.max_work_date,
           dd.cc_prodco,
           dd.cc_project,
           dd.am_customer_num,
           dd.invoice_group,
           dd.batch,
           dd.proj_name,
           dd.client_name,
           dd.remit_process_center_name,
           dd.client_type,
           dd.type,
           dd.employee_name,
           dd.ssn,
           dd.amount,
           dd.vendor_no,
           dd.vendor_name,
           dd.vendor_no2,
           dd.vendor_name2,
           dd.additional_info,
           dd.state,
           dd.lia_gl_acct,
           dd.exp_gl_acct,
           dd.eor_id,
           dd.invoice_group_id,
           dd.pay_sheet_id,
           dd.eor_employee_id,
           dd.check_number,
           dd.timecard_header_id,
           dd.timecard_deduction_id,
           dd.ps_deduction_id,
           dd.ps_eor_tax_id,
           dd.timecard_billing_tax_id,
           dd.timecard_billing_deduction_id,
           dd.timecard_billing_workers_comp_id,
           dd.eor_employee_minor_trust_fund_id,
           dd.eor_employee_garnishment_id,
           dd.eor_employee_deduction_id,
           dd.tc_fringe_id,
           dd.invoice_id,
           dd.project_id,
           dd.idproduct_line,
           dd.product_line,
           dd.acct_mask,
           dd.item_type,
           dd.Pay_Code,
           dd.Rebate,
           dd.Pay_Code_Type,
           dd.AP_Invoice_Id,
           dd.AP_Invoice_Row_Number,
           dd.AP_Invoice_Detail_Line_Id,
           dd.Is_Deleted,
           dd.Created_By,
           dd.Created_On,
           dd.Updated_By,
           dd.Updated_On
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Ap_Rebate_Invoice_Detail_Id = dd.Ap_Rebate_Invoice_Detail_Id
    WHERE (
              ISNULL(id.Ap_Rebate_Invoice_Id, 0) != ISNULL(dd.Ap_Rebate_Invoice_Id, 0)
              OR ISNULL(id.accountmate_db, '') != ISNULL(dd.accountmate_db, '')
              OR ISNULL(id.invoice_num, '') != ISNULL(dd.invoice_num, '')
              OR ISNULL(id.pay_date, '') != ISNULL(dd.pay_date, '')
              OR ISNULL(id.ar_date, '') != ISNULL(dd.ar_date, '')
              OR ISNULL(id.min_work_date, '') != ISNULL(dd.min_work_date, '')
              OR ISNULL(id.max_work_date, '') != ISNULL(dd.max_work_date, '')
              OR ISNULL(id.cc_prodco, '') != ISNULL(dd.cc_prodco, '')
              OR ISNULL(id.cc_project, '') != ISNULL(dd.cc_project, '')
              OR ISNULL(id.am_customer_num, '') != ISNULL(dd.am_customer_num, '')
              OR ISNULL(id.invoice_group, 0) != ISNULL(dd.invoice_group, 0)
              OR ISNULL(id.batch, 0) != ISNULL(dd.batch, 0)
              OR ISNULL(id.proj_name, '') != ISNULL(dd.proj_name, '')
              OR ISNULL(id.client_name, '') != ISNULL(dd.client_name, '')
              OR ISNULL(id.remit_process_center_name, '') != ISNULL(dd.remit_process_center_name, '')
              OR ISNULL(id.client_type, '') != ISNULL(dd.client_type, '')
              OR ISNULL(id.type, '') != ISNULL(dd.type, '')
              OR ISNULL(id.employee_name, '') != ISNULL(dd.employee_name, '')
              OR ISNULL(id.ssn, '') != ISNULL(dd.ssn, '')
              OR ISNULL(id.amount, 0) != ISNULL(dd.amount, 0)
              OR ISNULL(id.vendor_no, '') != ISNULL(dd.vendor_no, '')
              OR ISNULL(id.vendor_name, '') != ISNULL(dd.vendor_name, '')
              OR ISNULL(id.vendor_no2, '') != ISNULL(dd.vendor_no2, '')
              OR ISNULL(id.vendor_name2, '') != ISNULL(dd.vendor_name2, '')
              OR ISNULL(id.additional_info, '') != ISNULL(dd.additional_info, '')
              OR ISNULL(id.state, '') != ISNULL(dd.state, '')
              OR ISNULL(id.lia_gl_acct, '') != ISNULL(dd.lia_gl_acct, '')
              OR ISNULL(id.exp_gl_acct, '') != ISNULL(dd.exp_gl_acct, '')
              OR ISNULL(id.eor_id, 0) != ISNULL(dd.eor_id, 0)
              OR ISNULL(id.invoice_group_id, 0) != ISNULL(dd.invoice_group_id, 0)
              OR ISNULL(id.pay_sheet_id, 0) != ISNULL(dd.pay_sheet_id, 0)
              OR ISNULL(id.eor_employee_id, 0) != ISNULL(dd.eor_employee_id, 0)
              OR ISNULL(id.check_number, 0) != ISNULL(dd.check_number, 0)
              OR ISNULL(id.timecard_header_id, 0) != ISNULL(dd.timecard_header_id, 0)
              OR ISNULL(id.timecard_deduction_id, 0) != ISNULL(dd.timecard_deduction_id, 0)
              OR ISNULL(id.ps_deduction_id, 0) != ISNULL(dd.ps_deduction_id, 0)
              OR ISNULL(id.ps_eor_tax_id, 0) != ISNULL(dd.ps_eor_tax_id, 0)
              OR ISNULL(id.timecard_billing_tax_id, 0) != ISNULL(dd.timecard_billing_tax_id, 0)
              OR ISNULL(id.timecard_billing_deduction_id, 0) != ISNULL(dd.timecard_billing_deduction_id, 0)
              OR ISNULL(id.timecard_billing_workers_comp_id, 0) != ISNULL(dd.timecard_billing_workers_comp_id, 0)
              OR ISNULL(id.eor_employee_minor_trust_fund_id, 0) != ISNULL(dd.eor_employee_minor_trust_fund_id, 0)
              OR ISNULL(id.eor_employee_garnishment_id, 0) != ISNULL(dd.eor_employee_garnishment_id, 0)
              OR ISNULL(id.eor_employee_deduction_id, 0) != ISNULL(dd.eor_employee_deduction_id, 0)
              OR ISNULL(id.tc_fringe_id, 0) != ISNULL(dd.tc_fringe_id, 0)
              OR ISNULL(id.invoice_id, 0) != ISNULL(dd.invoice_id, 0)
              OR ISNULL(id.project_id, 0) != ISNULL(dd.project_id, 0)
              OR ISNULL(id.idproduct_line, 0) != ISNULL(dd.idproduct_line, 0)
              OR ISNULL(id.product_line, '') != ISNULL(dd.product_line, '')
              OR ISNULL(id.acct_mask, '') != ISNULL(dd.acct_mask, '')
              OR ISNULL(id.item_type, '') != ISNULL(dd.item_type, '')
              OR ISNULL(id.Pay_Code, '') != ISNULL(dd.Pay_Code, '')
              OR ISNULL(id.Rebate, 0) != ISNULL(dd.Rebate, 0)
              OR ISNULL(id.Pay_Code_Type, '') != ISNULL(dd.Pay_Code_Type, '')
              OR ISNULL(id.AP_Invoice_Id, 0) != ISNULL(dd.AP_Invoice_Id, 0)
              OR ISNULL(id.AP_Invoice_Row_Number, 0) != ISNULL(dd.AP_Invoice_Row_Number, 0)
              OR ISNULL(id.AP_Invoice_Detail_Line_Id, 0) != ISNULL(dd.AP_Invoice_Detail_Line_Id, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Created_By, 0) != ISNULL(dd.Created_By, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
          );
END;

GO