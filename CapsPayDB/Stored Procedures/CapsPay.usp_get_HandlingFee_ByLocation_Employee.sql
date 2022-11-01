SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_get_HandlingFee_ByLocation_Employee]
@P_Invoice_Group_Id BIGINT
AS
BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      DECLARE @V_num_Of_Inv INT = 0

      SET @V_num_Of_Inv = (SELECT COUNT(*)
                           FROM   CapsPay.Pr_Invoice
                           WHERE  invoice_group_id = @P_Invoice_Group_Id
                                  AND is_deleted = 0)

      BEGIN TRY
          IF @P_Invoice_Group_Id IS NULL
           
            RETURN;

DROP TABLE IF EXISTS #temp_gross_list;
SELECT a.Timecard_Header_Id,
       a.Location_Id,
       a.Geocode,
       SUM(a.pay_amount) AS payamount,
       a.Project_Location_Id,
       a.Project_Employee_Id,
       a.isCfwtExempt
INTO #temp_gross_list
FROM
(
    SELECT tch.Timecard_Header_Id,
           tcg.Location_Id,
           tcg.Geocode,
           tcg.G_Gross AS pay_amount,
           tcg.Project_Location_Id,
           tcg.Project_Employee_Id,
           COALESCE(tcg.Is_Cfwt_Exempt, tch.Is_Cfwt_Exempt, 0) AS isCfwtExempt
    FROM CapsPay.Tc_Timecard_Header tch
        INNER JOIN CapsPay.Tc_Timecard_Gross tcg
            ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tcg.Is_Deleted = 0
        INNER JOIN CapsPay.Pa_Batch pb
            ON pb.Batch_Id = tch.Batch_Id
               AND pb.Is_Deleted = 0
        INNER JOIN CapsPay.Pr_Invoice inv
            ON inv.Invoice_Id = pb.Invoice_Id
               AND inv.Is_Deleted = 0
        INNER JOIN CapsPay.Pr_Invoice_Group ig
            ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
               AND ig.Is_Deleted = 0
    WHERE tch.Is_Deleted = 0
          AND ig.Invoice_Group_Id = @P_Invoice_Group_Id
          AND tcg.Is_Taxable = 1
    UNION ALL
    SELECT tch.Timecard_Header_Id,
           tce.Location_Id,
           cpl.Geocode,
           tce.Expense_Amount AS pay_amount,
           tce.Project_Location_Id,
           tch.Project_Employee_Id,
           COALESCE(tch.Is_Cfwt_Exempt, 0) AS isCfwtExempt
    FROM CapsPay.Tc_Timecard_Header tch
        INNER JOIN CapsPay.Tc_Expense tce
            ON tce.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tce.Is_Deleted = 0
        INNER JOIN CapsPay.Pa_Batch pb
            ON pb.Batch_Id = tch.Batch_Id
               AND pb.Is_Deleted = 0
        INNER JOIN CapsPay.Pr_Invoice inv
            ON inv.Invoice_Id = pb.Invoice_Id
               AND inv.Is_Deleted = 0
        INNER JOIN CapsPay.Pr_Invoice_Group ig
            ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
               AND ig.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Project_Location cpl
            ON cpl.Project_Location_Id = tce.Project_Location_Id
               AND cpl.Is_Deleted = 0
    WHERE tch.Is_Deleted = 0
          AND ig.Invoice_Group_Id = @P_Invoice_Group_Id
          AND tch.Timecard_Type_Id != 5
          AND tce.Is_Taxable = 1
    UNION ALL
    SELECT tch.Timecard_Header_Id,
           tch.Location_Id,
           cpl.Geocode,
           tco.Other_Pay_Total_Gross AS pay_amount,
           tch.Project_Location_Id,
           tch.Project_Employee_Id,
           COALESCE(tch.Is_Cfwt_Exempt, 0) AS isCfwtExempt
    FROM CapsPay.Tc_Timecard_Header tch
        INNER JOIN CapsPay.Tc_Other_Pay tco
            ON tco.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tco.Is_Deleted = 0
        INNER JOIN CapsPay.Pa_Batch pb
            ON pb.Batch_Id = tch.Batch_Id
               AND pb.Is_Deleted = 0
        INNER JOIN CapsPay.Pr_Invoice inv
            ON inv.Invoice_Id = pb.Invoice_Id
               AND inv.Is_Deleted = 0
        INNER JOIN CapsPay.Pr_Invoice_Group ig
            ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
               AND ig.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Project_Location cpl
            ON cpl.Project_Location_Id = tch.Project_Location_Id
               AND cpl.Is_Deleted = 0
        INNER JOIN CapsPay.Pr_Pay_Type pt
            ON pt.Pay_Type_Id = tco.Pay_Type_Id
               AND pt.Is_Deleted = 0
    WHERE tch.Is_Deleted = 0
          AND ig.Invoice_Group_Id = @P_Invoice_Group_Id
          AND tch.Timecard_Type_Id != 5
          AND tco.Is_Taxable = 1
) AS a
GROUP BY a.Timecard_Header_Id,
         a.Location_Id,
         a.Geocode,
         a.Project_Location_Id,
         a.Project_Employee_Id,
         a.isCfwtExempt;

