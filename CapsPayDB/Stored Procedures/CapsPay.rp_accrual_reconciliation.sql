SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
ALTER  PROCEDURE [CapsPay].[rp_accrual_reconciliation]
                             @pidClient BIGINT,
    @pidProject BIGINT,
    @pAggregateBy VARCHAR(50) 
AS
SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
BEGIN
-- This procedure was converted on Wed Feb 18 14:37:37 2015 using Ispirer SQLWays 6.0 Build 2631 64bit Licensed to CAPS Payroll - David Lee - US (Professional License, Ispirer SQLWays 6.0 MySQL to MSSQLServer Database Migration Tool, 200 GB, 3000 Tables, 175000 LOC, 12 Months, 20150815).

-- --------------------------------------------------------------------------------
-- Target DB:   CAPS_PAY
--
-- Description: Reconciles accruals with payouts, showing outstanding balances
--
-- Params:      see above
--
-- Test:       
-- CALL rp_accrual_reconciliation (7937,null,'Project')
--
-- History:     12/13/2011 - Manus Dennison
--                  Created SP
--
-- --------------------------------------------------------------------------------
   SET @pidClient =(CASE WHEN @pidClient = 0 THEN NULL ELSE @pidClient END)
   SET @pidProject =(CASE WHEN @pidProject = 0 THEN NULL ELSE @pidProject END)
   SELECT   cl.Client_Id,
    cl.client_name,
    cl.am_customer_num,
    CASE WHEN ISNULL(@pAggregateBy,'') = 'Project' THEN proj.proj_name ELSE cl.client_name END AS aggregateBy,
    CONCAT((ISNULL(CONCAT(MAX(em.Last_Name),', '),'')), ISNULL(MAX(em.First_Name),'')) AS EmployeeName,
    CONCAT('xxx-xx-', SUBSTRING(em.SSN, 6, 4)) AS SSN_masked,
    em.SSN,
    em.is_Corp_ind,
    frtype.fringe_type,
    SUM(ISNULL(tc_fringe.fringe_amount,0)) AS fringeAmount,
    SUM(CONVERT(INT,ISNULL(payout.fringePayout,0))) AS fringePayout,
    MIN(tch.Start_Of_Week) AS min_work_date,
    MAX(tch.Start_Of_Week) AS max_work_date
   FROM CapsPay.Tc_Timecard_Header tch
   INNER JOIN CapsPay.Pa_Batch pb ON pb.Batch_Id = tch.batch_id AND pb.Is_Deleted=0
   INNER JOIN CapsPay.Cl_Project proj ON proj.Project_Id = pb.Project_Id AND proj.Is_Deleted = 0
   INNER JOIN CapsPay.Cl_Client cl ON cl.Client_Id = proj.Client_Id AND cl.Is_Deleted = 0
   INNER JOIN CapsPay.Em_Project_Employee proj_emp ON proj_emp.Project_Employee_Id = tch.Project_Employee_Id AND proj_emp.Is_Deleted = 0
   INNER JOIN CapsPay.Em_Employee em ON em.Employee_Id = proj_emp.Employee_Id AND em.Is_Deleted = 0
   INNER JOIN CapsPay.Tc_Fringe tc_fringe ON tch.timecard_header_id =  tc_fringe.Timecard_Header_Id AND tc_fringe.Is_Deleted = 0
   INNER JOIN CapsPay.Fr_Fringe_Line frline ON frline.Fr_Fringe_Line_Id = tc_fringe.Fr_Fringe_Line_Id --AND frline.Is_Deleted = 0
   INNER JOIN CapsPay.Fr_Fringe_Type frtype ON frtype.Fr_Fringe_Type_Id = frline.Fr_Fringe_Type_Id --AND frtype.Is_Deleted = 0
   LEFT JOIN (SELECT tch.Project_Employee_Id,
                tcg.Tc_Fringe_Payout_Id,
                 SUM(ISNULL(tcg.g_gross,0)) AS fringePayout FROM CapsPay.Pa_Batch pb
   JOIN CapsPay.Tc_Timecard_Header tch ON tch.Batch_Id = pb.Batch_Id AND tch.Is_Deleted= 0
   JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id AND tcg.Is_Deleted = 0
   WHERE pb.Batch_Type = 'Accr-Payout' AND tcg.Tc_Fringe_Payout_Id IS NOT NULL AND pb.Is_Deleted = 0
   GROUP BY tch.Project_Employee_Id,tcg.Tc_Fringe_Payout_Id) AS payout ON payout.Project_Employee_Id =  tch.Project_Employee_Id AND tc_fringe.Tc_Fringe_Id =  payout.Tc_Fringe_Payout_Id 
   WHERE cl.Client_Id = ISNULL(@pidClient, cl.Client_Id)
   AND proj.Project_Id = ISNULL(@pidProject,proj.Project_Id)
   --AND pb.Batch_Status != 'Open'
   --AND frline.Is_Pay_To_Employee=0
   --AND frline.Is_Bill_To_Client = 0
   --AND tc_fringe.Fringe_Amount != 0
   --AND tch.Is_Deleted = 0

   GROUP BY cl.Client_Id, cl.Client_Name,cl.Am_Customer_Num, CASE WHEN ISNULL(@pAggregateBy, '') = 'Project' THEN proj.proj_name ELSE cl.client_name END,
   CONCAT((ISNULL(CONCAT(em.Last_Name,', '),'')), ISNULL(em.First_Name,''),'xxx-xx-', SUBSTRING(em.SSN, 6, 4)),em.SSN,
   em.is_Corp_ind,frtype.fringe_type
   ORDER BY cl.client_name,aggregateBy,CONCAT((ISNULL(CONCAT(MAx(em.Last_Name),', '),'')), ISNULL(MAx(em.First_Name),'')),em.SSN
END

EXEC CapsPay.[rp_accrual_reconciliation] 8052,3405,'Project'

--SELECT TOP 10 Project_Employee_Id,* FROM CapsPay.Tc_Timecard_Header


