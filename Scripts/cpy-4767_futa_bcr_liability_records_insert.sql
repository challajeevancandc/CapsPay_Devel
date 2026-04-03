-- Created by GitHub Copilot in SSMS - review carefully before executing
DECLARE @P_Tax_Type_Id INT = 13341;
DECLARE @P_Pay_Year INT = 2026;
DECLARE @P_Updated_By INT = 10347;
DECLARE @P_Wage_Limit DECIMAL(18,2) = 7000.00;

WITH BaseData AS (
    SELECT tch.Timecard_Header_Id,
           tax.Tax_Type_Id,
           pt.Is_Employer,
           pt.Country,
           tax.Work_State,
           tax.Amount AS Bill_Amount,
           tax.Amount_Billed_On,
           SUM(tax.Amount_Billed_On) OVER (PARTITION BY ps.eor_employee_id 
                                           ORDER BY tch.Timecard_Header_Id, tax.Created_On 
                                           ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS Running_Total_Uncapped,
           SUM(tax.Amount_Billed_On) OVER (PARTITION BY ps.eor_employee_id 
                                           ORDER BY tch.Timecard_Header_Id, tax.Created_On 
                                           ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING) AS Previous_Running_Total,
           tax.Taxable_Amount,
           tax.Tax_Rate,
           pt.Tax_Type,
           ps.Pay_Year_Month,
           tax.Created_On Bill_Record_Created_On,
           ps.eor_employee_id,
           ig.client_id,
           tch.Timecard_Header_Adjusted_From_Id as Timecard_Header_Void_Id
    FROM CapsPay.Ps_Pay_Sheet ps
             JOIN CapsPay.Pr_Invoice_Group ig
                  ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                      AND ig.Is_Deleted = 0
             JOIN CapsPay.Tc_Timecard_Header tch
                  ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                      AND tch.Is_Deleted = 0
             JOIN CapsPay.Tc_Timecard_Billing_Tax tax
                  ON tax.Timecard_Header_Id = tch.Timecard_Header_Id
                      AND tax.Is_Deleted = 0
             JOIN CapsPay.Pr_Tax_Type pt
                  ON tax.Tax_Type_Id = pt.Tax_Type_Id
                      AND pt.Is_Deleted = 0
            
    WHERE ps.Is_Deleted = 0
      AND tax.Tax_Type_Id = @P_Tax_Type_Id
      AND ig.Is_Sent_TO_Accounting = 1
      AND ps.Pay_Year = @P_Pay_Year
      AND ISNULL(tax.Amount,0.00) != 0
      --AND ps.eor_employee_id = 2057685
)


SELECT Timecard_Header_Id,
       Tax_Type_Id,
       NULL AS State_W4_Effective_Date,
       CASE WHEN Is_Employer = 1 THEN 0 ELSE 1 END AS Is_Employee_Tax,
       0 AS Is_Supplemental_Pay,
       0 AS Is_Pending,
       Country,
       work_state as State,
       round(CASE 
           WHEN ISNULL(Previous_Running_Total, 0) >= @P_Wage_Limit THEN 0.00
           WHEN ISNULL(Previous_Running_Total, 0) + Amount_Billed_On > @P_Wage_Limit 
               THEN ((@P_Wage_Limit - ISNULL(Previous_Running_Total, 0)) / Amount_Billed_On) * Bill_Amount
           ELSE Bill_Amount
       END,2) AS Cost_Amount,
       CASE 
           WHEN ISNULL(Previous_Running_Total, 0) >= @P_Wage_Limit THEN 0.00
           WHEN ISNULL(Previous_Running_Total, 0) + Amount_Billed_On > @P_Wage_Limit 
               THEN ((@P_Wage_Limit - ISNULL(Previous_Running_Total, 0)) ) 
           ELSE Amount_Billed_On
       END as Cost_Amount_Calculated_On,
       Taxable_Amount,
       Tax_Rate,
       CONCAT(tax_states.state_num, '-000-0000') AS Geocode,
       Pay_Year_Month,
       NULL AS Orig_Pay_Year_Month,
       Tax_Type,
       0 AS Is_Deleted,
       0 AS Update_Count,
       GETDATE() AS Created_On,
       NULL AS Updated_On,
       @P_Updated_By AS Updated_By,
       Timecard_Header_Void_Id AS Timecard_Header_Void_Id,
       0 AS Is_Courtesy_Tax,
       0 AS Is_Tax_Relief,
       Bill_Record_Created_On,
       eor_employee_id,
       Client_Id,
       bill_amount,
       Amount_Billed_On,
       CASE 
           WHEN Running_Total_Uncapped > @P_Wage_Limit THEN @P_Wage_Limit
           ELSE Running_Total_Uncapped
       END AS Running_Amount_Calculated_On_Total,
       Previous_Running_Total
FROM BaseData base
left join capspay.pr_tax_states tax_states on base.Work_State = tax_states.state_code
Order by Bill_Record_Created_On