DROP TABLE IF EXISTS #temp_handling_fee;
SELECT ps.Eor_Employee_Id AS eorEmployeeId,
       ISNULL(SUM(fee.Amount), 0) AS amount
INTO #temp_handling_fee
FROM CapsPay.Ps_Pay_Sheet ps
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
           AND tch.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Billing_Fee fee
        ON fee.Timecard_Header_Id = tch.Timecard_Header_Id
           AND fee.Is_Deleted = 0
    LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
        ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcha.Is_Deleted = 0
WHERE ps.Invoice_Group_Id = @P_Invoice_Group_Id
      AND ps.Is_Deleted = 0
      AND ISNULL(tcha.Is_Negative_Adjustment, 0) = 0
      AND fee.Description LIKE '%Handling%'
GROUP BY ps.Eor_Employee_Id;

DROP TABLE IF EXISTS #tresult;
SELECT emp.Eor_Employee_Id AS eorEmployeeId,
       tcg.isCfwtExempt AS isCfwtExempt,
       tch.Timecard_Header_Id AS timecardHeaderId,
       tcg.Location_Id AS locationId,
       CASE
           WHEN COALESCE(tcg.Geocode, '') > ' ' THEN
               tcg.Geocode
           WHEN COALESCE(proj_loc.Geocode, '') > ' ' THEN
               proj_loc.Geocode
           WHEN COALESCE(loc.Geocode, '') > ' ' THEN
               loc.Geocode
           ELSE
               '99-999-999999'
       END AS workGeoCode,
       COALESCE(proj_loc.City, loc.City, '') AS workCity,
       COALESCE(proj_loc.Zip, loc.Zip, '') AS workZip,
       COALESCE(st.State_Code, 'XX') AS workState,
       SUM(   CASE
                  WHEN proj_loc.Country = 'CA'
                       AND tcg.isCfwtExempt = 1 THEN
                      0
                  ELSE
                      tcg.payamount
              END
          ) AS sumTaxableAmount
