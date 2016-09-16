sp_rename 'dbo.Aa_Bank.acct_type','Acct_Type','Column'
GO
sp_rename 'dbo.Aa_Bank.ach_dir','Ach_Dir','Column'
GO
sp_rename 'dbo.Aa_Bank.ach_route','Ach_Route','Column'
GO
sp_rename 'dbo.Aa_Bank.bank_account','Bank_Account','Column'
GO
sp_rename 'dbo.Aa_Bank.idBank','Bank_Id','Column'
GO
sp_rename 'dbo.Aa_Bank.bank_name','Bank_Name','Column'
GO
sp_rename 'dbo.Aa_Bank.bank_no','Bank_No','Column'
GO
sp_rename 'dbo.Aa_Bank.bank_route','Bank_Route','Column'
GO
sp_rename 'dbo.Aa_Bank.branch_no','Branch_No','Column'
GO
sp_rename 'dbo.Aa_Bank.chk_format','Chk_Format','Column'
GO
sp_rename 'dbo.Aa_Bank.city','City','Column'
GO
sp_rename 'dbo.Aa_Bank.country','Country','Column'
GO
sp_rename 'dbo.Aa_Bank.create_datetime','Created_On','Column'
GO
sp_rename 'dbo.Aa_Bank.curr_code','Curr_Code','Column'
GO
sp_rename 'dbo.Aa_Bank.description','Description','Column'
GO
sp_rename 'dbo.Aa_Bank.disbursement_type','Disbursement_Type','Column'
GO
sp_rename 'dbo.Aa_Bank.ideor','Eor_Id','Column'
GO
sp_rename 'dbo.Aa_Bank.export_dir_ap','Export_Dir_Ap','Column'
GO
sp_rename 'dbo.Aa_Bank.export_dir_pr','Export_Dir_Pr','Column'
GO
sp_rename 'dbo.Aa_Bank.file_name','File_Name','Column'
GO
sp_rename 'dbo.Aa_Bank.gl_acc','Gl_Acct','Column'
GO
sp_rename 'dbo.Aa_Bank.is_ach_offset','Is_Ach_Offset','Column'
GO
sp_rename 'dbo.Aa_Bank.is_ach_zero_debit','Is_Ach_Zero_Debit','Column'
GO
sp_rename 'dbo.Aa_Bank.is_auto_dep_no','Is_Auto_Dep_No','Column'
GO
sp_rename 'dbo.Aa_Bank.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Aa_Bank.is_share','Is_Share','Column'
GO
sp_rename 'dbo.Aa_Bank.is_use_ap','Is_Use_Ap','Column'
GO
sp_rename 'dbo.Aa_Bank.is_use_ar_so','Is_Use_Ar_So','Column'
GO
sp_rename 'dbo.Aa_Bank.is_use_pr','Is_Use_Pr','Column'
GO
sp_rename 'dbo.Aa_Bank.max_comp','Max_Comp','Column'
GO
sp_rename 'dbo.Aa_Bank.max_hand','Max_Hand','Column'
GO
sp_rename 'dbo.Aa_Bank.next_batch','Next_Batch','Column'
GO
sp_rename 'dbo.Aa_Bank.next_comp','Next_Comp','Column'
GO
sp_rename 'dbo.Aa_Bank.next_dep_no','Next_Dep_No','Column'
GO
sp_rename 'dbo.Aa_Bank.next_hand','Next_Hand','Column'
GO
sp_rename 'dbo.Aa_Bank.next_trs_no','Next_Trs_No','Column'
GO
sp_rename 'dbo.Aa_Bank.pos_pay','Pos_Pay','Column'
GO
sp_rename 'dbo.Aa_Bank.signature','Signature','Column'
GO
sp_rename 'dbo.Aa_Bank.state','State','Column'
GO
sp_rename 'dbo.Aa_Bank.stmt_begin','Stmt_Begin','Column'
GO
sp_rename 'dbo.Aa_Bank.trace_no','Trace_No','Column'
GO
sp_rename 'dbo.Aa_Bank.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Aa_Bank.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Aa_Bank.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Aa_Bank.zip','Zip','Column'
GO
sp_rename 'dbo.Aa_Bank_Check_Num.idbank_check_num','Bank_Check_Num_Id','Column'
GO
sp_rename 'dbo.Aa_Bank_Check_Num.idBank','Bank_Id','Column'
GO
sp_rename 'dbo.Aa_Bank_Check_Num.lock_datetime','Lock_Datetime','Column'
GO
sp_rename 'dbo.Aa_Bank_Check_Num.lock_number','Lock_Number','Column'
GO
sp_rename 'dbo.Aa_Bank_Check_Num.lock_user','Lock_User','Column'
GO
sp_rename 'dbo.Aa_Bank_Check_Num.next_check_num','Next_Check_Num','Column'
GO
sp_rename 'dbo.Aa_Bank_Check_Num_Audit.idbank_check_num_audit','Bank_Check_Num_Audit_Id','Column'
GO
sp_rename 'dbo.Aa_Bank_Check_Num_Audit.idBank','Bank_Id','Column'
GO
sp_rename 'dbo.Aa_Bank_Check_Num_Audit.create_datetime','Created_On','Column'
GO
sp_rename 'dbo.Aa_Bank_Check_Num_Audit.from_check_num','From_Check_Num','Column'
GO
sp_rename 'dbo.Aa_Bank_Check_Num_Audit.idInvoice_group','Invoice_Group_Id','Column'
GO
sp_rename 'dbo.Aa_Bank_Check_Num_Audit.deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Aa_Bank_Check_Num_Audit.to_check_num','To_Check_Num','Column'
GO
sp_rename 'dbo.Aa_Bank_Check_Num_Audit.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Aa_Employee_Type.create_datetime','Created_On','Column'
GO
sp_rename 'dbo.Aa_Employee_Type.description','Description','Column'
GO
sp_rename 'dbo.Aa_Employee_Type.display_order','Display_Order','Column'
GO
sp_rename 'dbo.Aa_Employee_Type.employee_type','Employee_Type','Column'
GO
sp_rename 'dbo.Aa_Employee_Type.idemployee_type','Employee_Type_Id','Column'
GO
sp_rename 'dbo.Aa_Employee_Type.allow_fed_w4_override','Is_Allow_Fed_W4_Override','Column'
GO
sp_rename 'dbo.Aa_Employee_Type.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Aa_Employee_Type.exempt_fica','Is_Exempt_Fica','Column'
GO
sp_rename 'dbo.Aa_Employee_Type.exempt_futa','Is_Exempt_Futa','Column'
GO
sp_rename 'dbo.Aa_Employee_Type.exempt_fwt','Is_Exempt_Fwt','Column'
GO
sp_rename 'dbo.Aa_Employee_Type.exempt_lwt','Is_Exempt_Lwt','Column'
GO
sp_rename 'dbo.Aa_Employee_Type.exempt_medi','Is_Exempt_Medi','Column'
GO
sp_rename 'dbo.Aa_Employee_Type.exempt_sdi','Is_Exempt_Sdi','Column'
GO
sp_rename 'dbo.Aa_Employee_Type.exempt_suta','Is_Exempt_Suta','Column'
GO
sp_rename 'dbo.Aa_Employee_Type.exempt_swt','Is_Exempt_Swt','Column'
GO
sp_rename 'dbo.Aa_Employee_Type.symmetry_nra','Is_Symmetry_Nra','Column'
GO
sp_rename 'dbo.Aa_Employee_Type.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Aa_Employee_Type.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Aa_Employee_Type.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Aa_Eor.accountmate_db','Accountmate_Db','Column'
GO
sp_rename 'dbo.Aa_Eor.address_1','Addr_Line_1','Column'
GO
sp_rename 'dbo.Aa_Eor.address_2','Addr_Line_2','Column'
GO
sp_rename 'dbo.Aa_Eor.city','City','Column'
GO
sp_rename 'dbo.Aa_Eor.corp_code','Corp_Code','Column'
GO
sp_rename 'dbo.Aa_Eor.corp_name','Corp_Name','Column'
GO
sp_rename 'dbo.Aa_Eor.country','Country','Column'
GO
sp_rename 'dbo.Aa_Eor.dba_name','Dba_Name','Column'
GO
sp_rename 'dbo.Aa_Eor.employer_number','Employer_Number','Column'
GO
sp_rename 'dbo.Aa_Eor.ideor','Eor_Id','Column'
GO
sp_rename 'dbo.Aa_Eor.export_path','Export_Path','Column'
GO
sp_rename 'dbo.Aa_Eor.fed_id','Fed_Id','Column'
GO
sp_rename 'dbo.Aa_Eor.is_active','Is_Active','Column'
GO
sp_rename 'dbo.Aa_Eor.deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Aa_Eor.is_force_sui_on_res','Is_Force_Sui_On_Res','Column'
GO
sp_rename 'dbo.Aa_Eor.last_invoice_num','Last_Invoice_Num','Column'
GO
sp_rename 'dbo.Aa_Eor.legal_name','Legal_Name','Column'
GO
sp_rename 'dbo.Aa_Eor.logo_path','Logo_Path','Column'
GO
sp_rename 'dbo.Aa_Eor.mastertax_code','Mastertax_Code','Column'
GO
sp_rename 'dbo.Aa_Eor.max_pmt_amt','Max_Pmt_Amt','Column'
GO
sp_rename 'dbo.Aa_Eor.state','State','Column'
GO
sp_rename 'dbo.Aa_Eor.sui_id','Sui_Id','Column'
GO
sp_rename 'dbo.Aa_Eor.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Aa_Eor.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Aa_Eor.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Aa_Eor.zip','Zip','Column'
GO
sp_rename 'dbo.Aa_Eor_Invoice_Num.ideor','Eor_Id','Column'
GO
sp_rename 'dbo.Aa_Eor_Invoice_Num.ideor_invoice_num','Eor_Invoice_Num_Id','Column'
GO
sp_rename 'dbo.Aa_Eor_Invoice_Num.last_invoice_num','Last_Invoice_Num','Column'
GO
sp_rename 'dbo.Aa_Eor_Invoice_Num.lock_datetime','Lock_Datetime','Column'
GO
sp_rename 'dbo.Aa_Eor_Invoice_Num.lock_number','Lock_Number','Column'
GO
sp_rename 'dbo.Aa_Eor_Invoice_Num.lock_user','Lock_User','Column'
GO
sp_rename 'dbo.Aa_Eor_State.aa_eor_state_id','Aa_Eor_State_Id','Column'
GO
sp_rename 'dbo.Aa_Eor_State.accountmate_db','Accountmate_Db','Column'
GO
sp_rename 'dbo.Aa_Eor_State.employer_state_id_number','Employer_State_Id_Number','Column'
GO
sp_rename 'dbo.Aa_Eor_State.idEor','Eor_Id','Column'
GO
sp_rename 'dbo.Aa_Eor_State.state','State','Column'
GO
sp_rename 'dbo.Aa_Eor_State.state_unemployment_number','State_Unemployment_Number','Column'
GO
sp_rename 'dbo.Aa_Eor_Status.ideor','Eor_Id','Column'
GO
sp_rename 'dbo.Aa_Eor_Status.eor_status','Eor_Status','Column'
GO
sp_rename 'dbo.Aa_Eor_Status.eor_year','Eor_Year','Column'
GO
sp_rename 'dbo.Aa_Eor_Status.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Aa_Eor_Status.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Aa_Eor_Status.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Aa_Eor_Status.w2_eor_status_id','W2_Eor_Status_Id','Column'
GO
sp_rename 'dbo.Aa_Eor_Sui.create_datetime','Created_On','Column'
GO
sp_rename 'dbo.Aa_Eor_Sui.effective_date','Effective_Date','Column'
GO
sp_rename 'dbo.Aa_Eor_Sui.ideor','Eor_Id','Column'
GO
sp_rename 'dbo.Aa_Eor_Sui.ideor_sui','Eor_Sui_Id','Column'
GO
sp_rename 'dbo.Aa_Eor_Sui.import_datetime','Import_Datetime','Column'
GO
sp_rename 'dbo.Aa_Eor_Sui.import_file_name','Import_File_Name','Column'
GO
sp_rename 'dbo.Aa_Eor_Sui.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Aa_Eor_Sui.include_other_state_sui_wages_in_ytd','Is_Include_Other_State_Sui_Wages_In_Ytd','Column'
GO
sp_rename 'dbo.Aa_Eor_Sui.rate','Rate','Column'
GO
sp_rename 'dbo.Aa_Eor_Sui.state','State','Column'
GO
sp_rename 'dbo.Aa_Eor_Sui.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Aa_Eor_Sui.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Aa_Eor_Sui.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Aa_Eor_Sui.year','Year','Column'
GO
sp_rename 'dbo.Aa_Sequence.seq','Sequence','Column'
GO
sp_rename 'dbo.Aa_Sequence.word','Word','Column'
GO
sp_rename 'dbo.Aa_Signatory.address_1','Addr_Line_1','Column'
GO
sp_rename 'dbo.Aa_Signatory.address_2','Addr_Line_2','Column'
GO
sp_rename 'dbo.Aa_Signatory.city','City','Column'
GO
sp_rename 'dbo.Aa_Signatory.country','Country','Column'
GO
sp_rename 'dbo.Aa_Signatory.create_datetime','Created_On','Column'
GO
sp_rename 'dbo.Aa_Signatory.email','Email','Column'
GO
sp_rename 'dbo.Aa_Signatory.ideor','Eor_Id','Column'
GO
sp_rename 'dbo.Aa_Signatory.fax','Fax','Column'
GO
sp_rename 'dbo.Aa_Signatory.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Aa_Signatory.phone1','Phone1','Column'
GO
sp_rename 'dbo.Aa_Signatory.phone2','Phone2','Column'
GO
sp_rename 'dbo.Aa_Signatory.idsignatory','Signatory_Id','Column'
GO
sp_rename 'dbo.Aa_Signatory.signatory_name','Signatory_Name','Column'
GO
sp_rename 'dbo.Aa_Signatory.signatory_number','Signatory_Number','Column'
GO
sp_rename 'dbo.Aa_Signatory.state','State','Column'
GO
sp_rename 'dbo.Aa_Signatory.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Aa_Signatory.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Aa_Signatory.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Aa_Signatory.zip','Zip','Column'
GO
sp_rename 'dbo.As_Day_Type_Code.day_type_code','Day_Type_Code','Column'
GO
sp_rename 'dbo.As_Day_Type_Code.group','Day_Type_Group','Column'
GO
sp_rename 'dbo.As_Day_Type_Code.description','Description','Column'
GO
sp_rename 'dbo.As_Day_Type_Code.sort_order','Sort_Order','Column'
GO
sp_rename 'dbo.As_Expense_Assignment.Budget_Type_Id','Budget_Type_Id','Column'
GO
sp_rename 'dbo.As_Expense_Assignment.idClient','Client_Id','Column'
GO
sp_rename 'dbo.As_Expense_Assignment.idContract','Contract_Id','Column'
GO
sp_rename 'dbo.As_Expense_Assignment.effective_date','Effective_Date','Column'
GO
sp_rename 'dbo.As_Expense_Assignment.idexpense_assignment','Expense_Assignment_Id','Column'
GO
sp_rename 'dbo.As_Expense_Assignment.idExpense_Definition','Expense_Definition_Id','Column'
GO
sp_rename 'dbo.As_Expense_Assignment.idUnion_jurisdiction','Hire_Location_Id','Column'
GO
sp_rename 'dbo.As_Expense_Assignment.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.As_Expense_Assignment.prod','Is_Prod','Column'
GO
sp_rename 'dbo.As_Expense_Assignment.idSchedule','Schedule_Id','Column'
GO
sp_rename 'dbo.As_Expense_Assignment.idScheduleOccupation','Schedule_Occupation_Id','Column'
GO
sp_rename 'dbo.As_Expense_Assignment.tk1_val','Tk1_Val','Column'
GO
sp_rename 'dbo.As_Expense_Assignment.tk10_val','Tk10_Val','Column'
GO
sp_rename 'dbo.As_Expense_Assignment.tk2_val','Tk2_Val','Column'
GO
sp_rename 'dbo.As_Expense_Assignment.tk3_val','Tk3_Val','Column'
GO
sp_rename 'dbo.As_Expense_Assignment.tk4_val','Tk4_Val','Column'
GO
sp_rename 'dbo.As_Expense_Assignment.tk5_val','Tk5_Val','Column'
GO
sp_rename 'dbo.As_Expense_Assignment.tk6_val','Tk6_Val','Column'
GO
sp_rename 'dbo.As_Expense_Assignment.tk7_val','Tk7_Val','Column'
GO
sp_rename 'dbo.As_Expense_Assignment.tk8_val','Tk8_Val','Column'
GO
sp_rename 'dbo.As_Expense_Assignment.tk9_val','Tk9_Val','Column'
GO
sp_rename 'dbo.As_Expense_Assignment.idUnionContract','Union_Contract_Id','Column'
GO
sp_rename 'dbo.As_Expense_Assignment.update_count','Update_Count','Column'
GO
sp_rename 'dbo.As_Expense_Assignment.update_user','Updated_By','Column'
GO
sp_rename 'dbo.As_Expense_Assignment.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.As_Expense_Assignment.work_zone','Work_Zone','Column'
GO
sp_rename 'dbo.As_Expense_Definition.am_pay_code','Am_Pay_Code','Column'
GO
sp_rename 'dbo.As_Expense_Definition.Expense_Code','Expense_Code','Column'
GO
sp_rename 'dbo.As_Expense_Definition.idExpense_Definition','Expense_Definition_Id','Column'
GO
sp_rename 'dbo.As_Expense_Definition.Expense_Description','Expense_Description','Column'
GO
sp_rename 'dbo.As_Expense_Definition.Expense_Name','Expense_Name','Column'
GO
sp_rename 'dbo.As_Expense_Definition.is_allow_pay_sep_check','Is_Allow_Pay_Sep_Check','Column'
GO
sp_rename 'dbo.As_Expense_Definition.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.As_Expense_Definition.fringeable','Is_Fringeable','Column'
GO
sp_rename 'dbo.As_Expense_Definition.taxable','Is_Taxable','Column'
GO
sp_rename 'dbo.As_Expense_Definition.scale_rate','Scale_Rate','Column'
GO
sp_rename 'dbo.As_Expense_Definition.update_count','Update_Count','Column'
GO
sp_rename 'dbo.As_Expense_Definition.update_user','Updated_By','Column'
GO
sp_rename 'dbo.As_Expense_Definition.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.As_Expense_Scale_Rate.idContract','Contract_Id','Column'
GO
sp_rename 'dbo.As_Expense_Scale_Rate.idExpense_Definition','Expense_Definition_Id','Column'
GO
sp_rename 'dbo.As_Expense_Scale_Rate.idexpense_scale_rate','Expense_Scale_Rate_Id','Column'
GO
sp_rename 'dbo.As_Expense_Scale_Rate.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.As_Expense_Scale_Rate.scale_rate','Scale_Rate','Column'
GO
sp_rename 'dbo.As_Expense_Scale_Rate.update_count','Update_Count','Column'
GO
sp_rename 'dbo.As_Expense_Scale_Rate.update_user','Updated_By','Column'
GO
sp_rename 'dbo.As_Expense_Scale_Rate.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.As_Other_Pay_Assignment.Budget_Type_Id','Budget_Type_Id','Column'
GO
sp_rename 'dbo.As_Other_Pay_Assignment.idClient','Client_Id','Column'
GO
sp_rename 'dbo.As_Other_Pay_Assignment.idContract','Contract_Id','Column'
GO
sp_rename 'dbo.As_Other_Pay_Assignment.effective_date','Effective_Date','Column'
GO
sp_rename 'dbo.As_Other_Pay_Assignment.idUnion_jurisdiction','Hire_Location_Id','Column'
GO
sp_rename 'dbo.As_Other_Pay_Assignment.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.As_Other_Pay_Assignment.prod','Is_Prod','Column'
GO
sp_rename 'dbo.As_Other_Pay_Assignment.idother_pay_assignment','Other_Pay_Assignment_Id','Column'
GO
sp_rename 'dbo.As_Other_Pay_Assignment.idother_pay_definition','Other_Pay_Definition_Id','Column'
GO
sp_rename 'dbo.As_Other_Pay_Assignment.idSchedule','Schedule_Id','Column'
GO
sp_rename 'dbo.As_Other_Pay_Assignment.idScheduleOccupation','Schedule_Occupation_Id','Column'
GO
sp_rename 'dbo.As_Other_Pay_Assignment.tk1_val','Tk1_Val','Column'
GO
sp_rename 'dbo.As_Other_Pay_Assignment.tk10_val','Tk10_Val','Column'
GO
sp_rename 'dbo.As_Other_Pay_Assignment.tk2_val','Tk2_Val','Column'
GO
sp_rename 'dbo.As_Other_Pay_Assignment.tk3_val','Tk3_Val','Column'
GO
sp_rename 'dbo.As_Other_Pay_Assignment.tk4_val','Tk4_Val','Column'
GO
sp_rename 'dbo.As_Other_Pay_Assignment.tk5_val','Tk5_Val','Column'
GO
sp_rename 'dbo.As_Other_Pay_Assignment.tk6_val','Tk6_Val','Column'
GO
sp_rename 'dbo.As_Other_Pay_Assignment.tk7_val','Tk7_Val','Column'
GO
sp_rename 'dbo.As_Other_Pay_Assignment.tk8_val','Tk8_Val','Column'
GO
sp_rename 'dbo.As_Other_Pay_Assignment.tk9_val','Tk9_Val','Column'
GO
sp_rename 'dbo.As_Other_Pay_Assignment.idUnionContract','Union_Contract_Id','Column'
GO
sp_rename 'dbo.As_Other_Pay_Assignment.update_count','Update_Count','Column'
GO
sp_rename 'dbo.As_Other_Pay_Assignment.update_user','Updated_By','Column'
GO
sp_rename 'dbo.As_Other_Pay_Assignment.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.As_Other_Pay_Assignment.work_zone','Work_Zone','Column'
GO
sp_rename 'dbo.As_Other_Pay_Definition.am_pay_code','Am_Pay_Code','Column'
GO
sp_rename 'dbo.As_Other_Pay_Definition.description','Description','Column'
GO
sp_rename 'dbo.As_Other_Pay_Definition.affects_OT_rate','Is_Affects_Ot_Rate','Column'
GO
sp_rename 'dbo.As_Other_Pay_Definition.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.As_Other_Pay_Definition.pay_using_occ_scale_rate','Is_Pay_Using_Occ_Scale_Rate','Column'
GO
sp_rename 'dbo.As_Other_Pay_Definition.is_supplemental_pay','Is_Supplemental_Pay','Column'
GO
sp_rename 'dbo.As_Other_Pay_Definition.other_pay_code','Other_Pay_Code','Column'
GO
sp_rename 'dbo.As_Other_Pay_Definition.idother_pay_definition','Other_Pay_Definition_Id','Column'
GO
sp_rename 'dbo.As_Other_Pay_Definition.scale_rate','Scale_Rate','Column'
GO
sp_rename 'dbo.As_Other_Pay_Definition.update_count','Update_Count','Column'
GO
sp_rename 'dbo.As_Other_Pay_Definition.update_user','Updated_By','Column'
GO
sp_rename 'dbo.As_Other_Pay_Definition.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.As_Other_Pay_Scale_Rate.idContract','Contract_Id','Column'
GO
sp_rename 'dbo.As_Other_Pay_Scale_Rate.affects_OT_rate','Is_Affects_Ot_Rate','Column'
GO
sp_rename 'dbo.As_Other_Pay_Scale_Rate.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.As_Other_Pay_Scale_Rate.idother_pay_Definition','Other_Pay_Definition_Id','Column'
GO
sp_rename 'dbo.As_Other_Pay_Scale_Rate.idother_pay_scale_rate','Other_Pay_Scale_Rate_Id','Column'
GO
sp_rename 'dbo.As_Other_Pay_Scale_Rate.scale_rate','Scale_Rate','Column'
GO
sp_rename 'dbo.As_Other_Pay_Scale_Rate.update_count','Update_Count','Column'
GO
sp_rename 'dbo.As_Other_Pay_Scale_Rate.update_user','Updated_By','Column'
GO
sp_rename 'dbo.As_Other_Pay_Scale_Rate.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Ax_Agent.address1','Addr_Line_1','Column'
GO
sp_rename 'dbo.Ax_Agent.address2','Addr_Line_2','Column'
GO
sp_rename 'dbo.Ax_Agent.idagent','Agent_Id','Column'
GO
sp_rename 'dbo.Ax_Agent.agent_name','Agent_Name','Column'
GO
sp_rename 'dbo.Ax_Agent.agent_num','Agent_Num','Column'
GO
sp_rename 'dbo.Ax_Agent.city','City','Column'
GO
sp_rename 'dbo.Ax_Agent.country','Country','Column'
GO
sp_rename 'dbo.Ax_Agent.create_datetime','Created_On','Column'
GO
sp_rename 'dbo.Ax_Agent.email','Email','Column'
GO
sp_rename 'dbo.Ax_Agent.fax','Fax','Column'
GO
sp_rename 'dbo.Ax_Agent.is_active','Is_Active','Column'
GO
sp_rename 'dbo.Ax_Agent.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Ax_Agent.phone1','Phone1','Column'
GO
sp_rename 'dbo.Ax_Agent.phone2','Phone2','Column'
GO
sp_rename 'dbo.Ax_Agent.state','State','Column'
GO
sp_rename 'dbo.Ax_Agent.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Ax_Agent.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Ax_Agent.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Ax_Agent.zip','Zip','Column'
GO
sp_rename 'dbo.Ax_Disk_Format.am_customer_num','Am_Customer_Num','Column'
GO
sp_rename 'dbo.Ax_Disk_Format.disk_format','Disk_Format','Column'
GO
sp_rename 'dbo.Ax_Disk_Format.idDisk_format','Disk_Format_Id','Column'
GO
sp_rename 'dbo.Ax_Disk_Format.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Ax_Disk_Format.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Ax_Disk_Format.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Ax_Disk_Format.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Ax_Office.Addr_City','Addr_City','Column'
GO
sp_rename 'dbo.Ax_Office.Addr_Country','Addr_Country','Column'
GO
sp_rename 'dbo.Ax_Office.Addr_Line_1','Addr_Line_1','Column'
GO
sp_rename 'dbo.Ax_Office.Addr_Line_2','Addr_Line_2','Column'
GO
sp_rename 'dbo.Ax_Office.Addr_State','Addr_State','Column'
GO
sp_rename 'dbo.Ax_Office.Addr_Zip','Addr_Zip','Column'
GO
sp_rename 'dbo.Ax_Office.check_memo','Check_Memo','Column'
GO
sp_rename 'dbo.Ax_Office.fax','Fax','Column'
GO
sp_rename 'dbo.Ax_Office.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Ax_Office.is_virtual_office','Is_Virtual_Office','Column'
GO
sp_rename 'dbo.Ax_Office.mail_server','Mail_Server','Column'
GO
sp_rename 'dbo.Ax_Office.office_abrev','Office_Abrev','Column'
GO
sp_rename 'dbo.Ax_Office.idOffice','Office_Id','Column'
GO
sp_rename 'dbo.Ax_Office.phone','Phone','Column'
GO
sp_rename 'dbo.Ax_Office.Process_Center_Name','Process_Center_Name','Column'
GO
sp_rename 'dbo.Ax_Office.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Ax_Office.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Ax_Office.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Ax_Product_Line.acct_mask','Acct_Mask','Column'
GO
sp_rename 'dbo.Ax_Product_Line.create_datetime','Created_On','Column'
GO
sp_rename 'dbo.Ax_Product_Line.description','Description','Column'
GO
sp_rename 'dbo.Ax_Product_Line.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Ax_Product_Line.product_line','Product_Line','Column'
GO
sp_rename 'dbo.Ax_Product_Line.idProduct_line','Product_Line_Id','Column'
GO
sp_rename 'dbo.Ax_Product_Line.status','Status','Column'
GO
sp_rename 'dbo.Ax_Product_Line.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Ax_Product_Line.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Ax_Product_Line.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Ax_Sales_Person.create_datetime','Created_On','Column'
GO
sp_rename 'dbo.Ax_Sales_Person.is_active','Is_Active','Column'
GO
sp_rename 'dbo.Ax_Sales_Person.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Ax_Sales_Person.idSalesperson','Sales_Person_Id','Column'
GO
sp_rename 'dbo.Ax_Sales_Person.name','Sales_Person_Name','Column'
GO
sp_rename 'dbo.Ax_Sales_Person.salesperson_code','Salesperson_Code','Column'
GO
sp_rename 'dbo.Ax_Sales_Person.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Ax_Sales_Person.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Ax_Sales_Person.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Ax_Union_Holiday.idContract','Contract_Id','Column'
GO
sp_rename 'dbo.Ax_Union_Holiday.idHoliday_def','Holiday_Def_Id','Column'
GO
sp_rename 'dbo.Ax_Union_Holiday.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Ax_Union_Holiday.idUnionholiday','Union_Holiday_Id','Column'
GO
sp_rename 'dbo.Ax_Union_Holiday.idUnionLocal','Union_Local_Id','Column'
GO
sp_rename 'dbo.Ax_Union_Holiday.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Ax_Union_Holiday.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Ax_Union_Holiday.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Ax_Union_Local.address_1','Addr_Line_1','Column'
GO
sp_rename 'dbo.Ax_Union_Local.address_2','Addr_Line_2','Column'
GO
sp_rename 'dbo.Ax_Union_Local.city','City','Column'
GO
sp_rename 'dbo.Ax_Union_Local.country','Country','Column'
GO
sp_rename 'dbo.Ax_Union_Local.description','Description','Column'
GO
sp_rename 'dbo.Ax_Union_Local.email','Email','Column'
GO
sp_rename 'dbo.Ax_Union_Local.fax','Fax','Column'
GO
sp_rename 'dbo.Ax_Union_Local.allow_ot_premium','Is_Allow_Ot_Premium','Column'
GO
sp_rename 'dbo.Ax_Union_Local.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Ax_Union_Local.non_union','Is_Non_Union','Column'
GO
sp_rename 'dbo.Ax_Union_Local.parent_union','Parent_Union','Column'
GO
sp_rename 'dbo.Ax_Union_Local.phone1','Phone1','Column'
GO
sp_rename 'dbo.Ax_Union_Local.phone2','Phone2','Column'
GO
sp_rename 'dbo.Ax_Union_Local.state','State','Column'
GO
sp_rename 'dbo.Ax_Union_Local.union_id','Union_Id','Column'
GO
sp_rename 'dbo.Ax_Union_Local.idUnionLocal','Union_Local_Id','Column'
GO
sp_rename 'dbo.Ax_Union_Local.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Ax_Union_Local.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Ax_Union_Local.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Ax_Union_Local.zip','Zip','Column'
GO
sp_rename 'dbo.Ax_Work_Comp_Def.idax_work_comp_def','Ax_Work_Comp_Def_Id','Column'
GO
sp_rename 'dbo.Ax_Work_Comp_Def.Contract_Type_Id','Contract_Type_Id','Column'
GO
sp_rename 'dbo.Ax_Work_Comp_Def.description','Description','Column'
GO
sp_rename 'dbo.Ax_Work_Comp_Def.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Ax_Work_Comp_Def.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Ax_Work_Comp_Def.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Ax_Work_Comp_Def.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Ax_Work_Comp_Def.work_comp_type','Work_Comp_Type','Column'
GO
sp_rename 'dbo.Ax_Work_Comp_Mapping.am_wcomp_code','Am_Wcomp_Code','Column'
GO
sp_rename 'dbo.Ax_Work_Comp_Mapping.idax_work_comp_def','Ax_Work_Comp_Def_Id','Column'
GO
sp_rename 'dbo.Ax_Work_Comp_Mapping.idax_work_comp_mapping','Ax_Work_Comp_Mapping_Id','Column'
GO
sp_rename 'dbo.Ax_Work_Comp_Mapping.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Ax_Work_Comp_Mapping.state','State','Column'
GO
sp_rename 'dbo.Ax_Work_Comp_Mapping.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Ax_Work_Comp_Mapping.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Ax_Work_Comp_Mapping.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Cc_Acct_Type.acct_type','Acct_Type','Column'
GO
sp_rename 'dbo.Cc_Acct_Type.idacct_type','Acct_Type_Id','Column'
GO
sp_rename 'dbo.Cc_Acct_Type.description','Description','Column'
GO
sp_rename 'dbo.Cc_Acct_Type.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Cc_Acct_Type.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Cc_Acct_Type.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Cc_Acct_Type.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Cc_Benefit_Group.address_1','Addr_Line_1','Column'
GO
sp_rename 'dbo.Cc_Benefit_Group.address_2','Addr_Line_2','Column'
GO
sp_rename 'dbo.Cc_Benefit_Group.benefit_group','Benefit_Group','Column'
GO
sp_rename 'dbo.Cc_Benefit_Group.idbenefit_group','Benefit_Group_Id','Column'
GO
sp_rename 'dbo.Cc_Benefit_Group.city','City','Column'
GO
sp_rename 'dbo.Cc_Benefit_Group.country','Country','Column'
GO
sp_rename 'dbo.Cc_Benefit_Group.description','Description','Column'
GO
sp_rename 'dbo.Cc_Benefit_Group.email','Email','Column'
GO
sp_rename 'dbo.Cc_Benefit_Group.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Cc_Benefit_Group.phone1','Phone1','Column'
GO
sp_rename 'dbo.Cc_Benefit_Group.state','State','Column'
GO
sp_rename 'dbo.Cc_Benefit_Group.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Cc_Benefit_Group.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Cc_Benefit_Group.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Cc_Benefit_Group.zip','Zip','Column'
GO
sp_rename 'dbo.Cc_Cat_Type.cat_type','Cat_Type','Column'
GO
sp_rename 'dbo.Cc_Cat_Type.idcat_type','Cat_Type_Id','Column'
GO
sp_rename 'dbo.Cc_Cat_Type.description','Description','Column'
GO
sp_rename 'dbo.Cc_Cat_Type.idEor','Eor_Id','Column'
GO
sp_rename 'dbo.Cc_Cat_Type.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Cc_Cat_Type.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Cc_Cat_Type.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Cc_Cat_Type.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Cc_Cost_Code.acct_type','Acct_Type','Column'
GO
sp_rename 'dbo.Cc_Cost_Code.idcost_code','Cost_Code_Id','Column'
GO
sp_rename 'dbo.Cc_Cost_Code.description','Description','Column'
GO
sp_rename 'dbo.Cc_Cost_Code.idEor','Eor_Id','Column'
GO
sp_rename 'dbo.Cc_Cost_Code.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Cc_Cost_Code.tk1_val','Tk1_Val','Column'
GO
sp_rename 'dbo.Cc_Cost_Code.tk10_val','Tk10_Val','Column'
GO
sp_rename 'dbo.Cc_Cost_Code.tk2_val','Tk2_Val','Column'
GO
sp_rename 'dbo.Cc_Cost_Code.tk3_val','Tk3_Val','Column'
GO
sp_rename 'dbo.Cc_Cost_Code.tk4_val','Tk4_Val','Column'
GO
sp_rename 'dbo.Cc_Cost_Code.tk5_val','Tk5_Val','Column'
GO
sp_rename 'dbo.Cc_Cost_Code.tk6_val','Tk6_Val','Column'
GO
sp_rename 'dbo.Cc_Cost_Code.tk7_val','Tk7_Val','Column'
GO
sp_rename 'dbo.Cc_Cost_Code.tk8_val','Tk8_Val','Column'
GO
sp_rename 'dbo.Cc_Cost_Code.tk9_val','Tk9_Val','Column'
GO
sp_rename 'dbo.Cc_Cost_Code.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Cc_Cost_Code.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Cc_Cost_Code.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Cc_Cost_Group.acct_type','Acct_Type','Column'
GO
sp_rename 'dbo.Cc_Cost_Group.cost_group','Cost_Group','Column'
GO
sp_rename 'dbo.Cc_Cost_Group.idcost_group','Cost_Group_Id','Column'
GO
sp_rename 'dbo.Cc_Cost_Group.description','Description','Column'
GO
sp_rename 'dbo.Cc_Cost_Group.idEor','Eor_Id','Column'
GO
sp_rename 'dbo.Cc_Cost_Group.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Cc_Cost_Group.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Cc_Cost_Group.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Cc_Cost_Group.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Cc_Cost_Group_Detail.idCat_type','Cat_Type_Id','Column'
GO
sp_rename 'dbo.Cc_Cost_Group_Detail.idcost_code','Cost_Code_Id','Column'
GO
sp_rename 'dbo.Cc_Cost_Group_Detail.idcost_group_detail','Cost_Group_Detail_Id','Column'
GO
sp_rename 'dbo.Cc_Cost_Group_Detail.idcost_group','Cost_Group_Id','Column'
GO
sp_rename 'dbo.Cc_Cost_Group_Detail.description','Description','Column'
GO
sp_rename 'dbo.Cc_Cost_Group_Detail.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Cc_Cost_Group_Detail.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Cc_Cost_Group_Detail.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Cc_Cost_Group_Detail.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Cc_Cost_Group_Overhead.idCat_type','Cat_Type_Id','Column'
GO
sp_rename 'dbo.Cc_Cost_Group_Overhead.idcost_group','Cost_Group_Id','Column'
GO
sp_rename 'dbo.Cc_Cost_Group_Overhead.idcost_overhead','Cost_Overhead_Id','Column'
GO
sp_rename 'dbo.Cc_Cost_Group_Overhead.idEor','Eor_Id','Column'
GO
sp_rename 'dbo.Cc_Cost_Group_Overhead.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Cc_Cost_Group_Overhead.idoverhead_type','Overhead_Type_Id','Column'
GO
sp_rename 'dbo.Cc_Cost_Group_Overhead.tk1_val','Tk1_Val','Column'
GO
sp_rename 'dbo.Cc_Cost_Group_Overhead.tk10_val','Tk10_Val','Column'
GO
sp_rename 'dbo.Cc_Cost_Group_Overhead.tk2_val','Tk2_Val','Column'
GO
sp_rename 'dbo.Cc_Cost_Group_Overhead.tk3_val','Tk3_Val','Column'
GO
sp_rename 'dbo.Cc_Cost_Group_Overhead.tk4_val','Tk4_Val','Column'
GO
sp_rename 'dbo.Cc_Cost_Group_Overhead.tk5_val','Tk5_Val','Column'
GO
sp_rename 'dbo.Cc_Cost_Group_Overhead.tk6_val','Tk6_Val','Column'
GO
sp_rename 'dbo.Cc_Cost_Group_Overhead.tk7_val','Tk7_Val','Column'
GO
sp_rename 'dbo.Cc_Cost_Group_Overhead.tk8_val','Tk8_Val','Column'
GO
sp_rename 'dbo.Cc_Cost_Group_Overhead.tk9_val','Tk9_Val','Column'
GO
sp_rename 'dbo.Cc_Cost_Group_Overhead.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Cc_Cost_Group_Overhead.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Cc_Cost_Group_Overhead.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Cc_Overhead_Type.description','Description','Column'
GO
sp_rename 'dbo.Cc_Overhead_Type.idEor','Eor_Id','Column'
GO
sp_rename 'dbo.Cc_Overhead_Type.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Cc_Overhead_Type.overhead_type','Overhead_Type','Column'
GO
sp_rename 'dbo.Cc_Overhead_Type.idoverhead_type','Overhead_Type_Id','Column'
GO
sp_rename 'dbo.Cc_Overhead_Type.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Cc_Overhead_Type.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Cc_Overhead_Type.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Cf_Fee_Class.create_datetime','Created_On','Column'
GO
sp_rename 'dbo.Cf_Fee_Class.description','Description','Column'
GO
sp_rename 'dbo.Cf_Fee_Class.fee_class','Fee_Class','Column'
GO
sp_rename 'dbo.Cf_Fee_Class.idfee_class','Fee_Class_Id','Column'
GO
sp_rename 'dbo.Cf_Fee_Class.is_commission','Is_Commission','Column'
GO
sp_rename 'dbo.Cf_Fee_Class.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Cf_Fee_Class.is_handle','Is_Handle','Column'
GO
sp_rename 'dbo.Cf_Fee_Class.is_pension','Is_Pension','Column'
GO
sp_rename 'dbo.Cf_Fee_Class.is_taxable','Is_Taxable','Column'
GO
sp_rename 'dbo.Cf_Fee_Class.is_wc','Is_Wc','Column'
GO
sp_rename 'dbo.Cf_Fee_Class.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Cf_Fee_Class.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Cf_Fee_Class.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Cf_Fee_Gl.create_datetime','Created_On','Column'
GO
sp_rename 'dbo.Cf_Fee_Gl.distribution','Distribution','Column'
GO
sp_rename 'dbo.Cf_Fee_Gl.idfee_gl','Fee_Gl_Id','Column'
GO
sp_rename 'dbo.Cf_Fee_Gl.idfee_type','Fee_Type_Id','Column'
GO
sp_rename 'dbo.Cf_Fee_Gl.idglacct','Glacct_Id','Column'
GO
sp_rename 'dbo.Cf_Fee_Gl.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Cf_Fee_Gl.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Cf_Fee_Gl.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Cf_Fee_Gl.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Cf_Fee_Type.cap_person_day_invoice_amt','Cap_Person_Day_Invoice_Amt','Column'
GO
sp_rename 'dbo.Cf_Fee_Type.cap_person_invoice_amt','Cap_Person_Invoice_Amt','Column'
GO
sp_rename 'dbo.Cf_Fee_Type.cap_person_period_invoice_amt','Cap_Person_Period_Invoice_Amt','Column'
GO
sp_rename 'dbo.Cf_Fee_Type.cap_total_invoice_amt','Cap_Total_Invoice_Amt','Column'
GO
sp_rename 'dbo.Cf_Fee_Type.cap_ytd_limit_amt','Cap_Ytd_Limit_Amt','Column'
GO
sp_rename 'dbo.Cf_Fee_Type.category','Category','Column'
GO
sp_rename 'dbo.Cf_Fee_Type.idContract','Contract_Id','Column'
GO
sp_rename 'dbo.Cf_Fee_Type.create_datetime','Created_On','Column'
GO
sp_rename 'dbo.Cf_Fee_Type.description','Description','Column'
GO
sp_rename 'dbo.Cf_Fee_Type.employee_type','Fee_Employee_Type','Column'
GO
sp_rename 'dbo.Cf_Fee_Type.fee_type','Fee_Type','Column'
GO
sp_rename 'dbo.Cf_Fee_Type.idfee_type','Fee_Type_Id','Column'
GO
sp_rename 'dbo.Cf_Fee_Type.idglacct','Glacct_Id','Column'
GO
sp_rename 'dbo.Cf_Fee_Type.is_allow_for_batch','Is_Allow_For_Batch','Column'
GO
sp_rename 'dbo.Cf_Fee_Type.is_based_on_location','Is_Based_On_Location','Column'
GO
sp_rename 'dbo.Cf_Fee_Type.is_based_on_wcomp','Is_Based_On_Wcomp','Column'
GO
sp_rename 'dbo.Cf_Fee_Type.is_calc_on_expense_nontaxable','Is_Calc_On_Expense_Nontaxable','Column'
GO
sp_rename 'dbo.Cf_Fee_Type.is_calc_on_expense_taxable','Is_Calc_On_Expense_Taxable','Column'
GO
sp_rename 'dbo.Cf_Fee_Type.is_calc_on_fringes','Is_Calc_On_Fringes','Column'
GO
sp_rename 'dbo.Cf_Fee_Type.is_calc_on_gross_nontaxable','Is_Calc_On_Gross_Nontaxable','Column'
GO
sp_rename 'dbo.Cf_Fee_Type.is_calc_on_gross_taxable','Is_Calc_On_Gross_Taxable','Column'
GO
sp_rename 'dbo.Cf_Fee_Type.is_calc_on_invoice_total','Is_Calc_On_Invoice_Total','Column'
GO
sp_rename 'dbo.Cf_Fee_Type.is_calc_on_taxes','Is_Calc_On_Taxes','Column'
GO
sp_rename 'dbo.Cf_Fee_Type.is_calc_on_wcomp','Is_Calc_On_Wcomp','Column'
GO
sp_rename 'dbo.Cf_Fee_Type.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Cf_Fee_Type.is_exclude_wcomp','Is_Exclude_Wcomp','Column'
GO
sp_rename 'dbo.Cf_Fee_Type.is_gl_breakdown','Is_Gl_Breakdown','Column'
GO
sp_rename 'dbo.Cf_Fee_Type.is_replace_billing_taxes','Is_Replace_Billing_Taxes','Column'
GO
sp_rename 'dbo.Cf_Fee_Type.min_invoice_amt','Min_Invoice_Amt','Column'
GO
sp_rename 'dbo.Cf_Fee_Type.min_person_day_invoice_amt','Min_Person_Day_Invoice_Amt','Column'
GO
sp_rename 'dbo.Cf_Fee_Type.min_person_invoice_amt','Min_Person_Invoice_Amt','Column'
GO
sp_rename 'dbo.Cf_Fee_Type.min_person_period_invoice_amt','Min_Person_Period_Invoice_Amt','Column'
GO
sp_rename 'dbo.Cf_Fee_Type.not_before_client_payroll_weeks','Not_Before_Client_Payroll_Weeks','Column'
GO
sp_rename 'dbo.Cf_Fee_Type.not_before_client_total_gross','Not_Before_Client_Total_Gross','Column'
GO
sp_rename 'dbo.Cf_Fee_Type.not_before_pay_date','Not_Before_Pay_Date','Column'
GO
sp_rename 'dbo.Cf_Fee_Type.idOverhead_type_cc','Overhead_Type_Cc_Id','Column'
GO
sp_rename 'dbo.Cf_Fee_Type.idoverhead_type','Overhead_Type_Id','Column'
GO
sp_rename 'dbo.Cf_Fee_Type.idOverhead_type_uf','Overhead_Type_Uf_Id','Column'
GO
sp_rename 'dbo.Cf_Fee_Type.rate','Rate','Column'
GO
sp_rename 'dbo.Cf_Fee_Type.ratetype','Rate_Type','Column'
GO
sp_rename 'dbo.Cf_Fee_Type.status','Status','Column'
GO
sp_rename 'dbo.Cf_Fee_Type.idUnionLocal','Union_Local_Id','Column'
GO
sp_rename 'dbo.Cf_Fee_Type.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Cf_Fee_Type.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Cf_Fee_Type.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Cf_Fee_Wcomp.idClient','Client_Id','Column'
GO
sp_rename 'dbo.Cf_Fee_Wcomp.create_datetime','Created_On','Column'
GO
sp_rename 'dbo.Cf_Fee_Wcomp.ideor','Eor_Id','Column'
GO
sp_rename 'dbo.Cf_Fee_Wcomp.idfee_type','Fee_Type_Id','Column'
GO
sp_rename 'dbo.Cf_Fee_Wcomp.idfee_wcomp','Fee_Wcomp_Id','Column'
GO
sp_rename 'dbo.Cf_Fee_Wcomp.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Cf_Fee_Wcomp.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Cf_Fee_Wcomp.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Cf_Fee_Wcomp.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Cf_Fee_Wcomp.work_comp_type','Work_Comp_Type','Column'
GO
sp_rename 'dbo.Cf_Wc_Code.description','Description','Column'
GO
sp_rename 'dbo.Cf_Wc_Code.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Cf_Wc_Code.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Cf_Wc_Code.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Cf_Wc_Code.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Cf_Wc_Code.wc_code','Wc_Code','Column'
GO
sp_rename 'dbo.Cf_Wc_Code.idwc_code','Wc_Code_Id','Column'
GO
sp_rename 'dbo.Cf_Wc_Group.description','Description','Column'
GO
sp_rename 'dbo.Cf_Wc_Group.exp_gl_acct','Exp_Gl_Acct','Column'
GO
sp_rename 'dbo.Cf_Wc_Group.exp_ratio','Exp_Ratio','Column'
GO
sp_rename 'dbo.Cf_Wc_Group.is_active','Is_Active','Column'
GO
sp_rename 'dbo.Cf_Wc_Group.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Cf_Wc_Group.is_exclude_corp','Is_Exclude_Corp','Column'
GO
sp_rename 'dbo.Cf_Wc_Group.is_ot_premium','Is_Ot_Premium','Column'
GO
sp_rename 'dbo.Cf_Wc_Group.lia_gl_acct','Lia_Gl_Acct','Column'
GO
sp_rename 'dbo.Cf_Wc_Group.rev_gl_acct','Rev_Gl_Acct','Column'
GO
sp_rename 'dbo.Cf_Wc_Group.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Cf_Wc_Group.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Cf_Wc_Group.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Cf_Wc_Group.wc_group','Wc_Group','Column'
GO
sp_rename 'dbo.Cf_Wc_Group.idwc_group','Wc_Group_Id','Column'
GO
sp_rename 'dbo.Cf_Wc_State.effective_date','Effective_Date','Column'
GO
sp_rename 'dbo.Cf_Wc_State.import_datetime','Import_Datetime','Column'
GO
sp_rename 'dbo.Cf_Wc_State.import_file_name','Import_File_Name','Column'
GO
sp_rename 'dbo.Cf_Wc_State.is_based_on_hours','Is_Based_On_Hours','Column'
GO
sp_rename 'dbo.Cf_Wc_State.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Cf_Wc_State.Is_Employee_Workers_Comp','Is_Employee_Workers_Comp','Column'
GO
sp_rename 'dbo.Cf_Wc_State.is_exclude_corp','Is_Exclude_Corp','Column'
GO
sp_rename 'dbo.Cf_Wc_State.limit','Limit','Column'
GO
sp_rename 'dbo.Cf_Wc_State.rate','Rate','Column'
GO
sp_rename 'dbo.Cf_Wc_State.state','State','Column'
GO
sp_rename 'dbo.Cf_Wc_State.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Cf_Wc_State.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Cf_Wc_State.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Cf_Wc_State.idwc_code','Wc_Code_Id','Column'
GO
sp_rename 'dbo.Cf_Wc_State.idwc_group','Wc_Group_Id','Column'
GO
sp_rename 'dbo.Cf_Wc_State.idwc_state','Wc_State_Id','Column'
GO
sp_rename 'dbo.Cl_Benefit_Project_Mapping.Benefit_Project','Benefit_Project','Column'
GO
sp_rename 'dbo.Cl_Benefit_Project_Mapping.Benefit_Project_Description','Benefit_Project_Description','Column'
GO
sp_rename 'dbo.Cl_Benefit_Project_Mapping.Benefit_Project_Id','Benefit_Project_Id','Column'
GO
sp_rename 'dbo.Cl_Benefit_Project_Mapping.Is_Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Cl_Benefit_Project_Mapping.Update_Count','Update_Count','Column'
GO
sp_rename 'dbo.Cl_Benefit_Project_Mapping.Updated_By','Updated_By','Column'
GO
sp_rename 'dbo.Cl_Benefit_Project_Mapping.Updated_On','Updated_On','Column'
GO
sp_rename 'dbo.Cl_Benefit_Project_Mapping.Value_Number','Value_Number','Column'
GO
sp_rename 'dbo.Cl_Benefit_Sub_Project_Mapping.Benefit_Sub_Project','Benefit_Sub_Project','Column'
GO
sp_rename 'dbo.Cl_Benefit_Sub_Project_Mapping.Benefit_Sub_Project_Id','Benefit_Sub_Project_Id','Column'
GO
sp_rename 'dbo.Cl_Benefit_Sub_Project_Mapping.Benefit_SubProject_Description','Benefit_SubProject_Description','Column'
GO
sp_rename 'dbo.Cl_Benefit_Sub_Project_Mapping.Is_Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Cl_Benefit_Sub_Project_Mapping.Update_Count','Update_Count','Column'
GO
sp_rename 'dbo.Cl_Benefit_Sub_Project_Mapping.Updated_By','Updated_By','Column'
GO
sp_rename 'dbo.Cl_Benefit_Sub_Project_Mapping.Updated_On','Updated_On','Column'
GO
sp_rename 'dbo.Cl_Benefit_Sub_Project_Mapping.Value_Number','Value_Number','Column'
GO
sp_rename 'dbo.Cl_Budget_Type.Budget_Type','Budget_Type','Column'
GO
sp_rename 'dbo.Cl_Budget_Type.Budget_Type_Description','Budget_Type_Description','Column'
GO
sp_rename 'dbo.Cl_Budget_Type.Budget_Type_Id','Budget_Type_Id','Column'
GO
sp_rename 'dbo.Cl_Budget_Type.Is_Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Cl_Budget_Type.Update_Count','Update_Count','Column'
GO
sp_rename 'dbo.Cl_Budget_Type.Updated_By','Updated_By','Column'
GO
sp_rename 'dbo.Cl_Budget_Type.Updated_On','Updated_On','Column'
GO
sp_rename 'dbo.Cl_Budget_Type.Value_Number','Value_Number','Column'
GO
sp_rename 'dbo.Cl_Client.am_customer_num','Am_Customer_Num','Column'
GO
sp_rename 'dbo.Cl_Client.check_stub_detail','Check_Stub_Detail','Column'
GO
sp_rename 'dbo.Cl_Client.idClient_billing_pool','Client_Billing_Pool_Id','Column'
GO
sp_rename 'dbo.Cl_Client.client_coordinator_email','Client_Coordinator_Email','Column'
GO
sp_rename 'dbo.Cl_Client.idClient','Client_Id','Column'
GO
sp_rename 'dbo.Cl_Client.Client_Name','Client_Name','Column'
GO
sp_rename 'dbo.Cl_Client.idClient_Parent','Client_Parent_Id','Column'
GO
sp_rename 'dbo.Cl_Client.idclient_prod','Client_Prod_Id','Column'
GO
sp_rename 'dbo.Cl_Client.idclient_r10','Client_R10_Id','Column'
GO
sp_rename 'dbo.Cl_Client.Client_Type_Id','Client_Type_Id','Column'
GO
sp_rename 'dbo.Cl_Client.idcost_group','Cost_Group_Id','Column'
GO
sp_rename 'dbo.Cl_Client.create_date','Created_On','Column'
GO
sp_rename 'dbo.Cl_Client.credit_limit','Credit_Limit','Column'
GO
sp_rename 'dbo.Cl_Client.credit_terms','Credit_Terms','Column'
GO
sp_rename 'dbo.Cl_Client.Department_Id','Department_Id','Column'
GO
sp_rename 'dbo.Cl_Client.iddisk_format','Disk_Format_Id','Column'
GO
sp_rename 'dbo.Cl_Client.ideor','Eor_Id','Column'
GO
sp_rename 'dbo.Cl_Client.external_client_id','External_Client_Id','Column'
GO
sp_rename 'dbo.Cl_Client.external_client_id_len','External_Client_Id_Len','Column'
GO
sp_rename 'dbo.Cl_Client.fein_number','Fein_Number','Column'
GO
sp_rename 'dbo.Cl_Client.has_outstanding_balance','Has_Outstanding_Balance','Column'
GO
sp_rename 'dbo.Cl_Client.home_venue','Home_Venue','Column'
GO
sp_rename 'dbo.Cl_Client.ignore_premium_OT','Ignore_Premium_Ot','Column'
GO
sp_rename 'dbo.Cl_Client.incl_gold_hrs_in_weekly_gty','Incl_Gold_Hrs_In_Weekly_Gty','Column'
GO
sp_rename 'dbo.Cl_Client.is_active','Is_Active','Column'
GO
sp_rename 'dbo.Cl_Client.allow_client_use','Is_Allow_Client_Use','Column'
GO
sp_rename 'dbo.Cl_Client.is_allow_employee_punches','Is_Allow_Employee_Punches','Column'
GO
sp_rename 'dbo.Cl_Client.is_auto_timecard_refresh','Is_Auto_Timecard_Refresh','Column'
GO
sp_rename 'dbo.Cl_Client.calc_taxes','Is_Calc_Taxes','Column'
GO
sp_rename 'dbo.Cl_Client.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Cl_Client.is_egnyte','Is_Egnyte','Column'
GO
sp_rename 'dbo.Cl_Client.is_force_no_fringe_calc','Is_Force_No_Fringe_Calc','Column'
GO
sp_rename 'dbo.Cl_Client.is_force_sui_on_res','Is_Force_Sui_On_Res','Column'
GO
sp_rename 'dbo.Cl_Client.is_force_wc_on_res','Is_Force_Wc_On_Res','Column'
GO
sp_rename 'dbo.Cl_Client.hide_gross_from_project_user','Is_Hide_Gross_From_Project_User','Column'
GO
sp_rename 'dbo.Cl_Client.is_no_bill_futa_cr','Is_No_Bill_Futa_Cr','Column'
GO
sp_rename 'dbo.Cl_Client.is_no_billing_cutoffs','Is_No_Billing_Cutoffs','Column'
GO
sp_rename 'dbo.Cl_Client.is_send_check_to_client','Is_Send_Check_To_Client','Column'
GO
sp_rename 'dbo.Cl_Client.is_sick_time_accrual','Is_Sick_Time_Accrual','Column'
GO
sp_rename 'dbo.Cl_Client.unlock_comm_occ_pay_rates','Is_Unlock_Comm_Occ_Pay_Rates','Column'
GO
sp_rename 'dbo.Cl_Client.use_costcode_mapping','Is_Use_Costcode_Mapping','Column'
GO
sp_rename 'dbo.Cl_Client.wage_base_per_client','Is_Wage_Base_Per_Client','Column'
GO
sp_rename 'dbo.Cl_Client.waive_MP','Is_Waive_Mp','Column'
GO
sp_rename 'dbo.Cl_Client.max_invoice_amt','Max_Invoice_Amt','Column'
GO
sp_rename 'dbo.Cl_Client.producers_week_sow','Producers_Week_Sow','Column'
GO
sp_rename 'dbo.Cl_Client.idproduct_line','Product_Line_Id','Column'
GO
sp_rename 'dbo.Cl_Client.Project_Special_Rule_Id','Project_Special_Rule_Id','Column'
GO
sp_rename 'dbo.Cl_Client.idreport_group','Report_Group_Id','Column'
GO
sp_rename 'dbo.Cl_Client.start_of_producers_week','Start_Of_Producers_Week','Column'
GO
sp_rename 'dbo.Cl_Client.start_of_work_period','Start_Of_Work_Period','Column'
GO
sp_rename 'dbo.Cl_Client.time_card_sow','Time_Card_Sow','Column'
GO
sp_rename 'dbo.Cl_Client.idTracking_key_set','Tracking_Key_Set_Id','Column'
GO
sp_rename 'dbo.Cl_Client.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Cl_Client.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Cl_Client.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Cl_Client.user_id_prefix','User_Id_Prefix','Column'
GO
sp_rename 'dbo.Cl_Client.idwc_group','Wc_Group_Id','Column'
GO
sp_rename 'dbo.Cl_Client.wcomp_type_code','Wcomp_Type_Code','Column'
GO
sp_rename 'dbo.Cl_Client_Benefit_Grp.idbenefit_group','Benefit_Group_Id','Column'
GO
sp_rename 'dbo.Cl_Client_Benefit_Grp.benefit_grp_id','Benefit_Grp_Id','Column'
GO
sp_rename 'dbo.Cl_Client_Benefit_Grp.idclient_benefit_grp','Client_Benefit_Grp_Id','Column'
GO
sp_rename 'dbo.Cl_Client_Benefit_Grp.idclient','Client_Id','Column'
GO
sp_rename 'dbo.Cl_Client_Benefit_Grp.create_datetime','Created_On','Column'
GO
sp_rename 'dbo.Cl_Client_Benefit_Grp.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Cl_Client_Benefit_Grp.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Cl_Client_Benefit_Grp.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Cl_Client_Benefit_Grp.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Cl_Client_Billing_Contact.address_1','Addr_Line_1','Column'
GO
sp_rename 'dbo.Cl_Client_Billing_Contact.address_2','Addr_Line_2','Column'
GO
sp_rename 'dbo.Cl_Client_Billing_Contact.addr_type','Addr_Type','Column'
GO
sp_rename 'dbo.Cl_Client_Billing_Contact.am_customer_num','Am_Customer_Num','Column'
GO
sp_rename 'dbo.Cl_Client_Billing_Contact.city','City','Column'
GO
sp_rename 'dbo.Cl_Client_Billing_Contact.idClient_billing_contact','Client_Billing_Contact_Id','Column'
GO
sp_rename 'dbo.Cl_Client_Billing_Contact.idClient','Client_Id','Column'
GO
sp_rename 'dbo.Cl_Client_Billing_Contact.contact_first','Contact_First_Name','Column'
GO
sp_rename 'dbo.Cl_Client_Billing_Contact.contact_last','Contact_Last_Name','Column'
GO
sp_rename 'dbo.Cl_Client_Billing_Contact.contact_title','Contact_Title','Column'
GO
sp_rename 'dbo.Cl_Client_Billing_Contact.country','Country','Column'
GO
sp_rename 'dbo.Cl_Client_Billing_Contact.email','Email','Column'
GO
sp_rename 'dbo.Cl_Client_Billing_Contact.fax','Fax','Column'
GO
sp_rename 'dbo.Cl_Client_Billing_Contact.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Cl_Client_Billing_Contact.phone1','Phone1','Column'
GO
sp_rename 'dbo.Cl_Client_Billing_Contact.phone2','Phone2','Column'
GO
sp_rename 'dbo.Cl_Client_Billing_Contact.production_company','Production_Company','Column'
GO
sp_rename 'dbo.Cl_Client_Billing_Contact.state','State','Column'
GO
sp_rename 'dbo.Cl_Client_Billing_Contact.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Cl_Client_Billing_Contact.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Cl_Client_Billing_Contact.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Cl_Client_Billing_Contact.zip','Zip','Column'
GO
sp_rename 'dbo.Cl_Client_Billing_Pool.idClient_billing_pool','Client_Billing_Pool_Id','Column'
GO
sp_rename 'dbo.Cl_Client_Billing_Pool.description','Description','Column'
GO
sp_rename 'dbo.Cl_Client_Billing_Pool.ideor','Eor_Id','Column'
GO
sp_rename 'dbo.Cl_Client_Billing_Pool.is_active','Is_Active','Column'
GO
sp_rename 'dbo.Cl_Client_Billing_Pool.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Cl_Client_Billing_Pool.pool_name','Pool_Name','Column'
GO
sp_rename 'dbo.Cl_Client_Billing_Pool.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Cl_Client_Billing_Pool.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Cl_Client_Billing_Pool.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Cl_Client_Contract.idClient_contract','Client_Contract_Id','Column'
GO
sp_rename 'dbo.Cl_Client_Contract.idClient','Client_Id','Column'
GO
sp_rename 'dbo.Cl_Client_Contract.idContract','Contract_Id','Column'
GO
sp_rename 'dbo.Cl_Client_Contract.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Cl_Client_Contract.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Cl_Client_Contract.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Cl_Client_Contract.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Cl_Client_Coordinators.client_id','Client_Id','Column'
GO
sp_rename 'dbo.Cl_Client_Coordinators.coordinator_id','Coordinator_Id','Column'
GO
sp_rename 'dbo.Cl_Client_Coordinators.coordinator_user_id','Coordinator_User_Id','Column'
GO
sp_rename 'dbo.Cl_Client_Coordinators.deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Cl_Client_Coordinators.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Cl_Client_Coordinators.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Cl_Client_Costcode_Mapping.idclient_costcode_mapping','Client_Costcode_Mapping_Id','Column'
GO
sp_rename 'dbo.Cl_Client_Costcode_Mapping.idClient','Client_Id','Column'
GO
sp_rename 'dbo.Cl_Client_Costcode_Mapping.idContract','Contract_Id','Column'
GO
sp_rename 'dbo.Cl_Client_Costcode_Mapping.day_number','Day_Number','Column'
GO
sp_rename 'dbo.Cl_Client_Costcode_Mapping.day_of_week','Day_Of_Week','Column'
GO
sp_rename 'dbo.Cl_Client_Costcode_Mapping.g_Mult','G_Mult','Column'
GO
sp_rename 'dbo.Cl_Client_Costcode_Mapping.htg_pay_code','Htg_Pay_Code','Column'
GO
sp_rename 'dbo.Cl_Client_Costcode_Mapping.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Cl_Client_Costcode_Mapping.not_null_count','Not_Null_Count','Column'
GO
sp_rename 'dbo.Cl_Client_Costcode_Mapping.idSchedule','Schedule_Id','Column'
GO
sp_rename 'dbo.Cl_Client_Costcode_Mapping.idScheduleOccupation','Schedule_Occupation_Id','Column'
GO
sp_rename 'dbo.Cl_Client_Costcode_Mapping.tk1_val','Tk1_Val','Column'
GO
sp_rename 'dbo.Cl_Client_Costcode_Mapping.tk10_val','Tk10_Val','Column'
GO
sp_rename 'dbo.Cl_Client_Costcode_Mapping.tk2_val','Tk2_Val','Column'
GO
sp_rename 'dbo.Cl_Client_Costcode_Mapping.tk3_val','Tk3_Val','Column'
GO
sp_rename 'dbo.Cl_Client_Costcode_Mapping.tk4_val','Tk4_Val','Column'
GO
sp_rename 'dbo.Cl_Client_Costcode_Mapping.tk5_val','Tk5_Val','Column'
GO
sp_rename 'dbo.Cl_Client_Costcode_Mapping.tk6_val','Tk6_Val','Column'
GO
sp_rename 'dbo.Cl_Client_Costcode_Mapping.tk7_val','Tk7_Val','Column'
GO
sp_rename 'dbo.Cl_Client_Costcode_Mapping.tk8_val','Tk8_Val','Column'
GO
sp_rename 'dbo.Cl_Client_Costcode_Mapping.tk9_val','Tk9_Val','Column'
GO
sp_rename 'dbo.Cl_Client_Costcode_Mapping.idUnionContract','Union_Contract_Id','Column'
GO
sp_rename 'dbo.Cl_Client_Costcode_Mapping.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Cl_Client_Costcode_Mapping.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Cl_Client_Costcode_Mapping.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Cl_Client_Fee.am_customer_num','Am_Customer_Num','Column'
GO
sp_rename 'dbo.Cl_Client_Fee.cap_person_day_invoice_amt','Cap_Person_Day_Invoice_Amt','Column'
GO
sp_rename 'dbo.Cl_Client_Fee.cap_person_invoice_amt','Cap_Person_Invoice_Amt','Column'
GO
sp_rename 'dbo.Cl_Client_Fee.cap_person_period_invoice_amt','Cap_Person_Period_Invoice_Amt','Column'
GO
sp_rename 'dbo.Cl_Client_Fee.cap_total_invoice_amt','Cap_Total_Invoice_Amt','Column'
GO
sp_rename 'dbo.Cl_Client_Fee.cap_ytd_limit_amt','Cap_Ytd_Limit_Amt','Column'
GO
sp_rename 'dbo.Cl_Client_Fee.idClient_fee','Client_Fee_Id','Column'
GO
sp_rename 'dbo.Cl_Client_Fee.idClient','Client_Id','Column'
GO
sp_rename 'dbo.Cl_Client_Fee.create_datetime','Created_On','Column'
GO
sp_rename 'dbo.Cl_Client_Fee.idfee_type','Fee_Type_Id','Column'
GO
sp_rename 'dbo.Cl_Client_Fee.is_default','Is_Default','Column'
GO
sp_rename 'dbo.Cl_Client_Fee.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Cl_Client_Fee.limit','Limit','Column'
GO
sp_rename 'dbo.Cl_Client_Fee.min_amt','Min_Amt','Column'
GO
sp_rename 'dbo.Cl_Client_Fee.min_invoice_amt','Min_Invoice_Amt','Column'
GO
sp_rename 'dbo.Cl_Client_Fee.min_person_day_invoice_amt','Min_Person_Day_Invoice_Amt','Column'
GO
sp_rename 'dbo.Cl_Client_Fee.min_person_invoice_amt','Min_Person_Invoice_Amt','Column'
GO
sp_rename 'dbo.Cl_Client_Fee.min_person_period_invoice_amt','Min_Person_Period_Invoice_Amt','Column'
GO
sp_rename 'dbo.Cl_Client_Fee.not_before_client_payroll_weeks','Not_Before_Client_Payroll_Weeks','Column'
GO
sp_rename 'dbo.Cl_Client_Fee.not_before_client_total_gross','Not_Before_Client_Total_Gross','Column'
GO
sp_rename 'dbo.Cl_Client_Fee.not_before_pay_date','Not_Before_Pay_Date','Column'
GO
sp_rename 'dbo.Cl_Client_Fee.rate','Rate','Column'
GO
sp_rename 'dbo.Cl_Client_Fee.tk1_val','Tk1_Val','Column'
GO
sp_rename 'dbo.Cl_Client_Fee.tk10_val','Tk10_Val','Column'
GO
sp_rename 'dbo.Cl_Client_Fee.tk2_val','Tk2_Val','Column'
GO
sp_rename 'dbo.Cl_Client_Fee.tk3_val','Tk3_Val','Column'
GO
sp_rename 'dbo.Cl_Client_Fee.tk4_val','Tk4_Val','Column'
GO
sp_rename 'dbo.Cl_Client_Fee.tk5_val','Tk5_Val','Column'
GO
sp_rename 'dbo.Cl_Client_Fee.tk6_val','Tk6_Val','Column'
GO
sp_rename 'dbo.Cl_Client_Fee.tk7_val','Tk7_Val','Column'
GO
sp_rename 'dbo.Cl_Client_Fee.tk8_val','Tk8_Val','Column'
GO
sp_rename 'dbo.Cl_Client_Fee.tk9_val','Tk9_Val','Column'
GO
sp_rename 'dbo.Cl_Client_Fee.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Cl_Client_Fee.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Cl_Client_Fee.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Cl_Client_Fee_Loc.idclient_fee_loc','Client_Fee_Loc_Id','Column'
GO
sp_rename 'dbo.Cl_Client_Fee_Loc.idClient','Client_Id','Column'
GO
sp_rename 'dbo.Cl_Client_Fee_Loc.create_datetime','Created_On','Column'
GO
sp_rename 'dbo.Cl_Client_Fee_Loc.idfee_type','Fee_Type_Id','Column'
GO
sp_rename 'dbo.Cl_Client_Fee_Loc.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Cl_Client_Fee_Loc.limit','Limit','Column'
GO
sp_rename 'dbo.Cl_Client_Fee_Loc.idLocation','Location_Id','Column'
GO
sp_rename 'dbo.Cl_Client_Fee_Loc.rate','Rate','Column'
GO
sp_rename 'dbo.Cl_Client_Fee_Loc.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Cl_Client_Fee_Loc.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Cl_Client_Fee_Loc.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Cl_Client_Ot_Prem_Mult.idClient','Client_Id','Column'
GO
sp_rename 'dbo.Cl_Client_Ot_Prem_Mult.idClient_ot_prem_mult','Client_Ot_Prem_Mult_Id','Column'
GO
sp_rename 'dbo.Cl_Client_Ot_Prem_Mult.g_mult','G_Mult','Column'
GO
sp_rename 'dbo.Cl_Client_Ot_Prem_Mult.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Cl_Client_Ot_Prem_Mult.ot_prem_mult','Ot_Prem_Mult','Column'
GO
sp_rename 'dbo.Cl_Client_Ot_Prem_Mult.ot_prem_mult_dec','Ot_Prem_Mult_Dec','Column'
GO
sp_rename 'dbo.Cl_Client_Ot_Prem_Mult.ot_premium_based_on','Ot_Premium_Based_On','Column'
GO
sp_rename 'dbo.Cl_Client_Ot_Prem_Mult.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Cl_Client_Ot_Prem_Mult.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Cl_Client_Ot_Prem_Mult.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Cl_Client_Prod_Job_Num.idclient','Client_Id','Column'
GO
sp_rename 'dbo.Cl_Client_Prod_Job_Num.idclient_prod_job_num','Client_Prod_Job_Num_Id','Column'
GO
sp_rename 'dbo.Cl_Client_Prod_Job_Num.create_datetime','Created_On','Column'
GO
sp_rename 'dbo.Cl_Client_Prod_Job_Num.description','Description','Column'
GO
sp_rename 'dbo.Cl_Client_Prod_Job_Num.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Cl_Client_Prod_Job_Num.prod_job_num','Prod_Job_Num','Column'
GO
sp_rename 'dbo.Cl_Client_Prod_Job_Num.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Cl_Client_Prod_Job_Num.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Cl_Client_Prod_Job_Num.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Cl_Client_Salesperson.am_customer_num','Am_Customer_Num','Column'
GO
sp_rename 'dbo.Cl_Client_Salesperson.idClient','Client_Id','Column'
GO
sp_rename 'dbo.Cl_Client_Salesperson.idClient_salesperson','Client_Sales_Person_Id','Column'
GO
sp_rename 'dbo.Cl_Client_Salesperson.create_datetime','Created_On','Column'
GO
sp_rename 'dbo.Cl_Client_Salesperson.effective_date','Effective_Date','Column'
GO
sp_rename 'dbo.Cl_Client_Salesperson.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Cl_Client_Salesperson.rate_year_1','Rate_Year_1','Column'
GO
sp_rename 'dbo.Cl_Client_Salesperson.rate_year_2','Rate_Year_2','Column'
GO
sp_rename 'dbo.Cl_Client_Salesperson.rate_year_3','Rate_Year_3','Column'
GO
sp_rename 'dbo.Cl_Client_Salesperson.idSalesperson','Sales_Person_Id','Column'
GO
sp_rename 'dbo.Cl_Client_Salesperson.salesperson_code','Salesperson_Code','Column'
GO
sp_rename 'dbo.Cl_Client_Salesperson.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Cl_Client_Salesperson.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Cl_Client_Salesperson.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Cl_Client_Sui.idClient','Client_Id','Column'
GO
sp_rename 'dbo.Cl_Client_Sui.idClient_sui','Client_Sui_Id','Column'
GO
sp_rename 'dbo.Cl_Client_Sui.create_datetime','Created_On','Column'
GO
sp_rename 'dbo.Cl_Client_Sui.effective_date','Effective_Date','Column'
GO
sp_rename 'dbo.Cl_Client_Sui.ideor','Eor_Id','Column'
GO
sp_rename 'dbo.Cl_Client_Sui.import_datetime','Import_Datetime','Column'
GO
sp_rename 'dbo.Cl_Client_Sui.import_file_name','Import_File_Name','Column'
GO
sp_rename 'dbo.Cl_Client_Sui.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Cl_Client_Sui.include_other_state_sui_wages_in_ytd','Is_Include_Other_State_Sui_Wages_In_Ytd','Column'
GO
sp_rename 'dbo.Cl_Client_Sui.rate','Rate','Column'
GO
sp_rename 'dbo.Cl_Client_Sui.state','State','Column'
GO
sp_rename 'dbo.Cl_Client_Sui.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Cl_Client_Sui.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Cl_Client_Sui.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Cl_Client_Sui.year','Year','Column'
GO
sp_rename 'dbo.Cl_Client_Type.Client_Type','Client_Type','Column'
GO
sp_rename 'dbo.Cl_Client_Type.Client_Type_Description','Client_Type_Description','Column'
GO
sp_rename 'dbo.Cl_Client_Type.Client_Type_Id','Client_Type_Id','Column'
GO
sp_rename 'dbo.Cl_Client_Type.Is_Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Cl_Client_Type.Update_Count','Update_Count','Column'
GO
sp_rename 'dbo.Cl_Client_Type.Updated_By','Updated_By','Column'
GO
sp_rename 'dbo.Cl_Client_Type.Updated_On','Updated_On','Column'
GO
sp_rename 'dbo.Cl_Client_Type.Value_Number','Value_Number','Column'
GO
sp_rename 'dbo.Cl_Client_Venue_Load_Detail.idClient','Client_Id','Column'
GO
sp_rename 'dbo.Cl_Client_Venue_Load_Detail.idClientVenueLoadDate','Client_Venue_Load_Date_Id','Column'
GO
sp_rename 'dbo.Cl_Client_Venue_Load_Detail.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Cl_Client_Venue_Load_Detail.load_date','Load_Date','Column'
GO
sp_rename 'dbo.Cl_Client_Venue_Load_Detail.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Cl_Client_Venue_Load_Detail.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Cl_Client_Venue_Load_Detail.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Cl_Department.Department_Description','Department_Description','Column'
GO
sp_rename 'dbo.Cl_Department.Department_Id','Department_Id','Column'
GO
sp_rename 'dbo.Cl_Department.Department_Name','Department_Name','Column'
GO
sp_rename 'dbo.Cl_Department.Is_Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Cl_Department.Update_Count','Update_Count','Column'
GO
sp_rename 'dbo.Cl_Department.Updated_By','Updated_By','Column'
GO
sp_rename 'dbo.Cl_Department.Updated_On','Updated_On','Column'
GO
sp_rename 'dbo.Cl_Department.Value_Number','Value_Number','Column'
GO
sp_rename 'dbo.Cl_Project.am_job_num','Am_Job_Num','Column'
GO
sp_rename 'dbo.Cl_Project.Budget_Type_Id','Budget_Type_Id','Column'
GO
sp_rename 'dbo.Cl_Project.check_stub_detail','Check_Stub_Detail','Column'
GO
sp_rename 'dbo.Cl_Project.idClient_billing_contact','Client_Billing_Contact_Id','Column'
GO
sp_rename 'dbo.Cl_Project.idClient','Client_Id','Column'
GO
sp_rename 'dbo.Cl_Project.idclient_prod_job_num','Client_Prod_Job_Num_Id','Column'
GO
sp_rename 'dbo.Cl_Project.Contact_Email','Contact_Email','Column'
GO
sp_rename 'dbo.Cl_Project.Contact_Name','Contact_Name','Column'
GO
sp_rename 'dbo.Cl_Project.Contact_Phone','Contact_Phone','Column'
GO
sp_rename 'dbo.Cl_Project.Contract_Type_Id','Contract_Type_Id','Column'
GO
sp_rename 'dbo.Cl_Project.idcost_group','Cost_Group_Id','Column'
GO
sp_rename 'dbo.Cl_Project.credit_terms','Credit_Terms','Column'
GO
sp_rename 'dbo.Cl_Project.default_time_in','Default_Time_In','Column'
GO
sp_rename 'dbo.Cl_Project.default_time_m1_in','Default_Time_M1_In','Column'
GO
sp_rename 'dbo.Cl_Project.default_time_m1_out','Default_Time_M1_Out','Column'
GO
sp_rename 'dbo.Cl_Project.default_time_out','Default_Time_Out','Column'
GO
sp_rename 'dbo.Cl_Project.default_tk1_val','Default_Tk1_Val','Column'
GO
sp_rename 'dbo.Cl_Project.default_tk10_val','Default_Tk10_Val','Column'
GO
sp_rename 'dbo.Cl_Project.default_tk2_val','Default_Tk2_Val','Column'
GO
sp_rename 'dbo.Cl_Project.default_tk3_val','Default_Tk3_Val','Column'
GO
sp_rename 'dbo.Cl_Project.default_tk4_val','Default_Tk4_Val','Column'
GO
sp_rename 'dbo.Cl_Project.default_tk5_val','Default_Tk5_Val','Column'
GO
sp_rename 'dbo.Cl_Project.default_tk6_val','Default_Tk6_Val','Column'
GO
sp_rename 'dbo.Cl_Project.default_tk7_val','Default_Tk7_Val','Column'
GO
sp_rename 'dbo.Cl_Project.default_tk8_val','Default_Tk8_Val','Column'
GO
sp_rename 'dbo.Cl_Project.default_tk9_val','Default_Tk9_Val','Column'
GO
sp_rename 'dbo.Cl_Project.default_work_zone','Default_Work_Zone','Column'
GO
sp_rename 'dbo.Cl_Project.Department_Id','Department_Id','Column'
GO
sp_rename 'dbo.Cl_Project.description','Description','Column'
GO
sp_rename 'dbo.Cl_Project.iddisk_format','Disk_Format_Id','Column'
GO
sp_rename 'dbo.Cl_Project.idUnion_jurisdiction','Hire_Location_Id','Column'
GO
sp_rename 'dbo.Cl_Project.is_active','Is_Active','Column'
GO
sp_rename 'dbo.Cl_Project.allow_client_use','Is_Allow_Client_Use','Column'
GO
sp_rename 'dbo.Cl_Project.allow_pay_below_scale','Is_Allow_Pay_Below_Scale','Column'
GO
sp_rename 'dbo.Cl_Project.allow_walking_meals','Is_Allow_Walking_Meals','Column'
GO
sp_rename 'dbo.Cl_Project.is_cfwt_exempt','Is_Cfwt_Exempt','Column'
GO
sp_rename 'dbo.Cl_Project.default_on_prod','Is_Default_On_Prod','Column'
GO
sp_rename 'dbo.Cl_Project.is_default_sui_on_res','Is_Default_Sui_On_Res','Column'
GO
sp_rename 'dbo.Cl_Project.is_default_wc_on_res','Is_Default_Wc_On_Res','Column'
GO
sp_rename 'dbo.Cl_Project.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Cl_Project.is_email_reports_to_client','Is_Email_Reports_To_Client','Column'
GO
sp_rename 'dbo.Cl_Project.force_zero_scale','Is_Force_Zero_Scale','Column'
GO
sp_rename 'dbo.Cl_Project.ignore_premium_OT','Is_Ignore_Premium_Ot','Column'
GO
sp_rename 'dbo.Cl_Project.is_internal_use','Is_Internal_Use','Column'
GO
sp_rename 'dbo.Cl_Project.is_no_billing_cutoffs','Is_No_Billing_Cutoffs','Column'
GO
sp_rename 'dbo.Cl_Project.option_to_waive_MP','Is_Option_To_Waive_Mp','Column'
GO
sp_rename 'dbo.Cl_Project.is_session','Is_Other_Pay','Column'
GO
sp_rename 'dbo.Cl_Project.is_send_check_to_client','Is_Send_Check_To_Client','Column'
GO
sp_rename 'dbo.Cl_Project.is_sick_time_accrual','Is_Sick_Time_Accrual','Column'
GO
sp_rename 'dbo.Cl_Project.travel_at_OT_prem_rate','Is_Travel_At_Ot_Prem_Rate','Column'
GO
sp_rename 'dbo.Cl_Project.use_costcode_mapping','Is_Use_Costcode_Mapping','Column'
GO
sp_rename 'dbo.Cl_Project.use_french_hours','Is_Use_French_Hours','Column'
GO
sp_rename 'dbo.Cl_Project.waive_MP','Is_Waive_Mp','Column'
GO
sp_rename 'dbo.Cl_Project.job_number','Job_Number','Column'
GO
sp_rename 'dbo.Cl_Project.principal_photo_start_date','Principal_Photo_Start_Date','Column'
GO
sp_rename 'dbo.Cl_Project.Proj_Name','Proj_Name','Column'
GO
sp_rename 'dbo.Cl_Project.Project_Category_Id','Project_Category_Id','Column'
GO
sp_rename 'dbo.Cl_Project.idProject','Project_Id','Column'
GO
sp_rename 'dbo.Cl_Project.Project_Special_Rule_Id','Project_Special_Rule_Id','Column'
GO
sp_rename 'dbo.Cl_Project.idReport_group','Report_Group_Id','Column'
GO
sp_rename 'dbo.Cl_Project.signatory_number','Signatory_Number','Column'
GO
sp_rename 'dbo.Cl_Project.start_of_producers_week','Start_Of_Producers_Week','Column'
GO
sp_rename 'dbo.Cl_Project.idTracking_key_set','Tracking_Key_Set_Id','Column'
GO
sp_rename 'dbo.Cl_Project.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Cl_Project.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Cl_Project.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Cl_Project.idwc_group','Wc_Group_Id','Column'
GO
sp_rename 'dbo.Cl_Project.wcomp_type_code','Wcomp_Type_Code','Column'
GO
sp_rename 'dbo.Cl_Project_Batch_Fee.amount','Amount','Column'
GO
sp_rename 'dbo.Cl_Project_Batch_Fee.cap_person_day_invoice_amt','Cap_Person_Day_Invoice_Amt','Column'
GO
sp_rename 'dbo.Cl_Project_Batch_Fee.cap_person_invoice_amt','Cap_Person_Invoice_Amt','Column'
GO
sp_rename 'dbo.Cl_Project_Batch_Fee.cap_person_period_invoice_amt','Cap_Person_Period_Invoice_Amt','Column'
GO
sp_rename 'dbo.Cl_Project_Batch_Fee.cap_total_invoice_amt','Cap_Total_Invoice_Amt','Column'
GO
sp_rename 'dbo.Cl_Project_Batch_Fee.idContract','Contract_Id','Column'
GO
sp_rename 'dbo.Cl_Project_Batch_Fee.create_datetime','Created_On','Column'
GO
sp_rename 'dbo.Cl_Project_Batch_Fee.idFee_type','Fee_Type_Id','Column'
GO
sp_rename 'dbo.Cl_Project_Batch_Fee.is_default','Is_Default','Column'
GO
sp_rename 'dbo.Cl_Project_Batch_Fee.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Cl_Project_Batch_Fee.is_flat_fee_for_batch','Is_Flat_Fee_For_Batch','Column'
GO
sp_rename 'dbo.Cl_Project_Batch_Fee.min_invoice_amt','Min_Invoice_Amt','Column'
GO
sp_rename 'dbo.Cl_Project_Batch_Fee.min_person_day_invoice_amt','Min_Person_Day_Invoice_Amt','Column'
GO
sp_rename 'dbo.Cl_Project_Batch_Fee.min_person_invoice_amt','Min_Person_Invoice_Amt','Column'
GO
sp_rename 'dbo.Cl_Project_Batch_Fee.min_person_period_invoice_amt','Min_Person_Period_Invoice_Amt','Column'
GO
sp_rename 'dbo.Cl_Project_Batch_Fee.idproject_batch_fee','Project_Batch_Fee_Id','Column'
GO
sp_rename 'dbo.Cl_Project_Batch_Fee.idProject','Project_Id','Column'
GO
sp_rename 'dbo.Cl_Project_Batch_Fee.rate','Rate','Column'
GO
sp_rename 'dbo.Cl_Project_Batch_Fee.tk1_val','Tk1_Val','Column'
GO
sp_rename 'dbo.Cl_Project_Batch_Fee.tk10_val','Tk10_Val','Column'
GO
sp_rename 'dbo.Cl_Project_Batch_Fee.tk2_val','Tk2_Val','Column'
GO
sp_rename 'dbo.Cl_Project_Batch_Fee.tk3_val','Tk3_Val','Column'
GO
sp_rename 'dbo.Cl_Project_Batch_Fee.tk4_val','Tk4_Val','Column'
GO
sp_rename 'dbo.Cl_Project_Batch_Fee.tk5_val','Tk5_Val','Column'
GO
sp_rename 'dbo.Cl_Project_Batch_Fee.tk6_val','Tk6_Val','Column'
GO
sp_rename 'dbo.Cl_Project_Batch_Fee.tk7_val','Tk7_Val','Column'
GO
sp_rename 'dbo.Cl_Project_Batch_Fee.tk8_val','Tk8_Val','Column'
GO
sp_rename 'dbo.Cl_Project_Batch_Fee.tk9_val','Tk9_Val','Column'
GO
sp_rename 'dbo.Cl_Project_Batch_Fee.idUnionLocal','Union_Local_Id','Column'
GO
sp_rename 'dbo.Cl_Project_Batch_Fee.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Cl_Project_Batch_Fee.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Cl_Project_Batch_Fee.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Cl_Project_Benefit_Grp.idbenefit_group','Benefit_Group_Id','Column'
GO
sp_rename 'dbo.Cl_Project_Benefit_Grp.benefit_grp_id','Benefit_Grp_Id','Column'
GO
sp_rename 'dbo.Cl_Project_Benefit_Grp.Benefit_Project_Id','Benefit_Project_Id','Column'
GO
sp_rename 'dbo.Cl_Project_Benefit_Grp.Benefit_Sub_Project_Id','Benefit_Sub_Project_Id','Column'
GO
sp_rename 'dbo.Cl_Project_Benefit_Grp.create_datetime','Created_On','Column'
GO
sp_rename 'dbo.Cl_Project_Benefit_Grp.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Cl_Project_Benefit_Grp.other_rate','Other_Rate','Column'
GO
sp_rename 'dbo.Cl_Project_Benefit_Grp.picture_length','Picture_Length','Column'
GO
sp_rename 'dbo.Cl_Project_Benefit_Grp.idproject_benefit_grp','Project_Benefit_Grp_Id','Column'
GO
sp_rename 'dbo.Cl_Project_Benefit_Grp.idProject','Project_Id','Column'
GO
sp_rename 'dbo.Cl_Project_Benefit_Grp.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Cl_Project_Benefit_Grp.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Cl_Project_Benefit_Grp.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Cl_Project_Category.Is_Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Cl_Project_Category.Project_Category','Project_Category','Column'
GO
sp_rename 'dbo.Cl_Project_Category.Project_Category_Description','Project_Category_Description','Column'
GO
sp_rename 'dbo.Cl_Project_Category.Project_Category_Id','Project_Category_Id','Column'
GO
sp_rename 'dbo.Cl_Project_Category.Update_Count','Update_Count','Column'
GO
sp_rename 'dbo.Cl_Project_Category.Updated_By','Updated_By','Column'
GO
sp_rename 'dbo.Cl_Project_Category.Updated_On','Updated_On','Column'
GO
sp_rename 'dbo.Cl_Project_Category.Value_Number','Value_Number','Column'
GO
sp_rename 'dbo.Cl_Project_Contract.idContract','Contract_Id','Column'
GO
sp_rename 'dbo.Cl_Project_Contract.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Cl_Project_Contract.idproject_contract','Project_Contract_Id','Column'
GO
sp_rename 'dbo.Cl_Project_Contract.idproject','Project_Id','Column'
GO
sp_rename 'dbo.Cl_Project_Contract.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Cl_Project_Contract.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Cl_Project_Contract.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Cl_Project_Location.address_1','Addr_Line_1','Column'
GO
sp_rename 'dbo.Cl_Project_Location.city','City','Column'
GO
sp_rename 'dbo.Cl_Project_Location.country','Country','Column'
GO
sp_rename 'dbo.Cl_Project_Location.geocode','Geocode','Column'
GO
sp_rename 'dbo.Cl_Project_Location.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Cl_Project_Location.idLocation','Location_Id','Column'
GO
sp_rename 'dbo.Cl_Project_Location.municipality_code','Municipality_Code','Column'
GO
sp_rename 'dbo.Cl_Project_Location.idProject','Project_Id','Column'
GO
sp_rename 'dbo.Cl_Project_Location.idProject_location','Project_Location_Id','Column'
GO
sp_rename 'dbo.Cl_Project_Location.school_district_code','School_District_Code','Column'
GO
sp_rename 'dbo.Cl_Project_Location.state','State','Column'
GO
sp_rename 'dbo.Cl_Project_Location.transit_district_code','Transit_District_Code','Column'
GO
sp_rename 'dbo.Cl_Project_Location.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Cl_Project_Location.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Cl_Project_Location.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Cl_Project_Location.zip','Zip','Column'
GO
sp_rename 'dbo.Cl_Project_Payfreq_Override.deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Cl_Project_Payfreq_Override.pay_freq','Pay_Freq','Column'
GO
sp_rename 'dbo.Cl_Project_Payfreq_Override.idproject','Project_Id','Column'
GO
sp_rename 'dbo.Cl_Project_Show.id','Cl_Project_Show_Id','Column'
GO
sp_rename 'dbo.Cl_Project_Show.project_id','Project_Id','Column'
GO
sp_rename 'dbo.Cl_Project_Show.project_show_id','Project_Show_Id','Column'
GO
sp_rename 'dbo.Cl_Project_Special_Rule.Is_Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Cl_Project_Special_Rule.Project_Special_Rule','Project_Special_Rule','Column'
GO
sp_rename 'dbo.Cl_Project_Special_Rule.Project_Special_Rule_Description','Project_Special_Rule_Description','Column'
GO
sp_rename 'dbo.Cl_Project_Special_Rule.Project_Special_Rule_Id','Project_Special_Rule_Id','Column'
GO
sp_rename 'dbo.Cl_Project_Special_Rule.Update_Count','Update_Count','Column'
GO
sp_rename 'dbo.Cl_Project_Special_Rule.Updated_By','Updated_By','Column'
GO
sp_rename 'dbo.Cl_Project_Special_Rule.Updated_On','Updated_On','Column'
GO
sp_rename 'dbo.Cl_Project_Special_Rule.Value_Number','Value_Number','Column'
GO
sp_rename 'dbo.Em_Employee.am_employee_num','Am_Employee_Num','Column'
GO
sp_rename 'dbo.Em_Employee.idClient','Client_Id','Column'
GO
sp_rename 'dbo.Em_Employee.email','Email','Column'
GO
sp_rename 'dbo.Em_Employee.idEmployee','Employee_Id','Column'
GO
sp_rename 'dbo.Em_Employee.ideor_employee','Eor_Employee_Id','Column'
GO
sp_rename 'dbo.Em_Employee.First_Name','First_Name','Column'
GO
sp_rename 'dbo.Em_Employee.is_Corp_ind','Is_Corp_Ind','Column'
GO
sp_rename 'dbo.Em_Employee.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Em_Employee.Last_Name','Last_Name','Column'
GO
sp_rename 'dbo.Em_Employee.SSN','Ssn','Column'
GO
sp_rename 'dbo.Em_Employee.SUTA_state','Suta_State','Column'
GO
sp_rename 'dbo.Em_Employee.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Em_Employee.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Em_Employee.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Em_Employee.wcomp_type_code','Wcomp_Type_Code','Column'
GO
sp_rename 'dbo.Em_Occupation.distant_guarantee_days','Distant_Guarantee_Days','Column'
GO
sp_rename 'dbo.Em_Occupation.distant_guarantee_hours','Distant_Guarantee_Hours','Column'
GO
sp_rename 'dbo.Em_Occupation.distant_hourly_OT_rate','Distant_Hourly_Ot_Rate','Column'
GO
sp_rename 'dbo.Em_Occupation.distant_hourly_pay_rate','Distant_Hourly_Pay_Rate','Column'
GO
sp_rename 'dbo.Em_Occupation.distant_ot_premium_based_on','Distant_Ot_Premium_Based_On','Column'
GO
sp_rename 'dbo.Em_Occupation.distant_pay_rate','Distant_Pay_Rate','Column'
GO
sp_rename 'dbo.Em_Occupation.distant_prod_fee','Distant_Prod_Fee','Column'
GO
sp_rename 'dbo.Em_Occupation.distant_prod_fee_cap','Distant_Prod_Fee_Cap','Column'
GO
sp_rename 'dbo.Em_Occupation.distant_TK1_default','Distant_Tk1_Default','Column'
GO
sp_rename 'dbo.Em_Occupation.distant_TK10_default','Distant_Tk10_Default','Column'
GO
sp_rename 'dbo.Em_Occupation.distant_TK2_default','Distant_Tk2_Default','Column'
GO
sp_rename 'dbo.Em_Occupation.distant_TK3_default','Distant_Tk3_Default','Column'
GO
sp_rename 'dbo.Em_Occupation.distant_TK4_default','Distant_Tk4_Default','Column'
GO
sp_rename 'dbo.Em_Occupation.distant_TK5_default','Distant_Tk5_Default','Column'
GO
sp_rename 'dbo.Em_Occupation.distant_TK6_default','Distant_Tk6_Default','Column'
GO
sp_rename 'dbo.Em_Occupation.distant_TK7_default','Distant_Tk7_Default','Column'
GO
sp_rename 'dbo.Em_Occupation.distant_TK8_default','Distant_Tk8_Default','Column'
GO
sp_rename 'dbo.Em_Occupation.distant_TK9_default','Distant_Tk9_Default','Column'
GO
sp_rename 'dbo.Em_Occupation.effective_date','Effective_Date','Column'
GO
sp_rename 'dbo.Em_Occupation.guarantee_days','Guarantee_Days','Column'
GO
sp_rename 'dbo.Em_Occupation.guarantee_hours','Guarantee_Hours','Column'
GO
sp_rename 'dbo.Em_Occupation.hourly_OT_rate','Hourly_Ot_Rate','Column'
GO
sp_rename 'dbo.Em_Occupation.hourly_pay_rate','Hourly_Pay_Rate','Column'
GO
sp_rename 'dbo.Em_Occupation.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Em_Occupation.pay_premium_ot','Is_Pay_Premium_Ot','Column'
GO
sp_rename 'dbo.Em_Occupation.min_call_hrs','Min_Call_Hrs','Column'
GO
sp_rename 'dbo.Em_Occupation.idOccupation','Occupation_Id','Column'
GO
sp_rename 'dbo.Em_Occupation.ot_premium_based_on','Ot_Premium_Based_On','Column'
GO
sp_rename 'dbo.Em_Occupation.pay_rate','Pay_Rate','Column'
GO
sp_rename 'dbo.Em_Occupation.prod_fee','Prod_Fee','Column'
GO
sp_rename 'dbo.Em_Occupation.prod_fee_cap','Prod_Fee_Cap','Column'
GO
sp_rename 'dbo.Em_Occupation.prod_fee_units','Prod_Fee_Units','Column'
GO
sp_rename 'dbo.Em_Occupation.idProject_employee','Project_Employee_Id','Column'
GO
sp_rename 'dbo.Em_Occupation.rate_units','Rate_Units','Column'
GO
sp_rename 'dbo.Em_Occupation.idScheduleOccupation','Schedule_Occupation_Id','Column'
GO
sp_rename 'dbo.Em_Occupation.TK1_default','Tk1_Default','Column'
GO
sp_rename 'dbo.Em_Occupation.TK10_default','Tk10_Default','Column'
GO
sp_rename 'dbo.Em_Occupation.TK2_default','Tk2_Default','Column'
GO
sp_rename 'dbo.Em_Occupation.TK3_default','Tk3_Default','Column'
GO
sp_rename 'dbo.Em_Occupation.TK4_default','Tk4_Default','Column'
GO
sp_rename 'dbo.Em_Occupation.TK5_default','Tk5_Default','Column'
GO
sp_rename 'dbo.Em_Occupation.TK6_default','Tk6_Default','Column'
GO
sp_rename 'dbo.Em_Occupation.TK7_default','Tk7_Default','Column'
GO
sp_rename 'dbo.Em_Occupation.TK8_default','Tk8_Default','Column'
GO
sp_rename 'dbo.Em_Occupation.TK9_default','Tk9_Default','Column'
GO
sp_rename 'dbo.Em_Occupation.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Em_Occupation.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Em_Occupation.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Em_Project_Employee.accrual_paid_unworked_hol','Accrual_Paid_Unworked_Hol','Column'
GO
sp_rename 'dbo.Em_Project_Employee.card_number','Card_Number','Column'
GO
sp_rename 'dbo.Em_Project_Employee.idContract','Contract_Id','Column'
GO
sp_rename 'dbo.Em_Project_Employee.Department_Id','Department_Id','Column'
GO
sp_rename 'dbo.Em_Project_Employee.idEmployee','Employee_Id','Column'
GO
sp_rename 'dbo.Em_Project_Employee.idUnion_jurisdiction','Hire_Location_Id','Column'
GO
sp_rename 'dbo.Em_Project_Employee.is_active','Is_Active','Column'
GO
sp_rename 'dbo.Em_Project_Employee.allow_pay_below_scale','Is_Allow_Pay_Below_Scale','Column'
GO
sp_rename 'dbo.Em_Project_Employee.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Em_Project_Employee.on_producer_week','Is_On_Producer_Week','Column'
GO
sp_rename 'dbo.Em_Project_Employee.overtime_exempt','Is_Overtime_Exempt','Column'
GO
sp_rename 'dbo.Em_Project_Employee.is_pay_expense_sep_check','Is_Pay_Expense_Sep_Check','Column'
GO
sp_rename 'dbo.Em_Project_Employee.restrict_to_8_per_day','Is_Restrict_To_8_Per_Day','Column'
GO
sp_rename 'dbo.Em_Project_Employee.idProject_employee','Project_Employee_Id','Column'
GO
sp_rename 'dbo.Em_Project_Employee.idProject','Project_Id','Column'
GO
sp_rename 'dbo.Em_Project_Employee.idSchedule','Schedule_Id','Column'
GO
sp_rename 'dbo.Em_Project_Employee.idUnionContract','Union_Contract_Id','Column'
GO
sp_rename 'dbo.Em_Project_Employee.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Em_Project_Employee.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Em_Project_Employee.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Em_Project_Employee.wcomp_type_code','Wcomp_Type_Code','Column'
GO
sp_rename 'dbo.Em_Project_Employee_Expense.idExpense_Definition','Expense_Definition_Id','Column'
GO
sp_rename 'dbo.Em_Project_Employee_Expense.Expense_quantity','Expense_Quantity','Column'
GO
sp_rename 'dbo.Em_Project_Employee_Expense.expense_rate','Expense_Rate','Column'
GO
sp_rename 'dbo.Em_Project_Employee_Expense.Expense_Taxable','Expense_Taxable','Column'
GO
sp_rename 'dbo.Em_Project_Employee_Expense.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Em_Project_Employee_Expense.idProject_employee_expense','Project_Employee_Expense_Id','Column'
GO
sp_rename 'dbo.Em_Project_Employee_Expense.idProject_employee','Project_Employee_Id','Column'
GO
sp_rename 'dbo.Em_Project_Employee_Expense.tk1_val','Tk1_Val','Column'
GO
sp_rename 'dbo.Em_Project_Employee_Expense.tk10_val','Tk10_Val','Column'
GO
sp_rename 'dbo.Em_Project_Employee_Expense.tk2_val','Tk2_Val','Column'
GO
sp_rename 'dbo.Em_Project_Employee_Expense.tk3_val','Tk3_Val','Column'
GO
sp_rename 'dbo.Em_Project_Employee_Expense.tk4_val','Tk4_Val','Column'
GO
sp_rename 'dbo.Em_Project_Employee_Expense.tk5_val','Tk5_Val','Column'
GO
sp_rename 'dbo.Em_Project_Employee_Expense.tk6_val','Tk6_Val','Column'
GO
sp_rename 'dbo.Em_Project_Employee_Expense.tk7_val','Tk7_Val','Column'
GO
sp_rename 'dbo.Em_Project_Employee_Expense.tk8_val','Tk8_Val','Column'
GO
sp_rename 'dbo.Em_Project_Employee_Expense.tk9_val','Tk9_Val','Column'
GO
sp_rename 'dbo.Em_Project_Employee_Expense.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Em_Project_Employee_Expense.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Em_Project_Employee_Expense.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee.agent_commission','Agent_Commission','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee.idagent','Agent_Id','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee.check_memo','Check_Memo','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee.create_datetime','Created_On','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee.idemployee_type','Employee_Type_Id','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee.ideor_employee','Eor_Employee_Id','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee.Eor_Employee_Master_Id','Eor_Employee_Master_Id','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee.hire_date','Eor_Hire_Date','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee.ideor','Eor_Id','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee.ideor_loan_out_corp','Eor_Loan_Out_Corp_Id','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee.is_direct_deposit','Is_Direct_Deposit','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee.is_expense_on_sep_check','Is_Expense_On_Sep_Check','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee.is_pay_to_agent','Is_Pay_To_Agent','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee.pay_frequency','Pay_Frequency','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee.status','Status','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee.term_date','Term_Date','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee.warning_message','Warning_Message','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Address.address_geocode','Addr_Geocode','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Address.address_1','Addr_Line_1','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Address.address_2','Addr_Line_2','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Address.address_type','Addr_Type','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Address.city','City','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Address.country','Country','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Address.create_datetime','Created_On','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Address.effective_date','Effective_Date','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Address.ideor_employee_address','Eor_Employee_Address_Id','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Address.ideor_employee','Eor_Employee_Id','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Address.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Address.Is_Latest','Is_Latest','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Address.is_mailing_active','Is_Mailing_Active','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Address.municipality_code','Municipality_Code','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Address.phone','Phone','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Address.school_district_code','School_District_Code','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Address.state','State','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Address.transit_district_code','Transit_District_Code','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Address.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Address.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Address.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Address.zip','Zip','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Client_Rehire.hire_date','Client_Hire_Date','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Client_Rehire.client_id','Client_Id','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Client_Rehire.eor_employee_client_rehire_id','Eor_Employee_Client_Rehire_Id','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Client_Rehire.eor_employee_id','Eor_Employee_Id','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Client_Rehire.deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Client_Rehire.rehire_date','Rehire_Date','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Client_Rehire.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Client_Rehire.update_time','Updated_On','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Deduction.bank_route','Bank_Route','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Deduction.calc_by','Calc_By','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Deduction.calc_on','Calc_On','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Deduction.calc_rate','Calc_Rate','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Deduction.cap_check_amt','Cap_Check_Amt','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Deduction.cap_lifetime_amt','Cap_Lifetime_Amt','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Deduction.cap_month_amt','Cap_Month_Amt','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Deduction.cap_work_period_amt','Cap_Work_Period_Amt','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Deduction.cap_ytd_amt','Cap_Ytd_Amt','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Deduction.cap_ytd_catchup_amt','Cap_Ytd_Catchup_Amt','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Deduction.idClient','Client_Id','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Deduction.create_datetime','Created_On','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Deduction.idDeduction_type','Deduction_Type_Id','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Deduction.description','Description','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Deduction.effective_date','Effective_Date','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Deduction.emp_match_amt','Emp_Match_Amt','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Deduction.emp_match_pct','Emp_Match_Pct','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Deduction.ideor_employee_deduction','Eor_Employee_Deduction_Id','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Deduction.ideor_employee','Eor_Employee_Id','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Deduction.inactive_reason','Inactive_Reason','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Deduction.idInvoice_group','Invoice_Group_Id','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Deduction.is_active','Is_Active','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Deduction.is_billable_deduction','Is_Billable_Deduction','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Deduction.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Deduction.zero_net','Is_Zero_Net','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Deduction.net_check_min','Net_Check_Min','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Deduction.pay_cycle','Pay_Cycle','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Deduction.idpr_vendor','Pr_Vendor_Id','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Deduction.priority','Priority','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Deduction.tk1_val','Tk1_Val','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Deduction.tk10_val','Tk10_Val','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Deduction.tk2_val','Tk2_Val','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Deduction.tk3_val','Tk3_Val','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Deduction.tk4_val','Tk4_Val','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Deduction.tk5_val','Tk5_Val','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Deduction.tk6_val','Tk6_Val','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Deduction.tk7_val','Tk7_Val','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Deduction.tk8_val','Tk8_Val','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Deduction.tk9_val','Tk9_Val','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Deduction.idUnionContract','Union_Contract_Id','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Deduction.idUnionLocal','Union_Local_Id','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Deduction.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Deduction.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Deduction.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Garnishment.account_number','Account_Number','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Garnishment.addl_standard_deduction','Addl_Standard_Deduction','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Garnishment.amt_due','Amt_Due','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Garnishment.case_identifier','Case_Identifier','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Garnishment.ccpa_max','Ccpa_Max','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Garnishment.create_datetime','Created_On','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Garnishment.credit_amt','Credit_Amt','Column'
GO
--sp_rename 'dbo.Eo_Eor_Employee_Garnishment.credit_garnishment_type','Credit_Garnishment_Type','Column'
--GO
sp_rename 'dbo.Eo_Eor_Employee_Garnishment.id_doc','Doc_Id','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Garnishment.effective_date','Effective_Date','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Garnishment.ideor_employee_garnishment','Eor_Employee_Garnishment_Id','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Garnishment.ideor_employee','Eor_Employee_Id','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Garnishment.exclude_S125','Exclude_S125','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Garnishment.exempt_pct','Exempt_Pct','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Garnishment.expiry_date','Expiry_Date','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Garnishment.filing_status','Filing_Status','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Garnishment.final_amt','Final_Amt','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Garnishment.Garnishment_Type_Id','Garnishment_Type_Id','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Garnishment.identifier','Identifier','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Garnishment.inactive_reason','Inactive_Reason','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Garnishment.initial_amt','Initial_Amt','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Garnishment.is_active','Is_Active','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Garnishment.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Garnishment.exclude_401K','Is_Exclude_401K','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Garnishment.min_wage_x30','Is_Min_Wage_X30','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Garnishment.lump_sum_pmt','Lump_Sum_Pmt','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Garnishment.max_order_pct','Max_Order_Pct','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Garnishment.max_period_pct','Max_Period_Pct','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Garnishment.min_wage_multiplier','Min_Wage_Multiplier','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Garnishment.multiple_orders','Multiple_Orders','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Garnishment.order_identifier','Order_Identifier','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Garnishment.pay_cycle','Pay_Cycle','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Garnishment.pay_period_amt','Pay_Period_Amt','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Garnishment.pay_period_exempt_amt','Pay_Period_Exempt_Amt','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Garnishment.idpr_vendor','Pr_Vendor_Id','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Garnishment.priority','Priority','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Garnishment.received_668D','Received_668D','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Garnishment.starting_balance','Starting_Balance','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Garnishment.state','State','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Garnishment.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Garnishment.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Garnishment.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Garnishment_Credit.amount','Amount','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Garnishment_Credit.create_datetime','Created_On','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Garnishment_Credit.ideor_employee_garnishment_credit','Eor_Employee_Garnishment_Credit_Id','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Garnishment_Credit.ideor_employee_garnishment','Eor_Employee_Garnishment_Id','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Garnishment_Credit.idInvoice_group','Invoice_Group_Id','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Garnishment_Credit.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Garnishment_Credit.idtimecard_deduction','Timecard_Deduction_Id','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Garnishment_Credit.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Garnishment_Credit.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Garnishment_Credit.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_I9.a_document','A_Document','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_I9.a_document_num','A_Document_Num','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_I9.a_expiry_date','A_Expiry_Date','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_I9.a_issuing_authority','A_Issuing_Authority','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_I9.b_document','B_Document','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_I9.b_document_num','B_Document_Num','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_I9.b_expiry_date','B_Expiry_Date','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_I9.b_issuing_authority','B_Issuing_Authority','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_I9.c_document','C_Document','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_I9.c_document_num','C_Document_Num','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_I9.c_expiry_date','C_Expiry_Date','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_I9.c_issuing_authority','C_Issuing_Authority','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_I9.create_datetime','Created_On','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_I9.ideor_employee_i9','Eor_Employee_I9_Id','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_I9.ideor_employee','Eor_Employee_Id','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_I9.deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_I9.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_I9.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_I9.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Master.Birth_Date','Birth_Date','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Master.Citizen_Status','Citizen_Status','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Master.Created_On','Created_On','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Master.Email','Email','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Master.Eor_Employee_Master_Id','Eor_Employee_Master_Id','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Master.Ethnicity','Ethnicity','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Master.First_Name','First_Name','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Master.Gender','Gender','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Master.Home_Department','Home_Department','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Master.Home_Division','Home_Division','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Master.Home_Venue','Home_Venue','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Master.Is_Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Master.Is_Ssn_Verified','Is_Ssn_Verified','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Master.Last_Name','Last_Name','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Master.Middle_Initial','Middle_Initial','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee.Nra_Expiry_Date','Nra_Expiry_Date','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Master.Phone1','Phone1','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Master.Phone2','Phone2','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Master.SSN','SSN','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Master.Update_Count','Update_Count','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Master.Updated_By','Updated_By','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Master.Updated_On','Updated_On','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Minor_Trust_Fund.account_number','Account_Number','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Minor_Trust_Fund.create_datetime','Created_On','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Minor_Trust_Fund.effective_date','Effective_Date','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Minor_Trust_Fund.ideor_employee','Eor_Employee_Id','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Minor_Trust_Fund.ideor_employee_minor_trust_fund','Eor_Employee_Minor_Trust_Fund_Id','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Minor_Trust_Fund.expiry_date','Expiry_Date','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Minor_Trust_Fund.is_active','Is_Active','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Minor_Trust_Fund.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Minor_Trust_Fund.minimum_contract','Minimum_Contract','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Minor_Trust_Fund.idpr_vendor','Pr_Vendor_Id','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Minor_Trust_Fund.idpr_vendor2','Pr_Vendor2_Id','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Minor_Trust_Fund.state','State','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Minor_Trust_Fund.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Minor_Trust_Fund.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Minor_Trust_Fund.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Minor_Trust_Fund.withhold_percent','Withhold_Percent','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Minor_Trust_Fund_Credit.amount','Amount','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Minor_Trust_Fund_Credit.create_datetime','Created_On','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Minor_Trust_Fund_Credit.ideor_employee_minor_trust_fund_credit','Eor_Employee_Minor_Trust_Fund_Credit_Id','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Minor_Trust_Fund_Credit.ideor_employee_minor_trust_fund','Eor_Employee_Minor_Trust_Fund_Id','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Minor_Trust_Fund_Credit.idInvoice_group','Invoice_Group_Id','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Minor_Trust_Fund_Credit.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Minor_Trust_Fund_Credit.idtimecard_deduction','Timecard_Deduction_Id','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Minor_Trust_Fund_Credit.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Minor_Trust_Fund_Credit.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Minor_Trust_Fund_Credit.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Payment.acct_type','Acct_Type','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Payment.bank_acct','Bank_Acct','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Payment.bank_name','Bank_Name','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Payment.bank_route','Bank_Route','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Payment.create_datetime','Created_On','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Payment.ideor_employee','Eor_Employee_Id','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Payment.ideor_employee_payment','Eor_Employee_Payment_Id','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Payment.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Payment.is_paperless_check_stub','Is_Paperless_Check_Stub','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Payment.limit_amount','Limit_Amount','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Payment.prenote_status','Prenote_Status','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Payment.prenote_status_date','Prenote_Status_Date','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Payment.sequence','Sequence','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Payment.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Payment.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Payment.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_W4_Fed.additional_wh','Additional_Wh','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_W4_Fed.create_datetime','Created_On','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_W4_Fed.effective_date','Effective_Date','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_W4_Fed.ideor_employee','Eor_Employee_Id','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_W4_Fed.ideor_employee_w4_fed','Eor_Employee_W4_Fed_Id','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_W4_Fed.exempt_expiry','Exempt_Expiry','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_W4_Fed.filing_status','Filing_Status','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_W4_Fed.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_W4_Fed.is_fwt_exempt','Is_Fwt_Exempt','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_W4_Fed.is_irs_status_lock','Is_Irs_Status_Lock','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_W4_Fed.is_specify_sui_state','Is_Specify_Sui_State','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_W4_Fed.is_sui_res_state','Is_Sui_Res_State','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_W4_Fed.num_allowances','Num_Allowances','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_W4_Fed.res_state','Res_State','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_W4_Fed.sui_state','Sui_State','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_W4_Fed.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_W4_Fed.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_W4_Fed.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_W4_State.create_datetime','Created_On','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_W4_State.effective_date','Effective_Date','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_W4_State.ideor_employee','Eor_Employee_Id','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_W4_State.ideor_employee_w4_state','Eor_Employee_W4_State_Id','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_W4_State.internalParmName','Internal_Param_Name','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_W4_State.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_W4_State.state','State','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_W4_State.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_W4_State.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_W4_State.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_W4_State.value','Value','Column'
GO
sp_rename 'dbo.Eo_Eor_Loan_Out_Corp.address_1','Addr_Line_1','Column'
GO
sp_rename 'dbo.Eo_Eor_Loan_Out_Corp.address_2','Addr_Line_2','Column'
GO
sp_rename 'dbo.Eo_Eor_Loan_Out_Corp.city','City','Column'
GO
sp_rename 'dbo.Eo_Eor_Loan_Out_Corp.corp_name','Corp_Name','Column'
GO
sp_rename 'dbo.Eo_Eor_Loan_Out_Corp.country','Country','Column'
GO
sp_rename 'dbo.Eo_Eor_Loan_Out_Corp.ideor','Eor_Id','Column'
GO
sp_rename 'dbo.Eo_Eor_Loan_Out_Corp.ideor_loan_out_corp','Eor_Loan_Out_Corp_Id','Column'
GO
sp_rename 'dbo.Eo_Eor_Loan_Out_Corp.fed_id','Fed_Id','Column'
GO
sp_rename 'dbo.Eo_Eor_Loan_Out_Corp.is_active','Is_Active','Column'
GO
sp_rename 'dbo.Eo_Eor_Loan_Out_Corp.deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Eo_Eor_Loan_Out_Corp.state','State','Column'
GO
sp_rename 'dbo.Eo_Eor_Loan_Out_Corp.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Eo_Eor_Loan_Out_Corp.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Eo_Eor_Loan_Out_Corp.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Eo_Eor_Loan_Out_Corp.zip','Zip','Column'
GO
sp_rename 'dbo.Eo_Eor_Loan_Out_Corp_State.ideor_loan_out_corp','Eor_Loan_Out_Corp_Id','Column'
GO
sp_rename 'dbo.Eo_Eor_Loan_Out_Corp_State.ideor_loan_out_corp_state','Eor_Loan_Out_Corp_State_Id','Column'
GO
sp_rename 'dbo.Eo_Eor_Loan_Out_Corp_State.deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Eo_Eor_Loan_Out_Corp_State.state','State','Column'
GO
sp_rename 'dbo.Eo_Eor_Loan_Out_Corp_State.state_registration_id','State_Registration_Id','Column'
GO
sp_rename 'dbo.Eo_Eor_Loan_Out_Corp_State.status','Status','Column'
GO
sp_rename 'dbo.Eo_Eor_Loan_Out_Corp_State.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Eo_Eor_Loan_Out_Corp_State.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Eo_Eor_Loan_Out_Corp_State.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Fr_Fringe_Line.idfr_fringe_line','Fr_Fringe_Line_Id','Column'
GO
sp_rename 'dbo.Fr_Fringe_Line.idfr_fringe_rule','Fr_Fringe_Rule_Id','Column'
GO
sp_rename 'dbo.Fr_Fringe_Line.idfr_fringe_type','Fr_Fringe_Type_Id','Column'
GO
sp_rename 'dbo.Fr_Fringe_Line.bill_to_client','Is_Bill_To_Client','Column'
GO
sp_rename 'dbo.Fr_Fringe_Line.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Fr_Fringe_Line.incl_gross','Is_Incl_Gross','Column'
GO
sp_rename 'dbo.Fr_Fringe_Line.incl_holiday','Is_Incl_Holiday','Column'
GO
sp_rename 'dbo.Fr_Fringe_Line.incl_idle_day','Is_Incl_Idle_Day','Column'
GO
sp_rename 'dbo.Fr_Fringe_Line.incl_travel_day','Is_Incl_Travel_Day','Column'
GO
sp_rename 'dbo.Fr_Fringe_Line.incl_vacation','Is_Incl_Vacation','Column'
GO
sp_rename 'dbo.Fr_Fringe_Line.include_expenses','Is_Include_Expenses','Column'
GO
sp_rename 'dbo.Fr_Fringe_Line.include_ld','Is_Include_Ld','Column'
GO
sp_rename 'dbo.Fr_Fringe_Line.include_mp','Is_Include_Mp','Column'
GO
sp_rename 'dbo.Fr_Fringe_Line.include_np','Is_Include_Np','Column'
GO
sp_rename 'dbo.Fr_Fringe_Line.include_pf','Is_Include_Pf','Column'
GO
sp_rename 'dbo.Fr_Fringe_Line.include_rv','Is_Include_Rv','Column'
GO
sp_rename 'dbo.Fr_Fringe_Line.pay_to_employee','Is_Pay_To_Employee','Column'
GO
sp_rename 'dbo.Fr_Fringe_Line.send_to_AM','Is_Send_To_Am','Column'
GO
sp_rename 'dbo.Fr_Fringe_Line.overhead_type','Overhead_Type','Column'
GO
sp_rename 'dbo.Fr_Fringe_Line.pay_type_code','Pay_Type_Code','Column'
GO
sp_rename 'dbo.Fr_Fringe_Line.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Fr_Fringe_Line.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Fr_Fringe_Line.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Fr_Fringe_Line_Detail.amount','Amount','Column'
GO
sp_rename 'dbo.Fr_Fringe_Line_Detail.cap_annual','Cap_Annual','Column'
GO
sp_rename 'dbo.Fr_Fringe_Line_Detail.cap_annual_per_client','Cap_Annual_Per_Client','Column'
GO
sp_rename 'dbo.Fr_Fringe_Line_Detail.cap_daily','Cap_Daily','Column'
GO
sp_rename 'dbo.Fr_Fringe_Line_Detail.cap_episode','Cap_Episode','Column'
GO
sp_rename 'dbo.Fr_Fringe_Line_Detail.cap_project','Cap_Project','Column'
GO
sp_rename 'dbo.Fr_Fringe_Line_Detail.effective_date','Effective_Date','Column'
GO
sp_rename 'dbo.Fr_Fringe_Line_Detail.expiry_date','Expiry_Date','Column'
GO
sp_rename 'dbo.Fr_Fringe_Line_Detail.idfr_fringe_line_detail','Fr_Fringe_Line_Detail_Id','Column'
GO
sp_rename 'dbo.Fr_Fringe_Line_Detail.idfr_fringe_line','Fr_Fringe_Line_Id','Column'
GO
sp_rename 'dbo.Fr_Fringe_Line_Detail.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Fr_Fringe_Line_Detail.max_units','Max_Units','Column'
GO
sp_rename 'dbo.Fr_Fringe_Line_Detail.max_units_daily','Max_Units_Daily','Column'
GO
sp_rename 'dbo.Fr_Fringe_Line_Detail.min_units','Min_Units','Column'
GO
sp_rename 'dbo.Fr_Fringe_Line_Detail.multiplier_code','Multiplier_Code','Column'
GO
sp_rename 'dbo.Fr_Fringe_Line_Detail.idpr_vendor','Pr_Vendor_Id','Column'
GO
sp_rename 'dbo.Fr_Fringe_Line_Detail.rounding_code','Rounding_Code','Column'
GO
sp_rename 'dbo.Fr_Fringe_Line_Detail.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Fr_Fringe_Line_Detail.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Fr_Fringe_Line_Detail.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Fr_Fringe_Mapping.idClient','Client_Id','Column'
GO
sp_rename 'dbo.Fr_Fringe_Mapping.day_keys','Day_Keys','Column'
GO
sp_rename 'dbo.Fr_Fringe_Mapping.idfr_fringe_mapping','Fr_Fringe_Mapping_Id','Column'
GO
sp_rename 'dbo.Fr_Fringe_Mapping.idfr_fringe_rule','Fr_Fringe_Rule_Id','Column'
GO
sp_rename 'dbo.Fr_Fringe_Mapping.idfr_fringe_type','Fr_Fringe_Type_Id','Column'
GO
sp_rename 'dbo.Fr_Fringe_Mapping.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Fr_Fringe_Mapping.map_type','Map_Type','Column'
GO
sp_rename 'dbo.Fr_Fringe_Mapping.tk1_from','Tk1_From','Column'
GO
sp_rename 'dbo.Fr_Fringe_Mapping.tk1_to','Tk1_To','Column'
GO
sp_rename 'dbo.Fr_Fringe_Mapping.tk1_val','Tk1_Val','Column'
GO
sp_rename 'dbo.Fr_Fringe_Mapping.tk10_from','Tk10_From','Column'
GO
sp_rename 'dbo.Fr_Fringe_Mapping.tk10_to','Tk10_To','Column'
GO
sp_rename 'dbo.Fr_Fringe_Mapping.tk10_val','Tk10_Val','Column'
GO
sp_rename 'dbo.Fr_Fringe_Mapping.tk2_from','Tk2_From','Column'
GO
sp_rename 'dbo.Fr_Fringe_Mapping.tk2_to','Tk2_To','Column'
GO
sp_rename 'dbo.Fr_Fringe_Mapping.tk2_val','Tk2_Val','Column'
GO
sp_rename 'dbo.Fr_Fringe_Mapping.tk3_from','Tk3_From','Column'
GO
sp_rename 'dbo.Fr_Fringe_Mapping.tk3_to','Tk3_To','Column'
GO
sp_rename 'dbo.Fr_Fringe_Mapping.tk3_val','Tk3_Val','Column'
GO
sp_rename 'dbo.Fr_Fringe_Mapping.tk4_from','Tk4_From','Column'
GO
sp_rename 'dbo.Fr_Fringe_Mapping.tk4_to','Tk4_To','Column'
GO
sp_rename 'dbo.Fr_Fringe_Mapping.tk4_val','Tk4_Val','Column'
GO
sp_rename 'dbo.Fr_Fringe_Mapping.tk5_from','Tk5_From','Column'
GO
sp_rename 'dbo.Fr_Fringe_Mapping.tk5_to','Tk5_To','Column'
GO
sp_rename 'dbo.Fr_Fringe_Mapping.tk5_val','Tk5_Val','Column'
GO
sp_rename 'dbo.Fr_Fringe_Mapping.tk6_from','Tk6_From','Column'
GO
sp_rename 'dbo.Fr_Fringe_Mapping.tk6_to','Tk6_To','Column'
GO
sp_rename 'dbo.Fr_Fringe_Mapping.tk6_val','Tk6_Val','Column'
GO
sp_rename 'dbo.Fr_Fringe_Mapping.tk7_from','Tk7_From','Column'
GO
sp_rename 'dbo.Fr_Fringe_Mapping.tk7_to','Tk7_To','Column'
GO
sp_rename 'dbo.Fr_Fringe_Mapping.tk7_val','Tk7_Val','Column'
GO
sp_rename 'dbo.Fr_Fringe_Mapping.tk8_from','Tk8_From','Column'
GO
sp_rename 'dbo.Fr_Fringe_Mapping.tk8_to','Tk8_To','Column'
GO
sp_rename 'dbo.Fr_Fringe_Mapping.tk8_val','Tk8_Val','Column'
GO
sp_rename 'dbo.Fr_Fringe_Mapping.tk9_from','Tk9_From','Column'
GO
sp_rename 'dbo.Fr_Fringe_Mapping.tk9_to','Tk9_To','Column'
GO
sp_rename 'dbo.Fr_Fringe_Mapping.tk9_val','Tk9_Val','Column'
GO
sp_rename 'dbo.Fr_Fringe_Mapping.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Fr_Fringe_Mapping.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Fr_Fringe_Mapping.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Fr_Fringe_Rule.idfr_fringe_rule','Fr_Fringe_Rule_Id','Column'
GO
sp_rename 'dbo.Fr_Fringe_Rule.fringe_code','Fringe_Code','Column'
GO
sp_rename 'dbo.Fr_Fringe_Rule.fringe_description','Fringe_Description','Column'
GO
sp_rename 'dbo.Fr_Fringe_Rule.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Fr_Fringe_Rule.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Fr_Fringe_Rule.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Fr_Fringe_Rule.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Fr_Fringe_Rule_Assignment.Budget_Type_Id','Budget_Type_Id','Column'
GO
sp_rename 'dbo.Fr_Fringe_Rule_Assignment.idContract','Contract_Id','Column'
GO
sp_rename 'dbo.Fr_Fringe_Rule_Assignment.day_number','Day_Number','Column'
GO
sp_rename 'dbo.Fr_Fringe_Rule_Assignment.day_of_week','Day_Of_Week','Column'
GO
sp_rename 'dbo.Fr_Fringe_Rule_Assignment.day_type','Day_Type','Column'
GO
sp_rename 'dbo.Fr_Fringe_Rule_Assignment.idfr_fringe_rule_assignment','Fr_Fringe_Rule_Assignment_Id','Column'
GO
sp_rename 'dbo.Fr_Fringe_Rule_Assignment.idfr_fringe_rule','Fr_Fringe_Rule_Id','Column'
GO
sp_rename 'dbo.Fr_Fringe_Rule_Assignment.idUnion_jurisdiction','Hire_Location_Id','Column'
GO
sp_rename 'dbo.Fr_Fringe_Rule_Assignment.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Fr_Fringe_Rule_Assignment.prod','Is_Prod','Column'
GO
sp_rename 'dbo.Fr_Fringe_Rule_Assignment.Project_Category_Id','Project_Category_Id','Column'
GO
sp_rename 'dbo.Fr_Fringe_Rule_Assignment.Project_Special_Rule_Id','Project_Special_Rule_Id','Column'
GO
sp_rename 'dbo.Fr_Fringe_Rule_Assignment.idSchedule','Schedule_Id','Column'
GO
sp_rename 'dbo.Fr_Fringe_Rule_Assignment.idScheduleOccupation','Schedule_Occupation_Id','Column'
GO
sp_rename 'dbo.Fr_Fringe_Rule_Assignment.idUnionContract','Union_Contract_Id','Column'
GO
sp_rename 'dbo.Fr_Fringe_Rule_Assignment.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Fr_Fringe_Rule_Assignment.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Fr_Fringe_Rule_Assignment.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Fr_Fringe_Rule_Assignment.work_status_desc','Work_Status_Desc','Column'
GO
sp_rename 'dbo.Fr_Fringe_Rule_Assignment.work_zone','Work_Zone','Column'
GO
sp_rename 'dbo.Fr_Fringe_Type.calc_order','Calc_Order','Column'
GO
sp_rename 'dbo.Fr_Fringe_Type.description','Description','Column'
GO
sp_rename 'dbo.Fr_Fringe_Type.idfr_fringe_type','Fr_Fringe_Type_Id','Column'
GO
sp_rename 'dbo.Fr_Fringe_Type.fringe_sub_type','Fringe_Sub_Type','Column'
GO
sp_rename 'dbo.Fr_Fringe_Type.fringe_type','Fringe_Type','Column'
GO
sp_rename 'dbo.Fr_Fringe_Type.is_401k','Is_401K','Column'
GO
sp_rename 'dbo.Fr_Fringe_Type.is_annuity','Is_Annuity','Column'
GO
sp_rename 'dbo.Fr_Fringe_Type.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Fr_Fringe_Type.is_holiday','Is_Holiday','Column'
GO
sp_rename 'dbo.Fr_Fringe_Type.is_pension','Is_Pension','Column'
GO
sp_rename 'dbo.Fr_Fringe_Type.is_vacation','Is_Vacation','Column'
GO
sp_rename 'dbo.Fr_Fringe_Type.is_welfare','Is_Welfare','Column'
GO
sp_rename 'dbo.Fr_Fringe_Type.lia_gl_acct','Lia_Gl_Acct','Column'
GO
sp_rename 'dbo.Fr_Fringe_Type.print_order','Print_Order','Column'
GO
sp_rename 'dbo.Fr_Fringe_Type.tk1_val','Tk1_Val','Column'
GO
sp_rename 'dbo.Fr_Fringe_Type.tk10_val','Tk10_Val','Column'
GO
sp_rename 'dbo.Fr_Fringe_Type.tk2_val','Tk2_Val','Column'
GO
sp_rename 'dbo.Fr_Fringe_Type.tk3_val','Tk3_Val','Column'
GO
sp_rename 'dbo.Fr_Fringe_Type.tk4_val','Tk4_Val','Column'
GO
sp_rename 'dbo.Fr_Fringe_Type.tk5_val','Tk5_Val','Column'
GO
sp_rename 'dbo.Fr_Fringe_Type.tk6_val','Tk6_Val','Column'
GO
sp_rename 'dbo.Fr_Fringe_Type.tk7_val','Tk7_Val','Column'
GO
sp_rename 'dbo.Fr_Fringe_Type.tk8_val','Tk8_Val','Column'
GO
sp_rename 'dbo.Fr_Fringe_Type.tk9_val','Tk9_Val','Column'
GO
sp_rename 'dbo.Fr_Fringe_Type.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Fr_Fringe_Type.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Fr_Fringe_Type.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Hg_Change_Of_Day_Rule.description','Description','Column'
GO
sp_rename 'dbo.Hg_Change_Of_Day_Rule.idhg_change_of_day_rule','Hg_Change_Of_Day_Rule_Id','Column'
GO
sp_rename 'dbo.Hg_Change_Of_Day_Rule.is_active','Is_Active','Column'
GO
sp_rename 'dbo.Hg_Change_Of_Day_Rule.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Hg_Change_Of_Day_Rule.rule_name','Rule_Name','Column'
GO
sp_rename 'dbo.Hg_Change_Of_Day_Rule.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Hg_Change_Of_Day_Rule.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Hg_Change_Of_Day_Rule.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Hg_Change_Of_Day_Rule_Assignment.Budget_Type_Id','Budget_Type_Id','Column'
GO
sp_rename 'dbo.Hg_Change_Of_Day_Rule_Assignment.idContract','Contract_Id','Column'
GO
sp_rename 'dbo.Hg_Change_Of_Day_Rule_Assignment.day_number','Day_Number','Column'
GO
sp_rename 'dbo.Hg_Change_Of_Day_Rule_Assignment.day_of_week','Day_Of_Week','Column'
GO
sp_rename 'dbo.Hg_Change_Of_Day_Rule_Assignment.idhg_change_of_day_rule_assignment','Hg_Change_Of_Day_Rule_Assignment_Id','Column'
GO
sp_rename 'dbo.Hg_Change_Of_Day_Rule_Assignment.idhg_change_of_day_rule','Hg_Change_Of_Day_Rule_Id','Column'
GO
sp_rename 'dbo.Hg_Change_Of_Day_Rule_Assignment.idUnion_jurisdiction','Hire_Location_Id','Column'
GO
sp_rename 'dbo.Hg_Change_Of_Day_Rule_Assignment.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Hg_Change_Of_Day_Rule_Assignment.prod','Is_Prod','Column'
GO
sp_rename 'dbo.Hg_Change_Of_Day_Rule_Assignment.Project_Category_Id','Project_Category_Id','Column'
GO
sp_rename 'dbo.Hg_Change_Of_Day_Rule_Assignment.Project_Special_Rule_Id','Project_Special_Rule_Id','Column'
GO
sp_rename 'dbo.Hg_Change_Of_Day_Rule_Assignment.idSchedule','Schedule_Id','Column'
GO
sp_rename 'dbo.Hg_Change_Of_Day_Rule_Assignment.idScheduleOccupation','Schedule_Occupation_Id','Column'
GO
sp_rename 'dbo.Hg_Change_Of_Day_Rule_Assignment.idUnionContract','Union_Contract_Id','Column'
GO
sp_rename 'dbo.Hg_Change_Of_Day_Rule_Assignment.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Hg_Change_Of_Day_Rule_Assignment.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Hg_Change_Of_Day_Rule_Assignment.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Hg_Change_Of_Day_Rule_Assignment.work_status','Work_Status','Column'
GO
sp_rename 'dbo.Hg_Change_Of_Day_Rule_Assignment.work_status_desc','Work_Status_Desc','Column'
GO
sp_rename 'dbo.Hg_Change_Of_Day_Rule_Assignment.work_zone','Work_Zone','Column'
GO
sp_rename 'dbo.Hg_Change_Of_Day_Rule_Detail.effective_date','Effective_Date','Column'
GO
sp_rename 'dbo.Hg_Change_Of_Day_Rule_Detail.elapsed_hrs','Elapsed_Hrs','Column'
GO
sp_rename 'dbo.Hg_Change_Of_Day_Rule_Detail.elapsed_hrs_condition','Elapsed_Hrs_Condition','Column'
GO
sp_rename 'dbo.Hg_Change_Of_Day_Rule_Detail.idhg_change_of_day_rule_detail','Hg_Change_Of_Day_Rule_Detail_Id','Column'
GO
sp_rename 'dbo.Hg_Change_Of_Day_Rule_Detail.idhg_change_of_day_rule','Hg_Change_Of_Day_Rule_Id','Column'
GO
sp_rename 'dbo.Hg_Change_Of_Day_Rule_Detail.in_time_of_day','In_Time_Of_Day','Column'
GO
sp_rename 'dbo.Hg_Change_Of_Day_Rule_Detail.affects_current_day','Is_Affects_Current_Day','Column'
GO
sp_rename 'dbo.Hg_Change_Of_Day_Rule_Detail.change_into','Is_Change_Into','Column'
GO
sp_rename 'dbo.Hg_Change_Of_Day_Rule_Detail.change_out','Is_Change_Out','Column'
GO
sp_rename 'dbo.Hg_Change_Of_Day_Rule_Detail.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Hg_Change_Of_Day_Rule_Detail.out_time_of_day','Out_Time_Of_Day','Column'
GO
sp_rename 'dbo.Hg_Change_Of_Day_Rule_Detail.process_option','Process_Option','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Pay_Band.idconsec_day_pay_band','Consec_Day_Pay_Band_Id','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Pay_Band.description','Description','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Pay_Band.is_active','Is_Active','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Pay_Band.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Pay_Band.pay_band_name','Pay_Band_Name','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Pay_Band.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Pay_Band.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Pay_Band.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Pay_Band_Detail.band_num','Band_Num','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Pay_Band_Detail.band_repeat_count','Band_Repeat_Count','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Pay_Band_Detail.idconsec_day_pay_band_detail','Consec_Day_Pay_Band_Detail_Id','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Pay_Band_Detail.idconsec_day_pay_band','Consec_Day_Pay_Band_Id','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Pay_Band_Detail.effective_date','Effective_Date','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Pay_Band_Detail.elapsed_hrs','Elapsed_Hrs','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Pay_Band_Detail.from_time','From_Time','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Pay_Band_Detail.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Pay_Band_Detail.pay_code','Pay_Code','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Pay_Band_Detail.pay_hours','Pay_Hours','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Pay_Band_Detail.pay_rate_src','Pay_Rate_Src','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Pay_Band_Detail.pension_code','Pension_Code','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Pay_Band_Detail.pension_hours','Pension_Hours','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Pay_Band_Detail.to_time','To_Time','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Rule.description','Description','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Rule.idhg_consec_day_rule','Hg_Consec_Day_Rule_Id','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Rule.is_active','Is_Active','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Rule.any_2_idle_days_break_wk','Is_Any_2_Idle_Days_Break_Wk','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Rule.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Rule.idle_before_after_ok','Is_Idle_Before_After_Ok','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Rule.must_be_day_1_5','Is_Must_Be_Day_1_5','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Rule.is_work','Is_Work','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Rule.must_work_after','Must_Work_After','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Rule.must_work_before','Must_Work_Before','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Rule.rounding_mins','Rounding_Mins','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Rule.rule_name','Rule_Name','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Rule.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Rule.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Rule.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Rule_Assignment.Budget_Type_Id','Budget_Type_Id','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Rule_Assignment.idContract','Contract_Id','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Rule_Assignment.Contract_Type_Id','Contract_Type_Id','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Rule_Assignment.day_number','Day_Number','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Rule_Assignment.day_of_week','Day_Of_Week','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Rule_Assignment.idhg_consec_day_rule_assignment','Hg_Consec_Day_Rule_Assignment_Id','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Rule_Assignment.idhg_consec_day_rule','Hg_Consec_Day_Rule_Id','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Rule_Assignment.idUnion_jurisdiction','Hire_Location_Id','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Rule_Assignment.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Rule_Assignment.prod','Is_Prod','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Rule_Assignment.Project_Category_Id','Project_Category_Id','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Rule_Assignment.Project_Special_Rule_Id','Project_Special_Rule_Id','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Rule_Assignment.idSchedule','Schedule_Id','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Rule_Assignment.idScheduleOccupation','Schedule_Occupation_Id','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Rule_Assignment.idUnionContract','Union_Contract_Id','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Rule_Assignment.unworked_day_type','Unworked_Day_Type','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Rule_Assignment.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Rule_Assignment.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Rule_Assignment.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Rule_Assignment.work_status_desc','Work_Status_Desc','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Rule_Assignment.work_zone','Work_Zone','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Rule_Detail.idconsec_day_pay_band','Consec_Day_Pay_Band_Id','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Rule_Detail.day_type','Day_Type','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Rule_Detail.effective_date','Effective_Date','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Rule_Detail.idhg_consec_day_rule_detail','Hg_Consec_Day_Rule_Detail_Id','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Rule_Detail.idhg_consec_day_rule','Hg_Consec_Day_Rule_Id','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Rule_Detail.counts_to_2_consec_idle','Is_Counts_To_2_Consec_Idle','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Rule_Detail.counts_to_consec','Is_Counts_To_Consec','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Rule_Detail.counts_to_workweek','Is_Counts_To_Workweek','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Rule_Detail.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Rule_Detail.include_day_in_wkly_guar','Is_Include_Day_In_Wkly_Guar','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Rule_Detail.include_in_wkly_ot_total','Is_Include_In_Wkly_Ot_Total','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Rule_Detail.ot_premium','Ot_Premium','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Rule_Detail.pay_code','Pay_Code','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Rule_Detail.pay_hours','Pay_Hours','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Rule_Detail.pay_rate_src','Pay_Rate_Src','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Rule_Detail.pension_code','Pension_Code','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Rule_Detail.pension_hours','Pension_Hours','Column'
GO
sp_rename 'dbo.Hg_Contract.am_contract_type','Am_Contract_Type','Column'
GO
sp_rename 'dbo.Hg_Contract.idContract','Contract_Id','Column'
GO
sp_rename 'dbo.Hg_Contract.contract_name','Contract_Name','Column'
GO
sp_rename 'dbo.Hg_Contract.Contract_Type_Id','Contract_Type_Id','Column'
GO
sp_rename 'dbo.Hg_Contract.description','Description','Column'
GO
sp_rename 'dbo.Hg_Contract.calc_fringes','Is_Calc_Fringes','Column'
GO
sp_rename 'dbo.Hg_Contract.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Hg_Contract.is_force_prem_ot_based_10','Is_Force_Prem_Ot_Based_10','Column'
GO
sp_rename 'dbo.Hg_Contract.gold_time_supported','Is_Gold_Time_Supported','Column'
GO
sp_rename 'dbo.Hg_Contract.is_half_day_allowed','Is_Half_Day_Allowed','Column'
GO
sp_rename 'dbo.Hg_Contract.is_hide_drive_time','Is_Hide_Drive_Time','Column'
GO
sp_rename 'dbo.Hg_Contract.does_not_require_hire_locations','Is_Hire_Locations_Not_Required','Column'
GO
sp_rename 'dbo.Hg_Contract.ndb_allowed','Is_Ndb_Allowed','Column'
GO
sp_rename 'dbo.Hg_Contract.is_non_union','Is_Non_Union','Column'
GO
sp_rename 'dbo.Hg_Contract.prev_wk_consec_days','Is_Prev_Wk_Consec_Days','Column'
GO
sp_rename 'dbo.Hg_Contract.same_bump_on_premium_day','Is_Same_Bump_On_Premium_Day','Column'
GO
sp_rename 'dbo.Hg_Contract.sunday_is_day_7','Is_Sunday_Is_Day_7','Column'
GO
sp_rename 'dbo.Hg_Contract.ot_rounding_mins','Ot_Rounding_Mins','Column'
GO
sp_rename 'dbo.Hg_Contract.time_rounding_day_mins','Time_Rounding_Day_Mins','Column'
GO
sp_rename 'dbo.Hg_Contract.time_rounding_punch_mins','Time_Rounding_Punch_Mins','Column'
GO
sp_rename 'dbo.Hg_Contract.travel_hours_max','Travel_Hours_Max','Column'
GO
sp_rename 'dbo.Hg_Contract.travel_hours_min','Travel_Hours_Min','Column'
GO
sp_rename 'dbo.Hg_Contract.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Hg_Contract.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Hg_Contract.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Hg_Contract_Hire_Location.idcontract_hire_location','Contract_Hire_Location_Id','Column'
GO
sp_rename 'dbo.Hg_Contract_Hire_Location.idContract','Contract_Id','Column'
GO
sp_rename 'dbo.Hg_Contract_Hire_Location.idUnion_jurisdiction','Hire_Location_Id','Column'
GO
sp_rename 'dbo.Hg_Contract_Hire_Location.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Hg_Contract_Hire_Location.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Hg_Contract_Hire_Location.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Hg_Contract_Hire_Location.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Hg_Contract_Type.Contract_Type','Contract_Type','Column'
GO
sp_rename 'dbo.Hg_Contract_Type.Contract_Type_Description','Contract_Type_Description','Column'
GO
sp_rename 'dbo.Hg_Contract_Type.Contract_Type_Id','Contract_Type_Id','Column'
GO
sp_rename 'dbo.Hg_Contract_Type.Is_Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Hg_Contract_Type.Update_Count','Update_Count','Column'
GO
sp_rename 'dbo.Hg_Contract_Type.Updated_By','Updated_By','Column'
GO
sp_rename 'dbo.Hg_Contract_Type.Updated_On','Updated_On','Column'
GO
sp_rename 'dbo.Hg_Contract_Type.Value_Number','Value_Number','Column'
GO
sp_rename 'dbo.Hg_Contract_Work_Location.idContract','Contract_Id','Column'
GO
sp_rename 'dbo.Hg_Contract_Work_Location.idContract_work_location','Contract_Work_Location_Id','Column'
GO
sp_rename 'dbo.Hg_Contract_Work_Location.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Hg_Contract_Work_Location.idLocation','Location_Id','Column'
GO
sp_rename 'dbo.Hg_Contract_Work_Location.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Hg_Contract_Work_Location.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Hg_Contract_Work_Location.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty.description','Description','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty.idMeal_penalty','Meal_Penalty_Id','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty.MP_name','Mp_Name','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty.MP_rule_num','Mp_Rule_Num','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Assignment.Budget_Type_Id','Budget_Type_Id','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Assignment.idContract','Contract_Id','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Assignment.Contract_Type_Id','Contract_Type_Id','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Assignment.effective_date','Effective_Date','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Assignment.idUnion_jurisdiction','Hire_Location_Id','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Assignment.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Assignment.prod','Is_Prod','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Assignment.idmeal_penalty_assignment','Meal_Penalty_Assignment_Id','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Assignment.idMeal_penalty','Meal_Penalty_Id','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Assignment.Project_Category_Id','Project_Category_Id','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Assignment.Project_Special_Rule_Id','Project_Special_Rule_Id','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Assignment.idSchedule','Schedule_Id','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Assignment.idScheduleOccupation','Schedule_Occupation_Id','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Assignment.idUnionContract','Union_Contract_Id','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Assignment.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Assignment.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Assignment.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Assignment.work_state','Work_State','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Assignment.work_zone','Work_Zone','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Detail.effective_date','Effective_Date','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Detail.grace_period','Grace_Period','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Detail.grace_period_2','Grace_Period_2','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Detail.interval_mins','Interval_Mins','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Detail.interval_mins_2','Interval_Mins_2','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Detail.allow_french_hours','Is_Allow_French_Hours','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Detail.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Detail.grace_period_2_diff','Is_Grace_Period_2_Diff','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Detail.incl_mkup_AM','Is_Incl_Mkup_Am','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Detail.incl_mkup_PM','Is_Incl_Mkup_Pm','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Detail.incl_travel_AM','Is_Incl_Travel_Am','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Detail.incl_travel_PM','Is_Incl_Travel_Pm','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Detail.last_meal_walking_allowed','Is_Last_Meal_Walking_Allowed','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Detail.meal_2_same_as_meal_1','Is_Meal_2_Same_As_Meal_1','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Detail.meal_ND_in_gold_time','Is_Meal_Nd_In_Gold_Time','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Detail.meals_ND','Is_Meals_Nd','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Detail.portal_to_portal','Is_Portal_To_Portal','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Detail.subtract_meal_in_gold_time','Is_Subtract_Meal_In_Gold_Time','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Detail.last_meal_min_hrs_amt','Last_Meal_Min_Hrs_Amt','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Detail.last_meal_min_hrs_code','Last_Meal_Min_Hrs_Code','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Detail.last_meal_total_work_min','Last_Meal_Total_Work_Min','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Detail.last_meal_walking_grace_period','Last_Meal_Walking_Grace_Period','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Detail.max_meals_with_penalty','Max_Meals_With_Penalty','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Detail.meal_len_max','Meal_Len_Max','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Detail.meal_len_min','Meal_Len_Min','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Detail.idMeal_penalty_detail','Meal_Penalty_Detail_Id','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Detail.idMeal_penalty','Meal_Penalty_Id','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Detail.MP_buyout_amt','Mp_Buyout_Amt','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Detail.ndb_cutoff_interval','Ndb_Cutoff_Interval','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Detail.only_1_meal_within_amt','Only_1_Meal_Within_Amt','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Detail.only_1_meal_within_code','Only_1_Meal_Within_Code','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Detail.pay_last_meal_time_code','Pay_Last_Meal_Time_Code','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Detail.penalty_increment_mins','Penalty_Increment_Mins','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Detail.penalty_meal_1_code','Penalty_Meal_1_Code','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Detail.penalty_meal_1_rate','Penalty_Meal_1_Rate','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Detail.penalty_time_max','Penalty_Time_Max','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Detail.penalty_time_min','Penalty_Time_Min','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Detail.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Detail.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Detail.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Detail.wrap_grace_period','Wrap_Grace_Period','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Meal.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Meal.meal_interval_1_pay_hour','Is_Meal_Interval_1_Pay_Hour','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Meal.meal_interval_2_pay_hour','Is_Meal_Interval_2_Pay_Hour','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Meal.meal_interval_3_pay_hour','Is_Meal_Interval_3_Pay_Hour','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Meal.meal_interval_4_pay_hour','Is_Meal_Interval_4_Pay_Hour','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Meal.meal_interval_5_pay_hour','Is_Meal_Interval_5_Pay_Hour','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Meal.meal_elapsed_max','Meal_Elapsed_Max','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Meal.meal_elapsed_min','Meal_Elapsed_Min','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Meal.meal_interval_1_amt','Meal_Interval_1_Amt','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Meal.meal_interval_1_code','Meal_Interval_1_Code','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Meal.meal_interval_2_amt','Meal_Interval_2_Amt','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Meal.meal_interval_2_code','Meal_Interval_2_Code','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Meal.meal_interval_3_amt','Meal_Interval_3_Amt','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Meal.meal_interval_3_code','Meal_Interval_3_Code','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Meal.meal_interval_4_amt','Meal_Interval_4_Amt','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Meal.meal_interval_4_code','Meal_Interval_4_Code','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Meal.meal_interval_5_amt','Meal_Interval_5_Amt','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Meal.meal_interval_5_code','Meal_Interval_5_Code','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Meal.meal_interval_x_max','Meal_Interval_X_Max','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Meal.meal_intervals','Meal_Intervals','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Meal.meal_late_flat','Meal_Late_Flat','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Meal.meal_missed_flat','Meal_Missed_Flat','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Meal.meal_number','Meal_Number','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Meal.idMeal_penalty_detail','Meal_Penalty_Detail_Id','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Meal.idMeal_penalty_meal','Meal_Penalty_Meal_Id','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Meal.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Meal.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Meal.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Hg_Min_Call_Assignment.Budget_Type_Id','Budget_Type_Id','Column'
GO
sp_rename 'dbo.Hg_Min_Call_Assignment.idContract','Contract_Id','Column'
GO
sp_rename 'dbo.Hg_Min_Call_Assignment.Contract_Type_Id','Contract_Type_Id','Column'
GO
sp_rename 'dbo.Hg_Min_Call_Assignment.day_number','Day_Number','Column'
GO
sp_rename 'dbo.Hg_Min_Call_Assignment.day_of_week','Day_Of_Week','Column'
GO
sp_rename 'dbo.Hg_Min_Call_Assignment.day_type','Day_Type','Column'
GO
sp_rename 'dbo.Hg_Min_Call_Assignment.idhg_min_call_assignment','Hg_Min_Call_Assignment_Id','Column'
GO
sp_rename 'dbo.Hg_Min_Call_Assignment.idUnion_jurisdiction','Hire_Location_Id','Column'
GO
sp_rename 'dbo.Hg_Min_Call_Assignment.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Hg_Min_Call_Assignment.prod','Is_Prod','Column'
GO
sp_rename 'dbo.Hg_Min_Call_Assignment.min_call_hours','Min_Call_Hours','Column'
GO
sp_rename 'dbo.Hg_Min_Call_Assignment.number_of_days_worked','Number_Of_Days_Worked','Column'
GO
sp_rename 'dbo.Hg_Min_Call_Assignment.Project_Category_Id','Project_Category_Id','Column'
GO
sp_rename 'dbo.Hg_Min_Call_Assignment.Project_Special_Rule_Id','Project_Special_Rule_Id','Column'
GO
sp_rename 'dbo.Hg_Min_Call_Assignment.rpv_min_call_hours','Rpv_Min_Call_Hours','Column'
GO
sp_rename 'dbo.Hg_Min_Call_Assignment.rpv_min_call_mult','Rpv_Min_Call_Mult','Column'
GO
sp_rename 'dbo.Hg_Min_Call_Assignment.idSchedule','Schedule_Id','Column'
GO
sp_rename 'dbo.Hg_Min_Call_Assignment.idScheduleOccupation','Schedule_Occupation_Id','Column'
GO
sp_rename 'dbo.Hg_Min_Call_Assignment.idUnionContract','Union_Contract_Id','Column'
GO
sp_rename 'dbo.Hg_Min_Call_Assignment.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Hg_Min_Call_Assignment.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Hg_Min_Call_Assignment.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Hg_Min_Call_Assignment.work_zone','Work_Zone','Column'
GO
sp_rename 'dbo.Hg_Night_Premium.description','Description','Column'
GO
sp_rename 'dbo.Hg_Night_Premium.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Hg_Night_Premium.idnight_premium','Night_Premium_Id','Column'
GO
sp_rename 'dbo.Hg_Night_Premium.NP_name','Np_Name','Column'
GO
sp_rename 'dbo.Hg_Night_Premium.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Hg_Night_Premium.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Hg_Night_Premium.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Hg_Night_Premium_Assignment.Budget_Type_Id','Budget_Type_Id','Column'
GO
sp_rename 'dbo.Hg_Night_Premium_Assignment.idContract','Contract_Id','Column'
GO
sp_rename 'dbo.Hg_Night_Premium_Assignment.Contract_Type_Id','Contract_Type_Id','Column'
GO
sp_rename 'dbo.Hg_Night_Premium_Assignment.effective_date','Effective_Date','Column'
GO
sp_rename 'dbo.Hg_Night_Premium_Assignment.idUnion_jurisdiction','Hire_Location_Id','Column'
GO
sp_rename 'dbo.Hg_Night_Premium_Assignment.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Hg_Night_Premium_Assignment.prod','Is_Prod','Column'
GO
sp_rename 'dbo.Hg_Night_Premium_Assignment.idnight_premium_assignment','Night_Premium_Assignment_Id','Column'
GO
sp_rename 'dbo.Hg_Night_Premium_Assignment.idnight_premium','Night_Premium_Id','Column'
GO
sp_rename 'dbo.Hg_Night_Premium_Assignment.Project_Category_Id','Project_Category_Id','Column'
GO
sp_rename 'dbo.Hg_Night_Premium_Assignment.Project_Special_Rule_Id','Project_Special_Rule_Id','Column'
GO
sp_rename 'dbo.Hg_Night_Premium_Assignment.idSchedule','Schedule_Id','Column'
GO
sp_rename 'dbo.Hg_Night_Premium_Assignment.idScheduleOccupation','Schedule_Occupation_Id','Column'
GO
sp_rename 'dbo.Hg_Night_Premium_Assignment.idUnionContract','Union_Contract_Id','Column'
GO
sp_rename 'dbo.Hg_Night_Premium_Assignment.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Hg_Night_Premium_Assignment.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Hg_Night_Premium_Assignment.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Hg_Night_Premium_Assignment.work_state','Work_State','Column'
GO
sp_rename 'dbo.Hg_Night_Premium_Assignment.work_zone','Work_Zone','Column'
GO
sp_rename 'dbo.Hg_Night_Premium_Detail.called_to_work_begin','Called_To_Work_Begin','Column'
GO
sp_rename 'dbo.Hg_Night_Premium_Detail.called_to_work_end','Called_To_Work_End','Column'
GO
sp_rename 'dbo.Hg_Night_Premium_Detail.effective_date','Effective_Date','Column'
GO
sp_rename 'dbo.Hg_Night_Premium_Detail.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Hg_Night_Premium_Detail.incl_mkup_AM','Is_Incl_Mkup_Am','Column'
GO
sp_rename 'dbo.Hg_Night_Premium_Detail.incl_mkup_PM','Is_Incl_Mkup_Pm','Column'
GO
sp_rename 'dbo.Hg_Night_Premium_Detail.incl_travel_AM','Is_Incl_Travel_Am','Column'
GO
sp_rename 'dbo.Hg_Night_Premium_Detail.incl_travel_PM','Is_Incl_Travel_Pm','Column'
GO
sp_rename 'dbo.Hg_Night_Premium_Detail.pay_at_1x_only','Is_Pay_At_1X_Only','Column'
GO
sp_rename 'dbo.Hg_Night_Premium_Detail.pay_on_1x_only','Is_Pay_On_1X_Only','Column'
GO
sp_rename 'dbo.Hg_Night_Premium_Detail.pay_on_gold_time','Is_Pay_On_Gold_Time','Column'
GO
sp_rename 'dbo.Hg_Night_Premium_Detail.pay_worked_only','Is_Pay_Worked_Only','Column'
GO
sp_rename 'dbo.Hg_Night_Premium_Detail.max_hourly_rate','Max_Hourly_Rate','Column'
GO
sp_rename 'dbo.Hg_Night_Premium_Detail.idnight_premium_detail','Night_Premium_Detail_Id','Column'
GO
sp_rename 'dbo.Hg_Night_Premium_Detail.idnight_premium','Night_Premium_Id','Column'
GO
sp_rename 'dbo.Hg_Night_Premium_Detail.premium_percentage','Premium_Percentage','Column'
GO
sp_rename 'dbo.Hg_Night_Premium_Detail.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Hg_Night_Premium_Detail.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Hg_Night_Premium_Detail.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Hg_Night_Premium_Detail.work_day_start_begin','Work_Day_Start_Begin','Column'
GO
sp_rename 'dbo.Hg_Night_Premium_Detail.work_day_start_end','Work_Day_Start_End','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule.description','Description','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule.is_active','Is_Active','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule.is_standard_rule','Is_Standard_Rule','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule.idhg_rule','Ot_Rule_Id','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule.rule_name','Rule_Name','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Assignment.Budget_Type_Id','Budget_Type_Id','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Assignment.idContract','Contract_Id','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Assignment.Contract_Type_Id','Contract_Type_Id','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Assignment.day_number','Day_Number','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Assignment.day_of_week','Day_Of_Week','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Assignment.day_type','Day_Type','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Assignment.effective_date','Effective_Date','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Assignment.idUnion_jurisdiction','Hire_Location_Id','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Assignment.holiday_code','Holiday_Code','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Assignment.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Assignment.prod','Is_Prod','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Assignment.number_of_days_worked','Number_Of_Days_Worked','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Assignment.idhg_rule_assignment','Ot_Rule_Assignment_Id','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Assignment.idhg_rule','Ot_Rule_Id','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Assignment.Project_Category_Id','Project_Category_Id','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Assignment.Project_Special_Rule_Id','Project_Special_Rule_Id','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Assignment.idSchedule','Schedule_Id','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Assignment.idScheduleOccupation','Schedule_Occupation_Id','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Assignment.idUnionContract','Union_Contract_Id','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Assignment.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Assignment.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Assignment.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Assignment.work_state','Work_State','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Assignment.work_status_desc','Work_Status_Desc','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Assignment.work_zone','Work_Zone','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Detail.day_code','Day_Code','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Detail.gold_time_after','Gold_Time_After','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Detail.apply_ot_ceiling','Is_Apply_Ot_Ceiling','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Detail.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Detail.gold_time_round_1st_hour','Is_Gold_Time_Round_1St_Hour','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Detail.has_multi_gold_time_rule','Is_Multi_Gold_Time_Rule','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Detail.travel_in_min_call','Is_Travel_In_Min_Call','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Detail.travel_outside_MC_counts_to_gold','Is_Travel_Outside_Mc_Counts_To_Gold','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Detail.ot_premium','Ot_Premium','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Detail.idhg_rule_detail','Ot_Rule_Detail_Id','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Detail.idhg_rule_header','Ot_Rule_Header_Id','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Detail.past_midnight_percent','Past_Midnight_Percent','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Detail.short_week_proration_percent','Short_Week_Proration_Percent','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Detail.travel_max_mult','Travel_Max_Mult','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Detail.travel_min_mult','Travel_Min_Mult','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Header.daily_unpaid_travel','Daily_Unpaid_Travel','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Header.default_100x','Default_100X','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Header.default_150x','Default_150X','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Header.default_200x','Default_200X','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Header.effective_date','Effective_Date','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Header.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Header.gold_calc_elapsed','Is_Gold_Calc_Elapsed','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Header.OT_calc_elapsed','Is_Ot_Calc_Elapsed','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Header.prev_wk_consec_days','Is_Prev_Wk_Consec_Days','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Header.sunday_is_day_7','Is_Sunday_Is_Day_7','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Header.wk_tot_include_travel','Is_Wk_Tot_Include_Travel','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Header.idhg_rule_header','Ot_Rule_Header_Id','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Header.idhg_rule','Ot_Rule_Id','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Header.rule_calc_method','Rule_Calc_Method','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Header.idrule_long_day','Rule_Long_Day_Id','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Header.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Header.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Header.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Header.wk_tot_1x','Wk_Tot_1X','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Header.wk_tot_calc_method','Wk_Tot_Calc_Method','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Header.wk_tot_days_to_count','Wk_Tot_Days_To_Count','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Multiplier.Created_On','Created_On','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Multiplier.Is_Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Multiplier.Ot_Rule_Multiplier_Id','Ot_Rule_Multiplier_Id','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Multiplier.Rule_Multiplier_Name','Rule_Multiplier_Name','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Multiplier.Rule_Sort_Index','Rule_Sort_Index','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Multiplier.Updated_By','Updated_By','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Multiplier.Updated_On','Updated_On','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Multiplier_Detail.Created_On','Created_On','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Multiplier_Detail.Is_Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Multiplier_Detail.Ot_Rule_Detail_Id','Ot_Rule_Detail_Id','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Multiplier_Detail.Ot_Rule_Multiplier_Detail_Id','Ot_Rule_Multiplier_Detail_Id','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Multiplier_Detail.Ot_Rule_Multiplier_Id','Ot_Rule_Multiplier_Id','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Multiplier_Detail.Rule_Hours','Rule_Hours','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Multiplier_Detail.Rule_Multiplier','Rule_Multiplier','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Multiplier_Detail.Updated_By','Updated_By','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Multiplier_Detail.Updated_On','Updated_On','Column'
GO
sp_rename 'dbo.Hg_Prod_Fee_Assignment.Budget_Type_Id','Budget_Type_Id','Column'
GO
sp_rename 'dbo.Hg_Prod_Fee_Assignment.idContract','Contract_Id','Column'
GO
sp_rename 'dbo.Hg_Prod_Fee_Assignment.day_number','Day_Number','Column'
GO
sp_rename 'dbo.Hg_Prod_Fee_Assignment.day_of_week','Day_Of_Week','Column'
GO
sp_rename 'dbo.Hg_Prod_Fee_Assignment.idUnion_jurisdiction','Hire_Location_Id','Column'
GO
sp_rename 'dbo.Hg_Prod_Fee_Assignment.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Hg_Prod_Fee_Assignment.pay_prod_fee','Is_Pay_Prod_Fee','Column'
GO
sp_rename 'dbo.Hg_Prod_Fee_Assignment.prod','Is_Prod','Column'
GO
sp_rename 'dbo.Hg_Prod_Fee_Assignment.idprod_fee_assignment','Prod_Fee_Assignment_Id','Column'
GO
sp_rename 'dbo.Hg_Prod_Fee_Assignment.Project_Category_Id','Project_Category_Id','Column'
GO
sp_rename 'dbo.Hg_Prod_Fee_Assignment.Project_Special_Rule_Id','Project_Special_Rule_Id','Column'
GO
sp_rename 'dbo.Hg_Prod_Fee_Assignment.idSchedule','Schedule_Id','Column'
GO
sp_rename 'dbo.Hg_Prod_Fee_Assignment.idScheduleOccupation','Schedule_Occupation_Id','Column'
GO
sp_rename 'dbo.Hg_Prod_Fee_Assignment.idUnionContract','Union_Contract_Id','Column'
GO
sp_rename 'dbo.Hg_Prod_Fee_Assignment.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Hg_Prod_Fee_Assignment.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Hg_Prod_Fee_Assignment.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Hg_Prod_Fee_Assignment.work_status','Work_Status','Column'
GO
sp_rename 'dbo.Hg_Prod_Fee_Assignment.work_status_desc','Work_Status_Desc','Column'
GO
sp_rename 'dbo.Hg_Prod_Fee_Assignment.work_zone','Work_Zone','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule.description','Description','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule.idhg_rest_violation_rule','Hg_Rest_Violation_Rule_Id','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule.is_active','Is_Active','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule.rule_name','Rule_Name','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule_Assignment.Budget_Type_Id','Budget_Type_Id','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule_Assignment.idContract','Contract_Id','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule_Assignment.Contract_Type_Id','Contract_Type_Id','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule_Assignment.Day_Number','Day_Number','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule_Assignment.Day_Of_Week','Day_of_Week','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule_Assignment.idhg_rest_violation_rule_assignment','Hg_Rest_Violation_Rule_Assignment_Id','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule_Assignment.idhg_rest_violation_rule','Hg_Rest_Violation_Rule_Id','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule_Assignment.idUnion_jurisdiction','Hire_Location_Id','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule_Assignment.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule_Assignment.prod','Is_Prod','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule_Assignment.prior_day_elapsed_hrs','Prior_Day_Elapsed_Hrs','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule_Assignment.Project_Category_Id','Project_Category_Id','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule_Assignment.project_special_rule','Project_Special_Rule','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule_Assignment.idSchedule','Schedule_Id','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule_Assignment.idScheduleOccupation','Schedule_Occupation_Id','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule_Assignment.idUnionContract','Union_Contract_Id','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule_Assignment.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule_Assignment.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule_Assignment.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule_Assignment.work_zone','Work_Zone','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule_Detail.AM_adjustment_hrs','Am_Adjustment_Hrs','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule_Detail.band_1_daily','Band_1_Daily','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule_Detail.band_2_daily','Band_2_Daily','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule_Detail.band_3_daily','Band_3_Daily','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule_Detail.effective_date','Effective_Date','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule_Detail.idhg_rest_violation_rule_detail','Hg_Rest_Violation_Rule_Detail_Id','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule_Detail.idhg_rest_violation_rule','Hg_Rest_Violation_Rule_Id','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule_Detail.interval','Interval','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule_Detail.allow_overrides','Is_Allow_Overrides','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule_Detail.calc_on_elapsed','Is_Calc_On_Elapsed','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule_Detail.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule_Detail.incl_mkup_AM','Is_Incl_Mkup_Am','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule_Detail.incl_mkup_PM','Is_Incl_Mkup_Pm','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule_Detail.incl_travel_AM','Is_Incl_Travel_Am','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule_Detail.incl_travel_PM','Is_Incl_Travel_Pm','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule_Detail.is_multi_band','Is_Multi_Band','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule_Detail.portal_to_portal','Is_Portal_To_Portal','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule_Detail.PM_adjustment_hrs','Pm_Adjustment_Hrs','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule_Detail.rule_1_duration_daily','Rule_1_Duration_Daily','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule_Detail.rule_1_payment_daily','Rule_1_Payment_Daily','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule_Detail.rule_2_duration_daily','Rule_2_Duration_Daily','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule_Detail.rule_2_payment_daily','Rule_2_Payment_Daily','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule_Detail.rule_3_duration_daily','Rule_3_Duration_Daily','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule_Detail.rule_3_payment_daily','Rule_3_Payment_Daily','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule_Detail.rv_multiplier_cap','Rv_Multiplier_Cap','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule_Detail.rv_total_cap','Rv_Total_Cap','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule_Detail.weekly_5day_duration_band1','Weekly_5Day_Duration_Band1','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule_Detail.weekly_5day_duration_band2','Weekly_5Day_Duration_Band2','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule_Detail.weekly_5day_payment_band1','Weekly_5Day_Payment_Band1','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule_Detail.weekly_5day_payment_band2','Weekly_5Day_Payment_Band2','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule_Detail.weekly_5day_weekend_len_band1','Weekly_5Day_Weekend_Len_Band1','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule_Detail.weekly_5day_weekend_len_band2','Weekly_5Day_Weekend_Len_Band2','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule_Detail.weekly_6day_duration','Weekly_6Day_Duration','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule_Detail.weekly_6day_payment','Weekly_6Day_Payment','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule_Detail.weekly_6day_weekend_len','Weekly_6Day_Weekend_Len','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule_Detail.weekly_7day_duration','Weekly_7Day_Duration','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule_Detail.weekly_7day_payment','Weekly_7Day_Payment','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule_Detail.weekly_7day_weekend_len','Weekly_7Day_Weekend_Len','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule_Detail.weekly_day1_start_time','Weekly_Day1_Start_Time','Column'
GO
sp_rename 'dbo.Hg_Rule_Long_Day.description','Description','Column'
GO
sp_rename 'dbo.Hg_Rule_Long_Day.is_active','Is_Active','Column'
GO
sp_rename 'dbo.Hg_Rule_Long_Day.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Hg_Rule_Long_Day.elapsed_hours','Is_Elapsed_Hours','Column'
GO
sp_rename 'dbo.Hg_Rule_Long_Day.include_travel','Is_Include_Travel','Column'
GO
sp_rename 'dbo.Hg_Rule_Long_Day.replace_hours_after_penalty','Is_Replace_Hours_After_Penalty','Column'
GO
sp_rename 'dbo.Hg_Rule_Long_Day.long_day_name','Long_Day_Name','Column'
GO
sp_rename 'dbo.Hg_Rule_Long_Day.number_of_hours','Number_Of_Hours','Column'
GO
sp_rename 'dbo.Hg_Rule_Long_Day.penalty_start_hours','Penalty_Start_Hours','Column'
GO
sp_rename 'dbo.Hg_Rule_Long_Day.idrule_long_day','Rule_Long_Day_Id','Column'
GO
sp_rename 'dbo.Hg_Rule_Long_Day.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Hg_Rule_Long_Day.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Hg_Rule_Long_Day.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Hg_Rule_Long_Day_Detail.band_num','Band_Num','Column'
GO
sp_rename 'dbo.Hg_Rule_Long_Day_Detail.day_5_penalty','Day_5_Penalty','Column'
GO
sp_rename 'dbo.Hg_Rule_Long_Day_Detail.day_5_type','Day_5_Type','Column'
GO
sp_rename 'dbo.Hg_Rule_Long_Day_Detail.day_6_penalty','Day_6_Penalty','Column'
GO
sp_rename 'dbo.Hg_Rule_Long_Day_Detail.day_6_type','Day_6_Type','Column'
GO
sp_rename 'dbo.Hg_Rule_Long_Day_Detail.day_7_penalty','Day_7_Penalty','Column'
GO
sp_rename 'dbo.Hg_Rule_Long_Day_Detail.day_7_type','Day_7_Type','Column'
GO
sp_rename 'dbo.Hg_Rule_Long_Day_Detail.effective_date','Effective_Date','Column'
GO
sp_rename 'dbo.Hg_Rule_Long_Day_Detail.hol_penalty','Hol_Penalty','Column'
GO
sp_rename 'dbo.Hg_Rule_Long_Day_Detail.hol_type','Hol_Type','Column'
GO
sp_rename 'dbo.Hg_Rule_Long_Day_Detail.intervals','Intervals','Column'
GO
sp_rename 'dbo.Hg_Rule_Long_Day_Detail.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Hg_Rule_Long_Day_Detail.length_mins','Length_Mins','Column'
GO
sp_rename 'dbo.Hg_Rule_Long_Day_Detail.idrule_long_day_detail','Rule_Long_Day_Detail_Id','Column'
GO
sp_rename 'dbo.Hg_Rule_Long_Day_Detail.idrule_long_day','Rule_Long_Day_Id','Column'
GO
sp_rename 'dbo.Hg_Scale_Rate.benefit_hourly_scale_rate','Benefit_Hourly_Scale_Rate','Column'
GO
sp_rename 'dbo.Hg_Scale_Rate.Contract_Type_Id','Contract_Type_Id','Column'
GO
sp_rename 'dbo.Hg_Scale_Rate.distant_hourly_scale_OT_rate','Distant_Hourly_Scale_Ot_Rate','Column'
GO
sp_rename 'dbo.Hg_Scale_Rate.distant_hourly_scale_rate','Distant_Hourly_Scale_Rate','Column'
GO
sp_rename 'dbo.Hg_Scale_Rate.distant_scale_prod_fee','Distant_Scale_Prod_Fee','Column'
GO
sp_rename 'dbo.Hg_Scale_Rate.distant_scale_rate','Distant_Scale_Rate','Column'
GO
sp_rename 'dbo.Hg_Scale_Rate.effective_date','Effective_Date','Column'
GO
sp_rename 'dbo.Hg_Scale_Rate.hourly_scale_OT_rate','Hourly_Scale_Ot_Rate','Column'
GO
sp_rename 'dbo.Hg_Scale_Rate.hourly_scale_rate','Hourly_Scale_Rate','Column'
GO
sp_rename 'dbo.Hg_Scale_Rate.import_datetime','Import_Datetime','Column'
GO
sp_rename 'dbo.Hg_Scale_Rate.import_file_name','Import_File_Name','Column'
GO
sp_rename 'dbo.Hg_Scale_Rate.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Hg_Scale_Rate.prod','Is_Prod','Column'
GO
sp_rename 'dbo.Hg_Scale_Rate.rate_units','Rate_Units','Column'
GO
sp_rename 'dbo.Hg_Scale_Rate.scale_prod_fee','Scale_Prod_Fee','Column'
GO
sp_rename 'dbo.Hg_Scale_Rate.scale_prod_fee_units','Scale_Prod_Fee_Units','Column'
GO
sp_rename 'dbo.Hg_Scale_Rate.scale_rate','Scale_Rate','Column'
GO
sp_rename 'dbo.Hg_Scale_Rate.idScale_rate','Scale_Rate_Id','Column'
GO
sp_rename 'dbo.Hg_Scale_Rate.idScheduleOccupation','Schedule_Occupation_Id','Column'
GO
sp_rename 'dbo.Hg_Scale_Rate.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Hg_Scale_Rate.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Hg_Scale_Rate.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Hg_Scale_Rate.work_zone','Work_Zone','Column'
GO
sp_rename 'dbo.Hg_Schedule.description','Description','Column'
GO
sp_rename 'dbo.Hg_Schedule.distant_guarantee_days','Distant_Guarantee_Days','Column'
GO
sp_rename 'dbo.Hg_Schedule.distant_guarantee_hrs','Distant_Guarantee_Hrs','Column'
GO
sp_rename 'dbo.Hg_Schedule.gold_time_paid_gap_interval','Gold_Time_Paid_Gap_Interval','Column'
GO
sp_rename 'dbo.Hg_Schedule.gold_time_unpaid_gap_interval','Gold_Time_Unpaid_Gap_Interval','Column'
GO
sp_rename 'dbo.Hg_Schedule.guarantee_days','Guarantee_Days','Column'
GO
sp_rename 'dbo.Hg_Schedule.guarantee_hrs','Guarantee_Hrs','Column'
GO
sp_rename 'dbo.Hg_Schedule.[set_2x_after_8hrs_1.5x]','Is_2X_After_8Hrs_1_Pnt_5X','Column'
GO
sp_rename 'dbo.Hg_Schedule.auto_apply_wrap_grace','Is_Auto_Apply_Wrap_Grace','Column'
GO
sp_rename 'dbo.Hg_Schedule.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Hg_Schedule.disallow_hourly_guarantee','Is_Disallow_Hourly_Guarantee','Column'
GO
sp_rename 'dbo.Hg_Schedule.disallow_pay_daily','Is_Disallow_Pay_Daily','Column'
GO
sp_rename 'dbo.Hg_Schedule.disallow_pay_hourly','Is_Disallow_Pay_Hourly','Column'
GO
sp_rename 'dbo.Hg_Schedule.disallow_pay_weekly','Is_Disallow_Pay_Weekly','Column'
GO
sp_rename 'dbo.Hg_Schedule.display_mp_msg','Is_Display_Mp_Msg','Column'
GO
sp_rename 'dbo.Hg_Schedule.exempt_ind','Is_Exempt_Ind','Column'
GO
sp_rename 'dbo.Hg_Schedule.is_hide_drive_time','Is_Hide_Drive_Time','Column'
GO
sp_rename 'dbo.Hg_Schedule.hide_guarantee_hrs','Is_Hide_Guarantee_Hrs','Column'
GO
sp_rename 'dbo.Hg_Schedule.on_call_ind','Is_On_Call_Ind','Column'
GO
sp_rename 'dbo.Hg_Schedule.on_call_pay_gold_ot_only','Is_On_Call_Pay_Gold_Ot_Only','Column'
GO
sp_rename 'dbo.Hg_Schedule.on_call_pay_ld','Is_On_Call_Pay_Ld','Column'
GO
sp_rename 'dbo.Hg_Schedule.on_call_pay_mp','Is_On_Call_Pay_Mp','Column'
GO
sp_rename 'dbo.Hg_Schedule.on_call_pay_np','Is_On_Call_Pay_Np','Column'
GO
sp_rename 'dbo.Hg_Schedule.on_call_pay_rv','Is_On_Call_Pay_Rv','Column'
GO
sp_rename 'dbo.Hg_Schedule.on_call_pay_same_as_non_exempt','Is_On_Call_Pay_Same_As_Non_Exempt','Column'
GO
sp_rename 'dbo.Hg_Schedule.one_idle_breaks_wk','Is_One_Idle_Breaks_Wk','Column'
GO
sp_rename 'dbo.Hg_Schedule.pay_2nd_meal','Is_Pay_2Nd_Meal','Column'
GO
sp_rename 'dbo.Hg_Schedule.pay_at_scale_rate','Is_Pay_At_Scale_Rate','Column'
GO
sp_rename 'dbo.Hg_Schedule.pay_prod_fee','Is_Pay_Prod_Fee','Column'
GO
sp_rename 'dbo.Hg_Schedule.pay_short_week_studio','Is_Pay_Short_Week_Studio','Column'
GO
sp_rename 'dbo.Hg_Schedule.pay_wkly_unworked_hrs_at_1x','Is_Pay_Wkly_Unworked_Hrs_At_1X','Column'
GO
sp_rename 'dbo.Hg_Schedule.scale_OT_ind','Is_Scale_Ot_Ind','Column'
GO
sp_rename 'dbo.Hg_Schedule.stay_on_day7_until_break','Is_Stay_On_Day7_Until_Break','Column'
GO
sp_rename 'dbo.Hg_Schedule.suppress_daily_guar_for_wkly','Is_Suppress_Daily_Guar_For_Wkly','Column'
GO
sp_rename 'dbo.Hg_Schedule.suppress_mp_waived_msg','Is_Suppress_Mp_Waived_Msg','Column'
GO
sp_rename 'dbo.Hg_Schedule.venue_const_time','Is_Venue_Const_Time','Column'
GO
sp_rename 'dbo.Hg_Schedule.venue_high_time','Is_Venue_High_Time','Column'
GO
sp_rename 'dbo.Hg_Schedule.venue_job_title_day_split','Is_Venue_Job_Title_Day_Split','Column'
GO
sp_rename 'dbo.Hg_Schedule.venue_loading_time','Is_Venue_Loading_Time','Column'
GO
sp_rename 'dbo.Hg_Schedule.venue_maint_costcode_time','Is_Venue_Maint_Costcode_Time','Column'
GO
sp_rename 'dbo.Hg_Schedule.venue_rigging_time','Is_Venue_Rigging_Time','Column'
GO
sp_rename 'dbo.Hg_Schedule.waive_2_of_150','Is_Waive_2_Of_150','Column'
GO
sp_rename 'dbo.Hg_Schedule.weekly_ot','Is_Weekly_Ot','Column'
GO
sp_rename 'dbo.Hg_Schedule.max_basic_hourly_rate','Max_Basic_Hourly_Rate','Column'
GO
sp_rename 'dbo.Hg_Schedule.max_mult_when_ot_cap_reached','Max_Mult_When_Ot_Cap_Reached','Column'
GO
sp_rename 'dbo.Hg_Schedule.min_call_hrs','Min_Call_Hrs','Column'
GO
sp_rename 'dbo.Hg_Schedule.ot_hourly_cap','Ot_Hourly_Cap','Column'
GO
sp_rename 'dbo.Hg_Schedule.prem_cap_day_6','Prem_Cap_Day_6','Column'
GO
sp_rename 'dbo.Hg_Schedule.prem_cap_day_7','Prem_Cap_Day_7','Column'
GO
sp_rename 'dbo.Hg_Schedule.schedule_code','Schedule_Code','Column'
GO
sp_rename 'dbo.Hg_Schedule.idSchedule','Schedule_Id','Column'
GO
sp_rename 'dbo.Hg_Schedule.schedule_name','Schedule_Name','Column'
GO
sp_rename 'dbo.Hg_Schedule.sum_to_total','Sum_To_Total','Column'
GO
sp_rename 'dbo.Hg_Schedule.Timecard_Type_Id','Timecard_Type_Id','Column'
GO
sp_rename 'dbo.Hg_Schedule.idUnionContract','Union_Contract_Id','Column'
GO
sp_rename 'dbo.Hg_Schedule.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Hg_Schedule.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Hg_Schedule.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Hg_Schedule.venue_maint_costcode_value','Venue_Maint_Costcode_Value','Column'
GO
sp_rename 'dbo.Hg_Schedule.weekly_cap','Weekly_Cap','Column'
GO
sp_rename 'dbo.Hg_Schedule_Occupation.am_occ_code','Am_Occ_Code','Column'
GO
sp_rename 'dbo.Hg_Schedule_Occupation.description','Description','Column'
GO
sp_rename 'dbo.Hg_Schedule_Occupation.distant_guarantee_days','Distant_Guarantee_Days','Column'
GO
sp_rename 'dbo.Hg_Schedule_Occupation.distant_guarantee_hours','Distant_Guarantee_Hours','Column'
GO
sp_rename 'dbo.Hg_Schedule_Occupation.guarantee_days','Guarantee_Days','Column'
GO
sp_rename 'dbo.Hg_Schedule_Occupation.guarantee_hours','Guarantee_Hours','Column'
GO
sp_rename 'dbo.Hg_Schedule_Occupation.is_active','Is_Active','Column'
GO
sp_rename 'dbo.Hg_Schedule_Occupation.is_allowed_for_corp','Is_Allowed_For_Corp','Column'
GO
sp_rename 'dbo.Hg_Schedule_Occupation.calc_prod_fee','Is_Calc_Prod_Fee','Column'
GO
sp_rename 'dbo.Hg_Schedule_Occupation.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Hg_Schedule_Occupation.is_executive','Is_Executive','Column'
GO
sp_rename 'dbo.Hg_Schedule_Occupation.is_NYMTF','Is_Nymtf','Column'
GO
sp_rename 'dbo.Hg_Schedule_Occupation.is_talent','Is_Talent','Column'
GO
sp_rename 'dbo.Hg_Schedule_Occupation.occ_code','Occ_Code','Column'
GO
sp_rename 'dbo.Hg_Schedule_Occupation.idSchedule','Schedule_Id','Column'
GO
sp_rename 'dbo.Hg_Schedule_Occupation.idScheduleOccupation','Schedule_Occupation_Id','Column'
GO
sp_rename 'dbo.Hg_Schedule_Occupation.union_occ_code','Union_Occ_Code','Column'
GO
sp_rename 'dbo.Hg_Schedule_Occupation.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Hg_Schedule_Occupation.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Hg_Schedule_Occupation.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Hg_Schedule_Occupation.wcomp_fee_override','Wcomp_Fee_Override','Column'
GO
sp_rename 'dbo.Hg_Schedule_Occupation.wcomp_type_code','Wcomp_Type_Code','Column'
GO
sp_rename 'dbo.Hg_State_Min_Wage.effective_date','Effective_Date','Column'
GO
sp_rename 'dbo.Hg_State_Min_Wage.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Hg_State_Min_Wage.idLocation','Location_Id','Column'
GO
sp_rename 'dbo.Hg_State_Min_Wage.min_wage','Min_Wage','Column'
GO
sp_rename 'dbo.Hg_State_Min_Wage.state_code','State_Code','Column'
GO
sp_rename 'dbo.Hg_State_Min_Wage.idState_min_wage','State_Min_Wage_Id','Column'
GO
sp_rename 'dbo.Hg_State_Min_Wage.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Hg_State_Min_Wage.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Hg_State_Min_Wage.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Hg_Union_Contract.idContract','Contract_Id','Column'
GO
sp_rename 'dbo.Hg_Union_Contract.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Hg_Union_Contract.idUnionContract','Union_Contract_Id','Column'
GO
sp_rename 'dbo.Hg_Union_Contract.idUnionLocal','Union_Local_Id','Column'
GO
sp_rename 'dbo.Hg_Union_Contract.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Hg_Union_Contract.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Hg_Union_Contract.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Hg_Union_Contract_Benefit_Group.idbenefit_group','Benefit_Group_Id','Column'
GO
sp_rename 'dbo.Hg_Union_Contract_Benefit_Group.create_datetime','Created_On','Column'
GO
sp_rename 'dbo.Hg_Union_Contract_Benefit_Group.effective_date','Effective_Date','Column'
GO
sp_rename 'dbo.Hg_Union_Contract_Benefit_Group.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Hg_Union_Contract_Benefit_Group.production_code','Production_Code','Column'
GO
sp_rename 'dbo.Hg_Union_Contract_Benefit_Group.rate_group','Rate_Group','Column'
GO
sp_rename 'dbo.Hg_Union_Contract_Benefit_Group.union_code','Union_Code','Column'
GO
sp_rename 'dbo.Hg_Union_Contract_Benefit_Group.idunion_contract_benefit_group','Union_Contract_Benefit_Group_Id','Column'
GO
sp_rename 'dbo.Hg_Union_Contract_Benefit_Group.idUnionContract','Union_Contract_Id','Column'
GO
sp_rename 'dbo.Hg_Union_Contract_Benefit_Group.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Hg_Union_Contract_Benefit_Group.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Hg_Union_Contract_Benefit_Group.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Hg_Union_Contract_Deduction.calc_by','Calc_By','Column'
GO
sp_rename 'dbo.Hg_Union_Contract_Deduction.calc_on','Calc_On','Column'
GO
sp_rename 'dbo.Hg_Union_Contract_Deduction.calc_rate','Calc_Rate','Column'
GO
sp_rename 'dbo.Hg_Union_Contract_Deduction.cap_check_amt','Cap_Check_Amt','Column'
GO
sp_rename 'dbo.Hg_Union_Contract_Deduction.cap_lifetime_amt','Cap_Lifetime_Amt','Column'
GO
sp_rename 'dbo.Hg_Union_Contract_Deduction.cap_month_amt','Cap_Month_Amt','Column'
GO
sp_rename 'dbo.Hg_Union_Contract_Deduction.cap_work_period_amt','Cap_Work_Period_Amt','Column'
GO
sp_rename 'dbo.Hg_Union_Contract_Deduction.cap_ytd_amt','Cap_Ytd_Amt','Column'
GO
sp_rename 'dbo.Hg_Union_Contract_Deduction.cap_ytd_catchup_amt','Cap_Ytd_Catchup_Amt','Column'
GO
sp_rename 'dbo.Hg_Union_Contract_Deduction.create_datetime','Created_On','Column'
GO
sp_rename 'dbo.Hg_Union_Contract_Deduction.idDeduction_type','Deduction_Type_Id','Column'
GO
sp_rename 'dbo.Hg_Union_Contract_Deduction.effective_date','Effective_Date','Column'
GO
sp_rename 'dbo.Hg_Union_Contract_Deduction.emp_match_amt','Emp_Match_Amt','Column'
GO
sp_rename 'dbo.Hg_Union_Contract_Deduction.emp_match_pct','Emp_Match_Pct','Column'
GO
sp_rename 'dbo.Hg_Union_Contract_Deduction.inactive_reason','Inactive_Reason','Column'
GO
sp_rename 'dbo.Hg_Union_Contract_Deduction.is_active','Is_Active','Column'
GO
sp_rename 'dbo.Hg_Union_Contract_Deduction.is_billable_deduction','Is_Billable_Deduction','Column'
GO
sp_rename 'dbo.Hg_Union_Contract_Deduction.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Hg_Union_Contract_Deduction.is_exclude_hol','Is_Exclude_Hol','Column'
GO
sp_rename 'dbo.Hg_Union_Contract_Deduction.is_exclude_vac','Is_Exclude_Vac','Column'
GO
sp_rename 'dbo.Hg_Union_Contract_Deduction.is_reduce_pensionable_wages','Is_Reduce_Pensionable_Wages','Column'
GO
sp_rename 'dbo.Hg_Union_Contract_Deduction.zero_net','Is_Zero_Net','Column'
GO
sp_rename 'dbo.Hg_Union_Contract_Deduction.net_check_min','Net_Check_Min','Column'
GO
sp_rename 'dbo.Hg_Union_Contract_Deduction.pay_cycle','Pay_Cycle','Column'
GO
sp_rename 'dbo.Hg_Union_Contract_Deduction.idpr_vendor','Pr_Vendor_Id','Column'
GO
sp_rename 'dbo.Hg_Union_Contract_Deduction.priority','Priority','Column'
GO
sp_rename 'dbo.Hg_Union_Contract_Deduction.idunion_contract_deduction','Union_Contract_Deduction_Id','Column'
GO
sp_rename 'dbo.Hg_Union_Contract_Deduction.idUnionContract','Union_Contract_Id','Column'
GO
sp_rename 'dbo.Hg_Union_Contract_Deduction.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Hg_Union_Contract_Deduction.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Hg_Union_Contract_Deduction.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Mpiphp_Qualifying_Period.create_datetime','Created_On','Column'
GO
sp_rename 'dbo.Mpiphp_Qualifying_Period.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Mpiphp_Qualifying_Period.qualifying_period_end_date','Qualifying_Period_End_Date','Column'
GO
sp_rename 'dbo.Mpiphp_Qualifying_Period.qualifying_period_id','Qualifying_Period_Id','Column'
GO
sp_rename 'dbo.Mpiphp_Qualifying_Period.qualifying_period_start_date','Qualifying_Period_Start_Date','Column'
GO
sp_rename 'dbo.Mpiphp_Qualifying_Period.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Mpiphp_Qualifying_Period.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Mpiphp_Qualifying_Period.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Pa_Batch.am_transaction_num','Am_Transaction_Num','Column'
GO
sp_rename 'dbo.Pa_Batch.Batch_Description','Batch_Description','Column'
GO
sp_rename 'dbo.Pa_Batch.idBatch','Batch_Id','Column'
GO
sp_rename 'dbo.Pa_Batch.Batch_Status','Batch_Status','Column'
GO
sp_rename 'dbo.Pa_Batch.Batch_Type','Batch_Type','Column'
GO
sp_rename 'dbo.Pa_Batch.Check_Memo','Check_Memo','Column'
GO
sp_rename 'dbo.Pa_Batch.Check_Pay_Period_Override','Check_Pay_Period_Override','Column'
GO
sp_rename 'dbo.Pa_Batch.idclient_prod_job_num','Client_Prod_Job_Num_Id','Column'
GO
sp_rename 'dbo.Pa_Batch.create_datetime','Created_On','Column'
GO
sp_rename 'dbo.Pa_Batch.default_work_zone','Default_Work_Zone','Column'
GO
sp_rename 'dbo.Pa_Batch.due_date','Due_Date','Column'
GO
sp_rename 'dbo.Pa_Batch.french_hours_day_1','French_Hours_Day_1','Column'
GO
sp_rename 'dbo.Pa_Batch.french_hours_day_2','French_Hours_Day_2','Column'
GO
sp_rename 'dbo.Pa_Batch.french_hours_day_3','French_Hours_Day_3','Column'
GO
sp_rename 'dbo.Pa_Batch.french_hours_day_4','French_Hours_Day_4','Column'
GO
sp_rename 'dbo.Pa_Batch.french_hours_day_5','French_Hours_Day_5','Column'
GO
sp_rename 'dbo.Pa_Batch.french_hours_day_6','French_Hours_Day_6','Column'
GO
sp_rename 'dbo.Pa_Batch.french_hours_day_7','French_Hours_Day_7','Column'
GO
sp_rename 'dbo.Pa_Batch.idInvoice','Invoice_Id','Column'
GO
sp_rename 'dbo.Pa_Batch.idOffice_Invoice','Invoice_Office_Id','Column'
GO
sp_rename 'dbo.Pa_Batch.allow_premium_OT','Is_Allow_Premium_Ot','Column'
GO
sp_rename 'dbo.Pa_Batch.allow_walking_meals','Is_Allow_Walking_Meals','Column'
GO
sp_rename 'dbo.Pa_Batch.is_cfwt_exempt','Is_Cfwt_Exempt','Column'
GO
sp_rename 'dbo.Pa_Batch.default_on_prod','Is_Default_On_Prod','Column'
GO
sp_rename 'dbo.Pa_Batch.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Pa_Batch.is_etc_batch','Is_Etc_Batch','Column'
GO
sp_rename 'dbo.Pa_Batch.ignore_premium_OT','Is_Ignore_Premium_Ot','Column'
GO
sp_rename 'dbo.Pa_Batch.ignore_producers_week','Is_Ignore_Producers_Week','Column'
GO
sp_rename 'dbo.Pa_Batch.Is_Internal_Use','Is_Internal_Use','Column'
GO
sp_rename 'dbo.Pa_Batch.is_reviewed','Is_Reviewed','Column'
GO
sp_rename 'dbo.Pa_Batch.Is_Rxd_From_Client','Is_Rxd_From_Client','Column'
GO
sp_rename 'dbo.Pa_Batch.suppress_reg_pay','Is_Suppress_Reg_Pay','Column'
GO
sp_rename 'dbo.Pa_Batch.travel_at_OT_prem_rate','Is_Travel_At_Ot_Prem_Rate','Column'
GO
sp_rename 'dbo.Pa_Batch.use_french_hours','Is_Use_French_Hours','Column'
GO
sp_rename 'dbo.Pa_Batch.waive_MP','Is_Waive_Mp','Column'
GO
sp_rename 'dbo.Pa_Batch.idLocation','Location_Id','Column'
GO
sp_rename 'dbo.Pa_Batch.idOffice','Office_Id','Column'
GO
sp_rename 'dbo.Pa_Batch.Pay_Date','Pay_Date','Column'
GO
sp_rename 'dbo.Pa_Batch.pre_consol_status','Pre_Consol_Status','Column'
GO
sp_rename 'dbo.Pa_Batch.process_status','Process_Status','Column'
GO
sp_rename 'dbo.Pa_Batch.idProject','Project_Id','Column'
GO
sp_rename 'dbo.Pa_Batch.idProject_location','Project_Location_Id','Column'
GO
sp_rename 'dbo.Pa_Batch.Project_Special_Rule_Id','Project_Special_Rule_Id','Column'
GO
sp_rename 'dbo.Pa_Batch.signatory_account','Signatory_Account','Column'
GO
sp_rename 'dbo.Pa_Batch.signatory_number','Signatory_Number','Column'
GO
sp_rename 'dbo.Pa_Batch.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Pa_Batch.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Pa_Batch.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Pa_Batch.Work_Start_Date','Work_Start_Date','Column'
GO
sp_rename 'dbo.Pa_Batch_Am_Tran.idBatch_am_tran','Batch_Am_Tran_Id','Column'
GO
sp_rename 'dbo.Pa_Batch_Am_Tran.idBatch','Batch_Id','Column'
GO
sp_rename 'dbo.Pa_Batch_Am_Tran.jobno','Job_Number','Column'
GO
sp_rename 'dbo.Pa_Batch_Am_Tran.state','State','Column'
GO
sp_rename 'dbo.Pa_Batch_Am_Tran.transno','Transno','Column'
GO
sp_rename 'dbo.Pa_Batch_Billing.amount','Amount','Column'
GO
sp_rename 'dbo.Pa_Batch_Billing.idbatch_billing','Batch_Billing_Id','Column'
GO
sp_rename 'dbo.Pa_Batch_Billing.idBatch','Batch_Id','Column'
GO
sp_rename 'dbo.Pa_Batch_Billing.calc_by','Calc_By','Column'
GO
sp_rename 'dbo.Pa_Batch_Billing.create_datetime','Created_On','Column'
GO
sp_rename 'dbo.Pa_Batch_Billing.description','Description','Column'
GO
sp_rename 'dbo.Pa_Batch_Billing.idFee_type','Fee_Type_Id','Column'
GO
sp_rename 'dbo.Pa_Batch_Billing.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Pa_Batch_Billing.tk1_val','Tk1_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Billing.tk10_val','Tk10_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Billing.tk2_val','Tk2_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Billing.tk3_val','Tk3_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Billing.tk4_val','Tk4_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Billing.tk5_val','Tk5_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Billing.tk6_val','Tk6_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Billing.tk7_val','Tk7_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Billing.tk8_val','Tk8_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Billing.tk9_val','Tk9_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Billing.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Pa_Batch_Billing.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Pa_Batch_Billing.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Pa_Batch_Deduction.idbatch_deduction','Batch_Deduction_Id','Column'
GO
sp_rename 'dbo.Pa_Batch_Deduction.idBatch','Batch_Id','Column'
GO
sp_rename 'dbo.Pa_Batch_Deduction.calc_by','Calc_By','Column'
GO
sp_rename 'dbo.Pa_Batch_Deduction.calc_rate','Calc_Rate','Column'
GO
sp_rename 'dbo.Pa_Batch_Deduction.create_datetime','Created_On','Column'
GO
sp_rename 'dbo.Pa_Batch_Deduction.deduction_date','Deduction_Date','Column'
GO
sp_rename 'dbo.Pa_Batch_Deduction.idDeduction_type','Deduction_Type_Id','Column'
GO
sp_rename 'dbo.Pa_Batch_Deduction.is_billable_deduction','Is_Billable_Deduction','Column'
GO
sp_rename 'dbo.Pa_Batch_Deduction.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Pa_Batch_Deduction.note','Note','Column'
GO
sp_rename 'dbo.Pa_Batch_Deduction.idpr_vendor','Pr_Vendor_Id','Column'
GO
sp_rename 'dbo.Pa_Batch_Deduction.tk1_val','Tk1_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Deduction.tk10_val','Tk10_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Deduction.tk2_val','Tk2_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Deduction.tk3_val','Tk3_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Deduction.tk4_val','Tk4_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Deduction.tk5_val','Tk5_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Deduction.tk6_val','Tk6_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Deduction.tk7_val','Tk7_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Deduction.tk8_val','Tk8_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Deduction.tk9_val','Tk9_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Deduction.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Pa_Batch_Deduction.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Pa_Batch_Deduction.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Pa_Batch_Defaults.idBatch_defaults','Batch_Defaults_Id','Column'
GO
sp_rename 'dbo.Pa_Batch_Defaults.idBatch','Batch_Id','Column'
GO
sp_rename 'dbo.Pa_Batch_Defaults.crew_call_time','Crew_Call_Time','Column'
GO
sp_rename 'dbo.Pa_Batch_Defaults.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Pa_Batch_Defaults.grace_meal1','Is_Grace_Meal1','Column'
GO
sp_rename 'dbo.Pa_Batch_Defaults.grace_meal2','Is_Grace_Meal2','Column'
GO
sp_rename 'dbo.Pa_Batch_Defaults.grace_wrap','Is_Grace_Wrap','Column'
GO
sp_rename 'dbo.Pa_Batch_Defaults.ndb_flag','Is_Ndb_Flag','Column'
GO
sp_rename 'dbo.Pa_Batch_Defaults.walking_meal','Is_Walking_Meal','Column'
GO
sp_rename 'dbo.Pa_Batch_Defaults.shoot_date','Shoot_Date','Column'
GO
sp_rename 'dbo.Pa_Batch_Defaults.time_in','Time_In','Column'
GO
sp_rename 'dbo.Pa_Batch_Defaults.time_m1_in','Time_M1_In','Column'
GO
sp_rename 'dbo.Pa_Batch_Defaults.time_m1_out','Time_M1_Out','Column'
GO
sp_rename 'dbo.Pa_Batch_Defaults.time_out','Time_Out','Column'
GO
sp_rename 'dbo.Pa_Batch_Defaults.tk1_val','Tk1_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Defaults.tk10_val','Tk10_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Defaults.tk2_val','Tk2_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Defaults.tk3_val','Tk3_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Defaults.tk4_val','Tk4_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Defaults.tk5_val','Tk5_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Defaults.tk6_val','Tk6_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Defaults.tk7_val','Tk7_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Defaults.tk8_val','Tk8_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Defaults.tk9_val','Tk9_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Defaults.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Pa_Batch_Defaults.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Pa_Batch_Defaults.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Pa_Batch_Defaults.work_zone','Work_Zone','Column'
GO
sp_rename 'dbo.Pa_Batch_Expense_Costcode_Mapping.idbatch_expense_costcode_mapping','Batch_Expense_Costcode_Mapping_Id','Column'
GO
sp_rename 'dbo.Pa_Batch_Expense_Costcode_Mapping.idbatch','Batch_Id','Column'
GO
sp_rename 'dbo.Pa_Batch_Expense_Costcode_Mapping.Budget_Type_Id','Budget_Type_Id','Column'
GO
sp_rename 'dbo.Pa_Batch_Expense_Costcode_Mapping.idContract','Contract_Id','Column'
GO
sp_rename 'dbo.Pa_Batch_Expense_Costcode_Mapping.Contract_Type_Id','Contract_Type_Id','Column'
GO
sp_rename 'dbo.Pa_Batch_Expense_Costcode_Mapping.idExpense_Definition','Expense_Definition_Id','Column'
GO
sp_rename 'dbo.Pa_Batch_Expense_Costcode_Mapping.idUnion_jurisdiction','Hire_Location_Id','Column'
GO
sp_rename 'dbo.Pa_Batch_Expense_Costcode_Mapping.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Pa_Batch_Expense_Costcode_Mapping.prod','Is_Prod','Column'
GO
sp_rename 'dbo.Pa_Batch_Expense_Costcode_Mapping.idSchedule','Schedule_Id','Column'
GO
sp_rename 'dbo.Pa_Batch_Expense_Costcode_Mapping.idScheduleOccupation','Schedule_Occupation_Id','Column'
GO
sp_rename 'dbo.Pa_Batch_Expense_Costcode_Mapping.tk1_val','Tk1_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Expense_Costcode_Mapping.tk10_val','Tk10_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Expense_Costcode_Mapping.tk2_val','Tk2_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Expense_Costcode_Mapping.tk3_val','Tk3_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Expense_Costcode_Mapping.tk4_val','Tk4_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Expense_Costcode_Mapping.tk5_val','Tk5_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Expense_Costcode_Mapping.tk6_val','Tk6_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Expense_Costcode_Mapping.tk7_val','Tk7_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Expense_Costcode_Mapping.tk8_val','Tk8_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Expense_Costcode_Mapping.tk9_val','Tk9_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Expense_Costcode_Mapping.idUnionContract','Union_Contract_Id','Column'
GO
sp_rename 'dbo.Pa_Batch_Expense_Costcode_Mapping.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Pa_Batch_Expense_Costcode_Mapping.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Pa_Batch_Expense_Costcode_Mapping.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Pa_Batch_Expense_Costcode_Mapping.work_zone','Work_Zone','Column'
GO
sp_rename 'dbo.Pa_Batch_Fee.amount','Amount','Column'
GO
sp_rename 'dbo.Pa_Batch_Fee.idBatch_fee','Batch_Fee_Id','Column'
GO
sp_rename 'dbo.Pa_Batch_Fee.idBatch','Batch_Id','Column'
GO
sp_rename 'dbo.Pa_Batch_Fee.cap_person_day_invoice_amt','Cap_Person_Day_Invoice_Amt','Column'
GO
sp_rename 'dbo.Pa_Batch_Fee.cap_person_invoice_amt','Cap_Person_Invoice_Amt','Column'
GO
sp_rename 'dbo.Pa_Batch_Fee.cap_person_period_invoice_amt','Cap_Person_Period_Invoice_Amt','Column'
GO
sp_rename 'dbo.Pa_Batch_Fee.cap_total_invoice_amt','Cap_Total_Invoice_Amt','Column'
GO
sp_rename 'dbo.Pa_Batch_Fee.create_datetime','Created_On','Column'
GO
sp_rename 'dbo.Pa_Batch_Fee.idFee_type','Fee_Type_Id','Column'
GO
sp_rename 'dbo.Pa_Batch_Fee.is_default','Is_Default','Column'
GO
sp_rename 'dbo.Pa_Batch_Fee.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Pa_Batch_Fee.is_flat_fee_for_batch','Is_Flat_Fee_For_Batch','Column'
GO
sp_rename 'dbo.Pa_Batch_Fee.min_invoice_amt','Min_Invoice_Amt','Column'
GO
sp_rename 'dbo.Pa_Batch_Fee.min_person_day_invoice_amt','Min_Person_Day_Invoice_Amt','Column'
GO
sp_rename 'dbo.Pa_Batch_Fee.min_person_invoice_amt','Min_Person_Invoice_Amt','Column'
GO
sp_rename 'dbo.Pa_Batch_Fee.min_person_period_invoice_amt','Min_Person_Period_Invoice_Amt','Column'
GO
sp_rename 'dbo.Pa_Batch_Fee.rate','Rate','Column'
GO
sp_rename 'dbo.Pa_Batch_Fee.tk1_val','Tk1_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Fee.tk10_val','Tk10_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Fee.tk2_val','Tk2_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Fee.tk3_val','Tk3_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Fee.tk4_val','Tk4_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Fee.tk5_val','Tk5_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Fee.tk6_val','Tk6_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Fee.tk7_val','Tk7_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Fee.tk8_val','Tk8_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Fee.tk9_val','Tk9_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Fee.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Pa_Batch_Fee.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Pa_Batch_Fee.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Pa_Batch_Gross_Costcode_Mapping.idbatch_gross_costcode_mapping','Batch_Gross_Costcode_Mapping_Id','Column'
GO
sp_rename 'dbo.Pa_Batch_Gross_Costcode_Mapping.idbatch','Batch_Id','Column'
GO
sp_rename 'dbo.Pa_Batch_Gross_Costcode_Mapping.idContract','Contract_Id','Column'
GO
sp_rename 'dbo.Pa_Batch_Gross_Costcode_Mapping.day_number','Day_Number','Column'
GO
sp_rename 'dbo.Pa_Batch_Gross_Costcode_Mapping.day_of_week','Day_Of_Week','Column'
GO
sp_rename 'dbo.Pa_Batch_Gross_Costcode_Mapping.g_Mult','G_Mult','Column'
GO
sp_rename 'dbo.Pa_Batch_Gross_Costcode_Mapping.htg_pay_code','Htg_Pay_Code','Column'
GO
sp_rename 'dbo.Pa_Batch_Gross_Costcode_Mapping.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Pa_Batch_Gross_Costcode_Mapping.not_null_count','Not_Null_Count','Column'
GO
sp_rename 'dbo.Pa_Batch_Gross_Costcode_Mapping.idSchedule','Schedule_Id','Column'
GO
sp_rename 'dbo.Pa_Batch_Gross_Costcode_Mapping.idScheduleOccupation','Schedule_Occupation_Id','Column'
GO
sp_rename 'dbo.Pa_Batch_Gross_Costcode_Mapping.tk1_val','Tk1_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Gross_Costcode_Mapping.tk10_val','Tk10_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Gross_Costcode_Mapping.tk2_val','Tk2_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Gross_Costcode_Mapping.tk3_val','Tk3_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Gross_Costcode_Mapping.tk4_val','Tk4_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Gross_Costcode_Mapping.tk5_val','Tk5_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Gross_Costcode_Mapping.tk6_val','Tk6_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Gross_Costcode_Mapping.tk7_val','Tk7_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Gross_Costcode_Mapping.tk8_val','Tk8_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Gross_Costcode_Mapping.tk9_val','Tk9_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Gross_Costcode_Mapping.idUnionContract','Union_Contract_Id','Column'
GO
sp_rename 'dbo.Pa_Batch_Gross_Costcode_Mapping.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Pa_Batch_Gross_Costcode_Mapping.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Pa_Batch_Gross_Costcode_Mapping.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Pa_Batch_Other_Pay_Costcode_Mapping.idbatch','Batch_Id','Column'
GO
sp_rename 'dbo.Pa_Batch_Other_Pay_Costcode_Mapping.idbatch_other_pay_costcode_mapping','Batch_Other_Pay_Costcode_Mapping_Id','Column'
GO
sp_rename 'dbo.Pa_Batch_Other_Pay_Costcode_Mapping.Budget_Type_Id','Budget_Type_Id','Column'
GO
sp_rename 'dbo.Pa_Batch_Other_Pay_Costcode_Mapping.idContract','Contract_Id','Column'
GO
sp_rename 'dbo.Pa_Batch_Other_Pay_Costcode_Mapping.Contract_Type_Id','Contract_Type_Id','Column'
GO
sp_rename 'dbo.Pa_Batch_Other_Pay_Costcode_Mapping.effective_date','Effective_Date','Column'
GO
sp_rename 'dbo.Pa_Batch_Other_Pay_Costcode_Mapping.idUnion_jurisdiction','Hire_Location_Id','Column'
GO
sp_rename 'dbo.Pa_Batch_Other_Pay_Costcode_Mapping.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Pa_Batch_Other_Pay_Costcode_Mapping.prod','Is_Prod','Column'
GO
sp_rename 'dbo.Pa_Batch_Other_Pay_Costcode_Mapping.idother_pay_definition','Other_Pay_Definition_Id','Column'
GO
sp_rename 'dbo.Pa_Batch_Other_Pay_Costcode_Mapping.idSchedule','Schedule_Id','Column'
GO
sp_rename 'dbo.Pa_Batch_Other_Pay_Costcode_Mapping.idScheduleOccupation','Schedule_Occupation_Id','Column'
GO
sp_rename 'dbo.Pa_Batch_Other_Pay_Costcode_Mapping.tk1_val','Tk1_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Other_Pay_Costcode_Mapping.tk10_val','Tk10_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Other_Pay_Costcode_Mapping.tk2_val','Tk2_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Other_Pay_Costcode_Mapping.tk3_val','Tk3_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Other_Pay_Costcode_Mapping.tk4_val','Tk4_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Other_Pay_Costcode_Mapping.tk5_val','Tk5_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Other_Pay_Costcode_Mapping.tk6_val','Tk6_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Other_Pay_Costcode_Mapping.tk7_val','Tk7_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Other_Pay_Costcode_Mapping.tk8_val','Tk8_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Other_Pay_Costcode_Mapping.tk9_val','Tk9_Val','Column'
GO
sp_rename 'dbo.Pa_Batch_Other_Pay_Costcode_Mapping.idUnionContract','Union_Contract_Id','Column'
GO
sp_rename 'dbo.Pa_Batch_Other_Pay_Costcode_Mapping.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Pa_Batch_Other_Pay_Costcode_Mapping.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Pa_Batch_Other_Pay_Costcode_Mapping.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Pa_Batch_Other_Pay_Costcode_Mapping.work_zone','Work_Zone','Column'
GO
sp_rename 'dbo.Pr_Deduction_Class.create_datetime','Created_On','Column'
GO
sp_rename 'dbo.Pr_Deduction_Class.iddeduction_class','Deduction_Class_Id','Column'
GO
sp_rename 'dbo.Pr_Deduction_Class.description','Description','Column'
GO
sp_rename 'dbo.Pr_Deduction_Class.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Pr_Deduction_Class.symmetry_tax_id','Symmetry_Tax_Id','Column'
GO
sp_rename 'dbo.Pr_Deduction_Class.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Pr_Deduction_Class.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Pr_Deduction_Class.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Pr_Deduction_Limit.create_datetime','Created_On','Column'
GO
sp_rename 'dbo.Pr_Deduction_Limit.iddeduction_limit','Deduction_Limit_Id','Column'
GO
sp_rename 'dbo.Pr_Deduction_Limit.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Pr_Deduction_Limit.min_age_for_top_up','Min_Age_For_Top_Up','Column'
GO
sp_rename 'dbo.Pr_Deduction_Limit.symmetry_tax_id','Symmetry_Tax_Id','Column'
GO
sp_rename 'dbo.Pr_Deduction_Limit.top_up_limit','Top_Up_Limit','Column'
GO
sp_rename 'dbo.Pr_Deduction_Limit.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Pr_Deduction_Limit.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Pr_Deduction_Limit.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Pr_Deduction_Limit.year','Year','Column'
GO
sp_rename 'dbo.Pr_Deduction_Limit.ytd_limit','Ytd_Limit','Column'
GO
sp_rename 'dbo.Pr_Deduction_Type.calc_by','Calc_By','Column'
GO
sp_rename 'dbo.Pr_Deduction_Type.calc_on','Calc_On','Column'
GO
sp_rename 'dbo.Pr_Deduction_Type.calc_rate','Calc_Rate','Column'
GO
sp_rename 'dbo.Pr_Deduction_Type.cap_check_amt','Cap_Check_Amt','Column'
GO
sp_rename 'dbo.Pr_Deduction_Type.cap_lifetime_amt','Cap_Lifetime_Amt','Column'
GO
sp_rename 'dbo.Pr_Deduction_Type.cap_month_amt','Cap_Month_Amt','Column'
GO
sp_rename 'dbo.Pr_Deduction_Type.cap_work_period_amt','Cap_Work_Period_Amt','Column'
GO
sp_rename 'dbo.Pr_Deduction_Type.cap_ytd_amt','Cap_Ytd_Amt','Column'
GO
sp_rename 'dbo.Pr_Deduction_Type.create_datetime','Created_On','Column'
GO
sp_rename 'dbo.Pr_Deduction_Type.iddeduction_class','Deduction_Class_Id','Column'
GO
sp_rename 'dbo.Pr_Deduction_Type.deduction_limit','Deduction_Limit','Column'
GO
sp_rename 'dbo.Pr_Deduction_Type.deduction_type','Deduction_Type','Column'
GO
sp_rename 'dbo.Pr_Deduction_Type.idDeduction_type','Deduction_Type_Id','Column'
GO
sp_rename 'dbo.Pr_Deduction_Type.description','Description','Column'
GO
sp_rename 'dbo.Pr_Deduction_Type.gl_acct','Gl_Acct','Column'
GO
sp_rename 'dbo.Pr_Deduction_Type.is_allow_for_batch','Is_Allow_For_Batch','Column'
GO
sp_rename 'dbo.Pr_Deduction_Type.is_allow_for_tc','Is_Allow_For_Tc','Column'
GO
sp_rename 'dbo.Pr_Deduction_Type.is_billable_deduction','Is_Billable_Deduction','Column'
GO
sp_rename 'dbo.Pr_Deduction_Type.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Pr_Deduction_Type.is_dga_ee_pension','Is_Dga_Ee_Pension','Column'
GO
sp_rename 'dbo.Pr_Deduction_Type.is_restrict_to_client','Is_Restrict_To_Client','Column'
GO
sp_rename 'dbo.Pr_Deduction_Type.is_union_deduction','Is_Union_Deduction','Column'
GO
sp_rename 'dbo.Pr_Deduction_Type.short_description','Short_Description','Column'
GO
sp_rename 'dbo.Pr_Deduction_Type.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Pr_Deduction_Type.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Pr_Deduction_Type.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Pr_Deduction_Type.w2_code','W2_Code','Column'
GO
sp_rename 'dbo.Pr_Futa_Credit_Reduction.create_datetime','Created_On','Column'
GO
sp_rename 'dbo.Pr_Futa_Credit_Reduction.effective_date','Effective_Date','Column'
GO
sp_rename 'dbo.Pr_Futa_Credit_Reduction.idfuta_credit_reduction','Futa_Credit_Reduction_Id','Column'
GO
sp_rename 'dbo.Pr_Futa_Credit_Reduction.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Pr_Futa_Credit_Reduction.rate','Rate','Column'
GO
sp_rename 'dbo.Pr_Futa_Credit_Reduction.state','State','Column'
GO
sp_rename 'dbo.Pr_Futa_Credit_Reduction.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Pr_Futa_Credit_Reduction.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Pr_Futa_Credit_Reduction.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Pr_Futa_Credit_Reduction.year','Year','Column'
GO
sp_rename 'dbo.Pr_Futa_Credit_Reduction_Billing.create_datetime','Created_On','Column'
GO
sp_rename 'dbo.Pr_Futa_Credit_Reduction_Billing.effective_date','Effective_Date','Column'
GO
sp_rename 'dbo.Pr_Futa_Credit_Reduction_Billing.idfuta_credit_reduction_billing','Futa_Credit_Reduction_Billing_Id','Column'
GO
sp_rename 'dbo.Pr_Futa_Credit_Reduction_Billing.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Pr_Futa_Credit_Reduction_Billing.rate','Rate','Column'
GO
sp_rename 'dbo.Pr_Futa_Credit_Reduction_Billing.state','State','Column'
GO
sp_rename 'dbo.Pr_Futa_Credit_Reduction_Billing.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Pr_Futa_Credit_Reduction_Billing.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Pr_Futa_Credit_Reduction_Billing.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Pr_Futa_Credit_Reduction_Billing.year','Year','Column'
GO
sp_rename 'dbo.Pr_Garnishment_Type.Garnishment_Type','Garnishment_Type','Column'
GO
sp_rename 'dbo.Pr_Garnishment_Type.Garnishment_Type_Description','Garnishment_Type_Description','Column'
GO
sp_rename 'dbo.Pr_Garnishment_Type.Garnishment_Type_Id','Garnishment_Type_Id','Column'
GO
sp_rename 'dbo.Pr_Garnishment_Type.gl_acct','Gl_Acct','Column'
GO
sp_rename 'dbo.Pr_Garnishment_Type.Is_Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Pr_Garnishment_Type.Update_Count','Update_Count','Column'
GO
sp_rename 'dbo.Pr_Garnishment_Type.Updated_By','Updated_By','Column'
GO
sp_rename 'dbo.Pr_Garnishment_Type.Updated_On','Updated_On','Column'
GO
sp_rename 'dbo.Pr_Garnishment_Type.Value_Number','Value_Number','Column'
GO
sp_rename 'dbo.Pr_Gl_Acct.description','Description','Column'
GO
sp_rename 'dbo.Pr_Gl_Acct.ideor','Eor_Id','Column'
GO
sp_rename 'dbo.Pr_Gl_Acct.gl_acct','Gl_Acct','Column'
GO
sp_rename 'dbo.Pr_Gl_Acct.idglacct','Glacct_Id','Column'
GO
sp_rename 'dbo.Pr_Gl_Acct.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Pr_Gl_Acct.idoverhead_type','Overhead_Type_Id','Column'
GO
sp_rename 'dbo.Pr_Gl_Acct.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Pr_Gl_Acct.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Pr_Gl_Acct.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Pr_Invoice.create_datetime','Created_On','Column'
GO
sp_rename 'dbo.Pr_Invoice.idInvoice_group','Invoice_Group_Id','Column'
GO
sp_rename 'dbo.Pr_Invoice.idInvoice','Invoice_Id','Column'
GO
sp_rename 'dbo.Pr_Invoice.invoice_num','Invoice_Num','Column'
GO
sp_rename 'dbo.Pr_Invoice.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Pr_Invoice.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Pr_Invoice.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Pr_Invoice.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Pr_Invoice_Group.idBank_dd','Bank_Dd_Id','Column'
GO
sp_rename 'dbo.Pr_Invoice_Group.idBank','Bank_Id','Column'
GO
sp_rename 'dbo.Pr_Invoice_Group.idClient','Client_Id','Column'
GO
sp_rename 'dbo.Pr_Invoice_Group.create_datetime','Created_On','Column'
GO
sp_rename 'dbo.Pr_Invoice_Group.due_date','Due_Date','Column'
GO
sp_rename 'dbo.Pr_Invoice_Group.ideor','Eor_Id','Column'
GO
sp_rename 'dbo.Pr_Invoice_Group.finalized_date','Finalized_Date','Column'
GO
sp_rename 'dbo.Pr_Invoice_Group.idInvoice_group','Invoice_Group_Id','Column'
GO
sp_rename 'dbo.Pr_Invoice_Group.idOffice_Invoice','Invoice_Office_Id','Column'
GO
sp_rename 'dbo.Pr_Invoice_Group.is_adjusted_pre_close_w2','Is_Adjusted_Pre_Close_W2','Column'
GO
sp_rename 'dbo.Pr_Invoice_Group.is_check_numbers_assigned','Is_Check_Numbers_Assigned','Column'
GO
sp_rename 'dbo.Pr_Invoice_Group.is_check_reissue','Is_Check_Reissue','Column'
GO
sp_rename 'dbo.Pr_Invoice_Group.is_checks_printed','Is_Checks_Printed','Column'
GO
sp_rename 'dbo.Pr_Invoice_Group.is_dd_created','Is_Dd_Created','Column'
GO
sp_rename 'dbo.Pr_Invoice_Group.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Pr_Invoice_Group.is_error','Is_Error','Column'
GO
sp_rename 'dbo.Pr_Invoice_Group.is_executive_pay','Is_Executive_Pay','Column'
GO
sp_rename 'dbo.Pr_Invoice_Group.is_finalized','Is_Finalized','Column'
GO
sp_rename 'dbo.Pr_Invoice_Group.is_gtn_ran','Is_Gtn_Ran','Column'
GO
sp_rename 'dbo.Pr_Invoice_Group.is_on_hold','Is_On_Hold','Column'
GO
sp_rename 'dbo.Pr_Invoice_Group.is_prior_year_w2','Is_Prior_Year_W2','Column'
GO
sp_rename 'dbo.Pr_Invoice_Group.is_sent_to_accounting','Is_Sent_To_Accounting','Column'
GO
sp_rename 'dbo.Pr_Invoice_Group.idOffice','Office_Id','Column'
GO
sp_rename 'dbo.Pr_Invoice_Group.pay_date','Pay_Date','Column'
GO
sp_rename 'dbo.Pr_Invoice_Group.pay_period_a','Pay_Period_A','Column'
GO
sp_rename 'dbo.Pr_Invoice_Group.pay_period_bw','Pay_Period_Bw','Column'
GO
sp_rename 'dbo.Pr_Invoice_Group.pay_period_d','Pay_Period_D','Column'
GO
sp_rename 'dbo.Pr_Invoice_Group.pay_period_m','Pay_Period_M','Column'
GO
sp_rename 'dbo.Pr_Invoice_Group.pay_period_q','Pay_Period_Q','Column'
GO
sp_rename 'dbo.Pr_Invoice_Group.pay_period_sa','Pay_Period_Sa','Column'
GO
sp_rename 'dbo.Pr_Invoice_Group.pay_period_sm','Pay_Period_Sm','Column'
GO
sp_rename 'dbo.Pr_Invoice_Group.pay_period_w','Pay_Period_W','Column'
GO
sp_rename 'dbo.Pr_Invoice_Group.idProject','Project_Id','Column'
GO
sp_rename 'dbo.Pr_Invoice_Group.status','Status','Column'
GO
sp_rename 'dbo.Pr_Invoice_Group.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Pr_Invoice_Group.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Pr_Invoice_Group.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Pr_Invoice_Group.idwc_group','Wc_Group_Id','Column'
GO
sp_rename 'dbo.Pr_Invoice_Messages.create_user','Created_By','Column'
GO
sp_rename 'dbo.Pr_Invoice_Messages.create_datetime','Created_On','Column'
GO
sp_rename 'dbo.Pr_Invoice_Messages.Invoice_Group_Id','Invoice_Group_Id','Column'
GO
sp_rename 'dbo.Pr_Invoice_Messages.idInvoice','Invoice_Id','Column'
GO
sp_rename 'dbo.Pr_Invoice_Messages.idInvoice_messages','Invoice_Messages_Id','Column'
GO
sp_rename 'dbo.Pr_Invoice_Messages.idInvoice_sheet','Invoice_Sheet_Id','Column'
GO
sp_rename 'dbo.Pr_Invoice_Messages.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Pr_Invoice_Messages.message','Message','Column'
GO
sp_rename 'dbo.Pr_Invoice_Messages.type','Message_Type','Column'
GO
sp_rename 'dbo.Pr_Invoice_Sheet.create_datetime','Created_On','Column'
GO
sp_rename 'dbo.Pr_Invoice_Sheet.ideor_employee','Eor_Employee_Id','Column'
GO
sp_rename 'dbo.Pr_Invoice_Sheet.idInvoice','Invoice_Id','Column'
GO
sp_rename 'dbo.Pr_Invoice_Sheet.idInvoice_sheet','Invoice_Sheet_Id','Column'
GO
sp_rename 'dbo.Pr_Invoice_Sheet.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Pr_Invoice_Sheet.is_error','Is_Error','Column'
GO
sp_rename 'dbo.Pr_Invoice_Sheet.pay_date','Pay_Date','Column'
GO
sp_rename 'dbo.Pr_Invoice_Sheet.pay_year','Pay_Year','Column'
GO
sp_rename 'dbo.Pr_Invoice_Sheet.pay_year_month','Pay_Year_Month','Column'
GO
sp_rename 'dbo.Pr_Invoice_Sheet.idproject_employee','Project_Employee_Id','Column'
GO
sp_rename 'dbo.Pr_Invoice_Sheet.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Pr_Invoice_Sheet.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Pr_Invoice_Sheet.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Pr_Pay_Type.create_datetime','Created_On','Column'
GO
sp_rename 'dbo.Pr_Pay_Type.description','Description','Column'
GO
sp_rename 'dbo.Pr_Pay_Type.exp_mask','Exp_Mask','Column'
GO
sp_rename 'dbo.Pr_Pay_Type.exp_mask_corp','Exp_Mask_Corp','Column'
GO
sp_rename 'dbo.Pr_Pay_Type.is_artist','Is_Artist','Column'
GO
sp_rename 'dbo.Pr_Pay_Type.is_commissionable','Is_Commissionable','Column'
GO
sp_rename 'dbo.Pr_Pay_Type.is_compable','Is_Compable','Column'
GO
sp_rename 'dbo.Pr_Pay_Type.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Pr_Pay_Type.is_expense','Is_Expense','Column'
GO
sp_rename 'dbo.Pr_Pay_Type.is_feesable','Is_Feesable','Column'
GO
sp_rename 'dbo.Pr_Pay_Type.is_fringeable','Is_Fringeable','Column'
GO
sp_rename 'dbo.Pr_Pay_Type.is_holiday','Is_Holiday','Column'
GO
sp_rename 'dbo.Pr_Pay_Type.is_misc','Is_Misc','Column'
GO
sp_rename 'dbo.Pr_Pay_Type.is_multiple','Is_Multiple','Column'
GO
sp_rename 'dbo.Pr_Pay_Type.is_session','Is_Other_Pay','Column'
GO
sp_rename 'dbo.Pr_Pay_Type.is_overtime_pay','Is_Overtime_Pay','Column'
GO
sp_rename 'dbo.Pr_Pay_Type.is_regular_pay','Is_Regular_Pay','Column'
GO
sp_rename 'dbo.Pr_Pay_Type.is_show_hours','Is_Show_Hours','Column'
GO
sp_rename 'dbo.Pr_Pay_Type.is_show_location','Is_Show_Location','Column'
GO
sp_rename 'dbo.Pr_Pay_Type.is_sicktime_accrual','Is_Sicktime_Accrual','Column'
GO
sp_rename 'dbo.Pr_Pay_Type.is_supplemental_pay','Is_Supplemental_Pay','Column'
GO
sp_rename 'dbo.Pr_Pay_Type.is_taxable','Is_Taxable','Column'
GO
sp_rename 'dbo.Pr_Pay_Type.is_usage','Is_Usage','Column'
GO
sp_rename 'dbo.Pr_Pay_Type.is_vacation','Is_Vacation','Column'
GO
sp_rename 'dbo.Pr_Pay_Type.pay_type','Pay_Type','Column'
GO
sp_rename 'dbo.Pr_Pay_Type.idPay_type','Pay_Type_Id','Column'
GO
sp_rename 'dbo.Pr_Pay_Type.rev_mask','Rev_Mask','Column'
GO
sp_rename 'dbo.Pr_Pay_Type.rev_mask_corp','Rev_Mask_Corp','Column'
GO
sp_rename 'dbo.Pr_Pay_Type.scale','Scale','Column'
GO
sp_rename 'dbo.Pr_Pay_Type.sort_order','Sort_Order','Column'
GO
sp_rename 'dbo.Pr_Pay_Type.status','Status','Column'
GO
sp_rename 'dbo.Pr_Pay_Type.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Pr_Pay_Type.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Pr_Pay_Type.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Pr_Pay_Type_Fee_Class.create_datetime','Created_On','Column'
GO
sp_rename 'dbo.Pr_Pay_Type_Fee_Class.fee_class','Fee_Class','Column'
GO
sp_rename 'dbo.Pr_Pay_Type_Fee_Class.idFee_class','Fee_Class_Id','Column'
GO
sp_rename 'dbo.Pr_Pay_Type_Fee_Class.is_active','Is_Active','Column'
GO
sp_rename 'dbo.Pr_Pay_Type_Fee_Class.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Pr_Pay_Type_Fee_Class.idPay_type_fee_class','Pay_Type_Fee_Class_Id','Column'
GO
sp_rename 'dbo.Pr_Pay_Type_Fee_Class.idPay_type','Pay_Type_Id','Column'
GO
sp_rename 'dbo.Pr_Pay_Type_Fee_Class.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Pr_Pay_Type_Fee_Class.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Pr_Pay_Type_Fee_Class.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Pr_Tax_Non_Symmetry.calc_by','Calc_By','Column'
GO
sp_rename 'dbo.Pr_Tax_Non_Symmetry.calc_on','Calc_On','Column'
GO
sp_rename 'dbo.Pr_Tax_Non_Symmetry.country','Country','Column'
GO
sp_rename 'dbo.Pr_Tax_Non_Symmetry.effective_date','Effective_Date','Column'
GO
sp_rename 'dbo.Pr_Tax_Non_Symmetry.idemployee_type','Employee_Type_Id','Column'
GO
sp_rename 'dbo.Pr_Tax_Non_Symmetry.exclude_wcomp_type_code','Exclude_Wcomp_Type_Code','Column'
GO
sp_rename 'dbo.Pr_Tax_Non_Symmetry.is_active','Is_Active','Column'
GO
sp_rename 'dbo.Pr_Tax_Non_Symmetry.is_all_employee_types_except_corps','Is_All_Employee_Types_Except_Corps','Column'
GO
sp_rename 'dbo.Pr_Tax_Non_Symmetry.is_based_on_location','Is_Based_On_Location','Column'
GO
sp_rename 'dbo.Pr_Tax_Non_Symmetry.is_billing_tax','Is_Billing_Tax','Column'
GO
sp_rename 'dbo.Pr_Tax_Non_Symmetry.is_credit_FWT','Is_Credit_Fwt','Column'
GO
sp_rename 'dbo.Pr_Tax_Non_Symmetry.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Pr_Tax_Non_Symmetry.is_eor_tax','Is_Eor_Tax','Column'
GO
sp_rename 'dbo.Pr_Tax_Non_Symmetry.is_exclude_client','Is_Exclude_Client','Column'
GO
sp_rename 'dbo.Pr_Tax_Non_Symmetry.is_flat','Is_Flat','Column'
GO
sp_rename 'dbo.Pr_Tax_Non_Symmetry.is_replace_other_local_tax','Is_Replace_Other_Local_Tax','Column'
GO
sp_rename 'dbo.Pr_Tax_Non_Symmetry.state','State','Column'
GO
sp_rename 'dbo.Pr_Tax_Non_Symmetry.idtax_non_symmetry','Tax_Non_Symmetry_Id','Column'
GO
sp_rename 'dbo.Pr_Tax_Non_Symmetry.tax_rate','Tax_Rate','Column'
GO
sp_rename 'dbo.Pr_Tax_Non_Symmetry.idTax_type','Tax_Type_Id','Column'
GO
sp_rename 'dbo.Pr_Tax_Non_Symmetry.idTax_type_to_replace','Tax_Type_To_Replace_Id','Column'
GO
sp_rename 'dbo.Pr_Tax_Non_Symmetry.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Pr_Tax_Non_Symmetry.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Pr_Tax_Non_Symmetry.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Pr_Tax_Non_Symmetry.wage_base_a','Wage_Base_A','Column'
GO
sp_rename 'dbo.Pr_Tax_Non_Symmetry.wage_base_bw','Wage_Base_Bw','Column'
GO
sp_rename 'dbo.Pr_Tax_Non_Symmetry.wage_base_d','Wage_Base_D','Column'
GO
sp_rename 'dbo.Pr_Tax_Non_Symmetry.wage_base_m','Wage_Base_M','Column'
GO
sp_rename 'dbo.Pr_Tax_Non_Symmetry.wage_base_q','Wage_Base_Q','Column'
GO
sp_rename 'dbo.Pr_Tax_Non_Symmetry.wage_base_sa','Wage_Base_Sa','Column'
GO
sp_rename 'dbo.Pr_Tax_Non_Symmetry.wage_base_sm','Wage_Base_Sm','Column'
GO
sp_rename 'dbo.Pr_Tax_Non_Symmetry.wage_base_w','Wage_Base_W','Column'
GO
sp_rename 'dbo.Pr_Tax_Non_Symmetry.wage_min_a','Wage_Min_A','Column'
GO
sp_rename 'dbo.Pr_Tax_Non_Symmetry.wage_min_bw','Wage_Min_Bw','Column'
GO
sp_rename 'dbo.Pr_Tax_Non_Symmetry.wage_min_d','Wage_Min_D','Column'
GO
sp_rename 'dbo.Pr_Tax_Non_Symmetry.wage_min_m','Wage_Min_M','Column'
GO
sp_rename 'dbo.Pr_Tax_Non_Symmetry.wage_min_q','Wage_Min_Q','Column'
GO
sp_rename 'dbo.Pr_Tax_Non_Symmetry.wage_min_sa','Wage_Min_Sa','Column'
GO
sp_rename 'dbo.Pr_Tax_Non_Symmetry.wage_min_sm','Wage_Min_Sm','Column'
GO
sp_rename 'dbo.Pr_Tax_Non_Symmetry.wage_min_w','Wage_Min_W','Column'
GO
sp_rename 'dbo.Pr_Tax_Non_Symmetry.wcomp_type_code','Wcomp_Type_Code','Column'
GO
sp_rename 'dbo.Pr_Tax_Non_Symmetry_Client.idclient','Client_Id','Column'
GO
sp_rename 'dbo.Pr_Tax_Non_Symmetry_Client.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Pr_Tax_Non_Symmetry_Client.idtax_non_symmetry_client','Tax_Non_Symmetry_Client_Id','Column'
GO
sp_rename 'dbo.Pr_Tax_Non_Symmetry_Client.idtax_non_symmetry','Tax_Non_Symmetry_Id','Column'
GO
sp_rename 'dbo.Pr_Tax_Non_Symmetry_Client.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Pr_Tax_Non_Symmetry_Client.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Pr_Tax_Non_Symmetry_Client.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Pr_Tax_Non_Symmetry_Location.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Pr_Tax_Non_Symmetry_Location.idLocation','Location_Id','Column'
GO
sp_rename 'dbo.Pr_Tax_Non_Symmetry_Location.location_level','Location_Level','Column'
GO
sp_rename 'dbo.Pr_Tax_Non_Symmetry_Location.idtax_non_symmetry','Tax_Non_Symmetry_Id','Column'
GO
sp_rename 'dbo.Pr_Tax_Non_Symmetry_Location.idtax_non_symmetry_location','Tax_Non_Symmetry_Location_Id','Column'
GO
sp_rename 'dbo.Pr_Tax_Non_Symmetry_Location.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Pr_Tax_Non_Symmetry_Location.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Pr_Tax_Non_Symmetry_Location.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Pr_Tax_Payment.amount','Amount','Column'
GO
sp_rename 'dbo.Pr_Tax_Payment.idBank','Bank_Id','Column'
GO
sp_rename 'dbo.Pr_Tax_Payment.check_date','Check_Date','Column'
GO
sp_rename 'dbo.Pr_Tax_Payment.check_number','Check_Number','Column'
GO
sp_rename 'dbo.Pr_Tax_Payment.check_type','Check_Type','Column'
GO
sp_rename 'dbo.Pr_Tax_Payment.ideor','Eor_Id','Column'
GO
sp_rename 'dbo.Pr_Tax_Payment.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Pr_Tax_Payment.sent_to_gl','Is_Sent_To_Gl','Column'
GO
sp_rename 'dbo.Pr_Tax_Payment.liability_date','Liability_Date','Column'
GO
sp_rename 'dbo.Pr_Tax_Payment.payment_comment','Payment_Comment','Column'
GO
sp_rename 'dbo.Pr_Tax_Payment.pmt_year_month','Pmt_Year_Month','Column'
GO
sp_rename 'dbo.Pr_Tax_Payment.idtax_payment','Tax_Payment_Id','Column'
GO
sp_rename 'dbo.Pr_Tax_Payment.idTax_type','Tax_Type_Id','Column'
GO
sp_rename 'dbo.Pr_Tax_Payment.tax_year_month','Tax_Year_Month','Column'
GO
sp_rename 'dbo.Pr_Tax_Payment.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Pr_Tax_Payment.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Pr_Tax_Payment.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Pr_Tax_States.Created_On','Created_On','Column'
GO
sp_rename 'dbo.Pr_Tax_States.Is_Default_Fed_W4','Is_Default_Fed_W4','Column'
GO
sp_rename 'dbo.Pr_Tax_States.Is_Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Pr_Tax_States.Pr_Tax_States_Id','Pr_Tax_States_Id','Column'
GO
sp_rename 'dbo.Pr_Tax_States.State_Code','State_Code','Column'
GO
sp_rename 'dbo.Pr_Tax_States.State_Name','State_Name','Column'
GO
sp_rename 'dbo.Pr_Tax_States.state_num','State_Num','Column'
GO
sp_rename 'dbo.Pr_Tax_States.Updated_By','Updated_By','Column'
GO
sp_rename 'dbo.Pr_Tax_States.Updated_On','Updated_On','Column'
GO
sp_rename 'dbo.Pr_Tax_States_Non_Res_Cert.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Pr_Tax_States_Non_Res_Cert.res_state','Res_State','Column'
GO
sp_rename 'dbo.Pr_Tax_States_Non_Res_Cert.idtax_state_non_res_cert','Tax_State_Non_Res_Cert_Id','Column'
GO
sp_rename 'dbo.Pr_Tax_States_Non_Res_Cert.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Pr_Tax_States_Non_Res_Cert.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Pr_Tax_States_Non_Res_Cert.work_state','Work_State','Column'
GO
sp_rename 'dbo.Pr_Tax_Type.create_datetime','Created_On','Column'
GO
sp_rename 'dbo.Pr_Tax_Type.description','Description','Column'
GO
sp_rename 'dbo.Pr_Tax_Type.exp_gl_acct','Exp_Gl_Acct','Column'
GO
sp_rename 'dbo.Pr_Tax_Type.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Pr_Tax_Type.is_employer','Is_Employer','Column'
GO
sp_rename 'dbo.Pr_Tax_Type.exclude_billing','Is_Exclude_Billing','Column'
GO
sp_rename 'dbo.Pr_Tax_Type.exclude_eor','Is_Exclude_Eor','Column'
GO
sp_rename 'dbo.Pr_Tax_Type.is_fed','Is_Fed','Column'
GO
sp_rename 'dbo.Pr_Tax_Type.is_local','Is_Local','Column'
GO
sp_rename 'dbo.Pr_Tax_Type.is_rate_available','Is_Rate_Available','Column'
GO
sp_rename 'dbo.Pr_Tax_Type.is_state','Is_State','Column'
GO
sp_rename 'dbo.Pr_Tax_Type.is_symmetry','Is_Symmetry','Column'
GO
sp_rename 'dbo.Pr_Tax_Type.lia_gl_acct','Lia_Gl_Acct','Column'
GO
sp_rename 'dbo.Pr_Tax_Type.mastertax_code','Mastertax_Code','Column'
GO
sp_rename 'dbo.Pr_Tax_Type.overhead_type','Overhead_Type','Column'
GO
sp_rename 'dbo.Pr_Tax_Type.overhead_type_cc','Overhead_Type_Cc','Column'
GO
sp_rename 'dbo.Pr_Tax_Type.overhead_type_uf','Overhead_Type_Uf','Column'
GO
sp_rename 'dbo.Pr_Tax_Type.rev_gl_acct','Rev_Gl_Acct','Column'
GO
sp_rename 'dbo.Pr_Tax_Type.sort_order','Sort_Order','Column'
GO
sp_rename 'dbo.Pr_Tax_Type.state','State','Column'
GO
sp_rename 'dbo.Pr_Tax_Type.idSymmetry','Symmetry_Id','Column'
GO
sp_rename 'dbo.Pr_Tax_Type.tax_type','Tax_Type','Column'
GO
sp_rename 'dbo.Pr_Tax_Type.idTax_type','Tax_Type_Id','Column'
GO
sp_rename 'dbo.Pr_Tax_Type.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Pr_Tax_Type.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Pr_Tax_Type.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Pr_Tax_Type.wage_base_type','Wage_Base_Type','Column'
GO
sp_rename 'dbo.Pr_Tax_Type_Rate.effective_date','Effective_Date','Column'
GO
sp_rename 'dbo.Pr_Tax_Type_Rate.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Pr_Tax_Type_Rate.tax_nonres_rate','Tax_Nonres_Rate','Column'
GO
sp_rename 'dbo.Pr_Tax_Type_Rate.tax_res_rate','Tax_Res_Rate','Column'
GO
sp_rename 'dbo.Pr_Tax_Type_Rate.idTax_type','Tax_Type_Id','Column'
GO
sp_rename 'dbo.Pr_Tax_Type_Rate.idTax_type_rates','Tax_Type_Rates_Id','Column'
GO
sp_rename 'dbo.Pr_Tax_Type_Rate.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Pr_Tax_Type_Rate.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Pr_Vendor.address_1','Addr_Line_1','Column'
GO
sp_rename 'dbo.Pr_Vendor.address_2','Addr_Line_2','Column'
GO
sp_rename 'dbo.Pr_Vendor.am_vendor_no','Am_Vendor_No','Column'
GO
sp_rename 'dbo.Pr_Vendor.city','City','Column'
GO
sp_rename 'dbo.Pr_Vendor.country','Country','Column'
GO
sp_rename 'dbo.Pr_Vendor.create_datetime','Created_On','Column'
GO
sp_rename 'dbo.Pr_Vendor.idEor','Eor_Id','Column'
GO
sp_rename 'dbo.Pr_Vendor.is_active','Is_Active','Column'
GO
sp_rename 'dbo.Pr_Vendor.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Pr_Vendor.idpr_vendor','Pr_Vendor_Id','Column'
GO
sp_rename 'dbo.Pr_Vendor.state','State','Column'
GO
sp_rename 'dbo.Pr_Vendor.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Pr_Vendor.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Pr_Vendor.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Pr_Vendor.vendor_name','Vendor_Name','Column'
GO
sp_rename 'dbo.Pr_Vendor.zip','Zip','Column'
GO
sp_rename 'dbo.Ps_Deduction.amount','Amount','Column'
GO
sp_rename 'dbo.Ps_Deduction.calculated_on','Amount_Calculated_On','Column'
GO
sp_rename 'dbo.Ps_Deduction.calc_by','Calc_By','Column'
GO
sp_rename 'dbo.Ps_Deduction.create_datetime','Created_On','Column'
GO
sp_rename 'dbo.Ps_Deduction.deduction_date','Deduction_Date','Column'
GO
sp_rename 'dbo.Ps_Deduction.ideor_employee_garnishment','Eor_Employee_Garnishment_Id','Column'
GO
sp_rename 'dbo.Ps_Deduction.ideor_employee_minor_trust_fund','Eor_Employee_Minor_Trust_Fund_Id','Column'
GO
sp_rename 'dbo.Ps_Deduction.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Ps_Deduction.is_not_taken','Is_Not_Taken','Column'
GO
sp_rename 'dbo.Ps_Deduction.idpay_sheet','Pay_Sheet_Id','Column'
GO
sp_rename 'dbo.Ps_Deduction.idps_deduction','Ps_Deduction_Id','Column'
GO
sp_rename 'dbo.Ps_Deduction.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Ps_Deduction.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Ps_Deduction.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Ps_Eor_Tax.amount','Amount','Column'
GO
sp_rename 'dbo.Ps_Eor_Tax.calculated_on','Amount_Calculated_On','Column'
GO
sp_rename 'dbo.Ps_Eor_Tax.country','Country','Column'
GO
sp_rename 'dbo.Ps_Eor_Tax.create_datetime','Created_On','Column'
GO
sp_rename 'dbo.Ps_Eor_Tax.geocode','Geocode','Column'
GO
sp_rename 'dbo.Ps_Eor_Tax.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Ps_Eor_Tax.is_employee_tax','Is_Employee_Tax','Column'
GO
sp_rename 'dbo.Ps_Eor_Tax.is_pending','Is_Pending','Column'
GO
sp_rename 'dbo.Ps_Eor_Tax.is_supplemental_pay','Is_Supplemental_Pay','Column'
GO
sp_rename 'dbo.Ps_Eor_Tax.orig_pay_year_month','Orig_Pay_Year_Month','Column'
GO
sp_rename 'dbo.Ps_Eor_Tax.pay_year_month','Pay_Year_Month','Column'
GO
sp_rename 'dbo.Ps_Eor_Tax.idps_eor_tax','Ps_Eor_Tax_Id','Column'
GO
sp_rename 'dbo.Ps_Eor_Tax.state','State','Column'
GO
sp_rename 'dbo.Ps_Eor_Tax.tax_rate','Tax_Rate','Column'
GO
sp_rename 'dbo.Ps_Eor_Tax.idTax_type','Tax_Type_Id','Column'
GO
sp_rename 'dbo.Ps_Eor_Tax.taxable','Taxable_Amount','Column'
GO
sp_rename 'dbo.Ps_Eor_Tax.idtimecard_header','Timecard_Header_Id','Column'
GO
sp_rename 'dbo.Ps_Eor_Tax.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Ps_Eor_Tax.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Ps_Eor_Tax.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Ps_Garnishment.amount','Amount','Column'
GO
sp_rename 'dbo.Ps_Garnishment.calculated_on','Amount_Calculated_On','Column'
GO
sp_rename 'dbo.Ps_Garnishment.create_datetime','Created_On','Column'
GO
sp_rename 'dbo.Ps_Garnishment.ideor_employee_garnishment','Eor_Employee_Garnishment_Id','Column'
GO
sp_rename 'dbo.Ps_Garnishment.garnishment_date','Garnishment_Date','Column'
GO
sp_rename 'dbo.Ps_Garnishment.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Ps_Garnishment.is_not_taken','Is_Not_Taken','Column'
GO
sp_rename 'dbo.Ps_Garnishment.idpay_sheet','Pay_Sheet_Id','Column'
GO
sp_rename 'dbo.Ps_Garnishment.idps_garnishment','Ps_Garnishment_Id','Column'
GO
sp_rename 'dbo.Ps_Garnishment.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Ps_Garnishment.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Ps_Garnishment.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Ps_Gtn_Messages.create_user','Created_By','Column'
GO
sp_rename 'dbo.Ps_Gtn_Messages.create_datetime','Created_On','Column'
GO
sp_rename 'dbo.Ps_Gtn_Messages.idGtn_messages','Gtn_Messages_Id','Column'
GO
sp_rename 'dbo.Ps_Gtn_Messages.idInvoice_group','Invoice_Group_Id','Column'
GO
sp_rename 'dbo.Ps_Gtn_Messages.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Ps_Gtn_Messages.message','Message','Column'
GO
sp_rename 'dbo.Ps_Gtn_Messages.type','Message_Type','Column'
GO
sp_rename 'dbo.Ps_Gtn_Messages.idpay_sheet','Pay_Sheet_Id','Column'
GO
sp_rename 'dbo.Ps_Pay_Sheet.idagent','Agent_Id','Column'
GO
sp_rename 'dbo.Ps_Pay_Sheet.check_number','Check_Number','Column'
GO
sp_rename 'dbo.Ps_Pay_Sheet.create_datetime','Created_On','Column'
GO
sp_rename 'dbo.Ps_Pay_Sheet.idemployee_type','Employee_Type_Id','Column'
GO
sp_rename 'dbo.Ps_Pay_Sheet.ideor_employee_address_mail','Eor_Employee_Address_Mail_Id','Column'
GO
sp_rename 'dbo.Ps_Pay_Sheet.ideor_employee_address_res','Eor_Employee_Address_Res_Id','Column'
GO
sp_rename 'dbo.Ps_Pay_Sheet.ideor_employee','Eor_Employee_Id','Column'
GO
sp_rename 'dbo.Ps_Pay_Sheet.ideor_employee_w4_fed','Eor_Employee_W4_Fed_Id','Column'
GO
sp_rename 'dbo.Ps_Pay_Sheet.ideor_loan_out_corp','Eor_Loan_Out_Corp_Id','Column'
GO
sp_rename 'dbo.Ps_Pay_Sheet.expense_check_number','Expense_Check_Number','Column'
GO
sp_rename 'dbo.Ps_Pay_Sheet.first_name','First_Name','Column'
GO
sp_rename 'dbo.Ps_Pay_Sheet.idInvoice_group','Invoice_Group_Id','Column'
GO
sp_rename 'dbo.Ps_Pay_Sheet.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Ps_Pay_Sheet.is_error','Is_Error','Column'
GO
sp_rename 'dbo.Ps_Pay_Sheet.is_pay_to_agent','Is_Pay_To_Agent','Column'
GO
sp_rename 'dbo.Ps_Pay_Sheet.last_name','Last_Name','Column'
GO
sp_rename 'dbo.Ps_Pay_Sheet.middle_initial','Middle_Initial','Column'
GO
sp_rename 'dbo.Ps_Pay_Sheet.net_amount','Net_Amount','Column'
GO
sp_rename 'dbo.Ps_Pay_Sheet.pay_date','Pay_Date','Column'
GO
sp_rename 'dbo.Ps_Pay_Sheet.pay_frequency','Pay_Frequency','Column'
GO
sp_rename 'dbo.Ps_Pay_Sheet.pay_period_bw','Pay_Period_Bw','Column'
GO
sp_rename 'dbo.Ps_Pay_Sheet.pay_period_d','Pay_Period_D','Column'
GO
sp_rename 'dbo.Ps_Pay_Sheet.pay_period_m','Pay_Period_M','Column'
GO
sp_rename 'dbo.Ps_Pay_Sheet.pay_period_q','Pay_Period_Q','Column'
GO
sp_rename 'dbo.Ps_Pay_Sheet.pay_period_sa','Pay_Period_Sa','Column'
GO
sp_rename 'dbo.Ps_Pay_Sheet.pay_period_sm','Pay_Period_Sm','Column'
GO
sp_rename 'dbo.Ps_Pay_Sheet.pay_period_w','Pay_Period_W','Column'
GO
sp_rename 'dbo.Ps_Pay_Sheet.idpay_sheet','Pay_Sheet_Id','Column'
GO
sp_rename 'dbo.Ps_Pay_Sheet.idpay_sheet_reprint','Pay_Sheet_Reprint_Id','Column'
GO
sp_rename 'dbo.Ps_Pay_Sheet.pay_year','Pay_Year','Column'
GO
sp_rename 'dbo.Ps_Pay_Sheet.pay_year_month','Pay_Year_Month','Column'
GO
sp_rename 'dbo.Ps_Pay_Sheet.payee','Payee','Column'
GO
sp_rename 'dbo.Ps_Pay_Sheet.idproject_employee','Project_Employee_Id','Column'
GO
sp_rename 'dbo.Ps_Pay_Sheet.SSN','Ssn','Column'
GO
sp_rename 'dbo.Ps_Pay_Sheet.state_w4_effective_date','State_W4_Effective_Date','Column'
GO
sp_rename 'dbo.Ps_Pay_Sheet.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Ps_Pay_Sheet.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Ps_Pay_Sheet.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Ps_Payment.acct_type','Acct_Type','Column'
GO
sp_rename 'dbo.Ps_Payment.amount','Amount','Column'
GO
sp_rename 'dbo.Ps_Payment.bank_acct','Bank_Acct','Column'
GO
sp_rename 'dbo.Ps_Payment.idBank','Bank_Id','Column'
GO
sp_rename 'dbo.Ps_Payment.bank_name','Bank_Name','Column'
GO
sp_rename 'dbo.Ps_Payment.bank_route','Bank_Route','Column'
GO
sp_rename 'dbo.Ps_Payment.check_number','Check_Number','Column'
GO
sp_rename 'dbo.Ps_Payment.cleared_datetime','Cleared_Datetime','Column'
GO
sp_rename 'dbo.Ps_Payment.create_datetime','Created_On','Column'
GO
sp_rename 'dbo.Ps_Payment.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Ps_Payment.is_sep_expense','Is_Sep_Expense','Column'
GO
sp_rename 'dbo.Ps_Payment.limit_amount','Limit_Amount','Column'
GO
sp_rename 'dbo.Ps_Payment.memo_line','Memo_Line','Column'
GO
sp_rename 'dbo.Ps_Payment.idpay_sheet','Pay_Sheet_Id','Column'
GO
sp_rename 'dbo.Ps_Payment.payment_number','Payment_Number','Column'
GO
sp_rename 'dbo.Ps_Payment.payment_status','Payment_Status','Column'
GO
sp_rename 'dbo.Ps_Payment.payment_type','Payment_Type','Column'
GO
sp_rename 'dbo.Ps_Payment.idps_payment','Ps_Payment_Id','Column'
GO
sp_rename 'dbo.Ps_Payment.idps_payment_reissue_from','Ps_Payment_Reissue_From_Id','Column'
GO
sp_rename 'dbo.Ps_Payment.idps_payment_void_from','Ps_Payment_Void_From_Id','Column'
GO
sp_rename 'dbo.Ps_Payment.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Ps_Payment.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Ps_Payment.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Rp_Acaquery.actual_work_hours','Actual_Work_Hours','Column'
GO
sp_rename 'dbo.Rp_Acaquery.date_of_birth','Date_Of_Birth','Column'
GO
sp_rename 'dbo.Rp_Acaquery.first_name','First_Name','Column'
GO
sp_rename 'dbo.Rp_Acaquery.gender','Gender','Column'
GO
sp_rename 'dbo.Rp_Acaquery.last_name','Last_Name','Column'
GO
sp_rename 'dbo.Rp_Acaquery.location','Location','Column'
GO
sp_rename 'dbo.Rp_Acaquery.occ_description','Occ_Description','Column'
GO
sp_rename 'dbo.Rp_Acaquery.parent_client_name','Parent_Client_Name','Column'
GO
sp_rename 'dbo.Rp_Acaquery.pay_units','Pay_Units','Column'
GO
sp_rename 'dbo.Rp_Acaquery.phbp_ind','Phbp_Ind','Column'
GO
sp_rename 'dbo.Rp_Acaquery.rate_units','Rate_Units','Column'
GO
sp_rename 'dbo.Rp_Acaquery.rp_acaquery_id','Rp_Acaquery_Id','Column'
GO
sp_rename 'dbo.Rp_Acaquery.ssn','Ssn','Column'
GO
sp_rename 'dbo.Rp_Acaquery.union_ind','Union_Ind','Column'
GO
sp_rename 'dbo.Rp_Acaquery.wk_end_date','Wk_End_Date','Column'
GO
sp_rename 'dbo.Rp_Acaquery.work_end_date','Work_End_Date','Column'
GO
sp_rename 'dbo.Rp_Acaquery.work_start_date','Work_Start_Date','Column'
GO
sp_rename 'dbo.Rp_Acaquery.zip','Zip','Column'
GO
sp_rename 'dbo.Rp_Category.idCategory','Category_Id','Column'
GO
sp_rename 'dbo.Rp_Category.display_order','Display_Order','Column'
GO
sp_rename 'dbo.Rp_Category.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Rp_Category.report_category','Report_Category','Column'
GO
sp_rename 'dbo.Rp_Category.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Rp_Category.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Rp_Category.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Rp_Param.default_sql','Default_Sql','Column'
GO
sp_rename 'dbo.Rp_Param.filter','Filter','Column'
GO
sp_rename 'dbo.Rp_Param.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Rp_Param.is_fixed_dependent','Is_Fixed_Dependent','Column'
GO
sp_rename 'dbo.Rp_Param.ignore_if_empty','Is_Ignore_If_Empty','Column'
GO
sp_rename 'dbo.Rp_Param.param_dependent','Param_Dependent','Column'
GO
sp_rename 'dbo.Rp_Param.idparam','Param_Id','Column'
GO
sp_rename 'dbo.Rp_Param.param_java_type','Param_Java_Type','Column'
GO
sp_rename 'dbo.Rp_Param.param_name','Param_Name','Column'
GO
sp_rename 'dbo.Rp_Param.param_prompt','Param_Prompt','Column'
GO
sp_rename 'dbo.Rp_Param.param_type','Param_Type','Column'
GO
sp_rename 'dbo.Rp_Param.source_display_value','Source_Display_Value','Column'
GO
sp_rename 'dbo.Rp_Param.source_report_value','Source_Report_Value','Column'
GO
sp_rename 'dbo.Rp_Param.source_sql','Source_Sql','Column'
GO
sp_rename 'dbo.Rp_Param.source_table','Source_Table','Column'
GO
sp_rename 'dbo.Rp_Param.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Rp_Param.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Rp_Param.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Rp_Print_Audit.create_datetime','Created_On','Column'
GO
sp_rename 'dbo.Rp_Print_Audit.err_msg','Err_Msg','Column'
GO
sp_rename 'dbo.Rp_Print_Audit.file_name','File_Name','Column'
GO
sp_rename 'dbo.Rp_Print_Audit.idInvoice_group','Invoice_Group_Id','Column'
GO
sp_rename 'dbo.Rp_Print_Audit.isError','Is_Error','Column'
GO
sp_rename 'dbo.Rp_Print_Audit.idOffice','Office_Id','Column'
GO
sp_rename 'dbo.Rp_Print_Audit.idPrint_audit','Print_Audit_Id','Column'
GO
sp_rename 'dbo.Rp_Print_Audit.printer_name','Printer_Name','Column'
GO
sp_rename 'dbo.Rp_Print_Audit.idReport_audit','Report_Audit_Id','Column'
GO
sp_rename 'dbo.Rp_Print_Audit.idReport_name','Report_Name_Id','Column'
GO
sp_rename 'dbo.Rp_Print_Audit.report_type','Report_Type','Column'
GO
sp_rename 'dbo.Rp_Print_Audit.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Rp_Report.child_report_code','Child_Report_Code','Column'
GO
sp_rename 'dbo.Rp_Report.export_dir','Export_Dir','Column'
GO
sp_rename 'dbo.Rp_Report.file_name','File_Name','Column'
GO
sp_rename 'dbo.Rp_Report.is_check','Is_Check','Column'
GO
sp_rename 'dbo.Rp_Report.is_crystal','Is_Crystal','Column'
GO
sp_rename 'dbo.Rp_Report.database_connection','Is_Database_Connection','Column'
GO
sp_rename 'dbo.Rp_Report.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Rp_Report.is_exportPDF','Is_Exportpdf','Column'
GO
sp_rename 'dbo.Rp_Report.is_generic_disk_export','Is_Generic_Disk_Export','Column'
GO
sp_rename 'dbo.Rp_Report.is_kodak_report','Is_Kodak_Report','Column'
GO
sp_rename 'dbo.Rp_Report.is_run_by_cpjn','Is_Run_By_Cpjn','Column'
GO
sp_rename 'dbo.Rp_Report.is_run_by_invoice','Is_Run_By_Invoice','Column'
GO
sp_rename 'dbo.Rp_Report.is_usercol','Is_Usercol','Column'
GO
sp_rename 'dbo.Rp_Report.output_file_name_style','Output_File_Name_Style','Column'
GO
sp_rename 'dbo.Rp_Report.report_code','Report_Code','Column'
GO
sp_rename 'dbo.Rp_Report.reportFormats','Report_Formats','Column'
GO
sp_rename 'dbo.Rp_Report.idreport','Report_Id','Column'
GO
sp_rename 'dbo.Rp_Report.report_name','Report_Name','Column'
GO
sp_rename 'dbo.Rp_Report.sproc','Sproc','Column'
GO
sp_rename 'dbo.Rp_Report.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Rp_Report.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Rp_Report.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Rp_Report_Audit.idBatch','Batch_Id','Column'
GO
sp_rename 'dbo.Rp_Report_Audit.build_elap_time','Build_Elap_Time','Column'
GO
sp_rename 'dbo.Rp_Report_Audit.create_datetime','Created_On','Column'
GO
sp_rename 'dbo.Rp_Report_Audit.ideor','Eor_Id','Column'
GO
sp_rename 'dbo.Rp_Report_Audit.file_ext','File_Ext','Column'
GO
sp_rename 'dbo.Rp_Report_Audit.file_name','File_Name','Column'
GO
sp_rename 'dbo.Rp_Report_Audit.idInvoice_group','Invoice_Group_Id','Column'
GO
sp_rename 'dbo.Rp_Report_Audit.is_crystal','Is_Crystal','Column'
GO
sp_rename 'dbo.Rp_Report_Audit.isError','Is_Error','Column'
GO
sp_rename 'dbo.Rp_Report_Audit.pdf_only','Is_Pdf_Only','Column'
GO
sp_rename 'dbo.Rp_Report_Audit.user_viewable','Is_User_Viewable','Column'
GO
sp_rename 'dbo.Rp_Report_Audit.idProject','Project_Id','Column'
GO
sp_rename 'dbo.Rp_Report_Audit.remove_datetime','Remove_Datetime','Column'
GO
sp_rename 'dbo.Rp_Report_Audit.idReport_audit','Report_Audit_Id','Column'
GO
sp_rename 'dbo.Rp_Report_Audit.report_complete_datetime','Report_Complete_Datetime','Column'
GO
sp_rename 'dbo.Rp_Report_Audit.idReport_group','Report_Group_Id','Column'
GO
sp_rename 'dbo.Rp_Report_Audit.idReport','Report_Id','Column'
GO
sp_rename 'dbo.Rp_Report_Audit.idReport_name','Report_Name_Id','Column'
GO
sp_rename 'dbo.Rp_Report_Audit.report_params','Report_Params','Column'
GO
sp_rename 'dbo.Rp_Report_Audit.report_submit_type','Report_Submit_Type','Column'
GO
sp_rename 'dbo.Rp_Report_Audit.idSecurity_user','Security_User_Id','Column'
GO
sp_rename 'dbo.Rp_Report_Audit.viewed_count','Viewed_Count','Column'
GO
sp_rename 'dbo.Rp_Report_Audit.viewed_datetime','Viewed_Datetime','Column'
GO
sp_rename 'dbo.Rp_Report_Audit.id_viewer','Viewer_Id','Column'
GO
sp_rename 'dbo.Rp_Report_Audit_Error.err_msg','Err_Msg','Column'
GO
sp_rename 'dbo.Rp_Report_Audit_Error.idReport_audit_error','Report_Audit_Error_Id','Column'
GO
sp_rename 'dbo.Rp_Report_Audit_Error.idReport_audit','Report_Audit_Id','Column'
GO
sp_rename 'dbo.Rp_Report_Category.idCategory','Category_Id','Column'
GO
sp_rename 'dbo.Rp_Report_Category.display_order','Display_Order','Column'
GO
sp_rename 'dbo.Rp_Report_Category.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Rp_Report_Category.idReport_category','Report_Category_Id','Column'
GO
sp_rename 'dbo.Rp_Report_Category.idReport','Report_Id','Column'
GO
sp_rename 'dbo.Rp_Report_Category.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Rp_Report_Category.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Rp_Report_Category.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Rp_Report_Column.column_id','Column_Id','Column'
GO
sp_rename 'dbo.Rp_Report_Column.column_name','Column_Name','Column'
GO
sp_rename 'dbo.Rp_Report_Column.is_deduct','Is_Deduct','Column'
GO
sp_rename 'dbo.Rp_Report_Column.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Rp_Report_Column.is_fee','Is_Fee','Column'
GO
sp_rename 'dbo.Rp_Report_Column.is_payment','Is_Payment','Column'
GO
sp_rename 'dbo.Rp_Report_Column.is_perf','Is_Perf','Column'
GO
sp_rename 'dbo.Rp_Report_Column.report_code','Report_Code','Column'
GO
sp_rename 'dbo.Rp_Report_Column.idReport_column','Report_Column_Id','Column'
GO
sp_rename 'dbo.Rp_Report_Column.idReport','Report_Id','Column'
GO
sp_rename 'dbo.Rp_Report_Column.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Rp_Report_Column.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Rp_Report_Column.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Rp_Report_Group.description','Description','Column'
GO
sp_rename 'dbo.Rp_Report_Group.invoice_copies','Invoice_Copies','Column'
GO
sp_rename 'dbo.Rp_Report_Group.is_break_on_cpjn','Is_Break_On_Cpjn','Column'
GO
sp_rename 'dbo.Rp_Report_Group.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Rp_Report_Group.edit_copies','Is_Edit_Copies','Column'
GO
sp_rename 'dbo.Rp_Report_Group.report_group_code','Report_Group_Code','Column'
GO
sp_rename 'dbo.Rp_Report_Group.idReport_group','Report_Group_Id','Column'
GO
sp_rename 'dbo.Rp_Report_Group.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Rp_Report_Group.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Rp_Report_Group.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Rp_Report_Group_Detail.invoice_copies','Invoice_Copies','Column'
GO
sp_rename 'dbo.Rp_Report_Group_Detail.batch_copies','Is_Batch_Copies','Column'
GO
sp_rename 'dbo.Rp_Report_Group_Detail.is_break_cost_code','Is_Break_Cost_Code','Column'
GO
sp_rename 'dbo.Rp_Report_Group_Detail.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Rp_Report_Group_Detail.edit_copies','Is_Edit_Copies','Column'
GO
sp_rename 'dbo.Rp_Report_Group_Detail.idReport_group_detail','Report_Group_Detail_Id','Column'
GO
sp_rename 'dbo.Rp_Report_Group_Detail.idReport_group','Report_Group_Id','Column'
GO
sp_rename 'dbo.Rp_Report_Group_Detail.idReport','Report_Id','Column'
GO
sp_rename 'dbo.Rp_Report_Group_Detail.report_order','Report_Order','Column'
GO
sp_rename 'dbo.Rp_Report_Group_Detail.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Rp_Report_Group_Detail.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Rp_Report_Group_Detail.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Rp_Report_Group_Detail_Project.invoice_copies','Invoice_Copies','Column'
GO
sp_rename 'dbo.Rp_Report_Group_Detail_Project.batch_copies','Is_Batch_Copies','Column'
GO
sp_rename 'dbo.Rp_Report_Group_Detail_Project.is_break_cost_code','Is_Break_Cost_Code','Column'
GO
sp_rename 'dbo.Rp_Report_Group_Detail_Project.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Rp_Report_Group_Detail_Project.edit_copies','Is_Edit_Copies','Column'
GO
sp_rename 'dbo.Rp_Report_Group_Detail_Project.idProject','Project_Id','Column'
GO
sp_rename 'dbo.Rp_Report_Group_Detail_Project.idReport_group_detail_project','Report_Group_Detail_Project_Id','Column'
GO
sp_rename 'dbo.Rp_Report_Group_Detail_Project.idReport_group','Report_Group_Id','Column'
GO
sp_rename 'dbo.Rp_Report_Group_Detail_Project.idReport','Report_Id','Column'
GO
sp_rename 'dbo.Rp_Report_Group_Detail_Project.report_order','Report_Order','Column'
GO
sp_rename 'dbo.Rp_Report_Group_Detail_Project.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Rp_Report_Group_Detail_Project.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Rp_Report_Group_Detail_Project.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Rp_Report_Param.default_sql','Default_Sql','Column'
GO
sp_rename 'dbo.Rp_Report_Param.display_order','Display_Order','Column'
GO
sp_rename 'dbo.Rp_Report_Param.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Rp_Report_Param.ignore_if_empty','Is_Ignore_If_Empty','Column'
GO
sp_rename 'dbo.Rp_Report_Param.is_required','Is_Required','Column'
GO
sp_rename 'dbo.Rp_Report_Param.param_code','Param_Code','Column'
GO
sp_rename 'dbo.Rp_Report_Param.idParam','Param_Id','Column'
GO
sp_rename 'dbo.Rp_Report_Param.param_prompt','Param_Prompt','Column'
GO
sp_rename 'dbo.Rp_Report_Param.idreport','Report_Id','Column'
GO
sp_rename 'dbo.Rp_Report_Param.idreport_param','Report_Param_Id','Column'
GO
sp_rename 'dbo.Rp_Report_Param.source_sql','Source_Sql','Column'
GO
sp_rename 'dbo.Rp_Report_Param.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Rp_Report_Param.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Rp_Report_Param.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Rp_Report_Securable.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Rp_Report_Securable.idReport','Report_Id','Column'
GO
sp_rename 'dbo.Rp_Report_Securable.idReport_securable','Report_Securable_Id','Column'
GO
sp_rename 'dbo.Rp_Report_Securable.idSecurity_securable','Security_Securable_Id','Column'
GO
sp_rename 'dbo.Rp_Report_Securable.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Rp_Report_Securable.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Rp_Report_Securable.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Caps_Weekly_Data.accrual_data_id','Accrual_Data_Id','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Caps_Weekly_Data.city','City','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Caps_Weekly_Data.client_employee_count','Client_Employee_Count','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Caps_Weekly_Data.client_id','Client_Id','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Caps_Weekly_Data.employee_work_days','Employee_Work_Days','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Caps_Weekly_Data.eor_employee_id','Eor_Employee_Id','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Caps_Weekly_Data.hire_date','Hire_Date','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Caps_Weekly_Data.is_processed','Is_Processed','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Caps_Weekly_Data.last_paid_date','Last_Paid_Date','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Caps_Weekly_Data.last_run_date','Last_Run_Date','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Caps_Weekly_Data.last_worked_date','Last_Worked_Date','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Caps_Weekly_Data.rehire_date','Rehire_Date','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Caps_Weekly_Data.sick_time_applied_hours','Sick_Time_Applied_Hours','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Caps_Weekly_Data.work_state','Work_State','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Caps_Weekly_Data.worked_hours','Worked_Hours','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Processed_Data.city','City','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Processed_Data.client_id','Client_Id','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Processed_Data.employee_accrual_id','Employee_Accrual_Id','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Processed_Data.eor_employee_id','Eor_Employee_Id','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Processed_Data.is_eligible','Is_Eligible','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Processed_Data.last_paid_date','Last_Paid_Date','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Processed_Data.last_run_date','Last_Run_Date','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Processed_Data.last_worked_date','Last_Worked_Date','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Processed_Data.num_worked_days','Num_Worked_Days','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Processed_Data.rehire_date','Rehire_Date','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Processed_Data.total_sick_time_availble','Total_Sick_Time_Availble','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Processed_Data.total_sick_time_taken','Total_Sick_Time_Taken','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Processed_Data.total_worked_hours','Total_Worked_Hours','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Processed_Data.work_state','Work_State','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Processed_History_Data.city','City','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Processed_History_Data.client_id','Client_Id','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Processed_History_Data.eor_employee_id','Eor_Employee_Id','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Processed_History_Data.is_eligible','Is_Eligible','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Processed_History_Data.last_paid_date','Last_Paid_Date','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Processed_History_Data.last_run_date','Last_Run_Date','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Processed_History_Data.last_worked_date','Last_Worked_Date','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Processed_History_Data.num_worked_days','Num_Worked_Days','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Processed_History_Data.processeed_history_id','Processeed_History_Id','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Processed_History_Data.rehire_date','Rehire_Date','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Processed_History_Data.total_sick_time_availble','Total_Sick_Time_Availble','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Processed_History_Data.total_sick_time_taken','Total_Sick_Time_Taken','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Processed_History_Data.total_worked_hours','Total_Worked_Hours','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Processed_History_Data.work_state','Work_State','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Rule.accrual_min_hours','Accrual_Min_Hours','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Rule.accrual_rate','Accrual_Rate','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Rule.city','City','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Rule.effective_date','Effective_Date','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Rule.employee_min_weekly_work_hours','Employee_Min_Weekly_Work_Hours','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Rule.employee_min_work_days','Employee_Min_Work_Days','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Rule.employee_min_work_hours','Employee_Min_Work_Hours','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Rule.is_active','Is_Active','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Rule.is_balance_carry_over','Is_Balance_Carry_Over','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Rule.is_carry_on_rehire','Is_Carry_On_Rehire','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Rule.deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Rule.is_payout','Is_Payout','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Rule.max_accrual_per_year','Max_Accrual_Per_Year','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Rule.max_employee_count','Max_Employee_Count','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Rule.min_employees_count','Min_Employees_Count','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Rule.rehired_months','Rehired_Months','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Rule.rule_id','Rule_Id','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Rule.rule_name','Rule_Name','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Rule.rule_order','Rule_Order','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Rule.state','State','Column'
GO
sp_rename 'dbo.Sick_Time_Accrual_Rule.wait_period_days','Wait_Period_Days','Column'
GO
sp_rename 'dbo.Sick_Time_City_Zip_Code_Mapping.city','City','Column'
GO
sp_rename 'dbo.Sick_Time_City_Zip_Code_Mapping.county','County','Column'
GO
sp_rename 'dbo.Sick_Time_City_Zip_Code_Mapping.id','Sick_Time_City_Zip_Code_Mapping_Id','Column'
GO
sp_rename 'dbo.Sick_Time_City_Zip_Code_Mapping.state','State','Column'
GO
sp_rename 'dbo.Sick_Time_City_Zip_Code_Mapping.zip','Zip','Column'
GO
sp_rename 'dbo.Su_Hire_Location.uj_code','Hire_Location_Code','Column'
GO
sp_rename 'dbo.Su_Hire_Location.idUnion_jurisdiction','Hire_Location_Id','Column'
GO
sp_rename 'dbo.Su_Hire_Location.uj_name','Hire_Location_Name','Column'
GO
sp_rename 'dbo.Su_Hire_Location.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Su_Hire_Location.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Su_Hire_Location.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Su_Hire_Location.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Su_Holiday_Date.holiday_date','Holiday_Date','Column'
GO
sp_rename 'dbo.Su_Holiday_Date.idHoliday_date','Holiday_Date_Id','Column'
GO
sp_rename 'dbo.Su_Holiday_Date.idHoliday_def','Holiday_Def_Id','Column'
GO
sp_rename 'dbo.Su_Holiday_Date.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Su_Holiday_Date.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Su_Holiday_Date.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Su_Holiday_Date.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Su_Holiday_Def.holiday_code','Holiday_Code','Column'
GO
sp_rename 'dbo.Su_Holiday_Def.idHoliday_def','Holiday_Def_Id','Column'
GO
sp_rename 'dbo.Su_Holiday_Def.holiday_group','Holiday_Group','Column'
GO
sp_rename 'dbo.Su_Holiday_Def.holiday_name','Holiday_Name','Column'
GO
sp_rename 'dbo.Su_Holiday_Def.holiday_order','Holiday_Order','Column'
GO
sp_rename 'dbo.Su_Holiday_Def.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Su_Holiday_Def.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Su_Holiday_Def.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Su_Holiday_Def.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Su_Location.address_1','Addr_Line_1','Column'
GO
sp_rename 'dbo.Su_Location.city','City','Column'
GO
sp_rename 'dbo.Su_Location.country','Country','Column'
GO
sp_rename 'dbo.Su_Location.geocode','Geocode','Column'
GO
sp_rename 'dbo.Su_Location.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Su_Location.is_hide_on_external','Is_Hide_On_External','Column'
GO
sp_rename 'dbo.Su_Location.loc_code','Loc_Code','Column'
GO
sp_rename 'dbo.Su_Location.loc_local_tax_code','Loc_Local_Tax_Code','Column'
GO
sp_rename 'dbo.Su_Location.loc_name','Loc_Name','Column'
GO
sp_rename 'dbo.Su_Location.loc_state','Loc_State','Column'
GO
sp_rename 'dbo.Su_Location.idLocation','Location_Id','Column'
GO
sp_rename 'dbo.Su_Location.municipality_code','Municipality_Code','Column'
GO
sp_rename 'dbo.Su_Location.school_district_code','School_District_Code','Column'
GO
sp_rename 'dbo.Su_Location.state','State','Column'
GO
sp_rename 'dbo.Su_Location.transit_district_code','Transit_District_Code','Column'
GO
sp_rename 'dbo.Su_Location.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Su_Location.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Su_Location.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Su_Location.zip','Zip','Column'
GO
sp_rename 'dbo.Su_Lookup.description','Description','Column'
GO
sp_rename 'dbo.Su_Lookup.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Su_Lookup.idLookup','Lookup_Id','Column'
GO
sp_rename 'dbo.Su_Lookup.lookup_name','Lookup_Name','Column'
GO
sp_rename 'dbo.Su_Lookup.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Su_Lookup.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Su_Lookup.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Su_Lookup.value','Value','Column'
GO
sp_rename 'dbo.Su_Lookup.value_number','Value_Number','Column'
GO
sp_rename 'dbo.Su_Minor_Trust.cutoff_age','Cutoff_Age','Column'
GO
sp_rename 'dbo.Su_Minor_Trust.gl_acct','Gl_Acct','Column'
GO
sp_rename 'dbo.Su_Minor_Trust.is_talent_only','Is_Talent_Only','Column'
GO
sp_rename 'dbo.Su_Minor_Trust.minimum_contract_amount','Minimum_Contract_Amount','Column'
GO
sp_rename 'dbo.Su_Minor_Trust.idminor_trust','Minor_Trust_Id','Column'
GO
sp_rename 'dbo.Su_Minor_Trust.percentage','Percentage','Column'
GO
sp_rename 'dbo.Su_Minor_Trust.state','State','Column'
GO
sp_rename 'dbo.Su_Paytype_Mapping.idContract','Contract_Id','Column'
GO
sp_rename 'dbo.Su_Paytype_Mapping.day_number','Day_Number','Column'
GO
sp_rename 'dbo.Su_Paytype_Mapping.g_Mult','G_Mult','Column'
GO
sp_rename 'dbo.Su_Paytype_Mapping.idgross_mapping','Gross_Mapping_Id','Column'
GO
sp_rename 'dbo.Su_Paytype_Mapping.htg_pay_code','Htg_Pay_Code','Column'
GO
sp_rename 'dbo.Su_Paytype_Mapping.incl_gold_hrs_in_weekly_gty','Incl_Gold_Hrs_In_Weekly_Gty','Column'
GO
sp_rename 'dbo.Su_Paytype_Mapping.billable','Is_Billable','Column'
GO
sp_rename 'dbo.Su_Paytype_Mapping.compable','Is_Compable','Column'
GO
sp_rename 'dbo.Su_Paytype_Mapping.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Su_Paytype_Mapping.holidayable','Is_Holidayable','Column'
GO
sp_rename 'dbo.Su_Paytype_Mapping.taxable','Is_Taxable','Column'
GO
sp_rename 'dbo.Su_Paytype_Mapping.vacationable','Is_Vacationable','Column'
GO
sp_rename 'dbo.Su_Paytype_Mapping.meal_penalty','Meal_Penalty','Column'
GO
sp_rename 'dbo.Su_Paytype_Mapping.not_null_count','Not_Null_Count','Column'
GO
sp_rename 'dbo.Su_Paytype_Mapping.pay_type_code','Pay_Type_Code','Column'
GO
sp_rename 'dbo.Su_Paytype_Mapping.idSchedule','Schedule_Id','Column'
GO
sp_rename 'dbo.Su_Paytype_Mapping.idScheduleOccupation','Schedule_Occupation_Id','Column'
GO
sp_rename 'dbo.Su_Paytype_Mapping.sort_order','Sort_Order','Column'
GO
sp_rename 'dbo.Su_Paytype_Mapping.idUnionContract','Union_Contract_Id','Column'
GO
sp_rename 'dbo.Su_Paytype_Mapping.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Su_Paytype_Mapping.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Su_Paytype_Mapping.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Su_Paytype_Mapping.work_status_desc','Work_Status_Desc','Column'
GO
sp_rename 'dbo.Su_Tax_Rate.effective_date','Effective_Date','Column'
GO
sp_rename 'dbo.Su_Tax_Rate.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Su_Tax_Rate.idLocation','Location_Id','Column'
GO
sp_rename 'dbo.Su_Tax_Rate.print_order','Print_Order','Column'
GO
sp_rename 'dbo.Su_Tax_Rate.tax_name','Tax_Name','Column'
GO
sp_rename 'dbo.Su_Tax_Rate.tax_rate','Tax_Rate','Column'
GO
sp_rename 'dbo.Su_Tax_Rate.idTax_rate','Tax_Rate_Id','Column'
GO
sp_rename 'dbo.Su_Tax_Rate.tax_state','Tax_State','Column'
GO
sp_rename 'dbo.Su_Tax_Rate.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Su_Tax_Rate.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Su_Tax_Rate.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Su_Tax_Rate.wage_base','Wage_Base','Column'
GO
sp_rename 'dbo.Su_Text.comment','Comment','Column'
GO
sp_rename 'dbo.Su_Text.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Su_Text.is_show_on_invoice','Is_Show_On_Invoice','Column'
GO
sp_rename 'dbo.Su_Text.parent_key','Parent_Key','Column'
GO
sp_rename 'dbo.Su_Text.parent_table','Parent_Table','Column'
GO
sp_rename 'dbo.Su_Text.idText','Text_Id','Column'
GO
sp_rename 'dbo.Su_Text.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Su_Text.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Su_Text.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Su_Tracking_Key_Set.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Su_Tracking_Key_Set.TK1_Allow','Is_Tk1_Allow','Column'
GO
sp_rename 'dbo.Su_Tracking_Key_Set.TK1_Req','Is_Tk1_Req','Column'
GO
sp_rename 'dbo.Su_Tracking_Key_Set.TK10_Allow','Is_Tk10_Allow','Column'
GO
sp_rename 'dbo.Su_Tracking_Key_Set.TK10_Req','Is_Tk10_Req','Column'
GO
sp_rename 'dbo.Su_Tracking_Key_Set.TK2_Allow','Is_Tk2_Allow','Column'
GO
sp_rename 'dbo.Su_Tracking_Key_Set.TK2_Req','Is_Tk2_Req','Column'
GO
sp_rename 'dbo.Su_Tracking_Key_Set.TK3_Allow','Is_Tk3_Allow','Column'
GO
sp_rename 'dbo.Su_Tracking_Key_Set.TK3_Req','Is_Tk3_Req','Column'
GO
sp_rename 'dbo.Su_Tracking_Key_Set.TK4_Allow','Is_Tk4_Allow','Column'
GO
sp_rename 'dbo.Su_Tracking_Key_Set.TK4_Req','Is_Tk4_Req','Column'
GO
sp_rename 'dbo.Su_Tracking_Key_Set.TK5_Allow','Is_Tk5_Allow','Column'
GO
sp_rename 'dbo.Su_Tracking_Key_Set.TK5_Req','Is_Tk5_Req','Column'
GO
sp_rename 'dbo.Su_Tracking_Key_Set.TK6_Allow','Is_Tk6_Allow','Column'
GO
sp_rename 'dbo.Su_Tracking_Key_Set.TK6_Req','Is_Tk6_Req','Column'
GO
sp_rename 'dbo.Su_Tracking_Key_Set.TK7_Allow','Is_Tk7_Allow','Column'
GO
sp_rename 'dbo.Su_Tracking_Key_Set.TK7_Req','Is_Tk7_Req','Column'
GO
sp_rename 'dbo.Su_Tracking_Key_Set.TK8_Allow','Is_Tk8_Allow','Column'
GO
sp_rename 'dbo.Su_Tracking_Key_Set.TK8_Req','Is_Tk8_Req','Column'
GO
sp_rename 'dbo.Su_Tracking_Key_Set.TK9_Allow','Is_Tk9_Allow','Column'
GO
sp_rename 'dbo.Su_Tracking_Key_Set.TK9_Req','Is_Tk9_Req','Column'
GO
sp_rename 'dbo.Su_Tracking_Key_Set.set_name','Set_Name','Column'
GO
sp_rename 'dbo.Su_Tracking_Key_Set.TK1_name','Tk1_Name','Column'
GO
sp_rename 'dbo.Su_Tracking_Key_Set.TK10_name','Tk10_Name','Column'
GO
sp_rename 'dbo.Su_Tracking_Key_Set.TK2_name','Tk2_Name','Column'
GO
sp_rename 'dbo.Su_Tracking_Key_Set.TK3_name','Tk3_Name','Column'
GO
sp_rename 'dbo.Su_Tracking_Key_Set.TK4_name','Tk4_Name','Column'
GO
sp_rename 'dbo.Su_Tracking_Key_Set.TK5_name','Tk5_Name','Column'
GO
sp_rename 'dbo.Su_Tracking_Key_Set.TK6_name','Tk6_Name','Column'
GO
sp_rename 'dbo.Su_Tracking_Key_Set.TK7_name','Tk7_Name','Column'
GO
sp_rename 'dbo.Su_Tracking_Key_Set.TK8_name','Tk8_Name','Column'
GO
sp_rename 'dbo.Su_Tracking_Key_Set.TK9_name','Tk9_Name','Column'
GO
sp_rename 'dbo.Su_Tracking_Key_Set.idTracking_key_set','Tracking_Key_Set_Id','Column'
GO
sp_rename 'dbo.Su_Tracking_Key_Set.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Su_Tracking_Key_Set.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Su_Tracking_Key_Set.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Su_Versions.admin_war','Admin_War','Column'
GO
sp_rename 'dbo.Su_Versions.gtn_war','Gtn_War','Column'
GO
sp_rename 'dbo.Su_Versions.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Su_Versions.main_war','Main_War','Column'
GO
sp_rename 'dbo.Su_Versions.timecard_war','Timecard_War','Column'
GO
sp_rename 'dbo.Su_Versions.idversion','Version_Id','Column'
GO
sp_rename 'dbo.Su_Work_Status.Contract_Type_Id','Contract_Type_Id','Column'
GO
sp_rename 'dbo.Su_Work_Status.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Su_Work_Status.idUnionLocal','Union_Local_Id','Column'
GO
sp_rename 'dbo.Su_Work_Status.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Su_Work_Status.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Su_Work_Status.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Su_Work_Status.work_status','Work_Status','Column'
GO
sp_rename 'dbo.Su_Work_Status.work_status_desc','Work_Status_Desc','Column'
GO
sp_rename 'dbo.Su_Work_Status.idWork_status','Work_Status_Id','Column'
GO
sp_rename 'dbo.Su_Work_Status.work_status_order','Work_Status_Order','Column'
GO
sp_rename 'dbo.Su_Work_Zone.Contract_Type_Id','Contract_Type_Id','Column'
GO
sp_rename 'dbo.Su_Work_Zone.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Su_Work_Zone.idUnionLocal','Union_Local_Id','Column'
GO
sp_rename 'dbo.Su_Work_Zone.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Su_Work_Zone.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Su_Work_Zone.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Su_Work_Zone.work_zone','Work_Zone','Column'
GO
sp_rename 'dbo.Su_Work_Zone.work_zone_desc','Work_Zone_Desc','Column'
GO
sp_rename 'dbo.Su_Work_Zone.idWork_zone','Work_Zone_Id','Column'
GO
sp_rename 'dbo.Su_Work_Zone.work_zone_order','Work_Zone_Order','Column'
GO
sp_rename 'dbo.Sys_Iso_Country.name','Country','Column'
GO
sp_rename 'dbo.Sys_Iso_Country.display_order','Display_Order','Column'
GO
sp_rename 'dbo.Sys_Iso_Country.iso','Iso','Column'
GO
sp_rename 'dbo.Sys_Iso_Country.idiso_country','Iso_Country_Id','Column'
GO
sp_rename 'dbo.Sys_Printer.create_datetime','Created_On','Column'
GO
sp_rename 'dbo.Sys_Printer.check_printer','Is_Check_Printer','Column'
GO
sp_rename 'dbo.Sys_Printer.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Sys_Printer.report_printer','Is_Report_Printer','Column'
GO
sp_rename 'dbo.Sys_Printer.idOffice','Office_Id','Column'
GO
sp_rename 'dbo.Sys_Printer.idPrinter','Printer_Id','Column'
GO
sp_rename 'dbo.Sys_Printer.printer_name','Printer_Name','Column'
GO
sp_rename 'dbo.Sys_Printer.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Sys_Printer.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Sys_Printer.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Sys_Security_Question.Security_question_id','Security_Question_Id','Column'
GO
sp_rename 'dbo.Sys_Security_Question.Security_question_text','Security_Question_Text','Column'
GO
sp_rename 'dbo.Sys_Security_Role.description','Description','Column'
GO
sp_rename 'dbo.Sys_Security_Role.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Sys_Security_Role.role_name','Role_Name','Column'
GO
sp_rename 'dbo.Sys_Security_Role.idSecurity_role','Security_Role_Id','Column'
GO
sp_rename 'dbo.Sys_Security_Role.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Sys_Security_Role.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Sys_Security_Role.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Sys_Security_Role_Securable.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Sys_Security_Role_Securable.idSecurity_role','Security_Role_Id','Column'
GO
sp_rename 'dbo.Sys_Security_Role_Securable.idSecurity_securable','Security_Securable_Id','Column'
GO
sp_rename 'dbo.Sys_Security_Role_Securable.idSys_security_role_securable','Sys_Security_Role_Securable_Id','Column'
GO
sp_rename 'dbo.Sys_Security_Role_Securable.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Sys_Security_Role_Securable.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Sys_Security_Role_Securable.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Sys_Security_Securable.description','Description','Column'
GO
sp_rename 'dbo.Sys_Security_Securable.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Sys_Security_Securable.secureable_name','Securable_Name','Column'
GO
sp_rename 'dbo.Sys_Security_Securable.idSecurity_securable','Security_Securable_Id','Column'
GO
sp_rename 'dbo.Sys_Security_Securable.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Sys_Security_Securable.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Sys_Security_Securable.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Sys_Security_User.idClient','Client_Id','Column'
GO
sp_rename 'dbo.Sys_Security_User.email','Email','Column'
GO
sp_rename 'dbo.Sys_Security_User.first_name','First_Name','Column'
GO
sp_rename 'dbo.Sys_Security_User.is_active','Is_Active','Column'
GO
sp_rename 'dbo.Sys_Security_User.is_client_coordinator','Is_Client_Coordinator','Column'
GO
sp_rename 'dbo.Sys_Security_User.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Sys_Security_User.is_enforce_password_expire','Is_Enforce_Password_Expire','Column'
GO
sp_rename 'dbo.Sys_Security_User.is_internal_ops','Is_Internal_Ops','Column'
GO
sp_rename 'dbo.Sys_Security_User.is_locked','Is_Locked','Column'
GO
sp_rename 'dbo.Sys_Security_User.is_supervisor_flag','Is_Supervisor_Flag','Column'
GO
sp_rename 'dbo.Sys_Security_User.last_name','Last_Name','Column'
GO
sp_rename 'dbo.Sys_Security_User.last_pwd_updated_date','Last_Pwd_Updated_Date','Column'
GO
sp_rename 'dbo.Sys_Security_User.num_of_failed_attempts','Num_Of_Failed_Attempts','Column'
GO
sp_rename 'dbo.Sys_Security_User.idOffice','Office_Id','Column'
GO
sp_rename 'dbo.Sys_Security_User.password_expiry_date','Password_Expiry_Date','Column'
GO
sp_rename 'dbo.Sys_Security_User.password_hash','Password_Hash','Column'
GO
sp_rename 'dbo.Sys_Security_User.idProject','Project_Id','Column'
GO
sp_rename 'dbo.Sys_Security_User.salt','Salt','Column'
GO
sp_rename 'dbo.Sys_Security_User.Security_answer_1_hash','Security_Answer_1_Hash','Column'
GO
sp_rename 'dbo.Sys_Security_User.Security_answer_2_hash','Security_Answer_2_Hash','Column'
GO
sp_rename 'dbo.Sys_Security_User.Security_answer_3_hash','Security_Answer_3_Hash','Column'
GO
sp_rename 'dbo.Sys_Security_User.Security_answer_salt','Security_Answer_Salt','Column'
GO
sp_rename 'dbo.Sys_Security_User.Security_question_1_id','Security_Question_1_Id','Column'
GO
sp_rename 'dbo.Sys_Security_User.Security_question_2_id','Security_Question_2_Id','Column'
GO
sp_rename 'dbo.Sys_Security_User.Security_question_3_id','Security_Question_3_Id','Column'
GO
sp_rename 'dbo.Sys_Security_User.idSecurity_user','Security_User_Id','Column'
GO
sp_rename 'dbo.Sys_Security_User.supervisor_user_key','Supervisor_User_Key','Column'
GO
sp_rename 'dbo.Sys_Security_User.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Sys_Security_User.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Sys_Security_User.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Sys_Security_User.user_id','User_Id','Column'
GO
sp_rename 'dbo.Sys_Security_User_History.created_date_time','Created_On','Column'
GO
sp_rename 'dbo.Sys_Security_User_History.password','Password','Column'
GO
sp_rename 'dbo.Sys_Security_User_History.salt','Salt','Column'
GO
sp_rename 'dbo.Sys_Security_User_History.security_user_history_id','Security_User_History_Id','Column'
GO
sp_rename 'dbo.Sys_Security_User_History.security_user_id','Security_User_Id','Column'
GO
sp_rename 'dbo.Sys_Security_User_Role.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Sys_Security_User_Role.idSecurity_role','Security_Role_Id','Column'
GO
sp_rename 'dbo.Sys_Security_User_Role.idSecurity_user','Security_User_Id','Column'
GO
sp_rename 'dbo.Sys_Security_User_Role.idSecurity_user_role','Security_User_Role_Id','Column'
GO
sp_rename 'dbo.Sys_Security_User_Role.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Sys_Security_User_Role.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Sys_Security_User_Role.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Sys_System_Status.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Sys_System_Status.is_system_down','Is_System_Down','Column'
GO
sp_rename 'dbo.Sys_System_Status.system_message','System_Message','Column'
GO
sp_rename 'dbo.Sys_System_Status.idsystem_status','System_Status_Id','Column'
GO
sp_rename 'dbo.Sys_System_Status.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Sys_System_Status.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Sys_System_Status.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Tc_Expense.idclient_prod_job_num','Client_Prod_Job_Num_Id','Column'
GO
sp_rename 'dbo.Tc_Expense.Expense_Taxable','Expense_Amount','Column'
GO
sp_rename 'dbo.Tc_Expense.expense_date','Expense_Date','Column'
GO
sp_rename 'dbo.Tc_Expense.idExpense_Definition','Expense_Definition_Id','Column'
GO
sp_rename 'dbo.Tc_Expense.expense_location','Expense_Location','Column'
GO
sp_rename 'dbo.Tc_Expense.Expense_quantity','Expense_Quantity','Column'
GO
sp_rename 'dbo.Tc_Expense.expense_rate','Expense_Rate','Column'
GO
sp_rename 'dbo.Tc_Expense.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Tc_Expense.idLocation','Location_Id','Column'
GO
sp_rename 'dbo.Tc_Expense.idProject_location','Project_Location_Id','Column'
GO
sp_rename 'dbo.Tc_Expense.idtemp','Temp_Id','Column'
GO
sp_rename 'dbo.Tc_Expense.idTimecard_Expense','Timecard_Expense_Id','Column'
GO
sp_rename 'dbo.Tc_Expense.idTimecard_header','Timecard_Header_Id','Column'
GO
sp_rename 'dbo.Tc_Expense.tk1_val','Tk1_Val','Column'
GO
sp_rename 'dbo.Tc_Expense.tk10_val','Tk10_Val','Column'
GO
sp_rename 'dbo.Tc_Expense.tk2_val','Tk2_Val','Column'
GO
sp_rename 'dbo.Tc_Expense.tk3_val','Tk3_Val','Column'
GO
sp_rename 'dbo.Tc_Expense.tk4_val','Tk4_Val','Column'
GO
sp_rename 'dbo.Tc_Expense.tk5_val','Tk5_Val','Column'
GO
sp_rename 'dbo.Tc_Expense.tk6_val','Tk6_Val','Column'
GO
sp_rename 'dbo.Tc_Expense.tk7_val','Tk7_Val','Column'
GO
sp_rename 'dbo.Tc_Expense.tk8_val','Tk8_Val','Column'
GO
sp_rename 'dbo.Tc_Expense.tk9_val','Tk9_Val','Column'
GO
sp_rename 'dbo.Tc_Expense.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Tc_Expense.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Tc_Expense.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Tc_Fringe.calc_by','Calc_By','Column'
GO
sp_rename 'dbo.Tc_Fringe.idclient_prod_job_num','Client_Prod_Job_Num_Id','Column'
GO
sp_rename 'dbo.Tc_Fringe.idfr_fringe_line','Fr_Fringe_Line_Id','Column'
GO
sp_rename 'dbo.Tc_Fringe.fringe_amount','Fringe_Amount','Column'
GO
sp_rename 'dbo.Tc_Fringe.fringe_effective_date','Fringe_Effective_Date','Column'
GO
sp_rename 'dbo.Tc_Fringe.fringe_quantity','Fringe_Quantity','Column'
GO
sp_rename 'dbo.Tc_Fringe.fringe_rate','Fringe_Rate','Column'
GO
sp_rename 'dbo.Tc_Fringe.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Tc_Fringe.payout_pending','Is_Payout_Pending','Column'
GO
sp_rename 'dbo.Tc_Fringe.multiplier_code','Multiplier_Code','Column'
GO
sp_rename 'dbo.Tc_Fringe.idScheduleOccupation','Schedule_Occupation_Id','Column'
GO
sp_rename 'dbo.Tc_Fringe.idtc_fringe','Tc_Fringe_Id','Column'
GO
sp_rename 'dbo.Tc_Fringe.idtemp','Temp_Id','Column'
GO
sp_rename 'dbo.Tc_Fringe.idTimecard_day','Timecard_Day_Id','Column'
GO
sp_rename 'dbo.Tc_Fringe.idTimecard_header','Timecard_Header_Id','Column'
GO
sp_rename 'dbo.Tc_Fringe.tk1_val','Tk1_Val','Column'
GO
sp_rename 'dbo.Tc_Fringe.tk1_val_fringe','Tk1_Val_Fringe','Column'
GO
sp_rename 'dbo.Tc_Fringe.tk10_val','Tk10_Val','Column'
GO
sp_rename 'dbo.Tc_Fringe.tk2_val','Tk2_Val','Column'
GO
sp_rename 'dbo.Tc_Fringe.tk3_val','Tk3_Val','Column'
GO
sp_rename 'dbo.Tc_Fringe.tk4_val','Tk4_Val','Column'
GO
sp_rename 'dbo.Tc_Fringe.tk5_val','Tk5_Val','Column'
GO
sp_rename 'dbo.Tc_Fringe.tk6_val','Tk6_Val','Column'
GO
sp_rename 'dbo.Tc_Fringe.tk7_val','Tk7_Val','Column'
GO
sp_rename 'dbo.Tc_Fringe.tk8_val','Tk8_Val','Column'
GO
sp_rename 'dbo.Tc_Fringe.tk9_val','Tk9_Val','Column'
GO
sp_rename 'dbo.Tc_Fringe.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Tc_Fringe.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Tc_Fringe.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Tc_Other_Pay.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Tc_Other_Pay.other_pay_date','Other_Pay_Date','Column'
GO
sp_rename 'dbo.Tc_Other_Pay.idother_pay_definition','Other_Pay_Definition_Id','Column'
GO
sp_rename 'dbo.Tc_Other_Pay.other_pay_quantity','Other_Pay_Quantity','Column'
GO
sp_rename 'dbo.Tc_Other_Pay.other_pay_rate','Other_Pay_Rate','Column'
GO
sp_rename 'dbo.Tc_Other_Pay.other_pay_total_gross','Other_Pay_Total_Gross','Column'
GO
sp_rename 'dbo.Tc_Other_Pay.idtemp','Temp_Id','Column'
GO
sp_rename 'dbo.Tc_Other_Pay.idTimecard_day','Timecard_Day_Id','Column'
GO
sp_rename 'dbo.Tc_Other_Pay.idTimecard_header','Timecard_Header_Id','Column'
GO
sp_rename 'dbo.Tc_Other_Pay.idTimecard_other_pay','Timecard_Other_Pay_Id','Column'
GO
sp_rename 'dbo.Tc_Other_Pay.tk1_val','Tk1_Val','Column'
GO
sp_rename 'dbo.Tc_Other_Pay.tk10_val','Tk10_Val','Column'
GO
sp_rename 'dbo.Tc_Other_Pay.tk2_val','Tk2_Val','Column'
GO
sp_rename 'dbo.Tc_Other_Pay.tk3_val','Tk3_Val','Column'
GO
sp_rename 'dbo.Tc_Other_Pay.tk4_val','Tk4_Val','Column'
GO
sp_rename 'dbo.Tc_Other_Pay.tk5_val','Tk5_Val','Column'
GO
sp_rename 'dbo.Tc_Other_Pay.tk6_val','Tk6_Val','Column'
GO
sp_rename 'dbo.Tc_Other_Pay.tk7_val','Tk7_Val','Column'
GO
sp_rename 'dbo.Tc_Other_Pay.tk8_val','Tk8_Val','Column'
GO
sp_rename 'dbo.Tc_Other_Pay.tk9_val','Tk9_Val','Column'
GO
sp_rename 'dbo.Tc_Other_Pay.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Tc_Other_Pay.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Tc_Other_Pay.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Deduction.Amount','Amount','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Deduction.Amount_Billed_On','Amount_Billed_On','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Deduction.Calc_By','Calc_By','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Deduction.Client_Prod_Job_Num_Id','Client_Prod_Job_Num_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Deduction.Country','Country','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Deduction.Created_On','Created_On','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Deduction.Deduction_Type_Id','Deduction_Type_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Deduction.Description','Description','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Deduction.Is_Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Deduction.Is_Flat','Is_Flat','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Deduction.Schedule_Occupation_Id','Schedule_Occupation_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Deduction.State','State','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Deduction.Tax_Rate','Tax_Rate','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Deduction.Taxable_Amount','Taxable_Amount','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Deduction.Timecard_Billing_Deduction_Id','Timecard_Billing_Deduction_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Deduction.Timecard_Header_Id','Timecard_Header_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Deduction.Tk_Work_State','Tk_Work_State','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Deduction.Tk1_Val','Tk1_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Deduction.Tk1_Val_Fringe','Tk1_Val_Fringe','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Deduction.Tk10_Val','Tk10_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Deduction.Tk2_Val','Tk2_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Deduction.Tk3_Val','Tk3_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Deduction.Tk4_Val','Tk4_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Deduction.Tk5_Val','Tk5_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Deduction.Tk6_Val','Tk6_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Deduction.Tk7_Val','Tk7_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Deduction.Tk8_Val','Tk8_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Deduction.Tk9_Val','Tk9_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Deduction.Update_Count','Update_Count','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Deduction.Updated_By','Updated_By','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Deduction.Updated_On','Updated_On','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Deduction.Work_Date','Work_Date','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Deduction.Work_State','Work_State','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fee.Amount','Amount','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fee.Amount_Billed_On','Amount_Billed_On','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fee.Calc_By','Calc_By','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fee.Client_Prod_Job_Num_Id','Client_Prod_Job_Num_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fee.Country','Country','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fee.Created_On','Created_On','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fee.Description','Description','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fee.Fee_Type_Id','Fee_Type_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fee.Is_Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fee.Is_Flat','Is_Flat','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fee.Schedule_Occupation_Id','Schedule_Occupation_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fee.State','State','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fee.Tax_Rate','Tax_Rate','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fee.Taxable_Amount','Taxable_Amount','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fee.Timecard_Billing_Fee_Id','Timecard_Billing_Fee_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fee.Timecard_Header_Id','Timecard_Header_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fee.Tk_Work_State','Tk_Work_State','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fee.Tk1_Val','Tk1_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fee.Tk1_Val_Fringe','Tk1_Val_Fringe','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fee.Tk10_Val','Tk10_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fee.Tk2_Val','Tk2_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fee.Tk3_Val','Tk3_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fee.Tk4_Val','Tk4_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fee.Tk5_Val','Tk5_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fee.Tk6_Val','Tk6_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fee.Tk7_Val','Tk7_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fee.Tk8_Val','Tk8_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fee.Tk9_Val','Tk9_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fee.Update_Count','Update_Count','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fee.Updated_By','Updated_By','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fee.Updated_On','Updated_On','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fee.Work_Date','Work_Date','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fee.Work_State','Work_State','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fringe.Amount','Amount','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fringe.Amount_Billed_On','Amount_Billed_On','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fringe.Calc_By','Calc_By','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fringe.Client_Prod_Job_Num_Id','Client_Prod_Job_Num_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fringe.Country','Country','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fringe.Created_On','Created_On','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fringe.Description','Description','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fringe.Fr_Fringe_Line_Id','Fr_Fringe_Line_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fringe.Is_Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fringe.Is_Flat','Is_Flat','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fringe.Schedule_Occupation_Id','Schedule_Occupation_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fringe.State','State','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fringe.Tax_Rate','Tax_Rate','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fringe.Taxable_Amount','Taxable_Amount','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fringe.Timecard_Billing_Fringe_Id','Timecard_Billing_Fringe_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fringe.Timecard_Header_Id','Timecard_Header_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fringe.Tk_Work_State','Tk_Work_State','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fringe.Tk1_Val','Tk1_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fringe.Tk1_Val_Fringe','Tk1_Val_Fringe','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fringe.Tk10_Val','Tk10_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fringe.Tk2_Val','Tk2_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fringe.Tk3_Val','Tk3_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fringe.Tk4_Val','Tk4_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fringe.Tk5_Val','Tk5_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fringe.Tk6_Val','Tk6_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fringe.Tk7_Val','Tk7_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fringe.Tk8_Val','Tk8_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fringe.Tk9_Val','Tk9_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fringe.Update_Count','Update_Count','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fringe.Updated_By','Updated_By','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fringe.Updated_On','Updated_On','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fringe.Work_Date','Work_Date','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Fringe.Work_State','Work_State','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Tax.Amount','Amount','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Tax.Amount_Billed_On','Amount_Billed_On','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Tax.Calc_By','Calc_By','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Tax.Client_Prod_Job_Num_Id','Client_Prod_Job_Num_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Tax.Country','Country','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Tax.Created_On','Created_On','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Tax.Description','Description','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Tax.Is_Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Tax.Is_Flat','Is_Flat','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Tax.Schedule_Occupation_Id','Schedule_Occupation_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Tax.State','State','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Tax.Tax_Rate','Tax_Rate','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Tax.Tax_Type_Id','Tax_Type_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Tax.Taxable_Amount','Taxable_Amount','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Tax.Timecard_Billing_Tax_Id','Timecard_Billing_Tax_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Tax.Timecard_Header_Id','Timecard_Header_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Tax.Tk_Work_State','Tk_Work_State','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Tax.Tk1_Val','Tk1_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Tax.Tk1_Val_Fringe','Tk1_Val_Fringe','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Tax.Tk10_Val','Tk10_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Tax.Tk2_Val','Tk2_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Tax.Tk3_Val','Tk3_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Tax.Tk4_Val','Tk4_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Tax.Tk5_Val','Tk5_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Tax.Tk6_Val','Tk6_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Tax.Tk7_Val','Tk7_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Tax.Tk8_Val','Tk8_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Tax.Tk9_Val','Tk9_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Tax.Update_Count','Update_Count','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Tax.Updated_By','Updated_By','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Tax.Updated_On','Updated_On','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Tax.Work_Date','Work_Date','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Tax.Work_State','Work_State','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Workers_Comp.Amount','Amount','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Workers_Comp.Amount_Billed_On','Amount_Billed_On','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Workers_Comp.Calc_By','Calc_By','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Workers_Comp.Client_Prod_Job_Num_Id','Client_Prod_Job_Num_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Workers_Comp.Country','Country','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Workers_Comp.Created_On','Created_On','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Workers_Comp.Description','Description','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Workers_Comp.Is_Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Workers_Comp.Is_Flat','Is_Flat','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Workers_Comp.Schedule_Occupation_Id','Schedule_Occupation_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Workers_Comp.State','State','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Workers_Comp.Tax_Rate','Tax_Rate','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Workers_Comp.Taxable_Amount','Taxable_Amount','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Workers_Comp.Timecard_Billing_Workers_Comp_Id','Timecard_Billing_Workers_Comp_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Workers_Comp.Timecard_Header_Id','Timecard_Header_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Workers_Comp.Tk_Work_State','Tk_Work_State','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Workers_Comp.Tk1_Val','Tk1_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Workers_Comp.Tk1_Val_Fringe','Tk1_Val_Fringe','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Workers_Comp.Tk10_Val','Tk10_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Workers_Comp.Tk2_Val','Tk2_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Workers_Comp.Tk3_Val','Tk3_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Workers_Comp.Tk4_Val','Tk4_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Workers_Comp.Tk5_Val','Tk5_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Workers_Comp.Tk6_Val','Tk6_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Workers_Comp.Tk7_Val','Tk7_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Workers_Comp.Tk8_Val','Tk8_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Workers_Comp.Tk9_Val','Tk9_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Workers_Comp.Update_Count','Update_Count','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Workers_Comp.Updated_By','Updated_By','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Workers_Comp.Updated_On','Updated_On','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Workers_Comp.Wc_Code_Id','Wc_Code_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Workers_Comp.Work_Date','Work_Date','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Workers_Comp.Work_State','Work_State','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.actual_unpaid_travel_hours','Actual_Unpaid_Travel_Hours','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.CD_rule_name','CD_rule_name','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.idclient_prod_job_num','Client_Prod_Job_Num_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.COD_rule_name','COD_rule_name','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.g_allowance','G_Allowance','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.g_bump','G_Bump','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.g_date','G_Date','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.g_day_of_week','G_Day_Of_Week','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.g_grid_index','G_Grid_Index','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.g_guarantee_hours','G_Guarantee_Hours','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.g_additional_spot','G_Is_Additional_Spot','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.g_apply_grace_period_1','G_Is_Apply_Grace_Period_1','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.g_apply_grace_period_2','G_Is_Apply_Grace_Period_2','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.g_apply_wrap_period','G_Is_Apply_Wrap_Period','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.g_calc_prod_fee','G_Is_Calc_Prod_Fee','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.g_dust','G_Is_Dust','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.g_foreign_use','G_Is_Foreign_Use','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.g_half_day','G_Is_Half_Day','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.g_Holiday','G_Is_Holiday','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.g_Idle','G_Is_Idle','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.g_integration','G_Is_Integration','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.g_makeup','G_Is_Makeup','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.g_ndb','G_Is_Ndb','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.g_on_prod','G_Is_On_Prod','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.g_photodouble','G_Is_Photodouble','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.g_smoke','G_Is_Smoke','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.g_snow','G_Is_Snow','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.g_Travel','G_Is_Travel','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.g_waiveMP1','G_Is_Waive_Mp1','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.g_waiveMP2','G_Is_Waive_Mp2','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.g_walking_m1','G_Is_Walking_M1','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.g_walking_m2','G_Is_Walking_M2','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.g_wet','G_Is_Wet','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.g_wig','G_Is_Wig','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.g_Work','G_Is_Work','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.g_other_adjustment','G_Other_Adjustment','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.g_pension_hours','G_Pension_Hours','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.g_punch_time_in','G_Punch_Time_In','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.g_punch_time_m1_in','G_Punch_Time_M1_In','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.g_punch_time_m1_out','G_Punch_Time_M1_Out','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.g_punch_time_out','G_Punch_Time_Out','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.g_stunt_adjustment','G_Stunt_Adjustment','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.g_time_in','G_Time_In','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.g_time_m1_in','G_Time_M1_In','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.g_time_m1_out','G_Time_M1_Out','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.g_time_m2_in','G_Time_M2_In','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.g_time_m2_out','G_Time_M2_Out','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.g_time_ndb_in','G_Time_Ndb_In','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.g_time_ndb_out','G_Time_Ndb_Out','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.g_time_out','G_Time_Out','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.g_time_set_dismissal','G_Time_Set_Dismissal','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.g_travel_hours','G_Travel_Hours','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.g_unpaid_travel_hours_from','G_Unpaid_Travel_Hours_From','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.g_unpaid_travel_hours_to','G_Unpaid_Travel_Hours_To','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.g_work_day_num','G_Work_Day_Num','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.g_work_zone','G_Work_Zone','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.Hg_Change_Of_Day_Rule_Id','Hg_Change_Of_Day_Rule_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.Hg_Consec_Day_Rule_Id','Hg_Consec_Day_Rule_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.Hg_Rest_Violation_Rule_Id','Hg_Rest_Violation_Rule_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.hourly_OT_rate','Hourly_Ot_Rate','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.hourly_pay_rate','Hourly_Pay_Rate','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.day_ended_in_gold','Is_Day_Ended_In_Gold','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.is_hourcard_day','Is_Hourcard_Day','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.truck_loading_bump','Is_Truck_Loading_Bump','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.venue_meal_paid','Is_Venue_Meal_Paid','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.wk_tot_include_travel','Is_Wk_Tot_Include_Travel','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.job_100','Job_100','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.job_150','Job_150','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.job_200','Job_200','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.idLocation','Location_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.Meal_Penalty_Id','Meal_Penalty_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.MP_rule_name','MP_rule_name','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.Night_Premium_Id','Night_Premium_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.NP_rule_name','NP_rule_name','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.idOccupation','Occupation_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.ot_premium_based_on','Ot_Premium_Based_On','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.Ot_Rule_Id','Ot_Rule_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.OT_rule_name','OT_rule_name','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.paid_1x_hours','Paid_1X_Hours','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.paid_all_hours','Paid_All_Hours','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.pay_rate','Pay_Rate','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.idProject_location','Project_Location_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.rv_hours','Rv_Hours','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.rv_hours_override','Rv_Hours_Override','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.RV_rule_name','RV_rule_name','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.sag_makeup_ward_from_in','Sag_Makeup_Ward_From_In','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.sag_makeup_ward_from_out','Sag_Makeup_Ward_From_Out','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.sag_makeup_ward_to_in','Sag_Makeup_Ward_To_In','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.sag_makeup_ward_to_out','Sag_Makeup_Ward_To_Out','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.sag_nude_pay','Sag_Nude_Pay','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.sag_smoke_pay','Sag_Smoke_Pay','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.sag_stunt_adj','Sag_Stunt_Adj','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.sag_wardrobe','Sag_Wardrobe','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.sag_wet_pay','Sag_Wet_Pay','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.idScheduleOccupation','Schedule_Occupation_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.sick_or_vacation','Sick_Or_Vacation','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.sick_or_vacation_hrs','Sick_Or_Vacation_Hrs','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.idtemp','Temp_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.idTimecard_day','Timecard_Day_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.idTimecard_header','Timecard_Header_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.tk1_val','Tk1_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.tk10_val','Tk10_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.tk2_val','Tk2_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.tk3_val','Tk3_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.tk4_val','Tk4_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.tk5_val','Tk5_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.tk6_val','Tk6_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.tk7_val','Tk7_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.tk8_val','Tk8_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.tk9_val','Tk9_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.travel_from_arrive','Travel_From_Arrive','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.travel_from_leave','Travel_From_Leave','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.travel_to_arrive','Travel_To_Arrive','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.travel_to_leave','Travel_To_Leave','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.unworked_paid_hrs','Unworked_Paid_Hrs','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.venue_base_maint_100','Venue_Base_Maint_100','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.venue_base_maint_150','Venue_Base_Maint_150','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.venue_base_maint_200','Venue_Base_Maint_200','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.venue_construct_hours','Venue_Construct_Hours','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.venue_construct_maint','Venue_Construct_Maint','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.venue_high_hours','Venue_High_Hours','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.venue_high_maint','Venue_High_Maint','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.venue_loading_100','Venue_Loading_100','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.venue_loading_150','Venue_Loading_150','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.venue_loading_200','Venue_Loading_200','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.venue_rigging_hours','Venue_Rigging_Hours','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.venue_rigging_maint','Venue_Rigging_Maint','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.work_status','Work_Status','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.worked_1x_hours','Worked_1X_Hours','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.worked_all_hours','Worked_All_Hours','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day_Row.grid_row','Grid_Row','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day_Row.idtimecard_day_row','Timecard_Day_Row_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Deduction.amount','Amount','Column'
GO
sp_rename 'dbo.Tc_Timecard_Deduction.calculated_on','Amount_Calculated_On','Column'
GO
sp_rename 'dbo.Tc_Timecard_Deduction.calc_by','Calc_By','Column'
GO
sp_rename 'dbo.Tc_Timecard_Deduction.calc_rate','Calc_Rate','Column'
GO
sp_rename 'dbo.Tc_Timecard_Deduction.idclient_prod_job_num','Client_Prod_Job_Num_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Deduction.create_datetime','Created_On','Column'
GO
sp_rename 'dbo.Tc_Timecard_Deduction.deduction_date','Deduction_Date','Column'
GO
sp_rename 'dbo.Tc_Timecard_Deduction.idDeduction_type','Deduction_Type_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Deduction.ideor_employee_deduction','Eor_Employee_Deduction_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Deduction.ideor_employee_garnishment','Eor_Employee_Garnishment_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Deduction.ideor_employee_minor_trust_fund','Eor_Employee_Minor_Trust_Fund_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Deduction.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Tc_Timecard_Deduction.is_not_taken','Is_Not_Taken','Column'
GO
sp_rename 'dbo.Tc_Timecard_Deduction.is_one_time_deduction','Is_One_Time_Deduction','Column'
GO
sp_rename 'dbo.Tc_Timecard_Deduction.zero_net','Is_Zero_Net','Column'
GO
sp_rename 'dbo.Tc_Timecard_Deduction.note','Note','Column'
GO
sp_rename 'dbo.Tc_Timecard_Deduction.idpr_vendor','Pr_Vendor_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Deduction.idtimecard_deduction','Timecard_Deduction_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Deduction.idtimecard_header','Timecard_Header_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Deduction.tk1_val','Tk1_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Deduction.tk10_val','Tk10_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Deduction.tk2_val','Tk2_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Deduction.tk3_val','Tk3_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Deduction.tk4_val','Tk4_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Deduction.tk5_val','Tk5_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Deduction.tk6_val','Tk6_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Deduction.tk7_val','Tk7_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Deduction.tk8_val','Tk8_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Deduction.tk9_val','Tk9_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Deduction.idunion_contract_deduction','Union_Contract_Deduction_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Deduction.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Tc_Timecard_Deduction.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Tc_Timecard_Deduction.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.Batch_Id','Batch_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.Check_Memo','Check_Memo','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.idclient_prod_job_num','Client_Prod_Job_Num_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.idContract','Contract_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.created_by_user','Created_By','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.estimated_gross','Estimated_Gross','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.guarantee_days','Guarantee_Days','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.guarantee_hours','Guarantee_Hours','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.idUnion_jurisdiction','Hire_Location_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.hourly_OT_rate','Hourly_Ot_Rate','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.hourly_pay_rate','Hourly_Pay_Rate','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.allow_partial_work_week','Is_Allow_Partial_Work_Week','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.Is_Calc_Error','Is_Calc_Error','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.Is_Cfwt_Exempt','Is_Cfwt_Exempt','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.is_deductions_calced','Is_Deductions_Calced','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.Is_Flagged','Is_Flagged','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.is_fringes_calced','Is_Fringes_Calced','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.new_commercial','Is_New_Commercial','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.is_no_pension','Is_No_Pension','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.ConsecDaysOveride','Is_Override_Consec_Days','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.pay_premium_ot','Is_Pay_Premium_Ot','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.payout_Holiday','Is_Payout_Holiday','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.payout_OTOnly','Is_Payout_Ot_Only','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.payout_STOnly','Is_Payout_St_Only','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.payout_Vacation','Is_Payout_Vacation','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.Is_Sick_Time_Accrual','Is_Sick_Time_Accrual','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.idLocation','Location_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.min_call_hrs','Min_Call_Hrs','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.idOccupation','Occupation_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.ot_premium_based_on','Ot_Premium_Based_On','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.pay_freq','Pay_Freq','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.pay_rate','Pay_Rate','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.idpay_sheet','Pay_Sheet_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.Prev_Timecard_Type_Id','Prev_Timecard_Type_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.PriorPeriodWorkDays','Prior_Period_Work_Days','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.Project_Employee_Id','Project_Employee_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.idProject_location','Project_Location_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.rate_units','Rate_Units','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.Resident_Geocode','Resident_Geocode','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.startOfWeek','Start_Of_Week','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.idtemp','Temp_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.Timecard_Header_Adjusted_From_Id','Timecard_Header_Adjusted_From_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.idTimecard_header','Timecard_Header_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.Timecard_Type_Id','Timecard_Type_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.total_Expenses','Total_Expenses','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.total_Gross','Total_Gross','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.total_OtherPay','Total_Otherpay','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.Union_Local_Id','Union_Local_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.update_count','Update_Count','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.voucher_number','Voucher_Number','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.Work_Period_A','Work_Period_A','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.Work_Period_Bw','Work_Period_Bw','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.Work_Period_D','Work_Period_D','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.Work_Period_M','Work_Period_M','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.Work_Period_Q','Work_Period_Q','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.Work_Period_Sa','Work_Period_Sa','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.Work_Period_Sm','Work_Period_Sm','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.Work_Period_W','Work_Period_W','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header_Adjustment.Adjustment_Type','Adjustment_Type','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header_Adjustment.Created_By','Created_By','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header_Adjustment.Created_On','Created_On','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header_Adjustment.Is_Adjust_Billing','Is_Adjust_Billing','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header_Adjustment.Is_Adjust_EOR','Is_Adjust_EOR','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header_Adjustment.Is_Adjust_Orig_Fed_State_W4','Is_Adjust_Orig_Fed_State_W4','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header_Adjustment.Is_Adjust_Orig_Geocode','Is_Adjust_Orig_Geocode','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header_Adjustment.Is_Adjust_Pending_EOR_Tax','Is_Adjust_Pending_EOR_Tax','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header_Adjustment.Is_Check_Reissue','Is_Check_Reissue','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header_Adjustment.Is_Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header_Adjustment.Is_Force_Mtf_Refund','Is_Force_Mtf_Refund','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header_Adjustment.Is_Negative_Adjustment','Is_Negative_Adjustment','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header_Adjustment.Is_Net_Returned','Is_Net_Returned','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header_Adjustment.Is_Void_Check','Is_Void_Check','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header_Adjustment.Update_Count','Update_Count','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header_Adjustment.Updated_By','Updated_By','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header_Adjustment.Updated_On','Updated_On','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header_Adjustment.Void_Type','Void_Type','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header_Tk.Is_Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header_Tk.Timecard_Header_Id','Timecard_Header_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header_Tk.Timecard_Header_Tk_Id','Timecard_Header_Tk_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header_Tk.Tk1_Val','Tk1_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header_Tk.Tk10_Val','Tk10_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header_Tk.Tk2_Val','Tk2_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header_Tk.Tk3_Val','Tk3_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header_Tk.Tk4_Val','Tk4_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header_Tk.Tk5_Val','Tk5_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header_Tk.Tk6_Val','Tk6_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header_Tk.Tk7_Val','Tk7_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header_Tk.Tk8_Val','Tk8_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header_Tk.Tk9_Val','Tk9_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header_Tk.Update_Count','Update_Count','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header_Tk.Updated_By','Updated_By','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header_Tk.Updated_On','Updated_On','Column'
GO
sp_rename 'dbo.Tc_Timecard_Msgs.idbatch','Batch_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Msgs.compute_msg','Compute_Msg','Column'
GO
sp_rename 'dbo.Tc_Timecard_Msgs.create_datetime','Created_On','Column'
GO
sp_rename 'dbo.Tc_Timecard_Msgs.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Tc_Timecard_Msgs.idmessage','Message_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Msgs.process_type','Process_Type','Column'
GO
sp_rename 'dbo.Tc_Timecard_Msgs.severity','Severity','Column'
GO
sp_rename 'dbo.Tc_Timecard_Msgs.ssn','SSN','Column'
GO
sp_rename 'dbo.Tc_Timecard_Msgs.idtimecard_header','Timecard_Header_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Msgs.update_user','Updated_By','Column'
GO
sp_rename 'dbo.Tc_Timecard_Punch.card_number','Card_Number','Column'
GO
sp_rename 'dbo.Tc_Timecard_Punch.idClient','Client_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Punch.Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Tc_Timecard_Punch.processed','Is_Processed','Column'
GO
sp_rename 'dbo.Tc_Timecard_Punch.idProject_employee','Project_Employee_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Punch.punch_date','Punch_Date','Column'
GO
sp_rename 'dbo.Tc_Timecard_Punch.punch_datetime','Punch_Datetime','Column'
GO
sp_rename 'dbo.Tc_Timecard_Punch.punch_source','Punch_Source','Column'
GO
sp_rename 'dbo.Tc_Timecard_Punch.punch_time','Punch_Time','Column'
GO
sp_rename 'dbo.Tc_Timecard_Punch.punch_type','Punch_Type','Column'
GO
sp_rename 'dbo.Tc_Timecard_Punch.idtimecard_punch','Timecard_Punch_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Punch.update_datetime','Updated_On','Column'
GO
sp_rename 'dbo.Tc_Timecard_Type.Created_By','Created_By','Column'
GO
sp_rename 'dbo.Tc_Timecard_Type.Created_On','Created_On','Column'
GO
sp_rename 'dbo.Tc_Timecard_Type.Is_Deleted','Is_Deleted','Column'
GO
sp_rename 'dbo.Tc_Timecard_Type.Timecard_Type','Timecard_Type','Column'
GO
sp_rename 'dbo.Tc_Timecard_Type.Timecard_Type_Id','Timecard_Type_Id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Type.Updated_By','Updated_By','Column'
GO
sp_rename 'dbo.Tc_Timecard_Type.Updated_On','Updated_On','Column'
GO
sp_rename 'dbo.Tc_Timecard_Deduction.idbatch_deduction','Batch_Deduction_Id','Column'
GO
sp_rename 'dbo.Ps_Eor_Tax.state_w4_effective_date','State_W4_Effective_Date','Column'
GO
sp_rename 'dbo.Ps_Eor_Tax.Tax_Type','Tax_Type','Column'
GO
sp_rename 'dbo.Tc_Timecard_Billing_Tax.Tax_Type','Tax_Type','Column'
GO
sp_rename 'dbo.Pr_Tax_Non_Symmetry.ideor','Eor_Id','Column'
GO
--sp_rename 'dbo.Ps_Deduction.idPay_Card_Void','Is_Void','Column'
--GO

sp_rename 'dbo.Eo_Eor_Employee_Garnishment.Garnishment_Type','Employee_Ganishment_Description','Column'
GO