SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [CapsPay].[usp_get_timecard_header_details] @P_Client_Id       INT,
                                                             @P_Project_Id      INT,                                                           
                                                             @P_Eor_Id          TINYINT,
                                                             @P_Eor_Employee_Id INT,
                                                             @P_Tch_Id          BIGINT,
                                                             @P_Ssn             VARCHAR(10)
AS
    SET Nocount ON;
    SET TRANSACTION Isolation Level READ Uncommitted;

  BEGIN     

	IF @P_Eor_Employee_Id <= 0 OR @P_Eor_Employee_Id = NULL  		 
	    SELECT 
		  TOP (1)
		  @P_Project_Id AS projectId, 
		  ISNULL(eomaster.Last_Name, em.Last_Name) AS lastName,
		  ISNULL(eomaster.First_Name, em.First_Name) AS firstName,
		  @P_Ssn AS ssn,
		  CONCAT(COALESCE(addr.Addr_Line_1, ''), ' ', COALESCE(addr.Addr_Line_2, ''), ' ',  COALESCE(addr.City, ''), ' ', COALESCE(addr.State, ''), ' ', COALESCE(addr.Zip, '')) AS fullAddress,

		  et.Employee_Type AS employeeTypeName,
		  eo_corp.Corp_Name AS corporationName,
		  aul.Union_Id AS unionId,
		  hs.Schedule_Code AS scheduleCode,
		  em.Employee_Id AS employeeId,
		  epe.Project_Employee_Id AS projectEmployeeId,
		  epe.Union_Contract_Id AS contractUnionId,
		  epe.Schedule_Id AS scheduleId,
		  epe.Wcomp_Type_Code AS wcCompcode,
		  hs.Is_Exempt_Ind AS overtimeExempt,
		  epe.Is_Restrict_To_8_Per_Day AS restrictTo8Day,
		  epe.Is_Allow_Pay_Below_Scale AS isAllowBelowScaleRate,
		  COALESCE(tch.Pay_Rate, occ.Pay_Rate) AS payRate,
		  COALESCE(tch.Rate_Units, occ.Rate_Units) AS rateUnit,
		  COALESCE(tch_sch.Occ_Code, hso.Occ_Code) AS occupationCode,
		  COALESCE(tch_sch.Description, hso.Description) AS jobTitle,
		  COALESCE(tch.Hourly_Pay_Rate, occ.Hourly_Pay_Rate) AS hourlyPayRate,
		  COALESCE(tch.Hourly_Ot_Rate, occ.Hourly_Ot_Rate) AS hourlyOtRate,
		  COALESCE(tch.Min_Call_Hrs, occ.Min_Call_Hrs) AS minCallHours,
		  COALESCE(tch.Guarantee_Hours, occ.Guarantee_Hours) AS guaranteeHours,
		  COALESCE(tch.Guarantee_Days, occ.Guarantee_Days) AS guaranteeDays,
		  COALESCE(tch.Is_Pay_Premium_Ot, occ.Is_Pay_Premium_Ot) AS isPayPremiumOt,
		  COALESCE(tch.Ot_Premium_Based_On, occ.Ot_Premium_Based_On) AS payPremiumOtBasedOn
	   FROM CapsPay.Em_Employee em
	   INNER JOIN CapsPay.Em_Project_Employee epe ON epe.Employee_Id = em.Employee_Id
	   INNER JOIN CapsPay.Cl_Client cl ON cl.Client_Id = em.Client_Id
	   INNER JOIN CapsPay.Cl_Project cp ON cp.Client_Id = cl.Client_Id AND cp.Project_Id = epe.Project_Id
	   LEFT JOIN CapsPay.Eo_Eor_Employee eo ON eo.Eor_Employee_Id = em.Eor_Employee_Id AND eo.Is_Deleted = 0 AND eo.Eor_Employee_Id = @P_Eor_Employee_Id
	   LEFT JOIN CapsPay.Eo_Eor_Employee_Master eomaster ON eomaster.Eor_Employee_Master_Id = eo.Eor_Employee_Master_Id AND eomaster.Is_Deleted = 0
	   LEFT JOIN CapsPay.Hg_Union_Contract huc ON huc.Union_Contract_Id = epe.Union_Contract_Id AND huc.Is_Deleted = 0
	   LEFT JOIN CapsPay.Ax_Union_Local aul ON aul.Union_Local_Id = huc.Union_Local_Id AND aul.Is_Deleted = 0
	   LEFT JOIN CapsPay.Hg_Schedule hs ON hs.Schedule_Id = epe.Schedule_Id
	   LEFT JOIN CapsPay.Em_Occupation occ ON occ.Project_Employee_Id = epe.Project_Employee_Id
	   LEFT JOIN CapsPay.Pa_Batch pb ON pb.Project_Id = cp.Project_Id AND pb.Is_Deleted = 0
	   LEFT JOIN CapsPay.Tc_Timecard_Header tch ON tch.Occupation_Id = occ.Occupation_Id AND tch.Batch_Id = pb.Batch_Id AND tch.Is_Deleted = 0 AND tch.Timecard_Header_Id = @P_Tch_Id
	   LEFT JOIN CapsPay.Hg_Schedule_Occupation hso ON hso.Schedule_Occupation_Id = occ.Schedule_Occupation_Id AND hso.Is_Deleted = 0
	   LEFT JOIN CapsPay.Em_Occupation tc_occ ON tc_occ.Occupation_Id = tch.Occupation_Id AND tc_occ.Is_Deleted = 0
	   LEFT JOIN CapsPay.Hg_Schedule_Occupation tch_sch ON tch_sch.Schedule_Occupation_Id = tc_occ.Schedule_Occupation_Id AND tch_sch.Is_Deleted = 0
	   LEFT JOIN CapsPay.Eo_Eor_Employee_Address addr ON addr.Eor_Employee_Id = eo.Eor_Employee_Id AND addr.Addr_Type = 'P' AND addr.Is_Latest = 1
	   LEFT JOIN CapsPay.Aa_Employee_Type et ON et.Employee_Type_Id = eo.Employee_Type_Id
	   LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp eo_corp ON eo_corp.Eor_Loan_Out_Corp_Id = eo.Eor_Loan_Out_Corp_Id AND eo_corp.Is_Deleted = 0
	   WHERE 
		  em.Is_Deleted = 0
		  AND epe.Is_Deleted = 0
		  AND cl.Is_Deleted = 0
		  AND cp.Is_Deleted = 0
		  AND cl.Eor_Id = @P_Eor_Id
		  AND cl.Client_Id = @P_Client_Id
		  AND cp.Project_Id = @P_Project_Id
		  AND em.Ssn = @P_Ssn
	   ORDER BY COALESCE(tch.Start_Of_Week, '2000-01-01') DESC,
		  epe.Updated_On DESC,
		  occ.Updated_On DESC,
		  epe.Project_Employee_Id
    
    ELSE 
    
	   SELECT 
		 TOP (1)
		  @P_Project_Id AS projectId, 
		  ISNULL(eomaster.Last_Name, em.Last_Name) AS lastName,
		  ISNULL(eomaster.First_Name, em.First_Name) AS firstName,
		  @P_Ssn AS ssn,
		  CONCAT(COALESCE(addr.Addr_Line_1, ''), ' ', COALESCE(addr.Addr_Line_2, ''), ' ',  COALESCE(addr.City, ''), ' ', COALESCE(addr.State, ''), ' ', COALESCE(addr.Zip, '')) AS fullAddress,

		  et.Employee_Type AS employeeTypeName,
		  eo_corp.Corp_Name AS corporationName,
		  aul.Union_Id AS unionId,
		  hs.Schedule_Code AS scheduleCode,
		  em.Employee_Id AS employeeId,
		  epe.Project_Employee_Id AS projectEmployeeId,
		  epe.Union_Contract_Id AS contractUnionId,
		  epe.Schedule_Id AS scheduleId,
		  epe.Wcomp_Type_Code AS wcCompcode,
		  hs.Is_Exempt_Ind AS overtimeExempt,
		  epe.Is_Restrict_To_8_Per_Day AS restrictTo8Day,
		  epe.Is_Allow_Pay_Below_Scale AS isAllowBelowScaleRate,
		  COALESCE(tch.Pay_Rate, occ.Pay_Rate) AS payRate,
		  COALESCE(tch.Rate_Units, occ.Rate_Units) AS rateUnit,
		  COALESCE(tch_sch.Occ_Code, hso.Occ_Code) AS occupationCode,
		  COALESCE(tch_sch.Description, hso.Description) AS jobTitle,
		  COALESCE(tch.Hourly_Pay_Rate, occ.Hourly_Pay_Rate) AS hourlyPayRate,
		  COALESCE(tch.Hourly_Ot_Rate, occ.Hourly_Ot_Rate) AS hourlyOtRate,
		  COALESCE(tch.Min_Call_Hrs, occ.Min_Call_Hrs) AS minCallHours,
		  COALESCE(tch.Guarantee_Hours, occ.Guarantee_Hours) AS guaranteeHours,
		  COALESCE(tch.Guarantee_Days, occ.Guarantee_Days) AS guaranteeDays,
		  COALESCE(tch.Is_Pay_Premium_Ot, occ.Is_Pay_Premium_Ot) AS isPayPremiumOt,
		  COALESCE(tch.Ot_Premium_Based_On, occ.Ot_Premium_Based_On) AS payPremiumOtBasedOn
	   FROM CapsPay.Eo_Eor_Employee eo 
	   INNER JOIN CapsPay.Eo_Eor_Employee_Master eomaster ON eomaster.Eor_Employee_Master_Id = eo.Eor_Employee_Master_Id AND eomaster.Is_Deleted = 0
	   LEFT JOIN CapsPay.Em_Employee em ON eo.Eor_Employee_Id = em.Eor_Employee_Id  AND em.Is_Deleted = 0 AND em.Client_Id = @P_Client_Id
	   LEFT JOIN CapsPay.Em_Project_Employee epe ON epe.Employee_Id = em.Employee_Id AND epe.Is_Deleted = 0 AND epe.Project_Id = @P_Project_Id 
	   LEFT JOIN CapsPay.Cl_Client cl ON cl.Client_Id = em.Client_Id AND cl.Is_Deleted = 0 AND cl.Client_Id = @P_Client_Id
	   LEFT JOIN CapsPay.Cl_Project cp ON cp.Client_Id = cl.Client_Id AND cp.Project_Id = epe.Project_Id 
			 AND cp.Is_Deleted = 0 AND cp.Project_Id = @P_Project_Id 

	   LEFT JOIN CapsPay.Hg_Union_Contract huc ON huc.Union_Contract_Id = epe.Union_Contract_Id AND huc.Is_Deleted = 0
	   LEFT JOIN CapsPay.Ax_Union_Local aul ON aul.Union_Local_Id = huc.Union_Local_Id AND aul.Is_Deleted = 0
	   LEFT JOIN CapsPay.Hg_Schedule hs ON hs.Schedule_Id = epe.Schedule_Id
	   LEFT JOIN CapsPay.Em_Occupation occ ON occ.Project_Employee_Id = epe.Project_Employee_Id
	   LEFT JOIN CapsPay.Pa_Batch pb ON pb.Project_Id = cp.Project_Id AND pb.Is_Deleted = 0
	   LEFT JOIN CapsPay.Tc_Timecard_Header tch ON tch.Occupation_Id = occ.Occupation_Id AND tch.Batch_Id = pb.Batch_Id AND tch.Is_Deleted = 0
	   LEFT JOIN CapsPay.Hg_Schedule_Occupation hso ON hso.Schedule_Occupation_Id = occ.Schedule_Occupation_Id AND hso.Is_Deleted = 0
	   LEFT JOIN CapsPay.Em_Occupation tc_occ ON tc_occ.Occupation_Id = tch.Occupation_Id AND tc_occ.Is_Deleted = 0
	   LEFT JOIN CapsPay.Hg_Schedule_Occupation tch_sch ON tch_sch.Schedule_Occupation_Id = tc_occ.Schedule_Occupation_Id AND tch_sch.Is_Deleted = 0
	   LEFT JOIN CapsPay.Eo_Eor_Employee_Address addr ON addr.Eor_Employee_Id = eo.Eor_Employee_Id AND addr.Addr_Type = 'P' AND addr.Is_Latest = 1
	   LEFT JOIN CapsPay.Aa_Employee_Type et ON et.Employee_Type_Id = eo.Employee_Type_Id
	   LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp eo_corp ON eo_corp.Eor_Loan_Out_Corp_Id = eo.Eor_Loan_Out_Corp_Id AND eo_corp.Is_Deleted = 0
	   WHERE 
	   eo.Is_Deleted = 0
	   AND eo.Eor_Id = @P_Eor_Id
	   AND eo.Eor_Employee_Id = @P_Eor_Employee_Id
	   ORDER BY COALESCE(tch.Start_Of_Week, '2000-01-01') DESC,
	   epe.Updated_On DESC,
	   occ.Updated_On DESC,
	   epe.Project_Employee_Id
   
  END
