CREATE TABLE [CapsPay].[Pr_AR_Invoice]
(
[AR_Invoice_Id] [bigint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Am_Customer_Num] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [PR_AR_Invoice_Am_Customer_Num] DEFAULT (''),
[CC_ProdCo] [bigint] NULL,
[CC_Project] [bigint] NULL,
[Client_Id] [int] NULL,
[Client_Name] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [PR_AR_Invoice_Client_Name] DEFAULT (''),
[Client_Type] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [PR_AR_Invoice_Client_Type] DEFAULT (''),
[Credit_Terms] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [PR_AR_Invoice_Credit_Terms] DEFAULT (''),
[Eor_Id] [tinyint] NULL,
[Invoice_Id] [bigint] NULL,
[Invoice_Group_Id] [bigint] NULL,
[Invoice_Num] [bigint] NULL,
[Item_Description] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [PR_AR_Invoice_Item_Description] DEFAULT (''),
[Item_Amount] [decimal] (18, 2) NOT NULL CONSTRAINT [PR_AR_Invoice_Item_Amount] DEFAULT ((0)),
[Pay_Date] [datetime] NULL,
[Project_Id] [int] NULL,
[Proj_Name] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [PR_AR_Invoice_Proj_Name] DEFAULT (''),
[Created_On] [datetime] NOT NULL CONSTRAINT [PR_AR_Invoice_Created_On] DEFAULT (GETDATE()),
[Updated_On] [datetime] NOT NULL CONSTRAINT [PR_AR_Invoice_Updated_On] DEFAULT (GETDATE()),
[Updated_By] [int] NULL,
[Is_Deleted] [bit] NOT NULL CONSTRAINT [PR_AR_Invoice_Is_Deleted] DEFAULT ((0)),
[job_number] varchar(50) NULL,
[cpcustno] varchar(50) NULL,
[ccompany2] varchar(100) NULL,
[ccurrcode] varchar(50) NULL,
[addr_line_1] varchar(100) NULL,
[addr_line_2] varchar(100) NULL,
[addr_city] varchar(100) NULL,
[addr_state] varchar(50) NULL,
[addr_zip] varchar(50) NULL,
[addr_country] varchar(50) NULL,
[phone] varchar(50) NULL,
[fax] varchar(50) NULL,
[email] varchar(100) NULL,
[remit_process_center_name] varchar(100) NULL,
[billto_addr_line_1] varchar(100) NULL,
[billto_addr_line_2] varchar(100) NULL,
[billto_addr_city] varchar(50) NULL,
[billto_addr_state] varchar(50) NULL,
[billto_addr_zip] varchar(50) NULL,
[billto_addr_country] varchar(50) NULL,
[billTo_contact] varchar(100) NULL,
[pr_num] int NULL,
[pr_name] varchar(50) NULL,
[mj_num] int NULL,
[mj_name] varchar(50) NULL,
[ms_num] varchar(1) NULL,
[ms_name] varchar(1) NULL,
[accountmate_db] varchar(50) NULL,
[min_work_date] datetime2(7) NULL,
[max_work_date] datetime2(7) NULL,
[product_line_id] int NULL,
[acct_mask] varchar(50) NULL,
[due_date] datetime2(7) NULL,
[item_type] varchar(50) NULL,
[GL_Account] varchar(50) NULL,
[Pay_Code] varchar(50) NULL,
[Type] varchar(50) NULL,
[File_Name] varchar(250) NULL,
[Created_By] int NULL
) ON [PRIMARY] 
GO
ALTER TABLE [CapsPay].[Pr_AR_Invoice] ADD CONSTRAINT [PK_PR_AR_Invoice] PRIMARY KEY CLUSTERED  ([AR_Invoice_Id]) ON [PRIMARY]
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Pr_AR_Invoice]
ON [CapsPay].[Pr_AR_Invoice]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Pr_AR_Invoice
    (
        AR_Invoice_Id,
        Am_Customer_Num,
        CC_ProdCo,
        CC_Project,
        Client_Id,
        Client_Name,
        Client_Type,
        Credit_Terms,
        Eor_Id,
        Invoice_Id,
        Invoice_Group_Id,
        Invoice_Num,
        Item_Description,
        Item_Amount,
        Pay_Date,
        Project_Id,
        Proj_Name,
        Created_On,
        Updated_On,
        Updated_By,
        Is_Deleted,
        job_number,
        cpcustno,
        ccompany2,
        ccurrcode,
        addr_line_1,
        addr_line_2,
        addr_city,
        addr_state,
        addr_zip,
        addr_country,
        phone,
        fax,
        email,
        remit_process_center_name,
        billto_addr_line_1,
        billto_addr_line_2,
        billto_addr_city,
        billto_addr_state,
        billto_addr_zip,
        billto_addr_country,
        billTo_contact,
        pr_num,
        pr_name,
        mj_num,
        mj_name,
        ms_num,
        ms_name,
        accountmate_db,
        min_work_date,
        max_work_date,
        product_line_id,
        acct_mask,
        due_date,
        item_type,
        GL_Account,
        Pay_Code,
        Type,
        File_Name,
        Created_By
    )
    SELECT dd.AR_Invoice_Id,
           dd.Am_Customer_Num,
           dd.CC_ProdCo,
           dd.CC_Project,
           dd.Client_Id,
           dd.Client_Name,
           dd.Client_Type,
           dd.Credit_Terms,
           dd.Eor_Id,
           dd.Invoice_Id,
           dd.Invoice_Group_Id,
           dd.Invoice_Num,
           dd.Item_Description,
           dd.Item_Amount,
           dd.Pay_Date,
           dd.Project_Id,
           dd.Proj_Name,
           dd.Created_On,
           dd.Updated_On,
           dd.Updated_By,
           dd.Is_Deleted,
           dd.job_number,
           dd.cpcustno,
           dd.ccompany2,
           dd.ccurrcode,
           dd.addr_line_1,
           dd.addr_line_2,
           dd.addr_city,
           dd.addr_state,
           dd.addr_zip,
           dd.addr_country,
           dd.phone,
           dd.fax,
           dd.email,
           dd.remit_process_center_name,
           dd.billto_addr_line_1,
           dd.billto_addr_line_2,
           dd.billto_addr_city,
           dd.billto_addr_state,
           dd.billto_addr_zip,
           dd.billto_addr_country,
           dd.billTo_contact,
           dd.pr_num,
           dd.pr_name,
           dd.mj_num,
           dd.mj_name,
           dd.ms_num,
           dd.ms_name,
           dd.accountmate_db,
           dd.min_work_date,
           dd.max_work_date,
           dd.product_line_id,
           dd.acct_mask,
           dd.due_date,
           dd.item_type,
           dd.GL_Account,
           dd.Pay_Code,
           dd.Type,
           dd.File_Name,
           dd.Created_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.AR_Invoice_Id = dd.AR_Invoice_Id
    WHERE (
              ISNULL(id.Am_Customer_Num, '') != ISNULL(dd.Am_Customer_Num, '')
              OR ISNULL(id.CC_ProdCo, 0) != ISNULL(dd.CC_ProdCo, 0)
              OR ISNULL(id.CC_Project, 0) != ISNULL(dd.CC_Project, 0)
              OR ISNULL(id.Client_Id, 0) != ISNULL(dd.Client_Id, 0)
              OR ISNULL(id.Client_Name, '') != ISNULL(dd.Client_Name, '')
              OR ISNULL(id.Client_Type, '') != ISNULL(dd.Client_Type, '')
              OR ISNULL(id.Credit_Terms, '') != ISNULL(dd.Credit_Terms, '')
              OR ISNULL(id.Eor_Id, 0) != ISNULL(dd.Eor_Id, 0)
              OR ISNULL(id.Invoice_Id, 0) != ISNULL(dd.Invoice_Id, 0)
              OR ISNULL(id.Invoice_Group_Id, 0) != ISNULL(dd.Invoice_Group_Id, 0)
              OR ISNULL(id.Invoice_Num, 0) != ISNULL(dd.Invoice_Num, 0)
              OR ISNULL(id.Item_Description, '') != ISNULL(dd.Item_Description, '')
              OR ISNULL(id.Item_Amount, 0) != ISNULL(dd.Item_Amount, 0)
              OR ISNULL(id.Pay_Date, '') != ISNULL(dd.Pay_Date, '')
              OR ISNULL(id.Project_Id, 0) != ISNULL(dd.Project_Id, 0)
              OR ISNULL(id.Proj_Name, '') != ISNULL(dd.Proj_Name, '')
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.job_number, '') != ISNULL(dd.job_number, '')
              OR ISNULL(id.cpcustno, '') != ISNULL(dd.cpcustno, '')
              OR ISNULL(id.ccompany2, '') != ISNULL(dd.ccompany2, '')
              OR ISNULL(id.ccurrcode, '') != ISNULL(dd.ccurrcode, '')
              OR ISNULL(id.addr_line_1, '') != ISNULL(dd.addr_line_1, '')
              OR ISNULL(id.addr_line_2, '') != ISNULL(dd.addr_line_2, '')
              OR ISNULL(id.addr_city, '') != ISNULL(dd.addr_city, '')
              OR ISNULL(id.addr_state, '') != ISNULL(dd.addr_state, '')
              OR ISNULL(id.addr_zip, '') != ISNULL(dd.addr_zip, '')
              OR ISNULL(id.addr_country, '') != ISNULL(dd.addr_country, '')
              OR ISNULL(id.phone, '') != ISNULL(dd.phone, '')
              OR ISNULL(id.fax, '') != ISNULL(dd.fax, '')
              OR ISNULL(id.email, '') != ISNULL(dd.email, '')
              OR ISNULL(id.remit_process_center_name, '') != ISNULL(dd.remit_process_center_name, '')
              OR ISNULL(id.billto_addr_line_1, '') != ISNULL(dd.billto_addr_line_1, '')
              OR ISNULL(id.billto_addr_line_2, '') != ISNULL(dd.billto_addr_line_2, '')
              OR ISNULL(id.billto_addr_city, '') != ISNULL(dd.billto_addr_city, '')
              OR ISNULL(id.billto_addr_state, '') != ISNULL(dd.billto_addr_state, '')
              OR ISNULL(id.billto_addr_zip, '') != ISNULL(dd.billto_addr_zip, '')
              OR ISNULL(id.billto_addr_country, '') != ISNULL(dd.billto_addr_country, '')
              OR ISNULL(id.billTo_contact, '') != ISNULL(dd.billTo_contact, '')
              OR ISNULL(id.pr_num, 0) != ISNULL(dd.pr_num, 0)
              OR ISNULL(id.pr_name, '') != ISNULL(dd.pr_name, '')
              OR ISNULL(id.mj_num, 0) != ISNULL(dd.mj_num, 0)
              OR ISNULL(id.mj_name, '') != ISNULL(dd.mj_name, '')
              OR ISNULL(id.ms_num, '') != ISNULL(dd.ms_num, '')
              OR ISNULL(id.ms_name, '') != ISNULL(dd.ms_name, '')
              OR ISNULL(id.accountmate_db, '') != ISNULL(dd.accountmate_db, '')
              OR ISNULL(id.min_work_date, '') != ISNULL(dd.min_work_date, '')
              OR ISNULL(id.max_work_date, '') != ISNULL(dd.max_work_date, '')
              OR ISNULL(id.product_line_id, 0) != ISNULL(dd.product_line_id, 0)
              OR ISNULL(id.acct_mask, '') != ISNULL(dd.acct_mask, '')
              OR ISNULL(id.due_date, '') != ISNULL(dd.due_date, '')
              OR ISNULL(id.item_type, '') != ISNULL(dd.item_type, '')
              OR ISNULL(id.GL_Account, '') != ISNULL(dd.GL_Account, '')
              OR ISNULL(id.Pay_Code, '') != ISNULL(dd.Pay_Code, '')
              OR ISNULL(id.Type, '') != ISNULL(dd.Type, '')
              OR ISNULL(id.File_Name, '') != ISNULL(dd.File_Name, '')
              OR ISNULL(id.Created_By, 0) != ISNULL(dd.Created_By, 0)
          );
END;
GO