update capspay.symmetry_taxes_state_parms set taxterminationdate = '2018-12-31' where stateabbrev='KS' AND id = 40

;with dupksfilingstatus
AS(
Select Eor_Employee_Id,Effective_Date
From capspay.Eo_Eor_Employee_W4_State w4state
Where w4state.Is_Deleted=0 and Internal_Param_Name='FILINGSTATUS' and Is_Deleted=0 and state='KS'
group by Eor_Employee_Id,Effective_Date
having count(internal_param_name)>1),
duplicaterecords
AS(
Select w4state.Eor_Employee_Id,w4state.Effective_Date,RANK()Over(partition by w4state.Eor_Employee_Id,w4state.Effective_Date Order By w4state.Eor_Employee_W4_State_Id) as rankId,w4state.Eor_Employee_W4_State_Id
From capspay.Eo_Eor_Employee_W4_State w4state
join dupksfilingstatus dupks on w4state.Eor_Employee_Id=dupks.Eor_Employee_Id
and dupks.Effective_Date=w4state.Effective_Date
Where w4state.Is_Deleted=0 and w4state.Internal_Param_Name='FILINGSTATUS' and w4state.Is_Deleted=0 and w4state.state='KS')



update w4state set w4state.Is_Deleted=1
From CapsPay.Eo_Eor_Employee_W4_State w4state
join duplicaterecords dups on w4state.Eor_Employee_W4_State_Id=dups.Eor_Employee_W4_State_Id
where dups.rankId=1;