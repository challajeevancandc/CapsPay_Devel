SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE VIEW CapsPay.vw_home_plan_contract_paid_employees
WITH SCHEMABINDING
AS
    SELECT
            ps.Eor_Employee_Id,
            tcg.Union_Local_Id,
            COUNT_BIG(*) AS countofRecords
    FROM
            CapsPay.Hg_Contract        cont
        JOIN
            CapsPay.Tc_Timecard_Gross  tcg
                ON tcg.Contract_Id = cont.Contract_Id
                   AND tcg.Is_Deleted = 0
        JOIN
            CapsPay.Tc_Timecard_Header tch
                ON tch.Contract_Id = cont.Contract_Id
                   AND tch.Is_Deleted = 0
        JOIN
            CapsPay.Ps_Pay_Sheet       ps
                ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                   AND ps.Is_Deleted = 0
        JOIN
            CapsPay.Pr_Invoice_Group   ig
                ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                   AND ig.Is_Deleted = 0
    WHERE
            ISNULL(cont.Is_Home_Plan, 0) = 1
            AND ig.Is_Sent_To_Accounting = 1
            AND cont.Is_Deleted = 0
    GROUP BY
            ps.Eor_Employee_Id,
            tcg.Union_Local_Id;
GO

SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET NUMERIC_ROUNDABORT OFF;
GO

CREATE UNIQUE CLUSTERED INDEX pk_vw_home_plan_contract_paid_employees
    ON CapsPay.vw_home_plan_contract_paid_employees (Eor_Employee_Id, Union_Local_Id)
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [Caps_Payroll_Index_fg];
GO