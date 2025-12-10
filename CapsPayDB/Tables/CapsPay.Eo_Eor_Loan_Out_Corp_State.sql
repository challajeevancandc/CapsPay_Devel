CREATE TABLE [CapsPay].[Eo_Eor_Loan_Out_Corp_State]
(
[Eor_Loan_Out_Corp_State_Id] [INT]          NOT NULL IDENTITY(4641, 1)NOT FOR REPLICATION,
[Eor_Loan_Out_Corp_Id]       [INT]          NULL,
[State]                      [VARCHAR](2)   COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[State_Registration_Id]      [VARCHAR](45)  COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Status]                     [VARCHAR](3)   COLLATE SQL_Latin1_General_CP1_CI_AS NULL
	CONSTRAINT [DF_Eo_Eor_Loan_Out_Corp_State_Status]
		DEFAULT ('ACT'),
[Is_Deleted]                 [BIT]          NULL,
[Update_Count]               [INT]          NULL,
[Updated_On]                 [DATETIME]     NULL,
[Updated_By]                 [INT]          NULL,
[Last_Payroll_Input_Id]      [BIGINT]       NULL,
[Valid_From]                 [DATETIME2](7) NULL, -- GENERATED ALWAYS AS ROW START NOT NULL,
[Valid_To]                   [DATETIME2](7) NULL, -- GENERATED ALWAYS AS ROW END NOT NULL,
[EDD_Registration_Number]    [VARCHAR](10)  NULL,
[Verification_Effective_Date] [DATE] NULL,
[Verification_Expiry_Date] [DATE] NULL
CONSTRAINT [PK_Eo_Eor_Loan_Out_Corp_State]
PRIMARY KEY CLUSTERED ([Eor_Loan_Out_Corp_State_Id] ASC)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON,
	  ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
	 ) ON [PRIMARY]/*,
PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])*/
) ON [PRIMARY];
/*WITH
(
SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Eo_Eor_Loan_Out_Corp_State])
)
GO
*/
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Loan_Out_Corp_State_Eor_Loan_Out_Corp_Id_Is_Deleted]
    ON [CapsPay].[Eo_Eor_Loan_Out_Corp_State] ([Eor_Loan_Out_Corp_Id], [Is_Deleted])
    INCLUDE ([State], [Status])
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Loan_Out_Corp_State_State]
    ON [CapsPay].[Eo_Eor_Loan_Out_Corp_State] ([State])
    ON [PRIMARY];
GO
ALTER TABLE [CapsPay].[Eo_Eor_Loan_Out_Corp_State] WITH NOCHECK
ADD
    CONSTRAINT [FK_Eo_Eor_Loan_Out_Corp_State_Eor_Loan_Out_Corp_Id_Eo_Eor_Loan_Out_Corp]
    FOREIGN KEY ([Eor_Loan_Out_Corp_Id])
    REFERENCES [CapsPay].[Eo_Eor_Loan_Out_Corp] ([Eor_Loan_Out_Corp_Id]);
GO
CREATE TRIGGER [CapsPay].[utrig_Eo_Eor_Loan_Out_Corp_State]
ON [CapsPay].[Eo_Eor_Loan_Out_Corp_State]
AFTER UPDATE
AS
    BEGIN

        INSERT INTO HIST.Eo_Eor_Loan_Out_Corp_State
            (
                Eor_Loan_Out_Corp_State_Id,
                Eor_Loan_Out_Corp_Id,
                State,
                State_Registration_Id,
                Status,
                Is_Deleted,
                Update_Count,
                Updated_On,
                Updated_By,
                Last_Payroll_Input_Id,
                EDD_Registration_Number,
				Verification_Effective_Date,
				Verification_Expiry_Date
            )
                    SELECT
                            dd.Eor_Loan_Out_Corp_State_Id,
                            dd.Eor_Loan_Out_Corp_Id,
                            dd.State,
                            dd.State_Registration_Id,
                            dd.Status,
                            dd.Is_Deleted,
                            dd.Update_Count,
                            dd.Updated_On,
                            dd.Updated_By,
                            dd.Last_Payroll_Input_Id,
                            dd.EDD_Registration_Number,
							dd.Verification_Effective_Date,
							dd.Verification_Expiry_Date
                    FROM
                            Inserted id
                        INNER JOIN
                            Deleted  dd
                                ON id.Eor_Loan_Out_Corp_State_Id = dd.Eor_Loan_Out_Corp_State_Id
                    WHERE
                            (
                                ISNULL(dd.Eor_Loan_Out_Corp_State_Id, 0) != ISNULL(dd.Eor_Loan_Out_Corp_State_Id, 0)
                                OR ISNULL(id.Eor_Loan_Out_Corp_Id, 0) != ISNULL(id.Eor_Loan_Out_Corp_Id, 0)
                                OR ISNULL(id.State, '') != ISNULL(id.State, '')
                                OR ISNULL(id.State_Registration_Id, '') != ISNULL(id.State_Registration_Id, '')
                                OR ISNULL(id.Status, '') != ISNULL(id.Status, '')
                                OR ISNULL(id.Is_Deleted, 0) != ISNULL(id.Is_Deleted, 0)
                                OR ISNULL(id.Update_Count, 0) != ISNULL(id.Update_Count, 0)
                                OR ISNULL(id.Updated_On, '') != ISNULL(id.Updated_On, '')
                                OR ISNULL(id.Updated_By, 0) != ISNULL(id.Updated_By, 0)
                                OR ISNULL(id.Last_Payroll_Input_Id, 0) != ISNULL(id.Last_Payroll_Input_Id, 0)
                                OR ISNULL(id.EDD_Registration_Number, '') != ISNULL(id.EDD_Registration_Number, '')
								OR ISNULL(id.Verification_Effective_Date, '') != ISNULL(id.Verification_Effective_Date, '')
								OR ISNULL(id.Verification_Expiry_Date, '') != ISNULL(id.Verification_Expiry_Date, ''))
                            
    END;