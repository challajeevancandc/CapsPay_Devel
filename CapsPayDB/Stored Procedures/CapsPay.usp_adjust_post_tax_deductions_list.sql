SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE [CapsPay].[usp_adjust_post_tax_deductions_list]
    @P_Invoice_Group_Id BIGINT,
    @P_Eor_Employee_Id INT
AS
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    BEGIN
        SELECT   tc_ded.Timecard_Deduction_Id AS timecardDeductionId,
				 tc_ded.Timecard_Header_Id AS timecardHeaderId,
				 ded_type.Deduction_Type_Id AS deductionTypeId,
				 ISNULL(tc_ded.Eor_Employee_Deduction_Id, 0) AS eorEmployeeDeductionId,
				 ISNULL(tc_ded.Union_Contract_Deduction_Id, 0) AS contractUnionDeductionId,
				 ISNULL(tc_ded.Batch_Deduction_Id, 0) AS batchDeductionId,
				 ISNULL(tc_ded.Eor_Employee_Garnishment_Id, 0) AS eorEmployeeGarnishmentId,
				 ISNULL(tc_ded.Eor_Employee_Minor_Trust_Fund_Id, 0) AS eorEmployeeMinorTrustFundId,
				 ISNULL(tc_ded.Client_Prod_Job_Num_Id, 0) AS clientProductionJobNumberId,
				 ISNULL(tc_ded.Deduction_Date, '') AS deductionDate,
				 tc_ded.Amount AS amount,
				 tc_ded.Amount_Calculated_On AS amountCalculatedOn,
				 tc_ded.Is_Not_Taken AS isNotTaken,
				 tc_ded.Is_One_Time_Deduction AS isOneTimeDeduction,
				 tc_ded.Is_Zero_Net AS isZeroNet,
				 tc_ded.Calc_By AS calculateBy,
				 tc_ded.Calc_Rate AS calculateRate,
				 ISNULL(tc_ded.Pr_Vendor_Id, 0) AS vendorId,
				 tc_ded.Tk1_Val AS tk1Value,
				 tc_ded.Tk2_Val AS tk2Value,
				 tc_ded.Tk3_Val AS tk3Value,
				 tc_ded.Tk4_Val AS tk4Value,
				 tc_ded.Tk5_Val AS tk5Value,
				 tc_ded.Tk6_Val AS tk6Value,
				 tc_ded.Tk7_Val AS tk7Value,
				 tc_ded.Tk8_Val AS tk8Value,
				 tc_ded.Tk9_Val AS tk9Value,
				 tc_ded.Tk10_Val AS tk10Value,
				 tc_ded.Note AS note,
				 tc_ded.Is_Deleted AS deleted,
				 tc_ded.Update_Count AS updateCount,
				 tc_ded.Created_On AS createDatetime,
				 tc_ded.Updated_On AS updateDatetime,
				 tc_ded.Updated_By AS updateUser,

				 ps.Invoice_Group_Id AS invoiceGroupId,
                 ps.Eor_Employee_Id AS eorEmployeeId,
                 ps.Pay_Date AS payDate,
                Concat('xxx-xx-',right(ps.Ssn,4)) AS ssn,
                 ps.Eor_Loan_Out_Corp_Id AS eorLoanOutCorpId,
                 ps.Last_Name AS lastName,
                 ps.First_Name AS firstName,
                 ps.Middle_Initial AS middleInitial,
                 ps.Net_Amount AS netAmount,
                 ISNULL(eor_loc_corp.Corp_Name, '') AS corpName,
                 ISNULL(eor_loc_corp.Fed_Id, '') AS federalId,
                 IIF(pb.Batch_Type = 'Adjustment', 1, 0) AS isAdjustmentBatch,
                 ps.Pay_Sheet_Id AS paySheetId,
                 ded_type.Deduction_Type AS deductionType,
                 ded_type.Description AS description,
                 SUM(tc_ded.Amount) OVER() AS totalDeductionAmount
        FROM     CapsPay.Ps_Pay_Sheet ps
                 INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted = 0                                                              
                 INNER JOIN CapsPay.Tc_Timecard_Deduction tc_ded ON tc_ded.Timecard_Header_Id = tch.Timecard_Header_Id AND tc_ded.Is_Deleted = 0
				 INNER JOIN CapsPay.Pa_Batch pb ON tch.Batch_Id = pb.Batch_Id
                                                   AND pb.Is_Deleted = 0
                 LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp eor_loc_corp ON eor_loc_corp.Eor_Loan_Out_Corp_Id = ps.Eor_Loan_Out_Corp_Id
                                                                        AND eor_loc_corp.Is_Deleted = 0
                 INNER JOIN CapsPay.Pr_Deduction_Type ded_type ON ded_type.Deduction_Type_Id = tc_ded.Deduction_Type_Id
                                                                 AND ded_type.Is_Active = 1
																 AND ded_type.Is_Deleted = 0
                 INNER JOIN CapsPay.Pr_Deduction_Class ded_class ON ded_class.Deduction_Class_Id = ded_type.Deduction_Class_Id
        WHERE    tc_ded.Is_Deleted = 0
                 AND ps.Is_Deleted = 0
                 AND ded_class.Description IN ( 'Union Dues', 'Post-tax Other',
                                                'CANADA TAXES' )
                 AND ps.Invoice_Group_Id = @P_Invoice_Group_Id
                 AND ps.Eor_Employee_Id = @P_Eor_Employee_Id
        ORDER BY ps.Last_Name,
                 ps.First_Name,
                 ps.Ssn,
                 ded_type.Deduction_Type_Id,
                 ps.Pay_Date;
    END;
GO