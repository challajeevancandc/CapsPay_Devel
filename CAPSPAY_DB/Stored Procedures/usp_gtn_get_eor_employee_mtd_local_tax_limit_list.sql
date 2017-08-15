SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_gtn_get_eor_employee_mtd_local_tax_limit_list] @P_Eor_Employee_Id  INT,
                                                                               @P_Invoice_Group_Id BIGINT,
                                                                               @P_Pay_Date         DATE,
                                                                               @P_Eor_Id           TINYINT
AS
  BEGIN
      IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
        DROP TABLE #tmp_gross_lines

      SELECT *
      INTO   #tmp_gross_lines
      FROM   (--Gross
SELECT ig.Invoice_Group_Id ,
       loc.Location_Id ,
       tcg.G_Gross AS pay_amount ,
       ps.Pay_Sheet_Id
FROM   CapsPay.Tc_Timecard_Header tch ( NOLOCK )
       INNER JOIN CapsPay.Tc_Timecard_Day tcd ( NOLOCK ) ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id
                                                            AND tcd.Is_Deleted = 0
       INNER JOIN CapsPay.Tc_Timecard_Gross tcg ( NOLOCK ) ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                                                              AND tcg.Timecard_Day_Id = tcd.Timecard_Day_Id
                                                              AND tcg.Is_Deleted = 0
       INNER JOIN CapsPay.Pa_Batch pb ( NOLOCK ) ON pb.Batch_Id = tch.Batch_Id
                                                    AND pb.Is_Deleted = 0
       INNER JOIN CapsPay.Pr_Invoice inv ( NOLOCK ) ON inv.Invoice_Id = pb.Invoice_Id
                                                       AND inv.Is_Deleted = 0
       INNER JOIN CapsPay.Pr_Invoice_Group ig ( NOLOCK ) ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
                                                            AND ig.Is_Deleted = 0
       INNER JOIN CapsPay.Em_Occupation occ ( NOLOCK ) ON occ.Occupation_Id = COALESCE(tcg.Occupation_Id, tcd.Occupation_Id, tch.Occupation_Id)
                                                          AND occ.Is_Deleted = 0
       INNER JOIN CapsPay.Cl_Project_Location proj_loc ( NOLOCK ) ON proj_loc.Project_Location_Id = COALESCE(tcg.Project_Location_Id, tcd.Project_Location_Id, tch.Project_Location_Id)
                                                                     AND proj_loc.Is_Deleted = 0
       INNER JOIN CapsPay.Su_Location loc ( NOLOCK ) ON loc.Location_Id = COALESCE(proj_loc.Location_Id, tcd.Location_Id)
                                                        AND loc.Is_Deleted = 0
       INNER JOIN CapsPay.Ps_Pay_Sheet ps ( NOLOCK ) ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                                                        AND ps.Is_Deleted = 0
WHERE  tch.Is_Deleted = 0
       AND ig.Invoice_Group_Id = @P_Invoice_Group_Id
UNION ALL
--Hour card expenses with no timecard day
SELECT ig.Invoice_Group_Id ,
       loc.Location_Id ,
       tcg.G_Gross AS pay_amount ,
       ps.Pay_Sheet_Id
FROM   CapsPay.Tc_Timecard_Header tch ( NOLOCK )
       INNER JOIN CapsPay.Tc_Timecard_Gross tcg ( NOLOCK ) ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                                                              AND tcg.Is_Deleted = 0
       INNER JOIN CapsPay.Pa_Batch pb ( NOLOCK ) ON pb.Batch_Id = tch.Batch_Id
                                                    AND pb.Is_Deleted = 0
       INNER JOIN CapsPay.Pr_Invoice inv ( NOLOCK ) ON inv.Invoice_Id = pb.Invoice_Id
                                                       AND inv.Is_Deleted = 0
       INNER JOIN CapsPay.Pr_Invoice_Group ig ( NOLOCK ) ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
                                                            AND ig.Is_Deleted = 0
       INNER JOIN CapsPay.Em_Occupation occ ( NOLOCK ) ON occ.Occupation_Id = COALESCE(tcg.Occupation_Id, tch.Occupation_Id)
                                                          AND occ.Is_Deleted = 0
       INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ ( NOLOCK ) ON sched_occ.Schedule_Occupation_Id = occ.Schedule_Occupation_Id
                                                                         AND sched_occ.Is_Deleted = 0
       INNER JOIN CapsPay.Cl_Project_Location proj_loc ( NOLOCK ) ON proj_loc.Project_Location_Id = ISNULL(
                                                                                                              tcg.Project_Location_Id ,
                                                                                                              tch.Project_Location_Id
                                                                                                          )
                                                                     AND proj_loc.Is_Deleted = 0
       INNER JOIN CapsPay.Su_Location loc ( NOLOCK ) ON loc.Location_Id = proj_loc.Location_Id
                                                        AND loc.Is_Deleted = 0
       INNER JOIN CapsPay.Ps_Pay_Sheet ps ( NOLOCK ) ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                                                        AND ps.Is_Deleted = 0
WHERE  tch.Is_Deleted = 0
       AND tcg.Timecard_Day_Id IS NULL
       AND ig.Invoice_Group_Id = @P_Invoice_Group_Id
--Expenses
UNION ALL
SELECT ig.Invoice_Group_Id ,
       loc.Location_Id ,
       tce.Expense_Amount AS pay_amount ,
       ps.Pay_Sheet_Id
FROM   CapsPay.Tc_Timecard_Header tch ( NOLOCK )
       INNER JOIN CapsPay.Tc_Expense tce ( NOLOCK ) ON tce.Timecard_Header_Id = tch.Timecard_Header_Id
                                                       AND tce.Is_Deleted = 0
       INNER JOIN CapsPay.Pa_Batch pb ( NOLOCK ) ON pb.Batch_Id = tch.Batch_Id
                                                    AND pb.Is_Deleted = 0
       INNER JOIN CapsPay.Pr_Invoice inv ( NOLOCK ) ON inv.Invoice_Id = pb.Invoice_Id
                                                       AND inv.Is_Deleted = 0
       INNER JOIN CapsPay.Pr_Invoice_Group ig ( NOLOCK ) ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
                                                            AND ig.Is_Deleted = 0
       INNER JOIN CapsPay.Em_Occupation occ ( NOLOCK ) ON occ.Occupation_Id = tch.Occupation_Id
       INNER JOIN CapsPay.Cl_Project_Location proj_loc ( NOLOCK ) ON proj_loc.Project_Location_Id = ISNULL(
                                                                                                              tce.Project_Location_Id ,
                                                                                                              tch.Project_Location_Id
                                                                                                          )
                                                                     AND proj_loc.Is_Deleted = 0
       INNER JOIN CapsPay.Su_Location loc ( NOLOCK ) ON loc.Location_Id = COALESCE(tce.Location_Id, proj_loc.Location_Id, tch.Location_Id)
                                                        AND loc.Is_Deleted = 0
       INNER JOIN CapsPay.Ps_Pay_Sheet ps ( NOLOCK ) ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                                                        AND ps.Is_Deleted = 0
WHERE  tch.Is_Deleted = 0
       AND ISNULL(tch.Timecard_Type_Id, 0) != 5
       AND ig.Invoice_Group_Id = @P_Invoice_Group_Id
--Other Pay
UNION ALL
SELECT ig.Invoice_Group_Id ,
       loc.Location_Id ,
       tco.Other_Pay_Total_Gross AS pay_amount ,
       ps.Pay_Sheet_Id
FROM   CapsPay.Tc_Timecard_Header tch ( NOLOCK )
       INNER JOIN CapsPay.Tc_Other_Pay tco ( NOLOCK ) ON tco.Timecard_Header_Id = tch.Timecard_Header_Id
                                                         AND tco.Is_Deleted = 0
       INNER JOIN CapsPay.Pa_Batch pb ( NOLOCK ) ON pb.Batch_Id = tch.Batch_Id
                                                    AND pb.Is_Deleted = 0
       INNER JOIN CapsPay.Pr_Invoice inv ( NOLOCK ) ON inv.Invoice_Id = pb.Invoice_Id
                                                       AND inv.Is_Deleted = 0
       INNER JOIN CapsPay.Pr_Invoice_Group ig ( NOLOCK ) ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
                                                            AND ig.Is_Deleted = 0
       INNER JOIN CapsPay.Cl_Project_Location proj_loc ( NOLOCK ) ON proj_loc.Project_Location_Id = tch.Project_Location_Id
                                                                     AND proj_loc.Is_Deleted = 0
       INNER JOIN CapsPay.Su_Location loc ( NOLOCK ) ON loc.Location_Id = proj_loc.Location_Id
                                                        AND loc.Is_Deleted = 0
       INNER JOIN CapsPay.Ps_Pay_Sheet ps ( NOLOCK ) ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                                                        AND ps.Is_Deleted = 0
WHERE  tch.Is_Deleted = 0
       AND ISNULL(tch.Timecard_Type_Id, 0) != 5
       AND ig.Invoice_Group_Id = @P_Invoice_Group_Id) AS a

      CREATE INDEX Ix_#tmp_gross_lines_pay_sheet_id
        ON #tmp_gross_lines(pay_sheet_id, location_id)

      SELECT          tax_type.tax_type AS localTaxCode,
                      tax_type.[description] AS localTaxDesc,
                      tax_limits.tax_limit_amount taxLimit,
                      city_tax_type.tax_type AS cityTaxCode,
                      city_tax_type.[description] AS cityTaxDesc,
                      tax_limits.city_tax_rates AS cityTaxAmount,
                      SUM(tcg.pay_amount) AS mtdWages
      FROM            #tmp_gross_lines tcg
      INNER JOIN      Capspay.Ps_Pay_Sheet ps ON tcg.pay_sheet_id = ps.pay_sheet_id
                                                 AND ps.eor_employee_id = @P_Eor_Employee_Id
                                                 AND YEAR(ps.pay_date) = YEAR(@P_Pay_Date)
                                                 AND MONTH(ps.pay_date) = MONTH(@P_Pay_Date)
                                                 AND ps.pay_date <= @P_Pay_Date
                                                 AND ps.is_deleted = 0
      INNER JOIN      Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = ps.invoice_group_id
                                                     AND ig.eor_id = @P_Eor_Id
                                                     AND ig.is_deleted = 0
      INNER JOIN      Capspay.Pr_Tax_Limits tax_limits ON tcg.location_id = tax_limits.location_id
                                                          AND tax_limits.is_deleted = 0
                                                          AND tax_limits.tax_limit_frequency = 'Monthly'
      INNER JOIN      Capspay.Pr_Tax_Type tax_type ON tax_type.tax_type_id = tax_limits.tax_type_id
                                                      AND tax_type.is_deleted = 0
      LEFT OUTER JOIN Capspay.Pr_Tax_Type city_tax_type ON city_tax_type.tax_type_id = tax_limits.city_tax_type_id
      WHERE           (ig.is_finalized = 1
                            OR ig.invoice_group_id = @P_Invoice_Group_Id)
      GROUP           BY
        tax_type.tax_type,
        tax_type.description,
        tax_limits.tax_limit_amount,
        city_tax_type.tax_type,
        city_tax_type.[description],
        tax_limits.city_tax_rates
  END

GO
