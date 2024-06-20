USE Caps_Pay_Payroll_Dev_Redesign;
GO
--SET ANSI_NULLS ON;
--GO
--SET QUOTED_IDENTIFIER ON;
--GO
--CREATE PROCEDURE CapsPay.usp_data_archivea
--AS

BEGIN
    SET NOCOUNT ON;
    DECLARE @archivedate DATE = DATEADD(YEAR, -9, GETDATE());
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

    --UPDATE #TimecardOtherPay
    --SET Timecard_Day_Id =NULL
    --WHERE Timecard_Day_Id = -1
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
    BEGIN
        BEGIN TRY
            --BEGIN TRANSACTION BULK_INSERT_DATA;
            /*
            -----------------INSERTING DATA INTO ARCHIVE ----------------
            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Aa_Bank_Check_Num_Audit ON;
            INSERT INTO Capspay_Data_Archive.CapsPay.Aa_Bank_Check_Num_Audit
            (
                Bank_Check_Num_Audit_Id,
                Bank_Id,
                Invoice_Group_Id,
                From_Check_Num,
                To_Check_Num,
                Updated_By,
                Created_On,
                Is_Deleted,
                Archived_On
            )
            SELECT DISTINCT
                   aud.Bank_Check_Num_Audit_Id,
                   aud.Bank_Id,
                   aud.Invoice_Group_Id,
                   aud.From_Check_Num,
                   aud.To_Check_Num,
                   aud.Updated_By,
                   aud.Created_On,
                   aud.Is_Deleted,
                   GETDATE() AS Archived_On
            FROM #aa_bank_check_num_audit aa
                JOIN Caps_Pay_Payroll_Dev_Redesign.CapsPay.Aa_Bank_Check_Num_Audit aud
                    ON aud.Bank_Check_Num_Audit_Id = aa.Bank_Check_Num_Audit_Id;
            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Aa_Bank_Check_Num_Audit OFF;

            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Pa_Batch ON;
            INSERT INTO Capspay_Data_Archive.CapsPay.Pa_Batch
            (
                Batch_Id,
                Project_Id,
                Office_Id,
                Invoice_Office_Id,
                Location_Id,
                Project_Location_Id,
                Client_Prod_Job_Num_Id,
                Invoice_Id,
                Signatory_Number,
                Signatory_Account,
                Batch_Type,
                Batch_Description,
                Batch_Status,
                Pre_Consol_Status,
                Pay_Date,
                Due_Date,
                Work_Start_Date,
                Is_Use_French_Hours,
                Is_Allow_Walking_Meals,
                Is_Waive_Mp,
                Is_Ignore_Premium_Ot,
                Is_Allow_Premium_Ot,
                Is_Travel_At_Ot_Prem_Rate,
                Is_Ignore_Producers_Week,
                Am_Transaction_Num,
                French_Hours_Day_1,
                French_Hours_Day_2,
                French_Hours_Day_3,
                French_Hours_Day_4,
                French_Hours_Day_5,
                French_Hours_Day_6,
                French_Hours_Day_7,
                Is_Suppress_Reg_Pay,
                Default_Work_Zone,
                Is_Default_On_Prod,
                Process_Status,
                Check_Memo,
                Check_Pay_Period_Override,
                Is_Internal_Use,
                Is_Rxd_From_Client,
                Is_Deleted,
                Update_Count,
                Updated_On,
                Created_On,
                Updated_By,
                Is_Etc_Batch,
                Is_Reviewed,
                Is_Cfwt_Exempt,
                Project_Special_Rule_Id,
                Source,
                Arrival_Date_Time,
                Submitted_Date_Time,
                Created_By,
                First_PreInvoiced_Date_Time,
                Payroll_Soruce_Id,
                Is_Do_Not_Display_Checks,
                ECAD,
                Is_Master_Filed,
                Master_Filed_Updated_By,
                Is_Checked_Keyed,
                Checked_Keyed_Updated_By,
                Is_Audit_Sent,
                Audit_Sent,
                Is_Followed_Up,
                Followed_Up,
                Notes,
                Is_QC_QA,
                QC_QA_Updated_By,
                QC_QA_Updated_On,
                Master_Filed_Updated_On,
                Checked_Keyed_Updated_On,
                Audit_Sent_Updated_On,
                Followed_Up_Updated_On,
                Notes_Updated_On,
                Is_Live_Checks_Only,
                Is_Client_Approved,
                Client_Approved_On,
                Client_Approved_Updated_On,
                Runner,
                WC_Type,
                Duplicate_Check,
                Is_Questions_Sent,
                Invoice_Sent,
                Cover_Sheet_Notes,
                Is_Checks_Return_To_Coordinator,
                Is_Check_Copies,
                Is_Invoice_Only,
                Cover_Sheet_Contract_Type,
                Is_Mail_Checks,
                Batch_Cover_Sheet_Updated_By,
                Is_Mail_Checks_Except_For_These_Names,
                Arrival_Time,
                Audit_Sent_Time,
                Payroll_Input_Id,
                Archived_On
            )
            SELECT DISTINCT
                   pb.Batch_Id,
                   pb.Project_Id,
                   pb.Office_Id,
                   pb.Invoice_Office_Id,
                   pb.Location_Id,
                   pb.Project_Location_Id,
                   pb.Client_Prod_Job_Num_Id,
                   pb.Invoice_Id,
                   pb.Signatory_Number,
                   pb.Signatory_Account,
                   pb.Batch_Type,
                   pb.Batch_Description,
                   pb.Batch_Status,
                   pb.Pre_Consol_Status,
                   pb.Pay_Date,
                   pb.Due_Date,
                   pb.Work_Start_Date,
                   pb.Is_Use_French_Hours,
                   pb.Is_Allow_Walking_Meals,
                   pb.Is_Waive_Mp,
                   pb.Is_Ignore_Premium_Ot,
                   pb.Is_Allow_Premium_Ot,
                   pb.Is_Travel_At_Ot_Prem_Rate,
                   pb.Is_Ignore_Producers_Week,
                   pb.Am_Transaction_Num,
                   pb.French_Hours_Day_1,
                   pb.French_Hours_Day_2,
                   pb.French_Hours_Day_3,
                   pb.French_Hours_Day_4,
                   pb.French_Hours_Day_5,
                   pb.French_Hours_Day_6,
                   pb.French_Hours_Day_7,
                   pb.Is_Suppress_Reg_Pay,
                   pb.Default_Work_Zone,
                   pb.Is_Default_On_Prod,
                   pb.Process_Status,
                   pb.Check_Memo,
                   pb.Check_Pay_Period_Override,
                   pb.Is_Internal_Use,
                   pb.Is_Rxd_From_Client,
                   pb.Is_Deleted,
                   pb.Update_Count,
                   pb.Updated_On,
                   pb.Created_On,
                   pb.Updated_By,
                   pb.Is_Etc_Batch,
                   pb.Is_Reviewed,
                   pb.Is_Cfwt_Exempt,
                   pb.Project_Special_Rule_Id,
                   pb.Source,
                   pb.Arrival_Date_Time,
                   pb.Submitted_Date_Time,
                   pb.Created_By,
                   pb.First_PreInvoiced_Date_Time,
                   pb.Payroll_Soruce_Id,
                   pb.Is_Do_Not_Display_Checks,
                   pb.ECAD,
                   pb.Is_Master_Filed,
                   pb.Master_Filed_Updated_By,
                   pb.Is_Checked_Keyed,
                   pb.Checked_Keyed_Updated_By,
                   pb.Is_Audit_Sent,
                   pb.Audit_Sent,
                   pb.Is_Followed_Up,
                   pb.Followed_Up,
                   pb.Notes,
                   pb.Is_QC_QA,
                   pb.QC_QA_Updated_By,
                   pb.QC_QA_Updated_On,
                   pb.Master_Filed_Updated_On,
                   pb.Checked_Keyed_Updated_On,
                   pb.Audit_Sent_Updated_On,
                   pb.Followed_Up_Updated_On,
                   pb.Notes_Updated_On,
                   pb.Is_Live_Checks_Only,
                   pb.Is_Client_Approved,
                   pb.Client_Approved_On,
                   pb.Client_Approved_Updated_On,
                   pb.Runner,
                   pb.WC_Type,
                   pb.Duplicate_Check,
                   pb.Is_Questions_Sent,
                   pb.Invoice_Sent,
                   pb.Cover_Sheet_Notes,
                   pb.Is_Checks_Return_To_Coordinator,
                   pb.Is_Check_Copies,
                   pb.Is_Invoice_Only,
                   pb.Cover_Sheet_Contract_Type,
                   pb.Is_Mail_Checks,
                   pb.Batch_Cover_Sheet_Updated_By,
                   pb.Is_Mail_Checks_Except_For_These_Names,
                   pb.Arrival_Time,
                   pb.Audit_Sent_Time,
                   pb.Payroll_Input_Id,
                   GETDATE() AS Archived_On
            FROM #batch b
                JOIN Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pa_Batch pb
                    ON pb.Batch_Id = b.Batch_Id;
            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Pa_Batch OFF;

            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Pa_Batch_Am_Tran ON;
            INSERT INTO Capspay_Data_Archive.CapsPay.Pa_Batch_Am_Tran
            (
                Batch_Am_Tran_Id,
                Batch_Id,
                State,
                Job_Number,
                Transno,
                Archived_On
            )
            SELECT DISTINCT
                   s.Batch_Am_Tran_Id,
                   s.Batch_Id,
                   s.State,
                   s.Job_Number,
                   s.Transno,
                   GETDATE() AS Archived_On
            FROM #batchamtran t
                JOIN Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pa_Batch_Am_Tran s
                    ON s.Batch_Am_Tran_Id = t.Batch_Am_Tran_Id;
            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Pa_Batch_Am_Tran OFF;

            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Pa_Batch_Billing ON;
            INSERT INTO Capspay_Data_Archive.CapsPay.Pa_Batch_Billing
            (
                Batch_Billing_Id,
                Batch_Id,
                Fee_Type_Id,
                Amount,
                Calc_By,
                Tk1_Val,
                Tk2_Val,
                Tk3_Val,
                Tk4_Val,
                Tk5_Val,
                Tk6_Val,
                Tk7_Val,
                Tk8_Val,
                Tk9_Val,
                Tk10_Val,
                Description,
                Is_Deleted,
                Update_Count,
                Created_On,
                Updated_On,
                Updated_By,
                Archived_On
            )
            SELECT DISTINCT
                   s.Batch_Billing_Id,
                   s.Batch_Id,
                   s.Fee_Type_Id,
                   s.Amount,
                   s.Calc_By,
                   s.Tk1_Val,
                   s.Tk2_Val,
                   s.Tk3_Val,
                   s.Tk4_Val,
                   s.Tk5_Val,
                   s.Tk6_Val,
                   s.Tk7_Val,
                   s.Tk8_Val,
                   s.Tk9_Val,
                   s.Tk10_Val,
                   s.Description,
                   s.Is_Deleted,
                   s.Update_Count,
                   s.Created_On,
                   s.Updated_On,
                   s.Updated_By,
                   GETDATE() AS Archived_On
            FROM #batchbilling b
                JOIN Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pa_Batch_Billing s
                    ON s.Batch_Billing_Id = b.Batch_Billing_Id;
            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Pa_Batch_Billing OFF;

            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Pa_Batch_Deduction ON;
            INSERT INTO Capspay_Data_Archive.CapsPay.Pa_Batch_Deduction
            (
                Batch_Deduction_Id,
                Batch_Id,
                Deduction_Type_Id,
                Deduction_Date,
                Is_Billable_Deduction,
                Tk1_Val,
                Tk2_Val,
                Tk3_Val,
                Tk4_Val,
                Tk5_Val,
                Tk6_Val,
                Tk7_Val,
                Tk8_Val,
                Tk9_Val,
                Tk10_Val,
                Calc_By,
                Calc_Rate,
                Pr_Vendor_Id,
                Note,
                Is_Deleted,
                Update_Count,
                Created_On,
                Updated_On,
                Updated_By,
                Archived_On
            )
            SELECT DISTINCT
                   s.Batch_Deduction_Id,
                   s.Batch_Id,
                   s.Deduction_Type_Id,
                   s.Deduction_Date,
                   s.Is_Billable_Deduction,
                   s.Tk1_Val,
                   s.Tk2_Val,
                   s.Tk3_Val,
                   s.Tk4_Val,
                   s.Tk5_Val,
                   s.Tk6_Val,
                   s.Tk7_Val,
                   s.Tk8_Val,
                   s.Tk9_Val,
                   s.Tk10_Val,
                   s.Calc_By,
                   s.Calc_Rate,
                   s.Pr_Vendor_Id,
                   s.Note,
                   s.Is_Deleted,
                   s.Update_Count,
                   s.Created_On,
                   s.Updated_On,
                   s.Updated_By,
                   GETDATE() AS Archived_On
            FROM #batchdeductions d
                JOIN Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pa_Batch_Deduction s
                    ON s.Batch_Deduction_Id = d.Batch_Deduction_Id;
            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Pa_Batch_Deduction OFF;

            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Pa_Batch_Defaults ON;
            INSERT INTO Capspay_Data_Archive.CapsPay.Pa_Batch_Defaults
            (
                Batch_Defaults_Id,
                Batch_Id,
                Shoot_Date,
                Work_Zone,
                Crew_Call_Time,
                Is_Ndb_Flag,
                Is_Walking_Meal,
                Is_Grace_Meal1,
                Is_Grace_Meal2,
                Is_Grace_Wrap,
                Time_In,
                Time_M1_Out,
                Time_M1_In,
                Time_Out,
                Tk1_Val,
                Tk2_Val,
                Tk3_Val,
                Tk4_Val,
                Tk5_Val,
                Tk6_Val,
                Tk7_Val,
                Tk8_Val,
                Tk9_Val,
                Tk10_Val,
                Is_Deleted,
                Update_Count,
                Updated_On,
                Updated_By,
                Project_Location_Id,
                Archived_On
            )
            SELECT DISTINCT
                   s.Batch_Defaults_Id,
                   s.Batch_Id,
                   s.Shoot_Date,
                   s.Work_Zone,
                   s.Crew_Call_Time,
                   s.Is_Ndb_Flag,
                   s.Is_Walking_Meal,
                   s.Is_Grace_Meal1,
                   s.Is_Grace_Meal2,
                   s.Is_Grace_Wrap,
                   s.Time_In,
                   s.Time_M1_Out,
                   s.Time_M1_In,
                   s.Time_Out,
                   s.Tk1_Val,
                   s.Tk2_Val,
                   s.Tk3_Val,
                   s.Tk4_Val,
                   s.Tk5_Val,
                   s.Tk6_Val,
                   s.Tk7_Val,
                   s.Tk8_Val,
                   s.Tk9_Val,
                   s.Tk10_Val,
                   s.Is_Deleted,
                   s.Update_Count,
                   s.Updated_On,
                   s.Updated_By,
                   s.Project_Location_Id,
                   GETDATE() AS Archived_On
            FROM #batchdefaults d
                JOIN Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pa_Batch_Defaults s
                    ON s.Batch_Defaults_Id = d.Batch_Defaults_Id;
            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Pa_Batch_Defaults OFF;

            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Pa_Batch_Expense_Costcode_Mapping ON;
            INSERT INTO Capspay_Data_Archive.CapsPay.Pa_Batch_Expense_Costcode_Mapping
            (
                Batch_Expense_Costcode_Mapping_Id,
                Batch_Id,
                Expense_Definition_Id,
                Contract_Id,
                Union_Contract_Id,
                Schedule_Id,
                Schedule_Occupation_Id,
                Hire_Location_Id,
                Work_Zone,
                Is_Prod,
                Tk1_Val,
                Tk2_Val,
                Tk3_Val,
                Tk4_Val,
                Tk5_Val,
                Tk6_Val,
                Tk7_Val,
                Tk8_Val,
                Tk9_Val,
                Tk10_Val,
                Is_Deleted,
                Update_Count,
                Updated_On,
                Updated_By,
                Contract_Type_Id,
                Budget_Type_Id,
                Archived_On
            )
            SELECT DISTINCT
                   s.Batch_Expense_Costcode_Mapping_Id,
                   s.Batch_Id,
                   s.Expense_Definition_Id,
                   s.Contract_Id,
                   s.Union_Contract_Id,
                   s.Schedule_Id,
                   s.Schedule_Occupation_Id,
                   s.Hire_Location_Id,
                   s.Work_Zone,
                   s.Is_Prod,
                   s.Tk1_Val,
                   s.Tk2_Val,
                   s.Tk3_Val,
                   s.Tk4_Val,
                   s.Tk5_Val,
                   s.Tk6_Val,
                   s.Tk7_Val,
                   s.Tk8_Val,
                   s.Tk9_Val,
                   s.Tk10_Val,
                   s.Is_Deleted,
                   s.Update_Count,
                   s.Updated_On,
                   s.Updated_By,
                   s.Contract_Type_Id,
                   s.Budget_Type_Id,
                   GETDATE() AS Archived_On
            FROM #batchexpensecostcodemapping t
                JOIN Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pa_Batch_Expense_Costcode_Mapping s
                    ON s.Batch_Expense_Costcode_Mapping_Id = t.Batch_Expense_Costcode_Mapping_Id;
            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Pa_Batch_Expense_Costcode_Mapping OFF;

            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Pa_Batch_Fee ON;
            INSERT INTO Capspay_Data_Archive.CapsPay.Pa_Batch_Fee
            (
                Batch_Fee_Id,
                Batch_Id,
                Fee_Type_Id,
                Is_Flat_Fee_For_Batch,
                Is_Default,
                Rate,
                Amount,
                Min_Invoice_Amt,
                Min_Person_Invoice_Amt,
                Cap_Person_Invoice_Amt,
                Min_Person_Day_Invoice_Amt,
                Cap_Person_Day_Invoice_Amt,
                Min_Person_Period_Invoice_Amt,
                Cap_Person_Period_Invoice_Amt,
                Cap_Total_Invoice_Amt,
                Tk1_Val,
                Tk2_Val,
                Tk3_Val,
                Tk4_Val,
                Tk5_Val,
                Tk6_Val,
                Tk7_Val,
                Tk8_Val,
                Tk9_Val,
                Tk10_Val,
                Is_Deleted,
                Update_Count,
                Created_On,
                Updated_On,
                Updated_By,
                Archived_On
            )
            SELECT DISTINCT
                   fee.Batch_Fee_Id,
                   fee.Batch_Id,
                   fee.Fee_Type_Id,
                   fee.Is_Flat_Fee_For_Batch,
                   fee.Is_Default,
                   fee.Rate,
                   fee.Amount,
                   fee.Min_Invoice_Amt,
                   fee.Min_Person_Invoice_Amt,
                   fee.Cap_Person_Invoice_Amt,
                   fee.Min_Person_Day_Invoice_Amt,
                   fee.Cap_Person_Day_Invoice_Amt,
                   fee.Min_Person_Period_Invoice_Amt,
                   fee.Cap_Person_Period_Invoice_Amt,
                   fee.Cap_Total_Invoice_Amt,
                   fee.Tk1_Val,
                   fee.Tk2_Val,
                   fee.Tk3_Val,
                   fee.Tk4_Val,
                   fee.Tk5_Val,
                   fee.Tk6_Val,
                   fee.Tk7_Val,
                   fee.Tk8_Val,
                   fee.Tk9_Val,
                   fee.Tk10_Val,
                   fee.Is_Deleted,
                   fee.Update_Count,
                   fee.Created_On,
                   fee.Updated_On,
                   fee.Updated_By,
                   GETDATE() AS Archived_On
            FROM #batchfee t
                JOIN Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pa_Batch_Fee fee
                    ON fee.Batch_Fee_Id = t.Batch_Fee_Id;
            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Pa_Batch_Fee OFF;

            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Pa_Batch_Gross_Costcode_Mapping ON;
            INSERT INTO Capspay_Data_Archive.CapsPay.Pa_Batch_Gross_Costcode_Mapping
            (
                Batch_Gross_Costcode_Mapping_Id,
                Batch_Id,
                Contract_Id,
                Union_Contract_Id,
                Schedule_Id,
                Schedule_Occupation_Id,
                Htg_Pay_Code,
                G_Mult,
                Day_Number,
                Day_Of_Week,
                Tk1_Val,
                Tk2_Val,
                Tk3_Val,
                Tk4_Val,
                Tk5_Val,
                Tk6_Val,
                Tk7_Val,
                Tk8_Val,
                Tk9_Val,
                Tk10_Val,
                Is_Deleted,
                Update_Count,
                Updated_On,
                Updated_By,
                Not_Null_Count,
                Archived_On
            )
            SELECT DISTINCT
                   s.Batch_Gross_Costcode_Mapping_Id,
                   s.Batch_Id,
                   s.Contract_Id,
                   s.Union_Contract_Id,
                   s.Schedule_Id,
                   s.Schedule_Occupation_Id,
                   s.Htg_Pay_Code,
                   s.G_Mult,
                   s.Day_Number,
                   s.Day_Of_Week,
                   s.Tk1_Val,
                   s.Tk2_Val,
                   s.Tk3_Val,
                   s.Tk4_Val,
                   s.Tk5_Val,
                   s.Tk6_Val,
                   s.Tk7_Val,
                   s.Tk8_Val,
                   s.Tk9_Val,
                   s.Tk10_Val,
                   s.Is_Deleted,
                   s.Update_Count,
                   s.Updated_On,
                   s.Updated_By,
                   s.Not_Null_Count,
                   GETDATE() AS Archived_On
            FROM #batchgrosscostcodemapping t
                JOIN Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pa_Batch_Gross_Costcode_Mapping s
                    ON s.Batch_Gross_Costcode_Mapping_Id = t.Batch_Gross_Costcode_Mapping_Id;
            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Pa_Batch_Gross_Costcode_Mapping OFF;

            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Pa_Batch_Other_Pay_Costcode_Mapping ON;
            INSERT INTO Capspay_Data_Archive.CapsPay.Pa_Batch_Other_Pay_Costcode_Mapping
            (
                Batch_Other_Pay_Costcode_Mapping_Id,
                Batch_Id,
                Other_Pay_Definition_Id,
                Effective_Date,
                Contract_Id,
                Union_Contract_Id,
                Schedule_Id,
                Schedule_Occupation_Id,
                Hire_Location_Id,
                Work_Zone,
                Is_Prod,
                Tk1_Val,
                Tk2_Val,
                Tk3_Val,
                Tk4_Val,
                Tk5_Val,
                Tk6_Val,
                Tk7_Val,
                Tk8_Val,
                Tk9_Val,
                Tk10_Val,
                Is_Deleted,
                Update_Count,
                Updated_On,
                Updated_By,
                Contract_Type_Id,
                Budget_Type_Id,
                Archived_On
            )
            SELECT DISTINCT
                   s.Batch_Other_Pay_Costcode_Mapping_Id,
                   s.Batch_Id,
                   s.Other_Pay_Definition_Id,
                   s.Effective_Date,
                   s.Contract_Id,
                   s.Union_Contract_Id,
                   s.Schedule_Id,
                   s.Schedule_Occupation_Id,
                   s.Hire_Location_Id,
                   s.Work_Zone,
                   s.Is_Prod,
                   s.Tk1_Val,
                   s.Tk2_Val,
                   s.Tk3_Val,
                   s.Tk4_Val,
                   s.Tk5_Val,
                   s.Tk6_Val,
                   s.Tk7_Val,
                   s.Tk8_Val,
                   s.Tk9_Val,
                   s.Tk10_Val,
                   s.Is_Deleted,
                   s.Update_Count,
                   s.Updated_On,
                   s.Updated_By,
                   s.Contract_Type_Id,
                   s.Budget_Type_Id,
                   GETDATE() AS Archived_On
            FROM #batchothercostcodemapping t
                JOIN Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pa_Batch_Other_Pay_Costcode_Mapping s
                    ON s.Batch_Other_Pay_Costcode_Mapping_Id = t.Batch_Other_Pay_Costcode_Mapping_Id;
            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Pa_Batch_Other_Pay_Costcode_Mapping OFF;

            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Pr_Invoice_Group ON;
            INSERT INTO Capspay_Data_Archive.CapsPay.Pr_Invoice_Group
            (
                Invoice_Group_Id,
                Eor_Id,
                Client_Id,
                Project_Id,
                Office_Id,
                Invoice_Office_Id,
                Wc_Group_Id,
                Due_Date,
                Pay_Date,
                Status,
                Is_Gtn_Ran,
                Is_Error,
                Is_Finalized,
                Is_Check_Reissue,
                Is_Check_Numbers_Assigned,
                Is_Checks_Printed,
                Is_Dd_Created,
                Is_Sent_To_Accounting,
                Is_On_Hold,
                Is_Deleted,
                Update_Count,
                Created_On,
                Finalized_Date,
                Updated_On,
                Updated_By,
                Bank_Id,
                Bank_Dd_Id,
                Is_Executive_Pay,
                Is_Prior_Year_W2,
                Is_Adjusted_Pre_Close_W2,
                Is_ACH_Debit,
                Is_ACH_Debit_Approved,
                ACH_Debit_Approve_Date,
                ACH_Debit_Approve_By,
                Net_Amount,
                Invoice_Amount,
                Check_Count,
                Sent_To_GL,
                Hold_Release_On,
                Posted_To_AR,
                Posted_To_AP,
                Posted_To_IPR,
                ACH_Debit_Date,
                Checks_Printed_On,
                Dd_Effective_Date,
                Is_Invoice_Locked_For_ACH_Debit,
                Invoice_Locked_Date,
                File_Reference_Id,
                Fms_File_Uploaded_On,
                Is_Ready_To_Push_Fms,
                Batch_Entry_File_Reference_Id,
                Invoice_Rpt_Name,
                Cl_Batch_Entry_Rpt_Name,
                Batch_Entry_Rpt_Name,
                Process_Status,
                Approval_Status,
                Check_Print_Date,
                Is_Auto_Mode,
                Auto_Fields_Updated_On,
                Auto_Fields_Updated_By,
                Is_Ready_To_Print,
                First_CBEA_Uploaded_On,
                Client_Batch_Entry_File_Reference_Id,
                First_Pre_Invoice_Uploaded_On,
                Cost_Code_File_Reference_Id,
                Pre_Invoice_File_Reference_Id,
                Pre_Invoice_File_Version_Id,
                Invoice_File_Version_Id,
                Cl_Batch_Entry_File_Version_Id,
                Cost_Code_File_Version_Id,
                Std_Pls_Inv_Fl_Id,
                Std_Pls_Cbea_Fl_Id,
                Is_Auto_Invoice_Report_Sent,
                FR_First_Followed_Up_On,
                FR_Followed_Up_Count,
                Printed_Checks_File_Reference_Id,
                Printed_Checks_FMS_Uploaded_On,
                Auto_Invoice_Report_Sent_On,
                Is_Net_Calc_Error,
                Is_Invoice_Total_Mismatch,
                Is_Approved,
                Approved_By,
                Approved_on,
                Archived_On
            )
            SELECT DISTINCT
                   pig.Invoice_Group_Id,
                   pig.Eor_Id,
                   pig.Client_Id,
                   pig.Project_Id,
                   pig.Office_Id,
                   pig.Invoice_Office_Id,
                   pig.Wc_Group_Id,
                   pig.Due_Date,
                   pig.Pay_Date,
                   pig.Status,
                   pig.Is_Gtn_Ran,
                   pig.Is_Error,
                   pig.Is_Finalized,
                   pig.Is_Check_Reissue,
                   pig.Is_Check_Numbers_Assigned,
                   pig.Is_Checks_Printed,
                   pig.Is_Dd_Created,
                   pig.Is_Sent_To_Accounting,
                   pig.Is_On_Hold,
                   pig.Is_Deleted,
                   pig.Update_Count,
                   pig.Created_On,
                   pig.Finalized_Date,
                   pig.Updated_On,
                   pig.Updated_By,
                   pig.Bank_Id,
                   pig.Bank_Dd_Id,
                   pig.Is_Executive_Pay,
                   pig.Is_Prior_Year_W2,
                   pig.Is_Adjusted_Pre_Close_W2,
                   pig.Is_ACH_Debit,
                   pig.Is_ACH_Debit_Approved,
                   pig.ACH_Debit_Approve_Date,
                   pig.ACH_Debit_Approve_By,
                   pig.Net_Amount,
                   pig.Invoice_Amount,
                   pig.Check_Count,
                   pig.Sent_To_GL,
                   pig.Hold_Release_On,
                   pig.Posted_To_AR,
                   pig.Posted_To_AP,
                   pig.Posted_To_IPR,
                   pig.ACH_Debit_Date,
                   pig.Checks_Printed_On,
                   pig.Dd_Effective_Date,
                   pig.Is_Invoice_Locked_For_ACH_Debit,
                   pig.Invoice_Locked_Date,
                   pig.File_Reference_Id,
                   pig.Fms_File_Uploaded_On,
                   pig.Is_Ready_To_Push_Fms,
                   pig.Batch_Entry_File_Reference_Id,
                   pig.Invoice_Rpt_Name,
                   pig.Cl_Batch_Entry_Rpt_Name,
                   pig.Batch_Entry_Rpt_Name,
                   pig.Process_Status,
                   pig.Approval_Status,
                   pig.Check_Print_Date,
                   pig.Is_Auto_Mode,
                   pig.Auto_Fields_Updated_On,
                   pig.Auto_Fields_Updated_By,
                   pig.Is_Ready_To_Print,
                   pig.First_CBEA_Uploaded_On,
                   pig.Client_Batch_Entry_File_Reference_Id,
                   pig.First_Pre_Invoice_Uploaded_On,
                   pig.Cost_Code_File_Reference_Id,
                   pig.Pre_Invoice_File_Reference_Id,
                   pig.Pre_Invoice_File_Version_Id,
                   pig.Invoice_File_Version_Id,
                   pig.Cl_Batch_Entry_File_Version_Id,
                   pig.Cost_Code_File_Version_Id,
                   pig.Std_Pls_Inv_Fl_Id,
                   pig.Std_Pls_Cbea_Fl_Id,
                   pig.Is_Auto_Invoice_Report_Sent,
                   pig.FR_First_Followed_Up_On,
                   pig.FR_Followed_Up_Count,
                   pig.Printed_Checks_File_Reference_Id,
                   pig.Printed_Checks_FMS_Uploaded_On,
                   pig.Auto_Invoice_Report_Sent_On,
                   pig.Is_Net_Calc_Error,
                   pig.Is_Invoice_Total_Mismatch,
                   pig.Is_Approved,
                   pig.Approved_By,
                   pig.Approved_on,
                   GETDATE() AS Archived_On
            FROM #invoicegroups ig
                JOIN Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pr_Invoice_Group pig
                    ON pig.Invoice_Group_Id = ig.Invoice_Group_Id;
            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Pr_Invoice_Group OFF;

            --SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Eo_Eor_Employee_Deduction ON;

            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Pr_Invoice ON;
            INSERT INTO Capspay_Data_Archive.CapsPay.Pr_Invoice
            (
                Invoice_Id,
                Invoice_Num,
                Invoice_Group_Id,
                Is_Deleted,
                Update_Count,
                Created_On,
                Updated_On,
                Updated_By,
                Payment_Due_On,
                Is_Payment_On_Hold,
                Credit_Terms,
                Invoice_Balance,
                Archived_On
            )
            SELECT DISTINCT
                   s.Invoice_Id,
                   s.Invoice_Num,
                   s.Invoice_Group_Id,
                   s.Is_Deleted,
                   s.Update_Count,
                   s.Created_On,
                   s.Updated_On,
                   s.Updated_By,
                   s.Payment_Due_On,
                   s.Is_Payment_On_Hold,
                   s.Credit_Terms,
                   s.Invoice_Balance,
                   GETDATE() AS Archived_On
            FROM #invoice t
                JOIN Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pr_Invoice s
                    ON s.Invoice_Id = t.Invoice_Id;
            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Pr_Invoice OFF;


            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Pr_Invoice_Sheet ON;
            INSERT INTO Capspay_Data_Archive.CapsPay.Pr_Invoice_Sheet
            (
                Invoice_Sheet_Id,
                Invoice_Id,
                Pay_Date,
                Pay_Year,
                Pay_Year_Month,
                Project_Employee_Id,
                Eor_Employee_Id,
                Is_Error,
                Is_Deleted,
                Update_Count,
                Created_On,
                Updated_On,
                Updated_By,
                Archived_On
            )
            SELECT DISTINCT
                   s.Invoice_Sheet_Id,
                   s.Invoice_Id,
                   s.Pay_Date,
                   s.Pay_Year,
                   s.Pay_Year_Month,
                   s.Project_Employee_Id,
                   s.Eor_Employee_Id,
                   s.Is_Error,
                   s.Is_Deleted,
                   s.Update_Count,
                   s.Created_On,
                   s.Updated_On,
                   s.Updated_By,
                   GETDATE() AS Archived_On
            FROM #invoicesheet t
                JOIN Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pr_Invoice_Sheet s
                    ON s.Invoice_Sheet_Id = t.Invoice_Sheet_Id;
            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Pr_Invoice_Sheet OFF;


            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Ps_Deduction ON;
            INSERT INTO Capspay_Data_Archive.CapsPay.Ps_Deduction
            (
                Ps_Deduction_Id,
                Pay_Sheet_Id,
                Eor_Employee_Garnishment_Id,
                Eor_Employee_Minor_Trust_Fund_Id,
                Deduction_Date,
                Amount,
                Calc_By,
                Amount_Calculated_On,
                Is_Not_Taken,
                Is_Deleted,
                Update_Count,
                Created_On,
                Updated_On,
                Updated_By,
                Work_Period,
                Ps_Deduction_Adjustment_From_Id,
                Archived_On
            )
            SELECT DISTINCT
                   s.Ps_Deduction_Id,
                   s.Pay_Sheet_Id,
                   s.Eor_Employee_Garnishment_Id,
                   s.Eor_Employee_Minor_Trust_Fund_Id,
                   s.Deduction_Date,
                   s.Amount,
                   s.Calc_By,
                   s.Amount_Calculated_On,
                   s.Is_Not_Taken,
                   s.Is_Deleted,
                   s.Update_Count,
                   s.Created_On,
                   s.Updated_On,
                   s.Updated_By,
                   s.Work_Period,
                   s.Ps_Deduction_Adjustment_From_Id,
                   GETDATE() AS Archived_On
            FROM #psdeduction t
                JOIN Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Deduction s
                    ON s.Ps_Deduction_Id = t.Ps_Deduction_Id;
            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Ps_Deduction OFF;

            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Ps_Pay_Sheet ON;
            INSERT INTO Capspay_Data_Archive.CapsPay.Ps_Pay_Sheet
            (
                Pay_Sheet_Id,
                Invoice_Group_Id,
                Eor_Employee_Id,
                Employee_Type_Id,
                Pay_Sheet_Reprint_Id,
                Pay_Date,
                State_W4_Effective_Date,
                Pay_Year,
                Pay_Year_Month,
                Pay_Period_D,
                Pay_Period_W,
                Pay_Period_Bw,
                Pay_Period_Sm,
                Pay_Period_M,
                Pay_Period_Q,
                Pay_Period_Sa,
                Project_Employee_Id,
                Ssn,
                Eor_Loan_Out_Corp_Id,
                Is_Pay_To_Agent,
                Agent_Id,
                Pay_Frequency,
                Last_Name,
                First_Name,
                Middle_Initial,
                Payee,
                Eor_Employee_Address_Res_Id,
                Eor_Employee_Address_Mail_Id,
                Eor_Employee_W4_Fed_Id,
                Net_Amount,
                Expense_Check_Number,
                Check_Number,
                Is_Error,
                Is_Deleted,
                Update_Count,
                Created_On,
                Updated_On,
                Updated_By,
                Is_Paper_Less,
                Check_Memo,
                Is_Do_Not_Display_Checks,
                ECAD,
                File_Reference_Id,
                Fms_File_Uploaded_On,
                Is_Override,
                FMS_Upload_Initiated_On,
                Report_Id,
                Report_Group_Id,
                Archived_On
            )
            SELECT DISTINCT
                   s.Pay_Sheet_Id,
                   s.Invoice_Group_Id,
                   s.Eor_Employee_Id,
                   s.Employee_Type_Id,
                   s.Pay_Sheet_Reprint_Id,
                   s.Pay_Date,
                   s.State_W4_Effective_Date,
                   s.Pay_Year,
                   s.Pay_Year_Month,
                   s.Pay_Period_D,
                   s.Pay_Period_W,
                   s.Pay_Period_Bw,
                   s.Pay_Period_Sm,
                   s.Pay_Period_M,
                   s.Pay_Period_Q,
                   s.Pay_Period_Sa,
                   s.Project_Employee_Id,
                   s.Ssn,
                   s.Eor_Loan_Out_Corp_Id,
                   s.Is_Pay_To_Agent,
                   s.Agent_Id,
                   s.Pay_Frequency,
                   s.Last_Name,
                   s.First_Name,
                   s.Middle_Initial,
                   s.Payee,
                   s.Eor_Employee_Address_Res_Id,
                   s.Eor_Employee_Address_Mail_Id,
                   s.Eor_Employee_W4_Fed_Id,
                   s.Net_Amount,
                   s.Expense_Check_Number,
                   s.Check_Number,
                   s.Is_Error,
                   s.Is_Deleted,
                   s.Update_Count,
                   s.Created_On,
                   s.Updated_On,
                   s.Updated_By,
                   s.Is_Paper_Less,
                   s.Check_Memo,
                   s.Is_Do_Not_Display_Checks,
                   s.ECAD,
                   s.File_Reference_Id,
                   s.Fms_File_Uploaded_On,
                   s.Is_Override,
                   s.FMS_Upload_Initiated_On,
                   s.Report_Id,
                   s.Report_Group_Id,
                   GETDATE() AS Archived_On
            FROM #paysheet t
                JOIN Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Pay_Sheet s
                    ON s.Pay_Sheet_Id = t.Pay_Sheet_Id;
            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Ps_Pay_Sheet OFF;

            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Ps_Payment_Status ON;
             INSERT INTO Capspay_Data_Archive.CapsPay.Ps_Payment_Status
            (Payment_Status_Id,
                Payment_Status_Type,
                Short_Description,
                Description,
                Sort_Order,
                Is_Deleted,
                Created_On,
                Created_By,
                Updated_On,
                Updated_By,
                Update_Count
            )
            SELECT DISTINCT s.Payment_Status_Id,
                            s.Payment_Status_Type,
                            s.Short_Description,
                            s.Description,
                            s.Sort_Order,
                            s.Is_Deleted,
                            s.Created_On,
                            s.Created_By,
                            s.Updated_On,
                            s.Updated_By,
                            s.Update_Count
            FROM #pspayment t
                JOIN Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Payment_Status s
                    ON s.Payment_Status_Id = t.Payment_Status_Id;
            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Ps_Payment_Status OFF;

            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Ps_Payment ON;
            INSERT INTO Capspay_Data_Archive.CapsPay.Ps_Payment
            (
                Ps_Payment_Id,
                Pay_Sheet_Id,
                Bank_Id,
                Ps_Payment_Void_From_Id,
                Ps_Payment_Reissue_From_Id,
                Payment_Type,
                Is_Sep_Expense,
                Payment_Status,
                Payment_Number,
                Amount,
                Check_Number,
                Bank_Name,
                Bank_Route,
                Acct_Type,
                Bank_Acct,
                Limit_Amount,
                Memo_Line,
                Is_Deleted,
                Update_Count,
                Created_On,
                Cleared_Datetime,
                Updated_On,
                Updated_By,
                Timecard_Header_Void_Id,
                Is_Sent_To_Bank,
                Dd_Batch_Num,
                Stop_Payment_Status_Id,
                Payment_Status_Id,
                Sent_To_Bank_On,
                Archived_On
            )
            SELECT DISTINCT
                   s.Ps_Payment_Id,
                   s.Pay_Sheet_Id,
                   s.Bank_Id,
                   s.Ps_Payment_Void_From_Id,
                   s.Ps_Payment_Id,
                   s.Payment_Type,
                   s.Is_Sep_Expense,
                   s.Payment_Status,
                   s.Payment_Number,
                   s.Amount,
                   s.Check_Number,
                   s.Bank_Name,
                   s.Bank_Route,
                   s.Acct_Type,
                   s.Bank_Acct,
                   s.Limit_Amount,
                   s.Memo_Line,
                   s.Is_Deleted,
                   s.Update_Count,
                   s.Created_On,
                   s.Cleared_Datetime,
                   s.Updated_On,
                   s.Updated_By,
                   s.Timecard_Header_Void_Id,
                   s.Is_Sent_To_Bank,
                   s.Dd_Batch_Num,
                   s.Stop_Payment_Status_Id,
                   s.Payment_Status_Id,
                   s.Sent_To_Bank_On,
                   GETDATE() AS Archived_On
            FROM #pspayment t
                JOIN Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Payment s
                    ON s.Ps_Payment_Id = t.Ps_Payment_Id;
            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Ps_Payment OFF;


            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Ps_Stop_Payment_Detail ON;
            INSERT INTO Capspay_Data_Archive.CapsPay.Ps_Stop_Payment_Detail
            (
                Stop_Payment_Detail_Id,
                Stop_Payment_Header_Id,
                Ps_Payment_Id,
                Check_Number,
                Request_Date,
                Stop_Payment_Action_Type,
                Expire_Date,
                Status_Out,
                Status_Description,
                Created_On,
                Created_By,
                Updated_On,
                Updated_By,
                Update_Count,
                Is_Deleted,
                Archived_On
            )
            SELECT DISTINCT
                   s.Stop_Payment_Detail_Id,
                   s.Stop_Payment_Header_Id,
                   s.Ps_Payment_Id,
                   s.Check_Number,
                   s.Request_Date,
                   s.Stop_Payment_Action_Type,
                   s.Expire_Date,
                   s.Status_Out,
                   s.Status_Description,
                   s.Created_On,
                   s.Created_By,
                   s.Updated_On,
                   s.Updated_By,
                   s.Update_Count,
                   s.Is_Deleted,
                   GETDATE() AS Archived_On
            FROM #psstoppaymentdetails t
                JOIN Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Stop_Payment_Detail s
                    ON s.Stop_Payment_Detail_Id = t.Stop_Payment_Detail_Id;
            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Ps_Stop_Payment_Detail OFF;

            ---Work_List_History
            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Work_List_History ON;
            INSERT INTO Capspay_Data_Archive.CapsPay.Work_List_History
            (
                Work_List_History_Id,
                Batch_Id,
                Is_Master_Filed,
                Master_Filed_Updated_By,
                Master_Filed_Updated_On,
                Is_Checked_Keyed,
                Checked_Keyed_Updated_By,
                Checked_Keyed_Updated_On,
                Is_Audit_Sent,
                Audit_Sent,
                Audit_Sent_Updated_On,
                Is_Followed_Up,
                Followed_Up,
                Followed_Up_Updated_On,
                Notes,
                Notes_Updated_On,
                Is_QC_QA,
                QC_QA_Updated_By,
                QC_QA_Updated_On,
                Is_Deleted,
                Created_On,
                Created_By,
                Updated_On,
                Updated_By,
                Is_Client_Approved,
                Client_Approved_On,
                Client_Approved_Updated_On,
                Audit_Sent_Time,
                Archived_On
            )
            SELECT DISTINCT
                   wlh.Work_List_History_Id,
                   wlh.Batch_Id,
                   wlh.Is_Master_Filed,
                   wlh.Master_Filed_Updated_By,
                   wlh.Master_Filed_Updated_On,
                   wlh.Is_Checked_Keyed,
                   wlh.Checked_Keyed_Updated_By,
                   wlh.Checked_Keyed_Updated_On,
                   wlh.Is_Audit_Sent,
                   wlh.Audit_Sent,
                   wlh.Audit_Sent_Updated_On,
                   wlh.Is_Followed_Up,
                   wlh.Followed_Up,
                   wlh.Followed_Up_Updated_On,
                   wlh.Notes,
                   wlh.Notes_Updated_On,
                   wlh.Is_QC_QA,
                   wlh.QC_QA_Updated_By,
                   wlh.QC_QA_Updated_On,
                   wlh.Is_Deleted,
                   wlh.Created_On,
                   wlh.Created_By,
                   wlh.Updated_On,
                   wlh.Updated_By,
                   wlh.Is_Client_Approved,
                   wlh.Client_Approved_On,
                   wlh.Client_Approved_Updated_On,
                   wlh.Audit_Sent_Time,
                   GETDATE() AS Archived_On
            FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Work_List_History wlh
                JOIN #batch
                    ON #batch.Batch_Id = wlh.Batch_Id;
            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Work_List_History OFF;

            ALTER TABLE Caps_Pay_Payroll_Dev_Redesign.[CapsPay].[Tc_Timecard_Header]
            DROP CONSTRAINT [FK_Tc_Timecard_Header_Timecard_Header_Adjusted_From_Id_Tc_Timecard_Header];
            --Tc_Timecard_Header
            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Tc_Timecard_Header ON;
            INSERT INTO Capspay_Data_Archive.CapsPay.Tc_Timecard_Header
            (
                Timecard_Header_Id,
                Location_Id,
                Project_Location_Id,
                Client_Prod_Job_Num_Id,
                Created_By,
                Start_Of_Week,
                Contract_Id,
                Is_No_Pension,
                Occupation_Id,
                Pay_Rate,
                Rate_Units,
                Hourly_Pay_Rate,
                Is_Pay_Premium_Ot,
                Ot_Premium_Based_On,
                Hourly_Ot_Rate,
                Prior_Period_Work_Days,
                Is_Override_Consec_Days,
                Guarantee_Hours,
                Guarantee_Days,
                Min_Call_Hrs,
                Is_Payout_Holiday,
                Is_Payout_Vacation,
                Is_Payout_Ot_Only,
                Is_Payout_St_Only,
                Total_Gross,
                Total_Expenses,
                Total_Otherpay,
                Estimated_Gross,
                Pay_Freq,
                Voucher_Number,
                Is_New_Commercial,
                Hire_Location_Id,
                Is_Allow_Partial_Work_Week,
                Pay_Sheet_Id,
                Is_Deductions_Calced,
                Is_Fringes_Calced,
                Temp_Id,
                Is_Deleted,
                Update_Count,
                Updated_On,
                Updated_By,
                Batch_Id,
                Project_Employee_Id,
                Eor_Employee_Id,
                Timecard_Header_Adjusted_From_Id,
                Is_Reduce_Fwt_To_Avoid_Recoup,
                Is_Reduce_Swt_To_Avoid_Recoup,
                Resident_Geocode,
                Work_Period_D,
                Work_Period_W,
                Work_Period_Bw,
                Work_Period_Sm,
                Work_Period_M,
                Work_Period_Q,
                Work_Period_Sa,
                Work_Period_A,
                Check_Memo,
                Is_Flagged,
                Is_Cfwt_Exempt,
                Is_Sick_Time_Accrual,
                Union_Local_Id,
                Timecard_Type_Id,
                Prev_Timecard_Type_Id,
                Is_Calc_Error,
                Timecard_Header_Overriden_From_Id,
                Is_Sick_Time_Processed,
                Created_On,
                Is_Auto,
                Tc_Automation_Tracking_Id,
                Tc_Doc_Page_Num,
                Is_Rework_Required,
                Total_Weekly_Mps,
                Rounded_Gross,
                Last_Name,
                First_Name,
                Ssn,
                Coi_Expire_Email_Sent_On,
                Source,
                Archived_On
            )
            SELECT DISTINCT
                   tc_tch.Timecard_Header_Id,
                   tc_tch.Location_Id,
                   tc_tch.Project_Location_Id,
                   tc_tch.Client_Prod_Job_Num_Id,
                   tc_tch.Created_By,
                   tc_tch.Start_Of_Week,
                   tc_tch.Contract_Id,
                   tc_tch.Is_No_Pension,
                   tc_tch.Occupation_Id,
                   tc_tch.Pay_Rate,
                   tc_tch.Rate_Units,
                   tc_tch.Hourly_Pay_Rate,
                   tc_tch.Is_Pay_Premium_Ot,
                   tc_tch.Ot_Premium_Based_On,
                   tc_tch.Hourly_Ot_Rate,
                   tc_tch.Prior_Period_Work_Days,
                   tc_tch.Is_Override_Consec_Days,
                   tc_tch.Guarantee_Hours,
                   tc_tch.Guarantee_Days,
                   tc_tch.Min_Call_Hrs,
                   tc_tch.Is_Payout_Holiday,
                   tc_tch.Is_Payout_Vacation,
                   tc_tch.Is_Payout_Ot_Only,
                   tc_tch.Is_Payout_St_Only,
                   tc_tch.Total_Gross,
                   tc_tch.Total_Expenses,
                   tc_tch.Total_Otherpay,
                   tc_tch.Estimated_Gross,
                   tc_tch.Pay_Freq,
                   tc_tch.Voucher_Number,
                   tc_tch.Is_New_Commercial,
                   tc_tch.Hire_Location_Id,
                   tc_tch.Is_Allow_Partial_Work_Week,
                   tc_tch.Pay_Sheet_Id,
                   tc_tch.Is_Deductions_Calced,
                   tc_tch.Is_Fringes_Calced,
                   tc_tch.Temp_Id,
                   tc_tch.Is_Deleted,
                   tc_tch.Update_Count,
                   tc_tch.Updated_On,
                   tc_tch.Updated_By,
                   tc_tch.Batch_Id,
                   tc_tch.Project_Employee_Id,
                   tc_tch.Eor_Employee_Id,
                   tc_tch.Timecard_Header_Id,
                   tc_tch.Is_Reduce_Fwt_To_Avoid_Recoup,
                   tc_tch.Is_Reduce_Swt_To_Avoid_Recoup,
                   tc_tch.Resident_Geocode,
                   tc_tch.Work_Period_D,
                   tc_tch.Work_Period_W,
                   tc_tch.Work_Period_Bw,
                   tc_tch.Work_Period_Sm,
                   tc_tch.Work_Period_M,
                   tc_tch.Work_Period_Q,
                   tc_tch.Work_Period_Sa,
                   tc_tch.Work_Period_A,
                   tc_tch.Check_Memo,
                   tc_tch.Is_Flagged,
                   tc_tch.Is_Cfwt_Exempt,
                   tc_tch.Is_Sick_Time_Accrual,
                   tc_tch.Union_Local_Id,
                   tc_tch.Timecard_Type_Id,
                   tc_tch.Prev_Timecard_Type_Id,
                   tc_tch.Is_Calc_Error,
                   tc_tch.Timecard_Header_Overriden_From_Id,
                   tc_tch.Is_Sick_Time_Processed,
                   tc_tch.Created_On,
                   tc_tch.Is_Auto,
                   tc_tch.Tc_Automation_Tracking_Id,
                   tc_tch.Tc_Doc_Page_Num,
                   tc_tch.Is_Rework_Required,
                   tc_tch.Total_Weekly_Mps,
                   tc_tch.Rounded_Gross,
                   tc_tch.Last_Name,
                   tc_tch.First_Name,
                   tc_tch.Ssn,
                   tc_tch.Coi_Expire_Email_Sent_On,
                   tc_tch.Source,
                   GETDATE() AS Archived_On
            FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Header tc_tch
                JOIN #Tc_Timecard_Header tch
                    ON tch.Timecard_Header_Id = tc_tch.Timecard_Header_Id;
            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Tc_Timecard_Header OFF;

            ALTER TABLE Caps_Pay_Payroll_Dev_Redesign.[CapsPay].[Tc_Timecard_Header] WITH NOCHECK
            ADD CONSTRAINT [FK_Tc_Timecard_Header_Timecard_Header_Adjusted_From_Id_Tc_Timecard_Header]
                FOREIGN KEY ([Timecard_Header_Adjusted_From_Id])
                REFERENCES Caps_Pay_Payroll_Dev_Redesign.[CapsPay].[Tc_Timecard_Header] ([Timecard_Header_Id]);


            --Tc_Timecard_Day
            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Tc_Timecard_Day ON;
            INSERT INTO Capspay_Data_Archive.CapsPay.Tc_Timecard_Day
            (
                Timecard_Day_Id,
                Timecard_Header_Id,
                G_Grid_Index,
                Tk1_Val,
                Tk2_Val,
                Tk3_Val,
                Tk4_Val,
                Tk5_Val,
                Tk6_Val,
                Tk7_Val,
                Tk8_Val,
                Tk9_Val,
                Tk10_Val,
                Location_Id,
                Project_Location_Id,
                Client_Prod_Job_Num_Id,
                Occupation_Id,
                Schedule_Occupation_Id,
                G_Date,
                G_Day_Of_Week,
                G_Work_Day_Num,
                Work_Status,
                Pay_Rate,
                Hourly_Pay_Rate,
                Ot_Premium_Based_On,
                Hourly_Ot_Rate,
                G_Guarantee_Hours,
                G_Is_Waive_Mp1,
                G_Is_Waive_Mp2,
                G_Is_Apply_Grace_Period_1,
                G_Is_Apply_Grace_Period_2,
                G_Is_Apply_Wrap_Period,
                G_Is_Work,
                G_Is_On_Prod,
                G_Is_Idle,
                G_Is_Holiday,
                G_Is_Travel,
                G_Work_Zone,
                Travel_To_Leave,
                Travel_To_Arrive,
                G_Unpaid_Travel_Hours_To,
                Sag_Makeup_Ward_To_In,
                Sag_Makeup_Ward_To_Out,
                G_Time_In,
                G_Is_Ndb,
                G_Is_Half_Day,
                G_Time_Ndb_In,
                G_Time_Ndb_Out,
                G_Time_M1_Out,
                G_Time_M1_In,
                G_Is_Walking_M1,
                G_Time_M2_Out,
                G_Time_M2_In,
                G_Is_Walking_M2,
                G_Time_Set_Dismissal,
                G_Time_Out,
                G_Travel_Hours,
                G_Unpaid_Travel_Hours_From,
                Sag_Makeup_Ward_From_In,
                Sag_Makeup_Ward_From_Out,
                Travel_From_Leave,
                Travel_From_Arrive,
                Sag_Wardrobe,
                Sag_Stunt_Adj,
                Sag_Smoke_Pay,
                Sag_Wet_Pay,
                Sag_Nude_Pay,
                OT_rule_name,
                MP_rule_name,
                CD_rule_name,
                RV_rule_name,
                COD_rule_name,
                Rv_Hours,
                Rv_Hours_Override,
                NP_rule_name,
                G_Is_Wet,
                G_Is_Smoke,
                G_Is_Dust,
                G_Is_Snow,
                G_Is_Wig,
                G_Is_Makeup,
                G_Is_Additional_Spot,
                G_Is_Photodouble,
                G_Is_Integration,
                G_Is_Foreign_Use,
                G_Bump,
                G_Allowance,
                G_Other_Adjustment,
                G_Stunt_Adjustment,
                Is_Day_Ended_In_Gold,
                G_Pension_Hours,
                Actual_Unpaid_Travel_Hours,
                G_Is_Calc_Prod_Fee,
                Unworked_Paid_Hrs,
                Is_Wk_Tot_Include_Travel,
                Venue_High_Hours,
                Venue_High_Maint,
                Venue_Construct_Hours,
                Venue_Construct_Maint,
                Venue_Rigging_Hours,
                Venue_Rigging_Maint,
                Venue_Loading_100,
                Venue_Loading_150,
                Venue_Loading_200,
                Is_Truck_Loading_Bump,
                Job_100,
                Job_150,
                Job_200,
                G_Punch_Time_In,
                G_Punch_Time_M1_Out,
                G_Punch_Time_M1_In,
                G_Punch_Time_Out,
                Is_Venue_Meal_Paid,
                Venue_Base_Maint_100,
                Venue_Base_Maint_150,
                Venue_Base_Maint_200,
                Worked_1X_Hours,
                Worked_All_Hours,
                Paid_1X_Hours,
                Paid_All_Hours,
                Is_Hourcard_Day,
                Is_Deleted,
                Update_Count,
                Updated_On,
                Updated_By,
                Temp_Id,
                Sick_Or_Vacation,
                Sick_Or_Vacation_Hrs,
                Ot_Rule_Id,
                Meal_Penalty_Id,
                Hg_Consec_Day_Rule_Id,
                Hg_Change_Of_Day_Rule_Id,
                Hg_Rest_Violation_Rule_Id,
                Night_Premium_Id,
                G_Pension_Gross,
                G_Pension_Units,
                Is_Disallow_InOut_Times,
                Spread_Of_Hours_Rule_Id,
                SOH_Rule_Name,
                Archived_On
            )
            SELECT DISTINCT
                   tcd.Timecard_Day_Id,
                   tcd.Timecard_Header_Id,
                   tcd.G_Grid_Index,
                   tcd.Tk1_Val,
                   tcd.Tk2_Val,
                   tcd.Tk3_Val,
                   tcd.Tk4_Val,
                   tcd.Tk5_Val,
                   tcd.Tk6_Val,
                   tcd.Tk7_Val,
                   tcd.Tk8_Val,
                   tcd.Tk9_Val,
                   tcd.Tk10_Val,
                   tcd.Location_Id,
                   tcd.Project_Location_Id,
                   tcd.Client_Prod_Job_Num_Id,
                   tcd.Occupation_Id,
                   tcd.Schedule_Occupation_Id,
                   tcd.G_Date,
                   tcd.G_Day_Of_Week,
                   tcd.G_Work_Day_Num,
                   tcd.Work_Status,
                   tcd.Pay_Rate,
                   tcd.Hourly_Pay_Rate,
                   tcd.Ot_Premium_Based_On,
                   tcd.Hourly_Ot_Rate,
                   tcd.G_Guarantee_Hours,
                   tcd.G_Is_Waive_Mp1,
                   tcd.G_Is_Waive_Mp2,
                   tcd.G_Is_Apply_Grace_Period_1,
                   tcd.G_Is_Apply_Grace_Period_2,
                   tcd.G_Is_Apply_Wrap_Period,
                   tcd.G_Is_Work,
                   tcd.G_Is_On_Prod,
                   tcd.G_Is_Idle,
                   tcd.G_Is_Holiday,
                   tcd.G_Is_Travel,
                   tcd.G_Work_Zone,
                   tcd.Travel_To_Leave,
                   tcd.Travel_To_Arrive,
                   tcd.G_Unpaid_Travel_Hours_To,
                   tcd.Sag_Makeup_Ward_To_In,
                   tcd.Sag_Makeup_Ward_To_Out,
                   tcd.G_Time_In,
                   tcd.G_Is_Ndb,
                   tcd.G_Is_Half_Day,
                   tcd.G_Time_Ndb_In,
                   tcd.G_Time_Ndb_Out,
                   tcd.G_Time_M1_Out,
                   tcd.G_Time_M1_In,
                   tcd.G_Is_Walking_M1,
                   tcd.G_Time_M2_Out,
                   tcd.G_Time_M2_In,
                   tcd.G_Is_Walking_M2,
                   tcd.G_Time_Set_Dismissal,
                   tcd.G_Time_Out,
                   tcd.G_Travel_Hours,
                   tcd.G_Unpaid_Travel_Hours_From,
                   tcd.Sag_Makeup_Ward_From_In,
                   tcd.Sag_Makeup_Ward_From_Out,
                   tcd.Travel_From_Leave,
                   tcd.Travel_From_Arrive,
                   tcd.Sag_Wardrobe,
                   tcd.Sag_Stunt_Adj,
                   tcd.Sag_Smoke_Pay,
                   tcd.Sag_Wet_Pay,
                   tcd.Sag_Nude_Pay,
                   tcd.OT_rule_name,
                   tcd.MP_rule_name,
                   tcd.CD_rule_name,
                   tcd.RV_rule_name,
                   tcd.COD_rule_name,
                   tcd.Rv_Hours,
                   tcd.Rv_Hours_Override,
                   tcd.NP_rule_name,
                   tcd.G_Is_Wet,
                   tcd.G_Is_Smoke,
                   tcd.G_Is_Dust,
                   tcd.G_Is_Snow,
                   tcd.G_Is_Wig,
                   tcd.G_Is_Makeup,
                   tcd.G_Is_Additional_Spot,
                   tcd.G_Is_Photodouble,
                   tcd.G_Is_Integration,
                   tcd.G_Is_Foreign_Use,
                   tcd.G_Bump,
                   tcd.G_Allowance,
                   tcd.G_Other_Adjustment,
                   tcd.G_Stunt_Adjustment,
                   tcd.Is_Day_Ended_In_Gold,
                   tcd.G_Pension_Hours,
                   tcd.Actual_Unpaid_Travel_Hours,
                   tcd.G_Is_Calc_Prod_Fee,
                   tcd.Unworked_Paid_Hrs,
                   tcd.Is_Wk_Tot_Include_Travel,
                   tcd.Venue_High_Hours,
                   tcd.Venue_High_Maint,
                   tcd.Venue_Construct_Hours,
                   tcd.Venue_Construct_Maint,
                   tcd.Venue_Rigging_Hours,
                   tcd.Venue_Rigging_Maint,
                   tcd.Venue_Loading_100,
                   tcd.Venue_Loading_150,
                   tcd.Venue_Loading_200,
                   tcd.Is_Truck_Loading_Bump,
                   tcd.Job_100,
                   tcd.Job_150,
                   tcd.Job_200,
                   tcd.G_Punch_Time_In,
                   tcd.G_Punch_Time_M1_Out,
                   tcd.G_Punch_Time_M1_In,
                   tcd.G_Punch_Time_Out,
                   tcd.Is_Venue_Meal_Paid,
                   tcd.Venue_Base_Maint_100,
                   tcd.Venue_Base_Maint_150,
                   tcd.Venue_Base_Maint_200,
                   tcd.Worked_1X_Hours,
                   tcd.Worked_All_Hours,
                   tcd.Paid_1X_Hours,
                   tcd.Paid_All_Hours,
                   tcd.Is_Hourcard_Day,
                   tcd.Is_Deleted,
                   tcd.Update_Count,
                   tcd.Updated_On,
                   tcd.Updated_By,
                   tcd.Temp_Id,
                   tcd.Sick_Or_Vacation,
                   tcd.Sick_Or_Vacation_Hrs,
                   tcd.Ot_Rule_Id,
                   tcd.Meal_Penalty_Id,
                   tcd.Hg_Consec_Day_Rule_Id,
                   tcd.Hg_Change_Of_Day_Rule_Id,
                   tcd.Hg_Rest_Violation_Rule_Id,
                   tcd.Night_Premium_Id,
                   tcd.G_Pension_Gross,
                   tcd.G_Pension_Units,
                   tcd.Is_Disallow_InOut_Times,
                   tcd.Spread_Of_Hours_Rule_Id,
                   tcd.SOH_Rule_Name,
                   GETDATE() AS Archived_On
            FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Day tcd
                JOIN #Tc_Timecard_day #Tc_Timecard_day
                    ON #Tc_Timecard_day.Timecard_Day_Id = tcd.Timecard_Day_Id;
            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Tc_Timecard_Day OFF;


            --Tc_Expense
            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Tc_Expense ON;
            INSERT INTO Capspay_Data_Archive.CapsPay.Tc_Expense
            (
                Timecard_Expense_Id,
                Expense_Definition_Id,
                Timecard_Header_Id,
                Client_Prod_Job_Num_Id,
                Tk1_Val,
                Tk2_Val,
                Tk3_Val,
                Tk4_Val,
                Tk5_Val,
                Tk6_Val,
                Tk7_Val,
                Tk8_Val,
                Tk9_Val,
                Tk10_Val,
                Expense_Date,
                Expense_Rate,
                Location_Id,
                Expense_Quantity,
                Expense_Amount,
                Is_Deleted,
                Update_Count,
                Updated_On,
                Updated_By,
                Temp_Id,
                Expense_Location,
                Project_Location_Id,
                Is_Split,
                Schedule_Occupation_Id,
                Work_State,
                Sort_Order,
                Is_Multiple,
                Is_Usage,
                Is_Session,
                Scale,
                Is_Vacation,
                Is_Holiday,
                Is_Misc,
                Is_Expense,
                Is_Taxable,
                Is_Compable,
                Is_Fringeable,
                Is_Commissionable,
                Is_Feesable,
                Rev_Mask,
                Exp_Mask,
                Rev_Mask_Corp,
                Exp_Mask_Corp,
                Is_Supplemental_Pay,
                Pay_Type_Id,
                is_worked_hours,
                project_employee_expense_id,
                Archived_On
            )
            SELECT DISTINCT
                   tce.Timecard_Expense_Id,
                   tce.Expense_Definition_Id,
                   tce.Timecard_Header_Id,
                   tce.Client_Prod_Job_Num_Id,
                   tce.Tk1_Val,
                   tce.Tk2_Val,
                   tce.Tk3_Val,
                   tce.Tk4_Val,
                   tce.Tk5_Val,
                   tce.Tk6_Val,
                   tce.Tk7_Val,
                   tce.Tk8_Val,
                   tce.Tk9_Val,
                   tce.Tk10_Val,
                   tce.Expense_Date,
                   tce.Expense_Rate,
                   tce.Location_Id,
                   tce.Expense_Quantity,
                   tce.Expense_Amount,
                   tce.Is_Deleted,
                   tce.Update_Count,
                   tce.Updated_On,
                   tce.Updated_By,
                   tce.Temp_Id,
                   tce.Expense_Location,
                   tce.Project_Location_Id,
                   tce.Is_Split,
                   tce.Schedule_Occupation_Id,
                   tce.Work_State,
                   tce.Sort_Order,
                   tce.Is_Multiple,
                   tce.Is_Usage,
                   tce.Is_Session,
                   tce.Scale,
                   tce.Is_Vacation,
                   tce.Is_Holiday,
                   tce.Is_Misc,
                   tce.Is_Expense,
                   tce.Is_Taxable,
                   tce.Is_Compable,
                   tce.Is_Fringeable,
                   tce.Is_Commissionable,
                   tce.Is_Feesable,
                   tce.Rev_Mask,
                   tce.Exp_Mask,
                   tce.Rev_Mask_Corp,
                   tce.Exp_Mask_Corp,
                   tce.Is_Supplemental_Pay,
                   tce.Pay_Type_Id,
                   tce.is_worked_hours,
                   tce.project_employee_expense_id,
                   GETDATE() AS Archived_On
            FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Expense tce
                JOIN #TcExpense tch
                    ON tce.Timecard_Expense_Id = tch.Timecard_Expense_Id;
            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Tc_Expense OFF;

            --Tc_Expense
            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Ps_Eor_Tax ON;
            INSERT INTO Capspay_Data_Archive.CapsPay.Ps_Eor_Tax
            (
                Ps_Eor_Tax_Id,
                Timecard_Header_Id,
                Tax_Type_Id,
                State_W4_Effective_Date,
                Is_Employee_Tax,
                Is_Supplemental_Pay,
                Is_Pending,
                Country,
                State,
                Amount,
                Amount_Calculated_On,
                Taxable_Amount,
                Tax_Rate,
                Geocode,
                Pay_Year_Month,
                Orig_Pay_Year_Month,
                Tax_Type,
                Is_Deleted,
                Update_Count,
                Created_On,
                Updated_On,
                Updated_By,
                Timecard_Header_Void_Id,
                Is_Courtesy_Tax,
                Is_Tax_Relief,
                Archived_On
            )
            SELECT DISTINCT
                   Eor_Tax.Ps_Eor_Tax_Id,
                   Eor_Tax.Timecard_Header_Id,
                   Eor_Tax.Tax_Type_Id,
                   Eor_Tax.State_W4_Effective_Date,
                   Eor_Tax.Is_Employee_Tax,
                   Eor_Tax.Is_Supplemental_Pay,
                   Eor_Tax.Is_Pending,
                   Eor_Tax.Country,
                   Eor_Tax.State,
                   Eor_Tax.Amount,
                   Eor_Tax.Amount_Calculated_On,
                   Eor_Tax.Taxable_Amount,
                   Eor_Tax.Tax_Rate,
                   Eor_Tax.Geocode,
                   Eor_Tax.Pay_Year_Month,
                   Eor_Tax.Orig_Pay_Year_Month,
                   Eor_Tax.Tax_Type,
                   Eor_Tax.Is_Deleted,
                   Eor_Tax.Update_Count,
                   Eor_Tax.Created_On,
                   Eor_Tax.Updated_On,
                   Eor_Tax.Updated_By,
                   Eor_Tax.Timecard_Header_Id,
                   Eor_Tax.Is_Courtesy_Tax,
                   Eor_Tax.Is_Tax_Relief,
                   GETDATE() AS Archived_On
            FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Eor_Tax Eor_Tax
                JOIN #Ps_Eor_Tax #Ps_Eor_Tax
                    ON #Ps_Eor_Tax.Ps_Eor_Tax_Id = Eor_Tax.Ps_Eor_Tax_Id;
            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Ps_Eor_Tax OFF;

            --Tc_Fringe
            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Tc_Fringe ON;
            INSERT INTO Capspay_Data_Archive.CapsPay.Tc_Fringe
            (
                Tc_Fringe_Id,
                Fr_Fringe_Line_Id,
                Timecard_Header_Id,
                Timecard_Day_Id,
                Schedule_Occupation_Id,
                Multiplier_Code,
                Fringe_Rate,
                Calc_By,
                Fringe_Quantity,
                Fringe_Amount,
                Client_Prod_Job_Num_Id,
                Tk1_Val_Fringe,
                Tk1_Val,
                Tk2_Val,
                Tk3_Val,
                Tk4_Val,
                Tk5_Val,
                Tk6_Val,
                Tk7_Val,
                Tk8_Val,
                Tk9_Val,
                Tk10_Val,
                Is_Payout_Pending,
                Fringe_Effective_Date,
                Is_Deleted,
                Update_Count,
                Updated_On,
                Updated_By,
                Temp_Id,
                Archived_On
            )
            SELECT DISTINCT
                   tcf.Tc_Fringe_Id,
                   tcf.Fr_Fringe_Line_Id,
                   tcf.Timecard_Header_Id,
                   tcf.Timecard_Day_Id,
                   tcf.Schedule_Occupation_Id,
                   tcf.Multiplier_Code,
                   tcf.Fringe_Rate,
                   tcf.Calc_By,
                   tcf.Fringe_Quantity,
                   tcf.Fringe_Amount,
                   tcf.Client_Prod_Job_Num_Id,
                   tcf.Tk1_Val_Fringe,
                   tcf.Tk1_Val,
                   tcf.Tk2_Val,
                   tcf.Tk3_Val,
                   tcf.Tk4_Val,
                   tcf.Tk5_Val,
                   tcf.Tk6_Val,
                   tcf.Tk7_Val,
                   tcf.Tk8_Val,
                   tcf.Tk9_Val,
                   tcf.Tk10_Val,
                   tcf.Is_Payout_Pending,
                   tcf.Fringe_Effective_Date,
                   tcf.Is_Deleted,
                   tcf.Update_Count,
                   tcf.Updated_On,
                   tcf.Updated_By,
                   tcf.Temp_Id,
                   GETDATE() AS Archived_On
            FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Fringe tcf
                JOIN #Tc_Fringe fring
                    ON fring.Tc_Fringe_Id = tcf.Tc_Fringe_Id;
            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Tc_Fringe OFF;

            SELECT TOP 222
                   *
            FROM #TimecardOtherPay
            WHERE Timecard_Day_Id IS NOT null

            --Tc_Other_Pay
            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Tc_Other_Pay ON;
            INSERT INTO Capspay_Data_Archive.CapsPay.Tc_Other_Pay
            (
                Timecard_Other_Pay_Id,
                Other_Pay_Definition_Id,
                Timecard_Header_Id,
                Timecard_Day_Id,
                Other_Pay_Date,
                Other_Pay_Rate,
                Other_Pay_Quantity,
                Other_Pay_Total_Gross,
                Tk1_Val,
                Tk2_Val,
                Tk3_Val,
                Tk4_Val,
                Tk5_Val,
                Tk6_Val,
                Tk7_Val,
                Tk8_Val,
                Tk9_Val,
                Tk10_Val,
                Is_Deleted,
                Update_Count,
                Updated_On,
                Updated_By,
                Temp_Id,
                Schedule_Occupation_Id,
                Work_State,
                Sort_Order,
                Is_Multiple,
                Is_Usage,
                Is_Session,
                Scale,
                Is_Vacation,
                Is_Holiday,
                Is_Misc,
                Is_Expense,
                Is_Taxable,
                Is_Compable,
                Is_Fringeable,
                Is_Commissionable,
                Is_Feesable,
                Rev_Mask,
                Exp_Mask,
                Rev_Mask_Corp,
                Exp_Mask_Corp,
                Is_Supplemental_Pay,
                Pay_Type_Id,
                is_worked_hours,
                Archived_On
            )
            SELECT DISTINCT
                   tco.Timecard_Other_Pay_Id,
                   tco.Other_Pay_Definition_Id,
                   tco.Timecard_Header_Id,
                   tco.Timecard_Day_Id,
                   tco.Other_Pay_Date,
                   tco.Other_Pay_Rate,
                   tco.Other_Pay_Quantity,
                   tco.Other_Pay_Total_Gross,
                   tco.Tk1_Val,
                   tco.Tk2_Val,
                   tco.Tk3_Val,
                   tco.Tk4_Val,
                   tco.Tk5_Val,
                   tco.Tk6_Val,
                   tco.Tk7_Val,
                   tco.Tk8_Val,
                   tco.Tk9_Val,
                   tco.Tk10_Val,
                   tco.Is_Deleted,
                   tco.Update_Count,
                   tco.Updated_On,
                   tco.Updated_By,
                   tco.Temp_Id,
                   tco.Schedule_Occupation_Id,
                   tco.Work_State,
                   tco.Sort_Order,
                   tco.Is_Multiple,
                   tco.Is_Usage,
                   tco.Is_Session,
                   tco.Scale,
                   tco.Is_Vacation,
                   tco.Is_Holiday,
                   tco.Is_Misc,
                   tco.Is_Expense,
                   tco.Is_Taxable,
                   tco.Is_Compable,
                   tco.Is_Fringeable,
                   tco.Is_Commissionable,
                   tco.Is_Feesable,
                   tco.Rev_Mask,
                   tco.Exp_Mask,
                   tco.Rev_Mask_Corp,
                   tco.Exp_Mask_Corp,
                   tco.Is_Supplemental_Pay,
                   tco.Pay_Type_Id,
                   tco.is_worked_hours,
                   GETDATE() AS Archived_On
            FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Other_Pay tco
                JOIN #TimecardOtherPay op
                    ON op.Timecard_Other_Pay_Id = tco.Timecard_Other_Pay_Id
            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Tc_Other_Pay OFF;

            --Tc_Timecard_Msgs
            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Tc_Timecard_Msgs ON;
            INSERT INTO Capspay_Data_Archive.CapsPay.Tc_Timecard_Msgs
            (
                Message_Id,
                Batch_Id,
                Timecard_Header_Id,
                SSN,
                Created_On,
                Process_Type,
                Severity,
                Compute_Msg,
                Is_Deleted,
                Updated_By
            )
            SELECT DISTINCT
                   msgs.Message_Id,
                   msgs.Batch_Id,
                   msgs.Timecard_Header_Id,
                   msgs.SSN,
                   msgs.Created_On,
                   msgs.Process_Type,
                   msgs.Severity,
                   msgs.Compute_Msg,
                   msgs.Is_Deleted,
                   msgs.Updated_By
            FROM Capspay_Data_Archive.CapsPay.Tc_Timecard_Msgs msgs
                JOIN #TcTimecardMsgs msg
                    ON msg.Message_Id = msgs.Message_Id;
            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Tc_Timecard_Msgs OFF;


            --Tc_Tax_Override
            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Tc_Tax_Override ON;
            INSERT INTO Capspay_Data_Archive.CapsPay.Tc_Tax_Override
            (
                Tc_Tax_Override_Id,
                Timecard_Header_Id,
                Tax_Type_Id,
                Tax_Override_Amount,
                Is_Deleted,
                Created_By,
                Calculated_Tax,
                Archived_On
            )
            SELECT DISTINCT
                   tax_override.Tc_Tax_Override_Id,
                   tax_override.Timecard_Header_Id,
                   tax_override.Tax_Type_Id,
                   tax_override.Tax_Override_Amount,
                   tax_override.Is_Deleted,
                   tax_override.Created_By,
                   tax_override.Calculated_Tax,
                   GETDATE() AS Archived_On
            FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Tax_Override tax_override
                JOIN #TcTaxOverride tch
                    ON tch.Tc_Tax_Override_Id = tax_override.Tc_Tax_Override_Id;
            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Tc_Tax_Override OFF;

            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Tc_Timecard_Billing_Fee ON;
            INSERT INTO Capspay_Data_Archive.CapsPay.Tc_Timecard_Billing_Fee
            (
                Timecard_Billing_Fee_Id,
                Timecard_Header_Id,
                Fee_Type_Id,
                Wc_Code_Id,
                Wc_State_Id,
                Fr_Fringe_Line_Id,
                Line_Type,
                Schedule_Occupation_Id,
                Work_Date,
                Work_State,
                Is_Flat,
                Amount_Billed_On,
                Taxable_Amount,
                Tax_Rate,
                Calc_By,
                Amount,
                Description,
                Country,
                State,
                Client_Prod_Job_Num_Id,
                Tk1_Val_Fringe,
                Tk1_Val,
                Tk2_Val,
                Tk3_Val,
                Tk4_Val,
                Tk5_Val,
                Tk6_Val,
                Tk7_Val,
                Tk8_Val,
                Tk9_Val,
                Tk10_Val,
                Tk_Work_State,
                Is_Deleted,
                Update_Count,
                Created_On,
                Updated_On,
                Updated_By,
                Temp_Id,
                Archived_On
            )
            SELECT DISTINCT
                   Timecard_Billing_Fee_Id,
                   tc_billing.Timecard_Header_Id,
                   Fee_Type_Id,
                   Wc_Code_Id,
                   Wc_State_Id,
                   Fr_Fringe_Line_Id,
                   Line_Type,
                   Schedule_Occupation_Id,
                   Work_Date,
                   Work_State,
                   Is_Flat,
                   Amount_Billed_On,
                   Taxable_Amount,
                   Tax_Rate,
                   Calc_By,
                   Amount,
                   Description,
                   Country,
                   State,
                   Client_Prod_Job_Num_Id,
                   Tk1_Val_Fringe,
                   Tk1_Val,
                   Tk2_Val,
                   Tk3_Val,
                   Tk4_Val,
                   Tk5_Val,
                   Tk6_Val,
                   Tk7_Val,
                   Tk8_Val,
                   Tk9_Val,
                   Tk10_Val,
                   Tk_Work_State,
                   Is_Deleted,
                   Update_Count,
                   Created_On,
                   Updated_On,
                   Updated_By,
                   Temp_Id,
                   GETDATE() AS Archived_On
            FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Billing_Fee tc_billing
                JOIN #Tc_Timecard_Header tch
                    ON tch.Timecard_Header_Id = tc_billing.Timecard_Header_Id;

            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Tc_Timecard_Billing_Fee OFF;


            --Tc_Timecard_Billing_Deduction
            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Tc_Timecard_Billing_Deduction ON;
            INSERT INTO Capspay_Data_Archive.CapsPay.Tc_Timecard_Billing_Deduction
            (
                Timecard_Billing_Deduction_Id,
                Timecard_Header_Id,
                Deduction_Type_Id,
                Schedule_Occupation_Id,
                Work_Date,
                Work_State,
                Is_Flat,
                Amount_Billed_On,
                Taxable_Amount,
                Tax_Rate,
                Calc_By,
                Amount,
                Description,
                Country,
                State,
                Client_Prod_Job_Num_Id,
                Tk1_Val_Fringe,
                Tk1_Val,
                Tk2_Val,
                Tk3_Val,
                Tk4_Val,
                Tk5_Val,
                Tk6_Val,
                Tk7_Val,
                Tk8_Val,
                Tk9_Val,
                Tk10_Val,
                Tk_Work_State,
                Is_Deleted,
                Update_Count,
                Created_On,
                Updated_On,
                Updated_By,
                Temp_Id,
                Archived_On
            )
            SELECT DISTINCT
                   tc_billing.Timecard_Billing_Deduction_Id,
                   tc_billing.Timecard_Header_Id,
                   tc_billing.Deduction_Type_Id,
                   tc_billing.Schedule_Occupation_Id,
                   tc_billing.Work_Date,
                   tc_billing.Work_State,
                   tc_billing.Is_Flat,
                   tc_billing.Amount_Billed_On,
                   tc_billing.Taxable_Amount,
                   tc_billing.Tax_Rate,
                   tc_billing.Calc_By,
                   tc_billing.Amount,
                   tc_billing.Description,
                   tc_billing.Country,
                   tc_billing.State,
                   tc_billing.Client_Prod_Job_Num_Id,
                   tc_billing.Tk1_Val_Fringe,
                   tc_billing.Tk1_Val,
                   tc_billing.Tk2_Val,
                   tc_billing.Tk3_Val,
                   tc_billing.Tk4_Val,
                   tc_billing.Tk5_Val,
                   tc_billing.Tk6_Val,
                   tc_billing.Tk7_Val,
                   tc_billing.Tk8_Val,
                   tc_billing.Tk9_Val,
                   tc_billing.Tk10_Val,
                   tc_billing.Tk_Work_State,
                   tc_billing.Is_Deleted,
                   tc_billing.Update_Count,
                   tc_billing.Created_On,
                   tc_billing.Updated_On,
                   tc_billing.Updated_By,
                   tc_billing.Temp_Id,
                   GETDATE() AS Archived_On
            FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Billing_Deduction tc_billing
                JOIN #TcTimecardBillingDeduction bd
                    ON bd.Timecard_Billing_Deduction_Id = tc_billing.Timecard_Billing_Deduction_Id;
            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Tc_Timecard_Billing_Deduction OFF;

            --Tc_Timecard_Billing_Tax
            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Tc_Timecard_Billing_Tax ON;
            INSERT INTO Capspay_Data_Archive.CapsPay.Tc_Timecard_Billing_Tax
            (
                Timecard_Billing_Tax_Id,
                Timecard_Header_Id,
                Tax_Type_Id,
                Schedule_Occupation_Id,
                Work_Date,
                Work_State,
                Is_Flat,
                Amount_Billed_On,
                Taxable_Amount,
                Tax_Rate,
                Calc_By,
                Amount,
                Description,
                Country,
                State,
                Client_Prod_Job_Num_Id,
                Tk1_Val_Fringe,
                Tk1_Val,
                Tk2_Val,
                Tk3_Val,
                Tk4_Val,
                Tk5_Val,
                Tk6_Val,
                Tk7_Val,
                Tk8_Val,
                Tk9_Val,
                Tk10_Val,
                Tk_Work_State,
                Tax_Type,
                Is_Deleted,
                Update_Count,
                Created_On,
                Updated_On,
                Updated_By,
                Temp_Id,
                Is_Tax_Relief,
                Archived_On
            )
            SELECT DISTINCT
                   tc_billing.Timecard_Billing_Tax_Id,
                   tc_billing.Timecard_Header_Id,
                   tc_billing.Tax_Type_Id,
                   tc_billing.Schedule_Occupation_Id,
                   tc_billing.Work_Date,
                   tc_billing.Work_State,
                   tc_billing.Is_Flat,
                   tc_billing.Amount_Billed_On,
                   tc_billing.Taxable_Amount,
                   tc_billing.Tax_Rate,
                   tc_billing.Calc_By,
                   tc_billing.Amount,
                   tc_billing.Description,
                   tc_billing.Country,
                   tc_billing.State,
                   tc_billing.Client_Prod_Job_Num_Id,
                   tc_billing.Tk1_Val_Fringe,
                   tc_billing.Tk1_Val,
                   tc_billing.Tk2_Val,
                   tc_billing.Tk3_Val,
                   tc_billing.Tk4_Val,
                   tc_billing.Tk5_Val,
                   tc_billing.Tk6_Val,
                   tc_billing.Tk7_Val,
                   tc_billing.Tk8_Val,
                   tc_billing.Tk9_Val,
                   tc_billing.Tk10_Val,
                   tc_billing.Tk_Work_State,
                   tc_billing.Tax_Type,
                   tc_billing.Is_Deleted,
                   tc_billing.Update_Count,
                   tc_billing.Created_On,
                   tc_billing.Updated_On,
                   tc_billing.Updated_By,
                   tc_billing.Temp_Id,
                   tc_billing.Is_Tax_Relief,
                   GETDATE() AS Archived_On
            FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Billing_Tax tc_billing
                JOIN #Tc_Timecard_Header tch
                    ON tch.Timecard_Header_Id = tc_billing.Timecard_Header_Id;
            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Tc_Timecard_Billing_Tax OFF;

            --Tc_Timecard_Billing_Workers_Comp
            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Tc_Timecard_Billing_Workers_Comp ON;
            INSERT INTO Capspay_Data_Archive.CapsPay.Tc_Timecard_Billing_Workers_Comp
            (
                Timecard_Billing_Workers_Comp_Id,
                Timecard_Header_Id,
                Wc_Code_Id,
                Wc_State_Id,
                Schedule_Occupation_Id,
                Work_Date,
                Work_State,
                Is_Flat,
                Amount_Billed_On,
                Taxable_Amount,
                Tax_Rate,
                Calc_By,
                Amount,
                Description,
                Country,
                State,
                Client_Prod_Job_Num_Id,
                Tk1_Val_Fringe,
                Tk1_Val,
                Tk2_Val,
                Tk3_Val,
                Tk4_Val,
                Tk5_Val,
                Tk6_Val,
                Tk7_Val,
                Tk8_Val,
                Tk9_Val,
                Tk10_Val,
                Tk_Work_State,
                Is_Deleted,
                Update_Count,
                Created_On,
                Updated_On,
                Updated_By,
                Temp_Id,
                Archived_On
            )
            SELECT DISTINCT
                   tc_billing.Timecard_Billing_Workers_Comp_Id,
                   tc_billing.Timecard_Header_Id,
                   tc_billing.Wc_Code_Id,
                   tc_billing.Wc_State_Id,
                   tc_billing.Schedule_Occupation_Id,
                   tc_billing.Work_Date,
                   tc_billing.Work_State,
                   tc_billing.Is_Flat,
                   tc_billing.Amount_Billed_On,
                   tc_billing.Taxable_Amount,
                   tc_billing.Tax_Rate,
                   tc_billing.Calc_By,
                   tc_billing.Amount,
                   tc_billing.Description,
                   tc_billing.Country,
                   tc_billing.State,
                   tc_billing.Client_Prod_Job_Num_Id,
                   tc_billing.Tk1_Val_Fringe,
                   tc_billing.Tk1_Val,
                   tc_billing.Tk2_Val,
                   tc_billing.Tk3_Val,
                   tc_billing.Tk4_Val,
                   tc_billing.Tk5_Val,
                   tc_billing.Tk6_Val,
                   tc_billing.Tk7_Val,
                   tc_billing.Tk8_Val,
                   tc_billing.Tk9_Val,
                   tc_billing.Tk10_Val,
                   tc_billing.Tk_Work_State,
                   tc_billing.Is_Deleted,
                   tc_billing.Update_Count,
                   tc_billing.Created_On,
                   tc_billing.Updated_On,
                   tc_billing.Updated_By,
                   tc_billing.Temp_Id,
                   GETDATE() AS Archived_On
            FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Billing_Workers_Comp tc_billing
                JOIN #TcTimecard_BillingWorkers_Comp comp
                    ON tc_billing.Timecard_Billing_Workers_Comp_Id = comp.Timecard_Billing_Workers_Comp_Id;
            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Tc_Timecard_Billing_Workers_Comp OFF;

            --Tc_Timecard_Deduction
            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Tc_Timecard_Deduction ON;
            INSERT INTO Capspay_Data_Archive.CapsPay.Tc_Timecard_Deduction
            (
                Timecard_Deduction_Id,
                Timecard_Header_Id,
                Deduction_Type_Id,
                Eor_Employee_Deduction_Id,
                Union_Contract_Deduction_Id,
                Batch_Deduction_Id,
                Eor_Employee_Garnishment_Id,
                Eor_Employee_Minor_Trust_Fund_Id,
                Client_Prod_Job_Num_Id,
                Deduction_Date,
                Amount,
                Amount_Calculated_On,
                Is_Not_Taken,
                Is_One_Time_Deduction,
                Is_Zero_Net,
                Calc_By,
                Calc_Rate,
                Pr_Vendor_Id,
                Tk1_Val,
                Tk2_Val,
                Tk3_Val,
                Tk4_Val,
                Tk5_Val,
                Tk6_Val,
                Tk7_Val,
                Tk8_Val,
                Tk9_Val,
                Tk10_Val,
                Note,
                Is_Deleted,
                Update_Count,
                Created_On,
                Updated_On,
                Updated_By,
                Is_Split,
                Archived_On
            )
            SELECT DISTINCT
                   ttd.Timecard_Deduction_Id,
                   ttd.Timecard_Header_Id,
                   ttd.Deduction_Type_Id,
                   ttd.Eor_Employee_Deduction_Id,
                   ttd.Union_Contract_Deduction_Id,
                   ttd.Batch_Deduction_Id,
                   ttd.Eor_Employee_Garnishment_Id,
                   ttd.Eor_Employee_Minor_Trust_Fund_Id,
                   ttd.Client_Prod_Job_Num_Id,
                   ttd.Deduction_Date,
                   ttd.Amount,
                   ttd.Amount_Calculated_On,
                   ttd.Is_Not_Taken,
                   ttd.Is_One_Time_Deduction,
                   ttd.Is_Zero_Net,
                   ttd.Calc_By,
                   ttd.Calc_Rate,
                   ttd.Pr_Vendor_Id,
                   ttd.Tk1_Val,
                   ttd.Tk2_Val,
                   ttd.Tk3_Val,
                   ttd.Tk4_Val,
                   ttd.Tk5_Val,
                   ttd.Tk6_Val,
                   ttd.Tk7_Val,
                   ttd.Tk8_Val,
                   ttd.Tk9_Val,
                   ttd.Tk10_Val,
                   ttd.Note,
                   ttd.Is_Deleted,
                   ttd.Update_Count,
                   ttd.Created_On,
                   ttd.Updated_On,
                   ttd.Updated_By,
                   ttd.Is_Split,
                   GETDATE() AS Archived_On
            FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Deduction ttd
                JOIN #TcTimecardDeduction tcd
                    ON ttd.Timecard_Deduction_Id = tcd.Timecard_Deduction_Id;
            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Tc_Timecard_Deduction OFF;


            --Tc_Timecard_Deduction_Alloc
            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Tc_Timecard_Deduction_Alloc ON;
            INSERT INTO Capspay_Data_Archive.CapsPay.Tc_Timecard_Deduction_Alloc
            (
                Timecard_Deduction_Alloc_Id,
                Timecard_Deduction_Id,
                Tk1_Val,
                Tk2_Val,
                Tk3_Val,
                Tk4_Val,
                Tk5_Val,
                Tk6_Val,
                Tk7_Val,
                Tk8_Val,
                Tk9_Val,
                Tk10_Val,
                Calc_By,
                Split_Units,
                Split_Deduction,
                Is_Deleted,
                Created_On,
                Created_By,
                Updated_On,
                Updated_By,
                Archived_On
            )
            SELECT DISTINCT
                   ttda.Timecard_Deduction_Alloc_Id,
                   ttda.Timecard_Deduction_Id,
                   ttda.Tk1_Val,
                   ttda.Tk2_Val,
                   ttda.Tk3_Val,
                   ttda.Tk4_Val,
                   ttda.Tk5_Val,
                   ttda.Tk6_Val,
                   ttda.Tk7_Val,
                   ttda.Tk8_Val,
                   ttda.Tk9_Val,
                   ttda.Tk10_Val,
                   ttda.Calc_By,
                   ttda.Split_Units,
                   ttda.Split_Deduction,
                   ttda.Is_Deleted,
                   ttda.Created_On,
                   ttda.Created_By,
                   ttda.Updated_On,
                   ttda.Updated_By,
                   GETDATE() AS Archived_On
            FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Deduction_Alloc ttda
                JOIN #TcTimecardDeductionAlloc alloc
                    ON alloc.Timecard_Deduction_Alloc_Id = ttda.Timecard_Deduction_Alloc_Id;
            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Tc_Timecard_Deduction_Alloc OFF;

            --Tc_Timecard_Expense_Alloc
            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Tc_Timecard_Expense_Alloc ON;
            INSERT INTO Capspay_Data_Archive.CapsPay.Tc_Timecard_Expense_Alloc
            (
                Timecard_Expense_Alloc_Id,
                Timecard_Expense_Id,
                Tk1_Val,
                Tk2_Val,
                Tk3_Val,
                Tk4_Val,
                Tk5_Val,
                Tk6_Val,
                Tk7_Val,
                Tk8_Val,
                Tk9_Val,
                Tk10_Val,
                Calc_By,
                Split_Units,
                Split_Expense,
                Is_Deleted,
                Created_On,
                Created_By,
                Updated_On,
                Updated_By,
                Archived_On
            )
            SELECT DISTINCT
                   tcea.Timecard_Expense_Alloc_Id,
                   tcea.Timecard_Expense_Id,
                   tcea.Tk1_Val,
                   tcea.Tk2_Val,
                   tcea.Tk3_Val,
                   tcea.Tk4_Val,
                   tcea.Tk5_Val,
                   tcea.Tk6_Val,
                   tcea.Tk7_Val,
                   tcea.Tk8_Val,
                   tcea.Tk9_Val,
                   tcea.Tk10_Val,
                   tcea.Calc_By,
                   tcea.Split_Units,
                   tcea.Split_Expense,
                   tcea.Is_Deleted,
                   tcea.Created_On,
                   tcea.Created_By,
                   tcea.Updated_On,
                   tcea.Updated_By,
                   GETDATE() AS Archived_On
            FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Expense_Alloc tcea
                JOIN #TcExpenseAlloc tce
                    ON tcea.Timecard_Expense_Alloc_Id = tce.Timecard_Expense_Alloc_Id;
            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Tc_Timecard_Expense_Alloc OFF;

            --Tc_Timecard_Gross
            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Tc_Timecard_Gross ON;
            INSERT INTO Capspay_Data_Archive.CapsPay.Tc_Timecard_Gross
            (
                Timecard_Gross_Id,
                Timecard_Header_Id,
                Timecard_Day_Id,
                Tk1_Val,
                Tk2_Val,
                Tk3_Val,
                Tk4_Val,
                Tk5_Val,
                Tk6_Val,
                Tk7_Val,
                Tk8_Val,
                Tk9_Val,
                Tk10_Val,
                Pay_Type_Code,
                Pay_Type,
                G_Mp1units,
                G_Mp2units,
                G_Is_Force,
                G_Calc_Pay_Rate,
                G_Mult,
                G_Hours,
                G_Gross,
                Is_Actual_Work,
                Is_Pensionable,
                Is_Compable,
                Is_Billable,
                Is_Holidayable,
                Is_Vacationable,
                Is_Taxable,
                G_Pension_Hours,
                Is_From_Calc,
                Schedule_Occupation_Id,
                Tc_Fringe_Payout_Id,
                Tc_Timecard_Day_Hnw_Payout_Id,
                Is_Deleted,
                Update_Count,
                Updated_On,
                Updated_By,
                Temp_Id,
                Hourly_Scale_Rate,
                Benefit_Hourly_Scale_Rate,
                Pay_Type_Id,
                Scale,
                Job_Gl,
                Proj_Gl,
                Work_Div,
                Work_Dept,
                Is_Hide_Rate,
                Is_Override_Sick_Time_Hours,
                Sick_Time_Hours,
                Is_Override_Pay_Amount,
                Work_State,
                Actual_Work_Hours,
                Sort_Order,
                Is_Multiple,
                Is_Usage,
                Exp_Mask,
                Exp_Mask_Corp,
                Is_Commissionable,
                Is_Expense,
                Is_Feesable,
                Is_Misc,
                Is_Other_Pay,
                Is_Supplemental_Pay,
                Rev_Mask,
                Rev_Mask_Corp,
                Client_Prod_Job_Num_Id,
                Voucher_Number,
                Work_Zone,
                Work_Status,
                Work_Day_Num,
                Is_On_Prod,
                Work_Start_Date,
                Work_End_Date,
                Pay_Rate,
                Hourly_Pay_Rate,
                Hourly_Ot_Rate,
                Geocode,
                Project_Employee_Id,
                Contract_Id,
                Union_Local_Id,
                Union_Id,
                Project_Location_Id,
                Expense_Location,
                Occupation_Id,
                Location_Id,
                Is_Split,
                Is_Pay_Type_Sick_Time_Accrual,
                is_worked_hours,
                G_Pension_Gross,
                G_Pension_Units,
                Is_Cfwt_Exempt,
                Created_On,
                Is_Sick_Pay,
                Archived_On
            )
            SELECT DISTINCT
                   tcg.Timecard_Gross_Id,
                   tcg.Timecard_Header_Id,
                   tcg.Timecard_Day_Id,
                   tcg.Tk1_Val,
                   tcg.Tk2_Val,
                   tcg.Tk3_Val,
                   tcg.Tk4_Val,
                   tcg.Tk5_Val,
                   tcg.Tk6_Val,
                   tcg.Tk7_Val,
                   tcg.Tk8_Val,
                   tcg.Tk9_Val,
                   tcg.Tk10_Val,
                   tcg.Pay_Type_Code,
                   tcg.Pay_Type,
                   tcg.G_Mp1units,
                   tcg.G_Mp2units,
                   tcg.G_Is_Force,
                   tcg.G_Calc_Pay_Rate,
                   tcg.G_Mult,
                   tcg.G_Hours,
                   tcg.G_Gross,
                   tcg.Is_Actual_Work,
                   tcg.Is_Pensionable,
                   tcg.Is_Compable,
                   tcg.Is_Billable,
                   tcg.Is_Holidayable,
                   tcg.Is_Vacationable,
                   tcg.Is_Taxable,
                   tcg.G_Pension_Hours,
                   tcg.Is_From_Calc,
                   tcg.Schedule_Occupation_Id,
                   tcg.Tc_Fringe_Payout_Id,
                   tcg.Tc_Timecard_Day_Hnw_Payout_Id,
                   tcg.Is_Deleted,
                   tcg.Update_Count,
                   tcg.Updated_On,
                   tcg.Updated_By,
                   tcg.Temp_Id,
                   tcg.Hourly_Scale_Rate,
                   tcg.Benefit_Hourly_Scale_Rate,
                   tcg.Pay_Type_Id,
                   tcg.Scale,
                   tcg.Job_Gl,
                   tcg.Proj_Gl,
                   tcg.Work_Div,
                   tcg.Work_Dept,
                   tcg.Is_Hide_Rate,
                   tcg.Is_Override_Sick_Time_Hours,
                   tcg.Sick_Time_Hours,
                   tcg.Is_Override_Pay_Amount,
                   tcg.Work_State,
                   tcg.Actual_Work_Hours,
                   tcg.Sort_Order,
                   tcg.Is_Multiple,
                   tcg.Is_Usage,
                   tcg.Exp_Mask,
                   tcg.Exp_Mask_Corp,
                   tcg.Is_Commissionable,
                   tcg.Is_Expense,
                   tcg.Is_Feesable,
                   tcg.Is_Misc,
                   tcg.Is_Other_Pay,
                   tcg.Is_Supplemental_Pay,
                   tcg.Rev_Mask,
                   tcg.Rev_Mask_Corp,
                   tcg.Client_Prod_Job_Num_Id,
                   tcg.Voucher_Number,
                   tcg.Work_Zone,
                   tcg.Work_Status,
                   tcg.Work_Day_Num,
                   tcg.Is_On_Prod,
                   tcg.Work_Start_Date,
                   tcg.Work_End_Date,
                   tcg.Pay_Rate,
                   tcg.Hourly_Pay_Rate,
                   tcg.Hourly_Ot_Rate,
                   tcg.Geocode,
                   tcg.Project_Employee_Id,
                   tcg.Contract_Id,
                   tcg.Union_Local_Id,
                   tcg.Union_Id,
                   tcg.Project_Location_Id,
                   tcg.Expense_Location,
                   tcg.Occupation_Id,
                   tcg.Location_Id,
                   tcg.Is_Split,
                   tcg.Is_Pay_Type_Sick_Time_Accrual,
                   tcg.is_worked_hours,
                   tcg.G_Pension_Gross,
                   tcg.G_Pension_Units,
                   tcg.Is_Cfwt_Exempt,
                   tcg.Created_On,
                   tcg.Is_Sick_Pay,
                   GETDATE() AS Archived_On
            FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Gross tcg
                JOIN #Tc_Timecard_Gross tch
                    ON tch.Timecard_Gross_Id = tcg.Timecard_Gross_Id;
            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Tc_Timecard_Gross OFF;

            ----Tc_Timecard_Gross_Alloc
            --SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Tc_Timecard_Gross_Alloc ON;
            --INSERT INTO Capspay_Data_Archive.CapsPay.Tc_Timecard_Gross_Alloc
            --(
            --    Timecard_Gross_Alloc_Id,
            --    Timecard_Gross_Id,
            --    Tk1_Val,
            --    Tk2_Val,
            --    Tk3_Val,
            --    Tk4_Val,
            --    Tk5_Val,
            --    Tk6_Val,
            --    Tk7_Val,
            --    Tk8_Val,
            --    Tk9_Val,
            --    Tk10_Val,
            --    Split_Type,
            --    Calc_By,
            --    Split_Units,
            --    Split_Hours,
            --    Split_Gross,
            --    Is_Deleted,
            --    Created_On,
            --    Created_By,
            --    Updated_On,
            --    Updated_By,
            --    Archived_On
            --)
            --SELECT DISTINCT
            --       tcga.Timecard_Gross_Alloc_Id,
            --       tcga.Timecard_Gross_Id,
            --       tcga.Tk1_Val,
            --       tcga.Tk2_Val,
            --       tcga.Tk3_Val,
            --       tcga.Tk4_Val,
            --       tcga.Tk5_Val,
            --       tcga.Tk6_Val,
            --       tcga.Tk7_Val,
            --       tcga.Tk8_Val,
            --       tcga.Tk9_Val,
            --       tcga.Tk10_Val,
            --       tcga.Split_Type,
            --       tcga.Calc_By,
            --       tcga.Split_Units,
            --       tcga.Split_Hours,
            --       tcga.Split_Gross,
            --       tcga.Is_Deleted,
            --       tcga.Created_On,
            --       tcga.Created_By,
            --       tcga.Updated_On,
            --       tcga.Updated_By,
            --       GETDATE() AS Archived_On
            --FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Gross_Alloc tcga
            --    JOIN #Tc_Timecard_Gross tcg
            --        ON tcg.Timecard_Gross_Id = tcga.Timecard_Gross_Id;
            --SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Tc_Timecard_Gross_Alloc OFF;

            --Tc_Timecard_Header_Adjustment
            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Tc_Timecard_Header_Adjustment ON;
            INSERT INTO Capspay_Data_Archive.CapsPay.Tc_Timecard_Header_Adjustment
            (
                Timecard_Header_Adjustment_Id,
                Timecard_Header_Id,
                Is_Negative_Adjustment,
                Is_Adjust_Billing,
                Is_Adjust_EOR,
                Is_Void_Check,
                Is_Net_Returned,
                Is_Adjust_Orig_Geocode,
                Is_Adjust_Orig_Fed_State_W4,
                Is_Adjust_Pending_EOR_Tax,
                Is_Check_Reissue,
                Is_Force_Mtf_Refund,
                Is_Force_Garnishments_Refund,
                Adjustment_Type,
                Void_Type,
                Is_Deleted,
                Update_Count,
                Created_By,
                Created_On,
                Updated_By,
                Updated_On,
                Is_Pension_Adjustment,
                Is_Do_Not_ReCalculate_Employer_Taxes,
                Is_Do_Not_ReCalculate_Employee_Taxes,
                Is_Do_Not_ReCalculate_Workers_Comp,
                Is_Do_Not_ReCalculate_Handling_Fees,
                Adjustment_Reason,
                Archived_On
            )
            SELECT DISTINCT
                   tcha.Timecard_Header_Adjustment_Id,
                   tcha.Timecard_Header_Id,
                   tcha.Is_Negative_Adjustment,
                   tcha.Is_Adjust_Billing,
                   tcha.Is_Adjust_EOR,
                   tcha.Is_Void_Check,
                   tcha.Is_Net_Returned,
                   tcha.Is_Adjust_Orig_Geocode,
                   tcha.Is_Adjust_Orig_Fed_State_W4,
                   tcha.Is_Adjust_Pending_EOR_Tax,
                   tcha.Is_Check_Reissue,
                   tcha.Is_Force_Mtf_Refund,
                   tcha.Is_Force_Garnishments_Refund,
                   tcha.Adjustment_Type,
                   tcha.Void_Type,
                   tcha.Is_Deleted,
                   tcha.Update_Count,
                   tcha.Created_By,
                   tcha.Created_On,
                   tcha.Updated_By,
                   tcha.Updated_On,
                   tcha.Is_Pension_Adjustment,
                   tcha.Is_Do_Not_ReCalculate_Employer_Taxes,
                   tcha.Is_Do_Not_ReCalculate_Employee_Taxes,
                   tcha.Is_Do_Not_ReCalculate_Workers_Comp,
                   tcha.Is_Do_Not_ReCalculate_Handling_Fees,
                   tcha.Adjustment_Reason,
                   GETDATE() AS Archived_On
            FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Header_Adjustment tcha
                JOIN #TcTimecardHeaderAdjustment tch
                    ON tch.Timecard_Header_Adjustment_Id = tcha.Timecard_Header_Adjustment_Id;
            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Tc_Timecard_Header_Adjustment OFF;

            --Tc_Timecard_Header_Tk
            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Tc_Timecard_Header_Tk ON;
            INSERT INTO Capspay_Data_Archive.CapsPay.Tc_Timecard_Header_Tk
            (
                Timecard_Header_Tk_Id,
                Timecard_Header_Id,
                Tk1_Val,
                Tk2_Val,
                Tk3_Val,
                Tk4_Val,
                Tk5_Val,
                Tk6_Val,
                Tk7_Val,
                Tk8_Val,
                Tk9_Val,
                Tk10_Val,
                Is_Deleted,
                Update_Count,
                Updated_On,
                Updated_By,
                Archived_On
            )
            SELECT DISTINCT
                   tcha.Timecard_Header_Tk_Id,
                   tcha.Timecard_Header_Id,
                   tcha.Tk1_Val,
                   tcha.Tk2_Val,
                   tcha.Tk3_Val,
                   tcha.Tk4_Val,
                   tcha.Tk5_Val,
                   tcha.Tk6_Val,
                   tcha.Tk7_Val,
                   tcha.Tk8_Val,
                   tcha.Tk9_Val,
                   tcha.Tk10_Val,
                   tcha.Is_Deleted,
                   tcha.Update_Count,
                   tcha.Updated_On,
                   tcha.Updated_By,
                   GETDATE() AS Archived_On
            FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Header_Tk tcha
                JOIN #TcTimecardHeaderTk tch
                    ON tch.Timecard_Header_Tk_Id = tcha.Timecard_Header_Tk_Id;
            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Tc_Timecard_Header_Tk OFF;

            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Vi_Interface_Batch ON;
            INSERT INTO Capspay_Data_Archive.CapsPay.Vi_Interface_Batch
            (
                Interface_Batch_Id,
                File_Name,
                Description,
                Batch_Id,
                Client_Id,
                Project_Id,
                Status,
                Msg,
                Is_Deleted,
                Update_Count,
                Created_On,
                Updated_On,
                Updated_By,
                Archived_On
            )
            SELECT DISTINCT
                   vba.Interface_Batch_Id,
                   vba.File_Name,
                   vba.Description,
                   vba.Batch_Id,
                   vba.Client_Id,
                   vba.Project_Id,
                   vba.Status,
                   vba.Msg,
                   vba.Is_Deleted,
                   vba.Update_Count,
                   vba.Created_On,
                   vba.Updated_On,
                   vba.Updated_By,
                   GETDATE() AS Archived_On
            FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Vi_Interface_Batch vba
                JOIN #ViInterfaceBatch tmp_vba
                    ON tmp_vba.Interface_Batch_Id = vba.Interface_Batch_Id;
            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Vi_Interface_Batch OFF;

            ---Vi_Interface_Employee
            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Vi_Interface_Employee ON;
            INSERT INTO Capspay_Data_Archive.CapsPay.Vi_Interface_Employee
            (
                Interface_Employee_Id,
                Interface_Batch_Id,
                Ssn,
                First_Name,
                Last_Name,
                Middle_Initial,
                Employee_Type,
                Fed_Id,
                Corp_Name,
                Birth_Date,
                Addr_Line_1,
                Addr_Line_2,
                City,
                State,
                Zip,
                Phone,
                Gender,
                Ethnicity,
                EEO1_Class,
                Hire_Date,
                Rehire_Date,
                Service_Date,
                Term_Date,
                Union_Id,
                Tax_State,
                Eligible_For_Rehire,
                Marital_Status,
                Num_Allowances,
                Employee_Id,
                Project_Employee_Id,
                Eor_Employee_Id,
                Eor_Loan_Out_Corp_Id,
                Is_Deleted,
                Status,
                Msg,
                Misc_1_Info,
                Misc_2_Info,
                Misc_3_Info,
                Misc_4_Info,
                Department,
                Team_Area,
                Wt_Gl_Pr_Code,
                Pay_Rate,
                Performance_Type,
                Pay_Frequency,
                Email,
                Citizen_Status,
                Update_Count,
                Created_On,
                Updated_On,
                Updated_By,
                Archived_On
            )
            SELECT DISTINCT
                   vba.Interface_Employee_Id,
                   vba.Interface_Batch_Id,
                   vba.Ssn,
                   vba.First_Name,
                   vba.Last_Name,
                   vba.Middle_Initial,
                   vba.Employee_Type,
                   vba.Fed_Id,
                   vba.Corp_Name,
                   vba.Birth_Date,
                   vba.Addr_Line_1,
                   vba.Addr_Line_2,
                   vba.City,
                   vba.State,
                   vba.Zip,
                   vba.Phone,
                   vba.Gender,
                   vba.Ethnicity,
                   vba.EEO1_Class,
                   vba.Hire_Date,
                   vba.Rehire_Date,
                   vba.Service_Date,
                   vba.Term_Date,
                   vba.Union_Id,
                   vba.Tax_State,
                   vba.Eligible_For_Rehire,
                   vba.Marital_Status,
                   vba.Num_Allowances,
                   vba.Employee_Id,
                   vba.Project_Employee_Id,
                   vba.Eor_Employee_Id,
                   vba.Eor_Loan_Out_Corp_Id,
                   vba.Is_Deleted,
                   vba.Status,
                   vba.Msg,
                   vba.Misc_1_Info,
                   vba.Misc_2_Info,
                   vba.Misc_3_Info,
                   vba.Misc_4_Info,
                   vba.Department,
                   vba.Team_Area,
                   vba.Wt_Gl_Pr_Code,
                   vba.Pay_Rate,
                   vba.Performance_Type,
                   vba.Pay_Frequency,
                   vba.Email,
                   vba.Citizen_Status,
                   vba.Update_Count,
                   vba.Created_On,
                   vba.Updated_On,
                   vba.Updated_By,
                   GETDATE() AS Archived_On
            FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Vi_Interface_Employee vba
                JOIN #ViInterfaceEmployee fe
                    ON vba.Interface_Employee_Id = fe.Interface_Employee_Id;
            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Vi_Interface_Employee OFF;

            ---Vi_Interface_Timecard
            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Vi_Interface_Timecard ON;
            INSERT INTO Capspay_Data_Archive.CapsPay.Vi_Interface_Timecard
            (
                Interface_Timecard_Id,
                Interface_Batch_Id,
                Work_Address_1,
                Work_City,
                Work_State,
                Work_Zip,
                Work_Country,
                Work_Start_Date,
                Work_End_Date,
                Week_Start_Date,
                Ssn,
                Work_Department,
                Work_Division,
                Project_Gl,
                Job_Gl,
                Client_Prod_Job_Num,
                Union_Code,
                Earnings_Code,
                Performance_Type,
                Contract_Name,
                Contract_Id,
                Worker_Comp_Type,
                Paid_Rate,
                Scale_Rate,
                Cost_Code,
                Pay_Period,
                Work_Units,
                Time_In,
                Meal1_Out,
                Meal1_In,
                Meal2_Out,
                Meal2_In,
                Time_Out,
                Num_100_Hrs,
                Num_150_Hrs,
                Num_200_Hrs,
                Num_Oth_Hrs,
                Oth_Multiplier,
                Per_Diem_Amount,
                Misc_Amount,
                Status,
                Msg,
                Is_Deleted,
                Update_Count,
                Created_On,
                Updated_On,
                Updated_By,
                Is_Deduction,
                Timecard_Header_Id,
                Alternate_Employee_ID,
                Project_Location_Id,
                Location_Id,
                Work_Status,
                Estimated_Gross,
                Last_Name,
                First_Name,
                Guarantee_Hours,
                Guarantee_Days,
                Rate_Units,
                Bump,
                Tk2_Val,
                Tk3_Val,
                Tk4_Val,
                Tk5_Val,
                Tk6_Val,
                Tk7_Val,
                Tk8_Val,
                Tk9_Val,
                Tk10_Val,
                Is_Reimbursement,
                Is_Expense,
                Schedule_Occupation_Id,
                Parent_Id,
                Client_Employee_Alternate_Id,
                Timecard_Type_Id,
                EO_Tax_Withholding,
                EO_Tax_Type_Id,
                Archived_On
            )
            SELECT DISTINCT
                   vba.Interface_Timecard_Id,
                   vba.Interface_Batch_Id,
                   vba.Work_Address_1,
                   vba.Work_City,
                   vba.Work_State,
                   vba.Work_Zip,
                   vba.Work_Country,
                   vba.Work_Start_Date,
                   vba.Work_End_Date,
                   vba.Week_Start_Date,
                   vba.Ssn,
                   vba.Work_Department,
                   vba.Work_Division,
                   vba.Project_Gl,
                   vba.Job_Gl,
                   vba.Client_Prod_Job_Num,
                   vba.Union_Code,
                   vba.Earnings_Code,
                   vba.Performance_Type,
                   vba.Contract_Name,
                   vba.Contract_Id,
                   vba.Worker_Comp_Type,
                   vba.Paid_Rate,
                   vba.Scale_Rate,
                   vba.Cost_Code,
                   vba.Pay_Period,
                   vba.Work_Units,
                   vba.Time_In,
                   vba.Meal1_Out,
                   vba.Meal1_In,
                   vba.Meal2_Out,
                   vba.Meal2_In,
                   vba.Time_Out,
                   vba.Num_100_Hrs,
                   vba.Num_150_Hrs,
                   vba.Num_200_Hrs,
                   vba.Num_Oth_Hrs,
                   vba.Oth_Multiplier,
                   vba.Per_Diem_Amount,
                   vba.Misc_Amount,
                   vba.Status,
                   vba.Msg,
                   vba.Is_Deleted,
                   vba.Update_Count,
                   vba.Created_On,
                   vba.Updated_On,
                   vba.Updated_By,
                   vba.Is_Deduction,
                   vba.Timecard_Header_Id,
                   vba.Alternate_Employee_ID,
                   vba.Project_Location_Id,
                   vba.Location_Id,
                   vba.Work_Status,
                   vba.Estimated_Gross,
                   vba.Last_Name,
                   vba.First_Name,
                   vba.Guarantee_Hours,
                   vba.Guarantee_Days,
                   vba.Rate_Units,
                   vba.Bump,
                   vba.Tk2_Val,
                   vba.Tk3_Val,
                   vba.Tk4_Val,
                   vba.Tk5_Val,
                   vba.Tk6_Val,
                   vba.Tk7_Val,
                   vba.Tk8_Val,
                   vba.Tk9_Val,
                   vba.Tk10_Val,
                   vba.Is_Reimbursement,
                   vba.Is_Expense,
                   vba.Schedule_Occupation_Id,
                   vba.Parent_Id,
                   vba.Client_Employee_Alternate_Id,
                   vba.Timecard_Type_Id,
                   vba.EO_Tax_Withholding,
                   vba.EO_Tax_Type_Id,
                   GETDATE() AS Archived_On
            FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Vi_Interface_Timecard vba
                JOIN #ViInterfaceTimecard #ViInterfaceTimecard
                    ON #ViInterfaceTimecard.Interface_Timecard_Id = vba.Interface_Timecard_Id
                    WHERE vba.Timecard_Header_Id IN ( SELECT Timecard_Header_Id FROM #Tc_Timecard_Header)
            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Vi_Interface_Timecard OFF;

            ---Vi_Interface_Timecard_Deduction
            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Vi_Interface_Timecard_Deduction ON;
            INSERT INTO Capspay_Data_Archive.CapsPay.Vi_Interface_Timecard_Deduction
            (
                Interface_Timecard_Id,
                Interface_Batch_Id,
                Work_Address_1,
                Work_City,
                Work_State,
                Work_Zip,
                Work_Country,
                Work_Start_Date,
                Work_End_Date,
                Week_Start_Date,
                Ssn,
                Work_Department,
                Work_Division,
                Project_Gl,
                Job_Gl,
                Client_Prod_Job_Num,
                Union_Code,
                Earnings_Code,
                Performance_Type,
                Contract_Name,
                Contract_Id,
                Worker_Comp_Type,
                Paid_Rate,
                Scale_Rate,
                Cost_Code,
                Pay_Period,
                Work_Units,
                Time_In,
                Meal1_Out,
                Meal1_In,
                Meal2_Out,
                Meal2_In,
                Time_Out,
                Num_100_Hrs,
                Num_150_Hrs,
                Num_200_Hrs,
                Num_Oth_Hrs,
                Oth_Multiplier,
                Per_Diem_Amount,
                Misc_Amount,
                Status,
                Msg,
                Is_Deleted,
                Update_Count,
                Created_On,
                Updated_On,
                Updated_By,
                Is_Deduction,
                Timecard_Header_Id,
                Alternate_Employee_ID,
                Project_Location_Id,
                Location_Id,
                Work_Status,
                Estimated_Gross,
                Last_Name,
                First_Name,
                Guarantee_Hours,
                Guarantee_Days,
                Rate_Units,
                Bump,
                Tk2_Val,
                Tk3_Val,
                Tk4_Val,
                Tk5_Val,
                Tk6_Val,
                Tk7_Val,
                Tk8_Val,
                Tk9_Val,
                Tk10_Val,
                Is_Reimbursement,
                Is_Expense,
                Schedule_Occupation_Id,
                Parent_Id,
                Client_Employee_Alternate_Id,
                Archived_On
            )
            SELECT DISTINCT
                   vitd.Interface_Timecard_Id,
                   vitd.Interface_Batch_Id,
                   vitd.Work_Address_1,
                   vitd.Work_City,
                   vitd.Work_State,
                   vitd.Work_Zip,
                   vitd.Work_Country,
                   vitd.Work_Start_Date,
                   vitd.Work_End_Date,
                   vitd.Week_Start_Date,
                   vitd.Ssn,
                   vitd.Work_Department,
                   vitd.Work_Division,
                   vitd.Project_Gl,
                   vitd.Job_Gl,
                   vitd.Client_Prod_Job_Num,
                   vitd.Union_Code,
                   vitd.Earnings_Code,
                   vitd.Performance_Type,
                   vitd.Contract_Name,
                   vitd.Contract_Id,
                   vitd.Worker_Comp_Type,
                   vitd.Paid_Rate,
                   vitd.Scale_Rate,
                   vitd.Cost_Code,
                   vitd.Pay_Period,
                   vitd.Work_Units,
                   vitd.Time_In,
                   vitd.Meal1_Out,
                   vitd.Meal1_In,
                   vitd.Meal2_Out,
                   vitd.Meal2_In,
                   vitd.Time_Out,
                   vitd.Num_100_Hrs,
                   vitd.Num_150_Hrs,
                   vitd.Num_200_Hrs,
                   vitd.Num_Oth_Hrs,
                   vitd.Oth_Multiplier,
                   vitd.Per_Diem_Amount,
                   vitd.Misc_Amount,
                   vitd.Status,
                   vitd.Msg,
                   vitd.Is_Deleted,
                   vitd.Update_Count,
                   vitd.Created_On,
                   vitd.Updated_On,
                   vitd.Updated_By,
                   vitd.Is_Deduction,
                   vitd.Timecard_Header_Id,
                   vitd.Alternate_Employee_ID,
                   vitd.Project_Location_Id,
                   vitd.Location_Id,
                   vitd.Work_Status,
                   vitd.Estimated_Gross,
                   vitd.Last_Name,
                   vitd.First_Name,
                   vitd.Guarantee_Hours,
                   vitd.Guarantee_Days,
                   vitd.Rate_Units,
                   vitd.Bump,
                   vitd.Tk2_Val,
                   vitd.Tk3_Val,
                   vitd.Tk4_Val,
                   vitd.Tk5_Val,
                   vitd.Tk6_Val,
                   vitd.Tk7_Val,
                   vitd.Tk8_Val,
                   vitd.Tk9_Val,
                   vitd.Tk10_Val,
                   vitd.Is_Reimbursement,
                   vitd.Is_Expense,
                   vitd.Schedule_Occupation_Id,
                   vitd.Parent_Id,
                   vitd.Client_Employee_Alternate_Id,
                   GETDATE() AS Archived_On
            FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Vi_Interface_Timecard_Deduction vitd
                JOIN #ViInterfaceTimecardDeduction ded
                    ON ded.Interface_Timecard_Id = vitd.Interface_Timecard_Id;
            SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Vi_Interface_Timecard_Deduction OFF;
            */
            ----------------------inserting ends----------------------------------------------------
            -----Eo_Eor_Employee_Minor_Trust_Fund_Credit
            --     SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Eo_Eor_Employee_Minor_Trust_Fund_Credit ON;
            --     INSERT INTO Capspay_Data_Archive.CapsPay.Eo_Eor_Employee_Minor_Trust_Fund_Credit	

            --     SET IDENTITY_INSERT Capspay_Data_Archive.CapsPay.Eo_Eor_Employee_Minor_Trust_Fund_Credit OFF;

            ----------DELETE DATAFROM MAIN TABLE STARTS---------
            DELETE FROM
            tcha
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Header_Adjustment tcha
                JOIN
                    #TcTimecardHeaderAdjustment                                         tch
                        ON tch.Timecard_Header_Adjustment_Id = tcha.Timecard_Header_Adjustment_Id;
            DELETE FROM
            tk
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Header_Tk tk
                JOIN
                    #TcTimecardHeaderTk                                         tch
                        ON tch.Timecard_Header_Tk_Id = tk.Timecard_Header_Tk_Id;
            DELETE FROM
            tax_override
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Tax_Override tax_override
                JOIN
                    #TcTaxOverride                                        tch
                        ON tch.Tc_Tax_Override_Id = tax_override.Tc_Tax_Override_Id;
            DELETE FROM
            tco
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Other_Pay tco
                JOIN
                    #TimecardOtherPay                                  tch
                        ON tch.Timecard_Other_Pay_Id = tco.Timecard_Other_Pay_Id;
            DELETE FROM
            msgs
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Msgs msgs
                JOIN
                    #TcTimecardMsgs                                        msg
                        ON msgs.Message_Id = msg.Message_Id;
            /*UPDATE
                    tcg
            SET
                    tcg.Tc_Timecard_Day_Hnw_Payout_Id = NULL
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Gross tcg
                JOIN
                    #Tc_Timecard_Gross                                      g
                        ON g.Timecard_Gross_Id = tcg.Timecard_Gross_Id;*/
            DELETE FROM
            tcg
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Gross tcg
                JOIN
                    #Tc_Timecard_Gross                                      g
                        ON g.Timecard_Gross_Id = tcg.Timecard_Gross_Id;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Expense_Alloc maintable
                JOIN
                    #TcExpenseAlloc                                                 tce
                        ON maintable.Timecard_Expense_Alloc_Id = tce.Timecard_Expense_Alloc_Id;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Expense maintable
                JOIN
                    #TcExpense                                       tce
                        ON maintable.Timecard_Expense_Id = tce.Timecard_Expense_Id;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Fringe maintable
                JOIN
                    #Tc_Fringe                                      fring
                        ON fring.Tc_Fringe_Id = maintable.Tc_Fringe_Id;
            --UPDATE
            --        maintable
            --SET
            --        maintable.Timecard_Header_Void_Id = NULL
            --FROM
            --        Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Eor_Tax maintable
            --    JOIN
            --        #Ps_Eor_Tax                                      #Ps_Eor_Tax
            --            ON #Ps_Eor_Tax.Ps_Eor_Tax_Id = maintable.Ps_Eor_Tax_Id;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Eor_Tax maintable
                JOIN
                    #Ps_Eor_Tax                                      #Ps_Eor_Tax
                        ON #Ps_Eor_Tax.Ps_Eor_Tax_Id = maintable.Ps_Eor_Tax_Id;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Day maintable
                JOIN
                    #TimecardOtherPay                                     op
                        ON op.Timecard_Day_Id = maintable.Timecard_Day_Id
            WHERE
                    NOT EXISTS
                (
                    SELECT
                        1
                    FROM
                        CapsPay.Tc_Timecard_Gross tcg
                    WHERE
                        tcg.Tc_Timecard_Day_Hnw_Payout_Id = maintable.Timecard_Day_Id
                );
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Day maintable
                JOIN
                    #Tc_Timecard_Gross                                    tcg
                        ON tcg.Timecard_Day_Id = maintable.Timecard_Day_Id
            WHERE
                    NOT EXISTS
                (
                    SELECT
                        1
                    FROM
                        CapsPay.Tc_Timecard_Gross tcg
                    WHERE
                        tcg.Tc_Timecard_Day_Hnw_Payout_Id = maintable.Timecard_Day_Id
                );
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Day maintable
                JOIN
                    #Tc_Fringe                                            tcd
                        ON tcd.Timecard_Day_Id = maintable.Timecard_Day_Id
            WHERE
                    NOT EXISTS
                (
                    SELECT
                        1
                    FROM
                        CapsPay.Tc_Timecard_Gross tcg
                    WHERE
                        tcg.Tc_Timecard_Day_Hnw_Payout_Id = maintable.Timecard_Day_Id
                );
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Day maintable
                JOIN
                    #Tc_Timecard_day                                      tcd
                        ON tcd.Timecard_Day_Id = maintable.Timecard_Day_Id
            WHERE
                    NOT EXISTS
                (
                    SELECT
                        1
                    FROM
                        CapsPay.Tc_Timecard_Gross tcg
                    WHERE
                        tcg.Tc_Timecard_Day_Hnw_Payout_Id = maintable.Timecard_Day_Id
                );
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Billing_Workers_Comp maintable
                JOIN
                    #TcTimecard_BillingWorkers_Comp                                        comp
                        ON maintable.Timecard_Billing_Workers_Comp_Id = comp.Timecard_Billing_Workers_Comp_Id;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Billing_Deduction maintable
                JOIN
                    #TcTimecardBillingDeduction                                         bd
                        ON maintable.Timecard_Billing_Deduction_Id = bd.Timecard_Billing_Deduction_Id;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Eo_Eor_Employee_Minor_Trust_Fund_Credit maintable
                JOIN
                    #EoEorEmployeeMinorTrustFundCredit                                            tfc
                        ON tfc.Eor_Employee_Minor_Trust_Fund_Credit_Id = maintable.Eor_Employee_Minor_Trust_Fund_Credit_Id;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Deduction_Alloc maintable
                JOIN
                    #TcTimecardDeductionAlloc                                         alloc
                        ON alloc.Timecard_Deduction_Alloc_Id = maintable.Timecard_Deduction_Alloc_Id;
            --UPDATE
            --        maintable
            --SET
            --        maintable.Invoice_Group_Id = NULL
            --FROM
            --        Caps_Pay_Payroll_Dev_Redesign.CapsPay.Eo_Eor_Employee_Garnishment_Credit maintable
            --    JOIN
            --        #invoicegroups                                                           ing
            --            ON ing.Invoice_Group_Id = maintable.Invoice_Group_Id;
            --UPDATE
            --        maintable
            --SET
            --        maintable.Timecard_Deduction_Id = NULL
            --FROM
            --        Caps_Pay_Payroll_Dev_Redesign.CapsPay.Eo_Eor_Employee_Garnishment_Credit maintable
            --    JOIN
            --        #TcTimecardDeduction                                                     tcd
            --            ON maintable.Timecard_Deduction_Id = tcd.Timecard_Deduction_Id;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Deduction maintable
                JOIN
                    #EoEorEmployeeMinorTrustFundCredit                          t
                        ON t.Timecard_Deduction_Id = maintable.Timecard_Deduction_Id;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Deduction maintable
                JOIN
                    #TcTimecardDeductionAlloc                                   alloc
                        ON alloc.Timecard_Deduction_Id = maintable.Timecard_Deduction_Id;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Deduction maintable
                JOIN
                    #TcTimecardDeduction                                        tcd
                        ON maintable.Timecard_Deduction_Id = tcd.Timecard_Deduction_Id;
            --------------------------------
            --UPDATE
            --        maintable
            --SET
            --        maintable.Eor_Employee_Deduction_Id = NULL
            --FROM
            --        Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Deduction maintable
            --    JOIN
            --        #EoEorEmployeeDeduction                                     ded
            --            ON ded.Eor_Employee_Deduction_Id = maintable.Eor_Employee_Deduction_Id;
            --UPDATE
            --        maintable
            --SET
            --        maintable.Batch_Deduction_Id = NULL
            --FROM
            --        Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Deduction maintable
            --    JOIN
            --        #batchdeductions                                            ded
            --            ON ded.Batch_Deduction_Id = maintable.Batch_Deduction_Id;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Billing_Fee maintable
                JOIN
                    #Tc_Timecard_Header                                           tch
                        ON tch.Timecard_Header_Id = maintable.Timecard_Header_Id;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Billing_Tax maintable
                JOIN
                    #Tc_Timecard_Header                                           tch
                        ON tch.Timecard_Header_Id = maintable.Timecard_Header_Id;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Vi_Interface_Timecard_Deduction maintable
                JOIN
                    #ViInterfaceTimecardDeduction                                         ded
                        ON maintable.Interface_Timecard_Id = ded.Interface_Timecard_Id;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Stop_Payment_Detail maintable
                JOIN
                    #psstoppaymentdetails                                        pss
                        ON pss.Stop_Payment_Detail_Id = maintable.Stop_Payment_Detail_Id;
            DELETE
                    pay
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Stop_Payment_Detail pay
                JOIN
                    #pspayment                                                   ps
                        ON ps.Ps_Payment_Id = pay.Ps_Payment_Id;
            --UPDATE
            --        maintable
            --SET
            --        maintable.Ps_Payment_Void_From_Id = NULL
            --FROM
            --        Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Payment   maintable
            --    LEFT JOIN
            --        Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Pay_Sheet ps
            --            ON ps.Pay_Sheet_Id = maintable.Pay_Sheet_Id
            --    JOIN
            --        #invoicegroups                                     ig
            --            ON ig.Invoice_Group_Id = ps.Invoice_Group_Id;
            --UPDATE
            --        maintable
            --SET
            --        maintable.Ps_Payment_Void_From_Id = NULL
            --FROM
            --        Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Payment maintable
            --    JOIN
            --        #paysheet                                        ps
            --            ON ps.Pay_Sheet_Id = maintable.Pay_Sheet_Id;
            --UPDATE
            --        maintable
            --SET
            --        maintable.Ps_Payment_Void_From_Id = NULL
            --FROM
            --        Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Payment maintable
            --    JOIN
            --        #pspayment                                       ps
            --            ON ps.Ps_Payment_Id = maintable.Ps_Payment_Void_From_Id;
            --UPDATE
            --        pay
            --SET
            --        pay.Ps_Payment_Reissue_From_Id = NULL
            --FROM
            --        Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Payment pay
            --    JOIN
            --        #pspayment                                       ps
            --            ON ps.Ps_Payment_Id = pay.Ps_Payment_Reissue_From_Id;
            DELETE
                    pay
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Payment pay
                JOIN
                    #pspayment                                       ps
                        ON ps.Ps_Payment_Id = pay.Ps_Payment_Id;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Payment maintable
                JOIN
                    #paysheet                                        ps
                        ON ps.Pay_Sheet_Id = maintable.Pay_Sheet_Id;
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
            --UPDATE
            --        maintable
            --SET
            --        maintable.Timecard_Header_Void_Id = NULL
            --FROM
            --        Caps_Pay_Payroll_Dev_Redesign.[CapsPay].[Ps_Payment] maintable
            --    JOIN
            --        #Tc_Timecard_Header                                  tch
            --            ON tch.Timecard_Header_Id = maintable.Timecard_Header_Void_Id;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Payment maintable
                JOIN
                    #pspayment                                       ps
                        ON ps.Payment_Status_Id = maintable.Payment_Status_Id;
            DELETE
                    pay
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Payment_Status pay
                JOIN
                    #pspayment                                              ps
                        ON ps.Payment_Status_Id = pay.Payment_Status_Id;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Vi_Interface_Timecard maintable
                JOIN
                    #ViInterfaceTimecard                                        ift
                        ON maintable.Interface_Timecard_Id = ift.Interface_Timecard_Id;
            DELETE FROM
            s
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Vi_Interface_Timecard s
                JOIN
                    #ViInterfaceBatch                                           vb
                        ON vb.Interface_Batch_Id = s.Interface_Batch_Id;
            DELETE FROM
            s
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Vi_Interface_Timecard s
                JOIN
                    #Tc_Timecard_Header                                         tch
                        ON tch.Timecard_Header_Id = s.Timecard_Header_Id;
            --UPDATE
            --        maintable
            --SET
            --        maintable.Timecard_Header_Adjusted_From_Id = NULL
            --FROM
            --        Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Header maintable
            --    JOIN
            --        #Tc_Timecard_Header                                      tch
            --            ON tch.Timecard_Header_Id = maintable.Timecard_Header_Adjusted_From_Id;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Header maintable
                JOIN
                    #TimecardOtherPay                                        op
                        ON op.Timecard_Header_Id = maintable.Timecard_Header_Id
            WHERE
                    NOT EXISTS
                (
                    SELECT
                        1
                    FROM
                        CapsPay.Tc_Timecard_Header tchorig
                    WHERE
                        maintable.Timecard_Header_Id = tchorig.Timecard_Header_Adjusted_From_Id
                );
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Header maintable
                JOIN
                    #TcTimecardMsgs                                          msg
                        ON msg.Timecard_Header_Id = maintable.Timecard_Header_Id
            WHERE
                    NOT EXISTS
                (
                    SELECT
                        1
                    FROM
                        CapsPay.Tc_Timecard_Header tchorig
                    WHERE
                        maintable.Timecard_Header_Id = tchorig.Timecard_Header_Adjusted_From_Id
                );
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Header maintable
                JOIN
                    #Tc_Timecard_Gross                                       tcg
                        ON tcg.Timecard_Header_Id = maintable.Timecard_Header_Id
            WHERE
                    NOT EXISTS
                (
                    SELECT
                        1
                    FROM
                        CapsPay.Tc_Timecard_Header tchorig
                    WHERE
                        maintable.Timecard_Header_Id = tchorig.Timecard_Header_Adjusted_From_Id
                );
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Header maintable
                JOIN
                    #Tc_Fringe                                               t
                        ON t.Timecard_Header_Id = maintable.Timecard_Header_Id
            WHERE
                    NOT EXISTS
                (
                    SELECT
                        1
                    FROM
                        CapsPay.Tc_Timecard_Header tchorig
                    WHERE
                        maintable.Timecard_Header_Id = tchorig.Timecard_Header_Adjusted_From_Id
                );
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Header maintable
                JOIN
                    #TcTimecardHeaderTk                                      adj
                        ON maintable.Timecard_Header_Id = adj.Timecard_Header_Id
            WHERE
                    NOT EXISTS
                (
                    SELECT
                        1
                    FROM
                        CapsPay.Tc_Timecard_Header tchorig
                    WHERE
                        maintable.Timecard_Header_Id = tchorig.Timecard_Header_Adjusted_From_Id
                );
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Header maintable
                JOIN
                    #TcTaxOverride                                           tch
                        ON maintable.Timecard_Header_Id = tch.Timecard_Header_Id
            WHERE
                    NOT EXISTS
                (
                    SELECT
                        1
                    FROM
                        CapsPay.Tc_Timecard_Header tchorig
                    WHERE
                        maintable.Timecard_Header_Id = tchorig.Timecard_Header_Adjusted_From_Id
                );
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Header maintable
                JOIN
                    #TcTimecardHeaderAdjustment                              adj
                        ON maintable.Timecard_Header_Id = adj.Timecard_Header_Id
            WHERE
                    NOT EXISTS
                (
                    SELECT
                        1
                    FROM
                        CapsPay.Tc_Timecard_Header tchorig
                    WHERE
                        maintable.Timecard_Header_Id = tchorig.Timecard_Header_Adjusted_From_Id
                );
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Header maintable
                JOIN
                    #Ps_Eor_Tax                                              s
                        ON maintable.Timecard_Header_Id = s.Timecard_Header_Id;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Header maintable
                JOIN
                    #TcTimecard_BillingWorkers_Comp                          s
                        ON maintable.Timecard_Header_Id = s.Timecard_Header_Id;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Header maintable
                JOIN
                    #TcTimecardBillingDeduction                              s
                        ON maintable.Timecard_Header_Id = s.Timecard_Header_Id
            WHERE
                    NOT EXISTS
                (
                    SELECT
                        1
                    FROM
                        CapsPay.Tc_Timecard_Header tchorig
                    WHERE
                        maintable.Timecard_Header_Id = tchorig.Timecard_Header_Adjusted_From_Id
                );
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Header maintable
                JOIN
                    #paysheet                                                ps
                        ON ps.Pay_Sheet_Id = maintable.Pay_Sheet_Id
            WHERE
                    NOT EXISTS
                (
                    SELECT
                        1
                    FROM
                        CapsPay.Tc_Timecard_Header tchorig
                    WHERE
                        maintable.Timecard_Header_Id = tchorig.Timecard_Header_Adjusted_From_Id
                );


            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Header maintable
                JOIN
                    #batch                                                   pb
                        ON pb.Batch_Id = maintable.Batch_Id
            WHERE
                    NOT EXISTS
                (
                    SELECT
                        1
                    FROM
                        CapsPay.Tc_Timecard_Header tchorig
                    WHERE
                        maintable.Timecard_Header_Id = tchorig.Timecard_Header_Adjusted_From_Id
                );
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Vi_Interface_Audit maintable
                JOIN
                    #ViInterfaceAudit                                        aud
                        ON maintable.Interface_Audit_Id = aud.Interface_Audit_Id;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Header maintable
                JOIN
                    #Tc_Timecard_Header                                      tch
                        ON maintable.Timecard_Header_Id = tch.Timecard_Header_Id
            WHERE
                    NOT EXISTS
                (
                    SELECT
                        1
                    FROM
                        CapsPay.Tc_Timecard_Header tchorig
                    WHERE
                        maintable.Timecard_Header_Id = tchorig.Timecard_Header_Adjusted_From_Id
                );
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Vi_Interface_Employee maintable
                JOIN
                    #ViInterfaceEmployee                                        fe
                        ON maintable.Interface_Employee_Id = fe.Interface_Employee_Id;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Vi_Interface_Timecard_Deduction maintable
                JOIN
                    #ViInterfaceTimecardDeduction                                         iftd
                        ON maintable.Interface_Timecard_Id = iftd.Interface_Timecard_Id;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Vi_Interface_Batch maintable
                JOIN
                    #ViInterfaceBatch                                        tmp_vba
                        ON tmp_vba.Interface_Batch_Id = maintable.Interface_Batch_Id;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Aa_Bank_Check_Num_Audit maintable
                JOIN
                    #invoicegroups                                                inv
                        ON inv.Invoice_Group_Id = maintable.Invoice_Group_Id;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pa_Batch_Billing maintable
                JOIN
                    #batchbilling                                          b
                        ON b.Batch_Billing_Id = maintable.Batch_Billing_Id;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pa_Batch_Am_Tran maintable
                JOIN
                    #batchamtran                                           trann
                        ON trann.Batch_Am_Tran_Id = maintable.Batch_Am_Tran_Id;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pa_Batch_Fee maintable
                JOIN
                    #batchfee                                          fee
                        ON fee.Batch_Fee_Id = maintable.Batch_Fee_Id;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pa_Batch_Defaults maintable
                JOIN
                    #batchdefaults                                          defaults
                        ON defaults.Batch_Defaults_Id = maintable.Batch_Defaults_Id;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pa_Batch_Expense_Costcode_Mapping maintable
                JOIN
                    #batchexpensecostcodemapping                                            cm
                        ON cm.Batch_Expense_Costcode_Mapping_Id = maintable.Batch_Expense_Costcode_Mapping_Id;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pa_Batch_Gross_Costcode_Mapping maintable
                JOIN
                    #batchgrosscostcodemapping                                            gcm
                        ON gcm.Batch_Gross_Costcode_Mapping_Id = maintable.Batch_Gross_Costcode_Mapping_Id;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pa_Batch_Other_Pay_Costcode_Mapping maintable
                JOIN
                    #batchothercostcodemapping                                                boccm
                        ON boccm.Batch_Other_Pay_Costcode_Mapping_Id = maintable.Batch_Other_Pay_Costcode_Mapping_Id;
            DELETE FROM
            ded
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pa_Batch_Deduction ded
                JOIN
                    #batchdeductions
                        ON #batchdeductions.Batch_Deduction_Id = ded.Batch_Deduction_Id;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pa_Batch maintable
                JOIN
                    #TcTimecardMsgs                                msg
                        ON maintable.Batch_Id = msg.Batch_Id;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pa_Batch maintable
                JOIN
                    #batch                                         #batch
                        ON #batch.Batch_Id = maintable.Batch_Id
            WHERE
                    NOT EXISTS
                (
                    SELECT
                        1
                    FROM
                        CapsPay.Tc_Timecard_Header tch
                    WHERE
                        maintable.Batch_Id = tch.Batch_Id
                );
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Deduction maintable
                JOIN
                    #psdeduction                                       #psdeduction
                        ON #psdeduction.Ps_Deduction_Id = maintable.Ps_Deduction_Id;
            --UPDATE
            --        ps_reprint
            --SET
            --        ps_reprint.Pay_Sheet_Reprint_Id = NULL
            --FROM
            --        Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Pay_Sheet ps_reprint
            --    JOIN
            --        #paysheet                                          ps
            --            ON ps_reprint.Pay_Sheet_Reprint_Id = ps.Pay_Sheet_Id;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Pay_Sheet maintable
                JOIN
                    #paysheet                                          ps
                        ON ps.Pay_Sheet_Id = maintable.Pay_Sheet_Id
            WHERE
                    NOT EXISTS
                (
                    SELECT
                        1
                    FROM
                        CapsPay.Tc_Timecard_Header tch
                    WHERE
                        maintable.Pay_Sheet_Id = tch.Pay_Sheet_Id
                );
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Pay_Sheet maintable
                JOIN
                    #invoicegroups                                     ig
                        ON ig.Invoice_Group_Id = maintable.Invoice_Group_Id
            WHERE
                    NOT EXISTS
                (
                    SELECT
                        1
                    FROM
                        CapsPay.Ps_Pay_Sheet ps
                    WHERE
                        ps.Invoice_Group_Id = maintable.Invoice_Group_Id
                );
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pr_Invoice_Messages maintable
                JOIN
                    #PrInvoiceMessages                                        msg
                        ON msg.Invoice_Messages_Id = maintable.Invoice_Messages_Id;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pr_Invoice_Messages maintable
                JOIN
                    #invoicegroups                                            ing
                        ON ing.Invoice_Group_Id = maintable.Invoice_Group_Id;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pr_Invoice_Messages maintable
                JOIN
                    #invoice                                                  inv
                        ON inv.Invoice_Id = maintable.Invoice_Id;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pr_Invoice_Messages maintable
                JOIN
                    #invoicesheet                                             s
                        ON s.Invoice_Sheet_Id = maintable.Invoice_Sheet_Id;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pr_Invoice_Sheet maintable
                JOIN
                    #invoicesheet                                          #invoicesheet
                        ON #invoicesheet.Invoice_Sheet_Id = maintable.Invoice_Sheet_Id;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pr_Invoice maintable
                JOIN
                    #invoice                                         #invoice
                        ON #invoice.Invoice_Id = maintable.Invoice_Id
            WHERE
                    NOT EXISTS
                (
                    SELECT
                        1
                    FROM
                        CapsPay.Pa_Batch pb
                    WHERE
                        maintable.Invoice_Id = pb.Invoice_Id
                );
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Eo_Eor_Employee_Deduction maintable
                JOIN
                    #EoEorEmployeeDeduction                                         ded
                        ON ded.Eor_Employee_Deduction_Id = maintable.Eor_Employee_Deduction_Id;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Gtn_Messages maintable
                JOIN
                    #PsGtnMessages                                        msg
                        ON msg.Gtn_Messages_Id = maintable.Gtn_Messages_Id;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Gtn_Messages maintable
                JOIN
                    #paysheet
                        ON #paysheet.Pay_Sheet_Id = maintable.Pay_Sheet_Id;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Gtn_Messages maintable
                JOIN
                    #invoicegroups                                        ig
                        ON ig.Invoice_Group_Id = maintable.Invoice_Group_Id;
            DELETE FROM
            rpa
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Rp_Print_Audit rpa
                JOIN
                    #invoicegroups                                       ig
                        ON ig.Invoice_Group_Id = rpa.Invoice_Group_Id;
            DELETE FROM
            rpa
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Rp_Submit_Report_Audit rpa
                JOIN
                    #invoicegroups                                               ig
                        ON ig.Invoice_Group_Id = rpa.Invoice_Group_Id;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pr_Invoice_Group maintable
                JOIN
                    #EoEorEmployeeMinorTrustFundCredit                     t
                        ON maintable.Invoice_Group_Id = t.Invoice_Group_Id;
            DELETE FROM
            maintable
            FROM
                    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pr_Invoice_Group maintable
                JOIN
                    #invoicegroups                                         #invoicegroups
                        ON #invoicegroups.Invoice_Group_Id = maintable.Invoice_Group_Id
            WHERE
                    NOT EXISTS
                (
                    SELECT
                        1
                    FROM
                        CapsPay.Pr_Invoice inv
                    WHERE
                        maintable.Invoice_Group_Id = inv.Invoice_Group_Id
                );

        --COMMIT TRANSACTION BULK_INSERT_DATA;
        END TRY
        BEGIN CATCH
            --ROLLBACK TRANSACTION BULK_INSERT_DATA;
            THROW;
        END CATCH;
    END;
END;
