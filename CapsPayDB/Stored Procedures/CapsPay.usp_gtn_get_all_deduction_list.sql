SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
ALTER PROCEDURE [CapsPay].[usp_gtn_get_all_deduction_list]

    @P_Invoice_Group_Id BIGINT ,
    @P_Pay_Date VARCHAR(30) 
AS
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;


BEGIN
    BEGIN TRY
        DECLARE @V_Invalid_Hrc_Deductions INT = 0;

        IF @P_Invoice_Group_Id IS NULL
           OR @P_Pay_Date IS NULL
            RETURN;

        SET @P_Pay_Date = CONCAT(@P_Pay_Date, ' ', FORMAT(GETDATE(), 'hh:mm:ss'));

        IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
            DROP TABLE #tmp_gross_lines;

        SELECT *
        INTO #tmp_gross_lines
        FROM
        (
            SELECT tch.Timecard_Header_Id,
                   tcg.Work_Start_Date,
                   tcg.Work_End_Date,
                   tcg.Location_Id,
                   tcg.Geocode,
                   tcg.Actual_Work_Hours,
                   tcg.G_Hours AS pay_units,
                   tcg.G_Gross AS pay_amount,
                   tcg.Is_Taxable,
                   tcg.Schedule_Occupation_Id,
                   tcg.Project_Location_Id,
                   ISNULL(tcg.Project_Employee_Id, tch.Project_Employee_Id) project_employee_id,
                   tcg.Is_Supplemental_Pay,
                   ISNULL(tcg.Contract_Id, tch.Contract_Id) Contract_Id,
                   tcg.Union_Local_Id,
                   COALESCE(
                               IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                               IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                               emp.Pay_Frequency
                           ) pay_freq,
                   emp.Eor_Employee_Id
            FROM CapsPay.Tc_Timecard_Header tch
                INNER JOIN CapsPay.vw_Tc_Timecard_Gross tcg
                    ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                       AND tcg.Is_Deleted = 0
                INNER JOIN CapsPay.Pa_Batch pb
                    ON pb.Batch_Id = tch.Batch_Id
                       AND pb.Is_Deleted = 0
                INNER JOIN CapsPay.Pr_Invoice inv
                    ON pb.Invoice_Id = inv.Invoice_Id
                       AND inv.Invoice_Group_Id = @P_Invoice_Group_Id
                       AND inv.Is_Deleted = 0
                INNER JOIN CapsPay.Cl_Project proj
                    ON pb.Project_Id = proj.Project_Id
                       AND proj.Is_Deleted = 0
                INNER JOIN CapsPay.Cl_Client cl
                    ON proj.Client_Id = cl.Client_Id
                       AND cl.Is_Deleted = 0
                INNER JOIN CapsPay.Pr_Invoice_Group ig
                    ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
                       AND ig.Is_Deleted = 0
                INNER JOIN CapsPay.Eo_Eor_Employee emp
                    ON tch.Eor_Employee_Id = emp.Eor_Employee_Id
                       AND cl.Eor_Id = emp.Eor_Id
                       AND emp.Is_Deleted = 0
            WHERE tch.Is_Deleted = 0
                  AND ig.Invoice_Group_Id = @P_Invoice_Group_Id
            --Expenses
            UNION ALL
            SELECT tch.Timecard_Header_Id,
                   tce.Expense_Date AS Work_start_Date,
                   tce.Expense_Date AS Work_End_Date,
                   tce.Location_Id,
                   cpl.Geocode,
                   0 AS actual_work_hours,
                   tce.Expense_Quantity AS pay_units,
                   tce.Expense_Amount AS pay_amount,
                   tce.Is_Taxable,
                   tce.Schedule_Occupation_Id,
                   tce.Project_Location_Id,
                   tch.Project_Employee_Id project_employee_id,
                   tce.Is_Supplemental_Pay,
                   tch.Contract_Id Contract_Id,
                   tch.Union_Local_Id,
                   COALESCE(
                               IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                               IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                               emp.Pay_Frequency
                           ) pay_freq,
                   emp.Eor_Employee_Id
            FROM CapsPay.Tc_Timecard_Header tch
                INNER JOIN CapsPay.vw_Tc_Expense tce
                    ON tce.Timecard_Header_Id = tch.Timecard_Header_Id
                       AND tce.Is_Deleted = 0
                INNER JOIN CapsPay.Pa_Batch pb
                    ON pb.Batch_Id = tch.Batch_Id
                       AND pb.Is_Deleted = 0
                INNER JOIN CapsPay.Pr_Invoice inv
                    ON inv.Invoice_Id = pb.Invoice_Id
                       AND inv.Is_Deleted = 0
                INNER JOIN CapsPay.Cl_Project proj
                    ON pb.Project_Id = proj.Project_Id
                       AND proj.Is_Deleted = 0
                INNER JOIN CapsPay.Cl_Client cl
                    ON proj.Client_Id = cl.Client_Id
                       AND cl.Is_Deleted = 0
                INNER JOIN CapsPay.Pr_Invoice_Group ig
                    ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
                       AND ig.Is_Deleted = 0
                INNER JOIN CapsPay.Eo_Eor_Employee emp
                    ON tch.Eor_Employee_Id = emp.Eor_Employee_Id
                       AND cl.Eor_Id = emp.Eor_Id
                       AND emp.Is_Deleted = 0
                INNER JOIN CapsPay.Cl_Project_Location cpl
                    ON cpl.Project_Location_Id = tce.Project_Location_Id
                       AND cpl.Is_Deleted = 0
            WHERE tch.Is_Deleted = 0
                  AND ig.Invoice_Group_Id = @P_Invoice_Group_Id
                  AND tch.Timecard_Type_Id != 5
            --Other Pay
            UNION ALL
            SELECT tch.Timecard_Header_Id,
                   tco.Other_Pay_Date AS work_start_date,
                   tco.Other_Pay_Date AS Work_End_Date,
                   tch.Location_Id,
                   cpl.Geocode,
                   0 AS Actual_Work_Hours,
                   tco.Other_Pay_Quantity AS pay_units,
                   tco.Other_Pay_Total_Gross AS pay_amount,
                   tco.Is_Taxable,
                   tco.Schedule_Occupation_Id,
                   tch.Project_Location_Id ,
                   tch.Project_Employee_Id project_employee_id,
                   tco.Is_Supplemental_Pay,
                   tch.Contract_Id Contract_Id,
                   tch.Union_Local_Id,
                   COALESCE(
                               IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                               IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                               emp.Pay_Frequency
                           ) pay_freq,
                   emp.Eor_Employee_Id
            FROM CapsPay.Tc_Timecard_Header tch
                INNER JOIN CapsPay.vw_Tc_Other_Pay tco
                    ON tco.Timecard_Header_Id = tch.Timecard_Header_Id
                       AND tco.Is_Deleted = 0
                INNER JOIN CapsPay.Pa_Batch pb
                    ON pb.Batch_Id = tch.Batch_Id
                       AND pb.Is_Deleted = 0
                INNER JOIN CapsPay.Cl_Project proj
                    ON pb.Project_Id = proj.Project_Id
                       AND proj.Is_Deleted = 0
                INNER JOIN CapsPay.Cl_Client cl
                    ON proj.Client_Id = cl.Client_Id
                       AND cl.Is_Deleted = 0
                INNER JOIN CapsPay.Pr_Invoice inv
                    ON inv.Invoice_Id = pb.Invoice_Id
                       AND inv.Is_Deleted = 0
                INNER JOIN CapsPay.Pr_Invoice_Group ig
                    ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
                       AND ig.Is_Deleted = 0
                INNER JOIN CapsPay.Eo_Eor_Employee emp
                    ON tch.Eor_Employee_Id = emp.Eor_Employee_Id
                       AND cl.Eor_Id = emp.Eor_Id
                       AND emp.Is_Deleted = 0
                INNER JOIN CapsPay.Cl_Project_Location cpl
                    ON cpl.Project_Location_Id = tch.Project_Location_Id
                       AND cpl.Is_Deleted = 0
            WHERE tch.Is_Deleted = 0
                  AND ig.Invoice_Group_Id = @P_Invoice_Group_Id
                  AND tch.Timecard_Type_Id != 5
        ) a;

        CREATE INDEX Ix_#tmp_gross_lines_timecard_header_id
        ON #tmp_gross_lines (Timecard_Header_Id);

        CREATE INDEX Ix_#tmp_gross_lines_project_employee_id
        ON #tmp_gross_lines (project_employee_id);

        CREATE INDEX Ix_#tmp_gross_lines_contract_id_union_local_id
        ON #tmp_gross_lines (
                                Contract_Id,
                                Union_Local_Id
                            );

        CREATE INDEX Ix_#tmp_gross_lines_work_start_date
        ON #tmp_gross_lines (Work_Start_Date);

        INSERT INTO CapsPay.Pr_Invoice_Messages
        (
            Invoice_Id,
            Invoice_Sheet_Id,
            Message_Type,
            Message,
            Is_Deleted,
            Created_On,
            Created_By,
            Invoice_Group_Id,
            Severity
        )
        (SELECT DISTINCT
                NULL,
                NULL,
                'GTN',
                (CONCAT(
                           'Deduction calculation is aborted, Timecard ',
                           tch.Timecard_Header_Id,
                           ' has union deductions with effective dates between the date range specified.'
                       )
                ),
                0,
                GETDATE(),
                MAX(inv.Updated_By),
                @P_Invoice_Group_Id,
                'E'
         FROM CapsPay.Tc_Timecard_Header tch
             INNER JOIN CapsPay.Pa_Batch pb
                 ON tch.Batch_Id = pb.Batch_Id
                    AND pb.Is_Deleted = 0
             INNER JOIN CapsPay.Pr_Invoice inv
                 ON pb.Invoice_Id = inv.Invoice_Id
                    AND inv.Invoice_Group_Id = @P_Invoice_Group_Id
                    AND inv.Is_Deleted = 0
             INNER JOIN CapsPay.Cl_Project proj
                 ON pb.Project_Id = proj.Project_Id
                    AND proj.Is_Deleted = 0
             INNER JOIN CapsPay.Cl_Client cl
                 ON proj.Client_Id = cl.Client_Id
                    AND cl.Is_Deleted = 0
             LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
                 ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                    AND tcha.Is_Deleted = 0
             INNER JOIN #tmp_gross_lines tcg
                 ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
             INNER JOIN CapsPay.Em_Project_Employee proj_emp
                 ON proj_emp.Project_Employee_Id = ISNULL(tcg.project_employee_id, tch.Project_Employee_Id)
                    AND proj_emp.Is_Deleted = 0
             INNER JOIN CapsPay.Eo_Eor_Employee emp
                 ON tch.Eor_Employee_Id = emp.Eor_Employee_Id
                    AND cl.Eor_Id = emp.Eor_Id
                    AND emp.Is_Deleted = 0
             INNER JOIN CapsPay.Eo_Eor_Employee_Master emp_master
                 ON emp_master.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
                    AND emp_master.Is_Deleted = 0
             INNER JOIN CapsPay.Aa_Employee_Type emp_type
                 ON emp.Employee_Type_Id = emp_type.Employee_Type_Id
                    AND emp_type.Is_Deleted = 0
             INNER JOIN CapsPay.Hg_Union_Contract_Deduction un_ded
                 ON proj_emp.Union_Contract_Id = un_ded.Union_Contract_Id
                    AND COALESCE(un_ded.Effective_Date, '2001-01-01') > tcg.Work_Start_Date
                    AND COALESCE(un_ded.Effective_Date, '2001-01-01') <= tcg.Work_End_Date
                    AND
                    (
                        COALESCE(un_ded.Pay_Cycle, '') = ''
                        OR COALESCE(un_ded.Pay_Cycle, '') = 'AP'
                        OR COALESCE(un_ded.Pay_Cycle, '') = 'C'
                        OR COALESCE(un_ded.Pay_Cycle, '') = 'PC'
                        OR COALESCE(un_ded.Pay_Cycle, '') = COALESCE(
                                                                        IIF(ISNULL(tch.Pay_Freq, '') = '',
                                                                            NULL,
                                                                            tch.Pay_Freq),
                                                                        IIF(tch.Timecard_Type_Id = 5,
                                                                            NULL,
                                                                            proj.Pay_Frequency),
                                                                        emp.Pay_Frequency
                                                                    )
                    )
                    AND un_ded.Is_Deleted = 0
                    AND un_ded.Is_Active = 1
             INNER JOIN CapsPay.Hg_Union_Contract un_cont
                 ON un_ded.Union_Contract_Id = un_cont.Union_Contract_Id
                    AND ISNULL(tcg.Contract_Id, tch.Contract_Id) = un_cont.Contract_Id
                    AND un_cont.Is_Deleted = 0
             INNER JOIN CapsPay.Ax_Union_Local unionLoc
                 ON un_cont.Union_Local_Id = unionLoc.Union_Local_Id
                    AND unionLoc.Is_Deleted = 0
         WHERE tch.Is_Deleted = 0
               AND ISNULL(tcha.Is_Negative_Adjustment, 0) = 0
               AND tch.Timecard_Type_Id = 5
         GROUP BY tch.Eor_Employee_Id,
                  tch.Timecard_Header_Id);



        SET @V_Invalid_Hrc_Deductions = ISNULL(@@ROWCOUNT, 0);

        IF @V_Invalid_Hrc_Deductions > 0
        BEGIN

            SELECT CONCAT(
                             'Deduction calculation is aborted, Invg ',
                             @P_Invoice_Group_Id,
                             ' has deductions in invalid date Range'
                         ) AS errorMessage;
        END;
        ELSE
        BEGIN
            IF OBJECT_ID('tempdb..#tmp_eoremp_deds') IS NOT NULL
                DROP TABLE #tmp_eoremp_deds;

            SELECT emp.Eor_Employee_Id,
                   MIN(tch.Timecard_Header_Id) AS Timecard_header_id,
                   un_cont.Union_Contract_Id,
                   emp_ded.Deduction_Type_Id,
                   emp_ded.[Description],
                   MAX(COALESCE(emp_ded.Effective_Date, '2001-01-01')) AS effective_date,
                   emp_ded.Client_Id,
                   ISNULL(emp_ded.Is_Restrict_To_Client_Parent, 0) AS Is_Restrict_To_Client_Parent,
                   0 AS dup_child_ded,
                   emp_ded.Eor_Employee_Deduction_Id
            INTO #tmp_eoremp_deds
            FROM CapsPay.Tc_Timecard_Header tch
                INNER JOIN CapsPay.Pa_Batch pb
                    ON tch.Batch_Id = pb.Batch_Id
                       AND pb.Is_Deleted = 0
                INNER JOIN CapsPay.Pr_Invoice inv
                    ON pb.Invoice_Id = inv.Invoice_Id
                       AND inv.Invoice_Group_Id = @P_Invoice_Group_Id
                       AND inv.Is_Deleted = 0
                INNER JOIN CapsPay.Cl_Project proj
                    ON pb.Project_Id = proj.Project_Id
                       AND proj.Is_Deleted = 0
                INNER JOIN CapsPay.Cl_Client cl
                    ON proj.Client_Id = cl.Client_Id
                       AND cl.Is_Deleted = 0
                INNER JOIN #tmp_gross_lines tcg
                    ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
                INNER JOIN CapsPay.Eo_Eor_Employee emp
                    ON tch.Eor_Employee_Id = emp.Eor_Employee_Id
                       AND cl.Eor_Id = emp.Eor_Id
                       AND emp.Is_Deleted = 0
                INNER JOIN CapsPay.Aa_Employee_Type emp_type
                    ON emp.Employee_Type_Id = emp_type.Employee_Type_Id
                       AND emp_type.Is_Deleted = 0
                INNER JOIN CapsPay.Eo_Eor_Employee_Deduction emp_ded
                    ON emp.Eor_Employee_Id = emp_ded.Eor_Employee_Id
                       AND emp_ded.Calc_By = 'F'
                       AND
                       (
                           COALESCE(emp_ded.Union_Local_Id, '') = ''
                           OR emp_ded.Union_Local_Id = tch.Union_Local_Id
                       )
                       AND COALESCE(emp_ded.Effective_Date, '2001-01-01') <= CONVERT(DATETIME, @P_Pay_Date)
                       AND
                       (
                           COALESCE(emp_ded.Pay_Cycle, '') = ''
                           OR COALESCE(emp_ded.Pay_Cycle, '') = 'AP'
                           OR COALESCE(emp_ded.Pay_Cycle, '') = 'C'
                           OR COALESCE(emp_ded.Pay_Cycle, '') = 'PC'
                           OR COALESCE(emp_ded.Pay_Cycle, '') = COALESCE(
                                                                            IIF(ISNULL(tch.Pay_Freq, '') = '',
                                                                                NULL,
                                                                                tch.Pay_Freq),
                                                                            IIF(tch.Timecard_Type_Id = 5,
                                                                                NULL,
                                                                                proj.Pay_Frequency),
                                                                            emp.Pay_Frequency
                                                                        )
                       )
                       AND
                       (
                           (
                               COALESCE(emp_ded.Client_Id, 0) = 0
                               OR
                               (
                                   emp_ded.Client_Id = cl.Client_Id
                                   AND emp_ded.Is_Restrict_To_Client_Parent = 0
                               )
                           )
                           OR
                           (
                               ISNULL(emp_ded.Client_Id, 0) = 0
                               OR
                               (
                                   emp_ded.Client_Id = ISNULL(cl.Client_Parent_Id, cl.Client_Id)
                                   AND emp_ded.Is_Restrict_To_Client_Parent = 1
                               )
                           )
                       )
                       AND emp_ded.Is_Deleted = 0
               LEFT OUTER JOIN CapsPay.Pr_Invoice_Group ig
                    ON emp_ded.Invoice_Group_Id = ig.Invoice_Group_Id
                       AND ig.Is_Deleted = 0
                INNER JOIN CapsPay.Pr_Deduction_Type ded_type
                    ON emp_ded.Deduction_Type_Id = ded_type.Deduction_Type_Id
                       AND
                       (
                           ded_type.Deduction_Type != 'RECB'
                           OR COALESCE(ig.Is_Finalized, 0) = 1
                       )
                       AND ded_type.Is_Deleted = 0
                INNER JOIN CapsPay.Hg_Union_Contract un_cont
                    ON ISNULL(tcg.Contract_Id, tch.Contract_Id) = un_cont.Contract_Id
                       AND ISNULL(tcg.Union_Local_Id, tch.Union_Local_Id) = un_cont.Union_Local_Id
                       AND un_cont.Is_Deleted = 0

               LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
                    ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                       AND tcha.Is_Deleted = 0
              
            WHERE tch.Is_Deleted = 0
                  AND ISNULL(tcha.Is_Negative_Adjustment, 0) = 0
                  AND COALESCE(
                                  emp_ded.Pay_Cycle,
                                  IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                  IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                  emp.Pay_Frequency
                              ) != 'AP'
                  AND
                  (
                      (COALESCE(
                                   emp_ded.Pay_Cycle,
                                   IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                   IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                   emp.Pay_Frequency
                               ) = 'AP'
                      )
                      OR tch.Timecard_Header_Id IS NOT NULL
                  )
            GROUP BY emp.Eor_Employee_Id,
                     -- tch.timecard_header_id,
                     un_cont.Union_Contract_Id,
                     emp_ded.Deduction_Type_Id,
                     emp_ded.[Description],
                     emp_ded.Client_Id,
                     ISNULL(emp_ded.Is_Restrict_To_Client_Parent, 0),
                     emp_ded.Eor_Employee_Deduction_Id
            ORDER BY emp.Eor_Employee_Id,
                     -- tch.timecard_header_id,
                     un_cont.Union_Contract_Id,
                     emp_ded.Deduction_Type_Id,
                     emp_ded.[Description];


            INSERT INTO #tmp_eoremp_deds
            (
                Eor_Employee_Id,
                Timecard_header_id,
                Union_Contract_Id,
                Deduction_Type_Id,
                Description,
                effective_date,
                Client_Id,
                Is_Restrict_To_Client_Parent,
                dup_child_ded,
                Eor_Employee_Deduction_Id
            )
            SELECT emp.Eor_Employee_Id,
                   tch.Timecard_Header_Id,
                   un_cont.Union_Contract_Id,
                   emp_ded.Deduction_Type_Id,
                   emp_ded.[Description],
                   MAX(COALESCE(emp_ded.Effective_Date, '2001-01-01')) AS effective_date,
                   emp_ded.Client_Id,
                   ISNULL(emp_ded.Is_Restrict_To_Client_Parent, 0) AS Is_Restrict_To_Client_Parent,
                   0 AS dup_child_ded,
                   emp_ded.Eor_Employee_Deduction_Id
            FROM CapsPay.Tc_Timecard_Header tch
                INNER JOIN CapsPay.Pa_Batch pb
                    ON tch.Batch_Id = pb.Batch_Id
                       AND pb.Is_Deleted = 0
                INNER JOIN CapsPay.Pr_Invoice inv
                    ON pb.Invoice_Id = inv.Invoice_Id
                       AND inv.Invoice_Group_Id = @P_Invoice_Group_Id
                       AND inv.Is_Deleted = 0
                INNER JOIN CapsPay.Cl_Project proj
                    ON pb.Project_Id = proj.Project_Id
                       AND proj.Is_Deleted = 0
                INNER JOIN CapsPay.Cl_Client cl
                    ON proj.Client_Id = cl.Client_Id
                       AND cl.Is_Deleted = 0
                
                --INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                --                                               AND tcd.is_deleted = 0
                INNER JOIN #tmp_gross_lines tcg
                    ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
                INNER JOIN CapsPay.Eo_Eor_Employee emp
                    ON tch.Eor_Employee_Id = emp.Eor_Employee_Id
                       AND cl.Eor_Id = emp.Eor_Id
                       AND emp.Is_Deleted = 0
                INNER JOIN CapsPay.Aa_Employee_Type emp_type
                    ON emp.Employee_Type_Id = emp_type.Employee_Type_Id
                       AND emp_type.Is_Deleted = 0
                INNER JOIN CapsPay.Eo_Eor_Employee_Deduction emp_ded
                    ON emp.Eor_Employee_Id = emp_ded.Eor_Employee_Id
                       --  AND emp_ded.calc_by = 'P'
                       AND
                       (
                           COALESCE(emp_ded.Union_Local_Id, '') = ''
                           OR emp_ded.Union_Local_Id = tch.Union_Local_Id
                       )
                       AND COALESCE(emp_ded.Effective_Date, '2001-01-01') <= @P_Pay_Date
                       AND
                       (
                           COALESCE(emp_ded.Pay_Cycle, '') = ''
                           OR COALESCE(emp_ded.Pay_Cycle, '') = 'AP'
                           OR COALESCE(emp_ded.Pay_Cycle, '') = 'C'
                           OR COALESCE(emp_ded.Pay_Cycle, '') = 'PC'
                           OR COALESCE(emp_ded.Pay_Cycle, '') = COALESCE(
                                                                            IIF(ISNULL(tch.Pay_Freq, '') = '',
                                                                                NULL,
                                                                                tch.Pay_Freq),
                                                                            IIF(tch.Timecard_Type_Id = 5,
                                                                                NULL,
                                                                                proj.Pay_Frequency),
                                                                            emp.Pay_Frequency
                                                                        )
                       )
                       AND
                       (
                           (
                               COALESCE(emp_ded.Client_Id, 0) = 0
                               OR
                               (
                                   emp_ded.Client_Id = cl.Client_Id
                                   AND emp_ded.Is_Restrict_To_Client_Parent = 0
                               )
                           )
                           OR
                           (
                               ISNULL(emp_ded.Client_Id, 0) = 0
                               OR
                               (
                                   emp_ded.Client_Id = ISNULL(cl.Client_Parent_Id, cl.Client_Id)
                                   AND emp_ded.Is_Restrict_To_Client_Parent = 1
                               )
                           )
                       )
                       AND emp_ded.Is_Deleted = 0
                LEFT OUTER JOIN CapsPay.Pr_Invoice_Group ig
                    ON emp_ded.Invoice_Group_Id = ig.Invoice_Group_Id
                       AND ig.Is_Deleted = 0
                INNER JOIN CapsPay.Pr_Deduction_Type ded_type
                    ON emp_ded.Deduction_Type_Id = ded_type.Deduction_Type_Id
                       AND
                       (
                           ded_type.Deduction_Type != 'RECB'
                           OR COALESCE(ig.Is_Finalized, 0) = 1
                       )
                       AND ded_type.Is_Deleted = 0
                INNER JOIN CapsPay.Hg_Union_Contract un_cont
                    ON ISNULL(tcg.Contract_Id, tch.Contract_Id) = un_cont.Contract_Id
                       AND ISNULL(tcg.Union_Local_Id, tch.Union_Local_Id) = un_cont.Union_Local_Id
                       AND un_cont.Is_Deleted = 0

               LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
                    ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                       AND tcha.Is_Deleted = 0

            WHERE tch.Is_Deleted = 0
                  AND ISNULL(tcha.Is_Negative_Adjustment, 0) = 0
                  AND
                  (
                      COALESCE(
                                  emp_ded.Pay_Cycle,
                                  IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                  IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                  emp.Pay_Frequency
                              ) = 'AP'
                      OR emp_ded.Calc_By = 'P'
                  )
            --AND ( ( COALESCE(emp_ded.pay_cycle, emp.PAY_FREQUENCY) = 'AP' )
            --       OR tch.timecard_header_id IS NOT NULL )
            GROUP BY emp.Eor_Employee_Id,
                     tch.Timecard_Header_Id,
                     un_cont.Union_Contract_Id,
                     emp_ded.Deduction_Type_Id,
                     emp_ded.[Description],
                     emp_ded.Client_Id,
                     ISNULL(emp_ded.Is_Restrict_To_Client_Parent, 0),
                     emp_ded.Eor_Employee_Deduction_Id
            ORDER BY emp.Eor_Employee_Id,
                     tch.Timecard_Header_Id,
                     un_cont.Union_Contract_Id,
                     emp_ded.Deduction_Type_Id,
                     emp_ded.[Description];

            UPDATE c
            SET dup_child_ded = 1
            FROM #tmp_eoremp_deds c
                JOIN CapsPay.Cl_Client cl
                    ON cl.Client_Id = c.Client_Id
                       AND cl.Is_Deleted = 0
                JOIN #tmp_eoremp_deds p
                    ON p.Deduction_Type_Id = c.Deduction_Type_Id
                       AND p.Eor_Employee_Id = c.Eor_Employee_Id
                       AND p.Client_Id = cl.Client_Parent_Id
            WHERE c.Is_Restrict_To_Client_Parent = 0
                  AND p.Is_Restrict_To_Client_Parent = 1;

            /*remove duplicate deduction of child client*/
            DELETE FROM #tmp_eoremp_deds
            WHERE dup_child_ded = 1;

            IF OBJECT_ID('tempdb..#tmp_union_deds') IS NOT NULL
                DROP TABLE #tmp_union_deds;

            SELECT tcg.Eor_Employee_Id,
                   tch.Timecard_Header_Id,
                   un_ded.Union_Contract_Id,
                   un_ded.Deduction_Type_Id,
                   MAX(COALESCE(un_ded.Effective_Date, '2001-01-01')) AS effective_date,
                   NULL AS work_start_date
            INTO #tmp_union_deds
            FROM #tmp_gross_lines tcg
                INNER JOIN CapsPay.Tc_Timecard_Header tch
                    ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
                       AND tch.Is_Deleted = 0
                --INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                --                                       AND pb.is_deleted = 0
                --INNER JOIN      Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                --                                          AND inv.invoice_group_id = @P_Invoice_Group_Id
                --                                          AND inv.is_deleted = 0
                --INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                --                                           AND proj.is_deleted = 0
                --INNER JOIN      Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                --                                        AND cl.is_deleted = 0

                --INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                --                                               AND tcd.is_deleted = 0
                --INNER JOIN      #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
                INNER JOIN CapsPay.Em_Project_Employee proj_emp
                    ON proj_emp.Project_Employee_Id = tcg.project_employee_id
                       AND proj_emp.Is_Deleted = 0
                --INNER JOIN      Capspay.Eo_Eor_Employee emp ON tch.eor_employee_id = emp.eor_employee_id
                --                                               AND cl.eor_id = emp.eor_id
                --                                               AND emp.is_deleted = 0
                --INNER JOIN      Capspay.Aa_Employee_Type emp_type ON emp.employee_type_id = emp_type.employee_type_id
                --                                                     AND emp_type.is_deleted = 0
                INNER JOIN CapsPay.Hg_Union_Contract_Deduction un_ded
                    ON proj_emp.Union_Contract_Id = un_ded.Union_Contract_Id
                       AND COALESCE(un_ded.Effective_Date, '2001-01-01') <= tcg.Work_Start_Date
                       AND
                       (
                           COALESCE(un_ded.Pay_Cycle, '') = ''
                           OR COALESCE(un_ded.Pay_Cycle, '') = 'AP'
                           OR COALESCE(un_ded.Pay_Cycle, '') = 'C'
                           OR COALESCE(un_ded.Pay_Cycle, '') = 'PC'
                           OR COALESCE(un_ded.Pay_Cycle, '') = tcg.pay_freq
                       )
                       AND un_ded.Is_Deleted = 0
                INNER JOIN CapsPay.Hg_Union_Contract un_cont
                    ON un_ded.Union_Contract_Id = un_cont.Union_Contract_Id
                       AND tcg.Contract_Id = un_cont.Contract_Id
                       AND un_cont.Is_Deleted = 0
                --INNER JOIN      Capspay.Ax_Union_Local unionLoc ON un_cont.union_local_id = unionLoc.union_local_id
                --                                                   AND unionLoc.is_deleted = 0

                LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
                    ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                       AND tcha.Is_Deleted = 0
            WHERE tch.Is_Deleted = 0
                  AND ISNULL(tcha.Is_Negative_Adjustment, 0) = 0
            GROUP BY tcg.Eor_Employee_Id,
                     tch.Timecard_Header_Id,
                     un_ded.Union_Contract_Id,
                     un_ded.Deduction_Type_Id,
                     tcg.Work_Start_Date
            HAVING MAX(COALESCE(un_ded.Effective_Date, '2001-01-01')) <= MIN(tcg.Work_Start_Date)
            ORDER BY tcg.Eor_Employee_Id,
                     tch.Timecard_Header_Id,
                     un_ded.Union_Contract_Id,
                     un_ded.Deduction_Type_Id;

            SELECT *,
                   0 AS isLastCanadaDeduction
            INTO #tmp_results
            FROM
            (
                -- 
                -- Main query
                -- 
                SELECT DISTINCT
                       'EOR' AS deductionType,
                       tch.Timecard_Header_Id AS timecardHeaderId,
                       --  zz_eoremp_deds.union_contract_id,
                       0 AS contractUnionId,
                       emp.Eor_Employee_Id AS eorEmployeeId,
                       emp_m.SSN AS ssn,
                       CASE
                           WHEN COALESCE(ded_class.Symmetry_Tax_Id, 0) > 0 THEN
                               1
                           ELSE
                               0
                       END AS isPreTax,
                       COALESCE(ded_class.Symmetry_Tax_Id, 0) AS symmetryTaxId,
                       emp_ded.Priority,
                       emp_ded.Eor_Employee_Deduction_Id AS eorEmployeeDeductionId,
                       NULL AS contractUnionDeductionId,
                       NULL AS batchDeductionId,
                       one_ded.Timecard_Deduction_Id AS timecardDeductionId,
                       0 AS isOneTimeDeduction,
                       emp_ded.Pr_Vendor_Id AS vendorId,
                       COALESCE(
                                   IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                   IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                   emp.Pay_Frequency
                               ) AS payFrequency,
                       emp_type.Employee_Type AS employeeType,
                       emp_type.Is_Symmetry_Nra AS isSymmetryNRA,
                       pb.Batch_Id AS batchId,
                       tch.Start_Of_Week AS startOfWeek,
                       CASE
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'D' THEN
                               Work_Period_D
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'W' THEN
                               Work_Period_W
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'BW' THEN
                               Work_Period_Bw
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'SM' THEN
                               Work_Period_Sm
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'M' THEN
                               Work_Period_M
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'Q' THEN
                               Work_Period_Q
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'SA' THEN
                               Work_Period_Sa
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'A' THEN
                               Work_Period_A
                           ELSE
                               Work_Period_W
                       END AS workPeriod,
                       MONTH(tch.Start_Of_Week) AS workMonth,
                       DATEPART(QUARTER, tch.Start_Of_Week) AS workQuarter,
                       CASE
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'D' THEN
                               Work_Period_D
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'W' THEN
                               Work_Period_W
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'BW' THEN
                               Work_Period_Bw
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'SM' THEN
                               Work_Period_Sm
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'M' THEN
                               Work_Period_M
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'Q' THEN
                               Work_Period_Q
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'SA' THEN
                               Work_Period_Sa
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'A' THEN
                               Work_Period_A
                           ELSE
                               Work_Period_W
                       END AS payPeriod,
                       MONTH(pb.Pay_Date) AS payMonth,
                       DATEPART(QUARTER, pb.Pay_Date) AS payQuarter,
                       COALESCE(ded_type.Deduction_Type_Id, -2) AS deductionTypeId,
                       COALESCE(ded_type.[Description], '') AS description,
                       COALESCE(emp_ded.Calc_By, '') AS calculateBy,
                       COALESCE(emp_ded.Calc_On, '') AS calcOn,
                       0.00 AS calculateOn,
                       COALESCE(emp_ded.Calc_Rate, 0) AS calculateRate,
                       CASE
                           WHEN emp_ded.Cap_Lifetime_Amt IS NOT NULL
                                AND emp_ded.Cap_Lifetime_Amt > 0
                                AND emp_ded.Cap_Lifetime_Amt < CASE
                                                                   WHEN ded_type.Cap_Lifetime_Amt > 0 THEN
                                                                       ded_type.Cap_Lifetime_Amt
                                                                   ELSE
                                                                       999999
                                                               END THEN
                               emp_ded.Cap_Lifetime_Amt
                           ELSE
                               COALESCE(ded_type.Cap_Lifetime_Amt, 0)
                       END AS capLifetimeAmount,
                       CASE
                           WHEN ded_type.Cap_Ytd_Amt IS NOT NULL
                                AND ded_type.Cap_Ytd_Amt > 0
                                AND ded_type.Cap_Ytd_Amt <= COALESCE(ded_limit.Ytd_Limit, 999999) THEN
                               ded_type.Cap_Ytd_Amt
                           WHEN emp_ded.Cap_Ytd_Amt IS NOT NULL
                                AND emp_ded.Cap_Ytd_Amt > 0
                                AND emp_ded.Cap_Ytd_Amt <= CASE
                                                               WHEN ded_type.Cap_Ytd_Amt > 0 THEN
                                                                   ded_type.Cap_Ytd_Amt
                                                               ELSE
                                                                   999999
                                                           END
                                AND emp_ded.Cap_Ytd_Amt <= COALESCE(ded_limit.Ytd_Limit, 999999) THEN
                               emp_ded.Cap_Ytd_Amt
                           ELSE
                               COALESCE(ded_limit.Ytd_Limit, 0)
                       END AS capYtdAmount,
                       CASE
                           WHEN emp_ded.Cap_Work_Period_Amt IS NOT NULL
                                AND emp_ded.Cap_Work_Period_Amt > 0
                                AND emp_ded.Cap_Work_Period_Amt < CASE
                                                                      WHEN ded_type.Cap_Work_Period_Amt > 0 THEN
                                                                          ded_type.Cap_Work_Period_Amt
                                                                      ELSE
                                                                          999999
                                                                  END THEN
                               emp_ded.Cap_Work_Period_Amt
                           ELSE
                               COALESCE(ded_type.Cap_Work_Period_Amt, 0)
                       END AS capWorkPeriodAmount,
                       CASE
                           WHEN ded_type.Cap_Month_Amt IS NOT NULL
                                AND ded_type.Cap_Month_Amt > 0 THEN
                               ded_type.Cap_Month_Amt
                           ELSE
                               COALESCE(emp_ded.Cap_Month_Amt, 0)
                       END AS capMonthAmount,
                       CASE
                           WHEN emp_ded.Cap_Check_Amt IS NOT NULL
                                AND emp_ded.Cap_Check_Amt > 0
                                AND emp_ded.Cap_Check_Amt < CASE
                                                                WHEN ded_type.Cap_Check_Amt > 0 THEN
                                                                    ded_type.Cap_Check_Amt
                                                                ELSE
                                                                    999999
                                                            END THEN
                               emp_ded.Cap_Check_Amt
                           ELSE
                               COALESCE(ded_type.Cap_Check_Amt, 0)
                       END AS capCheckAmount,
                       COALESCE(emp_ded.Is_Zero_Net, 0) AS isZeroNet,
                       0 AS isNotTaken,
                       COALESCE(emp_ded.Emp_Match_Pct, 0) AS employeeMatchPercent,
                       COALESCE(emp_ded.Emp_Match_Amt, 0) AS employeeMatchAmount,
                       COALESCE(emp_ded.Is_Active, 0) AS isActive,
                       COALESCE(emp_ded.Inactive_Reason, '') AS inActiveReason,
                       CASE
                           WHEN DATEDIFF(YEAR, COALESCE(emp_m.Birth_Date, GETDATE()), @P_Pay_Date) >= COALESCE(
                                                                                                                  ded_limit.Min_Age_For_Top_Up,
                                                                                                                  999
                                                                                                              )
                                AND emp_ded.Cap_Ytd_Catchup_Amt IS NOT NULL
                                AND emp_ded.Cap_Ytd_Catchup_Amt > 0
                                AND emp_ded.Cap_Ytd_Catchup_Amt <= COALESCE(ded_limit.Top_Up_Limit, 999999) THEN
                               emp_ded.Cap_Ytd_Catchup_Amt
                           WHEN DATEDIFF(YEAR, COALESCE(emp_m.Birth_Date, GETDATE()), @P_Pay_Date) >= COALESCE(
                                                                                                                  ded_limit.Min_Age_For_Top_Up,
                                                                                                                  999
                                                                                                              ) THEN
                               COALESCE(ded_limit.Top_Up_Limit, 0)
                           ELSE
                               0
                       END AS topUpLimit,
                       COALESCE(emp_ded.Net_Check_Min, 0) AS netCheckMin,
                       COALESCE(
                                   emp_ded.Pay_Cycle,
                                   IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                   IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                   emp.Pay_Frequency
                               ) AS payCycle,
                       ded_type.Is_Billable_Deduction AS isBillableDeduction,
                       COALESCE(un.Union_Id, '') AS unionId,
                       0 isExcludeVacation,
                       0 isExcludeHoliday,
                       emp_ded.Tk1_Val AS tk1Value,
                       emp_ded.Tk2_Val AS tk2Value,
                       emp_ded.Tk3_Val AS tk3Value,
                       emp_ded.Tk4_Val AS tk4Value,
                       emp_ded.Tk5_Val AS tk5Value,
                       emp_ded.Tk6_Val AS tk6Value,
                       emp_ded.Tk7_Val AS tk7Value,
                       emp_ded.Tk8_Val AS tk8Value,
                       emp_ded.Tk9_Val AS tk9Value,
                       emp_ded.Tk10_Val AS tk10Value,
                       ded_class.[Description] AS deductionClass,
                       ded_type.Deduction_Type AS strdeductionType,
                       emp_type.Employee_Type_Id AS employeeTypeId,
                       NULL AS note,
                       NULL AS workStartDate,
                       NULL AS effectiveDate
                FROM #tmp_gross_lines tcg
                    INNER JOIN CapsPay.Tc_Timecard_Header tch
                        ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
                    INNER JOIN CapsPay.Pa_Batch pb
                        ON tch.Batch_Id = pb.Batch_Id
                           AND pb.Is_Deleted = 0
                    INNER JOIN CapsPay.Pr_Invoice inv
                        ON pb.Invoice_Id = inv.Invoice_Id
                           AND inv.Invoice_Group_Id = @P_Invoice_Group_Id
                           AND inv.Is_Deleted = 0
                    INNER JOIN CapsPay.Cl_Project proj
                        ON pb.Project_Id = proj.Project_Id
                           AND proj.Is_Deleted = 0
                    INNER JOIN CapsPay.Cl_Client cl
                        ON proj.Client_Id = cl.Client_Id
                           AND cl.Is_Deleted = 0

                    --INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                    --                                               AND tcd.is_deleted = 0
                    --INNER JOIN      #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
                    INNER JOIN CapsPay.Eo_Eor_Employee emp
                        ON tch.Eor_Employee_Id = emp.Eor_Employee_Id
                           AND cl.Eor_Id = emp.Eor_Id
                           AND emp.Is_Deleted = 0
                    INNER JOIN CapsPay.Eo_Eor_Employee_Master emp_m
                        ON emp_m.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
                           AND emp_m.Is_Deleted = 0
                    INNER JOIN CapsPay.Aa_Employee_Type emp_type
                        ON emp.Employee_Type_Id = emp_type.Employee_Type_Id
                           AND emp_type.Is_Deleted = 0
                    INNER JOIN CapsPay.Eo_Eor_Employee_Deduction emp_ded
                        ON emp.Eor_Employee_Id = emp_ded.Eor_Employee_Id
                           AND
                           (
                               COALESCE(emp_ded.Union_Local_Id, '') = ''
                               OR emp_ded.Union_Local_Id = tch.Union_Local_Id
                           )
                           AND COALESCE(emp_ded.Effective_Date, '2001-01-01') <= @P_Pay_Date
                           AND
                           (
                               COALESCE(emp_ded.Pay_Cycle, '') = ''
                               OR COALESCE(emp_ded.Pay_Cycle, '') = 'AP'
                               OR COALESCE(emp_ded.Pay_Cycle, '') = 'C'
                               OR COALESCE(emp_ded.Pay_Cycle, '') = 'PC'
                               OR COALESCE(emp_ded.Pay_Cycle, '') = COALESCE(
                                                                                IIF(ISNULL(tch.Pay_Freq, '') = '',
                                                                                    NULL,
                                                                                    tch.Pay_Freq),
                                                                                IIF(tch.Timecard_Type_Id = 5,
                                                                                    NULL,
                                                                                    proj.Pay_Frequency),
                                                                                emp.Pay_Frequency
                                                                            )
                           )
                           AND
                           (
                               (
                                   COALESCE(emp_ded.Client_Id, 0) = 0
                                   OR
                                   (
                                       emp_ded.Client_Id = cl.Client_Id
                                       AND emp_ded.Is_Restrict_To_Client_Parent = 0
                                   )
                               )
                               OR
                               (
                                   ISNULL(emp_ded.Client_Id, 0) = 0
                                   OR
                                   (
                                       emp_ded.Client_Id = ISNULL(cl.Client_Parent_Id, cl.Client_Id)
                                       AND emp_ded.Is_Restrict_To_Client_Parent = 1
                                   )
                               )
                           )
                           AND emp_ded.Is_Deleted = 0
                    INNER JOIN #tmp_eoremp_deds
                        ON emp.Eor_Employee_Id = #tmp_eoremp_deds.Eor_Employee_Id
                           AND tch.Timecard_Header_Id = #tmp_eoremp_deds.Timecard_header_id
                           AND emp_ded.Deduction_Type_Id = #tmp_eoremp_deds.Deduction_Type_Id
                           AND emp_ded.[Description] = #tmp_eoremp_deds.[Description]
                           AND COALESCE(emp_ded.Effective_Date, '2001-01-01') = #tmp_eoremp_deds.effective_date
                           AND #tmp_eoremp_deds.Eor_Employee_Deduction_Id = emp_ded.Eor_Employee_Deduction_Id
                    LEFT OUTER JOIN CapsPay.Pr_Invoice_Group ig
                        ON emp_ded.Invoice_Group_Id = ig.Invoice_Group_Id
                           AND ig.Is_Deleted = 0
                    INNER JOIN CapsPay.Pr_Deduction_Type ded_type
                        ON emp_ded.Deduction_Type_Id = ded_type.Deduction_Type_Id
                           AND
                           (
                               ded_type.Deduction_Type != 'RECB'
                               OR COALESCE(ig.Is_Sent_To_Accounting, 0) = 1
                           )
                           AND ded_type.Is_Deleted = 0
                           AND
                           (
                               ISNULL(ded_type.Is_AICP_401K, 0) = 0
                               OR
                               (
                                   ISNULL(ded_type.Is_AICP_401K, 0) = 1
                                   AND ISNULL(cl.Is_AICP_401K, 0) = 1
                               )
                           )
                    INNER JOIN CapsPay.Pr_Deduction_Class ded_class
                        ON ded_type.Deduction_Class_Id = ded_class.Deduction_Class_Id
                           AND ded_class.Is_Deleted = 0
                    LEFT OUTER JOIN CapsPay.Pr_Deduction_Limit ded_limit
                        ON ded_class.Symmetry_Tax_Id = ded_limit.Symmetry_Tax_Id
                           AND ded_limit.[Year] = YEAR(@P_Pay_Date)
                           AND ded_limit.Is_Deleted = 0
                    LEFT OUTER JOIN CapsPay.Tc_Timecard_Deduction one_ded
                        ON emp_ded.Eor_Employee_Deduction_Id = one_ded.Eor_Employee_Deduction_Id
                           AND tch.Timecard_Header_Id = one_ded.Timecard_Header_Id
                           AND one_ded.Update_Count != 0
                           AND one_ded.Is_Deleted = 0
                    LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
                        ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                           AND tcha.Is_Deleted = 0
                    LEFT OUTER JOIN CapsPay.Ax_Union_Local un
                        ON un.Union_Local_Id = emp_ded.Union_Local_Id
                           AND un.Is_Deleted = 0
                WHERE tch.Is_Deleted = 0
                      AND emp_ded.Is_Active = 1
                      AND ISNULL(tcha.Is_Negative_Adjustment, 0) = 0
                      AND one_ded.Eor_Employee_Deduction_Id IS NULL
                      AND
                      (
                          (COALESCE(
                                       emp_ded.Pay_Cycle,
                                       IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                       IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                       emp.Pay_Frequency
                                   ) = 'AP'
                          )
                          OR tch.Timecard_Header_Id IS NOT NULL
                      )
                -- GROUP BY emp.eor_employee_id, workPeriod, idTimecardHeader, zz_eoremp_deds.union_contract_id, emp_ded.eor_employee_deduction_id           
                -- 
                -- 
                UNION ALL
                -- 
                -- 
                SELECT DISTINCT
                       'UNION' AS deductionType,
                       tch.Timecard_Header_Id AS timecardHeaderId,
                       #tmp_union_deds.Union_Contract_Id AS contractUnionId,
                       emp.Eor_Employee_Id AS eorEmployeeId,
                       emp_m.SSN AS ssn,
                       CASE
                           WHEN COALESCE(ded_class.Symmetry_Tax_Id, 0) > 0 THEN
                               1
                           ELSE
                               0
                       END AS isPreTax,
                       COALESCE(ded_class.Symmetry_Tax_Id, 0) AS symmetryTaxId,
                       un_ded.Priority,
                       NULL AS eorEmployeeDeductionId,
                       un_ded.Union_Contract_Deduction_Id AS contractUnionDeductionId,
                       NULL AS batchDeductionId,
                       one_Ded.Timecard_Deduction_Id AS timecardDeductionId,
                       0 AS isOneTimeDeduction,
                       un_ded.Pr_Vendor_Id AS vendorId,
                       COALESCE(
                                   IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                   IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                   emp.Pay_Frequency
                               ) AS payFrequency,
                       emp_type.Employee_Type AS employeeType,
                       emp_type.Is_Symmetry_Nra AS isSymmetryNRA,
                       pb.Batch_Id AS batchId,
                       tch.Start_Of_Week AS startOfWeek,
                       CASE
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'D' THEN
                               Work_Period_D
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'W' THEN
                               Work_Period_W
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'BW' THEN
                               Work_Period_Bw
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'SM' THEN
                               Work_Period_Sm
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'M' THEN
                               Work_Period_M
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'Q' THEN
                               Work_Period_Q
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'SA' THEN
                               Work_Period_Sa
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'A' THEN
                               Work_Period_A
                           ELSE
                               Work_Period_W
                       END AS workPeriod,
                       MONTH(tch.Start_Of_Week) AS workMonth,
                       DATEPART(QUARTER, tch.Start_Of_Week) AS workQuarter,
                       CASE
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'D' THEN
                               Work_Period_D
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'W' THEN
                               Work_Period_W
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'BW' THEN
                               Work_Period_Bw
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'SM' THEN
                               Work_Period_Sm
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'M' THEN
                               Work_Period_M
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'Q' THEN
                               Work_Period_Q
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'SA' THEN
                               Work_Period_Sa
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'A' THEN
                               Work_Period_A
                           ELSE
                               Work_Period_W
                       END AS payPeriod,
                       MONTH(pb.Pay_Date) AS payMonth,
                       DATEPART(QUARTER, pb.Pay_Date) AS payQuarter,
                       COALESCE(ded_type.Deduction_Type_Id, -2) AS deductionTypeId,
                       COALESCE(ded_type.[Description], '') AS description,
                       COALESCE(un_ded.Calc_By, '') AS calculateBy,
                       COALESCE(un_ded.Calc_On, '') AS calcOn,
                       0.00 AS calculateOn,
                       COALESCE(un_ded.Calc_Rate, 0) AS calculateRate,
                       CASE
                           WHEN un_ded.Cap_Lifetime_Amt IS NOT NULL
                                AND un_ded.Cap_Lifetime_Amt > 0
                                AND
                                (
                                    un_ded.Cap_Lifetime_Amt < COALESCE(ded_type.Cap_Lifetime_Amt, 999999)
                                    OR COALESCE(ded_type.Cap_Lifetime_Amt, 0) = 0
                                ) THEN
                               un_ded.Cap_Lifetime_Amt
                           ELSE
                               COALESCE(ded_type.Cap_Lifetime_Amt, 0)
                       END AS capLifetimeAmount,
                       CASE
                           WHEN un_ded.Cap_Ytd_Amt IS NOT NULL
                                AND un_ded.Cap_Ytd_Amt > 0
                                AND
                                (
                                    un_ded.Cap_Ytd_Amt <= COALESCE(ded_type.Cap_Ytd_Amt, 9999999)
                                    OR COALESCE(ded_type.Cap_Ytd_Amt, 0) = 0
                                )
                                AND
                                (
                                    un_ded.Cap_Ytd_Amt <= COALESCE(ded_limit.Ytd_Limit, 999999)
                                    OR COALESCE(ded_limit.Ytd_Limit, 999999) = 0
                                ) THEN
                               un_ded.Cap_Ytd_Amt
                           WHEN ded_type.Cap_Ytd_Amt IS NOT NULL
                                AND ded_type.Cap_Ytd_Amt > 0
                                AND ded_type.Cap_Ytd_Amt <= COALESCE(ded_limit.Ytd_Limit, 999999) THEN
                               ded_type.Cap_Ytd_Amt
                           ELSE
                               COALESCE(ded_limit.Ytd_Limit, 0)
                       END AS capYtdAmount,
                       CASE
                           WHEN un_ded.Cap_Work_Period_Amt IS NOT NULL
                                AND un_ded.Cap_Work_Period_Amt > 0
                                AND un_ded.Cap_Work_Period_Amt > COALESCE(ded_type.Cap_Work_Period_Amt, 0) THEN
                               un_ded.Cap_Work_Period_Amt
                           ELSE
                               COALESCE(ded_type.Cap_Work_Period_Amt, 0)
                       END AS capWorkPeriodAmount,
                       CASE
                           WHEN un_ded.Cap_Month_Amt IS NOT NULL
                                AND un_ded.Cap_Month_Amt > 0
                                AND un_ded.Cap_Month_Amt > COALESCE(ded_type.Cap_Month_Amt, 0) THEN
                               un_ded.Cap_Month_Amt
                           ELSE
                               COALESCE(ded_type.Cap_Month_Amt, 0)
                       END AS capMonthAmount,
                       CASE
                           WHEN un_ded.Cap_Check_Amt IS NOT NULL
                                AND un_ded.Cap_Check_Amt > 0
                                AND un_ded.Cap_Check_Amt > COALESCE(ded_type.Cap_Check_Amt, 0) THEN
                               un_ded.Cap_Check_Amt
                           ELSE
                               COALESCE(ded_type.Cap_Check_Amt, 0)
                       END AS capCheckAmount,
                       COALESCE(un_ded.Is_Zero_Net, 0) AS isZeroNet,
                       0 AS isNotTaken,
                       COALESCE(un_ded.Emp_Match_Pct, 0) AS employeeMatchPercent,
                       COALESCE(un_ded.Emp_Match_Amt, 0) AS employeeMatchAmount,
                       COALESCE(un_ded.Is_Active, 0) AS isActive,
                       COALESCE(un_ded.Inactive_Reason, '') AS inActiveReason,
                       CASE
                           WHEN DATEDIFF(YEAR, COALESCE(emp_m.Birth_Date, GETDATE()), @P_Pay_Date) >= COALESCE(
                                                                                                                  ded_limit.Min_Age_For_Top_Up,
                                                                                                                  999
                                                                                                              )
                                AND un_ded.Cap_Ytd_Catchup_Amt IS NOT NULL
                                AND un_ded.Cap_Ytd_Catchup_Amt > 0
                                AND un_ded.Cap_Ytd_Catchup_Amt <= COALESCE(ded_limit.Top_Up_Limit, 999999) THEN
                               un_ded.Cap_Ytd_Catchup_Amt
                           WHEN DATEDIFF(YEAR, COALESCE(emp_m.Birth_Date, GETDATE()), @P_Pay_Date) >= COALESCE(
                                                                                                                  ded_limit.Min_Age_For_Top_Up,
                                                                                                                  999
                                                                                                              ) THEN
                               COALESCE(ded_limit.Top_Up_Limit, 0)
                           ELSE
                               0
                       END AS topUpLimit,
                       COALESCE(un_ded.Net_Check_Min, 0) AS netCheckMin,
                       COALESCE(un_ded.Pay_Cycle, 'W') AS payCycle,
                       ded_type.Is_Billable_Deduction AS isBillableDeduction,
                       unionLoc.Union_Id AS unionId,
                       CASE
                           WHEN un_ded.Union_Contract_Deduction_Id IS NOT NULL THEN
                               COALESCE(un_ded.Is_Exclude_Vac, 0)
                           ELSE
                               0
                       END AS isExcludeVacation,
                       CASE
                           WHEN un_ded.Union_Contract_Deduction_Id IS NOT NULL THEN
                               COALESCE(un_ded.Is_Exclude_Hol, 0)
                           ELSE
                               0
                       END AS isExcludeHoliday,
                       NULL AS tk1Value,
                       NULL AS tk2Value,
                       NULL AS tk3Value,
                       NULL AS tk4Value,
                       NULL AS tk5Value,
                       NULL AS tk6Value,
                       NULL AS tk7Value,
                       NULL AS tk8Value,
                       NULL AS tk9Value,
                       NULL AS tk10Value,
                       ded_class.[Description] AS deductionClass,
                       ded_type.Deduction_Type AS strdeductionType,
                       emp_type.Employee_Type_Id AS employeeTypeId,
                       NULL AS note,
                       #tmp_union_deds.work_start_date AS workStartDate,
                       un_ded.Effective_Date AS effectiveDate
                FROM #tmp_gross_lines tcg
                    INNER JOIN CapsPay.Tc_Timecard_Header tch
                        ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
                    INNER JOIN CapsPay.Pa_Batch pb
                        ON tch.Batch_Id = pb.Batch_Id
                           AND pb.Is_Deleted = 0
                    INNER JOIN CapsPay.Pr_Invoice inv
                        ON pb.Invoice_Id = inv.Invoice_Id
                           AND inv.Invoice_Group_Id = @P_Invoice_Group_Id
                           AND inv.Is_Deleted = 0
                    INNER JOIN CapsPay.Cl_Project proj
                        ON pb.Project_Id = proj.Project_Id
                           AND proj.Is_Deleted = 0
                    INNER JOIN CapsPay.Cl_Client cl
                        ON proj.Client_Id = cl.Client_Id
                           AND cl.Is_Deleted = 0
                    --LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                    --                                                              AND tcha.is_deleted = 0
                    --INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                    --                                               AND tcd.is_deleted = 0
                    --   INNER JOIN      #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
                    INNER JOIN CapsPay.Em_Project_Employee proj_emp
                        ON ISNULL(tcg.project_employee_id, tch.Project_Employee_Id) = proj_emp.Project_Employee_Id
                           AND proj_emp.Is_Deleted = 0
                    INNER JOIN CapsPay.Eo_Eor_Employee emp
                        ON tch.Eor_Employee_Id = emp.Eor_Employee_Id
                           AND cl.Eor_Id = emp.Eor_Id
                           AND emp.Is_Deleted = 0
                    INNER JOIN CapsPay.Eo_Eor_Employee_Master emp_m
                        ON emp_m.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
                           AND emp_m.Is_Deleted = 0
                    INNER JOIN CapsPay.Aa_Employee_Type emp_type
                        ON emp.Employee_Type_Id = emp_type.Employee_Type_Id
                           AND emp_type.Is_Deleted = 0
                    INNER JOIN CapsPay.Hg_Union_Contract_Deduction un_ded
                        ON proj_emp.Union_Contract_Id = un_ded.Union_Contract_Id
                           -- AND COALESCE(un_ded.effective_date, '2001-01-01') <= @Pay_Date 
                           AND
                           (
                               COALESCE(un_ded.Pay_Cycle, '') = ''
                               OR COALESCE(un_ded.Pay_Cycle, '') = 'AP'
                               OR COALESCE(un_ded.Pay_Cycle, '') = 'C'
                               OR COALESCE(un_ded.Pay_Cycle, '') = 'PC'
                               OR COALESCE(un_ded.Pay_Cycle, '') = COALESCE(
                                                                               IIF(ISNULL(tch.Pay_Freq, '') = '',
                                                                                   NULL,
                                                                                   tch.Pay_Freq),
                                                                               IIF(tch.Timecard_Type_Id = 5,
                                                                                   NULL,
                                                                                   proj.Pay_Frequency),
                                                                               emp.Pay_Frequency
                                                                           )
                           )
                           AND un_ded.Is_Active = 1
                           AND un_ded.Is_Deleted = 0
                    INNER JOIN #tmp_union_deds
                        ON emp.Eor_Employee_Id = #tmp_union_deds.Eor_Employee_Id
                           AND tch.Timecard_Header_Id = #tmp_union_deds.Timecard_Header_Id
                           AND un_ded.Union_Contract_Id = #tmp_union_deds.Union_Contract_Id
                           AND un_ded.Deduction_Type_Id = #tmp_union_deds.Deduction_Type_Id
                           AND un_ded.Effective_Date = #tmp_union_deds.effective_date
                    INNER JOIN CapsPay.Hg_Union_Contract un_cont
                        ON un_ded.Union_Contract_Id = un_cont.Union_Contract_Id
                           AND ISNULL(tcg.Contract_Id, tch.Contract_Id) = un_cont.Contract_Id
                           AND un_cont.Is_Deleted = 0
                    INNER JOIN CapsPay.Ax_Union_Local unionLoc
                        ON un_cont.Union_Local_Id = unionLoc.Union_Local_Id
                           AND unionLoc.Is_Deleted = 0
                    INNER JOIN CapsPay.Pr_Deduction_Type ded_type
                        ON un_ded.Deduction_Type_Id = ded_type.Deduction_Type_Id
                           AND ded_type.Is_Deleted = 0
                    INNER JOIN CapsPay.Pr_Deduction_Class ded_class
                        ON ded_type.Deduction_Class_Id = ded_class.Deduction_Class_Id
                           AND ded_class.Is_Deleted = 0
                    LEFT OUTER JOIN CapsPay.Pr_Deduction_Limit ded_limit
                        ON ded_class.Symmetry_Tax_Id = ded_limit.Symmetry_Tax_Id
                           AND ded_limit.[Year] = YEAR(@P_Pay_Date)
                           AND ded_limit.Is_Deleted = 0
                    LEFT OUTER JOIN CapsPay.Tc_Timecard_Deduction one_Ded
                        ON un_ded.Union_Contract_Deduction_Id = one_Ded.Union_Contract_Deduction_Id
                           AND tch.Timecard_Header_Id = one_Ded.Timecard_Header_Id
                           AND one_Ded.Update_Count != 0
                           AND one_Ded.Is_Deleted = 0
                    LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
                        ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                           AND tcha.Is_Deleted = 0
                WHERE tch.Is_Deleted = 0
                      AND un_ded.Is_Active = 1
                      AND ISNULL(tcha.Is_Negative_Adjustment, 0) = 0
                      AND one_Ded.Union_Contract_Deduction_Id IS NULL
                -- 
                -- 
                UNION ALL
                -- 
                -- 
                SELECT DISTINCT
                       'BATCH' AS deductionType,
                       tch.Timecard_Header_Id AS timecardHeaderId,
                       --  un_cont.union_contract_id,
                       0 AS contractUnionId,
                       emp.Eor_Employee_Id AS eorEmployeeId,
                       emp_m.SSN AS ssn,
                       CASE
                           WHEN COALESCE(ded_class.Symmetry_Tax_Id, 0) > 0 THEN
                               1
                           ELSE
                               0
                       END AS isPreTax,
                       COALESCE(ded_class.Symmetry_Tax_Id, 0) AS symmetryTaxId,
                       90 AS priority,
                       NULL AS eorEmployeeDeductionId,
                       NULL AS contractUnionDeductionId,
                       pb_ded.Batch_Deduction_Id AS batchDeductionId,
                       one_ded.Timecard_Deduction_Id AS timecardDeductionId,
                       0 AS isOneTimeDeduction,
                       pb_ded.Pr_Vendor_Id AS vendorId,
                       COALESCE(
                                   IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                   IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                   emp.Pay_Frequency
                               ) AS payFrequency,
                       emp_type.Employee_Type AS employeeType,
                       emp_type.Is_Symmetry_Nra AS isSymmetryNRA,
                       pb.Batch_Id AS batchId,
                       tch.Start_Of_Week AS startOfWeek,
                       CASE
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'D' THEN
                               Work_Period_D
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'W' THEN
                               Work_Period_W
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'BW' THEN
                               Work_Period_Bw
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'SM' THEN
                               Work_Period_Sm
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'M' THEN
                               Work_Period_M
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'Q' THEN
                               Work_Period_Q
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'SA' THEN
                               Work_Period_Sa
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'A' THEN
                               Work_Period_A
                           ELSE
                               Work_Period_W
                       END AS workPeriod,
                       MONTH(tch.Start_Of_Week) AS workMonth,
                       DATEPART(QUARTER, tch.Start_Of_Week) AS workQuarter,
                       CASE
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'D' THEN
                               Work_Period_D
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'W' THEN
                               Work_Period_W
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'BW' THEN
                               Work_Period_Bw
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'SM' THEN
                               Work_Period_Sm
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'M' THEN
                               Work_Period_M
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'Q' THEN
                               Work_Period_Q
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'SA' THEN
                               Work_Period_Sa
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'A' THEN
                               Work_Period_A
                           ELSE
                               Work_Period_W
                       END AS payPeriod,
                       MONTH(pb.Pay_Date) AS payMonth,
                       DATEPART(QUARTER, pb.Pay_Date) AS payQuarter,
                       COALESCE(ded_type.Deduction_Type_Id, -2) AS deductionTypeId,
                       COALESCE(ded_type.[Description], '') AS description,
                       COALESCE(pb_ded.Calc_By, '') AS calculateBy,
                       COALESCE(ded_type.Calc_On, '') AS calcOn,
                       0.00 AS calculateOn,
                       COALESCE(pb_ded.Calc_Rate, 0) AS calculateRate,
                       COALESCE(ded_type.Cap_Lifetime_Amt, 0) AS capLifetimeAmount,
                       CASE
                           WHEN ded_type.Cap_Ytd_Amt IS NOT NULL
                                AND ded_type.Cap_Ytd_Amt > 0
                                AND ded_type.Cap_Ytd_Amt <= COALESCE(ded_limit.Ytd_Limit, 999999) THEN
                               ded_type.Cap_Ytd_Amt
                           ELSE
                               COALESCE(ded_limit.Ytd_Limit, 0)
                       END AS capYtdAmount,
                       COALESCE(ded_type.Cap_Work_Period_Amt, 0) AS capWorkPeriodAmount,
                       COALESCE(ded_type.Cap_Month_Amt, 0) AS capMonthAmount,
                       COALESCE(ded_type.Cap_Check_Amt, 0) AS capCheckAmount,
                       0 AS isZeroNet,
                       0 AS isNotTaken,
                       0 AS employeeMatchPercent,
                       0 AS employeeMatchAmount,
                       1 AS isActive,
                       '' AS inActiveReason,
                       CASE
                           WHEN DATEDIFF(YEAR, COALESCE(emp_m.Birth_Date, GETDATE()), @P_Pay_Date) >= COALESCE(
                                                                                                                  ded_limit.Min_Age_For_Top_Up,
                                                                                                                  999
                                                                                                              ) THEN
                               COALESCE(ded_limit.Top_Up_Limit, 0)
                           ELSE
                               0
                       END AS topUpLimit,
                       0 AS netCheckMin,
                       'BD' AS payCycle,
                       ded_type.Is_Billable_Deduction AS isBillableDeduction,
                       '' AS unionId,
                       0 isExcludeVacation,
                       0 isExcludeHoliday,
                       pb_ded.Tk1_Val AS tk1Value,
                       pb_ded.Tk2_Val AS tk2Value,
                       pb_ded.Tk3_Val AS tk3Value,
                       pb_ded.Tk4_Val AS tk4Value,
                       pb_ded.Tk5_Val AS tk5Value,
                       pb_ded.Tk6_Val AS tk6Value,
                       pb_ded.Tk7_Val AS tk7Value,
                       pb_ded.Tk8_Val AS tk8Value,
                       pb_ded.Tk9_Val AS tk9Value,
                       pb_ded.Tk10_Val AS tk10Value,
                       ded_class.[Description] AS deductionClass,
                       ded_type.Deduction_Type AS strdeductionType,
                       emp_type.Employee_Type_Id AS employeeTypeId,
                       NULL AS note,
                       NULL AS workStartDate,
                       NULL AS effectiveDate
                FROM #tmp_gross_lines tcg
                    INNER JOIN CapsPay.Tc_Timecard_Header tch
                        ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
                    INNER JOIN CapsPay.Pa_Batch pb
                        ON tch.Batch_Id = pb.Batch_Id
                           AND pb.Is_Deleted = 0
                    INNER JOIN CapsPay.Pr_Invoice inv
                        ON pb.Invoice_Id = inv.Invoice_Id
                           AND inv.Invoice_Group_Id = @P_Invoice_Group_Id
                           AND inv.Is_Deleted = 0
                    INNER JOIN CapsPay.Cl_Project proj
                        ON pb.Project_Id = proj.Project_Id
                           AND proj.Is_Deleted = 0
                    INNER JOIN CapsPay.Cl_Client cl
                        ON proj.Client_Id = cl.Client_Id
                           AND cl.Is_Deleted = 0
                    --LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                    --                                                              AND tcha.is_deleted = 0
                    --INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                    --                                               AND tcd.is_deleted = 0
                    --   INNER JOIN      #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
                    INNER JOIN CapsPay.Hg_Union_Contract un_cont
                        ON ISNULL(tcg.Contract_Id, tch.Contract_Id) = un_cont.Contract_Id
                           AND ISNULL(tcg.Union_Local_Id, tch.Union_Local_Id) = un_cont.Union_Local_Id
                           AND un_cont.Is_Deleted = 0
                    INNER JOIN CapsPay.Eo_Eor_Employee emp
                        ON tch.Eor_Employee_Id = emp.Eor_Employee_Id
                           AND cl.Eor_Id = emp.Eor_Id
                           AND emp.Is_Deleted = 0
                    INNER JOIN CapsPay.Eo_Eor_Employee_Master emp_m
                        ON emp_m.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
                           AND emp_m.Is_Deleted = 0
                    INNER JOIN CapsPay.Aa_Employee_Type emp_type
                        ON emp.Employee_Type_Id = emp_type.Employee_Type_Id
                           AND emp_type.Is_Deleted = 0
                    INNER JOIN CapsPay.Pa_Batch_Deduction pb_ded
                        ON pb_ded.Batch_Id = pb.Batch_Id
                           AND pb_ded.Is_Deleted = 0
                    INNER JOIN CapsPay.Pr_Deduction_Type ded_type
                        ON pb_ded.Deduction_Type_Id = ded_type.Deduction_Type_Id
                           AND ded_type.Is_Deleted = 0
                    INNER JOIN CapsPay.Pr_Deduction_Class ded_class
                        ON ded_type.Deduction_Class_Id = ded_class.Deduction_Class_Id
                           AND ded_class.Is_Deleted = 0
                    LEFT OUTER JOIN CapsPay.Pr_Deduction_Limit ded_limit
                        ON ded_class.Symmetry_Tax_Id = ded_limit.Symmetry_Tax_Id
                           AND ded_limit.Year = YEAR(@P_Pay_Date)
                           AND ded_limit.Is_Deleted = 0
                    LEFT OUTER JOIN CapsPay.Tc_Timecard_Deduction one_ded
                        ON pb_ded.Batch_Deduction_Id = one_ded.Batch_Deduction_Id
                           AND tch.Timecard_Header_Id = one_ded.Timecard_Header_Id
                           AND one_ded.Update_Count != 0
                           AND one_ded.Is_Deleted = 0
                    LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
                        ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                           AND tcha.Is_Deleted = 0
                WHERE tch.Is_Deleted = 0
                      AND ISNULL(tcha.Is_Negative_Adjustment, 0) = 0
                      AND one_ded.Batch_Deduction_Id IS NULL
                -- 
                -- 
                UNION ALL
                -- 
                -- 
                SELECT DISTINCT
                       '1-TIME' AS deductionType,
                       tch.Timecard_Header_Id AS timecardHeaderId,
                       --  un_cont.union_contract_id,
                       0 AS contractUnionId,
                       emp.Eor_Employee_Id AS eorEmployeeId,
                       emp_m.SSN AS ssn,
                       CASE
                           WHEN COALESCE(ded_class.Symmetry_Tax_Id, 0) > 0 THEN
                               1
                           ELSE
                               0
                       END AS isPreTax,
                       COALESCE(ded_class.Symmetry_Tax_Id, 0) AS symmetryTaxId,
                       CASE
                           WHEN one_Ded.Is_Zero_Net = 0 THEN
                               0
                           ELSE
                               99
                       END AS priority,
                       one_Ded.Eor_Employee_Deduction_Id AS eorEmployeeDeductionId,
                       one_Ded.Union_Contract_Deduction_Id AS contractUnionDeductionId,
                       one_Ded.Batch_Deduction_Id AS batchDeductionId,
                       one_Ded.Timecard_Deduction_Id AS timecardDeductionId,
                       Is_One_Time_Deduction AS isOneTimeDeduction,
                       one_Ded.Pr_Vendor_Id AS vendorId,
                       COALESCE(
                                   IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                   IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                   emp.Pay_Frequency
                               ) AS payFrequency,
                       emp_type.Employee_Type AS employeeType,
                       emp_type.Is_Symmetry_Nra AS symmetryNRA,
                       pb.Batch_Id AS batchId,
                       tch.Start_Of_Week AS startOfWeek,
                       CASE
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'D' THEN
                               Work_Period_D
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'W' THEN
                               Work_Period_W
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'BW' THEN
                               Work_Period_Bw
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'SM' THEN
                               Work_Period_Sm
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'M' THEN
                               Work_Period_M
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'Q' THEN
                               Work_Period_Q
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'SA' THEN
                               Work_Period_Sa
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'A' THEN
                               Work_Period_A
                           ELSE
                               Work_Period_W
                       END AS workPeriod,
                       MONTH(tch.Start_Of_Week) AS workMonth,
                       DATEPART(QUARTER, tch.Start_Of_Week) AS workQuarter,
                       CASE
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'D' THEN
                               Work_Period_D
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'W' THEN
                               Work_Period_W
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'BW' THEN
                               Work_Period_Bw
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'SM' THEN
                               Work_Period_Sm
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'M' THEN
                               Work_Period_M
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'Q' THEN
                               Work_Period_Q
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'SA' THEN
                               Work_Period_Sa
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                            emp.Pay_Frequency
                                        ) = 'A' THEN
                               Work_Period_A
                           ELSE
                               Work_Period_W
                       END AS payPeriod,
                       MONTH(pb.Pay_Date) AS payMonth,
                       DATEPART(QUARTER, pb.Pay_Date) AS payQuarter,
                       COALESCE(ded_type.Deduction_Type_Id, -2) AS deductionTypeId,
                       COALESCE(ded_type.[Description], '') AS description,
                       COALESCE(one_Ded.Calc_By, '') AS calculateBy,
                       CASE
                           WHEN eor_ded.Eor_Employee_Deduction_Id IS NOT NULL THEN
                               eor_ded.Calc_On
                           WHEN un_ded.Union_Contract_Deduction_Id IS NOT NULL THEN
                               un_ded.Calc_On
                           WHEN pb_ded.Batch_Deduction_Id IS NOT NULL THEN
                               ded_type.Calc_On
                           ELSE
                               ded_type.Calc_On
                       END AS calcOn,
                       COALESCE(one_Ded.Amount_Calculated_On, 0) AS calculateOn,
                       COALESCE(one_Ded.Calc_Rate, 0) AS calculateRate,
                       CASE
                           WHEN eor_ded.Eor_Employee_Deduction_Id IS NOT NULL THEN
                               CASE
                                   WHEN eor_ded.Cap_Lifetime_Amt IS NOT NULL
                                        AND eor_ded.Cap_Lifetime_Amt > 0
                                        AND eor_ded.Cap_Lifetime_Amt < CASE
                                                                           WHEN ded_type.Cap_Lifetime_Amt > 0 THEN
                                                                               ded_type.Cap_Lifetime_Amt
                                                                           ELSE
                                                                               999999
                                                                       END THEN
                                       eor_ded.Cap_Lifetime_Amt
                                   ELSE
                                       COALESCE(ded_type.Cap_Lifetime_Amt, 0)
                               END
                           WHEN un_ded.Union_Contract_Deduction_Id IS NOT NULL THEN
                               CASE
                                   WHEN un_ded.Cap_Lifetime_Amt IS NOT NULL
                                        AND un_ded.Cap_Lifetime_Amt > 0
                                        AND un_ded.Cap_Lifetime_Amt < CASE
                                                                          WHEN ded_type.Cap_Lifetime_Amt > 0 THEN
                                                                              ded_type.Cap_Lifetime_Amt
                                                                          ELSE
                                                                              999999
                                                                      END THEN
                                       un_ded.Cap_Lifetime_Amt
                                   ELSE
                                       COALESCE(ded_type.Cap_Lifetime_Amt, 0)
                               END
                           ELSE
                               ded_type.Cap_Lifetime_Amt
                       END AS capLifetimeAmount,
                       CASE
                           WHEN eor_ded.Eor_Employee_Deduction_Id IS NOT NULL THEN
                               CASE
                                   WHEN ded_type.Cap_Ytd_Amt IS NOT NULL
                                        AND ded_type.Cap_Ytd_Amt > 0
                                        AND ded_type.Cap_Ytd_Amt <= COALESCE(ded_Limit.Ytd_Limit, 999999) THEN
                                       ded_type.Cap_Ytd_Amt
                                   WHEN eor_ded.Cap_Ytd_Amt IS NOT NULL
                                        AND eor_ded.Cap_Ytd_Amt > 0
                                        AND eor_ded.Cap_Ytd_Amt <= CASE
                                                                       WHEN ded_type.Cap_Ytd_Amt > 0 THEN
                                                                           ded_type.Cap_Ytd_Amt
                                                                       ELSE
                                                                           999999
                                                                   END
                                        AND eor_ded.Cap_Ytd_Amt <= COALESCE(ded_Limit.Ytd_Limit, 999999) THEN
                                       eor_ded.Cap_Ytd_Amt
                                   ELSE
                                       COALESCE(ded_Limit.Ytd_Limit, 0)
                               END
                           WHEN un_ded.Union_Contract_Deduction_Id IS NOT NULL THEN
                               CASE
                                   WHEN un_ded.Cap_Ytd_Amt IS NOT NULL
                                        AND un_ded.Cap_Ytd_Amt > 0
                                        AND un_ded.Cap_Ytd_Amt <= CASE
                                                                      WHEN ded_type.Cap_Ytd_Amt > 0 THEN
                                                                          ded_type.Cap_Ytd_Amt
                                                                      ELSE
                                                                          999999
                                                                  END
                                        AND un_ded.Cap_Ytd_Amt <= COALESCE(ded_Limit.Ytd_Limit, 999999) THEN
                                       un_ded.Cap_Ytd_Amt
                                   WHEN ded_type.Cap_Ytd_Amt IS NOT NULL
                                        AND ded_type.Cap_Ytd_Amt > 0
                                        AND ded_type.Cap_Ytd_Amt <= COALESCE(ded_Limit.Ytd_Limit, 999999) THEN
                                       ded_type.Cap_Ytd_Amt
                                   ELSE
                                       COALESCE(ded_Limit.Ytd_Limit, 0)
                               END
                           ELSE
                               CASE
                                   WHEN ded_type.Cap_Ytd_Amt IS NOT NULL
                                        AND ded_type.Cap_Ytd_Amt > 0
                                        AND ded_type.Cap_Ytd_Amt <= COALESCE(ded_Limit.Ytd_Limit, 999999) THEN
                                       ded_type.Cap_Ytd_Amt
                                   ELSE
                                       COALESCE(ded_Limit.Ytd_Limit, 0)
                               END
                       END AS capYtdAmount,
                       CASE
                           WHEN eor_ded.Eor_Employee_Deduction_Id IS NOT NULL THEN
                               CASE
                                   WHEN eor_ded.Cap_Work_Period_Amt IS NOT NULL
                                        AND eor_ded.Cap_Work_Period_Amt > 0
                                        AND eor_ded.Cap_Work_Period_Amt < CASE
                                                                              WHEN ded_type.Cap_Work_Period_Amt > 0 THEN
                                                                                  ded_type.Cap_Work_Period_Amt
                                                                              ELSE
                                                                                  999999
                                                                          END THEN

                                           emp_ded.cap_check_amt
                                         ELSE
                                           COALESCE(ded_type.cap_check_amt, 0)
                                       END AS capCheckAmount,
                                       COALESCE(emp_ded.is_zero_net, 0) AS isZeroNet,
                                       0 AS isNotTaken,
                                       COALESCE(emp_ded.emp_match_pct, 0) AS employeeMatchPercent,
                                       COALESCE(emp_ded.emp_match_amt, 0) AS employeeMatchAmount,
                                       COALESCE(emp_ded.is_active, 0) AS isActive,
                                       COALESCE(emp_ded.inactive_reason, '') AS inActiveReason,
                                       CASE
                                         WHEN DATEDIFF(YEAR, COALESCE(emp_m.birth_date, GETDATE()), @P_Pay_Date) >= COALESCE(ded_Limit.min_age_for_top_up, 999)
                                              AND emp_ded.cap_ytd_catchup_amt IS NOT NULL
                                              AND emp_ded.cap_ytd_catchup_amt > 0
                                              AND emp_ded.cap_ytd_catchup_amt <= COALESCE(ded_Limit.top_up_limit, 999999) THEN
                                           emp_ded.cap_ytd_catchup_amt
                                         WHEN DATEDIFF(YEAR, COALESCE(emp_m.birth_date, GETDATE()), @P_Pay_Date) >= COALESCE(ded_Limit.min_age_for_top_up, 999) THEN
                                           COALESCE(ded_Limit.top_up_limit, 0)
                                         ELSE
                                           0
                                       END AS topUpLimit,
                                       COALESCE(emp_ded.net_check_min, 0) AS netCheckMin,
                                       COALESCE(emp_ded.pay_cycle, IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) AS payCycle,
                                       ded_type.is_billable_deduction AS isBillableDeduction,
                                       COALESCE(un.union_id, '') AS unionId,
                                       0 isExcludeVacation,
                                       0 isExcludeHoliday,
                                       emp_ded.tk1_val AS tk1Value,
                                       emp_ded.tk2_val AS tk2Value,
                                       emp_ded.tk3_val AS tk3Value,
                                       emp_ded.tk4_val AS tk4Value,
                                       emp_ded.tk5_val AS tk5Value,
                                       emp_ded.tk6_val AS tk6Value,
                                       emp_ded.tk7_val AS tk7Value,
                                       emp_ded.tk8_val AS tk8Value,
                                       emp_ded.tk9_val AS tk9Value,
                                       emp_ded.tk10_val AS tk10Value,
                                       ded_class.[description] AS deductionClass,
                                       ded_type.deduction_type AS strdeductionType,
                                       emp_type.employee_type_id AS employeeTypeId,
                                       NULL AS note,
                                       NULL AS workStartDate,
                                       NULL AS effectiveDate,
									   emp_ded.Wire_Template_Id AS wireTemplateId
                       FROM            Capspay.Tc_Timecard_Header tch
                       INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                              AND pb.is_deleted = 0
                       INNER JOIN      Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                                                 AND inv.invoice_group_id = @P_Invoice_Group_Id
                                                                 AND inv.is_deleted = 0
                       INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                                  AND proj.is_deleted = 0
                       INNER JOIN      Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                               AND cl.is_deleted = 0
                       LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                                     AND tcha.is_deleted = 0
                       --INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                       --                                               AND tcd.is_deleted = 0
                       INNER JOIN      #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
                       INNER JOIN      Capspay.Eo_Eor_Employee emp ON tch.eor_employee_id = emp.eor_employee_id
                                                                      AND cl.eor_id = emp.eor_id
                                                                      AND emp.is_deleted = 0
                       INNER JOIN      Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                               AND emp_m.is_deleted = 0
                       INNER JOIN      Capspay.Aa_Employee_Type emp_type ON emp.employee_type_id = emp_type.employee_type_id
                                                                            AND emp_type.is_deleted = 0
                       INNER JOIN      Capspay.Eo_Eor_Employee_Deduction emp_ded ON emp.eor_employee_id = emp_ded.eor_employee_id
                                                                                    AND (COALESCE(emp_ded.union_local_id, '') = ''
                                                                                          OR emp_ded.union_local_id = tch.union_local_id)
                                                                                    AND COALESCE(emp_ded.effective_date, '2001-01-01') <= @P_Pay_Date
                                                                                    AND (COALESCE(emp_ded.pay_cycle, '') = ''
                                                                                          OR COALESCE(emp_ded.pay_cycle, '') = 'AP'
                                                                                          OR COALESCE(emp_ded.pay_cycle, '') = 'C'
                                                                                          OR COALESCE(emp_ded.pay_cycle, '') = 'PC'
                                                                                          OR COALESCE(emp_ded.pay_cycle, '') = COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency))
                                                                                    AND ((COALESCE(emp_ded.client_id, 0) = 0
                                                                                           OR (emp_ded.client_id = cl.client_id
                                                                                               AND emp_ded.is_restrict_to_client_parent = 0))
                                                                                          OR (isnull(emp_ded.client_id, 0) = 0
                                                                                               OR (emp_ded.client_id = isnull(cl.client_parent_id, cl.client_id)
                                                                                                   AND emp_ded.is_restrict_to_client_parent = 1)))
                                                                                    AND emp_ded.is_deleted = 0
                       LEFT OUTER JOIN Capspay.Ax_Union_Local un ON un.union_local_id = emp_ded.union_local_id
                                                                    AND un.is_deleted = 0
                       INNER JOIN      #tmp_eoremp_deds ON emp.eor_employee_id = #tmp_Eoremp_Deds.eor_employee_id
                                                           AND tch.timecard_header_id = #tmp_Eoremp_Deds.timecard_header_id
                                                           AND emp_ded.deduction_type_id = #tmp_Eoremp_Deds.deduction_type_id
                                                           AND emp_ded.[description] = #tmp_Eoremp_Deds.[description]
                                                           AND COALESCE(emp_ded.effective_date, '2001-01-01') = #tmp_Eoremp_Deds.effective_date
                                                           AND #tmp_Eoremp_Deds.eor_employee_deduction_id = emp_ded.eor_employee_deduction_id
                       LEFT OUTER JOIN Capspay.Pr_Invoice_Group ig ON emp_ded.invoice_group_id = ig.invoice_group_id
                                                                      AND ig.is_deleted = 0
                       INNER JOIN      Capspay.Pr_Deduction_Type ded_type ON emp_ded.deduction_type_id = ded_type.deduction_type_id
                                                                             AND (ded_type.deduction_type != 'RECB'
                                                                                   OR COALESCE(ig.is_sent_to_accounting, 0) = 1)
                                                                             AND ded_type.is_deleted = 0
																			 AND (ISNULL(ded_type.Is_AICP_401K,0)=0 OR ( ISNULL(ded_type.Is_AICP_401K,0)=1 
																			 AND ISNULL(cl.Is_AICP_401K,0)=1))
                       INNER JOIN      Capspay.Pr_Deduction_Class ded_class ON ded_type.deduction_class_id = ded_class.deduction_class_id
                                                                               AND ded_class.is_deleted = 0
                       LEFT OUTER JOIN Capspay.Pr_Deduction_Limit ded_limit ON ded_class.symmetry_tax_id = ded_Limit.symmetry_tax_id
                                                                               AND ded_Limit.[year] = YEAR(@P_Pay_Date)
                                                                               AND ded_Limit.is_deleted = 0
                       LEFT OUTER JOIN Capspay.Tc_Timecard_Deduction one_ded ON emp_ded.eor_employee_deduction_id = one_Ded.eor_employee_deduction_id
                                                                                AND tch.timecard_header_id = one_Ded.timecard_header_id
                                                                                AND one_Ded.update_count != 0
                                                                                AND one_Ded.is_deleted = 0
                       WHERE           tch.is_deleted = 0
                                       AND emp_ded.is_active = 1
                                       AND isnull(tcha.is_negative_adjustment, 0) = 0
                                       AND one_Ded.eor_employee_deduction_id IS NULL
                                       AND ((COALESCE(emp_ded.pay_cycle, IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency), emp.pay_frequency) = 'AP')
                                             OR tch.timecard_header_id IS NOT NULL)
                       -- GROUP BY emp.eor_employee_id, workPeriod, idTimecardHeader, zz_eoremp_deds.union_contract_id, emp_ded.eor_employee_deduction_id           
                       -- 
                       -- 
                       UNION ALL
                       -- 
                       -- 
                       SELECT          DISTINCT
                                       'UNION' AS deductionType,
                                       tch.timecard_header_id AS timecardHeaderId,
                                       #tmp_Union_Deds.union_contract_id AS contractUnionId,
                                       emp.eor_employee_id AS eorEmployeeId,
                                       emp_m.ssn AS ssn,
                                       CASE
                                         WHEN COALESCE(ded_class.symmetry_tax_id, 0) > 0 THEN
                                           1
                                         ELSE
                                           0
                                       END AS isPreTax,
                                       COALESCE(ded_class.symmetry_tax_id, 0) AS symmetryTaxId,
                                       un_ded.priority,
                                       NULL AS eorEmployeeDeductionId,
                                       un_ded.union_contract_deduction_id AS contractUnionDeductionId,
                                       NULL AS batchDeductionId,
                                       one_Ded.timecard_deduction_id AS timecardDeductionId,
                                       0 AS isOneTimeDeduction,
                                       un_ded.pr_vendor_id AS vendorId,
                                       COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) AS payFrequency,
                                       emp_type.employee_type AS employeeType,
                                       emp_type.is_symmetry_nra AS isSymmetryNRA,
                                       pb.batch_id AS batchId,
                                       tch.start_of_week AS startOfWeek,
                                       CASE
                                         WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D' THEN
                                           work_period_d
                                         WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W' THEN
                                           work_period_w
                                         WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW' THEN
                                           work_period_bw
                                         WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM' THEN
                                           work_period_sm
                                         WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M' THEN
                                           work_period_m
                                         WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q' THEN
                                           work_period_q
                                         WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA' THEN
                                           work_period_sa
                                         WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A' THEN
                                           work_period_a
                                         ELSE
                                           work_period_w
                                       END AS workPeriod,
                                       MONTH(tch.start_of_week) AS workMonth,
                                       DATEPART(QUARTER, tch.start_of_week) AS workQuarter,
                                       CASE
                                         WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D' THEN
                                           work_period_d
                                         WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W' THEN
                                           work_period_w
                                         WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW' THEN
                                           work_period_bw
                                         WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM' THEN
                                           work_period_sm
                                         WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M' THEN
                                           work_period_m
                                         WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q' THEN
                                           work_period_q
                                         WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA' THEN
                                           work_period_sa
                                         WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A' THEN
                                           work_period_a
                                         ELSE
                                           work_period_w
                                       END AS payPeriod,
                                       MONTH(pb.pay_date) AS payMonth,
                                       DATEPART(QUARTER, pb.pay_date) AS payQuarter,
                                       COALESCE(ded_type.deduction_type_id, -2) AS deductionTypeId,
                                       COALESCE(ded_type.[description], '') AS description,
                                       COALESCE(un_ded.calc_by, '') AS calculateBy,
                                       COALESCE(un_ded.calc_on, '') AS calcOn,
                                       0.00 AS calculateOn,
                                       COALESCE(un_ded.calc_rate, 0) AS calculateRate,
                                       CASE
                                         WHEN un_ded.cap_lifetime_amt IS NOT NULL
                                              AND un_ded.cap_lifetime_amt > 0
                                              AND (un_ded.cap_lifetime_amt < COALESCE(ded_type.cap_lifetime_amt, 999999)
                                                    OR COALESCE(ded_type.cap_lifetime_amt, 0) = 0) THEN
                                           un_ded.cap_lifetime_amt
                                         ELSE
                                           COALESCE(ded_type.cap_lifetime_amt, 0)
                                       END AS capLifetimeAmount,
                                       CASE
                                         WHEN un_ded.cap_ytd_amt IS NOT NULL
                                              AND un_ded.cap_ytd_amt > 0
                                              AND (un_ded.cap_ytd_amt <= COALESCE(ded_type.cap_ytd_amt, 9999999)
                                                    OR COALESCE(ded_type.cap_ytd_amt, 0) = 0)
                                              AND (un_ded.cap_ytd_amt <= COALESCE(ded_limit.ytd_limit, 999999)
                                                    OR COALESCE(ded_limit.ytd_limit, 999999) = 0) THEN
                                           un_ded.cap_ytd_amt
                                         WHEN ded_type.cap_ytd_amt IS NOT NULL
                                              AND ded_type.cap_ytd_amt > 0
                                              AND ded_type.cap_ytd_amt <= COALESCE(ded_limit.ytd_limit, 999999) THEN
                                           ded_type.cap_ytd_amt
                                         ELSE
                                           COALESCE(ded_limit.ytd_limit, 0)
                                       END AS capYtdAmount,
                                       CASE
                                         WHEN un_ded.cap_work_period_amt IS NOT NULL
                                              AND un_ded.cap_work_period_amt > 0
                                              AND un_ded.cap_work_period_amt > COALESCE(ded_type.cap_work_period_amt, 0) THEN
                                           un_ded.cap_work_period_amt
                                         ELSE
                                           COALESCE(ded_type.cap_work_period_amt, 0)
                                       END AS capWorkPeriodAmount,
                                       CASE
                                         WHEN un_ded.cap_month_amt IS NOT NULL
                                              AND un_ded.cap_month_amt > 0
                                              AND un_ded.cap_month_amt > COALESCE(ded_type.cap_month_amt, 0) THEN
                                           un_ded.cap_month_amt
                                         ELSE
                                           COALESCE(ded_type.cap_month_amt, 0)
                                       END AS capMonthAmount,
                                       CASE
                                         WHEN un_ded.cap_check_amt IS NOT NULL
                                              AND un_ded.cap_check_amt > 0
                                              AND un_ded.cap_check_amt > COALESCE(ded_type.cap_check_amt, 0) THEN
                                           un_ded.cap_check_amt
                                         ELSE
                                           COALESCE(ded_type.cap_check_amt, 0)
                                       END AS capCheckAmount,
                                       COALESCE(un_ded.is_zero_net, 0) AS isZeroNet,
                                       0 AS isNotTaken,
                                       COALESCE(un_ded.emp_match_pct, 0) AS employeeMatchPercent,
                                       COALESCE(un_ded.emp_match_amt, 0) AS employeeMatchAmount,
                                       COALESCE(un_ded.is_active, 0) AS isActive,
                                       COALESCE(un_ded.inactive_reason, '') AS inActiveReason,
                                       CASE
                                         WHEN DATEDIFF(YEAR, COALESCE(emp_m.birth_date, GETDATE()), @P_Pay_Date) >= COALESCE(ded_limit.min_age_for_top_up, 999)
                                              AND un_ded.cap_ytd_catchup_amt IS NOT NULL
                                              AND un_ded.cap_ytd_catchup_amt > 0
                                              AND un_ded.cap_ytd_catchup_amt <= COALESCE(ded_limit.top_up_limit, 999999) THEN
                                           un_ded.cap_ytd_catchup_amt
                                         WHEN DATEDIFF(YEAR, COALESCE(emp_m.birth_date, GETDATE()), @P_Pay_Date) >= COALESCE(ded_limit.min_age_for_top_up, 999) THEN
                                           COALESCE(ded_limit.top_up_limit, 0)
                                         ELSE
                                           0
                                       END AS topUpLimit,
                                       COALESCE(un_ded.net_check_min, 0) AS netCheckMin,
                                       COALESCE(un_ded.pay_cycle, 'W') AS payCycle,
                                       ded_type.is_billable_deduction AS isBillableDeduction,
                                       unionLoc.union_id AS unionId,
                                       CASE
                                         WHEN un_ded.union_contract_deduction_id IS NOT NULL THEN
                                           COALESCE(un_ded.is_exclude_vac, 0)
                                         ELSE
                                           0
                                       END AS isExcludeVacation,
                                       CASE
                                         WHEN un_ded.union_contract_deduction_id IS NOT NULL THEN
                                           COALESCE(un_ded.is_exclude_hol, 0)
                                         ELSE
                                           0
                                       END AS isExcludeHoliday,
                                       NULL AS tk1Value,
                                       NULL AS tk2Value,
                                       NULL AS tk3Value,
                                       NULL AS tk4Value,
                                       NULL AS tk5Value,
                                       NULL AS tk6Value,
                                       NULL AS tk7Value,
                                       NULL AS tk8Value,
                                       NULL AS tk9Value,
                                       NULL AS tk10Value,
                                       ded_class.[description] AS deductionClass,
                                       ded_type.deduction_type AS strdeductionType,
                                       emp_type.employee_type_id AS employeeTypeId,
                                       NULL AS note,
                                       #tmp_Union_Deds.work_start_date AS workStartDate,
                                       un_ded.effective_date AS effectiveDate,
									   NULL AS wireTemplateId
                       FROM            Capspay.Tc_Timecard_Header tch
                       INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                              AND pb.is_deleted = 0
                       INNER JOIN      Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                                                 AND inv.invoice_group_id = @P_Invoice_Group_Id
                                                                 AND inv.is_deleted = 0
                       INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                                  AND proj.is_deleted = 0
                       INNER JOIN      Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                               AND cl.is_deleted = 0
                       LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                                     AND tcha.is_deleted = 0
                       --INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                       --                                               AND tcd.is_deleted = 0
                       INNER JOIN      #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
                       INNER JOIN      Capspay.Em_Project_Employee proj_emp ON isnull(tcg.project_employee_id, tch.project_employee_id) = proj_emp.project_employee_id
                                                                               AND proj_emp.is_deleted = 0
                       INNER JOIN      Capspay.Eo_Eor_Employee emp ON tch.eor_employee_id = emp.eor_employee_id
                                                                      AND cl.eor_id = emp.eor_id
                                                                      AND emp.is_deleted = 0
                       INNER JOIN      Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                               AND emp_m.is_deleted = 0
                       INNER JOIN      Capspay.Aa_Employee_Type emp_type ON emp.employee_type_id = emp_type.employee_type_id
                                                                            AND emp_type.is_deleted = 0
                       INNER JOIN      Capspay.Hg_Union_Contract_Deduction un_ded ON proj_emp.union_contract_id = un_ded.union_contract_id
                                                                                     -- AND COALESCE(un_ded.effective_date, '2001-01-01') <= @Pay_Date 
                                                                                     AND (COALESCE(un_ded.pay_cycle, '') = ''
                                                                                           OR COALESCE(un_ded.pay_cycle, '') = 'AP'
                                                                                           OR COALESCE(un_ded.pay_cycle, '') = 'C'
                                                                                           OR COALESCE(un_ded.pay_cycle, '') = 'PC'
                                                                                           OR COALESCE(un_ded.pay_cycle, '') = COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency))
                                                                                     AND un_ded.is_active = 1
                                                                                     AND un_ded.is_deleted = 0
                       INNER JOIN      #tmp_union_deds ON emp.eor_employee_id = #tmp_Union_Deds.eor_employee_id
                                                          AND tch.timecard_header_id = #tmp_Union_Deds.timecard_header_id
                                                          AND un_ded.union_contract_id = #tmp_Union_Deds.union_contract_id
                                                          AND un_ded.deduction_type_id = #tmp_Union_Deds.deduction_type_id
                                                          AND un_ded.effective_date = #tmp_Union_Deds.effective_date
                       INNER JOIN      Capspay.Hg_Union_Contract un_cont ON un_ded.union_contract_id = un_cont.union_contract_id
                                                                            AND isnull(tcg.contract_id, tch.contract_id) = un_cont.contract_id
                                                                            AND un_cont.is_deleted = 0
                       INNER JOIN      Capspay.Ax_Union_Local unionLoc ON un_cont.union_local_id = unionLoc.union_local_id
                                                                          AND unionLoc.is_deleted = 0
                       INNER JOIN      Capspay.Pr_Deduction_Type ded_type ON un_ded.deduction_type_id = ded_type.deduction_type_id
                                                                             AND ded_type.is_deleted = 0
                       INNER JOIN      Capspay.Pr_Deduction_Class ded_class ON ded_type.deduction_class_id = ded_class.deduction_class_id
                                                                               AND ded_class.is_deleted = 0
                       LEFT OUTER JOIN Capspay.Pr_Deduction_Limit ded_limit ON ded_class.symmetry_tax_id = ded_limit.symmetry_tax_id
                                                                               AND ded_limit.[year] = YEAR(@P_Pay_Date)
                                                                               AND ded_limit.is_deleted = 0
                       LEFT OUTER JOIN Capspay.Tc_Timecard_Deduction one_Ded ON un_ded.union_contract_deduction_id = one_Ded.union_contract_deduction_id
                                                                                AND tch.timecard_header_id = one_Ded.timecard_header_id
                                                                                AND one_Ded.update_count != 0
                                                                                AND one_Ded.is_deleted = 0
                       WHERE           tch.is_deleted = 0
                                       AND un_ded.is_active = 1
                                       AND isnull(tcha.is_negative_adjustment, 0) = 0
                                       AND one_Ded.union_contract_deduction_id IS NULL
                       -- 
                       -- 
                       UNION ALL
                       -- 
                       -- 
                       SELECT          DISTINCT
                                       'BATCH' AS deductionType,
                                       tch.timecard_header_id AS timecardHeaderId,
                                       --  un_cont.union_contract_id,
                                       0 AS contractUnionId,
                                       emp.eor_employee_id AS eorEmployeeId,
                                       emp_m.ssn AS ssn,
                                       CASE
                                         WHEN COALESCE(ded_class.symmetry_tax_id, 0) > 0 THEN
                                           1
                                         ELSE
                                           0
                                       END AS isPreTax,
                                       COALESCE(ded_class.symmetry_tax_id, 0) AS symmetryTaxId,
                                       90 AS priority,
                                       NULL AS eorEmployeeDeductionId,
                                       NULL AS contractUnionDeductionId,
                                       pb_ded.batch_deduction_id AS batchDeductionId,
                                       one_Ded.timecard_deduction_id AS timecardDeductionId,
                                       0 AS isOneTimeDeduction,
                                       pb_ded.pr_vendor_id AS vendorId,
                                       COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) AS payFrequency,
                                       emp_type.employee_type AS employeeType,
                                       emp_type.is_symmetry_nra AS isSymmetryNRA,
                                       pb.batch_id AS batchId,
                                       tch.start_of_week AS startOfWeek,
                                       CASE
                                         WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D' THEN
                                           work_period_d
                                         WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W' THEN
                                           work_period_w
                                         WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW' THEN
                                           work_period_bw
                                         WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM' THEN
                                           work_period_sm
                                         WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M' THEN
                                           work_period_m
                                         WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q' THEN
                                           work_period_q
                                         WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA' THEN
                                           work_period_sa
                                         WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A' THEN
                                           work_period_a
                                         ELSE
                                           work_period_w
                                       END AS workPeriod,
                                       MONTH(tch.start_of_week) AS workMonth,
                                       DATEPART(QUARTER, tch.start_of_week) AS workQuarter,
                                       CASE
                                         WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D' THEN
                                           work_period_d
                                         WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W' THEN
                                           work_period_w
                                         WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW' THEN
                                           work_period_bw
                                         WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM' THEN
                                           work_period_sm
                                         WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M' THEN
                                           work_period_m
                                         WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q' THEN
                                           work_period_q
                                         WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA' THEN
                                           work_period_sa
                                         WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A' THEN
                                           work_period_a
                                         ELSE
                                           work_period_w
                                       END AS payPeriod,
                                       MONTH(pb.pay_date) AS payMonth,
                                       DATEPART(QUARTER, pb.pay_date) AS payQuarter,
                                       COALESCE(ded_type.deduction_type_id, -2) AS deductionTypeId,
                                       COALESCE(ded_type.[description], '') AS description,
                                       COALESCE(pb_ded.calc_by, '') AS calculateBy,
                                       COALESCE(ded_type.calc_on, '') AS calcOn,
                                       0.00 AS calculateOn,
                                       COALESCE(pb_ded.calc_rate, 0) AS calculateRate,
                                       COALESCE(ded_type.cap_lifetime_amt, 0) AS capLifetimeAmount,
                                       CASE
                                         WHEN ded_type.cap_ytd_amt IS NOT NULL
                                              AND ded_type.cap_ytd_amt > 0
                                              AND ded_type.cap_ytd_amt <= COALESCE(ded_Limit.ytd_limit, 999999) THEN
                                           ded_type.cap_ytd_amt
                                         ELSE
                                           COALESCE(ded_Limit.ytd_limit, 0)
                                       END AS capYtdAmount,
                                       COALESCE(ded_type.cap_work_period_amt, 0) AS capWorkPeriodAmount,
                                       COALESCE(ded_type.cap_month_amt, 0) AS capMonthAmount,
                                       COALESCE(ded_type.cap_check_amt, 0) AS capCheckAmount,
                                       0 AS isZeroNet,
                                       0 AS isNotTaken,
                                       0 AS employeeMatchPercent,
                                       0 AS employeeMatchAmount,
                                       1 AS isActive,
                                       '' AS inActiveReason,
                                       CASE
                                         WHEN DATEDIFF(YEAR, COALESCE(emp_m.birth_date, GETDATE()), @P_Pay_Date) >= COALESCE(ded_Limit.min_age_for_top_up, 999) THEN
                                           COALESCE(ded_Limit.top_up_limit, 0)
                                         ELSE
                                           0
                                       END AS topUpLimit,
                                       0 AS netCheckMin,
                                       'BD' AS payCycle,
                                       ded_type.is_billable_deduction AS isBillableDeduction,
                                       '' AS unionId,
                                       0 isExcludeVacation,
                                       0 isExcludeHoliday,
                                       pb_ded.tk1_val AS tk1Value,
                                       pb_ded.tk2_val AS tk2Value,
                                       pb_ded.tk3_val AS tk3Value,
                                       pb_ded.tk4_val AS tk4Value,
                                       pb_ded.tk5_val AS tk5Value,
                                       pb_ded.tk6_val AS tk6Value,
                                       pb_ded.tk7_val AS tk7Value,
                                       pb_ded.tk8_val AS tk8Value,
                                       pb_ded.tk9_val AS tk9Value,
                                       pb_ded.tk10_val AS tk10Value,
                                       ded_class.[description] AS deductionClass,
                                       ded_type.deduction_type AS strdeductionType,
                                       emp_type.employee_type_id AS employeeTypeId,
                                       NULL AS note,
                                       NULL AS workStartDate,
                                       NULL AS effectiveDate,
									   NULL AS wireTemplateId
                       FROM            Capspay.Tc_Timecard_Header tch
                       INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                              AND pb.is_deleted = 0
                       INNER JOIN      Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                                                 AND inv.invoice_group_id = @P_Invoice_Group_Id
                                                                 AND inv.is_deleted = 0
                       INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                                  AND proj.is_deleted = 0
                       INNER JOIN      Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                               AND cl.is_deleted = 0
                       LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                                     AND tcha.is_deleted = 0
                       --INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                       --                                               AND tcd.is_deleted = 0
                       INNER JOIN      #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
                       INNER JOIN      Capspay.Hg_Union_Contract un_cont ON isnull(tcg.contract_id, tch.contract_id) = un_cont.contract_id
                                                                            AND isnull(tcg.union_local_id, tch.union_local_id) = un_cont.union_local_id
                                                                            AND un_cont.is_deleted = 0
                       INNER JOIN      Capspay.Eo_Eor_Employee emp ON tch.eor_employee_id = emp.eor_employee_id
                                                                      AND cl.eor_id = emp.eor_id
                                                                      AND emp.is_deleted = 0
                       INNER JOIN      Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                               AND emp_m.is_deleted = 0
                       INNER JOIN      Capspay.Aa_Employee_Type emp_type ON emp.employee_type_id = emp_type.employee_type_id
                                                                            AND emp_type.is_deleted = 0
                       INNER JOIN      Capspay.Pa_Batch_Deduction pb_ded ON pb_ded.batch_id = pb.batch_id
                                                                            AND pb_ded.is_deleted = 0
                       INNER JOIN      Capspay.Pr_Deduction_Type ded_type ON pb_ded.deduction_type_id = ded_type.deduction_type_id
                                                                             AND ded_type.is_deleted = 0
                       INNER JOIN      Capspay.Pr_Deduction_Class ded_class ON ded_type.deduction_class_id = ded_class.deduction_class_id
                                                                               AND ded_class.is_deleted = 0
                       LEFT OUTER JOIN Capspay.Pr_Deduction_Limit ded_limit ON ded_class.symmetry_tax_id = ded_Limit.symmetry_tax_id
                                                                               AND ded_Limit.year = YEAR(@P_Pay_Date)
                                                                               AND ded_Limit.is_deleted = 0
                       LEFT OUTER JOIN Capspay.Tc_Timecard_Deduction one_ded ON pb_ded.batch_deduction_id = one_ded.batch_deduction_id
                                                                                AND tch.timecard_header_id = one_Ded.timecard_header_id
                                                                                AND one_Ded.update_count != 0
                                                                                AND one_Ded.is_deleted = 0
                       WHERE           tch.is_deleted = 0
                                       AND isnull(tcha.is_negative_adjustment, 0) = 0
                                       AND one_Ded.batch_deduction_id IS NULL
                        -- 
                        -- 
                        UNION ALL
                        -- 
                        -- 
                        SELECT          DISTINCT
                                        '1-TIME' AS deductionType,
                                        tch.timecard_header_id AS timecardHeaderId,
                                        --  un_cont.union_contract_id,
                                        0 AS contractUnionId,
                                        emp.eor_employee_id AS eorEmployeeId,
                                        emp_m.ssn AS ssn,
                                        CASE
                                          WHEN COALESCE(ded_class.symmetry_tax_id, 0) > 0 THEN
                                            1
                                          ELSE
                                            0
                                        END AS isPreTax,
                                        COALESCE(ded_class.symmetry_tax_id, 0) AS symmetryTaxId,
                                        CASE
                                          WHEN one_Ded.is_zero_net = 0 THEN
                                            0
                                          ELSE
                                            99
                                        END AS priority,
                                        one_Ded.eor_employee_deduction_id AS eorEmployeeDeductionId,
                                        one_Ded.union_contract_deduction_id AS contractUnionDeductionId,
                                        one_Ded.batch_deduction_id AS batchDeductionId,
                                        one_Ded.timecard_deduction_id AS timecardDeductionId,
                                        is_one_time_deduction AS isOneTimeDeduction,
                                        one_Ded.pr_vendor_id AS vendorId,
                                        COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) AS payFrequency,
                                        emp_type.employee_type AS employeeType,
                                        emp_type.is_symmetry_nra AS symmetryNRA,
                                        pb.batch_id AS batchId,
                                        tch.start_of_week AS startOfWeek,
                                        CASE
                                          WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D' THEN
                                            work_period_d
                                          WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W' THEN
                                            work_period_w
                                          WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW' THEN
                                            work_period_bw
                                          WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM' THEN
                                            work_period_sm
                                          WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M' THEN
                                            work_period_m
                                          WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q' THEN
                                            work_period_q
                                          WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA' THEN
                                            work_period_sa
                                          WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A' THEN
                                            work_period_a
                                          ELSE
                                            work_period_w
                                        END AS workPeriod,
                                        MONTH(tch.start_of_week) AS workMonth,
                                        DATEPART(QUARTER, tch.start_of_week) AS workQuarter,
                                        CASE
                                          WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D' THEN
                                            work_period_d
                                          WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W' THEN
                                            work_period_w
                                          WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW' THEN
                                            work_period_bw
                                          WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM' THEN
                                            work_period_sm
                                          WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M' THEN
                                            work_period_m
                                          WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q' THEN
                                            work_period_q
                                          WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA' THEN
                                            work_period_sa
                                          WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A' THEN
                                            work_period_a
                                          ELSE
                                            work_period_w
                                        END AS payPeriod,
                                        MONTH(pb.pay_date) AS payMonth,
                                        DATEPART(QUARTER, pb.pay_date) AS payQuarter,
                                        COALESCE(ded_type.deduction_type_id, -2) AS deductionTypeId,
                                        COALESCE(ded_type.[description], '') AS description,
                                        COALESCE(one_Ded.calc_by, '') AS calculateBy,
                                        CASE
                                          WHEN eor_ded.eor_employee_deduction_id IS NOT NULL THEN
                                            eor_ded.calc_on
                                          WHEN un_ded.union_contract_deduction_id IS NOT NULL THEN
                                            un_ded.calc_on
                                          WHEN pb_ded.batch_deduction_id IS NOT NULL THEN
                                            ded_type.calc_on
                                          ELSE
                                            ded_type.calc_on
                                        END AS calcOn,
                                        COALESCE(one_Ded.amount_calculated_on, 0) AS calculateOn,
                                        COALESCE(one_Ded.calc_rate, 0) AS calculateRate,
                                        CASE
                                          WHEN eor_ded.eor_employee_deduction_id IS NOT NULL THEN
                                            CASE
                                              WHEN eor_ded.cap_lifetime_amt IS NOT NULL
                                                   AND eor_ded.cap_lifetime_amt > 0
                                                   AND eor_ded.cap_lifetime_amt < CASE
                                                                                    WHEN ded_type.cap_lifetime_amt > 0 THEN
                                                                                      ded_type.cap_lifetime_amt
                                                                                    ELSE
                                                                                      999999
                                                                                  END THEN
                                                eor_ded.cap_lifetime_amt
                                              ELSE
                                                COALESCE(ded_type.cap_lifetime_amt, 0)
                                            END
                                          WHEN un_ded.union_contract_deduction_id IS NOT NULL THEN
                                            CASE
                                              WHEN un_ded.cap_lifetime_amt IS NOT NULL
                                                   AND un_ded.cap_lifetime_amt > 0
                                                   AND un_ded.cap_lifetime_amt < CASE
                                                                                   WHEN ded_type.cap_lifetime_amt > 0 THEN
                                                                                     ded_type.cap_lifetime_amt
                                                                                   ELSE
                                                                                     999999
                                                                                 END THEN
                                                un_ded.cap_lifetime_amt
                                              ELSE
                                                COALESCE(ded_type.cap_lifetime_amt, 0)
                                            END
                                          ELSE
                                            ded_type.cap_lifetime_amt
                                        END AS capLifetimeAmount,
                                        CASE
                                          WHEN eor_ded.eor_employee_deduction_id IS NOT NULL THEN
                                            CASE
											  WHEN ded_type.cap_ytd_amt IS NOT NULL
                                                   AND ded_type.cap_ytd_amt > 0
                                                   AND ded_type.cap_ytd_amt <= COALESCE(ded_Limit.ytd_limit, 999999) THEN
                                                ded_type.cap_ytd_amt
                                              WHEN eor_ded.cap_ytd_amt IS NOT NULL
                                                   AND eor_ded.cap_ytd_amt > 0
                                                   AND eor_ded.cap_ytd_amt <= CASE
                                                                                WHEN ded_type.cap_ytd_amt > 0 THEN
                                                                                  ded_type.cap_ytd_amt
                                                                                ELSE
                                                                                  999999
                                                                              END
                                                   AND eor_ded.cap_ytd_amt <= COALESCE(ded_Limit.ytd_limit, 999999) THEN
                                                eor_ded.cap_ytd_amt
                                               ELSE
                                                COALESCE(ded_Limit.ytd_limit, 0)
                                            END
                                          WHEN un_ded.union_contract_deduction_id IS NOT NULL THEN
                                            CASE
                                              WHEN un_ded.cap_ytd_amt IS NOT NULL
                                                   AND un_ded.cap_ytd_amt > 0
                                                   AND un_ded.cap_ytd_amt <= CASE
                                                                               WHEN ded_type.cap_ytd_amt > 0 THEN
                                                                                 ded_type.cap_ytd_amt
                                                                               ELSE
                                                                                 999999
                                                                             END
                                                   AND un_ded.cap_ytd_amt <= COALESCE(ded_Limit.ytd_limit, 999999) THEN
                                                un_ded.cap_ytd_amt
                                              WHEN ded_type.cap_ytd_amt IS NOT NULL
                                                   AND ded_type.cap_ytd_amt > 0
                                                   AND ded_type.cap_ytd_amt <= COALESCE(ded_Limit.ytd_limit, 999999) THEN
                                                ded_type.cap_ytd_amt
                                              ELSE
                                                COALESCE(ded_Limit.ytd_limit, 0)
                                            END
                                          ELSE
                                            CASE
                                              WHEN ded_type.cap_ytd_amt IS NOT NULL
                                                   AND ded_type.cap_ytd_amt > 0
                                                   AND ded_type.cap_ytd_amt <= COALESCE(ded_Limit.ytd_limit, 999999) THEN
                                                ded_type.cap_ytd_amt
                                              ELSE
                                                COALESCE(ded_Limit.ytd_limit, 0)
                                            END
                                        END AS capYtdAmount,
                                        CASE
                                          WHEN eor_ded.eor_employee_deduction_id IS NOT NULL THEN
                                            CASE
                                              WHEN eor_ded.cap_work_period_amt IS NOT NULL
                                                   AND eor_ded.cap_work_period_amt > 0
                                                   AND eor_ded.cap_work_period_amt < CASE
                                                                                       WHEN ded_type.cap_work_period_amt > 0 THEN
                                                                                         ded_type.cap_work_period_amt
                                                                                       ELSE
                                                                                         999999
                                                                                     END THEN
                                                eor_ded.cap_work_period_amt
                                              ELSE
                                                COALESCE(ded_type.cap_work_period_amt, 0)
                                            END
                                          WHEN un_ded.union_contract_deduction_id IS NOT NULL THEN
                                            CASE
                                              WHEN un_ded.cap_work_period_amt IS NOT NULL
                                                   AND un_ded.cap_work_period_amt > 0
                                                   AND un_ded.cap_work_period_amt < CASE
                                                                                      WHEN ded_type.cap_work_period_amt > 0 THEN
                                                                                        ded_type.cap_work_period_amt
                                                                                      ELSE
                                                                                        999999
                                                                                    END THEN
                                                un_ded.cap_work_period_amt
                                              ELSE
                                                ded_type.cap_work_period_amt
                                            END
                                          ELSE
                                            ded_type.cap_work_period_amt
                                        END AS capWorkPeriodAmount,
                                        CASE
                                          WHEN eor_ded.eor_employee_deduction_id IS NOT NULL THEN
                                            CASE
											WHEN ded_type.cap_month_amt IS NOT NULL
                                                   AND ded_type.cap_month_amt > 0
                                                  THEN
                                                ded_type.cap_month_amt
                                              ELSE
                                                COALESCE(eor_ded.cap_month_amt, 0)
                                            END
                                          WHEN un_ded.union_contract_deduction_id IS NOT NULL THEN
                                            CASE
                                              WHEN un_ded.cap_month_amt IS NOT NULL
                                                   AND un_ded.cap_month_amt > 0
                                                   AND un_ded.cap_month_amt < CASE
                                                                                WHEN ded_type.cap_month_amt > 0 THEN
                                                                                  ded_type.cap_month_amt
                                                                                ELSE
                                                                                  999999
                                                                              END THEN
                                                un_ded.cap_month_amt
                                              ELSE
                                                COALESCE(ded_type.cap_month_amt, 0)
                                            END
                                          ELSE
                                            ded_type.cap_month_amt
                                        END AS capMonthAmount,
                                        CASE
                                          WHEN eor_ded.eor_employee_deduction_id IS NOT NULL THEN
                                            CASE
                                              WHEN eor_ded.cap_check_amt IS NOT NULL
                                                   AND eor_ded.cap_check_amt > 0
                                                   AND eor_ded.cap_check_amt < CASE
                                                                                 WHEN ded_type.cap_check_amt > 0 THEN
                                                                                   ded_type.cap_check_amt
                                                                                 ELSE
                                                                                   999999
                                                                               END THEN
                                                eor_ded.cap_check_amt
                                              ELSE
                                                COALESCE(ded_type.cap_check_amt, 0)
                                            END
                                          WHEN un_ded.union_contract_deduction_id IS NOT NULL THEN
                                            CASE
                                              WHEN un_ded.cap_check_amt IS NOT NULL
                                                   AND un_ded.cap_check_amt > 0
                                                   AND un_ded.cap_check_amt < CASE
                                                                                WHEN ded_type.cap_check_amt > 0 THEN
                                                                                  ded_type.cap_check_amt
                                                                                ELSE
                                                                                  999999
                                                                              END THEN
                                                un_ded.cap_check_amt
                                              ELSE
                                                COALESCE(ded_type.cap_check_amt, 0)
                                            END
                                          ELSE
                                            ded_type.cap_check_amt
                                        END AS capCheckAmount,
                                        one_Ded.is_zero_net AS isZeroNet,
                                        one_Ded.is_not_taken AS isNotTaken,
                                        CASE
                                          WHEN eor_ded.eor_employee_deduction_id IS NOT NULL THEN
                                            eor_ded.emp_match_pct
                                          WHEN un_ded.union_contract_deduction_id IS NOT NULL THEN
                                            un_ded.emp_match_pct
                                          ELSE
                                            0
                                        END AS employeeMatchPercent,
                                        CASE
                                          WHEN eor_ded.eor_employee_deduction_id IS NOT NULL THEN
                                            eor_ded.emp_match_amt
                                          WHEN un_ded.union_contract_deduction_id IS NOT NULL THEN
                                            un_ded.emp_match_amt
                                          ELSE
                                            0
                                        END AS employeeMatchAmount,
                                        CASE
                                          WHEN eor_ded.eor_employee_deduction_id IS NOT NULL THEN
                                            eor_ded.is_active
                                          WHEN un_ded.union_contract_deduction_id IS NOT NULL THEN
                                            un_ded.is_active
                                          ELSE
                                            1
                                        END AS isActive,
                                        CASE
                                          WHEN eor_ded.eor_employee_deduction_id IS NOT NULL THEN
                                            COALESCE(eor_ded.inactive_reason, '')
                                          WHEN un_ded.union_contract_deduction_id IS NOT NULL THEN
                                            COALESCE(un_ded.inactive_reason, '')
                                          ELSE
                                            ''
                                        END AS inActiveReason,
                                        CASE
                                          WHEN eor_ded.eor_employee_deduction_id IS NOT NULL THEN
                                            CASE
                                              WHEN DATEDIFF(YEAR, COALESCE(emp_m.birth_date, GETDATE()), @P_Pay_Date) >= COALESCE(ded_Limit.min_age_for_top_up, 999)
                                                   AND eor_ded.cap_ytd_catchup_amt IS NOT NULL
                                                   AND eor_ded.cap_ytd_catchup_amt > 0
                                                   AND eor_ded.cap_ytd_catchup_amt <= COALESCE(ded_Limit.top_up_limit, 999999) THEN
                                                eor_ded.cap_ytd_catchup_amt
                                              WHEN DATEDIFF(YEAR, COALESCE(emp_m.birth_date, GETDATE()), @P_Pay_Date) >= COALESCE(ded_Limit.min_age_for_top_up, 999) THEN
                                                COALESCE(ded_Limit.top_up_limit, 0)
                                              ELSE
                                                0
                                            END
                                          WHEN un_ded.union_contract_deduction_id IS NOT NULL THEN
                                            CASE
                                              WHEN DATEDIFF(YEAR, COALESCE(emp_m.birth_date, GETDATE()), @P_Pay_Date) >= COALESCE(ded_Limit.min_age_for_top_up, 999)
                                                   AND un_ded.cap_ytd_catchup_amt IS NOT NULL
                                                   AND un_ded.cap_ytd_catchup_amt > 0
                                                   AND un_ded.cap_ytd_catchup_amt <= COALESCE(ded_Limit.top_up_limit, 999999) THEN
                                                un_ded.cap_ytd_catchup_amt
                                              WHEN DATEDIFF(YEAR, COALESCE(emp_m.birth_date, GETDATE()), @P_Pay_Date) >= COALESCE(ded_Limit.min_age_for_top_up, 999) THEN
                                                COALESCE(ded_Limit.top_up_limit, 0)
                                              ELSE
                                                0
                                            END
                                          ELSE
                                            CASE
                                              WHEN DATEDIFF(YEAR, COALESCE(emp_m.birth_date, GETDATE()), @P_Pay_Date) >= COALESCE(ded_Limit.min_age_for_top_up, 999) THEN
                                                COALESCE(ded_Limit.top_up_limit, 0)
                                              ELSE
                                                0
                                            END
                                        END AS topUpLimit,
                                        CASE
                                          WHEN eor_ded.eor_employee_deduction_id IS NOT NULL THEN
                                            eor_ded.net_check_min
                                          WHEN un_ded.union_contract_deduction_id IS NOT NULL THEN
                                            un_ded.net_check_min
                                          ELSE
                                            0
                                        END AS netCheckMin,
                                        'OT' AS payCycle,
                                        ded_type.is_billable_deduction AS isBillableDeduction,
                                        '' AS unionId,
                                        0 isExcludeVacation,
                                        0 isExcludeHoliday,
                                        one_Ded.tk1_val AS tk1Value,
                                        one_Ded.tk2_val AS tk2Value,
                                        one_Ded.tk3_val AS tk3Value,
                                        one_Ded.tk4_val AS tk4Value,
                                        one_Ded.tk5_val AS tk5Value,
                                        one_Ded.tk6_val AS tk6Value,
                                        one_Ded.tk7_val AS tk7Value,
                                        one_Ded.tk8_val AS tk8Value,
                                        one_Ded.tk9_val AS tk9Value,
                                        one_Ded.tk10_val AS tk10Value,
                                        ded_class.[description] AS deductionClass,
                                        ded_type.deduction_type AS strdeductionType,
                                        emp_type.employee_type_id AS employeeTypeId,
                                        one_Ded.note AS note,
                                        NULL AS workStartDate,
                                        NULL AS effectiveDate,
										NULL AS wireTemplateId
                        FROM            Capspay.Tc_Timecard_Header tch
                        INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                               AND pb.is_deleted = 0
                        INNER JOIN      Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                                                  AND inv.invoice_group_id = @P_Invoice_Group_Id
                                                                  AND inv.is_deleted = 0
                        INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                                   AND proj.is_deleted = 0
                        INNER JOIN      Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                                AND cl.is_deleted = 0
                        LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                                      AND tcha.is_deleted = 0
                        --INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                        --                                               AND tcd.is_deleted = 0
                        INNER JOIN      #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
                        INNER JOIN      Capspay.Hg_Union_Contract un_cont ON isnull(tcg.contract_id, tch.contract_id) = un_cont.contract_id
                                                                             AND isnull(tcg.union_local_id, tch.union_local_id) = un_cont.union_local_id
                                                                             AND un_cont.is_deleted = 0
                        INNER JOIN      Capspay.Eo_Eor_Employee emp ON tch.eor_employee_id = emp.eor_employee_id
                                                                       AND cl.eor_id = emp.eor_id
                                                                       AND emp.is_deleted = 0
                        INNER JOIN      Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                                AND emp_m.is_deleted = 0
                        INNER JOIN      Capspay.Aa_Employee_Type emp_type ON emp.employee_type_id = emp_type.employee_type_id
                                                                             AND emp_type.is_deleted = 0
                        INNER JOIN      Capspay.Tc_Timecard_Deduction one_Ded ON tch.timecard_header_id = one_Ded.timecard_header_id
                                                                                 -- AND one_Ded.is_not_taken = 0
                                                                                 AND one_Ded.is_deleted = 0
                        INNER JOIN      Capspay.Pr_Deduction_Type ded_type ON one_Ded.deduction_type_id = ded_type.deduction_type_id
                                                                              AND ded_type.is_deleted = 0
                        INNER JOIN      Capspay.Pr_Deduction_Class ded_class ON ded_type.deduction_class_id = ded_class.deduction_class_id
                                                                                AND ded_class.is_deleted = 0
                        LEFT OUTER JOIN Capspay.Pr_Deduction_Limit ded_Limit ON ded_class.symmetry_tax_id = ded_Limit.symmetry_tax_id
                                                                                AND ded_Limit.[year] = YEAR(@P_Pay_Date)
                                                                                AND ded_Limit.is_deleted = 0
                        LEFT OUTER JOIN Capspay.Eo_Eor_Employee_Deduction eor_ded ON one_Ded.eor_employee_deduction_id = eor_ded.eor_employee_deduction_id
                                                                                     AND eor_ded.is_deleted = 0
                        LEFT OUTER JOIN Capspay.Hg_Union_Contract_Deduction un_ded ON one_Ded.union_contract_deduction_id = un_ded.union_contract_deduction_id
                                                                                      AND un_ded.is_deleted = 0
                        LEFT OUTER JOIN Capspay.Pa_Batch_Deduction pb_ded ON pb_ded.batch_deduction_id = one_Ded.batch_deduction_id
                                                                             AND pb_ded.is_deleted = 0
                        WHERE           tch.is_deleted = 0
                                        AND isnull(tcha.is_negative_adjustment, 0) = 0
                                        AND ((one_Ded.is_one_time_deduction = 1
                                              AND eor_ded.eor_employee_deduction_id IS NULL
                                              AND un_ded.union_contract_deduction_id IS NULL
                                              AND pb_ded.batch_deduction_id IS NULL)
                                              OR ((one_Ded.update_count > 0)
                                                  AND ((eor_ded.eor_employee_deduction_id IS NOT NULL
                                                        AND eor_ded.is_deleted = 0
                                                        AND eor_ded.is_active = 1)
                                                        OR (un_ded.union_contract_deduction_id IS NOT NULL
                                                            AND un_ded.is_deleted = 0
                                                            AND un_ded.is_active = 1)
                                                        OR (pb_ded.batch_deduction_id IS NOT NULL
                                                            AND pb_ded.is_deleted = 0))))) AS a

                                       eor_ded.Cap_Work_Period_Amt
                                   ELSE
                                       COALESCE(ded_type.Cap_Work_Period_Amt, 0)
                               END
                           WHEN un_ded.Union_Contract_Deduction_Id IS NOT NULL THEN
                               CASE
                                   WHEN un_ded.Cap_Work_Period_Amt IS NOT NULL
                                        AND un_ded.Cap_Work_Period_Amt > 0
                                        AND un_ded.Cap_Work_Period_Amt < CASE
                                                                             WHEN ded_type.Cap_Work_Period_Amt > 0 THEN
                                                                                 ded_type.Cap_Work_Period_Amt
                                                                             ELSE
                                                                                 999999
                                                                         END THEN
                                       un_ded.Cap_Work_Period_Amt
                                   ELSE
                                       ded_type.Cap_Work_Period_Amt
                               END
                           ELSE
                               ded_type.Cap_Work_Period_Amt
                       END AS capWorkPeriodAmount,
                       CASE
                           WHEN eor_ded.Eor_Employee_Deduction_Id IS NOT NULL THEN
                               CASE
                                   WHEN ded_type.Cap_Month_Amt IS NOT NULL
                                        AND ded_type.Cap_Month_Amt > 0 THEN
                                       ded_type.Cap_Month_Amt
                                   ELSE
                                       COALESCE(eor_ded.Cap_Month_Amt, 0)
                               END
                           WHEN un_ded.Union_Contract_Deduction_Id IS NOT NULL THEN
                               CASE
                                   WHEN un_ded.Cap_Month_Amt IS NOT NULL
                                        AND un_ded.Cap_Month_Amt > 0
                                        AND un_ded.Cap_Month_Amt < CASE
                                                                       WHEN ded_type.Cap_Month_Amt > 0 THEN
                                                                           ded_type.Cap_Month_Amt
                                                                       ELSE
                                                                           999999
                                                                   END THEN
                                       un_ded.Cap_Month_Amt
                                   ELSE
                                       COALESCE(ded_type.Cap_Month_Amt, 0)
                               END
                           ELSE
                               ded_type.Cap_Month_Amt
                       END AS capMonthAmount,
                       CASE
                           WHEN eor_ded.Eor_Employee_Deduction_Id IS NOT NULL THEN
                               CASE
                                   WHEN eor_ded.Cap_Check_Amt IS NOT NULL
                                        AND eor_ded.Cap_Check_Amt > 0
                                        AND eor_ded.Cap_Check_Amt < CASE
                                                                        WHEN ded_type.Cap_Check_Amt > 0 THEN
                                                                            ded_type.Cap_Check_Amt
                                                                        ELSE
                                                                            999999
                                                                    END THEN
                                       eor_ded.Cap_Check_Amt
                                   ELSE
                                       COALESCE(ded_type.Cap_Check_Amt, 0)
                               END
                           WHEN un_ded.Union_Contract_Deduction_Id IS NOT NULL THEN
                               CASE
                                   WHEN un_ded.Cap_Check_Amt IS NOT NULL
                                        AND un_ded.Cap_Check_Amt > 0
                                        AND un_ded.Cap_Check_Amt < CASE
                                                                       WHEN ded_type.Cap_Check_Amt > 0 THEN
                                                                           ded_type.Cap_Check_Amt
                                                                       ELSE
                                                                           999999
                                                                   END THEN
                                       un_ded.Cap_Check_Amt
                                   ELSE
                                       COALESCE(ded_type.Cap_Check_Amt, 0)
                               END
                           ELSE
                               ded_type.Cap_Check_Amt
                       END AS capCheckAmount,
                       one_Ded.Is_Zero_Net AS isZeroNet,
                       one_Ded.Is_Not_Taken AS isNotTaken,
                       CASE
                           WHEN eor_ded.Eor_Employee_Deduction_Id IS NOT NULL THEN
                               eor_ded.Emp_Match_Pct
                           WHEN un_ded.Union_Contract_Deduction_Id IS NOT NULL THEN
                               un_ded.Emp_Match_Pct
                           ELSE
                               0
                       END AS employeeMatchPercent,
                       CASE
                           WHEN eor_ded.Eor_Employee_Deduction_Id IS NOT NULL THEN
                               eor_ded.Emp_Match_Amt
                           WHEN un_ded.Union_Contract_Deduction_Id IS NOT NULL THEN
                               un_ded.Emp_Match_Amt
                           ELSE
                               0
                       END AS employeeMatchAmount,
                       CASE
                           WHEN eor_ded.Eor_Employee_Deduction_Id IS NOT NULL THEN
                               eor_ded.Is_Active
                           WHEN un_ded.Union_Contract_Deduction_Id IS NOT NULL THEN
                               un_ded.Is_Active
                           ELSE
                               1
                       END AS isActive,
                       CASE
                           WHEN eor_ded.Eor_Employee_Deduction_Id IS NOT NULL THEN
                               COALESCE(eor_ded.Inactive_Reason, '')
                           WHEN un_ded.Union_Contract_Deduction_Id IS NOT NULL THEN
                               COALESCE(un_ded.Inactive_Reason, '')
                           ELSE
                               ''
                       END AS inActiveReason,
                       CASE
                           WHEN eor_ded.Eor_Employee_Deduction_Id IS NOT NULL THEN
                               CASE
                                   WHEN DATEDIFF(YEAR, COALESCE(emp_m.Birth_Date, GETDATE()), @P_Pay_Date) >= COALESCE(
                                                                                                                          ded_Limit.Min_Age_For_Top_Up,
                                                                                                                          999
                                                                                                                      )
                                        AND eor_ded.Cap_Ytd_Catchup_Amt IS NOT NULL
                                        AND eor_ded.Cap_Ytd_Catchup_Amt > 0
                                        AND eor_ded.Cap_Ytd_Catchup_Amt <= COALESCE(ded_Limit.Top_Up_Limit, 999999) THEN
                                       eor_ded.Cap_Ytd_Catchup_Amt
                                   WHEN DATEDIFF(YEAR, COALESCE(emp_m.Birth_Date, GETDATE()), @P_Pay_Date) >= COALESCE(
                                                                                                                          ded_Limit.Min_Age_For_Top_Up,
                                                                                                                          999
                                                                                                                      ) THEN
                                       COALESCE(ded_Limit.Top_Up_Limit, 0)
                                   ELSE
                                       0
                               END
                           WHEN un_ded.Union_Contract_Deduction_Id IS NOT NULL THEN
                               CASE
                                   WHEN DATEDIFF(YEAR, COALESCE(emp_m.Birth_Date, GETDATE()), @P_Pay_Date) >= COALESCE(
                                                                                                                          ded_Limit.Min_Age_For_Top_Up,
                                                                                                                          999
                                                                                                                      )
                                        AND un_ded.Cap_Ytd_Catchup_Amt IS NOT NULL
                                        AND un_ded.Cap_Ytd_Catchup_Amt > 0
                                        AND un_ded.Cap_Ytd_Catchup_Amt <= COALESCE(ded_Limit.Top_Up_Limit, 999999) THEN
                                       un_ded.Cap_Ytd_Catchup_Amt
                                   WHEN DATEDIFF(YEAR, COALESCE(emp_m.Birth_Date, GETDATE()), @P_Pay_Date) >= COALESCE(
                                                                                                                          ded_Limit.Min_Age_For_Top_Up,
                                                                                                                          999
                                                                                                                      ) THEN
                                       COALESCE(ded_Limit.Top_Up_Limit, 0)
                                   ELSE
                                       0
                               END
                           ELSE
                               CASE
                                   WHEN DATEDIFF(YEAR, COALESCE(emp_m.Birth_Date, GETDATE()), @P_Pay_Date) >= COALESCE(
                                                                                                                          ded_Limit.Min_Age_For_Top_Up,
                                                                                                                          999
                                                                                                                      ) THEN
                                       COALESCE(ded_Limit.Top_Up_Limit, 0)
                                   ELSE
                                       0
                               END
                       END AS topUpLimit,
                       CASE
                           WHEN eor_ded.Eor_Employee_Deduction_Id IS NOT NULL THEN
                               eor_ded.Net_Check_Min
                           WHEN un_ded.Union_Contract_Deduction_Id IS NOT NULL THEN
                               un_ded.Net_Check_Min
                           ELSE
                               0
                       END AS netCheckMin,
                       'OT' AS payCycle,
                       ded_type.Is_Billable_Deduction AS isBillableDeduction,
                       '' AS unionId,
                       0 isExcludeVacation,
                       0 isExcludeHoliday,
                       one_Ded.Tk1_Val AS tk1Value,
                       one_Ded.Tk2_Val AS tk2Value,
                       one_Ded.Tk3_Val AS tk3Value,
                       one_Ded.Tk4_Val AS tk4Value,
                       one_Ded.Tk5_Val AS tk5Value,
                       one_Ded.Tk6_Val AS tk6Value,
                       one_Ded.Tk7_Val AS tk7Value,
                       one_Ded.Tk8_Val AS tk8Value,
                       one_Ded.Tk9_Val AS tk9Value,
                       one_Ded.Tk10_Val AS tk10Value,
                       ded_class.[Description] AS deductionClass,
                       ded_type.Deduction_Type AS strdeductionType,
                       emp_type.Employee_Type_Id AS employeeTypeId,
                       one_Ded.Note AS note,
                       NULL AS workStartDate,
                       NULL AS effectiveDate
                FROM #tmp_gross_lines tcg
                    INNER JOIN CapsPay.Tc_Timecard_Header tch
                        ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
                    INNER JOIN CapsPay.Pa_Batch pb
                        ON tch.Batch_Id = pb.Batch_Id
                           AND pb.Is_Deleted = 0
                    INNER JOIN CapsPay.Pr_Invoice inv
                        ON pb.Invoice_Id = inv.Invoice_Id
                           AND inv.Invoice_Group_Id = @P_Invoice_Group_Id
                           AND inv.Is_Deleted = 0
                    INNER JOIN CapsPay.Cl_Project proj
                        ON pb.Project_Id = proj.Project_Id
                           AND proj.Is_Deleted = 0
                    INNER JOIN CapsPay.Cl_Client cl
                        ON proj.Client_Id = cl.Client_Id
                           AND cl.Is_Deleted = 0
                    --LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                    --                                                              AND tcha.is_deleted = 0
                    --INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                    --                                               AND tcd.is_deleted = 0
                    -- INNER JOIN      #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
                    INNER JOIN CapsPay.Hg_Union_Contract un_cont
                        ON ISNULL(tcg.Contract_Id, tch.Contract_Id) = un_cont.Contract_Id
                           AND ISNULL(tcg.Union_Local_Id, tch.Union_Local_Id) = un_cont.Union_Local_Id
                           AND un_cont.Is_Deleted = 0
                    INNER JOIN CapsPay.Eo_Eor_Employee emp
                        ON tch.Eor_Employee_Id = emp.Eor_Employee_Id
                           AND cl.Eor_Id = emp.Eor_Id
                           AND emp.Is_Deleted = 0
                    INNER JOIN CapsPay.Eo_Eor_Employee_Master emp_m
                        ON emp_m.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
                           AND emp_m.Is_Deleted = 0
                    INNER JOIN CapsPay.Aa_Employee_Type emp_type
                        ON emp.Employee_Type_Id = emp_type.Employee_Type_Id
                           AND emp_type.Is_Deleted = 0
                    INNER JOIN CapsPay.Tc_Timecard_Deduction one_Ded
                        ON tch.Timecard_Header_Id = one_Ded.Timecard_Header_Id
                           -- AND one_Ded.is_not_taken = 0
                           AND one_Ded.Is_Deleted = 0
                    INNER JOIN CapsPay.Pr_Deduction_Type ded_type
                        ON one_Ded.Deduction_Type_Id = ded_type.Deduction_Type_Id
                           AND ded_type.Is_Deleted = 0
                    INNER JOIN CapsPay.Pr_Deduction_Class ded_class
                        ON ded_type.Deduction_Class_Id = ded_class.Deduction_Class_Id
                           AND ded_class.Is_Deleted = 0
                    LEFT OUTER JOIN CapsPay.Pr_Deduction_Limit ded_Limit
                        ON ded_class.Symmetry_Tax_Id = ded_Limit.Symmetry_Tax_Id
                           AND ded_Limit.[Year] = YEAR(@P_Pay_Date)
                           AND ded_Limit.Is_Deleted = 0
                    LEFT OUTER JOIN CapsPay.Eo_Eor_Employee_Deduction eor_ded
                        ON one_Ded.Eor_Employee_Deduction_Id = eor_ded.Eor_Employee_Deduction_Id
                           AND eor_ded.Is_Deleted = 0
                    LEFT OUTER JOIN CapsPay.Hg_Union_Contract_Deduction un_ded
                        ON one_Ded.Union_Contract_Deduction_Id = un_ded.Union_Contract_Deduction_Id
                           AND un_ded.Is_Deleted = 0
                    LEFT OUTER JOIN CapsPay.Pa_Batch_Deduction pb_ded
                        ON pb_ded.Batch_Deduction_Id = one_Ded.Batch_Deduction_Id
                           AND pb_ded.Is_Deleted = 0
                    LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
                        ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                           AND tcha.Is_Deleted = 0
                WHERE tch.Is_Deleted = 0
                      AND ISNULL(tcha.Is_Negative_Adjustment, 0) = 0
                      AND
                      (
                          (
                              one_Ded.Is_One_Time_Deduction = 1
                              AND eor_ded.Eor_Employee_Deduction_Id IS NULL
                              AND un_ded.Union_Contract_Deduction_Id IS NULL
                              AND pb_ded.Batch_Deduction_Id IS NULL
                          )
                          OR
                          (
                              (one_Ded.Update_Count > 0)
                              AND
                              (
                                  (
                                      eor_ded.Eor_Employee_Deduction_Id IS NOT NULL
                                      AND eor_ded.Is_Deleted = 0
                                      AND eor_ded.Is_Active = 1
                                  )
                                  OR
                                  (
                                      un_ded.Union_Contract_Deduction_Id IS NOT NULL
                                      AND un_ded.Is_Deleted = 0
                                      AND un_ded.Is_Active = 1
                                  )
                                  OR
                                  (
                                      pb_ded.Batch_Deduction_Id IS NOT NULL
                                      AND pb_ded.Is_Deleted = 0
                                  )
                              )
                          )
                      )
            ) AS a;



            /*BELOW QUERY IS TO IDENTIFY LAST CANADA DEDUCTION TO SET TAXES*/
            UPDATE t
            SET isLastCanadaDeduction = 1
            FROM #tmp_results t
                JOIN
                (
                    SELECT res.timecardHeaderId,
                           res.workPeriod,
                           MAX(res.timecardDeductionId) AS timecardDeductionId
                    FROM #tmp_results res
                    WHERE res.strdeductionType LIKE 'CAN-%'
                          AND isPreTax = 0
                    GROUP BY res.timecardHeaderId,
                             res.workPeriod
                ) AS a
                    ON a.timecardDeductionId = t.timecardDeductionId
                       AND a.timecardHeaderId = t.timecardHeaderId
                       AND a.workPeriod = t.workPeriod;


            INSERT CapsPay.API_Log
            (
                Method_Name,
                Step,
                Created_On
            )
            VALUES
            ('usp_gtn_get_all_deduction_list_Performance1', 5.1, GETDATE());

            IF EXISTS (SELECT 1 FROM #tmp_results WHERE description LIKE 'CANADA%')
            BEGIN
                SELECT *
                FROM #tmp_results
                -- Zero Net Deduction should always be last
                ORDER BY eorEmployeeId,
                         isZeroNet,
                         isPreTax DESC,
                         Priority,
                         payFrequency,
                         employeeType,
                         batchId,
                         startOfWeek,
                         timecardHeaderId,
                         IIF(description = 'CANADA FEDERAL TAX', 1, 999);
            END;
            ELSE
            BEGIN
                SELECT *
                FROM #tmp_results
                -- Zero Net Deduction should always be last
                ORDER BY eorEmployeeId,
                         isZeroNet,
                         isPreTax DESC,
                         Priority,
                         payFrequency,
                         employeeType,
                         batchId,
                         startOfWeek,
                         timecardHeaderId;
            END;
        END;


        INSERT CapsPay.API_Log
        (
            Method_Name,
            Step,
            Created_On
        )
        VALUES
        ('usp_gtn_get_all_deduction_list_Performance1', 6, GETDATE());
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH;
END;