INTO #tresult
FROM CapsPay.Pr_Invoice_Group ig
    INNER JOIN CapsPay.Ps_Pay_Sheet ps
        ON ps.Invoice_Group_Id = ig.Invoice_Group_Id
           AND ps.Is_Deleted = 0
    INNER JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
           AND tch.Is_Deleted = 0
    LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
        ON tch.Timecard_Header_Id = tcha.Timecard_Header_Id
           AND tcha.Is_Deleted = 0
    INNER JOIN #temp_gross_list tcg
        ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
    INNER JOIN CapsPay.Su_Location loc
        ON tcg.Location_Id = loc.Location_Id
           AND loc.Is_Deleted = 0
    LEFT OUTER JOIN CapsPay.Cl_Project_Location proj_loc
        ON tcg.Project_Location_Id = proj_loc.Project_Location_Id
           AND proj_loc.Is_Deleted = 0
    INNER JOIN CapsPay.Em_Project_Employee proj_emp
        ON tcg.Project_Employee_Id = proj_emp.Project_Employee_Id
           AND proj_emp.Is_Deleted = 0
    INNER JOIN CapsPay.Em_Employee cl_emp
        ON proj_emp.Employee_Id = cl_emp.Employee_Id
           AND cl_emp.Is_Deleted = 0
    INNER JOIN CapsPay.Eo_Eor_Employee emp
        ON emp.Eor_Employee_Id = cl_emp.Eor_Employee_Id
           AND ig.Eor_Id = emp.Eor_Id
           AND emp.Is_Deleted = 0
    INNER JOIN CapsPay.Aa_Employee_Type emp_type
        ON emp_type.Employee_Type_Id = emp.Employee_Type_Id
           AND emp_type.Is_Deleted = 0
    LEFT OUTER JOIN CapsPay.Pr_Tax_States st
        ON (
               COALESCE(tcg.Geocode, '') > ''
               AND SUBSTRING(tcg.Geocode, 1, 2) = st.State_Num
           )
    LEFT OUTER JOIN CapsPay.Eo_Eor_Loan_Out_Corp corp_fed
        ON emp.Eor_Loan_Out_Corp_Id = corp_fed.Eor_Loan_Out_Corp_Id
           AND corp_fed.Is_Deleted = 0
           AND emp_type.Employee_Type = 'CORP'
    LEFT OUTER JOIN CapsPay.Eo_Eor_Loan_Out_Corp_State corp_st
        ON corp_fed.Eor_Loan_Out_Corp_Id = corp_st.Eor_Loan_Out_Corp_Id
           AND st.[State_Code] = corp_st.[State]
           AND corp_st.Is_Deleted = 0
    INNER JOIN CapsPay.Eo_Eor_Employee_Master emp_m
        ON emp_m.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
           AND emp_m.Is_Deleted = 0
WHERE ig.Is_Sent_To_Accounting = 0
      AND ISNULL(tcha.Is_Negative_Adjustment, 0) = 0
      AND
      (
          COALESCE(emp_m.Citizen_Status, '') != 'N'
          OR COALESCE(proj_loc.Country, loc.Country) = 'US'
      ) -- Exclude any wages outside USA for Foreigners 
GROUP BY emp.Eor_Employee_Id,
         tcg.isCfwtExempt,
         tch.Timecard_Header_Id,
         tcg.Location_Id,
         tcg.Geocode,
         proj_loc.Geocode,
         loc.Geocode,
         proj_loc.City,
         loc.City,
         proj_loc.Zip,
         loc.Zip,
         st.State_Code;

DROP TABLE IF EXISTS #totalamount;
SELECT eorEmployeeId,
       SUM(sumTaxableAmount) AS amount
INTO #totalamount
FROM #tresult
GROUP BY eorEmployeeId;

SELECT t1.eorEmployeeId,
       t1.locationId,
       t1.workGeoCode,
       t1.workCity,
       t1.workState,
       t1.workZip,
       t1.sumTaxableAmount,
	   fee.amount,
       CONCAT(CONVERT(DECIMAL(2), (t1.sumTaxableAmount / t2.amount) * 100), '%') AS grossContribution,
       CONVERT(DECIMAL(16, 2), fee.amount * (t1.sumTaxableAmount / t2.amount)) AS hfByEmpLocation
FROM #tresult t1
    JOIN #totalamount t2
        ON t2.eorEmployeeId = t1.eorEmployeeId
    JOIN #temp_handling_fee fee
        ON fee.eorEmployeeId = t1.eorEmployeeId;

		  END TRY

      BEGIN CATCH
          THROW;
      END CATCH
  END

GO