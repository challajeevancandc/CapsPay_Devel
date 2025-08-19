SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON
GO
CREATE PROCEDURE CapsPay.usp_get_corporation_data_fms
(@P_SSN VARCHAR(20))
WITH RECOMPILE
AS
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
BEGIN

/*corporation details******************************************************/
Select empm.SSN,
       corp.fed_id as taxIdNumber,
	   corp.corp_name as name,
	   corp.addr_line_1 as addressLine1,
	   corp.addr_Line_2 as addrLine2,
	   corp.city as city,
	   corp.state as state,
	   corp.country as countryCode,
	   corp.zip as zipCode,
	   corp.phone1 as phone1,
	   corp.phone2 as phone2,
	   ISNULL(crop.Last_W9_Verified_Date,emp.Last_W9_Verified_Date) as w9ReceivedDate,
	   ISNULL(emp.Corporation_Type_Id,'') as corpType,
	   IIF(emp.status = 'A','A',IIF(emp.Status='P','P','I')) as corpStatus,
	   isnull(crop.Is_LOI_Received,emp.Is_LOI_Received) AS isLOIReceived,
	   isnull(crop.LOI_Received_Date,emp.LOI_Received_Date) AS isLOIReceivedDate,
	   isnull(crop.LOI_Expiry_Date,emp.LOI_Expiry_Date) AS isLOIExpiryDate,
	   IIF(ISNULL(crop.LOI_Expiry_Date,emp.LOI_Expiry_Date)>=GETDATE(),'R','X') AS loiExprieStatus

From capspay.eo_eor_employee_master empm
join capspay.Eo_Eor_Employee emp on empm.eor_employee_master_id = emp.eor_employee_master_id and emp.is_deleted=0
join capspay.Eo_Eor_Loan_Out_Corp corp on corp.Eor_Loan_Out_Corp_Id = emp.Eor_Loan_Out_Corp_Id and corp.is_deleted=0
Where empm.is_deleted=0 and empm.ssn=@P_SSN and corp.is_active=1 and emp.employee_type_id=2
Order by IIF(emp.status='A',getdate(),emp.updated_on) desc

/*corporation state details*************************************************/
Select distinct empm.SSN,
       corpstate.state as state,
	   corpstate.state_registration_id as stateIdNumber,
	   corpstate.updated_on as dateEntered,
	   corpstate.EDD_Registration_Number as eddRegistrationNumber,
	   IIF(corpstate.status='ACT','A','I') as validateStatus,
	   corpstate.Updated_On as validDate,
	   IIF(emp.status='A',getdate(),emp.updated_on) sortBy
From capspay.eo_eor_employee_master empm
join capspay.Eo_Eor_Employee emp on empm.eor_employee_master_id = emp.eor_employee_master_id and emp.is_deleted=0
join capspay.Eo_Eor_Loan_Out_Corp corp on corp.Eor_Loan_Out_Corp_Id = emp.Eor_Loan_Out_Corp_Id and corp.is_deleted=0
join capspay.eo_eor_loan_out_corp_state corpstate on corpstate.Eor_Loan_Out_Corp_Id = corp.Eor_Loan_Out_Corp_Id and corpstate.is_deleted=0
Where empm.is_deleted=0 and empm.ssn=@P_SSN and corp.is_active=1
Order by sortBy desc

END
GO