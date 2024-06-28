USE [Capspay_Data_Archive];
GO
/****** Object:  StoredProcedure [CapsPay].[usp_data_archive]    Script Date: 29-06-2024 01:03:26 ******/
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE PROCEDURE [CapsPay].[usp_data_archive]
AS
    BEGIN
        SET NOCOUNT ON;

        DECLARE @archivedate DATE = DATEADD(YEAR, -8, GETDATE());
        DROP TABLE IF EXISTS #invoicegroups;
        SELECT
             s.Invoice_Group_Id
        INTO #invoicegroups
        FROM
             Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pr_Invoice_Group s
        WHERE
             s.Pay_Date < @archivedate;
        CREATE INDEX IX_#invoicegroups_Invoice_Group_Id
            ON #invoicegroups (Invoice_Group_Id);
        DROP TABLE IF EXISTS #invoice;
        SELECT
                s.Invoice_Id
        INTO    #invoice
        FROM
                Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pr_Invoice s
            JOIN
                #invoicegroups                                   t
                    ON s.Invoice_Group_Id = t.Invoice_Group_Id;


        DROP TABLE IF EXISTS #batch;
        SELECT
                s.Batch_Id
        INTO    #batch
        FROM
                Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pa_Batch s
            JOIN
                #invoice                                       t
                    ON s.Invoice_Id = t.Invoice_Id;
        CREATE INDEX IX_#batch_Batch_Id
            ON #batch (Batch_Id);
        DROP TABLE IF EXISTS #aa_bank_check_num_audit;
        SELECT
                Bank_Check_Num_Audit_Id
        INTO    #aa_bank_check_num_audit
        FROM
                Caps_Pay_Payroll_Dev_Redesign.CapsPay.Aa_Bank_Check_Num_Audit s
            JOIN
                #invoicegroups                                                t
                    ON t.Invoice_Group_Id = s.Invoice_Group_Id;
        DROP TABLE IF EXISTS #paysheet;
        CREATE TABLE #paysheet
            (
                [Pay_Sheet_Id]    [BIGINT],
                [Eor_Employee_Id] [INT],
                [Check_Number]    [INT]
            );

        CREATE INDEX IX_#paysheet_Pay_Sheet_Id
            ON #paysheet (Pay_Sheet_Id);
        INSERT INTO #paysheet
                    SELECT
                            ps.Pay_Sheet_Id,
                            ps.Eor_Employee_Id,
                            ps.Check_Number
                    FROM
                            Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Pay_Sheet ps
                        JOIN
                            #invoicegroups                                     ig
                                ON ig.Invoice_Group_Id = ps.Invoice_Group_Id;
        INSERT INTO #paysheet
                    SELECT
                            ps.Pay_Sheet_Id,
                            ps.Eor_Employee_Id,
                            ps.Check_Number
                    FROM
                            Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Pay_Sheet ps_reprint
                        JOIN
                            #paysheet                                          ps
                                ON ps_reprint.Pay_Sheet_Reprint_Id = ps.Pay_Sheet_Id;
        DROP TABLE IF EXISTS #batchamtran;
        SELECT
                pba.Batch_Am_Tran_Id
        INTO    #batchamtran
        FROM
                Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pa_Batch_Am_Tran pba
            JOIN
                #batch
                    ON #batch.Batch_Id = pba.Batch_Id;
        DROP TABLE IF EXISTS #batchbilling;
        SELECT
                pbb.Batch_Billing_Id
        INTO    #batchbilling
        FROM
                Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pa_Batch_Billing pbb
            JOIN
                #batch
                    ON #batch.Batch_Id = pbb.Batch_Id;
        DROP TABLE IF EXISTS #batchdeductions;
        SELECT
                ded.Batch_Deduction_Id
        INTO    #batchdeductions
        FROM
                Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pa_Batch_Deduction ded
            JOIN
                #batch
                    ON #batch.Batch_Id = ded.Batch_Id;
        DROP TABLE IF EXISTS #batchdefaults;
        SELECT
                de.Batch_Defaults_Id
        INTO    #batchdefaults
        FROM
                Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pa_Batch_Defaults de
            JOIN
                #batch
                    ON #batch.Batch_Id = de.Batch_Id;
        DROP TABLE IF EXISTS #batchexpensecostcodemapping;
        SELECT
                s.Batch_Expense_Costcode_Mapping_Id
        INTO    #batchexpensecostcodemapping
        FROM
                Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pa_Batch_Expense_Costcode_Mapping s
            JOIN
                #batch
                    ON #batch.Batch_Id = s.Batch_Id;
        DROP TABLE IF EXISTS #batchfee;
        SELECT
                pbfee.Batch_Fee_Id
        INTO    #batchfee
        FROM
                Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pa_Batch_Fee pbfee
            JOIN
                #batch
                    ON #batch.Batch_Id = pbfee.Batch_Id;
        DROP TABLE IF EXISTS #batchgrosscostcodemapping;
        SELECT
                s.Batch_Gross_Costcode_Mapping_Id
        INTO    #batchgrosscostcodemapping
        FROM
                Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pa_Batch_Gross_Costcode_Mapping s
            JOIN
                #batch
                    ON #batch.Batch_Id = s.Batch_Id;
        DROP TABLE IF EXISTS #batchothercostcodemapping;
        SELECT
                s.Batch_Other_Pay_Costcode_Mapping_Id
        INTO    #batchothercostcodemapping
        FROM
                Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pa_Batch_Other_Pay_Costcode_Mapping s
            JOIN
                #batch
                    ON #batch.Batch_Id = s.Batch_Id;
        DROP TABLE IF EXISTS #invoicesheet;
        SELECT
                sheet.Invoice_Sheet_Id
        INTO    #invoicesheet
        FROM
                Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pr_Invoice_Sheet sheet
            JOIN
                #invoice                                               inv
                    ON inv.Invoice_Id = sheet.Invoice_Id;
        CREATE NONCLUSTERED INDEX [IX_#invoicesheet_Invoice_Sheet_Id]
            ON [#invoicesheet] (Invoice_Sheet_Id);
        DROP TABLE IF EXISTS #PrInvoiceMessages;
        CREATE TABLE #PrInvoiceMessages
            (
                [Invoice_Messages_Id] [INT]
            );
        INSERT INTO #PrInvoiceMessages
                    SELECT
                            sheet.Invoice_Messages_Id
                    FROM
                            Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pr_Invoice_Messages sheet
                        JOIN
                            #invoicegroups                                            ing
                                ON ing.Invoice_Group_Id = sheet.Invoice_Group_Id;
        INSERT INTO #PrInvoiceMessages
                    SELECT
                            sheet.Invoice_Messages_Id
                    FROM
                            Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pr_Invoice_Messages sheet
                        JOIN
                            #invoice                                                  inv
                                ON inv.Invoice_Id = sheet.Invoice_Id;
        INSERT INTO #PrInvoiceMessages
                    SELECT
                            sheet.Invoice_Messages_Id
                    FROM
                            Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pr_Invoice_Messages sheet
                        JOIN
                            #invoicesheet                                             s
                                ON s.Invoice_Sheet_Id = sheet.Invoice_Sheet_Id;
        DROP TABLE IF EXISTS #PsGtnMessages;
        CREATE TABLE #PsGtnMessages
            (
                Gtn_Messages_Id [INT]
            );
        INSERT INTO #PsGtnMessages
                    SELECT
                            ded.Gtn_Messages_Id
                    FROM
                            Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Gtn_Messages ded
                        JOIN
                            #paysheet
                                ON #paysheet.Pay_Sheet_Id = ded.Pay_Sheet_Id;
        INSERT INTO #PsGtnMessages
                    SELECT
                            ded.Gtn_Messages_Id
                    FROM
                            Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Gtn_Messages ded
                        JOIN
                            #invoicegroups                                        ig
                                ON ig.Invoice_Group_Id = ded.Invoice_Group_Id;
        DROP TABLE IF EXISTS #psdeduction;
        SELECT
                ded.Ps_Deduction_Id
        INTO    #psdeduction
        FROM
                Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Deduction ded
            JOIN
                #paysheet
                    ON #paysheet.Pay_Sheet_Id = ded.Pay_Sheet_Id;
        DROP TABLE IF EXISTS #Tc_Timecard_Header;
        CREATE TABLE #Tc_Timecard_Header
            (
                Timecard_Header_Id BIGINT
            );
        CREATE INDEX ix_#Tc_Timecard_Header_Timecard_Header_Id
            ON #Tc_Timecard_Header (Timecard_Header_Id);
        INSERT INTO #Tc_Timecard_Header
            (
                Timecard_Header_Id
            )
                    SELECT
                            s.Timecard_Header_Id
                    FROM
                            Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Header s
                        JOIN
                            #batch                                                   t
                                ON s.Batch_Id = t.Batch_Id;
        INSERT INTO #Tc_Timecard_Header
            (
                Timecard_Header_Id
            )
                    SELECT
                            s.Timecard_Header_Id
                    FROM
                            Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Header s
                        JOIN
                            #paysheet                                                ps
                                ON ps.Pay_Sheet_Id = s.Pay_Sheet_Id;
        INSERT INTO #Tc_Timecard_Header
            (
                Timecard_Header_Id
            )
                    SELECT
                            s.Timecard_Header_Id
                    FROM
                            Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Header s_self
                        JOIN
                            #Tc_Timecard_Header                                      s
                                ON s_self.Timecard_Header_Adjusted_From_Id = s.Timecard_Header_Id;
        DROP TABLE IF EXISTS #Tc_Timecard_day;
        SELECT
                s.Timecard_Day_Id
        INTO    #Tc_Timecard_day
        FROM
                Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Day s
            JOIN
                #Tc_Timecard_Header                                   t
                    ON t.Timecard_Header_Id = s.Timecard_Header_Id;

        CREATE INDEX ix_#Tc_Timecard_day_Timecard_Day_Id
            ON #Tc_Timecard_day (Timecard_Day_Id);

        DROP TABLE IF EXISTS #Tc_Timecard_Gross;
        CREATE TABLE #Tc_Timecard_Gross
            (
                [Timecard_Gross_Id]  [BIGINT],
                [Timecard_Header_Id] [BIGINT],
                [Timecard_Day_Id]    [BIGINT]
            );
        INSERT INTO #Tc_Timecard_Gross
            (
                Timecard_Gross_Id,
                Timecard_Header_Id,
                Timecard_Day_Id
            )
                    SELECT
                            s.Timecard_Gross_Id,
                            s.Timecard_Header_Id,
                            s.Timecard_Day_Id
                    FROM
                            Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Gross s
                        JOIN
                            #Tc_Timecard_Header                                     t
                                ON t.Timecard_Header_Id = s.Timecard_Header_Id;
        INSERT INTO #Tc_Timecard_Gross
            (
                Timecard_Gross_Id,
                Timecard_Header_Id,
                Timecard_Day_Id
            )
                    SELECT
                            s.Timecard_Gross_Id,
                            s.Timecard_Header_Id,
                            s.Timecard_Day_Id
                    FROM
                            Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Gross s
                        JOIN
                            #Tc_Timecard_day                                        tcd
                                ON tcd.Timecard_Day_Id = s.Timecard_Day_Id;
        INSERT INTO #Tc_Timecard_Gross
            (
                Timecard_Gross_Id,
                Timecard_Header_Id,
                Timecard_Day_Id
            )
                    SELECT
                            s.Timecard_Gross_Id,
                            s.Timecard_Header_Id,
                            s.Timecard_Day_Id
                    FROM
                            Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Gross s
                        JOIN
                            #Tc_Timecard_day                                        tcd
                                ON tcd.Timecard_Day_Id = s.Timecard_Day_Id
                        JOIN
                            Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Gross s_self
                                ON s_self.Tc_Timecard_Day_Hnw_Payout_Id = tcd.Timecard_Day_Id;
        DROP TABLE IF EXISTS #Tc_Fringe;
        CREATE TABLE #Tc_Fringe
            (
                [Tc_Fringe_Id]       [BIGINT],
                [Timecard_Header_Id] [BIGINT],
                [Timecard_Day_Id]    [BIGINT]
            );
        INSERT INTO #Tc_Fringe
            (
                Tc_Fringe_Id,
                Timecard_Header_Id,
                Timecard_Day_Id
            )
                    SELECT
                            s.Tc_Fringe_Id,
                            s.Timecard_Header_Id,
                            s.Timecard_Day_Id
                    FROM
                            Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Fringe s
                        JOIN
                            #Tc_Timecard_Header                             t
                                ON t.Timecard_Header_Id = s.Timecard_Header_Id;
        INSERT INTO #Tc_Fringe
            (
                Tc_Fringe_Id,
                Timecard_Header_Id,
                Timecard_Day_Id
            )
                    SELECT
                            s.Tc_Fringe_Id,
                            s.Timecard_Header_Id,
                            s.Timecard_Day_Id
                    FROM
                            Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Fringe s
                        JOIN
                            #Tc_Timecard_day                                tcd
                                ON tcd.Timecard_Day_Id = s.Timecard_Day_Id;
        DROP TABLE IF EXISTS #Ps_Eor_Tax;
        CREATE TABLE #Ps_Eor_Tax
            (
                [Ps_Eor_Tax_Id]           [BIGINT],
                [Timecard_Header_Void_Id] [BIGINT] NULL,
                [Timecard_Header_Id]      [BIGINT]
            );
        INSERT INTO #Ps_Eor_Tax
            (
                Ps_Eor_Tax_Id,
                Timecard_Header_Void_Id,
                Timecard_Header_Id
            )
                    SELECT
                            s.Ps_Eor_Tax_Id,
                            s.Timecard_Header_Void_Id,
                            s.Timecard_Header_Id
                    FROM
                            Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Eor_Tax s
                        JOIN
                            #Tc_Timecard_Header                              tch
                                ON tch.Timecard_Header_Id = s.Timecard_Header_Id;
        INSERT INTO #Ps_Eor_Tax
            (
                Ps_Eor_Tax_Id,
                Timecard_Header_Void_Id,
                Timecard_Header_Id
            )
                    SELECT
                            s.Ps_Eor_Tax_Id,
                            s.Timecard_Header_Void_Id,
                            s.Timecard_Header_Id
                    FROM
                            Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Eor_Tax s
                        JOIN
                            #Tc_Timecard_Header                              tch
                                ON tch.Timecard_Header_Id = s.Timecard_Header_Id
                        JOIN
                            Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Eor_Tax s_self
                                ON s_self.Timecard_Header_Void_Id = tch.Timecard_Header_Id;
        DROP TABLE IF EXISTS #ViInterfaceBatch;
        SELECT
                s.Interface_Batch_Id
        INTO    #ViInterfaceBatch
        FROM
                Caps_Pay_Payroll_Dev_Redesign.CapsPay.Vi_Interface_Batch s
            JOIN
                #batch
                    ON #batch.Batch_Id = s.Batch_Id;
        DROP TABLE IF EXISTS #ViInterfaceTimecard;
        CREATE TABLE #ViInterfaceTimecard
            (
                [Interface_Timecard_Id] BIGINT
            );
        INSERT INTO #ViInterfaceTimecard
            (
                Interface_Timecard_Id
            )
                    SELECT
                            s.Interface_Timecard_Id
                    FROM
                            Caps_Pay_Payroll_Dev_Redesign.CapsPay.Vi_Interface_Timecard s
                        JOIN
                            #ViInterfaceBatch                                           vb
                                ON vb.Interface_Batch_Id = s.Interface_Batch_Id;
        INSERT INTO #ViInterfaceTimecard
            (
                Interface_Timecard_Id
            )
                    SELECT
                            s.Interface_Timecard_Id
                    FROM
                            Caps_Pay_Payroll_Dev_Redesign.CapsPay.Vi_Interface_Timecard s
                        JOIN
                            #Tc_Timecard_Header                                         tch
                                ON tch.Timecard_Header_Id = s.Timecard_Header_Id;
        DROP TABLE IF EXISTS #ViInterfaceTimecardDeduction;
        SELECT
                s.Interface_Timecard_Id
        INTO    #ViInterfaceTimecardDeduction
        FROM
                Caps_Pay_Payroll_Dev_Redesign.CapsPay.Vi_Interface_Timecard_Deduction s
            JOIN
                #ViInterfaceBatch                                                     t
                    ON t.Interface_Batch_Id = s.Interface_Batch_Id;
        DROP TABLE IF EXISTS #ViInterfaceAudit;
        SELECT
                s.Interface_Audit_Id
        INTO    #ViInterfaceAudit
        FROM
                Caps_Pay_Payroll_Dev_Redesign.CapsPay.Vi_Interface_Audit s
            JOIN
                #ViInterfaceBatch                                        b
                    ON b.Interface_Batch_Id = s.Interface_Batch_Id;
        DROP TABLE IF EXISTS #ViInterfaceEmployee;
        SELECT
                s.Interface_Employee_Id
        INTO    #ViInterfaceEmployee
        FROM
                Caps_Pay_Payroll_Dev_Redesign.CapsPay.Vi_Interface_Employee s
            JOIN
                #ViInterfaceBatch                                           b
                    ON b.Interface_Batch_Id = s.Interface_Batch_Id;
        DROP TABLE IF EXISTS #pspayment;
        CREATE TABLE #pspayment
            (
                [Ps_Payment_Id]           [BIGINT],
                [Payment_Status_Id]       [INT],
                [Ps_Payment_Void_From_Id] [BIGINT],
                [Pay_Sheet_Id]            [BIGINT]
            );
        INSERT INTO #pspayment
            (
                Ps_Payment_Id,
                Payment_Status_Id,
                Ps_Payment_Void_From_Id,
                Pay_Sheet_Id
            )
                    SELECT
                            pay.Ps_Payment_Id,
                            pay.Payment_Status_Id,
                            pay.Ps_Payment_Void_From_Id,
                            pay.Pay_Sheet_Id
                    FROM
                            Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Payment pay
                        JOIN
                            #paysheet                                        ps
                                ON ps.Pay_Sheet_Id = pay.Pay_Sheet_Id;
        INSERT INTO #pspayment
            (
                Ps_Payment_Id,
                Payment_Status_Id,
                Ps_Payment_Void_From_Id,
                Pay_Sheet_Id
            )
                    SELECT
                            pay.Ps_Payment_Id,
                            pay.Payment_Status_Id,
                            pay.Ps_Payment_Void_From_Id,
                            pay.Pay_Sheet_Id
                    FROM
                            Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Payment pay
                        JOIN
                            #Tc_Timecard_Header                              tch
                                ON tch.Timecard_Header_Id = pay.Timecard_Header_Void_Id
                        JOIN
                            #paysheet                                        ps
                                ON ps.Pay_Sheet_Id = pay.Pay_Sheet_Id;
        INSERT INTO #pspayment
            (
                Ps_Payment_Id,
                Payment_Status_Id,
                Ps_Payment_Void_From_Id,
                Pay_Sheet_Id
            )
                    SELECT
                            pay.Ps_Payment_Id,
                            pay.Payment_Status_Id,
                            pay.Ps_Payment_Void_From_Id,
                            pay.Pay_Sheet_Id
                    FROM
                            Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Payment pay
                        JOIN
                            #pspayment                                       self
                                ON self.Ps_Payment_Id = pay.Ps_Payment_Reissue_From_Id
                        JOIN
                            #paysheet                                        ps
                                ON ps.Pay_Sheet_Id = pay.Pay_Sheet_Id;
        INSERT INTO #pspayment
            (
                Ps_Payment_Id,
                Payment_Status_Id,
                Ps_Payment_Void_From_Id,
                Pay_Sheet_Id
            )
                    SELECT
                            pay.Ps_Payment_Id,
                            pay.Payment_Status_Id,
                            pay.Ps_Payment_Void_From_Id,
                            pay.Pay_Sheet_Id
                    FROM
                            Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Payment pay
                        JOIN
                            #pspayment                                       selftwo
                                ON selftwo.Ps_Payment_Id = pay.Ps_Payment_Void_From_Id
                        JOIN
                            #paysheet                                        ps
                                ON ps.Pay_Sheet_Id = pay.Pay_Sheet_Id;
        DROP TABLE IF EXISTS #psstoppaymentdetails;
        SELECT
                t.Stop_Payment_Detail_Id
        INTO    #psstoppaymentdetails
        FROM
                Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Stop_Payment_Detail t
            JOIN
                #pspayment                                                   s
                    ON s.Ps_Payment_Id = t.Ps_Payment_Id;
        DROP TABLE IF EXISTS #EoEorEmployeeDeduction;
        SELECT
                t.Eor_Employee_Deduction_Id,
                ig.Invoice_Group_Id
        INTO    #EoEorEmployeeDeduction
        FROM
                Caps_Pay_Payroll_Dev_Redesign.CapsPay.Eo_Eor_Employee_Deduction t
            JOIN
                #invoicegroups                                                  ig
                    ON ig.Invoice_Group_Id = t.Invoice_Group_Id;
        DROP TABLE IF EXISTS #TcTimecardDeduction;
        SELECT
                t.Timecard_Deduction_Id
        INTO    #TcTimecardDeduction
        FROM
                Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Deduction t
            JOIN
                #Tc_Timecard_Header                                         tch
                    ON tch.Timecard_Header_Id = t.Timecard_Header_Id;
        DROP TABLE IF EXISTS #EoEorEmployeeMinorTrustFundCredit;
        CREATE TABLE #EoEorEmployeeMinorTrustFundCredit
            (
                [Eor_Employee_Minor_Trust_Fund_Credit_Id] [SMALLINT],
                [Invoice_Group_Id]                        [BIGINT],
                [Timecard_Deduction_Id]                   [BIGINT]
            );
        INSERT INTO #EoEorEmployeeMinorTrustFundCredit
            (
                Eor_Employee_Minor_Trust_Fund_Credit_Id,
                Invoice_Group_Id,
                Timecard_Deduction_Id
            )
                    SELECT
                            t.Eor_Employee_Minor_Trust_Fund_Credit_Id,
                            ig.Invoice_Group_Id,
                            t.Timecard_Deduction_Id
                    FROM
                            Caps_Pay_Payroll_Dev_Redesign.CapsPay.Eo_Eor_Employee_Minor_Trust_Fund_Credit t
                        JOIN
                            #invoicegroups                                                                ig
                                ON ig.Invoice_Group_Id = t.Invoice_Group_Id;
        INSERT INTO #EoEorEmployeeMinorTrustFundCredit
            (
                Eor_Employee_Minor_Trust_Fund_Credit_Id,
                Invoice_Group_Id,
                Timecard_Deduction_Id
            )
                    SELECT
                            t.Eor_Employee_Minor_Trust_Fund_Credit_Id,
                            NULL AS Invoice_Group_Id,
                            t.Timecard_Deduction_Id
                    FROM
                            Caps_Pay_Payroll_Dev_Redesign.CapsPay.Eo_Eor_Employee_Minor_Trust_Fund_Credit t
                        JOIN
                            #TcTimecardDeduction                                                          tcd
                                ON tcd.Timecard_Deduction_Id = t.Timecard_Deduction_Id;
        DROP TABLE IF EXISTS #TcTimecardDeductionAlloc;
        SELECT
                t.Timecard_Deduction_Alloc_Id,
                t.Timecard_Deduction_Id
        INTO    #TcTimecardDeductionAlloc
        FROM
                Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Deduction_Alloc t
            JOIN
                #TcTimecardDeduction                                              tcd
                    ON tcd.Timecard_Deduction_Id = t.Timecard_Deduction_Id;
        DROP TABLE IF EXISTS #TcExpense;
        SELECT
                t.Timecard_Expense_Id
        INTO    #TcExpense
        FROM
                Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Expense t
            JOIN
                #Tc_Timecard_Header                              tch
                    ON tch.Timecard_Header_Id = t.Timecard_Header_Id;
        DROP TABLE IF EXISTS #TcExpenseAlloc;
        SELECT
                t.Timecard_Expense_Alloc_Id,
                t.Timecard_Expense_Id
        INTO    #TcExpenseAlloc
        FROM
                Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Expense_Alloc t
            JOIN
                #TcExpense                                                      tce
                    ON tce.Timecard_Expense_Id = t.Timecard_Expense_Id;
        DROP TABLE IF EXISTS #TimecardOtherPay;
        CREATE TABLE #TimecardOtherPay
            (
                [Timecard_Other_Pay_Id] [INT],
                [Timecard_Header_Id]    [BIGINT],
                [Timecard_Day_Id]       [BIGINT]
            );
        INSERT INTO #TimecardOtherPay
            (
                Timecard_Other_Pay_Id,
                Timecard_Header_Id,
                Timecard_Day_Id
            )
                    SELECT
                            t.Timecard_Other_Pay_Id,
                            t.Timecard_Header_Id,
                            t.Timecard_Day_Id
                    FROM
                            Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Other_Pay t
                        JOIN
                            #Tc_Timecard_Header                                tch
                                ON tch.Timecard_Header_Id = t.Timecard_Header_Id;
        INSERT INTO #TimecardOtherPay
            (
                Timecard_Other_Pay_Id,
                Timecard_Header_Id,
                Timecard_Day_Id
            )
                    SELECT
                            t.Timecard_Other_Pay_Id,
                            t.Timecard_Header_Id,
                            t.Timecard_Day_Id
                    FROM
                            Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Other_Pay t
                        JOIN
                            #Tc_Timecard_day                                   tcd
                                ON tcd.Timecard_Day_Id = t.Timecard_Day_Id;

        DROP TABLE IF EXISTS #TcTimecardMsgs;
        CREATE TABLE #TcTimecardMsgs
            (
                [Batch_Id]           [BIGINT],
                [Timecard_Header_Id] [BIGINT],
                [Message_Id]         [BIGINT]
            );
        INSERT INTO #TcTimecardMsgs
            (
                Batch_Id,
                Timecard_Header_Id,
                Message_Id
            )
                    SELECT
                            t.Batch_Id,
                            t.Timecard_Header_Id,
                            t.Message_Id
                    FROM
                            Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Msgs t
                        JOIN
                            #batch                                                 pb
                                ON pb.Batch_Id = t.Batch_Id;
        INSERT INTO #TcTimecardMsgs
            (
                Batch_Id,
                Timecard_Header_Id,
                Message_Id
            )
                    SELECT
                            t.Batch_Id,
                            t.Timecard_Header_Id,
                            t.Message_Id
                    FROM
                            Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Msgs t
                        JOIN
                            #Tc_Timecard_Header                                    tch
                                ON tch.Timecard_Header_Id = t.Timecard_Header_Id;
        DROP TABLE IF EXISTS #TcTimecard_BillingWorkers_Comp;
        SELECT
                t.Timecard_Billing_Workers_Comp_Id,
                t.Timecard_Header_Id
        INTO    #TcTimecard_BillingWorkers_Comp
        FROM
                Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Billing_Workers_Comp t
            JOIN
                #Tc_Timecard_Header                                                    tch
                    ON tch.Timecard_Header_Id = t.Timecard_Header_Id;
        DROP TABLE IF EXISTS #TcTimecardBillingDeduction;
        SELECT
                t.Timecard_Billing_Deduction_Id,
                t.Timecard_Header_Id
        INTO    #TcTimecardBillingDeduction
        FROM
                Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Billing_Deduction t
            JOIN
                #Tc_Timecard_Header                                                 tch
                    ON tch.Timecard_Header_Id = t.Timecard_Header_Id;
        DROP TABLE IF EXISTS #TcTimecardHeaderAdjustment;
        SELECT
                t.Timecard_Header_Adjustment_Id,
                t.Timecard_Header_Id
        INTO    #TcTimecardHeaderAdjustment
        FROM
                Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Header_Adjustment t
            JOIN
                #Tc_Timecard_Header                                                 tch
                    ON tch.Timecard_Header_Id = t.Timecard_Header_Id;
        DROP TABLE IF EXISTS #TcTimecardHeaderTk;
        SELECT
                t.Timecard_Header_Tk_Id,
                t.Timecard_Header_Id
        INTO    #TcTimecardHeaderTk
        FROM
                Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Header_Tk t
            JOIN
                #Tc_Timecard_Header                                         tch
                    ON tch.Timecard_Header_Id = t.Timecard_Header_Id;
        DROP TABLE IF EXISTS #TcTaxOverride;
        SELECT
                t.Tc_Tax_Override_Id,
                t.Timecard_Header_Id
        INTO    #TcTaxOverride
        FROM
                Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Tax_Override t
            JOIN
                #Tc_Timecard_Header                                   tch
                    ON tch.Timecard_Header_Id = t.Timecard_Header_Id;
        BEGIN TRY
            BEGIN TRAN tran1;
            DELETE FROM
            tcha
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Header_Adjustment tcha
                JOIN
                    #TcTimecardHeaderAdjustment                                         tch
                        ON tch.Timecard_Header_Adjustment_Id = tcha.Timecard_Header_Adjustment_Id;
            PRINT 'Delete records in Tc_Timecard_Header_Adjustment completed';
            DELETE FROM
            tk
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Header_Tk tk
                JOIN
                    #TcTimecardHeaderTk                                         tch
                        ON tch.Timecard_Header_Tk_Id = tk.Timecard_Header_Tk_Id;
            PRINT 'Delete records in Tc_Timecard_Header_Tk completed';
            DELETE FROM
            tax_override
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Tax_Override tax_override
                JOIN
                    #TcTaxOverride                                        tch
                        ON tch.Tc_Tax_Override_Id = tax_override.Tc_Tax_Override_Id;
            PRINT 'Delete records in Tc_Tax_Override completed';
            DELETE FROM
            tco
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Other_Pay tco
                JOIN
                    #TimecardOtherPay                                  tch
                        ON tch.Timecard_Other_Pay_Id = tco.Timecard_Other_Pay_Id;
            PRINT 'Delete records in Tc_Other_Pay completed';
            DELETE FROM
            msgs
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Msgs msgs
                JOIN
                    #TcTimecardMsgs                                        msg
                        ON msgs.Message_Id = msg.Message_Id;
            PRINT 'Delete records in Tc_Timecard_Msgs completed';

            DELETE FROM
            tcg
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Gross tcg
                JOIN
                    #Tc_Timecard_Gross                                      g
                        ON g.Timecard_Gross_Id = tcg.Timecard_Gross_Id;
            PRINT 'Delete records in Tc_Timecard_Gross completed';
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Expense_Alloc maintable
                JOIN
                    #TcExpenseAlloc                                                 tce
                        ON maintable.Timecard_Expense_Alloc_Id = tce.Timecard_Expense_Alloc_Id;
            PRINT 'Delete records in Tc_Timecard_Expense_Alloc completed';
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Expense maintable
                JOIN
                    #TcExpense                                       tce
                        ON maintable.Timecard_Expense_Id = tce.Timecard_Expense_Id;
            PRINT 'Delete records in Tc_Expense completed';
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Fringe maintable
                JOIN
                    #Tc_Fringe                                      fring
                        ON fring.Tc_Fringe_Id = maintable.Tc_Fringe_Id;
            PRINT 'Delete records in Tc_Fringe completed';

            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Eor_Tax maintable
                JOIN
                    #Ps_Eor_Tax                                      #Ps_Eor_Tax
                        ON #Ps_Eor_Tax.Ps_Eor_Tax_Id = maintable.Ps_Eor_Tax_Id;
            PRINT 'Delete records in Ps_Eor_Tax completed';
            PRINT 'tran1 completed';
            COMMIT TRANSACTION tran1;

            DELETE
                op
            FROM
                #TimecardOtherPay op
            WHERE
                EXISTS
                (
                    SELECT
                        1
                    FROM
                        Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Gross tcg
                    WHERE
                        tcg.Tc_Timecard_Day_Hnw_Payout_Id = op.Timecard_Day_Id
                );

            BEGIN TRAN Timecard_Day_1;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Day maintable
                JOIN
                    #TimecardOtherPay                                     op
                        ON op.Timecard_Day_Id = maintable.Timecard_Day_Id;

            PRINT 'Delete records in Tc_Timecard_Day_1 completed';
            COMMIT TRANSACTION Timecard_Day_1;

            DELETE
                gross
            FROM
                #Tc_Timecard_Gross gross
            WHERE
                EXISTS
                (
                    SELECT
                        1
                    FROM
                        Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Gross tcg
                    WHERE
                        tcg.Tc_Timecard_Day_Hnw_Payout_Id = gross.Timecard_Day_Id
                );
            BEGIN TRAN Timecard_Day_2;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Day maintable
                JOIN
                    #Tc_Timecard_Gross                                    tcg
                        ON tcg.Timecard_Day_Id = maintable.Timecard_Day_Id;

            PRINT 'Delete records in Tc_Timecard_Day 2 completed';
            COMMIT TRANSACTION Timecard_Day_2;

            DELETE
                tcd
            FROM
                #Tc_Timecard_day tcd
            WHERE
                EXISTS
                (
                    SELECT
                        1
                    FROM
                        Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Gross tcg
                    WHERE
                        tcg.Tc_Timecard_Day_Hnw_Payout_Id = tcd.Timecard_Day_Id
                );

            BEGIN TRAN Timecard_Day_3;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Day maintable
                JOIN
                    #Tc_Fringe                                            tcd
                        ON tcd.Timecard_Day_Id = maintable.Timecard_Day_Id;

            PRINT 'Delete records in Tc_Timecard_Day 3 completed';
            COMMIT TRANSACTION Timecard_Day_3;

            DELETE FROM
            tcd
            FROM
                    #Tc_Timecard_day                                        tcd
                JOIN
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Gross tcg
                        ON tcd.Timecard_Day_Id = tcg.Tc_Timecard_Day_Hnw_Payout_Id;

            BEGIN TRAN Timecard_Day_4;
            PRINT 'Delete records in Tc_Timecard_Day 4 Started';
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Day maintable
                JOIN
                    #Tc_Timecard_day                                      tcd
                        ON tcd.Timecard_Day_Id = maintable.Timecard_Day_Id
            WHERE
                    maintable.Timecard_Day_Id IN
                        (
                            SELECT
                                Timecard_Day_Id
                            FROM
                                #Tc_Timecard_day
                        );

            PRINT 'Delete records in Tc_Timecard_Day 4 completed';
            COMMIT TRANSACTION Timecard_Day_4;

            BEGIN TRAN billing_work_comp;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Billing_Workers_Comp maintable
                JOIN
                    #TcTimecard_BillingWorkers_Comp                                        comp
                        ON maintable.Timecard_Billing_Workers_Comp_Id = comp.Timecard_Billing_Workers_Comp_Id;

            COMMIT TRAN billing_work_comp;

            PRINT 'Delete records in Tc_Timecard_Billing_Workers_Comp completed';

            BEGIN TRAN Tc_Timecard_Billing_Deduction;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Billing_Deduction maintable
                JOIN
                    #TcTimecardBillingDeduction                                         bd
                        ON maintable.Timecard_Billing_Deduction_Id = bd.Timecard_Billing_Deduction_Id;
            PRINT 'Delete records in Tc_Timecard_Billing_Deduction completed';
            COMMIT TRANSACTION Tc_Timecard_Billing_Deduction;

            BEGIN TRAN Minor_Trust_Fund_Credit;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Eo_Eor_Employee_Minor_Trust_Fund_Credit maintable
                JOIN
                    #EoEorEmployeeMinorTrustFundCredit                                            tfc
                        ON tfc.Eor_Employee_Minor_Trust_Fund_Credit_Id = maintable.Eor_Employee_Minor_Trust_Fund_Credit_Id;
            PRINT 'Delete records in Eo_Eor_Employee_Minor_Trust_Fund_Credit completed';
            COMMIT TRANSACTION Minor_Trust_Fund_Credit;

            BEGIN TRAN Tc_Timecard_Deduction_Alloc;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Deduction_Alloc maintable
                JOIN
                    #TcTimecardDeductionAlloc                                         alloc
                        ON alloc.Timecard_Deduction_Alloc_Id = maintable.Timecard_Deduction_Alloc_Id;
            PRINT 'Delete records in Tc_Timecard_Deduction_Alloc completed';
            COMMIT TRANSACTION Tc_Timecard_Deduction_Alloc;

            BEGIN TRAN Tc_Timecard_Deduction;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Deduction maintable
                JOIN
                    #EoEorEmployeeMinorTrustFundCredit                          t
                        ON t.Timecard_Deduction_Id = maintable.Timecard_Deduction_Id;
            PRINT 'Delete records in Tc_Timecard_Deduction completed';
            COMMIT TRANSACTION Tc_Timecard_Deduction;

            BEGIN TRAN Tc_Timecard_Deduction1;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Deduction maintable
                JOIN
                    #TcTimecardDeductionAlloc                                   alloc
                        ON alloc.Timecard_Deduction_Id = maintable.Timecard_Deduction_Id;

            PRINT 'Delete records in Tc_Timecard_Deduction completed';
            COMMIT TRANSACTION Tc_Timecard_Deduction1;

            BEGIN TRAN Tc_Timecard_Deduction2;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Deduction maintable
                JOIN
                    #TcTimecardDeduction                                        tcd
                        ON maintable.Timecard_Deduction_Id = tcd.Timecard_Deduction_Id;
            PRINT 'Delete records in Tc_Timecard_Deduction completed';
            COMMIT TRANSACTION Tc_Timecard_Deduction2;
            --------------------------------  
            BEGIN TRAN Tc_Timecard_Billing_Fee;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Billing_Fee maintable
                JOIN
                    #Tc_Timecard_Header                                           tch
                        ON tch.Timecard_Header_Id = maintable.Timecard_Header_Id;
            PRINT 'Delete records in Tc_Timecard_Billing_Fee completed';
            COMMIT TRANSACTION Tc_Timecard_Billing_Fee;

            BEGIN TRAN Tc_Timecard_Billing_Fee;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Billing_Tax maintable
                JOIN
                    #Tc_Timecard_Header                                           tch
                        ON tch.Timecard_Header_Id = maintable.Timecard_Header_Id;
            PRINT 'Delete records in Tc_Timecard_Billing_Tax completed';
            COMMIT TRANSACTION Tc_Timecard_Billing_Fee;

            BEGIN TRAN Vi_Interface_Timecard_Deduction;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Vi_Interface_Timecard_Deduction maintable
                JOIN
                    #ViInterfaceTimecardDeduction                                         ded
                        ON maintable.Interface_Timecard_Id = ded.Interface_Timecard_Id;
            PRINT 'Delete records in Vi_Interface_Timecard_Deduction completed';
            COMMIT TRANSACTION Vi_Interface_Timecard_Deduction;

            BEGIN TRAN Ps_Stop_Payment_Detail;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Stop_Payment_Detail maintable
                JOIN
                    #psstoppaymentdetails                                        pss
                        ON pss.Stop_Payment_Detail_Id = maintable.Stop_Payment_Detail_Id;
            PRINT 'Delete records in Ps_Stop_Payment_Detail completed';
            COMMIT TRANSACTION Ps_Stop_Payment_Detail;

            BEGIN TRAN Ps_Stop_Payment_Detail1;
            DELETE
                    pay
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Stop_Payment_Detail pay
                JOIN
                    #pspayment                                                   ps
                        ON ps.Ps_Payment_Id = pay.Ps_Payment_Id;
            PRINT 'Delete records in Ps_Stop_Payment_Detail completed';
            COMMIT TRANSACTION Ps_Stop_Payment_Detail1;

            DELETE
                ps
            FROM
                #pspayment ps
            WHERE
                EXISTS
                (
                    SELECT
                        1
                    FROM
                        Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Payment pay
                    WHERE
                        pay.Ps_Payment_Reissue_From_Id = ps.Ps_Payment_Id
                );

            DELETE
                ps
            FROM
                #pspayment ps
            WHERE
                EXISTS
                (
                    SELECT
                        1
                    FROM
                        Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Payment pay
                    WHERE
                        pay.Ps_Payment_Void_From_Id = ps.Ps_Payment_Id
                );

            BEGIN TRAN Ps_Payment;
            DELETE
                    pay
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Payment pay
                JOIN
                    #pspayment                                       ps
                        ON ps.Ps_Payment_Id = pay.Ps_Payment_Id
            WHERE
                    NOT EXISTS
                (
                    SELECT
                        1
                    FROM
                        Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Payment reissue
                    WHERE
                        pay.Ps_Payment_Reissue_From_Id = reissue.Ps_Payment_Id
                )
                    AND NOT EXISTS
                (
                    SELECT
                        1
                    FROM
                        Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Payment void
                    WHERE
                        pay.Ps_Payment_Void_From_Id = void.Ps_Payment_Id
                );

            PRINT 'Delete records in Ps_Payment completed';
            COMMIT TRANSACTION Ps_Payment;

            ---FK_Ps_Payment_Ps_Payment_Reissue_From_Id_Ps_Payment
            DELETE
                ps
            FROM
                #paysheet ps
            WHERE
                EXISTS
                (
                    SELECT
                            1
                    FROM
                            Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Payment pay
                        JOIN
                            Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Payment pp
                                ON pay.Ps_Payment_Id = pp.Ps_Payment_Reissue_From_Id
                    WHERE
                            pay.Pay_Sheet_Id = ps.Pay_Sheet_Id
                );

            DELETE
                ps
            FROM
                #paysheet ps
            WHERE
                EXISTS
                (
                    SELECT
                            1
                    FROM
                            Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Payment pay
                        JOIN
                            Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Payment pp
                                ON pay.Ps_Payment_Id = pp.Ps_Payment_Void_From_Id
                    WHERE
                            pay.Pay_Sheet_Id = ps.Pay_Sheet_Id
                );


            BEGIN TRAN Ps_Payment1;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Payment maintable
                JOIN
                    #paysheet                                        ps
                        ON ps.Pay_Sheet_Id = maintable.Pay_Sheet_Id;

            --FK_Ps_Payment_Ps_Payment_Reissue_From_Id_Ps_Payment

            DELETE
                    ig
            FROM
                    #invoicegroups                                     ig
                JOIN
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Pay_Sheet ps
                        ON ps.Invoice_Group_Id = ig.Invoice_Group_Id
                JOIN
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Payment   pp
                        ON pp.Pay_Sheet_Id = ps.Pay_Sheet_Id
                JOIN
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Payment   ppreissue
                        ON pp.Ps_Payment_Id = ppreissue.Ps_Payment_Reissue_From_Id;

            DELETE
                    ig
            FROM
                    #invoicegroups                                     ig
                JOIN
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Pay_Sheet ps
                        ON ps.Invoice_Group_Id = ig.Invoice_Group_Id
                JOIN
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Payment   pp
                        ON pp.Pay_Sheet_Id = ps.Pay_Sheet_Id
                JOIN
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Payment   ppreissue
                        ON pp.Ps_Payment_Id = ppreissue.Ps_Payment_Void_From_Id;



            BEGIN TRAN Ps_Payment2;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Payment   maintable
                JOIN
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Pay_Sheet ps
                        ON ps.Pay_Sheet_Id = maintable.Pay_Sheet_Id
                JOIN
                    #invoicegroups                                     ig
                        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id;

            PRINT 'Delete records in Ps_Payment completed';
            COMMIT TRANSACTION Ps_Payment2;

            DELETE
                ps
            FROM
                #pspayment ps
            WHERE
                EXISTS
                (
                    SELECT
                        1
                    FROM
                        Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Payment reissue
                    WHERE
                        reissue.Ps_Payment_Reissue_From_Id = ps.Ps_Payment_Id
                );

            DELETE
                ps
            FROM
                #pspayment ps
            WHERE
                EXISTS
                (
                    SELECT
                        1
                    FROM
                        Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Payment void
                    WHERE
                        void.Ps_Payment_Void_From_Id = ps.Ps_Payment_Id
                );
            BEGIN TRANSACTION Ps_Payment3;

            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Payment maintable
                JOIN
                    #pspayment                                       ps
                        ON ps.Ps_Payment_Id = maintable.Ps_Payment_Id;

            PRINT 'Delete records in Ps_Payment completed';
            COMMIT TRANSACTION Ps_Payment3;

            BEGIN TRAN Vi_Interface_Timecard;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Vi_Interface_Timecard maintable
                JOIN
                    #ViInterfaceTimecard                                        ift
                        ON maintable.Interface_Timecard_Id = ift.Interface_Timecard_Id;
            PRINT 'Delete records in Vi_Interface_Timecard completed';
            COMMIT TRANSACTION Vi_Interface_Timecard;

            BEGIN TRAN Vi_Interface_Timecard1;
            DELETE FROM
            s
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Vi_Interface_Timecard s
                JOIN
                    #ViInterfaceBatch                                           vb
                        ON vb.Interface_Batch_Id = s.Interface_Batch_Id;
            PRINT 'Delete records in Vi_Interface_Timecard completed';
            COMMIT TRANSACTION Vi_Interface_Timecard1;

            BEGIN TRAN Vi_Interface_Timecard2;
            DELETE FROM
            s
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Vi_Interface_Timecard s
                JOIN
                    #Tc_Timecard_Header                                         tch
                        ON tch.Timecard_Header_Id = s.Timecard_Header_Id;
            PRINT 'Delete records in Vi_Interface_Timecard completed';
            COMMIT TRANSACTION Vi_Interface_Timecard2;

            DELETE
                tco
            FROM
                #TimecardOtherPay tco
            WHERE
                EXISTS
                (
                    SELECT
                        1
                    FROM
                        Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Header tchorig
                    WHERE
                        tco.Timecard_Header_Id = tchorig.Timecard_Header_Adjusted_From_Id
                );

            BEGIN TRAN Tc_Timecard_Header;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Header maintable
                JOIN
                    #TimecardOtherPay                                        op
                        ON op.Timecard_Header_Id = maintable.Timecard_Header_Id;

            PRINT 'Delete records in Tc_Timecard_Header completed';
            COMMIT TRANSACTION Tc_Timecard_Header;


            DELETE
                msg
            FROM
                #TcTimecardMsgs msg
            WHERE
                EXISTS
                (
                    SELECT
                        1
                    FROM
                        Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Header tchorig
                    WHERE
                        msg.Timecard_Header_Id = tchorig.Timecard_Header_Adjusted_From_Id
                );
            BEGIN TRAN Tc_Timecard_Header1;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Header maintable
                JOIN
                    #TcTimecardMsgs                                          msg
                        ON msg.Timecard_Header_Id = maintable.Timecard_Header_Id;

            PRINT 'Delete records in Tc_Timecard_Header completed';
            COMMIT TRANSACTION Tc_Timecard_Header1;

            DELETE
                tcg
            FROM
                #Tc_Timecard_Gross tcg
            WHERE
                EXISTS
                (
                    SELECT
                        1
                    FROM
                        Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Header tch
                    WHERE
                        tcg.Timecard_Header_Id = tch.Timecard_Header_Adjusted_From_Id
                );

            BEGIN TRAN Tc_Timecard_Header_2;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Header maintable
                JOIN
                    #Tc_Timecard_Gross                                       tcg
                        ON tcg.Timecard_Header_Id = maintable.Timecard_Header_Id;
            PRINT 'Delete records in Tc_Timecard_Header completed';
            COMMIT TRANSACTION Tc_Timecard_Header_2;

            DELETE
                t
            FROM
                #Tc_Fringe t
            WHERE
                EXISTS
                (
                    SELECT
                        1
                    FROM
                        Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Header tchorig
                    WHERE
                        t.Timecard_Header_Id = tchorig.Timecard_Header_Adjusted_From_Id
                );
            BEGIN TRAN Tc_Timecard_Header_3;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Header maintable
                JOIN
                    #Tc_Fringe                                               t
                        ON t.Timecard_Header_Id = maintable.Timecard_Header_Id;

            PRINT 'Delete records in Tc_Timecard_Header completed';
            COMMIT TRANSACTION Tc_Timecard_Header_3;

            DELETE
                adj
            FROM
                #TcTimecardHeaderTk adj
            WHERE
                EXISTS
                (
                    SELECT
                        1
                    FROM
                        Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Header tchorig
                    WHERE
                        adj.Timecard_Header_Id = tchorig.Timecard_Header_Adjusted_From_Id
                );
            BEGIN TRAN Tc_Timecard_Header_4;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Header maintable
                JOIN
                    #TcTimecardHeaderTk                                      adj
                        ON maintable.Timecard_Header_Id = adj.Timecard_Header_Id;

            PRINT 'Delete records in Tc_Timecard_Header completed';
            COMMIT TRANSACTION Tc_Timecard_Header_4;

            DELETE
                tco
            FROM
                #TcTaxOverride tco
            WHERE
                EXISTS
                (
                    SELECT
                        1
                    FROM
                        Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Header tchorig
                    WHERE
                        tco.Timecard_Header_Id = tchorig.Timecard_Header_Adjusted_From_Id
                );

            BEGIN TRAN Tc_Timecard_Header_5;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Header maintable
                JOIN
                    #TcTaxOverride                                           tch
                        ON maintable.Timecard_Header_Id = tch.Timecard_Header_Id;

            PRINT 'Delete records in Tc_Timecard_Header completed';
            COMMIT TRANSACTION Tc_Timecard_Header_5;

            DELETE
                adj
            FROM
                #TcTimecardHeaderAdjustment adj
            WHERE
                EXISTS
                (
                    SELECT
                        1
                    FROM
                        Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Header tchorig
                    WHERE
                        adj.Timecard_Header_Id = tchorig.Timecard_Header_Adjusted_From_Id
                );

            BEGIN TRAN Tc_Timecard_Header_6;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Header maintable
                JOIN
                    #TcTimecardHeaderAdjustment                              adj
                        ON maintable.Timecard_Header_Id = adj.Timecard_Header_Id;

            PRINT 'Delete records in Tc_Timecard_Header completed';
            COMMIT TRANSACTION Tc_Timecard_Header_6;

            BEGIN TRAN Tc_Timecard_Header_7;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Header maintable
                JOIN
                    #Ps_Eor_Tax                                              s
                        ON maintable.Timecard_Header_Id = s.Timecard_Header_Id;
            PRINT 'Delete records in Tc_Timecard_Header completed';
            COMMIT TRANSACTION Tc_Timecard_Header_7;

            DELETE
                tcd
            FROM
                #TcTimecard_BillingWorkers_Comp tcd
            WHERE
                EXISTS
                (
                    SELECT
                        1
                    FROM
                        Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Day t
                    WHERE
                        tcd.Timecard_Header_Id = t.Timecard_Header_Id
                );

            BEGIN TRAN Tc_Timecard_Header_8;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Header maintable
                JOIN
                    #TcTimecard_BillingWorkers_Comp                          s
                        ON maintable.Timecard_Header_Id = s.Timecard_Header_Id;
            PRINT 'Delete records in Tc_Timecard_Header completed';
            COMMIT TRANSACTION Tc_Timecard_Header_8;

            DELETE
                s
            FROM
                #TcTimecardBillingDeduction s
            WHERE
                EXISTS
                (
                    SELECT
                        1
                    FROM
                        Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Header tchorig
                    WHERE
                        s.Timecard_Header_Id = tchorig.Timecard_Header_Adjusted_From_Id
                );
            BEGIN TRAN Tc_Timecard_Header_9;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Header maintable
                JOIN
                    #TcTimecardBillingDeduction                              s
                        ON maintable.Timecard_Header_Id = s.Timecard_Header_Id;

            PRINT 'Delete records in Tc_Timecard_Header completed';
            COMMIT TRANSACTION Tc_Timecard_Header_9;

            DELETE
                ps
            FROM
                #paysheet ps
            WHERE
                EXISTS
                (
                    SELECT
                            1
                    FROM
                            Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Header tch
                        JOIN
                            Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Day    tcd
                                ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id
                    WHERE
                            tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                );

            BEGIN TRAN Tc_Timecard_Header_10;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Header maintable
                JOIN
                    #paysheet                                                ps
                        ON ps.Pay_Sheet_Id = maintable.Pay_Sheet_Id;

            PRINT 'Delete records in Tc_Timecard_Header completed';
            COMMIT TRANSACTION Tc_Timecard_Header_10;

            DELETE
                    pb
            FROM
                    #batch                                                   pb
                JOIN
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Header tch
                        ON tch.Batch_Id = pb.Batch_Id
            WHERE
                    EXISTS
                (
                    SELECT
                        1
                    FROM
                        Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Header tchorig
                    WHERE
                        tch.Timecard_Header_Id = tchorig.Timecard_Header_Adjusted_From_Id
                );
            BEGIN TRAN Tc_Timecard_Header_11;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Header maintable
                JOIN
                    #batch                                                   pb
                        ON pb.Batch_Id = maintable.Batch_Id;

            PRINT 'Delete records in Tc_Timecard_Header completed';
            COMMIT TRANSACTION Tc_Timecard_Header_11;

            BEGIN TRAN Vi_Interface_Audit;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Vi_Interface_Audit maintable
                JOIN
                    #ViInterfaceAudit                                        aud
                        ON maintable.Interface_Audit_Id = aud.Interface_Audit_Id;
            PRINT 'Delete records in Vi_Interface_Audit completed';
            COMMIT TRANSACTION Vi_Interface_Audit;

            DELETE
                tch
            FROM
                #Tc_Timecard_Header tch
            WHERE
                EXISTS
                (
                    SELECT
                        1
                    FROM
                        Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Header tchadj
                    WHERE
                        tch.Timecard_Header_Id = tchadj.Timecard_Header_Adjusted_From_Id
                );
            BEGIN TRAN Tc_Timecard_Header_13;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Header maintable
                JOIN
                    #Tc_Timecard_Header                                      tch
                        ON maintable.Timecard_Header_Id = tch.Timecard_Header_Id;

            PRINT 'Delete records in Tc_Timecard_Header completed';
            COMMIT TRANSACTION Tc_Timecard_Header_13;

            BEGIN TRAN Vi_Interface_Employee_1;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Vi_Interface_Employee maintable
                JOIN
                    #ViInterfaceEmployee                                        fe
                        ON maintable.Interface_Employee_Id = fe.Interface_Employee_Id;
            PRINT 'Delete records in Vi_Interface_Employee completed';
            COMMIT TRANSACTION Vi_Interface_Employee_1;

            BEGIN TRAN Vi_Interface_Timecard_Deduction;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Vi_Interface_Timecard_Deduction maintable
                JOIN
                    #ViInterfaceTimecardDeduction                                         iftd
                        ON maintable.Interface_Timecard_Id = iftd.Interface_Timecard_Id;
            PRINT 'Delete records in Vi_Interface_Timecard_Deduction completed';
            COMMIT TRANSACTION Vi_Interface_Timecard_Deduction;

            BEGIN TRAN Vi_Interface_Batch;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Vi_Interface_Batch maintable
                JOIN
                    #ViInterfaceBatch                                        tmp_vba
                        ON tmp_vba.Interface_Batch_Id = maintable.Interface_Batch_Id;
            PRINT 'Delete records in Vi_Interface_Batch completed';
            COMMIT TRANSACTION Vi_Interface_Batch;

            BEGIN TRAN Aa_Bank_Check_Num_Audit;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Aa_Bank_Check_Num_Audit maintable
                JOIN
                    #invoicegroups                                                inv
                        ON inv.Invoice_Group_Id = maintable.Invoice_Group_Id;
            PRINT 'Delete records in Aa_Bank_Check_Num_Audit completed';
            COMMIT TRANSACTION Aa_Bank_Check_Num_Audit;

            BEGIN TRAN Pa_Batch_Billing;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pa_Batch_Billing maintable
                JOIN
                    #batchbilling                                          b
                        ON b.Batch_Billing_Id = maintable.Batch_Billing_Id;
            PRINT 'Delete records in Pa_Batch_Billing completed';
            COMMIT TRANSACTION Pa_Batch_Billing;

            BEGIN TRAN Pa_Batch_Am_Tran;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pa_Batch_Am_Tran maintable
                JOIN
                    #batchamtran                                           trann
                        ON trann.Batch_Am_Tran_Id = maintable.Batch_Am_Tran_Id;
            PRINT 'Delete records in Pa_Batch_Am_Tran completed';
            COMMIT TRANSACTION Pa_Batch_Am_Tran;

            BEGIN TRAN Pa_Batch_Fee;

            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pa_Batch_Fee maintable
                JOIN
                    #batchfee                                          fee
                        ON fee.Batch_Fee_Id = maintable.Batch_Fee_Id;
            PRINT 'Delete records in Pa_Batch_Fee completed';
            COMMIT TRANSACTION Pa_Batch_Fee;

            BEGIN TRAN Pa_Batch_Defaults;

            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pa_Batch_Defaults maintable
                JOIN
                    #batchdefaults                                          defaults
                        ON defaults.Batch_Defaults_Id = maintable.Batch_Defaults_Id;
            PRINT 'Delete records in Pa_Batch_Defaults completed';
            COMMIT TRANSACTION Pa_Batch_Defaults;

            BEGIN TRAN Pa_Batch_Expense_Mapping;

            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pa_Batch_Expense_Costcode_Mapping maintable
                JOIN
                    #batchexpensecostcodemapping                                            cm
                        ON cm.Batch_Expense_Costcode_Mapping_Id = maintable.Batch_Expense_Costcode_Mapping_Id;
            PRINT 'Delete records in Pa_Batch_Expense_Costcode_Mapping completed';
            COMMIT TRANSACTION Pa_Batch_Expense_Mapping;

            BEGIN TRAN Pa_Batch_Gross_Costcode_Mapping;

            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pa_Batch_Gross_Costcode_Mapping maintable
                JOIN
                    #batchgrosscostcodemapping                                            gcm
                        ON gcm.Batch_Gross_Costcode_Mapping_Id = maintable.Batch_Gross_Costcode_Mapping_Id;
            PRINT 'Delete records in Pa_Batch_Gross_Costcode_Mapping completed';
            COMMIT TRANSACTION Pa_Batch_Gross_Costcode_Mapping;

            BEGIN TRAN Pa_Batch_Other_Pay_Mapping;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pa_Batch_Other_Pay_Costcode_Mapping maintable
                JOIN
                    #batchothercostcodemapping                                                boccm
                        ON boccm.Batch_Other_Pay_Costcode_Mapping_Id = maintable.Batch_Other_Pay_Costcode_Mapping_Id;
            PRINT 'Delete records in Pa_Batch_Other_Pay_Costcode_Mapping completed';
            COMMIT TRANSACTION Pa_Batch_Other_Pay_Mapping;


            --FK_Tc_Timecard_Deduction_Batch_Deduction_Id_Pa_Batch_Deduction
            DELETE
                tcd
            FROM
                #batchdeductions tcd
            WHERE
                EXISTS
                (
                    SELECT
                        1
                    FROM
                        Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Deduction td
                    WHERE
                        tcd.Batch_Deduction_Id = td.Batch_Deduction_Id
                );

            BEGIN TRAN Pa_Batch_Deduction;
            DELETE FROM
            ded
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pa_Batch_Deduction ded
                JOIN
                    #batchdeductions
                        ON #batchdeductions.Batch_Deduction_Id = ded.Batch_Deduction_Id;
            PRINT 'Delete records in Pa_Batch_Deduction completed';
            COMMIT TRANSACTION Pa_Batch_Deduction;

            BEGIN TRAN Pa_Batch_1;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pa_Batch maintable
                JOIN
                    #TcTimecardMsgs                                msg
                        ON maintable.Batch_Id = msg.Batch_Id;
            PRINT 'Delete records in Pa_Batch completed';
            COMMIT TRANSACTION Pa_Batch_1;

            DELETE
                pb
            FROM
                #batch pb
            WHERE
                EXISTS
                (
                    SELECT
                        1
                    FROM
                        Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pa_Batch_Deduction pbb
                    WHERE
                        pbb.Batch_Id = pb.Batch_Id
                );

            DELETE
                pb
            FROM
                #batch pb
            WHERE
                EXISTS
                (
                    SELECT
                        1
                    FROM
                        Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Header pbb
                    WHERE
                        pbb.Batch_Id = pb.Batch_Id
                );

            BEGIN TRAN Pa_Batch;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pa_Batch maintable
                JOIN
                    #batch                                         #batch
                        ON #batch.Batch_Id = maintable.Batch_Id;
            PRINT 'Delete records in Pa_Batch completed';
            COMMIT TRANSACTION Pa_Batch;

            BEGIN TRAN Ps_Deduction;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Deduction maintable
                JOIN
                    #psdeduction                                       #psdeduction
                        ON #psdeduction.Ps_Deduction_Id = maintable.Ps_Deduction_Id;
            PRINT 'Delete records in Pa_Batch completed';
            COMMIT TRANSACTION Ps_Deduction;

            DELETE
                ps
            FROM
                #paysheet ps
            WHERE
                EXISTS
                (
                    SELECT
                        1
                    FROM
                        Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Header tch
                    WHERE
                        tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                );

            BEGIN TRAN Ps_Pay_Sheet_1;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Pay_Sheet maintable
                JOIN
                    #paysheet                                          ps
                        ON ps.Pay_Sheet_Id = maintable.Pay_Sheet_Id;

            PRINT 'Delete records in Ps_Pay_Sheet completed';
            COMMIT TRANSACTION Ps_Pay_Sheet_1;

            DELETE
                ig
            FROM
                #invoicegroups ig
            WHERE
                EXISTS
                (
                    SELECT
                        1
                    FROM
                        Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Pay_Sheet ps
                    WHERE
                        ps.Invoice_Group_Id = ig.Invoice_Group_Id
                );

            BEGIN TRAN Ps_Pay_Sheet;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Pay_Sheet maintable
                JOIN
                    #invoicegroups                                     ig
                        ON ig.Invoice_Group_Id = maintable.Invoice_Group_Id;

            PRINT 'Delete records in Ps_Pay_Sheet completed';
            COMMIT TRANSACTION Ps_Pay_Sheet;

            BEGIN TRAN Pr_Invoice_Messages_3;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pr_Invoice_Messages maintable
                JOIN
                    #PrInvoiceMessages                                        msg
                        ON msg.Invoice_Messages_Id = maintable.Invoice_Messages_Id;
            PRINT 'Delete records in Pr_Invoice_Messages completed';
            COMMIT TRANSACTION Pr_Invoice_Messages_3;

            BEGIN TRAN Pr_Invoice_Messages_2;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pr_Invoice_Messages maintable
                JOIN
                    #invoicegroups                                            ing
                        ON ing.Invoice_Group_Id = maintable.Invoice_Group_Id;
            PRINT 'Delete records in Pr_Invoice_Messages completed';
            COMMIT TRANSACTION Pr_Invoice_Messages_2;

            BEGIN TRAN Pr_Invoice_Messages_1;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pr_Invoice_Messages maintable
                JOIN
                    #invoice                                                  inv
                        ON inv.Invoice_Id = maintable.Invoice_Id;
            PRINT 'Delete records in Pr_Invoice_Messages completed';
            COMMIT TRANSACTION Pr_Invoice_Messages_1;

            BEGIN TRAN Pr_Invoice_Messages;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pr_Invoice_Messages maintable
                JOIN
                    #invoicesheet                                             s
                        ON s.Invoice_Sheet_Id = maintable.Invoice_Sheet_Id;
            PRINT 'Delete records in Pr_Invoice_Messages completed';
            COMMIT TRANSACTION Pr_Invoice_Messages;

            BEGIN TRAN Pr_Invoice_Sheet;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pr_Invoice_Sheet maintable
                JOIN
                    #invoicesheet                                          #invoicesheet
                        ON #invoicesheet.Invoice_Sheet_Id = maintable.Invoice_Sheet_Id;
            PRINT 'Delete records in Pr_Invoice_Sheet completed';
            COMMIT TRANSACTION Pr_Invoice_Sheet;

            DELETE
                invoice
            FROM
                #invoice #invoice
            WHERE
                EXISTS
                (
                    SELECT
                        1
                    FROM
                        Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pa_Batch pb
                    WHERE
                        #invoice.Invoice_Id = pb.Invoice_Id
                );
            BEGIN TRAN Pr_Invoice;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pr_Invoice maintable
                JOIN
                    #invoice                                         #invoice
                        ON #invoice.Invoice_Id = maintable.Invoice_Id;
            PRINT 'Delete records in Pr_Invoice completed';
            COMMIT TRANSACTION Pr_Invoice;

            DELETE
                tcd
            FROM
                #EoEorEmployeeDeduction tcd
            WHERE
                EXISTS
                (
                    SELECT
                        1
                    FROM
                        Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Deduction t
                    WHERE
                        t.Eor_Employee_Deduction_Id = tcd.Eor_Employee_Deduction_Id
                );

            BEGIN TRAN Eo_Eor_Employee_Deduction;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Eo_Eor_Employee_Deduction maintable
                JOIN
                    #EoEorEmployeeDeduction                                         ded
                        ON ded.Eor_Employee_Deduction_Id = maintable.Eor_Employee_Deduction_Id;
            PRINT 'Delete records in Eo_Eor_Employee_Deduction completed';
            COMMIT TRANSACTION Eo_Eor_Employee_Deduction;

            BEGIN TRAN Ps_Gtn_Messages_2;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Gtn_Messages maintable
                JOIN
                    #PsGtnMessages                                        msg
                        ON msg.Gtn_Messages_Id = maintable.Gtn_Messages_Id;
            PRINT 'Delete records in Ps_Gtn_Messages completed';
            COMMIT TRANSACTION Ps_Gtn_Messages_2;

            BEGIN TRAN Ps_Gtn_Messages_1;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Gtn_Messages maintable
                JOIN
                    #paysheet
                        ON #paysheet.Pay_Sheet_Id = maintable.Pay_Sheet_Id;
            PRINT 'Delete records in Ps_Gtn_Messages completed';
            COMMIT TRANSACTION Ps_Gtn_Messages_1;

            BEGIN TRAN Ps_Gtn_Messages;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Gtn_Messages maintable
                JOIN
                    #invoicegroups                                        ig
                        ON ig.Invoice_Group_Id = maintable.Invoice_Group_Id;
            PRINT 'Delete records in Ps_Gtn_Messages completed';
            COMMIT TRANSACTION Ps_Gtn_Messages;

            BEGIN TRAN Rp_Print_Audit;
            DELETE FROM
            rpa
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Rp_Print_Audit rpa
                JOIN
                    #invoicegroups                                       ig
                        ON ig.Invoice_Group_Id = rpa.Invoice_Group_Id;
            PRINT 'Delete records in Rp_Print_Audit completed';

            COMMIT TRANSACTION Rp_Print_Audit;

            DELETE FROM
            rpa
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Rp_Submit_Report_Audit rpa
                JOIN
                    #invoicegroups                                               ig
                        ON ig.Invoice_Group_Id = rpa.Invoice_Group_Id;
            PRINT 'Delete records in Rp_Submit_Report_Audit completed';

            BEGIN TRAN Pr_Invoice_Group_1;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pr_Invoice_Group maintable
                JOIN
                    #EoEorEmployeeMinorTrustFundCredit                     t
                        ON maintable.Invoice_Group_Id = t.Invoice_Group_Id;
            PRINT 'Delete records in Pr_Invoice_Group completed';
            COMMIT TRANSACTION Pr_Invoice_Group_1;

            DELETE
                ig
            FROM
                #invoicegroups ig
            WHERE
                EXISTS
                (
                    SELECT
                        1
                    FROM
                        Caps_Pay_Payroll_Dev_Redesign.CapsPay.Eo_Eor_Employee_Deduction ed
                    WHERE
                        ed.Invoice_Group_Id = ig.Invoice_Group_Id
                );

            DELETE
                ig
            FROM
                #invoicegroups ig
            WHERE
                EXISTS
                (
                    SELECT
                        1
                    FROM
                        Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pr_Invoice ed
                    WHERE
                        ed.Invoice_Group_Id = ig.Invoice_Group_Id
                );

            BEGIN TRAN Pr_Invoice_Group;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pr_Invoice_Group maintable
                JOIN
                    #invoicegroups                                         #invoicegroups
                        ON #invoicegroups.Invoice_Group_Id = maintable.Invoice_Group_Id;

            PRINT 'Delete records in Pr_Invoice_Group completed';
            COMMIT TRANSACTION Pr_Invoice_Group;
        END TRY
        BEGIN CATCH
            ROLLBACK TRANSACTION tran1;
            ROLLBACK TRANSACTION Timecard_Day_1;
            ROLLBACK TRANSACTION Timecard_Day_2;
            ROLLBACK TRANSACTION Timecard_Day_3;
            ROLLBACK TRANSACTION Timecard_Day_4;
            ROLLBACK TRAN billing_work_comp;
            ROLLBACK TRANSACTION Tc_Timecard_Billing_Deduction;
            ROLLBACK TRANSACTION Minor_Trust_Fund_Credit;
            ROLLBACK TRANSACTION Tc_Timecard_Deduction_Alloc;
            ROLLBACK TRANSACTION Tc_Timecard_Deduction;
            ROLLBACK TRANSACTION Tc_Timecard_Deduction1;
            ROLLBACK TRANSACTION Tc_Timecard_Deduction2;
            ROLLBACK TRANSACTION Tc_Timecard_Billing_Fee;
            ROLLBACK TRANSACTION Tc_Timecard_Billing_Fee;
            ROLLBACK TRANSACTION Vi_Interface_Timecard_Deduction;
            ROLLBACK TRANSACTION Ps_Stop_Payment_Detail;
            ROLLBACK TRANSACTION Ps_Stop_Payment_Detail1;
            ROLLBACK TRANSACTION Ps_Payment;
            ROLLBACK TRANSACTION Ps_Payment1;
            ROLLBACK TRANSACTION Ps_Payment2;
            ROLLBACK TRANSACTION Ps_Payment3;
            ROLLBACK TRANSACTION Vi_Interface_Timecard;
            ROLLBACK TRANSACTION Vi_Interface_Timecard1;
            ROLLBACK TRANSACTION Vi_Interface_Timecard2;
            ROLLBACK TRANSACTION Tc_Timecard_Header;
            ROLLBACK TRANSACTION Tc_Timecard_Header1;
            ROLLBACK TRANSACTION Tc_Timecard_Header_2;
            ROLLBACK TRANSACTION Tc_Timecard_Header_3;
            ROLLBACK TRANSACTION Tc_Timecard_Header_4;
            ROLLBACK TRANSACTION Tc_Timecard_Header_5;
            ROLLBACK TRANSACTION Tc_Timecard_Header_6;
            ROLLBACK TRANSACTION Tc_Timecard_Header_7;
            ROLLBACK TRANSACTION Tc_Timecard_Header_8;
            ROLLBACK TRANSACTION Tc_Timecard_Header_9;
            ROLLBACK TRANSACTION Tc_Timecard_Header_10;
            ROLLBACK TRANSACTION Tc_Timecard_Header_11;
            ROLLBACK TRANSACTION Vi_Interface_Audit;
            ROLLBACK TRANSACTION Tc_Timecard_Header_13;
            ROLLBACK TRANSACTION Vi_Interface_Employee_1;
            ROLLBACK TRANSACTION Vi_Interface_Timecard_Deduction;
            ROLLBACK TRANSACTION Vi_Interface_Batch;
            ROLLBACK TRANSACTION Aa_Bank_Check_Num_Audit;
            ROLLBACK TRANSACTION Pa_Batch_Billing;
            ROLLBACK TRANSACTION Pa_Batch_Am_Tran;
            ROLLBACK TRANSACTION Pa_Batch_Fee;
            ROLLBACK TRANSACTION Pa_Batch_Defaults;
            ROLLBACK TRANSACTION Pa_Batch_Expense_Mapping;
            ROLLBACK TRANSACTION Pa_Batch_Gross_Costcode_Mapping;
            ROLLBACK TRANSACTION Pa_Batch_Other_Pay_Mapping;
            ROLLBACK TRANSACTION Pa_Batch_Deduction;
            ROLLBACK TRANSACTION Pa_Batch_1;
            ROLLBACK TRANSACTION Pa_Batch;
            ROLLBACK TRANSACTION Ps_Deduction;
            ROLLBACK TRANSACTION Ps_Pay_Sheet_1;
            ROLLBACK TRANSACTION Ps_Pay_Sheet;
            ROLLBACK TRANSACTION Pr_Invoice_Messages_3;
            ROLLBACK TRANSACTION Pr_Invoice_Messages_2;
            ROLLBACK TRANSACTION Pr_Invoice_Messages_1;
            ROLLBACK TRANSACTION Pr_Invoice_Messages;
            ROLLBACK TRANSACTION Pr_Invoice_Sheet;
            ROLLBACK TRANSACTION Pr_Invoice;
            ROLLBACK TRANSACTION Eo_Eor_Employee_Deduction;
            ROLLBACK TRANSACTION Ps_Gtn_Messages_2;
            ROLLBACK TRANSACTION Ps_Gtn_Messages_1;
            ROLLBACK TRANSACTION Ps_Gtn_Messages;
            ROLLBACK TRANSACTION Rp_Print_Audit;
            ROLLBACK TRANSACTION Pr_Invoice_Group_1;
            ROLLBACK TRANSACTION Pr_Invoice_Group;
            THROW;
        END CATCH;
    END;