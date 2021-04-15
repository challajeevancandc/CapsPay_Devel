SET ANSI_NULLS ON;

GO

SET QUOTED_IDENTIFIER ON;

GO

-- =============================================
-- Author:		Patil
-- Create date: <4/27/2016
-- Description:	Insert PS_PAY_SHEET AND PR_INVOICE_SHEET
-- =============================================
CREATE PROCEDURE [CapsPay].[usp_gtn_insert_pay_sheet]
    -- Add the parameters for the stored procedure here
    @P_Invoice_Group_Id BIGINT,
    @P_Pay_Date         DATE,
    @P_User_Id          INT
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

        IF EXISTS
            (
                SELECT
                        1
                FROM
                        CapsPay.Pa_Batch                      pb
                    INNER JOIN
                        CapsPay.Tc_Timecard_Header            tch
                            ON tch.Batch_Id = pb.Batch_Id
                               AND tch.Is_Deleted = 0
                    INNER JOIN
                        CapsPay.Cl_Project                    proj
                            ON proj.Project_Id = pb.Project_Id
                               AND proj.Is_Deleted = 0
                    INNER JOIN
                        CapsPay.Eo_Eor_Employee               emp
                            ON emp.Eor_Employee_Id = tch.Eor_Employee_Id
                               AND emp.Is_Deleted = 0
                    INNER JOIN
                        CapsPay.Eo_Eor_Employee_Master        empm
                            ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
                               AND empm.Is_Deleted = 0
                    LEFT JOIN
                        CapsPay.Tc_Timecard_Header_Adjustment tcha
                            ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                               AND tcha.Is_Deleted = 0
                    JOIN
                        CapsPay.Pr_Invoice                    inv
                            ON inv.Invoice_Id = pb.Invoice_Id
                               AND inv.Is_Deleted = 0
                WHERE
                        inv.Invoice_Group_Id = @P_Invoice_Group_Id
                        AND pb.Is_Deleted = 0
                        AND ISNULL(tcha.Is_Negative_Adjustment, 0) = 0
                --AND ISNULL(pb.Batch_Type,'') IN ('Adjustment','Reissue-Checks')
                GROUP BY
                        empm.SSN,
                        empm.First_Name,
                        empm.Last_Name,
                        emp.Eor_Employee_Id
                HAVING
                        COUNT(DISTINCT
                                 COALESCE(
                                             IIF(ISNULL(tch.Pay_Freq, '') = '' OR tch.Pay_Freq = '0.00', NULL, tch.Pay_Freq),
                                             IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency), emp.Pay_Frequency
                                         )
                             ) > 1
            )
            BEGIN
                RETURN;
            END;


        DECLARE @tmp_employee_pf TABLE
            (
                Eor_Employee_Id BIGINT      PRIMARY KEY,
                Pay_Frequency   VARCHAR(20) NULL
            );

        INSERT INTO @tmp_employee_pf
            (
                Eor_Employee_Id,
                Pay_Frequency
            )
                    SELECT  DISTINCT
                            emp.Eor_Employee_Id,
                            COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '' OR tch.Pay_Freq = '0.00', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency), emp.Pay_Frequency
                                    ) AS Pay_Frequency
                    FROM
                            CapsPay.Pr_Invoice_Group              ig
                        JOIN
                            CapsPay.Pr_Invoice                    inv
                                ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
                                   AND inv.Is_Deleted = 0
                        JOIN
                            CapsPay.Pa_Batch                      pb
                                ON pb.Invoice_Id = inv.Invoice_Id
                                   AND pb.Is_Deleted = 0
                        JOIN
                            CapsPay.Cl_Project                    proj
                                ON proj.Project_Id = pb.Project_Id
                                   AND pb.Is_Deleted = 0
                        JOIN
                            CapsPay.Tc_Timecard_Header            tch
                                ON tch.Batch_Id = pb.Batch_Id
                                   AND tch.Is_Deleted = 0
                        JOIN
                            CapsPay.Eo_Eor_Employee               emp
                                ON emp.Eor_Employee_Id = tch.Eor_Employee_Id
                                   AND emp.Is_Deleted = 0
                        LEFT JOIN
                            CapsPay.Tc_Timecard_Header_Adjustment tcha
                                ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                                   AND tcha.Is_Deleted = 0
                    WHERE
                            ig.Is_Deleted = 0
                            AND ig.Invoice_Group_Id = @P_Invoice_Group_Id
                            AND ISNULL(tcha.Is_Negative_Adjustment, 0) = 0;

        INSERT INTO @tmp_employee_pf
            (
                Eor_Employee_Id,
                Pay_Frequency
            )
                    SELECT  DISTINCT
                            tch.Eor_Employee_Id,
                            NULL
                    FROM
                            CapsPay.Pr_Invoice_Group   ig
                        JOIN
                            CapsPay.Pr_Invoice         inv
                                ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
                                   AND inv.Is_Deleted = 0
                        JOIN
                            CapsPay.Pa_Batch           pb
                                ON pb.Invoice_Id = inv.Invoice_Id
                                   AND pb.Is_Deleted = 0
                        JOIN
                            CapsPay.Tc_Timecard_Header tch
                                ON tch.Batch_Id = pb.Batch_Id
                                   AND tch.Is_Deleted = 0
                        LEFT JOIN
                            @tmp_employee_pf           empf
                                ON empf.Eor_Employee_Id = tch.Eor_Employee_Id
                    WHERE
                            empf.Eor_Employee_Id IS NULL
                            AND ig.Is_Deleted = 0
                            AND ig.Invoice_Group_Id = @P_Invoice_Group_Id;

        UPDATE
                pf
        SET
                pf.Pay_Frequency = COALESCE(
                                               IIF(ISNULL(tch.Pay_Freq, '') = '' OR tch.Pay_Freq = '0.00',
                                               NULL,
                                               tch.Pay_Freq), IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                               emp.Pay_Frequency
                                           )
        FROM
                CapsPay.Pr_Invoice_Group   ig
            JOIN
                CapsPay.Pr_Invoice         inv
                    ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
                       AND inv.Is_Deleted = 0
            JOIN
                CapsPay.Pa_Batch           pb
                    ON pb.Invoice_Id = inv.Invoice_Id
                       AND pb.Is_Deleted = 0
            JOIN
                CapsPay.Tc_Timecard_Header tch
                    ON tch.Batch_Id = pb.Batch_Id
                       AND tch.Is_Deleted = 0
            JOIN
                @tmp_employee_pf           pf
                    ON pf.Eor_Employee_Id = tch.Eor_Employee_Id
            JOIN
                CapsPay.Cl_Project         proj
                    ON proj.Project_Id = pb.Project_Id
                       AND proj.Is_Deleted = 0
            JOIN
                CapsPay.Eo_Eor_Employee    emp
                    ON emp.Eor_Employee_Id = tch.Eor_Employee_Id
                       AND emp.Is_Deleted = 0
        WHERE
                pf.Pay_Frequency IS NULL
                AND ig.Invoice_Group_Id = @P_Invoice_Group_Id;

        DECLARE @emp_fed_id TABLE
            (
                Eor_Employee_W4_Fed_Id BIGINT,
                Eor_Employee_Id        BIGINT,
                Effective_DATE         DATE
            );

        INSERT INTO @emp_fed_id
            (
                Eor_Employee_W4_Fed_Id,
                Eor_Employee_Id,
                Effective_DATE
            )
        EXEC CapsPay.usp_eor_employee_w4_fed_details
            @P_Invoice_Group_Id,
            NULL,
            NULL,
            @P_Pay_Date;

        ;WITH eorEmployee
        AS (   SELECT  DISTINCT
                       tch.Eor_Employee_Id,
                       emp.Employee_Type_Id,
                       emp_m.SSN,
                       emp.Eor_Loan_Out_Corp_Id,
                       emp.Is_Pay_To_Agent,
                       emp.Agent_Id,
                       emp_m.Last_Name,
                       emp_m.First_Name,
                       emp_m.Middle_Initial,
                       IIF(emp.Employee_Type_Id = 2,
                           CONCAT(
                                     ISNULL(loc_corp.Corp_Name, ''), ' /FSO ', emp_m.First_Name, ' ', emp_m.Middle_Initial,
                                     ' ', emp_m.Last_Name
                                 ),
                           CONCAT(emp_m.First_Name, ' ', emp_m.Middle_Initial, ' ', emp_m.Last_Name)) AS payee,
                       emp.Check_Memo,
                       pb.Batch_Type
               FROM
                       CapsPay.Pr_Invoice             inv WITH (NOLOCK)
                   JOIN
                       CapsPay.Pa_Batch               pb WITH (NOLOCK)
                           ON pb.Invoice_Id = inv.Invoice_Id
                              AND pb.Is_Deleted = 0
                   JOIN
                       CapsPay.Tc_Timecard_Header     tch WITH (NOLOCK)
                           ON tch.Batch_Id = pb.Batch_Id
                              AND tch.Is_Deleted = 0
                   JOIN
                       CapsPay.Eo_Eor_Employee        emp WITH (NOLOCK)
                           ON emp.Eor_Employee_Id = tch.Eor_Employee_Id
                              AND emp.Is_Deleted = 0
                   JOIN
                       CapsPay.Eo_Eor_Employee_Master emp_m WITH (NOLOCK)
                           ON emp_m.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
                              AND emp_m.Is_Deleted = 0
                   LEFT JOIN
                       CapsPay.Eo_Eor_Loan_Out_Corp   loc_corp
                           ON loc_corp.Eor_Loan_Out_Corp_Id = emp.Eor_Loan_Out_Corp_Id
                              AND loc_corp.Is_Deleted = 0
				WHERE inv.Invoice_Group_Id=@P_Invoice_Group_Id),
              employeePermAddressMaxEff
        AS (   SELECT
                       emp.Eor_Employee_Id,
                       MAX(addr.Effective_Date) AS Effective_Date
               FROM
                       CapsPay.Eo_Eor_Employee_Address addr
                   JOIN
                       eorEmployee                     emp
                           ON emp.Eor_Employee_Id = addr.Eor_Employee_Id
               WHERE
                       addr.Is_Deleted = 0
                       AND addr.Is_Latest = 1
                       AND addr.Addr_Type = 'P'
					   AND CONVERT(DATE,addr.Effective_Date)<=@P_Pay_Date
               GROUP BY
                       emp.Eor_Employee_Id),
              employeePermAddress
        AS (   SELECT
                       addr.Eor_Employee_Id,
                       addr.Eor_Employee_Address_Id AS res_addr_id
               FROM
                       CapsPay.Eo_Eor_Employee_Address addr
                   JOIN
                       employeePermAddressMaxEff       addreff
                           ON addreff.Eor_Employee_Id = addr.Eor_Employee_Id
                              AND addreff.Effective_Date = addr.Effective_Date
               WHERE
                       addr.Addr_Type = 'P'
                       AND addr.Is_Latest = 1
                       AND addr.Is_Deleted = 0),
              employeeMailAddressMaxEff
        AS (   SELECT
                       emp.Eor_Employee_Id,
                       MAX(addr.Effective_Date) AS Effective_Date
               FROM
                       CapsPay.Eo_Eor_Employee_Address addr
                   JOIN
                       eorEmployee                     emp
                           ON emp.Eor_Employee_Id = addr.Eor_Employee_Id
               WHERE
                       addr.Is_Deleted = 0
                       AND addr.Is_Latest = 1
                       AND addr.Addr_Type = 'M'
                       AND addr.Is_Mailing_Active = 1
					   AND CONVERT(DATE,addr.Effective_Date)<=@P_Pay_Date
               GROUP BY
                       emp.Eor_Employee_Id),
              employeeMailAddress
        AS (   SELECT
                       addr.Eor_Employee_Id,
                       addr.Eor_Employee_Address_Id AS mail_addr_id
               FROM
                       CapsPay.Eo_Eor_Employee_Address addr
                   JOIN
                       employeeMailAddressMaxEff       addreff
                           ON addreff.Eor_Employee_Id = addr.Eor_Employee_Id
                              AND addreff.Effective_Date = addr.Effective_Date
               WHERE
                       addr.Addr_Type = 'M'
                       AND addr.Is_Latest = 1
                       AND addr.Is_Deleted = 0
                       AND addr.Is_Mailing_Active = 1),
              insertPaySheet
        AS (   SELECT  DISTINCT
                       @P_Invoice_Group_Id                                                             AS invoiceGroupId,
                       emp.Eor_Employee_Id                                                             AS eorEmployeeId,
                       emp.Employee_Type_Id                                                            AS employee_type_id,
                       @P_Pay_Date                                                                     Pay_Date,
                       emp_w4_fed.Effective_DATE,
                       DATEPART(Yyyy, @P_Pay_Date)                                                     AS pay_year,
                       CONCAT(DATEPART(Yyyy, @P_Pay_Date), FORMAT(DATEPART(MONTH, @P_Pay_Date), '00')) AS payYearMonth,
                       DATEPART(Yyyy, @P_Pay_Date) * 1000 + DATEPART(Dd, @P_Pay_Date)                  AS payPeriodDay,
                       DATEPART(Yyyy, @P_Pay_Date) * 100 + DATEPART(Wk, @P_Pay_Date)                   AS payPeriodWeek,
                       DATEPART(Yyyy, @P_Pay_Date) * 100 + FLOOR(DATEPART(Wk, @P_Pay_Date) / 2) + DATEPART(Wk, @P_Pay_Date)
                       % 2                                                                             AS payPeriodBw,
                       DATEPART(Yyyy, @P_Pay_Date) * 100 + CASE
                                                               WHEN DATEPART(Dd, @P_Pay_Date) <= 15
                                                                   THEN
                       ((DATEPART(Mm, @P_Pay_Date) * 2) - 1)
                                                               ELSE
                       (DATEPART(Mm, @P_Pay_Date) * 2)
                                                           END                                         AS payPeriodSm,
                       CONCAT(DATEPART(Yyyy, @P_Pay_Date), DATEPART(MONTH, @P_Pay_Date))               AS payPeriodMonth,
                       DATEPART(Yyyy, @P_Pay_Date) * 100 + DATEPART(Qq, @P_Pay_Date)                   AS payPeriodQ,
                       DATEPART(Yyyy, @P_Pay_Date) * 100 + CASE
                                                               WHEN DATEPART(Mm, @P_Pay_Date) < 7
                                                                   THEN
                                                                   1
                                                               ELSE
                                                                   2
                                                           END                                         AS payPeriodSa,
                       NULL                                                                            AS projectEmployeeId,
                       emp.SSN,
                       emp.Eor_Loan_Out_Corp_Id,
                       emp.Is_Pay_To_Agent,
                       emp.Agent_Id,
                       CASE
                           WHEN emp.Batch_Type = 'Extras'
                               THEN
                               emppf.Pay_Frequency
                           ELSE
                       (CASE
                            WHEN emppf.Pay_Frequency = 'Bi-Weekly'
                                THEN
                                'BW'
                            WHEN emppf.Pay_Frequency = 'Monthly'
                                THEN
                                'M'
                            WHEN emppf.Pay_Frequency = 'Semi-Mthly'
                                THEN
                                'SM'
                            WHEN emppf.Pay_Frequency = 'Weekly'
                                 OR emppf.Pay_Frequency = 'W'
                                THEN
                                'W'
                            ELSE
                                emppf.Pay_Frequency
                        END
                       )
                       END                                                                             AS pay_frequency,
                       emp.Last_Name,
                       emp.First_Name,
                       emp.Middle_Initial,
                       emp.payee                                                                       AS payee,
                       paddr.res_addr_id                                                               AS eor_employee_address_res_id,
                       maddr.mail_addr_id                                                              AS eor_employee_address_mail_id,
                       emp_w4_fed.Eor_Employee_W4_Fed_Id,
                       0                                                                               AS is_deleted,
                       0                                                                               AS updated_count,
                       GETDATE()                                                                       created_on,
                       GETDATE()                                                                       updated_on,
                       @P_User_Id                                                                      updated_by,
                       0                                                                               is_paer_less,
                       emp.Check_Memo
               FROM
                       eorEmployee         emp
                   LEFT JOIN
                       employeePermAddress paddr
                           ON paddr.Eor_Employee_Id = emp.Eor_Employee_Id
                   LEFT JOIN
                       employeeMailAddress maddr
                           ON maddr.Eor_Employee_Id = emp.Eor_Employee_Id
                   LEFT JOIN
                       @emp_fed_id         emp_w4_fed
                           ON emp_w4_fed.Eor_Employee_Id = emp.Eor_Employee_Id
                   INNER JOIN
                       @tmp_employee_pf    emppf
                           ON emppf.Eor_Employee_Id = emp.Eor_Employee_Id)
        INSERT INTO CapsPay.Ps_Pay_Sheet
            (
                Invoice_Group_Id,
                Eor_Employee_Id,
                Employee_Type_Id,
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
                Is_Deleted,
                Update_Count,
                Created_On,
                Updated_On,
                Updated_By,
                Is_Paper_Less,
                Check_Memo
            )
                    SELECT
                        invoiceGroupId,
                        eorEmployeeId,
                        employee_type_id,
                        Pay_Date,
                        Effective_DATE,
                        pay_year,
                        payYearMonth,
                        payPeriodDay,
                        payPeriodWeek,
                        payPeriodBw,
                        payPeriodSm,
                        payPeriodMonth,
                        payPeriodQ,
                        payPeriodSa,
                        projectEmployeeId,
                        SSN,
                        Eor_Loan_Out_Corp_Id,
                        Is_Pay_To_Agent,
                        Agent_Id,
                        pay_frequency,
                        Last_Name,
                        First_Name,
                        Middle_Initial,
                        payee,
                        eor_employee_address_res_id,
                        eor_employee_address_mail_id,
                        Eor_Employee_W4_Fed_Id,
                        is_deleted,
                        updated_count,
                        created_on,
                        updated_on,
                        updated_by,
                        is_paer_less,
                        Check_Memo
                    FROM
                        insertPaySheet;
        WITH insertPRInvoiceSheet
        AS (   SELECT
                       inv.Invoice_Id                                                                  AS invoiceId,
                       @P_Pay_Date                                                                     AS PayDate,
                       DATEPART(Yyyy, @P_Pay_Date)                                                     AS pay_year,
                       CONCAT(DATEPART(Yyyy, @P_Pay_Date), FORMAT(DATEPART(MONTH, @P_Pay_Date), '00')) AS payYearMonth,
                       tch.Project_Employee_Id                                                         AS projectEmployeeId,
                       COALESCE(tch.Eor_Employee_Id, em.Eor_Employee_Id)                               AS eorEmployeeId,
                       0                                                                               is_error,
                       0                                                                               is_deleted,
                       0                                                                               update_count,
                       GETDATE()                                                                       created_on,
                       GETDATE()                                                                       updated_on,
                       @P_User_Id                                                                      updated_by
               FROM
                       CapsPay.Pr_Invoice_Group    ig WITH (NOLOCK)
                   INNER JOIN
                       CapsPay.Pr_Invoice          inv WITH (NOLOCK)
                           ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
                              AND inv.Is_Deleted = 0
                   INNER JOIN
                       CapsPay.Pa_Batch            bat WITH (NOLOCK)
                           ON bat.Invoice_Id = inv.Invoice_Id
                              AND bat.Is_Deleted = 0
                   INNER JOIN
                       CapsPay.Tc_Timecard_Header  tch WITH (NOLOCK)
                           ON tch.Batch_Id = bat.Batch_Id
                              AND tch.Is_Deleted = 0
                   INNER JOIN
                       CapsPay.Em_Project_Employee epe WITH (NOLOCK)
                           ON epe.Project_Employee_Id = tch.Project_Employee_Id
                              AND epe.Is_Deleted = 0
                   INNER JOIN
                       CapsPay.Em_Employee         em WITH (NOLOCK)
                           ON em.Employee_Id = epe.Employee_Id
                              AND em.Is_Deleted = 0
               WHERE
                       ig.Invoice_Group_Id = @P_Invoice_Group_Id
                       AND em.Eor_Employee_Id IS NOT NULL
               GROUP BY
                       inv.Invoice_Id,
                       tch.Project_Employee_Id,
                       COALESCE(tch.Eor_Employee_Id, em.Eor_Employee_Id))


        -- Insert PR_INVOICE_SHEET
        INSERT INTO CapsPay.Pr_Invoice_Sheet
            (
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
                Updated_By
            )
                    SELECT
                        insertPRInvoiceSheet.invoiceId,
                        insertPRInvoiceSheet.PayDate,
                        insertPRInvoiceSheet.pay_year,
                        insertPRInvoiceSheet.payYearMonth,
                        insertPRInvoiceSheet.projectEmployeeId,
                        insertPRInvoiceSheet.eorEmployeeId,
                        insertPRInvoiceSheet.is_error,
                        insertPRInvoiceSheet.is_deleted,
                        insertPRInvoiceSheet.update_count,
                        insertPRInvoiceSheet.created_on,
                        insertPRInvoiceSheet.updated_on,
                        insertPRInvoiceSheet.updated_by
                    FROM
                        insertPRInvoiceSheet;

        ;WITH tchPaySheet
        AS (   SELECT  DISTINCT
                       tch.Timecard_Header_Id,
                       sheet.Pay_Sheet_Id
               FROM
                       CapsPay.Pr_Invoice_Group   ig WITH (NOLOCK)
                   INNER JOIN
                       CapsPay.Ps_Pay_Sheet       sheet WITH (NOLOCK)
                           ON sheet.Invoice_Group_Id = ig.Invoice_Group_Id
                   INNER JOIN
                       CapsPay.Pr_Invoice         inv WITH (NOLOCK)
                           ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
                   INNER JOIN
                       CapsPay.Pa_Batch           pb WITH (NOLOCK)
                           ON pb.Invoice_Id = inv.Invoice_Id
                   INNER JOIN
                       CapsPay.Tc_Timecard_Header tch WITH (NOLOCK)
                           ON tch.Batch_Id = pb.Batch_Id
                              AND tch.Eor_Employee_Id = sheet.Eor_Employee_Id
               WHERE
                       ig.Is_Deleted = 0
                       AND sheet.Is_Deleted = 0
                       AND inv.Is_Deleted = 0
                       AND pb.Is_Deleted = 0
                       AND tch.Is_Deleted = 0
                       AND ig.Invoice_Group_Id = @P_Invoice_Group_Id)

        -- Update TC_HEADER TABLE 
        UPDATE
                tch
        SET
                Pay_Sheet_Id = tchps.Pay_Sheet_Id
        FROM
                tchPaySheet                tchps
            INNER JOIN
                CapsPay.Tc_Timecard_Header tch
                    ON tch.Timecard_Header_Id = tchps.Timecard_Header_Id;

        ;WITH expensePayTypeFlags
        AS (   SELECT
                       tce.Timecard_Expense_Id,
                       pt.Is_Vacation,
                       pt.Is_Taxable,
                       pt.Is_Expense,
                       pt.Is_Multiple,
                       pt.Is_Holiday,
                       pt.Is_Fringeable,
                       pt.Is_Compable,
                       pt.Is_Usage,
                       pt.Is_Misc,
                       pt.Is_Feesable,
                       pt.Is_Commissionable,
                       pt.Is_Supplemental_Pay,
                       pt.Exp_Mask,
                       pt.Exp_Mask_Corp,
                       pt.Rev_Mask,
                       pt.Rev_Mask_Corp,
                       pt.Pay_Type_Id
               FROM
                       CapsPay.Pr_Invoice_Group      ig WITH (NOLOCK)
                   INNER JOIN
                       CapsPay.Pr_Invoice            inv WITH (NOLOCK)
                           ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
                   INNER JOIN
                       CapsPay.Pa_Batch              pb WITH (NOLOCK)
                           ON pb.Invoice_Id = inv.Invoice_Id
                   INNER JOIN
                       CapsPay.Tc_Timecard_Header    tch WITH (NOLOCK)
                           ON tch.Batch_Id = pb.Batch_Id
                   INNER JOIN
                       CapsPay.Tc_Expense            tce WITH (NOLOCK)
                           ON tch.Timecard_Header_Id = tce.Timecard_Header_Id
                              AND tce.Is_Deleted = 0
                   INNER JOIN
                       CapsPay.As_Expense_Definition expense_def WITH (NOLOCK)
                           ON tce.Expense_Definition_Id = expense_def.Expense_Definition_Id
                              AND expense_def.Is_Deleted = 0
                   INNER JOIN
                       CapsPay.Pr_Pay_Type           pt WITH (NOLOCK)
                           ON expense_def.Am_Pay_Code = pt.Pay_Type
                              AND pt.Is_Deleted = 0
               WHERE
                       ig.Is_Deleted = 0
                       AND ig.Invoice_Group_Id = @P_Invoice_Group_Id)

        --Update tc_expense pay_type flags;
        UPDATE
                tce
        SET
                Is_Vacation = expptf.Is_Vacation,
                Is_Taxable = expptf.Is_Taxable,
                Is_Expense = expptf.Is_Expense,
                Is_Multiple = expptf.Is_Multiple,
                Is_Holiday = expptf.Is_Holiday,
                Is_Fringeable = expptf.Is_Fringeable,
                Is_Compable = expptf.Is_Compable,
                Is_Usage = expptf.Is_Usage,
                Is_Misc = expptf.Is_Misc,
                Is_Feesable = expptf.Is_Feesable,
                Is_Commissionable = expptf.Is_Commissionable,
                Is_Supplemental_Pay = expptf.Is_Supplemental_Pay,
                Exp_Mask = expptf.Exp_Mask,
                Exp_Mask_Corp = expptf.Exp_Mask_Corp,
                Rev_Mask = expptf.Rev_Mask,
                Rev_Mask_Corp = expptf.Rev_Mask_Corp,
                Pay_Type_Id = expptf.Pay_Type_Id
        FROM
                expensePayTypeFlags expptf
            INNER JOIN
                CapsPay.Tc_Expense  tce
                    ON expptf.Timecard_Expense_Id = tce.Timecard_Expense_Id;

        ;WITH otherPayPayTypeFlags
        AS (   SELECT
                       tco.Timecard_Other_Pay_Id,
                       pt.Is_Vacation,
                       pt.Is_Taxable,
                       pt.Is_Expense,
                       pt.Is_Multiple,
                       pt.Is_Holiday,
                       pt.Is_Fringeable,
                       pt.Is_Compable,
                       pt.Is_Usage,
                       pt.Is_Misc,
                       pt.Is_Feesable,
                       pt.Is_Commissionable,
                       pt.Is_Supplemental_Pay,
                       pt.Exp_Mask,
                       pt.Exp_Mask_Corp,
                       pt.Rev_Mask,
                       pt.Rev_Mask_Corp,
                       pt.Pay_Type_Id
               FROM
                       CapsPay.Pr_Invoice_Group        ig WITH (NOLOCK)
                   INNER JOIN
                       CapsPay.Pr_Invoice              inv WITH (NOLOCK)
                           ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
                   INNER JOIN
                       CapsPay.Pa_Batch                pb WITH (NOLOCK)
                           ON pb.Invoice_Id = inv.Invoice_Id
                   INNER JOIN
                       CapsPay.Tc_Timecard_Header      tch WITH (NOLOCK)
                           ON tch.Batch_Id = pb.Batch_Id
                   INNER JOIN
                       CapsPay.Tc_Other_Pay            tco WITH (NOLOCK)
                           ON tch.Timecard_Header_Id = tco.Timecard_Header_Id
                              AND tco.Is_Deleted = 0
                   INNER JOIN
                       CapsPay.As_Other_Pay_Definition other_pay_def WITH (NOLOCK)
                           ON tco.Other_Pay_Definition_Id = other_pay_def.Other_Pay_Definition_Id
                              AND other_pay_def.Is_Deleted = 0
                   INNER JOIN
                       CapsPay.Pr_Pay_Type             pt WITH (NOLOCK)
                           ON other_pay_def.Am_Pay_Code = pt.Pay_Type
                              AND pt.Is_Deleted = 0
               WHERE
                       ig.Is_Deleted = 0
                       AND ig.Invoice_Group_Id = @P_Invoice_Group_Id)
        UPDATE
                tco
        SET
                Is_Vacation = opptf.Is_Vacation,
                Is_Taxable = opptf.Is_Taxable,
                Is_Expense = opptf.Is_Expense,
                Is_Multiple = opptf.Is_Multiple,
                Is_Holiday = opptf.Is_Holiday,
                Is_Fringeable = opptf.Is_Fringeable,
                Is_Compable = opptf.Is_Compable,
                Is_Usage = opptf.Is_Usage,
                Is_Misc = opptf.Is_Misc,
                Is_Feesable = opptf.Is_Feesable,
                Is_Commissionable = opptf.Is_Commissionable,
                Is_Supplemental_Pay = opptf.Is_Supplemental_Pay,
                Exp_Mask = opptf.Exp_Mask,
                Exp_Mask_Corp = opptf.Exp_Mask_Corp,
                Rev_Mask = opptf.Rev_Mask,
                Rev_Mask_Corp = opptf.Rev_Mask_Corp,
                Pay_Type_Id = opptf.Pay_Type_Id
        FROM
                otherPayPayTypeFlags opptf
            INNER JOIN
                CapsPay.Tc_Other_Pay tco
                    ON opptf.Timecard_Other_Pay_Id = tco.Timecard_Other_Pay_Id;
    END;