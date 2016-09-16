Alter table Aa_Bank Alter Column Acct_Type varchar(1)
GO
Alter table Aa_Bank Alter Column Ach_Dir varchar(50)
GO
Alter table Aa_Bank Alter Column Ach_Route varchar(9)
GO
Alter table Aa_Bank Alter Column Bank_Account varchar(20)
GO
Alter table Aa_Bank Alter Column Bank_Id tinyint NOT NULL
GO
Alter table Aa_Bank Alter Column Bank_Name varchar(35)
GO
Alter table Aa_Bank Alter Column Bank_No varchar(10)
GO
Alter table Aa_Bank Alter Column Bank_Route varchar(9)
GO
Alter table Aa_Bank Alter Column Branch_No varchar(4)
GO
Alter table Aa_Bank Alter Column Chk_Format varchar(3)
GO
Alter table Aa_Bank Alter Column City varchar(50)
GO
Alter table Aa_Bank Alter Column Country varchar(25)
GO
Alter table Aa_Bank Alter Column Created_On datetime
GO
Alter table Aa_Bank Alter Column Curr_Code varchar(3)
GO
Alter table Aa_Bank Alter Column Description varchar(35)
GO
Alter table Aa_Bank Alter Column Disbursement_Type varchar(1)
GO
Alter table Aa_Bank Alter Column Eor_Id tinyint
GO
Alter table Aa_Bank Alter Column Export_Dir_Ap varchar(100)
GO
Alter table Aa_Bank Alter Column Export_Dir_Pr varchar(100)
GO
Alter table Aa_Bank Alter Column File_Name varchar(50)
GO
Alter table Aa_Bank Alter Column Gl_Acct varchar(30)
GO
Alter table Aa_Bank Alter Column Is_Ach_Offset bit
GO
Alter table Aa_Bank Alter Column Is_Ach_Zero_Debit bit
GO
Alter table Aa_Bank Alter Column Is_Auto_Dep_No bit
GO
Alter table Aa_Bank Alter Column Is_Deleted bit
GO
Alter table Aa_Bank Alter Column Is_Share bit
GO
Alter table Aa_Bank Alter Column Is_Use_Ap bit
GO
Alter table Aa_Bank Alter Column Is_Use_Ar_So bit
GO
Alter table Aa_Bank Alter Column Is_Use_Pr bit
GO
Alter table Aa_Bank Alter Column Max_Comp decimal(18,4)
GO
Alter table Aa_Bank Alter Column Max_Hand decimal(18,4)
GO
Alter table Aa_Bank Alter Column Next_Batch int
GO
Alter table Aa_Bank Alter Column Next_Comp int
GO
Alter table Aa_Bank Alter Column Next_Dep_No int
GO
Alter table Aa_Bank Alter Column Next_Hand int
GO
Alter table Aa_Bank Alter Column Next_Trs_No int
GO
Alter table Aa_Bank Alter Column Pos_Pay varchar(20)
GO
Alter table Aa_Bank Alter Column Signature varchar(50)
GO
Alter table Aa_Bank Alter Column State varchar(15)
GO
Alter table Aa_Bank Alter Column Stmt_Begin datetime
GO
Alter table Aa_Bank Alter Column Trace_No varchar(1)
GO
Alter table Aa_Bank Alter Column Update_Count int
GO
Alter table Aa_Bank Alter Column Updated_By int
GO
Alter table Aa_Bank Alter Column Updated_On datetime
GO
Alter table Aa_Bank Alter Column Zip varchar(10)
GO
Alter table Aa_Bank_Check_Num Alter Column Bank_Check_Num_Id smallint NOT NULL
GO
Alter table Aa_Bank_Check_Num Alter Column Bank_Id tinyint
GO
Alter table Aa_Bank_Check_Num Alter Column Lock_Datetime datetime
GO
Alter table Aa_Bank_Check_Num Alter Column Lock_Number BIGINT
GO
Alter table Aa_Bank_Check_Num Alter Column Lock_User int
GO
Alter table Aa_Bank_Check_Num Alter Column Next_Check_Num bigint
GO
Alter table Aa_Bank_Check_Num_Audit Alter Column Bank_Check_Num_Audit_Id int NOT NULL
GO
Alter table Aa_Bank_Check_Num_Audit Alter Column Bank_Id tinyint
GO
Alter table Aa_Bank_Check_Num_Audit Alter Column Created_On datetime
GO
Alter table Aa_Bank_Check_Num_Audit Alter Column From_Check_Num bigint
GO
Alter table Aa_Bank_Check_Num_Audit Alter Column Invoice_Group_Id bigint
GO
Alter table Aa_Bank_Check_Num_Audit Alter Column Is_Deleted bit
GO
Alter table Aa_Bank_Check_Num_Audit Alter Column To_Check_Num int
GO
Alter table Aa_Bank_Check_Num_Audit Alter Column Updated_By int
GO
Alter table Aa_Employee_Type Alter Column Created_On datetime
GO
Alter table Aa_Employee_Type Alter Column Description varchar(200)
GO
Alter table Aa_Employee_Type Alter Column Display_Order smallint
GO
Alter table Aa_Employee_Type Alter Column Employee_Type varchar(5)
GO
Alter table Aa_Employee_Type Alter Column Employee_Type_Id smallint NOT NULL
GO
Alter table Aa_Employee_Type Alter Column Is_Allow_Fed_W4_Override bit
GO
Alter table Aa_Employee_Type Alter Column Is_Deleted bit
GO
Alter table Aa_Employee_Type Alter Column Is_Exempt_Fica bit
GO
Alter table Aa_Employee_Type Alter Column Is_Exempt_Futa bit
GO
Alter table Aa_Employee_Type Alter Column Is_Exempt_Fwt bit
GO
Alter table Aa_Employee_Type Alter Column Is_Exempt_Lwt bit
GO
Alter table Aa_Employee_Type Alter Column Is_Exempt_Medi bit
GO
Alter table Aa_Employee_Type Alter Column Is_Exempt_Sdi bit
GO
Alter table Aa_Employee_Type Alter Column Is_Exempt_Suta bit
GO
Alter table Aa_Employee_Type Alter Column Is_Exempt_Swt bit
GO
Alter table Aa_Employee_Type Alter Column Is_Symmetry_Nra bit
GO
Alter table Aa_Employee_Type Alter Column Update_Count int
GO
Alter table Aa_Employee_Type Alter Column Updated_By int
GO
Alter table Aa_Employee_Type Alter Column Updated_On datetime
GO
Alter table Aa_Eor Alter Column Accountmate_Db varchar(45)
GO
Alter table Aa_Eor Alter Column Addr_Line_1 varchar(50)
GO
Alter table Aa_Eor Alter Column Addr_Line_2 varchar(45)
GO
Alter table Aa_Eor Alter Column City varchar(50)
GO
Alter table Aa_Eor Alter Column Corp_Code varchar(8)
GO
Alter table Aa_Eor Alter Column Corp_Name varchar(45)
GO
Alter table Aa_Eor Alter Column Country varchar(25)
GO
Alter table Aa_Eor Alter Column Dba_Name varchar(45)
GO
Alter table Aa_Eor Alter Column Employer_Number varchar(10)
GO
Alter table Aa_Eor Alter Column Eor_Id tinyint NOT NULL
GO
Alter table Aa_Eor Alter Column Export_Path varchar(255)
GO
Alter table Aa_Eor Alter Column Fed_Id varchar(10)
GO
Alter table Aa_Eor Alter Column Is_Active bit
GO
Alter table Aa_Eor Alter Column Is_Deleted bit
GO
Alter table Aa_Eor Alter Column Is_Force_Sui_On_Res bit
GO
Alter table Aa_Eor Alter Column Last_Invoice_Num bigint
GO
Alter table Aa_Eor Alter Column Legal_Name varchar(45)
GO
Alter table Aa_Eor Alter Column Logo_Path varchar(200)
GO
Alter table Aa_Eor Alter Column Mastertax_Code varchar(10)
GO
Alter table Aa_Eor Alter Column Max_Pmt_Amt decimal(18,2)
GO
Alter table Aa_Eor Alter Column State varchar(15)
GO
Alter table Aa_Eor Alter Column Sui_Id varchar(20)
GO
Alter table Aa_Eor Alter Column Update_Count int
GO
Alter table Aa_Eor Alter Column Updated_By int
GO
Alter table Aa_Eor Alter Column Updated_On datetime
GO
Alter table Aa_Eor Alter Column Zip varchar(10)
GO
Alter table Aa_Eor_Invoice_Num Alter Column Eor_Id tinyint
GO
Alter table Aa_Eor_Invoice_Num Alter Column Eor_Invoice_Num_Id tinyint NOT NULL
GO
Alter table Aa_Eor_Invoice_Num Alter Column Last_Invoice_Num bigint
GO
Alter table Aa_Eor_Invoice_Num Alter Column Lock_Datetime datetime
GO
Alter table Aa_Eor_Invoice_Num Alter Column Lock_Number BIGINT
GO
Alter table Aa_Eor_Invoice_Num Alter Column Lock_User int
GO
Alter table Aa_Eor_State Alter Column Aa_Eor_State_Id smallint NOT NULL
GO
Alter table Aa_Eor_State Alter Column Accountmate_Db varchar(45)
GO
Alter table Aa_Eor_State Alter Column Employer_State_Id_Number varchar(25)
GO
Alter table Aa_Eor_State Alter Column Eor_Id tinyint
GO
Alter table Aa_Eor_State Alter Column State varchar(2)
GO
Alter table Aa_Eor_State Alter Column State_Unemployment_Number varchar(25)
GO
Alter table Aa_Eor_Status Alter Column Eor_Id tinyint
GO
Alter table Aa_Eor_Status Alter Column Eor_Status varchar(20)
GO
Alter table Aa_Eor_Status Alter Column Eor_Year varchar(4)
GO
Alter table Aa_Eor_Status Alter Column Update_Count int
GO
Alter table Aa_Eor_Status Alter Column Updated_By int
GO
Alter table Aa_Eor_Status Alter Column Updated_On datetime
GO
Alter table Aa_Eor_Status Alter Column W2_Eor_Status_Id int NOT NULL
GO
Alter table Aa_Eor_Sui Alter Column Created_On datetime
GO
Alter table Aa_Eor_Sui Alter Column Effective_Date date
GO
Alter table Aa_Eor_Sui Alter Column Eor_Id tinyint
GO
Alter table Aa_Eor_Sui Alter Column Eor_Sui_Id int NOT NULL
GO
Alter table Aa_Eor_Sui Alter Column Import_Datetime datetime
GO
Alter table Aa_Eor_Sui Alter Column Import_File_Name varchar(255)
GO
Alter table Aa_Eor_Sui Alter Column Is_Deleted bit
GO
Alter table Aa_Eor_Sui Alter Column Is_Include_Other_State_Sui_Wages_In_Ytd bit
GO
Alter table Aa_Eor_Sui Alter Column Rate decimal(16,6)
GO
Alter table Aa_Eor_Sui Alter Column State varchar(2)
GO
Alter table Aa_Eor_Sui Alter Column Update_Count int
GO
Alter table Aa_Eor_Sui Alter Column Updated_By int
GO
Alter table Aa_Eor_Sui Alter Column Updated_On datetime
GO
Alter table Aa_Eor_Sui Alter Column Year int
GO
Alter table Aa_Sequence Alter Column Sequence int NOT NULL
GO
Alter table Aa_Sequence Alter Column Word varchar(25)
GO
Alter table Aa_Signatory Alter Column Addr_Line_1 varchar(50)
GO
Alter table Aa_Signatory Alter Column Addr_Line_2 varchar(50)
GO
Alter table Aa_Signatory Alter Column City varchar(50)
GO
Alter table Aa_Signatory Alter Column Country varchar(25)
GO
Alter table Aa_Signatory Alter Column Created_On datetime
GO
Alter table Aa_Signatory Alter Column Email varchar(100)
GO
Alter table Aa_Signatory Alter Column Eor_Id tinyint
GO
Alter table Aa_Signatory Alter Column Fax varchar(20)
GO
Alter table Aa_Signatory Alter Column Is_Deleted bit
GO
Alter table Aa_Signatory Alter Column Phone1 varchar(20)
GO
Alter table Aa_Signatory Alter Column Phone2 varchar(20)
GO
Alter table Aa_Signatory Alter Column Signatory_Id int NOT NULL
GO
Alter table Aa_Signatory Alter Column Signatory_Name varchar(50)
GO
Alter table Aa_Signatory Alter Column Signatory_Number varchar(10)
GO
Alter table Aa_Signatory Alter Column State varchar(15)
GO
Alter table Aa_Signatory Alter Column Update_Count int
GO
Alter table Aa_Signatory Alter Column Updated_By int
GO
Alter table Aa_Signatory Alter Column Updated_On datetime
GO
Alter table Aa_Signatory Alter Column Zip varchar(10)
GO
Alter table As_Day_Type_Code Alter Column Day_Type_Code varchar(15)
GO
Alter table As_Day_Type_Code Alter Column Day_Type_Group varchar(5)
GO
Alter table As_Day_Type_Code Alter Column Description varchar(255)
GO
Alter table As_Day_Type_Code Alter Column Sort_Order int
GO
Alter table As_Expense_Assignment Alter Column Budget_Type_Id tinyint
GO
Alter table As_Expense_Assignment Alter Column Client_Id int
GO
Alter table As_Expense_Assignment Alter Column Contract_Id int
GO
Alter table As_Expense_Assignment Alter Column Effective_Date date
GO
Alter table As_Expense_Assignment Alter Column Expense_Assignment_Id int NOT NULL
GO
Alter table As_Expense_Assignment Alter Column Expense_Definition_Id smallint
GO
Alter table As_Expense_Assignment Alter Column Hire_Location_Id smallint
GO
Alter table As_Expense_Assignment Alter Column Is_Deleted bit
GO
Alter table As_Expense_Assignment Alter Column Is_Prod varchar(5)
GO
Alter table As_Expense_Assignment Alter Column Schedule_Id int
GO
Alter table As_Expense_Assignment Alter Column Schedule_Occupation_Id int
GO
Alter table As_Expense_Assignment Alter Column Tk1_Val varchar(20)
GO
Alter table As_Expense_Assignment Alter Column Tk10_Val varchar(20)
GO
Alter table As_Expense_Assignment Alter Column Tk2_Val varchar(20)
GO
Alter table As_Expense_Assignment Alter Column Tk3_Val varchar(20)
GO
Alter table As_Expense_Assignment Alter Column Tk4_Val varchar(20)
GO
Alter table As_Expense_Assignment Alter Column Tk5_Val varchar(20)
GO
Alter table As_Expense_Assignment Alter Column Tk6_Val varchar(20)
GO
Alter table As_Expense_Assignment Alter Column Tk7_Val varchar(20)
GO
Alter table As_Expense_Assignment Alter Column Tk8_Val varchar(20)
GO
Alter table As_Expense_Assignment Alter Column Tk9_Val varchar(20)
GO
Alter table As_Expense_Assignment Alter Column Union_Contract_Id int
GO
Alter table As_Expense_Assignment Alter Column Update_Count int
GO
Alter table As_Expense_Assignment Alter Column Updated_By int
GO
Alter table As_Expense_Assignment Alter Column Updated_On datetime
GO
Alter table As_Expense_Assignment Alter Column Work_Zone varchar(20)
GO
Alter table As_Expense_Definition Alter Column Am_Pay_Code varchar(5)
GO
Alter table As_Expense_Definition Alter Column Expense_Code varchar(5)
GO
Alter table As_Expense_Definition Alter Column Expense_Definition_Id smallint NOT NULL
GO
Alter table As_Expense_Definition Alter Column Expense_Description varchar(255)
GO
Alter table As_Expense_Definition Alter Column Expense_Name varchar(45)
GO
Alter table As_Expense_Definition Alter Column Is_Allow_Pay_Sep_Check bit
GO
Alter table As_Expense_Definition Alter Column Is_Deleted bit
GO
Alter table As_Expense_Definition Alter Column Is_Fringeable bit
GO
Alter table As_Expense_Definition Alter Column Is_Taxable bit
GO
Alter table As_Expense_Definition Alter Column Scale_Rate decimal(16,6)
GO
Alter table As_Expense_Definition Alter Column Update_Count int
GO
Alter table As_Expense_Definition Alter Column Updated_By int
GO
Alter table As_Expense_Definition Alter Column Updated_On datetime
GO
Alter table As_Expense_Scale_Rate Alter Column Contract_Id int
GO
Alter table As_Expense_Scale_Rate Alter Column Expense_Definition_Id smallint
GO
Alter table As_Expense_Scale_Rate Alter Column Expense_Scale_Rate_Id int NOT NULL
GO
Alter table As_Expense_Scale_Rate Alter Column Is_Deleted bit
GO
Alter table As_Expense_Scale_Rate Alter Column Scale_Rate decimal(16,6)
GO
Alter table As_Expense_Scale_Rate Alter Column Update_Count int
GO
Alter table As_Expense_Scale_Rate Alter Column Updated_By int
GO
Alter table As_Expense_Scale_Rate Alter Column Updated_On datetime
GO
Alter table As_Other_Pay_Assignment Alter Column Budget_Type_Id tinyint
GO
Alter table As_Other_Pay_Assignment Alter Column Client_Id int
GO
Alter table As_Other_Pay_Assignment Alter Column Contract_Id int
GO
Alter table As_Other_Pay_Assignment Alter Column Effective_Date date
GO
Alter table As_Other_Pay_Assignment Alter Column Hire_Location_Id smallint
GO
Alter table As_Other_Pay_Assignment Alter Column Is_Deleted bit
GO
Alter table As_Other_Pay_Assignment Alter Column Is_Prod varchar(5)
GO
Alter table As_Other_Pay_Assignment Alter Column Other_Pay_Assignment_Id int NOT NULL
GO
Alter table As_Other_Pay_Assignment Alter Column Other_Pay_Definition_Id smallint
GO
Alter table As_Other_Pay_Assignment Alter Column Schedule_Id int
GO
Alter table As_Other_Pay_Assignment Alter Column Schedule_Occupation_Id int
GO
Alter table As_Other_Pay_Assignment Alter Column Tk1_Val varchar(20)
GO
Alter table As_Other_Pay_Assignment Alter Column Tk10_Val varchar(20)
GO
Alter table As_Other_Pay_Assignment Alter Column Tk2_Val varchar(20)
GO
Alter table As_Other_Pay_Assignment Alter Column Tk3_Val varchar(20)
GO
Alter table As_Other_Pay_Assignment Alter Column Tk4_Val varchar(20)
GO
Alter table As_Other_Pay_Assignment Alter Column Tk5_Val varchar(20)
GO
Alter table As_Other_Pay_Assignment Alter Column Tk6_Val varchar(20)
GO
Alter table As_Other_Pay_Assignment Alter Column Tk7_Val varchar(20)
GO
Alter table As_Other_Pay_Assignment Alter Column Tk8_Val varchar(20)
GO
Alter table As_Other_Pay_Assignment Alter Column Tk9_Val varchar(20)
GO
Alter table As_Other_Pay_Assignment Alter Column Union_Contract_Id int
GO
Alter table As_Other_Pay_Assignment Alter Column Update_Count int
GO
Alter table As_Other_Pay_Assignment Alter Column Updated_By int
GO
Alter table As_Other_Pay_Assignment Alter Column Updated_On datetime
GO
Alter table As_Other_Pay_Assignment Alter Column Work_Zone varchar(20)
GO
Alter table As_Other_Pay_Definition Alter Column Am_Pay_Code varchar(5)
GO
Alter table As_Other_Pay_Definition Alter Column Description varchar(255)
GO
Alter table As_Other_Pay_Definition Alter Column Is_Affects_Ot_Rate bit
GO
Alter table As_Other_Pay_Definition Alter Column Is_Deleted bit
GO
Alter table As_Other_Pay_Definition Alter Column Is_Pay_Using_Occ_Scale_Rate bit
GO
Alter table As_Other_Pay_Definition Alter Column Is_Supplemental_Pay bit
GO
Alter table As_Other_Pay_Definition Alter Column Other_Pay_Code varchar(15)
GO
Alter table As_Other_Pay_Definition Alter Column Other_Pay_Definition_Id smallint NOT NULL
GO
Alter table As_Other_Pay_Definition Alter Column Scale_Rate decimal(16,6)
GO
Alter table As_Other_Pay_Definition Alter Column Update_Count int
GO
Alter table As_Other_Pay_Definition Alter Column Updated_By int
GO
Alter table As_Other_Pay_Definition Alter Column Updated_On datetime
GO
Alter table As_Other_Pay_Scale_Rate Alter Column Contract_Id int
GO
Alter table As_Other_Pay_Scale_Rate Alter Column Is_Affects_Ot_Rate bit
GO
Alter table As_Other_Pay_Scale_Rate Alter Column Is_Deleted bit
GO
Alter table As_Other_Pay_Scale_Rate Alter Column Other_Pay_Definition_Id smallint
GO
Alter table As_Other_Pay_Scale_Rate Alter Column Other_Pay_Scale_Rate_Id smallint NOT NULL
GO
Alter table As_Other_Pay_Scale_Rate Alter Column Scale_Rate decimal(16,6)
GO
Alter table As_Other_Pay_Scale_Rate Alter Column Update_Count int
GO
Alter table As_Other_Pay_Scale_Rate Alter Column Updated_By int
GO
Alter table As_Other_Pay_Scale_Rate Alter Column Updated_On datetime
GO
Alter table Ax_Agent Alter Column Addr_Line_1 varchar(50)
GO
Alter table Ax_Agent Alter Column Addr_Line_2 varchar(50)
GO
Alter table Ax_Agent Alter Column Agent_Id int NOT NULL
GO
Alter table Ax_Agent Alter Column Agent_Name varchar(40)
GO
Alter table Ax_Agent Alter Column Agent_Num varchar(10)
GO
Alter table Ax_Agent Alter Column City varchar(50)
GO
Alter table Ax_Agent Alter Column Country varchar(25)
GO
Alter table Ax_Agent Alter Column Created_On datetime
GO
Alter table Ax_Agent Alter Column Email varchar(100)
GO
Alter table Ax_Agent Alter Column Fax varchar(20)
GO
Alter table Ax_Agent Alter Column Is_Active bit
GO
Alter table Ax_Agent Alter Column Is_Deleted bit
GO
Alter table Ax_Agent Alter Column Phone1 varchar(20)
GO
Alter table Ax_Agent Alter Column Phone2 varchar(20)
GO
Alter table Ax_Agent Alter Column State varchar(15)
GO
Alter table Ax_Agent Alter Column Update_Count int
GO
Alter table Ax_Agent Alter Column Updated_By int
GO
Alter table Ax_Agent Alter Column Updated_On datetime
GO
Alter table Ax_Agent Alter Column Zip varchar(10)
GO
Alter table Ax_Disk_Format Alter Column Am_Customer_Num varchar(10)
GO
Alter table Ax_Disk_Format Alter Column Disk_Format varchar(20)
GO
Alter table Ax_Disk_Format Alter Column Disk_Format_Id smallint NOT NULL
GO
Alter table Ax_Disk_Format Alter Column Is_Deleted bit
GO
Alter table Ax_Disk_Format Alter Column Update_Count int
GO
Alter table Ax_Disk_Format Alter Column Updated_By int
GO
Alter table Ax_Disk_Format Alter Column Updated_On datetime
GO
Alter table Ax_Office Alter Column Addr_City varchar(45)
GO
Alter table Ax_Office Alter Column Addr_Country varchar(25)
GO
Alter table Ax_Office Alter Column Addr_Line_1 varchar(45)
GO
Alter table Ax_Office Alter Column Addr_Line_2 varchar(45)
GO
Alter table Ax_Office Alter Column Addr_State varchar(15)
GO
Alter table Ax_Office Alter Column Addr_Zip varchar(10)
GO
Alter table Ax_Office Alter Column Check_Memo varchar(255)
GO
Alter table Ax_Office Alter Column Fax varchar(20)
GO
Alter table Ax_Office Alter Column Is_Deleted bit
GO
Alter table Ax_Office Alter Column Is_Virtual_Office bit
GO
Alter table Ax_Office Alter Column Mail_Server varchar(60)
GO
Alter table Ax_Office Alter Column Office_Abrev varchar(10)
GO
Alter table Ax_Office Alter Column Office_Id tinyint NOT NULL
GO
Alter table Ax_Office Alter Column Phone varchar(20)
GO
Alter table Ax_Office Alter Column Process_Center_Name varchar(45)
GO
Alter table Ax_Office Alter Column Update_Count int
GO
Alter table Ax_Office Alter Column Updated_By int
GO
Alter table Ax_Office Alter Column Updated_On datetime
GO
Alter table Ax_Product_Line Alter Column Acct_Mask varchar(30)
GO
Alter table Ax_Product_Line Alter Column Created_On datetime
GO
Alter table Ax_Product_Line Alter Column Description varchar(40)
GO
Alter table Ax_Product_Line Alter Column Is_Deleted bit
GO
Alter table Ax_Product_Line Alter Column Product_Line varchar(10)
GO
Alter table Ax_Product_Line Alter Column Product_Line_Id tinyint NOT NULL
GO
Alter table Ax_Product_Line Alter Column Status varchar(1)
GO
Alter table Ax_Product_Line Alter Column Update_Count int
GO
Alter table Ax_Product_Line Alter Column Updated_By int
GO
Alter table Ax_Product_Line Alter Column Updated_On datetime
GO
Alter table Ax_Sales_Person Alter Column Created_On datetime
GO
Alter table Ax_Sales_Person Alter Column Is_Active bit
GO
Alter table Ax_Sales_Person Alter Column Is_Deleted bit
GO
Alter table Ax_Sales_Person Alter Column Sales_Person_Id smallint NOT NULL
GO
Alter table Ax_Sales_Person Alter Column Sales_Person_Name varchar(30)
GO
Alter table Ax_Sales_Person Alter Column Salesperson_Code varchar(10)
GO
Alter table Ax_Sales_Person Alter Column Update_Count int
GO
Alter table Ax_Sales_Person Alter Column Updated_By int
GO
Alter table Ax_Sales_Person Alter Column Updated_On datetime
GO
Alter table Ax_Union_Holiday Alter Column Contract_Id int
GO
Alter table Ax_Union_Holiday Alter Column Holiday_Def_Id smallint
GO
Alter table Ax_Union_Holiday Alter Column Is_Deleted bit
GO
Alter table Ax_Union_Holiday Alter Column Union_Holiday_Id int NOT NULL
GO
Alter table Ax_Union_Holiday Alter Column Union_Local_Id int
GO
Alter table Ax_Union_Holiday Alter Column Update_Count int
GO
Alter table Ax_Union_Holiday Alter Column Updated_By int
GO
Alter table Ax_Union_Holiday Alter Column Updated_On datetime
GO
Alter table Ax_Union_Local Alter Column Addr_Line_1 varchar(50)
GO
Alter table Ax_Union_Local Alter Column Addr_Line_2 varchar(50)
GO
Alter table Ax_Union_Local Alter Column City varchar(50)
GO
Alter table Ax_Union_Local Alter Column Country varchar(25)
GO
Alter table Ax_Union_Local Alter Column Description varchar(255)
GO
Alter table Ax_Union_Local Alter Column Email varchar(100)
GO
Alter table Ax_Union_Local Alter Column Fax varchar(20)
GO
Alter table Ax_Union_Local Alter Column Is_Allow_Ot_Premium bit
GO
Alter table Ax_Union_Local Alter Column Is_Deleted bit
GO
Alter table Ax_Union_Local Alter Column Is_Non_Union bit
GO
Alter table Ax_Union_Local Alter Column Parent_Union varchar(20)
GO
Alter table Ax_Union_Local Alter Column Phone1 varchar(20)
GO
Alter table Ax_Union_Local Alter Column Phone2 varchar(20)
GO
Alter table Ax_Union_Local Alter Column State varchar(15)
GO
Alter table Ax_Union_Local Alter Column Union_Id varchar(20)
GO
Alter table Ax_Union_Local Alter Column Union_Local_Id int NOT NULL
GO
Alter table Ax_Union_Local Alter Column Update_Count int
GO
Alter table Ax_Union_Local Alter Column Updated_By int
GO
Alter table Ax_Union_Local Alter Column Updated_On datetime
GO
Alter table Ax_Union_Local Alter Column Zip varchar(10)
GO
Alter table Ax_Work_Comp_Def Alter Column Ax_Work_Comp_Def_Id smallint NOT NULL
GO
Alter table Ax_Work_Comp_Def Alter Column Contract_Type_Id smallint
GO
Alter table Ax_Work_Comp_Def Alter Column Description varchar(255)
GO
Alter table Ax_Work_Comp_Def Alter Column Is_Deleted bit
GO
Alter table Ax_Work_Comp_Def Alter Column Update_Count int
GO
Alter table Ax_Work_Comp_Def Alter Column Updated_By int
GO
Alter table Ax_Work_Comp_Def Alter Column Updated_On datetime
GO
Alter table Ax_Work_Comp_Def Alter Column Work_Comp_Type varchar(20)
GO
Alter table Ax_Work_Comp_Mapping Alter Column Am_Wcomp_Code varchar(15)
GO
Alter table Ax_Work_Comp_Mapping Alter Column Ax_Work_Comp_Def_Id smallint
GO
Alter table Ax_Work_Comp_Mapping Alter Column Ax_Work_Comp_Mapping_Id int NOT NULL
GO
Alter table Ax_Work_Comp_Mapping Alter Column Is_Deleted bit
GO
Alter table Ax_Work_Comp_Mapping Alter Column State varchar(5)
GO
Alter table Ax_Work_Comp_Mapping Alter Column Update_Count int
GO
Alter table Ax_Work_Comp_Mapping Alter Column Updated_By int
GO
Alter table Ax_Work_Comp_Mapping Alter Column Updated_On datetime
GO
Alter table Cc_Acct_Type Alter Column Acct_Type varchar(10)
GO
Alter table Cc_Acct_Type Alter Column Acct_Type_Id tinyint NOT NULL
GO
Alter table Cc_Acct_Type Alter Column Description varchar(40)
GO
Alter table Cc_Acct_Type Alter Column Is_Deleted bit
GO
Alter table Cc_Acct_Type Alter Column Update_Count int
GO
Alter table Cc_Acct_Type Alter Column Updated_By int
GO
Alter table Cc_Acct_Type Alter Column Updated_On datetime
GO
Alter table Cc_Benefit_Group Alter Column Addr_Line_1 varchar(50)
GO
Alter table Cc_Benefit_Group Alter Column Addr_Line_2 varchar(40)
GO
Alter table Cc_Benefit_Group Alter Column Benefit_Group varchar(10)
GO
Alter table Cc_Benefit_Group Alter Column Benefit_Group_Id tinyint NOT NULL
GO
Alter table Cc_Benefit_Group Alter Column City varchar(50)
GO
Alter table Cc_Benefit_Group Alter Column Country varchar(25)
GO
Alter table Cc_Benefit_Group Alter Column Description varchar(40)
GO
Alter table Cc_Benefit_Group Alter Column Email varchar(100)
GO
Alter table Cc_Benefit_Group Alter Column Is_Deleted bit
GO
Alter table Cc_Benefit_Group Alter Column Phone1 varchar(20)
GO
Alter table Cc_Benefit_Group Alter Column State varchar(15)
GO
Alter table Cc_Benefit_Group Alter Column Update_Count int
GO
Alter table Cc_Benefit_Group Alter Column Updated_By int
GO
Alter table Cc_Benefit_Group Alter Column Updated_On datetime
GO
Alter table Cc_Benefit_Group Alter Column Zip varchar(10)
GO
Alter table Cc_Cat_Type Alter Column Cat_Type varchar(10)
GO
Alter table Cc_Cat_Type Alter Column Cat_Type_Id int NOT NULL
GO
Alter table Cc_Cat_Type Alter Column Description varchar(40)
GO
Alter table Cc_Cat_Type Alter Column Eor_Id tinyint
GO
Alter table Cc_Cat_Type Alter Column Is_Deleted bit
GO
Alter table Cc_Cat_Type Alter Column Update_Count int
GO
Alter table Cc_Cat_Type Alter Column Updated_By int
GO
Alter table Cc_Cat_Type Alter Column Updated_On datetime
GO
Alter table Cc_Cost_Code Alter Column Acct_Type varchar(10)
GO
Alter table Cc_Cost_Code Alter Column Cost_Code_Id int NOT NULL
GO
Alter table Cc_Cost_Code Alter Column Description varchar(250)
GO
Alter table Cc_Cost_Code Alter Column Eor_Id tinyint
GO
Alter table Cc_Cost_Code Alter Column Is_Deleted bit
GO
Alter table Cc_Cost_Code Alter Column Tk1_Val varchar(20)
GO
Alter table Cc_Cost_Code Alter Column Tk10_Val varchar(20)
GO
Alter table Cc_Cost_Code Alter Column Tk2_Val varchar(20)
GO
Alter table Cc_Cost_Code Alter Column Tk3_Val varchar(20)
GO
Alter table Cc_Cost_Code Alter Column Tk4_Val varchar(20)
GO
Alter table Cc_Cost_Code Alter Column Tk5_Val varchar(20)
GO
Alter table Cc_Cost_Code Alter Column Tk6_Val varchar(20)
GO
Alter table Cc_Cost_Code Alter Column Tk7_Val varchar(20)
GO
Alter table Cc_Cost_Code Alter Column Tk8_Val varchar(20)
GO
Alter table Cc_Cost_Code Alter Column Tk9_Val varchar(20)
GO
Alter table Cc_Cost_Code Alter Column Update_Count int
GO
Alter table Cc_Cost_Code Alter Column Updated_By int
GO
Alter table Cc_Cost_Code Alter Column Updated_On datetime
GO
Alter table Cc_Cost_Group Alter Column Acct_Type varchar(10)
GO
Alter table Cc_Cost_Group Alter Column Cost_Group varchar(20)
GO
Alter table Cc_Cost_Group Alter Column Cost_Group_Id int NOT NULL
GO
Alter table Cc_Cost_Group Alter Column Description varchar(60)
GO
Alter table Cc_Cost_Group Alter Column Eor_Id tinyint
GO
Alter table Cc_Cost_Group Alter Column Is_Deleted bit
GO
Alter table Cc_Cost_Group Alter Column Update_Count int
GO
Alter table Cc_Cost_Group Alter Column Updated_By int
GO
Alter table Cc_Cost_Group Alter Column Updated_On datetime
GO
Alter table Cc_Cost_Group_Detail Alter Column Cat_Type_Id int
GO
Alter table Cc_Cost_Group_Detail Alter Column Cost_Code_Id int
GO
Alter table Cc_Cost_Group_Detail Alter Column Cost_Group_Detail_Id int NOT NULL
GO
Alter table Cc_Cost_Group_Detail Alter Column Cost_Group_Id int
GO
Alter table Cc_Cost_Group_Detail Alter Column Description varchar(250)
GO
Alter table Cc_Cost_Group_Detail Alter Column Is_Deleted bit
GO
Alter table Cc_Cost_Group_Detail Alter Column Update_Count int
GO
Alter table Cc_Cost_Group_Detail Alter Column Updated_By int
GO
Alter table Cc_Cost_Group_Detail Alter Column Updated_On datetime
GO
Alter table Cc_Cost_Group_Overhead Alter Column Cat_Type_Id int
GO
Alter table Cc_Cost_Group_Overhead Alter Column Cost_Group_Id int
GO
Alter table Cc_Cost_Group_Overhead Alter Column Cost_Overhead_Id int NOT NULL
GO
Alter table Cc_Cost_Group_Overhead Alter Column Eor_Id tinyint
GO
Alter table Cc_Cost_Group_Overhead Alter Column Is_Deleted bit
GO
Alter table Cc_Cost_Group_Overhead Alter Column Overhead_Type_Id smallint
GO
Alter table Cc_Cost_Group_Overhead Alter Column Tk1_Val varchar(20)
GO
Alter table Cc_Cost_Group_Overhead Alter Column Tk10_Val varchar(20)
GO
Alter table Cc_Cost_Group_Overhead Alter Column Tk2_Val varchar(20)
GO
Alter table Cc_Cost_Group_Overhead Alter Column Tk3_Val varchar(20)
GO
Alter table Cc_Cost_Group_Overhead Alter Column Tk4_Val varchar(20)
GO
Alter table Cc_Cost_Group_Overhead Alter Column Tk5_Val varchar(20)
GO
Alter table Cc_Cost_Group_Overhead Alter Column Tk6_Val varchar(20)
GO
Alter table Cc_Cost_Group_Overhead Alter Column Tk7_Val varchar(20)
GO
Alter table Cc_Cost_Group_Overhead Alter Column Tk8_Val varchar(20)
GO
Alter table Cc_Cost_Group_Overhead Alter Column Tk9_Val varchar(20)
GO
Alter table Cc_Cost_Group_Overhead Alter Column Update_Count int
GO
Alter table Cc_Cost_Group_Overhead Alter Column Updated_By int
GO
Alter table Cc_Cost_Group_Overhead Alter Column Updated_On datetime
GO
Alter table Cc_Overhead_Type Alter Column Description varchar(40)
GO
Alter table Cc_Overhead_Type Alter Column Eor_Id tinyint
GO
Alter table Cc_Overhead_Type Alter Column Is_Deleted bit
GO
Alter table Cc_Overhead_Type Alter Column Overhead_Type varchar(10)
GO
Alter table Cc_Overhead_Type Alter Column Overhead_Type_Id smallint NOT NULL
GO
Alter table Cc_Overhead_Type Alter Column Update_Count int
GO
Alter table Cc_Overhead_Type Alter Column Updated_By int
GO
Alter table Cc_Overhead_Type Alter Column Updated_On datetime
GO
Alter table Cf_Fee_Class Alter Column Created_On datetime
GO
Alter table Cf_Fee_Class Alter Column Description varchar(40)
GO
Alter table Cf_Fee_Class Alter Column Fee_Class varchar(10)
GO
Alter table Cf_Fee_Class Alter Column Fee_Class_Id tinyint NOT NULL
GO
Alter table Cf_Fee_Class Alter Column Is_Commission bit
GO
Alter table Cf_Fee_Class Alter Column Is_Deleted bit
GO
Alter table Cf_Fee_Class Alter Column Is_Handle bit
GO
Alter table Cf_Fee_Class Alter Column Is_Pension bit
GO
Alter table Cf_Fee_Class Alter Column Is_Taxable bit
GO
Alter table Cf_Fee_Class Alter Column Is_Wc bit
GO
Alter table Cf_Fee_Class Alter Column Update_Count int
GO
Alter table Cf_Fee_Class Alter Column Updated_By int
GO
Alter table Cf_Fee_Class Alter Column Updated_On datetime
GO
Alter table Cf_Fee_Gl Alter Column Created_On datetime
GO
Alter table Cf_Fee_Gl Alter Column Distribution decimal(9,6)
GO
Alter table Cf_Fee_Gl Alter Column Fee_Gl_Id int NOT NULL
GO
Alter table Cf_Fee_Gl Alter Column Fee_Type_Id int
GO
Alter table Cf_Fee_Gl Alter Column Glacct_Id int
GO
Alter table Cf_Fee_Gl Alter Column Is_Deleted bit
GO
Alter table Cf_Fee_Gl Alter Column Update_Count int
GO
Alter table Cf_Fee_Gl Alter Column Updated_By int
GO
Alter table Cf_Fee_Gl Alter Column Updated_On datetime
GO
Alter table Cf_Fee_Type Alter Column Cap_Person_Day_Invoice_Amt decimal(16,2)
GO
Alter table Cf_Fee_Type Alter Column Cap_Person_Invoice_Amt decimal(16,2)
GO
Alter table Cf_Fee_Type Alter Column Cap_Person_Period_Invoice_Amt decimal(16,2)
GO
Alter table Cf_Fee_Type Alter Column Cap_Total_Invoice_Amt decimal(16,2)
GO
Alter table Cf_Fee_Type Alter Column Cap_Ytd_Limit_Amt decimal(16,2)
GO
Alter table Cf_Fee_Type Alter Column Category varchar(20)
GO
Alter table Cf_Fee_Type Alter Column Contract_Id int
GO
Alter table Cf_Fee_Type Alter Column Created_On datetime
GO
Alter table Cf_Fee_Type Alter Column Description varchar(40)
GO
Alter table Cf_Fee_Type Alter Column Fee_Employee_Type varchar(15)
GO
Alter table Cf_Fee_Type Alter Column Fee_Type varchar(20)
GO
Alter table Cf_Fee_Type Alter Column Fee_Type_Id int NOT NULL
GO
Alter table Cf_Fee_Type Alter Column Glacct_Id int
GO
Alter table Cf_Fee_Type Alter Column Is_Allow_For_Batch bit
GO
Alter table Cf_Fee_Type Alter Column Is_Based_On_Location bit
GO
Alter table Cf_Fee_Type Alter Column Is_Based_On_Wcomp bit
GO
Alter table Cf_Fee_Type Alter Column Is_Calc_On_Expense_Nontaxable bit
GO
Alter table Cf_Fee_Type Alter Column Is_Calc_On_Expense_Taxable bit
GO
Alter table Cf_Fee_Type Alter Column Is_Calc_On_Fringes bit
GO
Alter table Cf_Fee_Type Alter Column Is_Calc_On_Gross_Nontaxable bit
GO
Alter table Cf_Fee_Type Alter Column Is_Calc_On_Gross_Taxable bit
GO
Alter table Cf_Fee_Type Alter Column Is_Calc_On_Invoice_Total bit
GO
Alter table Cf_Fee_Type Alter Column Is_Calc_On_Taxes bit
GO
Alter table Cf_Fee_Type Alter Column Is_Calc_On_Wcomp bit
GO
Alter table Cf_Fee_Type Alter Column Is_Deleted bit
GO
Alter table Cf_Fee_Type Alter Column Is_Exclude_Wcomp bit
GO
Alter table Cf_Fee_Type Alter Column Is_Gl_Breakdown bit
GO
Alter table Cf_Fee_Type Alter Column Is_Replace_Billing_Taxes bit
GO
Alter table Cf_Fee_Type Alter Column Min_Invoice_Amt decimal(16,2)
GO
Alter table Cf_Fee_Type Alter Column Min_Person_Day_Invoice_Amt decimal(16,2)
GO
Alter table Cf_Fee_Type Alter Column Min_Person_Invoice_Amt decimal(16,2)
GO
Alter table Cf_Fee_Type Alter Column Min_Person_Period_Invoice_Amt decimal(16,2)
GO
Alter table Cf_Fee_Type Alter Column Not_Before_Client_Payroll_Weeks int
GO
Alter table Cf_Fee_Type Alter Column Not_Before_Client_Total_Gross decimal(16,2)
GO
Alter table Cf_Fee_Type Alter Column Not_Before_Pay_Date date
GO
Alter table Cf_Fee_Type Alter Column Overhead_Type_Cc_Id SMALLINT
GO
Alter table Cf_Fee_Type Alter Column Overhead_Type_Id smallint
GO
Alter table Cf_Fee_Type Alter Column Overhead_Type_Uf_Id SMALLINT
GO
Alter table Cf_Fee_Type Alter Column Rate decimal(16,6)
GO
Alter table Cf_Fee_Type Alter Column Rate_Type varchar(20)
GO
Alter table Cf_Fee_Type Alter Column Status varchar(1)
GO
Alter table Cf_Fee_Type Alter Column Union_Local_Id int
GO
Alter table Cf_Fee_Type Alter Column Update_Count int
GO
Alter table Cf_Fee_Type Alter Column Updated_By int
GO
Alter table Cf_Fee_Type Alter Column Updated_On datetime
GO
Alter table Cf_Fee_Wcomp Alter Column Client_Id int
GO
Alter table Cf_Fee_Wcomp Alter Column Created_On datetime
GO
Alter table Cf_Fee_Wcomp Alter Column Eor_Id tinyint
GO
Alter table Cf_Fee_Wcomp Alter Column Fee_Type_Id int
GO
Alter table Cf_Fee_Wcomp Alter Column Fee_Wcomp_Id int NOT NULL
GO
Alter table Cf_Fee_Wcomp Alter Column Is_Deleted bit
GO
Alter table Cf_Fee_Wcomp Alter Column Update_Count int
GO
Alter table Cf_Fee_Wcomp Alter Column Updated_By int
GO
Alter table Cf_Fee_Wcomp Alter Column Updated_On datetime
GO
Alter table Cf_Fee_Wcomp Alter Column Work_Comp_Type varchar(20)
GO
Alter table Cf_Wc_Code Alter Column Description varchar(40)
GO
Alter table Cf_Wc_Code Alter Column Is_Deleted bit
GO
Alter table Cf_Wc_Code Alter Column Update_Count int
GO
Alter table Cf_Wc_Code Alter Column Updated_By int
GO
Alter table Cf_Wc_Code Alter Column Updated_On datetime
GO
Alter table Cf_Wc_Code Alter Column Wc_Code varchar(10)
GO
Alter table Cf_Wc_Code Alter Column Wc_Code_Id smallint NOT NULL
GO
Alter table Cf_Wc_Group Alter Column Description varchar(40)
GO
Alter table Cf_Wc_Group Alter Column Exp_Gl_Acct varchar(30)
GO
Alter table Cf_Wc_Group Alter Column Exp_Ratio decimal(16,4)
GO
Alter table Cf_Wc_Group Alter Column Is_Active bit
GO
Alter table Cf_Wc_Group Alter Column Is_Deleted bit
GO
Alter table Cf_Wc_Group Alter Column Is_Exclude_Corp bit
GO
Alter table Cf_Wc_Group Alter Column Is_Ot_Premium bit
GO
Alter table Cf_Wc_Group Alter Column Lia_Gl_Acct varchar(30)
GO
Alter table Cf_Wc_Group Alter Column Rev_Gl_Acct varchar(30)
GO
Alter table Cf_Wc_Group Alter Column Update_Count int
GO
Alter table Cf_Wc_Group Alter Column Updated_By int
GO
Alter table Cf_Wc_Group Alter Column Updated_On datetime
GO
Alter table Cf_Wc_Group Alter Column Wc_Group varchar(10)
GO
Alter table Cf_Wc_Group Alter Column Wc_Group_Id int NOT NULL
GO
Alter table Cf_Wc_State Alter Column Effective_Date date
GO
Alter table Cf_Wc_State Alter Column Import_Datetime datetime
GO
Alter table Cf_Wc_State Alter Column Import_File_Name varchar(255)
GO
Alter table Cf_Wc_State Alter Column Is_Based_On_Hours bit
GO
Alter table Cf_Wc_State Alter Column Is_Deleted bit
GO
Alter table Cf_Wc_State Alter Column Is_Employee_Workers_Comp bit
GO
Alter table Cf_Wc_State Alter Column Is_Exclude_Corp bit
GO
Alter table Cf_Wc_State Alter Column Limit decimal(16,4)
GO
Alter table Cf_Wc_State Alter Column Rate decimal(16,6)
GO
Alter table Cf_Wc_State Alter Column State varchar(2)
GO
Alter table Cf_Wc_State Alter Column Update_Count int
GO
Alter table Cf_Wc_State Alter Column Updated_By int
GO
Alter table Cf_Wc_State Alter Column Updated_On datetime
GO
Alter table Cf_Wc_State Alter Column Wc_Code_Id smallint
GO
Alter table Cf_Wc_State Alter Column Wc_Group_Id int
GO
Alter table Cf_Wc_State Alter Column Wc_State_Id int NOT NULL
GO
Alter table Cl_Benefit_Project_Mapping Alter Column Benefit_Project varchar(10)
GO
Alter table Cl_Benefit_Project_Mapping Alter Column Benefit_Project_Description varchar(255)
GO
Alter table Cl_Benefit_Project_Mapping Alter Column Benefit_Project_Id tinyint
GO
Alter table Cl_Benefit_Project_Mapping Alter Column Is_Deleted bit
GO
Alter table Cl_Benefit_Project_Mapping Alter Column Update_Count int
GO
Alter table Cl_Benefit_Project_Mapping Alter Column Updated_By int
GO
Alter table Cl_Benefit_Project_Mapping Alter Column Updated_On datetime
GO
Alter table Cl_Benefit_Project_Mapping Alter Column Value_Number decimal(12,6)
GO
Alter table Cl_Benefit_Sub_Project_Mapping Alter Column Benefit_Sub_Project varchar(10)
GO
Alter table Cl_Benefit_Sub_Project_Mapping Alter Column Benefit_Sub_Project_Id tinyint
GO
Alter table Cl_Benefit_Sub_Project_Mapping Alter Column Benefit_SubProject_Description varchar(255)
GO
Alter table Cl_Benefit_Sub_Project_Mapping Alter Column Is_Deleted bit
GO
Alter table Cl_Benefit_Sub_Project_Mapping Alter Column Update_Count int
GO
Alter table Cl_Benefit_Sub_Project_Mapping Alter Column Updated_By int
GO
Alter table Cl_Benefit_Sub_Project_Mapping Alter Column Updated_On datetime
GO
Alter table Cl_Benefit_Sub_Project_Mapping Alter Column Value_Number decimal(12,6)
GO
Alter table Cl_Budget_Type Alter Column Budget_Type varchar(20)
GO
Alter table Cl_Budget_Type Alter Column Budget_Type_Description varchar(255)
GO
Alter table Cl_Budget_Type Alter Column Budget_Type_Id tinyint
GO
Alter table Cl_Budget_Type Alter Column Is_Deleted bit
GO
Alter table Cl_Budget_Type Alter Column Update_Count int
GO
Alter table Cl_Budget_Type Alter Column Updated_By int
GO
Alter table Cl_Budget_Type Alter Column Updated_On datetime
GO
Alter table Cl_Budget_Type Alter Column Value_Number decimal(12,6)
GO
Alter table Cl_Client Alter Column Am_Customer_Num varchar(15)
GO
Alter table Cl_Client Alter Column Check_Stub_Detail varchar(15)
GO
Alter table Cl_Client Alter Column Client_Billing_Pool_Id smallint
GO
Alter table Cl_Client Alter Column Client_Coordinator_Email varchar(150)
GO
Alter table Cl_Client Alter Column Client_Id int NOT NULL
GO
Alter table Cl_Client Alter Column Client_Name varchar(100)
GO
Alter table Cl_Client Alter Column Client_Parent_Id int
GO
Alter table Cl_Client Alter Column Client_Prod_Id int
GO
Alter table Cl_Client Alter Column Client_R10_Id int
GO
Alter table Cl_Client Alter Column Client_Type_Id tinyint
GO
Alter table Cl_Client Alter Column Cost_Group_Id int
GO
Alter table Cl_Client Alter Column Created_On datetime
GO
Alter table Cl_Client Alter Column Credit_Limit decimal(18,2)
GO
Alter table Cl_Client Alter Column Credit_Terms varchar(10)
GO
Alter table Cl_Client Alter Column Department_Id tinyint
GO
Alter table Cl_Client Alter Column Disk_Format_Id smallint
GO
Alter table Cl_Client Alter Column Eor_Id tinyint
GO
Alter table Cl_Client Alter Column External_Client_Id varchar(40)
GO
Alter table Cl_Client Alter Column External_Client_Id_Len smallint
GO
Alter table Cl_Client Alter Column Fein_Number varchar(10)
GO
Alter table Cl_Client Alter Column has_outstanding_balance tinyint
GO
Alter table Cl_Client Alter Column Home_Venue varchar(10)
GO
Alter table Cl_Client Alter Column Ignore_Premium_Ot smallint
GO
Alter table Cl_Client Alter Column incl_gold_hrs_in_weekly_gty smallint
GO
Alter table Cl_Client Alter Column Is_Active bit
GO
Alter table Cl_Client Alter Column Is_Allow_Client_Use bit
GO
Alter table Cl_Client Alter Column Is_Allow_Employee_Punches bit
GO
Alter table Cl_Client Alter Column Is_Auto_Timecard_Refresh bit
GO
Alter table Cl_Client Alter Column Is_Calc_Taxes bit
GO
Alter table Cl_Client Alter Column Is_Deleted bit
GO
Alter table Cl_Client Alter Column Is_Egnyte bit
GO
Alter table Cl_Client Alter Column Is_Force_No_Fringe_Calc bit
GO
Alter table Cl_Client Alter Column Is_Force_Sui_On_Res bit
GO
Alter table Cl_Client Alter Column Is_Force_Wc_On_Res bit
GO
Alter table Cl_Client Alter Column Is_Hide_Gross_From_Project_User bit
GO
Alter table Cl_Client Alter Column Is_No_Bill_Futa_Cr bit
GO
Alter table Cl_Client Alter Column Is_No_Billing_Cutoffs bit
GO
Alter table Cl_Client Alter Column Is_Send_Check_To_Client bit
GO
Alter table Cl_Client Alter Column Is_Sick_Time_Accrual bit
GO
Alter table Cl_Client Alter Column Is_Unlock_Comm_Occ_Pay_Rates bit
GO
Alter table Cl_Client Alter Column Is_Use_Costcode_Mapping bit
GO
Alter table Cl_Client Alter Column Is_Wage_Base_Per_Client bit
GO
Alter table Cl_Client Alter Column Is_Waive_Mp bit
GO
Alter table Cl_Client Alter Column Max_Invoice_Amt decimal(18,2)
GO
Alter table Cl_Client Alter Column Producers_Week_Sow varchar(10)
GO
Alter table Cl_Client Alter Column Product_Line_Id tinyint
GO
Alter table Cl_Client Alter Column Project_Special_Rule_Id smallint
GO
Alter table Cl_Client Alter Column Report_Group_Id smallint
GO
Alter table Cl_Client Alter Column Start_Of_Producers_Week date
GO
Alter table Cl_Client Alter Column Start_Of_Work_Period date
GO
Alter table Cl_Client Alter Column Time_Card_Sow varchar(10)
GO
Alter table Cl_Client Alter Column Tracking_Key_Set_Id smallint
GO
Alter table Cl_Client Alter Column Update_Count int
GO
Alter table Cl_Client Alter Column Updated_By int
GO
Alter table Cl_Client Alter Column Updated_On datetime
GO
Alter table Cl_Client Alter Column User_Id_Prefix varchar(20)
GO
Alter table Cl_Client Alter Column Wc_Group_Id int
GO
Alter table Cl_Client Alter Column Wcomp_Type_Code varchar(15)
GO
Alter table Cl_Client_Benefit_Grp Alter Column Benefit_Group_Id tinyint
GO
Alter table Cl_Client_Benefit_Grp Alter Column Benefit_Grp_Id varchar(10)
GO
Alter table Cl_Client_Benefit_Grp Alter Column Client_Benefit_Grp_Id int NOT NULL
GO
Alter table Cl_Client_Benefit_Grp Alter Column Client_Id int
GO
Alter table Cl_Client_Benefit_Grp Alter Column Created_On datetime
GO
Alter table Cl_Client_Benefit_Grp Alter Column Is_Deleted bit
GO
Alter table Cl_Client_Benefit_Grp Alter Column Update_Count int
GO
Alter table Cl_Client_Benefit_Grp Alter Column Updated_By int
GO
Alter table Cl_Client_Benefit_Grp Alter Column Updated_On datetime
GO
Alter table Cl_Client_Billing_Contact Alter Column Addr_Line_1 varchar(50)
GO
Alter table Cl_Client_Billing_Contact Alter Column Addr_Line_2 varchar(50)
GO
Alter table Cl_Client_Billing_Contact Alter Column Addr_Type varchar(10)
GO
Alter table Cl_Client_Billing_Contact Alter Column Am_Customer_Num varchar(10)
GO
Alter table Cl_Client_Billing_Contact Alter Column City varchar(50)
GO
Alter table Cl_Client_Billing_Contact Alter Column Client_Billing_Contact_Id int NOT NULL
GO
Alter table Cl_Client_Billing_Contact Alter Column Client_Id int
GO
Alter table Cl_Client_Billing_Contact Alter Column Contact_First_Name varchar(50)
GO
Alter table Cl_Client_Billing_Contact Alter Column Contact_Last_Name varchar(50)
GO
Alter table Cl_Client_Billing_Contact Alter Column Contact_Title varchar(30)
GO
Alter table Cl_Client_Billing_Contact Alter Column Country varchar(25)
GO
Alter table Cl_Client_Billing_Contact Alter Column Email varchar(100)
GO
Alter table Cl_Client_Billing_Contact Alter Column Fax varchar(20)
GO
Alter table Cl_Client_Billing_Contact Alter Column Is_Deleted bit
GO
Alter table Cl_Client_Billing_Contact Alter Column Phone1 varchar(20)
GO
Alter table Cl_Client_Billing_Contact Alter Column Phone2 varchar(20)
GO
Alter table Cl_Client_Billing_Contact Alter Column Production_Company varchar(100)
GO
Alter table Cl_Client_Billing_Contact Alter Column State varchar(15)
GO
Alter table Cl_Client_Billing_Contact Alter Column Update_Count int
GO
Alter table Cl_Client_Billing_Contact Alter Column Updated_By int
GO
Alter table Cl_Client_Billing_Contact Alter Column Updated_On datetime
GO
Alter table Cl_Client_Billing_Contact Alter Column Zip varchar(10)
GO
Alter table Cl_Client_Billing_Pool Alter Column Client_Billing_Pool_Id smallint NOT NULL
GO
Alter table Cl_Client_Billing_Pool Alter Column Description varchar(255)
GO
Alter table Cl_Client_Billing_Pool Alter Column Eor_Id tinyint
GO
Alter table Cl_Client_Billing_Pool Alter Column Is_Active bit
GO
Alter table Cl_Client_Billing_Pool Alter Column Is_Deleted bit
GO
Alter table Cl_Client_Billing_Pool Alter Column Pool_Name varchar(40)
GO
Alter table Cl_Client_Billing_Pool Alter Column Update_Count int
GO
Alter table Cl_Client_Billing_Pool Alter Column Updated_By int
GO
Alter table Cl_Client_Billing_Pool Alter Column Updated_On datetime
GO
Alter table Cl_Client_Contract Alter Column Client_Contract_Id int NOT NULL
GO
Alter table Cl_Client_Contract Alter Column Client_Id int
GO
Alter table Cl_Client_Contract Alter Column Contract_Id int
GO
Alter table Cl_Client_Contract Alter Column Is_Deleted bit
GO
Alter table Cl_Client_Contract Alter Column Update_Count int
GO
Alter table Cl_Client_Contract Alter Column Updated_By int
GO
Alter table Cl_Client_Contract Alter Column Updated_On datetime
GO
Alter table Cl_Client_Coordinators Alter Column Client_Id int
GO
Alter table Cl_Client_Coordinators Alter Column Coordinator_Id int NOT NULL
GO
Alter table Cl_Client_Coordinators Alter Column Coordinator_User_Id int
GO
Alter table Cl_Client_Coordinators Alter Column Is_Deleted bit
GO
Alter table Cl_Client_Coordinators Alter Column Updated_By int
GO
Alter table Cl_Client_Coordinators Alter Column Updated_On datetime
GO
Alter table Cl_Client_Costcode_Mapping Alter Column Client_Costcode_Mapping_Id int NOT NULL
GO
Alter table Cl_Client_Costcode_Mapping Alter Column Client_Id int
GO
Alter table Cl_Client_Costcode_Mapping Alter Column Contract_Id int
GO
Alter table Cl_Client_Costcode_Mapping Alter Column Day_Number varchar(10)
GO
Alter table Cl_Client_Costcode_Mapping Alter Column Day_Of_Week varchar(10)
GO
Alter table Cl_Client_Costcode_Mapping Alter Column G_Mult int
GO
Alter table Cl_Client_Costcode_Mapping Alter Column Htg_Pay_Code varchar(15)
GO
Alter table Cl_Client_Costcode_Mapping Alter Column Is_Deleted bit
GO
Alter table Cl_Client_Costcode_Mapping Alter Column Not_Null_Count int
GO
Alter table Cl_Client_Costcode_Mapping Alter Column Schedule_Id int
GO
Alter table Cl_Client_Costcode_Mapping Alter Column Schedule_Occupation_Id int
GO
Alter table Cl_Client_Costcode_Mapping Alter Column Tk1_Val varchar(20)
GO
Alter table Cl_Client_Costcode_Mapping Alter Column Tk10_Val varchar(20)
GO
Alter table Cl_Client_Costcode_Mapping Alter Column Tk2_Val varchar(20)
GO
Alter table Cl_Client_Costcode_Mapping Alter Column Tk3_Val varchar(20)
GO
Alter table Cl_Client_Costcode_Mapping Alter Column Tk4_Val varchar(20)
GO
Alter table Cl_Client_Costcode_Mapping Alter Column Tk5_Val varchar(20)
GO
Alter table Cl_Client_Costcode_Mapping Alter Column Tk6_Val varchar(20)
GO
Alter table Cl_Client_Costcode_Mapping Alter Column Tk7_Val varchar(20)
GO
Alter table Cl_Client_Costcode_Mapping Alter Column Tk8_Val varchar(20)
GO
Alter table Cl_Client_Costcode_Mapping Alter Column Tk9_Val varchar(20)
GO
Alter table Cl_Client_Costcode_Mapping Alter Column Union_Contract_Id int
GO
Alter table Cl_Client_Costcode_Mapping Alter Column Update_Count int
GO
Alter table Cl_Client_Costcode_Mapping Alter Column Updated_By int
GO
Alter table Cl_Client_Costcode_Mapping Alter Column Updated_On datetime
GO
Alter table Cl_Client_Fee Alter Column Am_Customer_Num varchar(10)
GO
Alter table Cl_Client_Fee Alter Column Cap_Person_Day_Invoice_Amt decimal(16,2)
GO
Alter table Cl_Client_Fee Alter Column Cap_Person_Invoice_Amt decimal(16,2)
GO
Alter table Cl_Client_Fee Alter Column Cap_Person_Period_Invoice_Amt decimal(16,2)
GO
Alter table Cl_Client_Fee Alter Column Cap_Total_Invoice_Amt decimal(16,2)
GO
Alter table Cl_Client_Fee Alter Column Cap_Ytd_Limit_Amt decimal(16,2)
GO
Alter table Cl_Client_Fee Alter Column Client_Fee_Id int NOT NULL
GO
Alter table Cl_Client_Fee Alter Column Client_Id int
GO
Alter table Cl_Client_Fee Alter Column Created_On datetime
GO
Alter table Cl_Client_Fee Alter Column Fee_Type_Id int
GO
Alter table Cl_Client_Fee Alter Column Is_Default bit
GO
Alter table Cl_Client_Fee Alter Column Is_Deleted bit
GO
Alter table Cl_Client_Fee Alter Column Limit decimal(16,2)
GO
Alter table Cl_Client_Fee Alter Column Min_Amt decimal(16,2)
GO
Alter table Cl_Client_Fee Alter Column Min_Invoice_Amt decimal(16,2)
GO
Alter table Cl_Client_Fee Alter Column Min_Person_Day_Invoice_Amt decimal(16,2)
GO
Alter table Cl_Client_Fee Alter Column Min_Person_Invoice_Amt decimal(16,2)
GO
Alter table Cl_Client_Fee Alter Column Min_Person_Period_Invoice_Amt decimal(16,2)
GO
Alter table Cl_Client_Fee Alter Column Not_Before_Client_Payroll_Weeks int
GO
Alter table Cl_Client_Fee Alter Column Not_Before_Client_Total_Gross decimal(16,2)
GO
Alter table Cl_Client_Fee Alter Column Not_Before_Pay_Date date
GO
Alter table Cl_Client_Fee Alter Column Rate decimal(16,6)
GO
Alter table Cl_Client_Fee Alter Column Tk1_Val varchar(20)
GO
Alter table Cl_Client_Fee Alter Column Tk10_Val varchar(20)
GO
Alter table Cl_Client_Fee Alter Column Tk2_Val varchar(20)
GO
Alter table Cl_Client_Fee Alter Column Tk3_Val varchar(20)
GO
Alter table Cl_Client_Fee Alter Column Tk4_Val varchar(20)
GO
Alter table Cl_Client_Fee Alter Column Tk5_Val varchar(20)
GO
Alter table Cl_Client_Fee Alter Column Tk6_Val varchar(20)
GO
Alter table Cl_Client_Fee Alter Column Tk7_Val varchar(20)
GO
Alter table Cl_Client_Fee Alter Column Tk8_Val varchar(20)
GO
Alter table Cl_Client_Fee Alter Column Tk9_Val varchar(20)
GO
Alter table Cl_Client_Fee Alter Column Update_Count int
GO
Alter table Cl_Client_Fee Alter Column Updated_By int
GO
Alter table Cl_Client_Fee Alter Column Updated_On datetime
GO
Alter table Cl_Client_Fee_Loc Alter Column Client_Fee_Loc_Id int NOT NULL
GO
Alter table Cl_Client_Fee_Loc Alter Column Client_Id int
GO
Alter table Cl_Client_Fee_Loc Alter Column Created_On datetime
GO
Alter table Cl_Client_Fee_Loc Alter Column Fee_Type_Id int
GO
Alter table Cl_Client_Fee_Loc Alter Column Is_Deleted bit
GO
Alter table Cl_Client_Fee_Loc Alter Column Limit decimal(16,2)
GO
Alter table Cl_Client_Fee_Loc Alter Column Location_Id smallint
GO
Alter table Cl_Client_Fee_Loc Alter Column Rate decimal(16,6)
GO
Alter table Cl_Client_Fee_Loc Alter Column Update_Count int
GO
Alter table Cl_Client_Fee_Loc Alter Column Updated_By int
GO
Alter table Cl_Client_Fee_Loc Alter Column Updated_On datetime
GO
Alter table Cl_Client_Ot_Prem_Mult Alter Column Client_Id int
GO
Alter table Cl_Client_Ot_Prem_Mult Alter Column Client_Ot_Prem_Mult_Id smallint NOT NULL
GO
Alter table Cl_Client_Ot_Prem_Mult Alter Column G_Mult int
GO
Alter table Cl_Client_Ot_Prem_Mult Alter Column Is_Deleted bit
GO
Alter table Cl_Client_Ot_Prem_Mult Alter Column Ot_Prem_Mult int
GO
Alter table Cl_Client_Ot_Prem_Mult Alter Column Ot_Prem_Mult_Dec decimal(9,6)
GO
Alter table Cl_Client_Ot_Prem_Mult Alter Column Ot_Premium_Based_On int
GO
Alter table Cl_Client_Ot_Prem_Mult Alter Column Update_Count int
GO
Alter table Cl_Client_Ot_Prem_Mult Alter Column Updated_By int
GO
Alter table Cl_Client_Ot_Prem_Mult Alter Column Updated_On datetime
GO
Alter table Cl_Client_Prod_Job_Num Alter Column Client_Id int
GO
Alter table Cl_Client_Prod_Job_Num Alter Column Client_Prod_Job_Num_Id int NOT NULL
GO
Alter table Cl_Client_Prod_Job_Num Alter Column Created_On datetime
GO
Alter table Cl_Client_Prod_Job_Num Alter Column Description varchar(60)
GO
Alter table Cl_Client_Prod_Job_Num Alter Column Is_Deleted bit
GO
Alter table Cl_Client_Prod_Job_Num Alter Column Prod_Job_Num varchar(15)
GO
Alter table Cl_Client_Prod_Job_Num Alter Column Update_Count int
GO
Alter table Cl_Client_Prod_Job_Num Alter Column Updated_By int
GO
Alter table Cl_Client_Prod_Job_Num Alter Column Updated_On datetime
GO
Alter table Cl_Client_Salesperson Alter Column Am_Customer_Num varchar(10)
GO
Alter table Cl_Client_Salesperson Alter Column Client_Id int
GO
Alter table Cl_Client_Salesperson Alter Column Client_Sales_Person_Id int NOT NULL
GO
Alter table Cl_Client_Salesperson Alter Column Created_On datetime
GO
Alter table Cl_Client_Salesperson Alter Column Effective_Date date
GO
Alter table Cl_Client_Salesperson Alter Column Is_Deleted bit
GO
Alter table Cl_Client_Salesperson Alter Column Rate_Year_1 decimal(16,6)
GO
Alter table Cl_Client_Salesperson Alter Column Rate_Year_2 decimal(16,6)
GO
Alter table Cl_Client_Salesperson Alter Column Rate_Year_3 decimal(16,6)
GO
Alter table Cl_Client_Salesperson Alter Column Sales_Person_Id smallint
GO
Alter table Cl_Client_Salesperson Alter Column Salesperson_Code varchar(10)
GO
Alter table Cl_Client_Salesperson Alter Column Update_Count int
GO
Alter table Cl_Client_Salesperson Alter Column Updated_By int
GO
Alter table Cl_Client_Salesperson Alter Column Updated_On datetime
GO
Alter table Cl_Client_Sui Alter Column Client_Id int
GO
Alter table Cl_Client_Sui Alter Column Client_Sui_Id int NOT NULL
GO
Alter table Cl_Client_Sui Alter Column Created_On datetime
GO
Alter table Cl_Client_Sui Alter Column Effective_Date date
GO
Alter table Cl_Client_Sui Alter Column Eor_Id tinyint
GO
Alter table Cl_Client_Sui Alter Column Import_Datetime datetime
GO
Alter table Cl_Client_Sui Alter Column Import_File_Name varchar(255)
GO
Alter table Cl_Client_Sui Alter Column Is_Deleted bit
GO
Alter table Cl_Client_Sui Alter Column Is_Include_Other_State_Sui_Wages_In_Ytd bit
GO
Alter table Cl_Client_Sui Alter Column Rate decimal(16,6)
GO
Alter table Cl_Client_Sui Alter Column State varchar(2)
GO
Alter table Cl_Client_Sui Alter Column Update_Count int
GO
Alter table Cl_Client_Sui Alter Column Updated_By int
GO
Alter table Cl_Client_Sui Alter Column Updated_On datetime
GO
Alter table Cl_Client_Sui Alter Column Year int
GO
Alter table Cl_Client_Type Alter Column Client_Type varchar(20)
GO
Alter table Cl_Client_Type Alter Column Client_Type_Description varchar(255)
GO
Alter table Cl_Client_Type Alter Column Client_Type_Id tinyint
GO
Alter table Cl_Client_Type Alter Column Is_Deleted bit
GO
Alter table Cl_Client_Type Alter Column Update_Count int
GO
Alter table Cl_Client_Type Alter Column Updated_By int
GO
Alter table Cl_Client_Type Alter Column Updated_On datetime
GO
Alter table Cl_Client_Type Alter Column Value_Number decimal(12,6)
GO
Alter table Cl_Client_Venue_Load_Detail Alter Column Client_Id int
GO
Alter table Cl_Client_Venue_Load_Detail Alter Column Client_Venue_Load_Date_Id smallint NOT NULL
GO
Alter table Cl_Client_Venue_Load_Detail Alter Column Is_Deleted bit
GO
Alter table Cl_Client_Venue_Load_Detail Alter Column Load_Date date
GO
Alter table Cl_Client_Venue_Load_Detail Alter Column Update_Count int
GO
Alter table Cl_Client_Venue_Load_Detail Alter Column Updated_By int
GO
Alter table Cl_Client_Venue_Load_Detail Alter Column Updated_On datetime
GO
Alter table Cl_Department Alter Column Department_Description varchar(255)
GO
Alter table Cl_Department Alter Column Department_Id tinyint
GO
Alter table Cl_Department Alter Column Department_Name varchar(10)
GO
Alter table Cl_Department Alter Column Is_Deleted bit
GO
Alter table Cl_Department Alter Column Update_Count int
GO
Alter table Cl_Department Alter Column Updated_By int
GO
Alter table Cl_Department Alter Column Updated_On datetime
GO
Alter table Cl_Department Alter Column Value_Number decimal(12,6)
GO
Alter table Cl_Project Alter Column Am_Job_Num int
GO
Alter table Cl_Project Alter Column Budget_Type_Id tinyint
GO
Alter table Cl_Project Alter Column Check_Stub_Detail varchar(15)
GO
Alter table Cl_Project Alter Column Client_Billing_Contact_Id int
GO
Alter table Cl_Project Alter Column Client_Id int
GO
Alter table Cl_Project Alter Column Client_Prod_Job_Num_Id int
GO
Alter table Cl_Project Alter Column Contact_Email varchar(90)
GO
Alter table Cl_Project Alter Column Contact_Name varchar(45)
GO
Alter table Cl_Project Alter Column Contact_Phone varchar(15)
GO
Alter table Cl_Project Alter Column Contract_Type_Id smallint
GO
Alter table Cl_Project Alter Column Cost_Group_Id int
GO
Alter table Cl_Project Alter Column Credit_Terms varchar(10)
GO
Alter table Cl_Project Alter Column Default_Time_In decimal(5,2)
GO
Alter table Cl_Project Alter Column Default_Time_M1_In decimal(5,2)
GO
Alter table Cl_Project Alter Column Default_Time_M1_Out decimal(5,2)
GO
Alter table Cl_Project Alter Column Default_Time_Out decimal(5,2)
GO
Alter table Cl_Project Alter Column Default_Tk1_Val varchar(20)
GO
Alter table Cl_Project Alter Column Default_Tk10_Val varchar(15)
GO
Alter table Cl_Project Alter Column Default_Tk2_Val varchar(15)
GO
Alter table Cl_Project Alter Column Default_Tk3_Val varchar(15)
GO
Alter table Cl_Project Alter Column Default_Tk4_Val varchar(15)
GO
Alter table Cl_Project Alter Column Default_Tk5_Val varchar(15)
GO
Alter table Cl_Project Alter Column Default_Tk6_Val varchar(15)
GO
Alter table Cl_Project Alter Column Default_Tk7_Val varchar(15)
GO
Alter table Cl_Project Alter Column Default_Tk8_Val varchar(15)
GO
Alter table Cl_Project Alter Column Default_Tk9_Val varchar(15)
GO
Alter table Cl_Project Alter Column Default_Work_Zone varchar(20)
GO
Alter table Cl_Project Alter Column Department_Id tinyint
GO
Alter table Cl_Project Alter Column Description varchar(255)
GO
Alter table Cl_Project Alter Column Disk_Format_Id smallint
GO
Alter table Cl_Project Alter Column Hire_Location_Id smallint
GO
Alter table Cl_Project Alter Column Is_Active bit
GO
Alter table Cl_Project Alter Column Is_Allow_Client_Use bit
GO
Alter table Cl_Project Alter Column Is_Allow_Pay_Below_Scale bit
GO
Alter table Cl_Project Alter Column Is_Allow_Walking_Meals bit
GO
Alter table Cl_Project Alter Column Is_Cfwt_Exempt bit
GO
Alter table Cl_Project Alter Column Is_Default_On_Prod bit
GO
Alter table Cl_Project Alter Column Is_Default_Sui_On_Res bit
GO
Alter table Cl_Project Alter Column Is_Default_Wc_On_Res bit
GO
Alter table Cl_Project Alter Column Is_Deleted bit
GO
Alter table Cl_Project Alter Column Is_Email_Reports_To_Client bit
GO
Alter table Cl_Project Alter Column Is_Force_Zero_Scale bit
GO
Alter table Cl_Project Alter Column Is_Ignore_Premium_Ot bit
GO
Alter table Cl_Project Alter Column Is_Internal_Use bit
GO
Alter table Cl_Project Alter Column Is_No_Billing_Cutoffs bit
GO
Alter table Cl_Project Alter Column Is_Option_To_Waive_Mp bit
GO
Alter table Cl_Project Alter Column Is_Other_Pay bit
GO
Alter table Cl_Project Alter Column Is_Send_Check_To_Client bit
GO
Alter table Cl_Project Alter Column Is_Sick_Time_Accrual bit
GO
Alter table Cl_Project Alter Column Is_Travel_At_Ot_Prem_Rate bit
GO
Alter table Cl_Project Alter Column Is_Use_Costcode_Mapping bit
GO
Alter table Cl_Project Alter Column Is_Use_French_Hours bit
GO
Alter table Cl_Project Alter Column Is_Waive_Mp bit
GO
Alter table Cl_Project Alter Column Job_Number varchar(20)
GO
Alter table Cl_Project Alter Column Principal_Photo_Start_Date date
GO
Alter table Cl_Project Alter Column Proj_Name varchar(45)
GO
Alter table Cl_Project Alter Column Project_Category_Id tinyint
GO
Alter table Cl_Project Alter Column Project_Id int NOT NULL
GO
Alter table Cl_Project Alter Column Project_Special_Rule_Id smallint
GO
Alter table Cl_Project Alter Column Report_Group_Id smallint
GO
Alter table Cl_Project Alter Column Signatory_Number varchar(10)
GO
Alter table Cl_Project Alter Column Start_Of_Producers_Week date
GO
Alter table Cl_Project Alter Column Tracking_Key_Set_Id smallint
GO
Alter table Cl_Project Alter Column Update_Count int
GO
Alter table Cl_Project Alter Column Updated_By int
GO
Alter table Cl_Project Alter Column Updated_On datetime
GO
Alter table Cl_Project Alter Column Wc_Group_Id int
GO
Alter table Cl_Project Alter Column Wcomp_Type_Code varchar(15)
GO
Alter table Cl_Project_Batch_Fee Alter Column Amount decimal(18,2)
GO
Alter table Cl_Project_Batch_Fee Alter Column Cap_Person_Day_Invoice_Amt decimal(16,2)
GO
Alter table Cl_Project_Batch_Fee Alter Column Cap_Person_Invoice_Amt decimal(16,2)
GO
Alter table Cl_Project_Batch_Fee Alter Column Cap_Person_Period_Invoice_Amt decimal(16,2)
GO
Alter table Cl_Project_Batch_Fee Alter Column Cap_Total_Invoice_Amt decimal(16,2)
GO
Alter table Cl_Project_Batch_Fee Alter Column Contract_Id int
GO
Alter table Cl_Project_Batch_Fee Alter Column Created_On datetime
GO
Alter table Cl_Project_Batch_Fee Alter Column Fee_Type_Id int
GO
Alter table Cl_Project_Batch_Fee Alter Column Is_Default bit
GO
Alter table Cl_Project_Batch_Fee Alter Column Is_Deleted bit
GO
Alter table Cl_Project_Batch_Fee Alter Column Is_Flat_Fee_For_Batch bit
GO
Alter table Cl_Project_Batch_Fee Alter Column Min_Invoice_Amt decimal(16,2)
GO
Alter table Cl_Project_Batch_Fee Alter Column Min_Person_Day_Invoice_Amt decimal(16,2)
GO
Alter table Cl_Project_Batch_Fee Alter Column Min_Person_Invoice_Amt decimal(16,2)
GO
Alter table Cl_Project_Batch_Fee Alter Column Min_Person_Period_Invoice_Amt decimal(16,2)
GO
Alter table Cl_Project_Batch_Fee Alter Column Project_Batch_Fee_Id smallint NOT NULL
GO
Alter table Cl_Project_Batch_Fee Alter Column Project_Id int
GO
Alter table Cl_Project_Batch_Fee Alter Column Rate decimal(16,6)
GO
Alter table Cl_Project_Batch_Fee Alter Column Tk1_Val varchar(20)
GO
Alter table Cl_Project_Batch_Fee Alter Column Tk10_Val varchar(20)
GO
Alter table Cl_Project_Batch_Fee Alter Column Tk2_Val varchar(20)
GO
Alter table Cl_Project_Batch_Fee Alter Column Tk3_Val varchar(20)
GO
Alter table Cl_Project_Batch_Fee Alter Column Tk4_Val varchar(20)
GO
Alter table Cl_Project_Batch_Fee Alter Column Tk5_Val varchar(20)
GO
Alter table Cl_Project_Batch_Fee Alter Column Tk6_Val varchar(20)
GO
Alter table Cl_Project_Batch_Fee Alter Column Tk7_Val varchar(20)
GO
Alter table Cl_Project_Batch_Fee Alter Column Tk8_Val varchar(20)
GO
Alter table Cl_Project_Batch_Fee Alter Column Tk9_Val varchar(20)
GO
Alter table Cl_Project_Batch_Fee Alter Column Union_Local_Id int
GO
Alter table Cl_Project_Batch_Fee Alter Column Update_Count int
GO
Alter table Cl_Project_Batch_Fee Alter Column Updated_By int
GO
Alter table Cl_Project_Batch_Fee Alter Column Updated_On datetime
GO
Alter table Cl_Project_Benefit_Grp Alter Column Benefit_Group_Id tinyint
GO
Alter table Cl_Project_Benefit_Grp Alter Column Benefit_Grp_Id varchar(10)
GO
Alter table Cl_Project_Benefit_Grp Alter Column Benefit_Project_Id tinyint
GO
Alter table Cl_Project_Benefit_Grp Alter Column Benefit_Sub_Project_Id tinyint
GO
Alter table Cl_Project_Benefit_Grp Alter Column Created_On datetime
GO
Alter table Cl_Project_Benefit_Grp Alter Column Is_Deleted bit
GO
Alter table Cl_Project_Benefit_Grp Alter Column Other_Rate varchar(5)
GO
Alter table Cl_Project_Benefit_Grp Alter Column Picture_Length varchar(5)
GO
Alter table Cl_Project_Benefit_Grp Alter Column Project_Benefit_Grp_Id int NOT NULL
GO
Alter table Cl_Project_Benefit_Grp Alter Column Project_Id int
GO
Alter table Cl_Project_Benefit_Grp Alter Column Update_Count int
GO
Alter table Cl_Project_Benefit_Grp Alter Column Updated_By int
GO
Alter table Cl_Project_Benefit_Grp Alter Column Updated_On datetime
GO
Alter table Cl_Project_Category Alter Column Is_Deleted bit
GO
Alter table Cl_Project_Category Alter Column Project_Category varchar(20)
GO
Alter table Cl_Project_Category Alter Column Project_Category_Description varchar(255)
GO
Alter table Cl_Project_Category Alter Column Project_Category_Id tinyint
GO
Alter table Cl_Project_Category Alter Column Update_Count int
GO
Alter table Cl_Project_Category Alter Column Updated_By int
GO
Alter table Cl_Project_Category Alter Column Updated_On datetime
GO
Alter table Cl_Project_Category Alter Column Value_Number decimal(12,6)
GO
Alter table Cl_Project_Contract Alter Column Contract_Id int
GO
Alter table Cl_Project_Contract Alter Column Is_Deleted bit
GO
Alter table Cl_Project_Contract Alter Column Project_Contract_Id int NOT NULL
GO
Alter table Cl_Project_Contract Alter Column Project_Id int
GO
Alter table Cl_Project_Contract Alter Column Update_Count int
GO
Alter table Cl_Project_Contract Alter Column Updated_By int
GO
Alter table Cl_Project_Contract Alter Column Updated_On datetime
GO
Alter table Cl_Project_Location Alter Column Addr_Line_1 varchar(50)
GO
Alter table Cl_Project_Location Alter Column City varchar(50)
GO
Alter table Cl_Project_Location Alter Column Country varchar(25)
GO
Alter table Cl_Project_Location Alter Column Geocode varchar(40)
GO
Alter table Cl_Project_Location Alter Column Is_Deleted bit
GO
Alter table Cl_Project_Location Alter Column Location_Id smallint
GO
Alter table Cl_Project_Location Alter Column Municipality_Code varchar(10)
GO
Alter table Cl_Project_Location Alter Column Project_Id int
GO
Alter table Cl_Project_Location Alter Column Project_Location_Id int NOT NULL
GO
Alter table Cl_Project_Location Alter Column School_District_Code varchar(10)
GO
Alter table Cl_Project_Location Alter Column State varchar(15)
GO
Alter table Cl_Project_Location Alter Column Transit_District_Code varchar(10)
GO
Alter table Cl_Project_Location Alter Column Update_Count int
GO
Alter table Cl_Project_Location Alter Column Updated_By int
GO
Alter table Cl_Project_Location Alter Column Updated_On datetime
GO
Alter table Cl_Project_Location Alter Column Zip varchar(10)
GO
Alter table Cl_Project_Payfreq_Override Alter Column Is_Deleted bit
GO
Alter table Cl_Project_Payfreq_Override Alter Column Pay_Freq varchar(10)
GO
Alter table Cl_Project_Payfreq_Override Alter Column Project_Id int
GO
Alter table Cl_Project_Show Alter Column Cl_Project_Show_Id smallint NOT NULL
GO
Alter table Cl_Project_Show Alter Column Project_Id int
GO
Alter table Cl_Project_Show Alter Column Project_Show_Id int
GO
Alter table Cl_Project_Special_Rule Alter Column Is_Deleted bit
GO
Alter table Cl_Project_Special_Rule Alter Column Project_Special_Rule varchar(30)
GO
Alter table Cl_Project_Special_Rule Alter Column Project_Special_Rule_Description varchar(255)
GO
Alter table Cl_Project_Special_Rule Alter Column Project_Special_Rule_Id smallint
GO
Alter table Cl_Project_Special_Rule Alter Column Update_Count int
GO
Alter table Cl_Project_Special_Rule Alter Column Updated_By int
GO
Alter table Cl_Project_Special_Rule Alter Column Updated_On datetime
GO
Alter table Cl_Project_Special_Rule Alter Column Value_Number decimal(12,6)
GO
Alter table Em_Employee Alter Column Am_Employee_Num varchar(15)
GO
Alter table Em_Employee Alter Column Client_Id int
GO
Alter table Em_Employee Alter Column Email varchar(100)
GO
Alter table Em_Employee Alter Column Employee_Id int NOT NULL
GO
Alter table Em_Employee Alter Column Eor_Employee_Id int
GO
Alter table Em_Employee Alter Column First_Name varchar(50)
GO
Alter table Em_Employee Alter Column Is_Corp_Ind bit
GO
Alter table Em_Employee Alter Column Is_Deleted bit
GO
Alter table Em_Employee Alter Column Last_Name varchar(50)
GO
Alter table Em_Employee Alter Column Ssn varchar(9)
GO
Alter table Em_Employee Alter Column Suta_State varchar(2)
GO
Alter table Em_Employee Alter Column Update_Count int
GO
Alter table Em_Employee Alter Column Updated_By int
GO
Alter table Em_Employee Alter Column Updated_On datetime
GO
Alter table Em_Employee Alter Column Wcomp_Type_Code varchar(15)
GO
Alter table Em_Occupation Alter Column Distant_Guarantee_Days int
GO
Alter table Em_Occupation Alter Column Distant_Guarantee_Hours decimal(9,2)
GO
Alter table Em_Occupation Alter Column Distant_Hourly_Ot_Rate decimal(16,6)
GO
Alter table Em_Occupation Alter Column Distant_Hourly_Pay_Rate decimal(16,6)
GO
Alter table Em_Occupation Alter Column Distant_Ot_Premium_Based_On decimal(6,4)
GO
Alter table Em_Occupation Alter Column Distant_Pay_Rate decimal(16,6)
GO
Alter table Em_Occupation Alter Column Distant_Prod_Fee decimal(9,2)
GO
Alter table Em_Occupation Alter Column Distant_Prod_Fee_Cap decimal(9,2)
GO
Alter table Em_Occupation Alter Column Distant_Tk1_Default varchar(20)
GO
Alter table Em_Occupation Alter Column Distant_Tk10_Default varchar(15)
GO
Alter table Em_Occupation Alter Column Distant_Tk2_Default varchar(15)
GO
Alter table Em_Occupation Alter Column Distant_Tk3_Default varchar(15)
GO
Alter table Em_Occupation Alter Column Distant_Tk4_Default varchar(15)
GO
Alter table Em_Occupation Alter Column Distant_Tk5_Default varchar(15)
GO
Alter table Em_Occupation Alter Column Distant_Tk6_Default varchar(15)
GO
Alter table Em_Occupation Alter Column Distant_Tk7_Default varchar(15)
GO
Alter table Em_Occupation Alter Column Distant_Tk8_Default varchar(15)
GO
Alter table Em_Occupation Alter Column Distant_Tk9_Default varchar(15)
GO
Alter table Em_Occupation Alter Column Effective_Date date
GO
Alter table Em_Occupation Alter Column Guarantee_Days int
GO
Alter table Em_Occupation Alter Column Guarantee_Hours decimal(9,2)
GO
Alter table Em_Occupation Alter Column Hourly_Ot_Rate decimal(16,6)
GO
Alter table Em_Occupation Alter Column Hourly_Pay_Rate decimal(16,6)
GO
Alter table Em_Occupation Alter Column Is_Deleted bit
GO
Alter table Em_Occupation Alter Column Is_Pay_Premium_Ot bit
GO
Alter table Em_Occupation Alter Column Min_Call_Hrs decimal(9,2)
GO
Alter table Em_Occupation Alter Column Occupation_Id int NOT NULL
GO
Alter table Em_Occupation Alter Column Ot_Premium_Based_On decimal(6,4)
GO
Alter table Em_Occupation Alter Column Pay_Rate decimal(16,6)
GO
Alter table Em_Occupation Alter Column Prod_Fee decimal(9,2)
GO
Alter table Em_Occupation Alter Column Prod_Fee_Cap decimal(9,2)
GO
Alter table Em_Occupation Alter Column Prod_Fee_Units varchar(3)
GO
Alter table Em_Occupation Alter Column Project_Employee_Id int
GO
Alter table Em_Occupation Alter Column Rate_Units varchar(3)
GO
Alter table Em_Occupation Alter Column Schedule_Occupation_Id int
GO
Alter table Em_Occupation Alter Column Tk1_Default varchar(20)
GO
Alter table Em_Occupation Alter Column Tk10_Default varchar(20)
GO
Alter table Em_Occupation Alter Column Tk2_Default varchar(20)
GO
Alter table Em_Occupation Alter Column Tk3_Default varchar(20)
GO
Alter table Em_Occupation Alter Column Tk4_Default varchar(20)
GO
Alter table Em_Occupation Alter Column Tk5_Default varchar(20)
GO
Alter table Em_Occupation Alter Column Tk6_Default varchar(20)
GO
Alter table Em_Occupation Alter Column Tk7_Default varchar(20)
GO
Alter table Em_Occupation Alter Column Tk8_Default varchar(20)
GO
Alter table Em_Occupation Alter Column Tk9_Default varchar(20)
GO
Alter table Em_Occupation Alter Column Update_Count int
GO
Alter table Em_Occupation Alter Column Updated_By int
GO
Alter table Em_Occupation Alter Column Updated_On datetime
GO
Alter table Em_Project_Employee Alter Column Accrual_Paid_Unworked_Hol decimal(9,2)
GO
Alter table Em_Project_Employee Alter Column Card_Number varchar(25)
GO
Alter table Em_Project_Employee Alter Column Contract_Id int
GO
Alter table Em_Project_Employee Alter Column Department_Id tinyint
GO
Alter table Em_Project_Employee Alter Column Employee_Id int
GO
Alter table Em_Project_Employee Alter Column Hire_Location_Id smallint
GO
Alter table Em_Project_Employee Alter Column Is_Active bit
GO
Alter table Em_Project_Employee Alter Column Is_Allow_Pay_Below_Scale bit
GO
Alter table Em_Project_Employee Alter Column Is_Deleted bit
GO
Alter table Em_Project_Employee Alter Column Is_On_Producer_Week bit
GO
Alter table Em_Project_Employee Alter Column Is_Overtime_Exempt bit
GO
Alter table Em_Project_Employee Alter Column Is_Pay_Expense_Sep_Check bit
GO
Alter table Em_Project_Employee Alter Column Is_Restrict_To_8_Per_Day bit
GO
Alter table Em_Project_Employee Alter Column Project_Employee_Id int NOT NULL
GO
Alter table Em_Project_Employee Alter Column Project_Id int
GO
Alter table Em_Project_Employee Alter Column Schedule_Id int
GO
Alter table Em_Project_Employee Alter Column Union_Contract_Id int
GO
Alter table Em_Project_Employee Alter Column Update_Count int
GO
Alter table Em_Project_Employee Alter Column Updated_By int
GO
Alter table Em_Project_Employee Alter Column Updated_On datetime
GO
Alter table Em_Project_Employee Alter Column Wcomp_Type_Code varchar(15)
GO
Alter table Em_Project_Employee_Expense Alter Column Expense_Definition_Id smallint
GO
Alter table Em_Project_Employee_Expense Alter Column Expense_Quantity decimal(13,4)
GO
Alter table Em_Project_Employee_Expense Alter Column Expense_Rate decimal(16,6)
GO
Alter table Em_Project_Employee_Expense Alter Column Expense_Taxable decimal(13,4)
GO
Alter table Em_Project_Employee_Expense Alter Column Is_Deleted bit
GO
Alter table Em_Project_Employee_Expense Alter Column Project_Employee_Expense_Id smallint NOT NULL
GO
Alter table Em_Project_Employee_Expense Alter Column Project_Employee_Id int
GO
Alter table Em_Project_Employee_Expense Alter Column Tk1_Val varchar(20)
GO
Alter table Em_Project_Employee_Expense Alter Column Tk10_Val varchar(20)
GO
Alter table Em_Project_Employee_Expense Alter Column Tk2_Val varchar(20)
GO
Alter table Em_Project_Employee_Expense Alter Column Tk3_Val varchar(20)
GO
Alter table Em_Project_Employee_Expense Alter Column Tk4_Val varchar(20)
GO
Alter table Em_Project_Employee_Expense Alter Column Tk5_Val varchar(20)
GO
Alter table Em_Project_Employee_Expense Alter Column Tk6_Val varchar(20)
GO
Alter table Em_Project_Employee_Expense Alter Column Tk7_Val varchar(20)
GO
Alter table Em_Project_Employee_Expense Alter Column Tk8_Val varchar(20)
GO
Alter table Em_Project_Employee_Expense Alter Column Tk9_Val varchar(20)
GO
Alter table Em_Project_Employee_Expense Alter Column Update_Count int
GO
Alter table Em_Project_Employee_Expense Alter Column Updated_By int
GO
Alter table Em_Project_Employee_Expense Alter Column Updated_On datetime
GO
Alter table Eo_Eor_Employee Alter Column Agent_Commission decimal(18,4)
GO
Alter table Eo_Eor_Employee Alter Column Agent_Id int
GO
Alter table Eo_Eor_Employee Alter Column Check_Memo varchar(45)
GO
Alter table Eo_Eor_Employee Alter Column Created_On datetime
GO
Alter table Eo_Eor_Employee Alter Column Employee_Type_Id smallint
GO
Alter table Eo_Eor_Employee Alter Column Eor_Employee_Id int NOT NULL
GO
Alter table Eo_Eor_Employee Alter Column Eor_Employee_Master_Id int
GO
Alter table Eo_Eor_Employee Alter Column Eor_Hire_Date date
GO
Alter table Eo_Eor_Employee Alter Column Eor_Id tinyint
GO
Alter table Eo_Eor_Employee Alter Column Eor_Loan_Out_Corp_Id int
GO
Alter table Eo_Eor_Employee Alter Column Is_Deleted bit
GO
Alter table Eo_Eor_Employee Alter Column Is_Direct_Deposit bit
GO
Alter table Eo_Eor_Employee Alter Column Is_Expense_On_Sep_Check bit
GO
Alter table Eo_Eor_Employee Alter Column Is_Pay_To_Agent bit
GO
Alter table Eo_Eor_Employee Alter Column Pay_Frequency varchar(2)
GO
Alter table Eo_Eor_Employee Alter Column status varchar(2)
GO
Alter table Eo_Eor_Employee Alter Column Term_Date datetime
GO
Alter table Eo_Eor_Employee Alter Column Update_Count int
GO
Alter table Eo_Eor_Employee Alter Column Updated_By int
GO
Alter table Eo_Eor_Employee Alter Column Updated_On datetime
GO
Alter table Eo_Eor_Employee Alter Column Warning_Message varchar(255)
GO
Alter table Eo_Eor_Employee_Address Alter Column Addr_Geocode varchar(40)
GO
Alter table Eo_Eor_Employee_Address Alter Column Addr_Line_1 varchar(50)
GO
Alter table Eo_Eor_Employee_Address Alter Column Addr_Line_2 varchar(50)
GO
Alter table Eo_Eor_Employee_Address Alter Column Addr_Type varchar(2)
GO
Alter table Eo_Eor_Employee_Address Alter Column City varchar(50)
GO
Alter table Eo_Eor_Employee_Address Alter Column Country varchar(2)
GO
Alter table Eo_Eor_Employee_Address Alter Column Created_On datetime
GO
Alter table Eo_Eor_Employee_Address Alter Column Effective_Date datetime
GO
Alter table Eo_Eor_Employee_Address Alter Column Eor_Employee_Address_Id bigint NOT NULL
GO
Alter table Eo_Eor_Employee_Address Alter Column Eor_Employee_Id int
GO
Alter table Eo_Eor_Employee_Address Alter Column Is_Deleted bit
GO
Alter table Eo_Eor_Employee_Address Alter Column Is_Latest bit
GO
Alter table Eo_Eor_Employee_Address Alter Column Is_Mailing_Active bit
GO
Alter table Eo_Eor_Employee_Address Alter Column Municipality_Code varchar(10)
GO
Alter table Eo_Eor_Employee_Address Alter Column Phone varchar(20)
GO
Alter table Eo_Eor_Employee_Address Alter Column School_District_Code varchar(10)
GO
Alter table Eo_Eor_Employee_Address Alter Column State varchar(2)
GO
Alter table Eo_Eor_Employee_Address Alter Column Transit_District_Code varchar(10)
GO
Alter table Eo_Eor_Employee_Address Alter Column Update_Count int
GO
Alter table Eo_Eor_Employee_Address Alter Column Updated_By int
GO
Alter table Eo_Eor_Employee_Address Alter Column Updated_On datetime
GO
Alter table Eo_Eor_Employee_Address Alter Column Zip varchar(10)
GO
Alter table Eo_Eor_Employee_Client_Rehire Alter Column Client_Hire_Date date
GO
Alter table Eo_Eor_Employee_Client_Rehire Alter Column Client_Id int
GO
Alter table Eo_Eor_Employee_Client_Rehire Alter Column Eor_Employee_Client_Rehire_Id int NOT NULL
GO
Alter table Eo_Eor_Employee_Client_Rehire Alter Column Eor_Employee_Id int
GO
Alter table Eo_Eor_Employee_Client_Rehire Alter Column Is_Deleted bit
GO
Alter table Eo_Eor_Employee_Client_Rehire Alter Column Rehire_Date date
GO
Alter table Eo_Eor_Employee_Client_Rehire Alter Column Updated_By int
GO
Alter table Eo_Eor_Employee_Client_Rehire Alter Column Updated_On datetime
GO
Alter table Eo_Eor_Employee_Deduction Alter Column Bank_Route varchar(30)
GO
Alter table Eo_Eor_Employee_Deduction Alter Column Calc_By varchar(5)
GO
Alter table Eo_Eor_Employee_Deduction Alter Column Calc_On varchar(5)
GO
Alter table Eo_Eor_Employee_Deduction Alter Column Calc_Rate decimal(16,6)
GO
Alter table Eo_Eor_Employee_Deduction Alter Column Cap_Check_Amt decimal(16,2)
GO
Alter table Eo_Eor_Employee_Deduction Alter Column Cap_Lifetime_Amt decimal(16,2)
GO
Alter table Eo_Eor_Employee_Deduction Alter Column Cap_Month_Amt decimal(16,2)
GO
Alter table Eo_Eor_Employee_Deduction Alter Column Cap_Work_Period_Amt decimal(16,2)
GO
Alter table Eo_Eor_Employee_Deduction Alter Column Cap_Ytd_Amt decimal(16,2)
GO
Alter table Eo_Eor_Employee_Deduction Alter Column Cap_Ytd_Catchup_Amt decimal(16,2)
GO
Alter table Eo_Eor_Employee_Deduction Alter Column Client_Id int
GO
Alter table Eo_Eor_Employee_Deduction Alter Column Created_On datetime
GO
Alter table Eo_Eor_Employee_Deduction Alter Column Deduction_Type_Id int
GO
Alter table Eo_Eor_Employee_Deduction Alter Column Description varchar(128)
GO
Alter table Eo_Eor_Employee_Deduction Alter Column Effective_Date datetime
GO
Alter table Eo_Eor_Employee_Deduction Alter Column Emp_Match_Amt decimal(16,2)
GO
Alter table Eo_Eor_Employee_Deduction Alter Column Emp_Match_Pct decimal(16,4)
GO
Alter table Eo_Eor_Employee_Deduction Alter Column Eor_Employee_Deduction_Id int NOT NULL
GO
Alter table Eo_Eor_Employee_Deduction Alter Column Eor_Employee_Id int
GO
Alter table Eo_Eor_Employee_Deduction Alter Column Inactive_Reason varchar(30)
GO
Alter table Eo_Eor_Employee_Deduction Alter Column Invoice_Group_Id bigint
GO
Alter table Eo_Eor_Employee_Deduction Alter Column Is_Active bit
GO
Alter table Eo_Eor_Employee_Deduction Alter Column Is_Billable_Deduction bit
GO
Alter table Eo_Eor_Employee_Deduction Alter Column Is_Deleted bit
GO
Alter table Eo_Eor_Employee_Deduction Alter Column Is_Zero_Net bit
GO
Alter table Eo_Eor_Employee_Deduction Alter Column Net_Check_Min decimal(16,2)
GO
Alter table Eo_Eor_Employee_Deduction Alter Column Pay_Cycle varchar(2)
GO
Alter table Eo_Eor_Employee_Deduction Alter Column Pr_Vendor_Id int
GO
Alter table Eo_Eor_Employee_Deduction Alter Column Priority smallint
GO
Alter table Eo_Eor_Employee_Deduction Alter Column Tk1_Val varchar(20)
GO
Alter table Eo_Eor_Employee_Deduction Alter Column Tk10_Val varchar(20)
GO
Alter table Eo_Eor_Employee_Deduction Alter Column Tk2_Val varchar(20)
GO
Alter table Eo_Eor_Employee_Deduction Alter Column Tk3_Val varchar(20)
GO
Alter table Eo_Eor_Employee_Deduction Alter Column Tk4_Val varchar(20)
GO
Alter table Eo_Eor_Employee_Deduction Alter Column Tk5_Val varchar(20)
GO
Alter table Eo_Eor_Employee_Deduction Alter Column Tk6_Val varchar(20)
GO
Alter table Eo_Eor_Employee_Deduction Alter Column Tk7_Val varchar(20)
GO
Alter table Eo_Eor_Employee_Deduction Alter Column Tk8_Val varchar(20)
GO
Alter table Eo_Eor_Employee_Deduction Alter Column Tk9_Val varchar(20)
GO
Alter table Eo_Eor_Employee_Deduction Alter Column Union_Contract_Id int
GO
Alter table Eo_Eor_Employee_Deduction Alter Column Union_Local_Id int
GO
Alter table Eo_Eor_Employee_Deduction Alter Column Update_Count int
GO
Alter table Eo_Eor_Employee_Deduction Alter Column Updated_By int
GO
Alter table Eo_Eor_Employee_Deduction Alter Column Updated_On datetime
GO
Alter table Eo_Eor_Employee_Garnishment Alter Column Account_Number varchar(60)
GO
Alter table Eo_Eor_Employee_Garnishment Alter Column Addl_Standard_Deduction int
GO
Alter table Eo_Eor_Employee_Garnishment Alter Column Amt_Due decimal(9,2)
GO
Alter table Eo_Eor_Employee_Garnishment Alter Column Case_Identifier varchar(60)
GO
Alter table Eo_Eor_Employee_Garnishment Alter Column Ccpa_Max decimal(9,6)
GO
Alter table Eo_Eor_Employee_Garnishment Alter Column Created_On datetime
GO
Alter table Eo_Eor_Employee_Garnishment Alter Column Credit_Amt decimal(9,2)
GO
--Alter table Eo_Eor_Employee_Garnishment Alter Column Credit_Garnishment_Type varchar(30)
--GO
Alter table Eo_Eor_Employee_Garnishment Alter Column Doc_Id varchar(60)
GO
Alter table Eo_Eor_Employee_Garnishment Alter Column Effective_Date date
GO
Alter table Eo_Eor_Employee_Garnishment Alter Column Eor_Employee_Garnishment_Id int NOT NULL
GO
Alter table Eo_Eor_Employee_Garnishment Alter Column Eor_Employee_Id int
GO
Alter table Eo_Eor_Employee_Garnishment Alter Column Exclude_S125 smallint
GO
Alter table Eo_Eor_Employee_Garnishment Alter Column Exempt_Pct decimal(9,6)
GO
Alter table Eo_Eor_Employee_Garnishment Alter Column Expiry_Date date
GO
Alter table Eo_Eor_Employee_Garnishment Alter Column Filing_Status varchar(2)
GO
Alter table Eo_Eor_Employee_Garnishment Alter Column Final_Amt decimal(9,2)
GO
Alter table Eo_Eor_Employee_Garnishment Alter Column Garnishment_Type_Id tinyint
GO
Alter table Eo_Eor_Employee_Garnishment Alter Column Identifier varchar(60)
GO
Alter table Eo_Eor_Employee_Garnishment Alter Column Inactive_Reason varchar(30)
GO
Alter table Eo_Eor_Employee_Garnishment Alter Column Initial_Amt decimal(9,2)
GO
Alter table Eo_Eor_Employee_Garnishment Alter Column Is_Active bit
GO
Alter table Eo_Eor_Employee_Garnishment Alter Column Is_Deleted bit
GO
Alter table Eo_Eor_Employee_Garnishment Alter Column Is_Exclude_401K bit
GO
Alter table Eo_Eor_Employee_Garnishment Alter Column Is_Min_Wage_X30 bit
GO
Alter table Eo_Eor_Employee_Garnishment Alter Column Lump_Sum_Pmt decimal(9,2)
GO
Alter table Eo_Eor_Employee_Garnishment Alter Column Max_Order_Pct decimal(9,6)
GO
Alter table Eo_Eor_Employee_Garnishment Alter Column Max_Period_Pct decimal(9,6)
GO
Alter table Eo_Eor_Employee_Garnishment Alter Column Min_Wage_Multiplier int
GO
Alter table Eo_Eor_Employee_Garnishment Alter Column Multiple_Orders varchar(30)
GO
Alter table Eo_Eor_Employee_Garnishment Alter Column Order_Identifier varchar(60)
GO
Alter table Eo_Eor_Employee_Garnishment Alter Column Pay_Cycle varchar(2)
GO
Alter table Eo_Eor_Employee_Garnishment Alter Column Pay_Period_Amt decimal(9,2)
GO
Alter table Eo_Eor_Employee_Garnishment Alter Column Pay_Period_Exempt_Amt decimal(9,2)
GO
Alter table Eo_Eor_Employee_Garnishment Alter Column Pr_Vendor_Id int
GO
Alter table Eo_Eor_Employee_Garnishment Alter Column Priority smallint
GO
Alter table Eo_Eor_Employee_Garnishment Alter Column Received_668D datetime
GO
Alter table Eo_Eor_Employee_Garnishment Alter Column Starting_Balance decimal(9,2)
GO
Alter table Eo_Eor_Employee_Garnishment Alter Column State varchar(2)
GO
Alter table Eo_Eor_Employee_Garnishment Alter Column Update_Count int
GO
Alter table Eo_Eor_Employee_Garnishment Alter Column Updated_By int
GO
Alter table Eo_Eor_Employee_Garnishment Alter Column Updated_On datetime
GO
Alter table Eo_Eor_Employee_Garnishment_Credit Alter Column Amount decimal(18,2)
GO
Alter table Eo_Eor_Employee_Garnishment_Credit Alter Column Created_On datetime
GO
Alter table Eo_Eor_Employee_Garnishment_Credit Alter Column Eor_Employee_Garnishment_Credit_Id int NOT NULL
GO
Alter table Eo_Eor_Employee_Garnishment_Credit Alter Column Eor_Employee_Garnishment_Id int
GO
Alter table Eo_Eor_Employee_Garnishment_Credit Alter Column Invoice_Group_Id bigint
GO
Alter table Eo_Eor_Employee_Garnishment_Credit Alter Column Is_Deleted bit
GO
Alter table Eo_Eor_Employee_Garnishment_Credit Alter Column Timecard_Deduction_Id bigint
GO
Alter table Eo_Eor_Employee_Garnishment_Credit Alter Column Update_Count int
GO
Alter table Eo_Eor_Employee_Garnishment_Credit Alter Column Updated_By int
GO
Alter table Eo_Eor_Employee_Garnishment_Credit Alter Column Updated_On datetime
GO
Alter table Eo_Eor_Employee_I9 Alter Column A_Document varchar(3)
GO
Alter table Eo_Eor_Employee_I9 Alter Column A_Document_Num varchar(45)
GO
Alter table Eo_Eor_Employee_I9 Alter Column A_Expiry_Date date
GO
Alter table Eo_Eor_Employee_I9 Alter Column A_Issuing_Authority varchar(128)
GO
Alter table Eo_Eor_Employee_I9 Alter Column B_Document varchar(3)
GO
Alter table Eo_Eor_Employee_I9 Alter Column B_Document_Num varchar(45)
GO
Alter table Eo_Eor_Employee_I9 Alter Column B_Expiry_Date date
GO
Alter table Eo_Eor_Employee_I9 Alter Column B_Issuing_Authority varchar(128)
GO
Alter table Eo_Eor_Employee_I9 Alter Column C_Document varchar(3)
GO
Alter table Eo_Eor_Employee_I9 Alter Column C_Document_Num varchar(45)
GO
Alter table Eo_Eor_Employee_I9 Alter Column C_Expiry_Date date
GO
Alter table Eo_Eor_Employee_I9 Alter Column C_Issuing_Authority varchar(128)
GO
Alter table Eo_Eor_Employee_I9 Alter Column Created_On datetime
GO
Alter table Eo_Eor_Employee_I9 Alter Column Eor_Employee_I9_Id bigint NOT NULL
GO
Alter table Eo_Eor_Employee_I9 Alter Column Eor_Employee_Id int
GO
Alter table Eo_Eor_Employee_I9 Alter Column Is_Deleted bit
GO
Alter table Eo_Eor_Employee_I9 Alter Column Update_Count int
GO
Alter table Eo_Eor_Employee_I9 Alter Column Updated_By int
GO
Alter table Eo_Eor_Employee_I9 Alter Column Updated_On datetime
GO
Alter table Eo_Eor_Employee_Master Alter Column Birth_Date date
GO
Alter table Eo_Eor_Employee_Master Alter Column Citizen_Status varchar(2)
GO
Alter table Eo_Eor_Employee_Master Alter Column Created_On datetime
GO
Alter table Eo_Eor_Employee_Master Alter Column Email varchar(100)
GO
Alter table Eo_Eor_Employee_Master Alter Column Eor_Employee_Master_Id int
GO
Alter table Eo_Eor_Employee_Master Alter Column Ethnicity varchar(1)
GO
Alter table Eo_Eor_Employee_Master Alter Column First_Name varchar(50)
GO
Alter table Eo_Eor_Employee_Master Alter Column Gender varchar(1)
GO
Alter table Eo_Eor_Employee_Master Alter Column Home_Department varchar(10)
GO
Alter table Eo_Eor_Employee_Master Alter Column Home_Division varchar(10)
GO
Alter table Eo_Eor_Employee_Master Alter Column Home_Venue varchar(10)
GO
Alter table Eo_Eor_Employee_Master Alter Column Is_Deleted bit
GO
Alter table Eo_Eor_Employee_Master Alter Column Is_Ssn_Verified bit
GO
Alter table Eo_Eor_Employee_Master Alter Column Last_Name varchar(50)
GO
Alter table Eo_Eor_Employee_Master Alter Column Middle_Initial varchar(2)
GO
Alter table Eo_Eor_Employee Alter Column Nra_Expiry_Date date
GO
Alter table Eo_Eor_Employee_Master Alter Column Phone1 varchar(20)
GO
Alter table Eo_Eor_Employee_Master Alter Column Phone2 varchar(20)
GO
Alter table Eo_Eor_Employee_Master Alter Column SSN varchar(10)
GO
Alter table Eo_Eor_Employee_Master Alter Column Update_Count int
GO
Alter table Eo_Eor_Employee_Master Alter Column Updated_By int
GO
Alter table Eo_Eor_Employee_Master Alter Column Updated_On datetime
GO
Alter table Eo_Eor_Employee_Minor_Trust_Fund Alter Column Account_Number varchar(60)
GO
Alter table Eo_Eor_Employee_Minor_Trust_Fund Alter Column Created_On datetime
GO
Alter table Eo_Eor_Employee_Minor_Trust_Fund Alter Column Effective_Date date
GO
Alter table Eo_Eor_Employee_Minor_Trust_Fund Alter Column Eor_Employee_Id int
GO
Alter table Eo_Eor_Employee_Minor_Trust_Fund Alter Column Eor_Employee_Minor_Trust_Fund_Id int NOT NULL
GO
Alter table Eo_Eor_Employee_Minor_Trust_Fund Alter Column Expiry_Date date
GO
Alter table Eo_Eor_Employee_Minor_Trust_Fund Alter Column Is_Active bit
GO
Alter table Eo_Eor_Employee_Minor_Trust_Fund Alter Column Is_Deleted bit
GO
Alter table Eo_Eor_Employee_Minor_Trust_Fund Alter Column Minimum_Contract decimal(9,2)
GO
Alter table Eo_Eor_Employee_Minor_Trust_Fund Alter Column Pr_Vendor_Id int
GO
Alter table Eo_Eor_Employee_Minor_Trust_Fund Alter Column Pr_Vendor2_Id int
GO
Alter table Eo_Eor_Employee_Minor_Trust_Fund Alter Column State varchar(2)
GO
Alter table Eo_Eor_Employee_Minor_Trust_Fund Alter Column Update_Count int
GO
Alter table Eo_Eor_Employee_Minor_Trust_Fund Alter Column Updated_By int
GO
Alter table Eo_Eor_Employee_Minor_Trust_Fund Alter Column Updated_On datetime
GO
Alter table Eo_Eor_Employee_Minor_Trust_Fund Alter Column Withhold_Percent decimal(9,6)
GO
Alter table Eo_Eor_Employee_Minor_Trust_Fund_Credit Alter Column Amount decimal(18,2)
GO
Alter table Eo_Eor_Employee_Minor_Trust_Fund_Credit Alter Column Created_On datetime
GO
Alter table Eo_Eor_Employee_Minor_Trust_Fund_Credit Alter Column Eor_Employee_Minor_Trust_Fund_Credit_Id smallint NOT NULL
GO
Alter table Eo_Eor_Employee_Minor_Trust_Fund_Credit Alter Column Eor_Employee_Minor_Trust_Fund_Id int
GO
Alter table Eo_Eor_Employee_Minor_Trust_Fund_Credit Alter Column Invoice_Group_Id bigint
GO
Alter table Eo_Eor_Employee_Minor_Trust_Fund_Credit Alter Column Is_Deleted bit
GO
Alter table Eo_Eor_Employee_Minor_Trust_Fund_Credit Alter Column Timecard_Deduction_Id bigint
GO
Alter table Eo_Eor_Employee_Minor_Trust_Fund_Credit Alter Column Update_Count int
GO
Alter table Eo_Eor_Employee_Minor_Trust_Fund_Credit Alter Column Updated_By int
GO
Alter table Eo_Eor_Employee_Minor_Trust_Fund_Credit Alter Column Updated_On datetime
GO
Alter table Eo_Eor_Employee_Payment Alter Column Acct_Type varchar(10)
GO
Alter table Eo_Eor_Employee_Payment Alter Column Bank_Acct varchar(20)
GO
Alter table Eo_Eor_Employee_Payment Alter Column Bank_Name varchar(45)
GO
Alter table Eo_Eor_Employee_Payment Alter Column Bank_Route varchar(15)
GO
Alter table Eo_Eor_Employee_Payment Alter Column Created_On datetime
GO
Alter table Eo_Eor_Employee_Payment Alter Column Eor_Employee_Id int
GO
Alter table Eo_Eor_Employee_Payment Alter Column Eor_Employee_Payment_Id int NOT NULL
GO
Alter table Eo_Eor_Employee_Payment Alter Column Is_Deleted bit
GO
Alter table Eo_Eor_Employee_Payment Alter Column Is_Paperless_Check_Stub bit
GO
Alter table Eo_Eor_Employee_Payment Alter Column Limit_Amount decimal(16,2)
GO
Alter table Eo_Eor_Employee_Payment Alter Column Prenote_Status varchar(2)
GO
Alter table Eo_Eor_Employee_Payment Alter Column Prenote_Status_Date date
GO
Alter table Eo_Eor_Employee_Payment Alter Column Sequence int
GO
Alter table Eo_Eor_Employee_Payment Alter Column Update_Count int
GO
Alter table Eo_Eor_Employee_Payment Alter Column Updated_By int
GO
Alter table Eo_Eor_Employee_Payment Alter Column Updated_On datetime
GO
Alter table Eo_Eor_Employee_W4_Fed Alter Column Additional_Wh decimal(9,2)
GO
Alter table Eo_Eor_Employee_W4_Fed Alter Column Created_On datetime
GO
Alter table Eo_Eor_Employee_W4_Fed Alter Column Effective_Date datetime
GO
Alter table Eo_Eor_Employee_W4_Fed Alter Column Eor_Employee_Id int
GO
Alter table Eo_Eor_Employee_W4_Fed Alter Column Eor_Employee_W4_Fed_Id bigint NOT NULL
GO
Alter table Eo_Eor_Employee_W4_Fed Alter Column Exempt_Expiry date
GO
Alter table Eo_Eor_Employee_W4_Fed Alter Column Filing_Status varchar(2)
GO
Alter table Eo_Eor_Employee_W4_Fed Alter Column Is_Deleted bit
GO
Alter table Eo_Eor_Employee_W4_Fed Alter Column Is_Fwt_Exempt bit
GO
Alter table Eo_Eor_Employee_W4_Fed Alter Column Is_Irs_Status_Lock bit
GO
Alter table Eo_Eor_Employee_W4_Fed Alter Column Is_Specify_Sui_State bit
GO
Alter table Eo_Eor_Employee_W4_Fed Alter Column Is_Sui_Res_State bit
GO
Alter table Eo_Eor_Employee_W4_Fed Alter Column Num_Allowances smallint
GO
Alter table Eo_Eor_Employee_W4_Fed Alter Column Res_State varchar(2)
GO
Alter table Eo_Eor_Employee_W4_Fed Alter Column Sui_State varchar(2)
GO
Alter table Eo_Eor_Employee_W4_Fed Alter Column Update_Count int
GO
Alter table Eo_Eor_Employee_W4_Fed Alter Column Updated_By int
GO
Alter table Eo_Eor_Employee_W4_Fed Alter Column Updated_On datetime
GO
Alter table Eo_Eor_Employee_W4_State Alter Column Created_On datetime
GO
Alter table Eo_Eor_Employee_W4_State Alter Column Effective_Date datetime
GO
Alter table Eo_Eor_Employee_W4_State Alter Column Eor_Employee_Id int
GO
Alter table Eo_Eor_Employee_W4_State Alter Column Eor_Employee_W4_State_Id bigint NOT NULL
GO
Alter table Eo_Eor_Employee_W4_State Alter Column Internal_Param_Name varchar(128)
GO
Alter table Eo_Eor_Employee_W4_State Alter Column Is_Deleted bit
GO
Alter table Eo_Eor_Employee_W4_State Alter Column State varchar(2)
GO
Alter table Eo_Eor_Employee_W4_State Alter Column Update_Count int
GO
Alter table Eo_Eor_Employee_W4_State Alter Column Updated_By int
GO
Alter table Eo_Eor_Employee_W4_State Alter Column Updated_On datetime
GO
Alter table Eo_Eor_Employee_W4_State Alter Column Value varchar(20)
GO
Alter table Eo_Eor_Loan_Out_Corp Alter Column Addr_Line_1 varchar(50)
GO
Alter table Eo_Eor_Loan_Out_Corp Alter Column Addr_Line_2 varchar(50)
GO
Alter table Eo_Eor_Loan_Out_Corp Alter Column City varchar(50)
GO
Alter table Eo_Eor_Loan_Out_Corp Alter Column Corp_Name varchar(45)
GO
Alter table Eo_Eor_Loan_Out_Corp Alter Column Country varchar(25)
GO
Alter table Eo_Eor_Loan_Out_Corp Alter Column Eor_Id tinyint
GO
Alter table Eo_Eor_Loan_Out_Corp Alter Column Eor_Loan_Out_Corp_Id int NOT NULL
GO
Alter table Eo_Eor_Loan_Out_Corp Alter Column Fed_Id varchar(11)
GO
Alter table Eo_Eor_Loan_Out_Corp Alter Column Is_Active bit
GO
Alter table Eo_Eor_Loan_Out_Corp Alter Column Is_Deleted bit
GO
Alter table Eo_Eor_Loan_Out_Corp Alter Column State varchar(15)
GO
Alter table Eo_Eor_Loan_Out_Corp Alter Column Update_Count int
GO
Alter table Eo_Eor_Loan_Out_Corp Alter Column Updated_By int
GO
Alter table Eo_Eor_Loan_Out_Corp Alter Column Updated_On datetime
GO
Alter table Eo_Eor_Loan_Out_Corp Alter Column Zip varchar(10)
GO
Alter table Eo_Eor_Loan_Out_Corp_State Alter Column Eor_Loan_Out_Corp_Id int
GO
Alter table Eo_Eor_Loan_Out_Corp_State Alter Column Eor_Loan_Out_Corp_State_Id int NOT NULL
GO
Alter table Eo_Eor_Loan_Out_Corp_State Alter Column Is_Deleted bit
GO
Alter table Eo_Eor_Loan_Out_Corp_State Alter Column State varchar(2)
GO
Alter table Eo_Eor_Loan_Out_Corp_State Alter Column State_Registration_Id varchar(45)
GO
Alter table Eo_Eor_Loan_Out_Corp_State Alter Column Status varchar(3)
GO
Alter table Eo_Eor_Loan_Out_Corp_State Alter Column Update_Count int
GO
Alter table Eo_Eor_Loan_Out_Corp_State Alter Column Updated_By int
GO
Alter table Eo_Eor_Loan_Out_Corp_State Alter Column Updated_On datetime
GO
Alter table Fr_Fringe_Line Alter Column Fr_Fringe_Line_Id int NOT NULL
GO
Alter table Fr_Fringe_Line Alter Column Fr_Fringe_Rule_Id int
GO
Alter table Fr_Fringe_Line Alter Column Fr_Fringe_Type_Id smallint
GO
Alter table Fr_Fringe_Line Alter Column Is_Bill_To_Client bit
GO
Alter table Fr_Fringe_Line Alter Column Is_Deleted bit
GO
Alter table Fr_Fringe_Line Alter Column Is_Incl_Gross bit
GO
Alter table Fr_Fringe_Line Alter Column Is_Incl_Holiday bit
GO
Alter table Fr_Fringe_Line Alter Column Is_Incl_Idle_Day bit
GO
Alter table Fr_Fringe_Line Alter Column Is_Incl_Travel_Day bit
GO
Alter table Fr_Fringe_Line Alter Column Is_Incl_Vacation bit
GO
Alter table Fr_Fringe_Line Alter Column Is_Include_Expenses bit
GO
Alter table Fr_Fringe_Line Alter Column Is_Include_Ld bit
GO
Alter table Fr_Fringe_Line Alter Column Is_Include_Mp bit
GO
Alter table Fr_Fringe_Line Alter Column Is_Include_Np bit
GO
Alter table Fr_Fringe_Line Alter Column Is_Include_Pf bit
GO
Alter table Fr_Fringe_Line Alter Column Is_Include_Rv bit
GO
Alter table Fr_Fringe_Line Alter Column Is_Pay_To_Employee bit
GO
Alter table Fr_Fringe_Line Alter Column Is_Send_To_Am bit
GO
Alter table Fr_Fringe_Line Alter Column Overhead_Type varchar(10)
GO
Alter table Fr_Fringe_Line Alter Column Pay_Type_Code varchar(15)
GO
Alter table Fr_Fringe_Line Alter Column Update_Count int
GO
Alter table Fr_Fringe_Line Alter Column Updated_By int
GO
Alter table Fr_Fringe_Line Alter Column Updated_On datetime
GO
Alter table Fr_Fringe_Line_Detail Alter Column Amount decimal(16,6)
GO
Alter table Fr_Fringe_Line_Detail Alter Column Cap_Annual decimal(9,2)
GO
Alter table Fr_Fringe_Line_Detail Alter Column Cap_Annual_Per_Client decimal(9,2)
GO
Alter table Fr_Fringe_Line_Detail Alter Column Cap_Daily decimal(9,2)
GO
Alter table Fr_Fringe_Line_Detail Alter Column Cap_Episode decimal(9,2)
GO
Alter table Fr_Fringe_Line_Detail Alter Column Cap_Project decimal(9,2)
GO
Alter table Fr_Fringe_Line_Detail Alter Column Effective_Date date
GO
Alter table Fr_Fringe_Line_Detail Alter Column Expiry_Date date
GO
Alter table Fr_Fringe_Line_Detail Alter Column Fr_Fringe_Line_Detail_Id int NOT NULL
GO
Alter table Fr_Fringe_Line_Detail Alter Column Fr_Fringe_Line_Id int
GO
Alter table Fr_Fringe_Line_Detail Alter Column Is_Deleted bit
GO
Alter table Fr_Fringe_Line_Detail Alter Column Max_Units decimal(9,4)
GO
Alter table Fr_Fringe_Line_Detail Alter Column Max_Units_Daily decimal(9,4)
GO
Alter table Fr_Fringe_Line_Detail Alter Column Min_Units decimal(9,4)
GO
Alter table Fr_Fringe_Line_Detail Alter Column Multiplier_Code varchar(20)
GO
Alter table Fr_Fringe_Line_Detail Alter Column Pr_Vendor_Id int
GO
Alter table Fr_Fringe_Line_Detail Alter Column Rounding_Code varchar(10)
GO
Alter table Fr_Fringe_Line_Detail Alter Column Update_Count int
GO
Alter table Fr_Fringe_Line_Detail Alter Column Updated_By int
GO
Alter table Fr_Fringe_Line_Detail Alter Column Updated_On datetime
GO
Alter table Fr_Fringe_Mapping Alter Column Client_Id int
GO
Alter table Fr_Fringe_Mapping Alter Column Day_Keys varchar(10)
GO
Alter table Fr_Fringe_Mapping Alter Column Fr_Fringe_Mapping_Id int NOT NULL
GO
Alter table Fr_Fringe_Mapping Alter Column Fr_Fringe_Rule_Id int
GO
Alter table Fr_Fringe_Mapping Alter Column Fr_Fringe_Type_Id smallint
GO
Alter table Fr_Fringe_Mapping Alter Column Is_Deleted bit
GO
Alter table Fr_Fringe_Mapping Alter Column Map_Type varchar(10)
GO
Alter table Fr_Fringe_Mapping Alter Column Tk1_From varchar(20)
GO
Alter table Fr_Fringe_Mapping Alter Column Tk1_To varchar(20)
GO
Alter table Fr_Fringe_Mapping Alter Column Tk1_Val varchar(20)
GO
Alter table Fr_Fringe_Mapping Alter Column Tk10_From varchar(20)
GO
Alter table Fr_Fringe_Mapping Alter Column Tk10_To varchar(20)
GO
Alter table Fr_Fringe_Mapping Alter Column Tk10_Val varchar(20)
GO
Alter table Fr_Fringe_Mapping Alter Column Tk2_From varchar(20)
GO
Alter table Fr_Fringe_Mapping Alter Column Tk2_To varchar(20)
GO
Alter table Fr_Fringe_Mapping Alter Column Tk2_Val varchar(20)
GO
Alter table Fr_Fringe_Mapping Alter Column Tk3_From varchar(20)
GO
Alter table Fr_Fringe_Mapping Alter Column Tk3_To varchar(20)
GO
Alter table Fr_Fringe_Mapping Alter Column Tk3_Val varchar(20)
GO
Alter table Fr_Fringe_Mapping Alter Column Tk4_From varchar(20)
GO
Alter table Fr_Fringe_Mapping Alter Column Tk4_To varchar(20)
GO
Alter table Fr_Fringe_Mapping Alter Column Tk4_Val varchar(20)
GO
Alter table Fr_Fringe_Mapping Alter Column Tk5_From varchar(20)
GO
Alter table Fr_Fringe_Mapping Alter Column Tk5_To varchar(20)
GO
Alter table Fr_Fringe_Mapping Alter Column Tk5_Val varchar(20)
GO
Alter table Fr_Fringe_Mapping Alter Column Tk6_From varchar(20)
GO
Alter table Fr_Fringe_Mapping Alter Column Tk6_To varchar(20)
GO
Alter table Fr_Fringe_Mapping Alter Column Tk6_Val varchar(20)
GO
Alter table Fr_Fringe_Mapping Alter Column Tk7_From varchar(20)
GO
Alter table Fr_Fringe_Mapping Alter Column Tk7_To varchar(20)
GO
Alter table Fr_Fringe_Mapping Alter Column Tk7_Val varchar(20)
GO
Alter table Fr_Fringe_Mapping Alter Column Tk8_From varchar(20)
GO
Alter table Fr_Fringe_Mapping Alter Column Tk8_To varchar(20)
GO
Alter table Fr_Fringe_Mapping Alter Column Tk8_Val varchar(20)
GO
Alter table Fr_Fringe_Mapping Alter Column Tk9_From varchar(20)
GO
Alter table Fr_Fringe_Mapping Alter Column Tk9_To varchar(20)
GO
Alter table Fr_Fringe_Mapping Alter Column Tk9_Val varchar(20)
GO
Alter table Fr_Fringe_Mapping Alter Column Update_Count int
GO
Alter table Fr_Fringe_Mapping Alter Column Updated_By int
GO
Alter table Fr_Fringe_Mapping Alter Column Updated_On datetime
GO
Alter table Fr_Fringe_Rule Alter Column Fr_Fringe_Rule_Id int NOT NULL
GO
Alter table Fr_Fringe_Rule Alter Column Fringe_Code varchar(50)
GO
Alter table Fr_Fringe_Rule Alter Column Fringe_Description varchar(255)
GO
Alter table Fr_Fringe_Rule Alter Column Is_Deleted bit
GO
Alter table Fr_Fringe_Rule Alter Column Update_Count int
GO
Alter table Fr_Fringe_Rule Alter Column Updated_By int
GO
Alter table Fr_Fringe_Rule Alter Column Updated_On datetime
GO
Alter table Fr_Fringe_Rule_Assignment Alter Column Budget_Type_Id tinyint
GO
Alter table Fr_Fringe_Rule_Assignment Alter Column Contract_Id int
GO
Alter table Fr_Fringe_Rule_Assignment Alter Column Day_Number varchar(10)
GO
Alter table Fr_Fringe_Rule_Assignment Alter Column Day_Of_Week varchar(10)
GO
Alter table Fr_Fringe_Rule_Assignment Alter Column Day_Type varchar(15)
GO
Alter table Fr_Fringe_Rule_Assignment Alter Column Fr_Fringe_Rule_Assignment_Id int NOT NULL
GO
Alter table Fr_Fringe_Rule_Assignment Alter Column Fr_Fringe_Rule_Id int
GO
Alter table Fr_Fringe_Rule_Assignment Alter Column Hire_Location_Id smallint
GO
Alter table Fr_Fringe_Rule_Assignment Alter Column Is_Deleted bit
GO
Alter table Fr_Fringe_Rule_Assignment Alter Column Is_Prod varchar(5)
GO
Alter table Fr_Fringe_Rule_Assignment Alter Column Project_Category_Id tinyint
GO
Alter table Fr_Fringe_Rule_Assignment Alter Column Project_Special_Rule_Id smallint
GO
Alter table Fr_Fringe_Rule_Assignment Alter Column Schedule_Id int
GO
Alter table Fr_Fringe_Rule_Assignment Alter Column Schedule_Occupation_Id int
GO
Alter table Fr_Fringe_Rule_Assignment Alter Column Union_Contract_Id int
GO
Alter table Fr_Fringe_Rule_Assignment Alter Column Update_Count int
GO
Alter table Fr_Fringe_Rule_Assignment Alter Column Updated_By int
GO
Alter table Fr_Fringe_Rule_Assignment Alter Column Updated_On datetime
GO
Alter table Fr_Fringe_Rule_Assignment Alter Column Work_Status_Desc varchar(20)
GO
Alter table Fr_Fringe_Rule_Assignment Alter Column Work_Zone varchar(20)
GO
Alter table Fr_Fringe_Type Alter Column Calc_Order int
GO
Alter table Fr_Fringe_Type Alter Column Description varchar(200)
GO
Alter table Fr_Fringe_Type Alter Column Fr_Fringe_Type_Id smallint NOT NULL
GO
Alter table Fr_Fringe_Type Alter Column Fringe_Sub_Type varchar(50)
GO
Alter table Fr_Fringe_Type Alter Column Fringe_Type varchar(50)
GO
Alter table Fr_Fringe_Type Alter Column Is_401K bit
GO
Alter table Fr_Fringe_Type Alter Column Is_Annuity bit
GO
Alter table Fr_Fringe_Type Alter Column Is_Deleted bit
GO
Alter table Fr_Fringe_Type Alter Column Is_Holiday bit
GO
Alter table Fr_Fringe_Type Alter Column Is_Pension bit
GO
Alter table Fr_Fringe_Type Alter Column Is_Vacation bit
GO
Alter table Fr_Fringe_Type Alter Column Is_Welfare bit
GO
Alter table Fr_Fringe_Type Alter Column Lia_Gl_Acct varchar(30)
GO
Alter table Fr_Fringe_Type Alter Column Print_Order int
GO
Alter table Fr_Fringe_Type Alter Column Tk1_Val varchar(20)
GO
Alter table Fr_Fringe_Type Alter Column Tk10_Val varchar(20)
GO
Alter table Fr_Fringe_Type Alter Column Tk2_Val varchar(20)
GO
Alter table Fr_Fringe_Type Alter Column Tk3_Val varchar(20)
GO
Alter table Fr_Fringe_Type Alter Column Tk4_Val varchar(20)
GO
Alter table Fr_Fringe_Type Alter Column Tk5_Val varchar(20)
GO
Alter table Fr_Fringe_Type Alter Column Tk6_Val varchar(20)
GO
Alter table Fr_Fringe_Type Alter Column Tk7_Val varchar(20)
GO
Alter table Fr_Fringe_Type Alter Column Tk8_Val varchar(20)
GO
Alter table Fr_Fringe_Type Alter Column Tk9_Val varchar(20)
GO
Alter table Fr_Fringe_Type Alter Column Update_Count int
GO
Alter table Fr_Fringe_Type Alter Column Updated_By int
GO
Alter table Fr_Fringe_Type Alter Column Updated_On datetime
GO
Alter table Hg_Change_Of_Day_Rule Alter Column Description varchar(255)
GO
Alter table Hg_Change_Of_Day_Rule Alter Column Hg_Change_Of_Day_Rule_Id int NOT NULL
GO
Alter table Hg_Change_Of_Day_Rule Alter Column Is_Active bit
GO
Alter table Hg_Change_Of_Day_Rule Alter Column Is_Deleted bit
GO
Alter table Hg_Change_Of_Day_Rule Alter Column Rule_Name varchar(100)
GO
Alter table Hg_Change_Of_Day_Rule Alter Column Update_Count int
GO
Alter table Hg_Change_Of_Day_Rule Alter Column Updated_By int
GO
Alter table Hg_Change_Of_Day_Rule Alter Column Updated_On datetime
GO
Alter table Hg_Change_Of_Day_Rule_Assignment Alter Column Budget_Type_Id tinyint
GO
Alter table Hg_Change_Of_Day_Rule_Assignment Alter Column Contract_Id int
GO
Alter table Hg_Change_Of_Day_Rule_Assignment Alter Column Day_Number varchar(10)
GO
Alter table Hg_Change_Of_Day_Rule_Assignment Alter Column Day_Of_Week varchar(10)
GO
Alter table Hg_Change_Of_Day_Rule_Assignment Alter Column Hg_Change_Of_Day_Rule_Assignment_Id int NOT NULL
GO
Alter table Hg_Change_Of_Day_Rule_Assignment Alter Column Hg_Change_Of_Day_Rule_Id int
GO
Alter table Hg_Change_Of_Day_Rule_Assignment Alter Column Hire_Location_Id smallint
GO
Alter table Hg_Change_Of_Day_Rule_Assignment Alter Column Is_Deleted bit
GO
Alter table Hg_Change_Of_Day_Rule_Assignment Alter Column Is_Prod varchar(5)
GO
Alter table Hg_Change_Of_Day_Rule_Assignment Alter Column Project_Category_Id tinyint
GO
Alter table Hg_Change_Of_Day_Rule_Assignment Alter Column Project_Special_Rule_Id smallint
GO
Alter table Hg_Change_Of_Day_Rule_Assignment Alter Column Schedule_Id int
GO
Alter table Hg_Change_Of_Day_Rule_Assignment Alter Column Schedule_Occupation_Id int
GO
Alter table Hg_Change_Of_Day_Rule_Assignment Alter Column Union_Contract_Id int
GO
Alter table Hg_Change_Of_Day_Rule_Assignment Alter Column Update_Count int
GO
Alter table Hg_Change_Of_Day_Rule_Assignment Alter Column Updated_By int
GO
Alter table Hg_Change_Of_Day_Rule_Assignment Alter Column Updated_On datetime
GO
Alter table Hg_Change_Of_Day_Rule_Assignment Alter Column Work_Status varchar(15)
GO
Alter table Hg_Change_Of_Day_Rule_Assignment Alter Column Work_Status_Desc varchar(20)
GO
Alter table Hg_Change_Of_Day_Rule_Assignment Alter Column Work_Zone varchar(20)
GO
Alter table Hg_Change_Of_Day_Rule_Detail Alter Column Effective_Date date
GO
Alter table Hg_Change_Of_Day_Rule_Detail Alter Column Elapsed_Hrs int
GO
Alter table Hg_Change_Of_Day_Rule_Detail Alter Column Elapsed_Hrs_Condition varchar(2)
GO
Alter table Hg_Change_Of_Day_Rule_Detail Alter Column Hg_Change_Of_Day_Rule_Detail_Id int NOT NULL
GO
Alter table Hg_Change_Of_Day_Rule_Detail Alter Column Hg_Change_Of_Day_Rule_Id int
GO
Alter table Hg_Change_Of_Day_Rule_Detail Alter Column In_Time_Of_Day decimal(9,2)
GO
Alter table Hg_Change_Of_Day_Rule_Detail Alter Column Is_Affects_Current_Day bit
GO
Alter table Hg_Change_Of_Day_Rule_Detail Alter Column Is_Change_Into bit
GO
Alter table Hg_Change_Of_Day_Rule_Detail Alter Column Is_Change_Out bit
GO
Alter table Hg_Change_Of_Day_Rule_Detail Alter Column Is_Deleted bit
GO
Alter table Hg_Change_Of_Day_Rule_Detail Alter Column Out_Time_Of_Day decimal(9,2)
GO
Alter table Hg_Change_Of_Day_Rule_Detail Alter Column Process_Option varchar(20)
GO
Alter table Hg_Consec_Day_Pay_Band Alter Column Consec_Day_Pay_Band_Id int NOT NULL
GO
Alter table Hg_Consec_Day_Pay_Band Alter Column Description varchar(255)
GO
Alter table Hg_Consec_Day_Pay_Band Alter Column Is_Active bit
GO
Alter table Hg_Consec_Day_Pay_Band Alter Column Is_Deleted bit
GO
Alter table Hg_Consec_Day_Pay_Band Alter Column Pay_Band_Name varchar(45)
GO
Alter table Hg_Consec_Day_Pay_Band Alter Column Update_Count int
GO
Alter table Hg_Consec_Day_Pay_Band Alter Column Updated_By int
GO
Alter table Hg_Consec_Day_Pay_Band Alter Column Updated_On datetime
GO
Alter table Hg_Consec_Day_Pay_Band_Detail Alter Column Band_Num int
GO
Alter table Hg_Consec_Day_Pay_Band_Detail Alter Column Band_Repeat_Count int
GO
Alter table Hg_Consec_Day_Pay_Band_Detail Alter Column Consec_Day_Pay_Band_Detail_Id int NOT NULL
GO
Alter table Hg_Consec_Day_Pay_Band_Detail Alter Column Consec_Day_Pay_Band_Id int
GO
Alter table Hg_Consec_Day_Pay_Band_Detail Alter Column Effective_Date date
GO
Alter table Hg_Consec_Day_Pay_Band_Detail Alter Column Elapsed_Hrs decimal(9,2)
GO
Alter table Hg_Consec_Day_Pay_Band_Detail Alter Column From_Time decimal(9,2)
GO
Alter table Hg_Consec_Day_Pay_Band_Detail Alter Column Is_Deleted bit
GO
Alter table Hg_Consec_Day_Pay_Band_Detail Alter Column Pay_Code varchar(5)
GO
Alter table Hg_Consec_Day_Pay_Band_Detail Alter Column Pay_Hours decimal(9,2)
GO
Alter table Hg_Consec_Day_Pay_Band_Detail Alter Column Pay_Rate_Src varchar(5)
GO
Alter table Hg_Consec_Day_Pay_Band_Detail Alter Column Pension_Code varchar(5)
GO
Alter table Hg_Consec_Day_Pay_Band_Detail Alter Column Pension_Hours decimal(9,2)
GO
Alter table Hg_Consec_Day_Pay_Band_Detail Alter Column To_Time decimal(9,2)
GO
Alter table Hg_Consec_Day_Rule Alter Column Description varchar(255)
GO
Alter table Hg_Consec_Day_Rule Alter Column Hg_Consec_Day_Rule_Id int NOT NULL
GO
Alter table Hg_Consec_Day_Rule Alter Column Is_Active bit
GO
Alter table Hg_Consec_Day_Rule Alter Column Is_Any_2_Idle_Days_Break_Wk bit
GO
Alter table Hg_Consec_Day_Rule Alter Column Is_Deleted bit
GO
Alter table Hg_Consec_Day_Rule Alter Column Is_Idle_Before_After_Ok bit
GO
Alter table Hg_Consec_Day_Rule Alter Column Is_Must_Be_Day_1_5 bit
GO
Alter table Hg_Consec_Day_Rule Alter Column Is_Work bit
GO
Alter table Hg_Consec_Day_Rule Alter Column Must_Work_After smallint
GO
Alter table Hg_Consec_Day_Rule Alter Column Must_Work_Before smallint
GO
Alter table Hg_Consec_Day_Rule Alter Column Rounding_Mins int
GO
Alter table Hg_Consec_Day_Rule Alter Column Rule_Name varchar(100)
GO
Alter table Hg_Consec_Day_Rule Alter Column Update_Count int
GO
Alter table Hg_Consec_Day_Rule Alter Column Updated_By int
GO
Alter table Hg_Consec_Day_Rule Alter Column Updated_On datetime
GO
Alter table Hg_Consec_Day_Rule_Assignment Alter Column Budget_Type_Id tinyint
GO
Alter table Hg_Consec_Day_Rule_Assignment Alter Column Contract_Id int
GO
Alter table Hg_Consec_Day_Rule_Assignment Alter Column Contract_Type_Id smallint
GO
Alter table Hg_Consec_Day_Rule_Assignment Alter Column Day_Number varchar(10)
GO
Alter table Hg_Consec_Day_Rule_Assignment Alter Column Day_Of_Week varchar(10)
GO
Alter table Hg_Consec_Day_Rule_Assignment Alter Column Hg_Consec_Day_Rule_Assignment_Id int NOT NULL
GO
Alter table Hg_Consec_Day_Rule_Assignment Alter Column Hg_Consec_Day_Rule_Id int
GO
Alter table Hg_Consec_Day_Rule_Assignment Alter Column Hire_Location_Id smallint
GO
Alter table Hg_Consec_Day_Rule_Assignment Alter Column Is_Deleted bit
GO
Alter table Hg_Consec_Day_Rule_Assignment Alter Column Is_Prod varchar(5)
GO
Alter table Hg_Consec_Day_Rule_Assignment Alter Column Project_Category_Id tinyint
GO
Alter table Hg_Consec_Day_Rule_Assignment Alter Column Project_Special_Rule_Id smallint
GO
Alter table Hg_Consec_Day_Rule_Assignment Alter Column Schedule_Id int
GO
Alter table Hg_Consec_Day_Rule_Assignment Alter Column Schedule_Occupation_Id int
GO
Alter table Hg_Consec_Day_Rule_Assignment Alter Column Union_Contract_Id int
GO
Alter table Hg_Consec_Day_Rule_Assignment Alter Column Unworked_Day_Type varchar(15)
GO
Alter table Hg_Consec_Day_Rule_Assignment Alter Column Update_Count int
GO
Alter table Hg_Consec_Day_Rule_Assignment Alter Column Updated_By int
GO
Alter table Hg_Consec_Day_Rule_Assignment Alter Column Updated_On datetime
GO
Alter table Hg_Consec_Day_Rule_Assignment Alter Column Work_Status_Desc varchar(20)
GO
Alter table Hg_Consec_Day_Rule_Assignment Alter Column Work_Zone varchar(20)
GO
Alter table Hg_Consec_Day_Rule_Detail Alter Column Consec_Day_Pay_Band_Id int
GO
Alter table Hg_Consec_Day_Rule_Detail Alter Column Day_Type int
GO
Alter table Hg_Consec_Day_Rule_Detail Alter Column Effective_Date date
GO
Alter table Hg_Consec_Day_Rule_Detail Alter Column Hg_Consec_Day_Rule_Detail_Id int NOT NULL
GO
Alter table Hg_Consec_Day_Rule_Detail Alter Column Hg_Consec_Day_Rule_Id int
GO
Alter table Hg_Consec_Day_Rule_Detail Alter Column Is_Counts_To_2_Consec_Idle bit
GO
Alter table Hg_Consec_Day_Rule_Detail Alter Column Is_Counts_To_Consec bit
GO
Alter table Hg_Consec_Day_Rule_Detail Alter Column Is_Counts_To_Workweek bit
GO
Alter table Hg_Consec_Day_Rule_Detail Alter Column Is_Deleted bit
GO
Alter table Hg_Consec_Day_Rule_Detail Alter Column Is_Include_Day_In_Wkly_Guar bit
GO
Alter table Hg_Consec_Day_Rule_Detail Alter Column Is_Include_In_Wkly_Ot_Total bit
GO
Alter table Hg_Consec_Day_Rule_Detail Alter Column Ot_Premium decimal(8,6)
GO
Alter table Hg_Consec_Day_Rule_Detail Alter Column Pay_Code varchar(5)
GO
Alter table Hg_Consec_Day_Rule_Detail Alter Column Pay_Hours decimal(9,2)
GO
Alter table Hg_Consec_Day_Rule_Detail Alter Column Pay_Rate_Src varchar(5)
GO
Alter table Hg_Consec_Day_Rule_Detail Alter Column Pension_Code varchar(5)
GO
Alter table Hg_Consec_Day_Rule_Detail Alter Column Pension_Hours decimal(9,2)
GO
Alter table Hg_Contract Alter Column Am_Contract_Type varchar(45)
GO
Alter table Hg_Contract Alter Column Contract_Id int NOT NULL
GO
Alter table Hg_Contract Alter Column Contract_Name varchar(128)
GO
Alter table Hg_Contract Alter Column Contract_Type_Id smallint
GO
Alter table Hg_Contract Alter Column Description varchar(255)
GO
Alter table Hg_Contract Alter Column Is_Calc_Fringes bit
GO
Alter table Hg_Contract Alter Column Is_Deleted bit
GO
Alter table Hg_Contract Alter Column Is_Force_Prem_Ot_Based_10 bit
GO
Alter table Hg_Contract Alter Column Is_Gold_Time_Supported bit
GO
Alter table Hg_Contract Alter Column Is_Half_Day_Allowed bit
GO
Alter table Hg_Contract Alter Column Is_Hide_Drive_Time bit
GO
Alter table Hg_Contract Alter Column Is_Hire_Locations_Not_Required bit
GO
Alter table Hg_Contract Alter Column Is_Ndb_Allowed bit
GO
Alter table Hg_Contract Alter Column Is_Non_Union bit
GO
Alter table Hg_Contract Alter Column Is_Prev_Wk_Consec_Days bit
GO
Alter table Hg_Contract Alter Column Is_Same_Bump_On_Premium_Day bit
GO
Alter table Hg_Contract Alter Column Is_Sunday_Is_Day_7 bit
GO
Alter table Hg_Contract Alter Column Ot_Rounding_Mins int
GO
Alter table Hg_Contract Alter Column Time_Rounding_Day_Mins int
GO
Alter table Hg_Contract Alter Column Time_Rounding_Punch_Mins int
GO
Alter table Hg_Contract Alter Column Travel_Hours_Max decimal(9,2)
GO
Alter table Hg_Contract Alter Column Travel_Hours_Min decimal(9,2)
GO
Alter table Hg_Contract Alter Column Update_Count int
GO
Alter table Hg_Contract Alter Column Updated_By int
GO
Alter table Hg_Contract Alter Column Updated_On datetime
GO
Alter table Hg_Contract_Hire_Location Alter Column Contract_Hire_Location_Id int NOT NULL
GO
Alter table Hg_Contract_Hire_Location Alter Column Contract_Id int
GO
Alter table Hg_Contract_Hire_Location Alter Column Hire_Location_Id smallint
GO
Alter table Hg_Contract_Hire_Location Alter Column Is_Deleted bit
GO
Alter table Hg_Contract_Hire_Location Alter Column Update_Count int
GO
Alter table Hg_Contract_Hire_Location Alter Column Updated_By int
GO
Alter table Hg_Contract_Hire_Location Alter Column Updated_On datetime
GO
Alter table Hg_Contract_Type Alter Column Contract_Type varchar(30)
GO
Alter table Hg_Contract_Type Alter Column Contract_Type_Description varchar(255)
GO
Alter table Hg_Contract_Type Alter Column Contract_Type_Id smallint
GO
Alter table Hg_Contract_Type Alter Column Is_Deleted bit
GO
Alter table Hg_Contract_Type Alter Column Update_Count int
GO
Alter table Hg_Contract_Type Alter Column Updated_By int
GO
Alter table Hg_Contract_Type Alter Column Updated_On datetime
GO
Alter table Hg_Contract_Type Alter Column Value_Number decimal(12,6)
GO
Alter table Hg_Contract_Work_Location Alter Column Contract_Id int
GO
Alter table Hg_Contract_Work_Location Alter Column Contract_Work_Location_Id int NOT NULL
GO
Alter table Hg_Contract_Work_Location Alter Column Is_Deleted bit
GO
Alter table Hg_Contract_Work_Location Alter Column Location_Id smallint
GO
Alter table Hg_Contract_Work_Location Alter Column Update_Count int
GO
Alter table Hg_Contract_Work_Location Alter Column Updated_By int
GO
Alter table Hg_Contract_Work_Location Alter Column Updated_On datetime
GO
Alter table Hg_Meal_Penalty Alter Column Description varchar(255)
GO
Alter table Hg_Meal_Penalty Alter Column Is_Deleted bit
GO
Alter table Hg_Meal_Penalty Alter Column Meal_Penalty_Id int NOT NULL
GO
Alter table Hg_Meal_Penalty Alter Column Mp_Name varchar(100)
GO
Alter table Hg_Meal_Penalty Alter Column Mp_Rule_Num int
GO
Alter table Hg_Meal_Penalty Alter Column Update_Count int
GO
Alter table Hg_Meal_Penalty Alter Column Updated_By int
GO
Alter table Hg_Meal_Penalty Alter Column Updated_On datetime
GO
Alter table Hg_Meal_Penalty_Assignment Alter Column Budget_Type_Id tinyint
GO
Alter table Hg_Meal_Penalty_Assignment Alter Column Contract_Id int
GO
Alter table Hg_Meal_Penalty_Assignment Alter Column Contract_Type_Id smallint
GO
Alter table Hg_Meal_Penalty_Assignment Alter Column Effective_Date date
GO
Alter table Hg_Meal_Penalty_Assignment Alter Column Hire_Location_Id smallint
GO
Alter table Hg_Meal_Penalty_Assignment Alter Column Is_Deleted bit
GO
Alter table Hg_Meal_Penalty_Assignment Alter Column Is_Prod varchar(5)
GO
Alter table Hg_Meal_Penalty_Assignment Alter Column Meal_Penalty_Assignment_Id int NOT NULL
GO
Alter table Hg_Meal_Penalty_Assignment Alter Column Meal_Penalty_Id int
GO
Alter table Hg_Meal_Penalty_Assignment Alter Column Project_Category_Id tinyint
GO
Alter table Hg_Meal_Penalty_Assignment Alter Column Project_Special_Rule_Id smallint
GO
Alter table Hg_Meal_Penalty_Assignment Alter Column Schedule_Id int
GO
Alter table Hg_Meal_Penalty_Assignment Alter Column Schedule_Occupation_Id int
GO
Alter table Hg_Meal_Penalty_Assignment Alter Column Union_Contract_Id int
GO
Alter table Hg_Meal_Penalty_Assignment Alter Column Update_Count int
GO
Alter table Hg_Meal_Penalty_Assignment Alter Column Updated_By int
GO
Alter table Hg_Meal_Penalty_Assignment Alter Column Updated_On datetime
GO
Alter table Hg_Meal_Penalty_Assignment Alter Column Work_State varchar(5)
GO
Alter table Hg_Meal_Penalty_Assignment Alter Column Work_Zone varchar(20)
GO
Alter table Hg_Meal_Penalty_Detail Alter Column Effective_Date date
GO
Alter table Hg_Meal_Penalty_Detail Alter Column Grace_Period int
GO
Alter table Hg_Meal_Penalty_Detail Alter Column Grace_Period_2 int
GO
Alter table Hg_Meal_Penalty_Detail Alter Column Interval_Mins int
GO
Alter table Hg_Meal_Penalty_Detail Alter Column Interval_Mins_2 int
GO
Alter table Hg_Meal_Penalty_Detail Alter Column Is_Allow_French_Hours bit
GO
Alter table Hg_Meal_Penalty_Detail Alter Column Is_Deleted bit
GO
Alter table Hg_Meal_Penalty_Detail Alter Column Is_Grace_Period_2_Diff bit
GO
Alter table Hg_Meal_Penalty_Detail Alter Column Is_Incl_Mkup_Am bit
GO
Alter table Hg_Meal_Penalty_Detail Alter Column Is_Incl_Mkup_Pm bit
GO
Alter table Hg_Meal_Penalty_Detail Alter Column Is_Incl_Travel_Am bit
GO
Alter table Hg_Meal_Penalty_Detail Alter Column Is_Incl_Travel_Pm bit
GO
Alter table Hg_Meal_Penalty_Detail Alter Column Is_Last_Meal_Walking_Allowed bit
GO
Alter table Hg_Meal_Penalty_Detail Alter Column Is_Meal_2_Same_As_Meal_1 bit
GO
Alter table Hg_Meal_Penalty_Detail Alter Column Is_Meal_Nd_In_Gold_Time bit
GO
Alter table Hg_Meal_Penalty_Detail Alter Column Is_Meals_Nd bit
GO
Alter table Hg_Meal_Penalty_Detail Alter Column Is_Portal_To_Portal bit
GO
Alter table Hg_Meal_Penalty_Detail Alter Column Is_Subtract_Meal_In_Gold_Time bit
GO
Alter table Hg_Meal_Penalty_Detail Alter Column Last_Meal_Min_Hrs_Amt decimal(9,2)
GO
Alter table Hg_Meal_Penalty_Detail Alter Column Last_Meal_Min_Hrs_Code varchar(5)
GO
Alter table Hg_Meal_Penalty_Detail Alter Column Last_Meal_Total_Work_Min decimal(9,2)
GO
Alter table Hg_Meal_Penalty_Detail Alter Column Last_Meal_Walking_Grace_Period decimal(9,4)
GO
Alter table Hg_Meal_Penalty_Detail Alter Column Max_Meals_With_Penalty int
GO
Alter table Hg_Meal_Penalty_Detail Alter Column Meal_Len_Max decimal(9,2)
GO
Alter table Hg_Meal_Penalty_Detail Alter Column Meal_Len_Min decimal(9,2)
GO
Alter table Hg_Meal_Penalty_Detail Alter Column Meal_Penalty_Detail_Id int NOT NULL
GO
Alter table Hg_Meal_Penalty_Detail Alter Column Meal_Penalty_Id int
GO
Alter table Hg_Meal_Penalty_Detail Alter Column Mp_Buyout_Amt decimal(9,2)
GO
Alter table Hg_Meal_Penalty_Detail Alter Column Ndb_Cutoff_Interval decimal(4,2)
GO
Alter table Hg_Meal_Penalty_Detail Alter Column Only_1_Meal_Within_Amt decimal(9,4)
GO
Alter table Hg_Meal_Penalty_Detail Alter Column Only_1_Meal_Within_Code varchar(5)
GO
Alter table Hg_Meal_Penalty_Detail Alter Column Pay_Last_Meal_Time_Code varchar(5)
GO
Alter table Hg_Meal_Penalty_Detail Alter Column Penalty_Increment_Mins int
GO
Alter table Hg_Meal_Penalty_Detail Alter Column Penalty_Meal_1_Code varchar(5)
GO
Alter table Hg_Meal_Penalty_Detail Alter Column Penalty_Meal_1_Rate decimal(16,6)
GO
Alter table Hg_Meal_Penalty_Detail Alter Column Penalty_Time_Max decimal(9,2)
GO
Alter table Hg_Meal_Penalty_Detail Alter Column Penalty_Time_Min decimal(9,2)
GO
Alter table Hg_Meal_Penalty_Detail Alter Column Update_Count int
GO
Alter table Hg_Meal_Penalty_Detail Alter Column Updated_By int
GO
Alter table Hg_Meal_Penalty_Detail Alter Column Updated_On datetime
GO
Alter table Hg_Meal_Penalty_Detail Alter Column Wrap_Grace_Period int
GO
Alter table Hg_Meal_Penalty_Meal Alter Column Is_Deleted bit
GO
Alter table Hg_Meal_Penalty_Meal Alter Column Is_Meal_Interval_1_Pay_Hour bit
GO
Alter table Hg_Meal_Penalty_Meal Alter Column Is_Meal_Interval_2_Pay_Hour bit
GO
Alter table Hg_Meal_Penalty_Meal Alter Column Is_Meal_Interval_3_Pay_Hour bit
GO
Alter table Hg_Meal_Penalty_Meal Alter Column Is_Meal_Interval_4_Pay_Hour bit
GO
Alter table Hg_Meal_Penalty_Meal Alter Column Is_Meal_Interval_5_Pay_Hour bit
GO
Alter table Hg_Meal_Penalty_Meal Alter Column Meal_Elapsed_Max decimal(9,2)
GO
Alter table Hg_Meal_Penalty_Meal Alter Column Meal_Elapsed_Min decimal(9,2)
GO
Alter table Hg_Meal_Penalty_Meal Alter Column Meal_Interval_1_Amt decimal(9,4)
GO
Alter table Hg_Meal_Penalty_Meal Alter Column Meal_Interval_1_Code varchar(5)
GO
Alter table Hg_Meal_Penalty_Meal Alter Column Meal_Interval_2_Amt decimal(9,4)
GO
Alter table Hg_Meal_Penalty_Meal Alter Column Meal_Interval_2_Code varchar(5)
GO
Alter table Hg_Meal_Penalty_Meal Alter Column Meal_Interval_3_Amt decimal(9,4)
GO
Alter table Hg_Meal_Penalty_Meal Alter Column Meal_Interval_3_Code varchar(5)
GO
Alter table Hg_Meal_Penalty_Meal Alter Column Meal_Interval_4_Amt decimal(9,2)
GO
Alter table Hg_Meal_Penalty_Meal Alter Column Meal_Interval_4_Code varchar(5)
GO
Alter table Hg_Meal_Penalty_Meal Alter Column Meal_Interval_5_Amt decimal(9,2)
GO
Alter table Hg_Meal_Penalty_Meal Alter Column Meal_Interval_5_Code varchar(5)
GO
Alter table Hg_Meal_Penalty_Meal Alter Column Meal_Interval_X_Max int
GO
Alter table Hg_Meal_Penalty_Meal Alter Column Meal_Intervals int
GO
Alter table Hg_Meal_Penalty_Meal Alter Column Meal_Late_Flat decimal(9,2)
GO
Alter table Hg_Meal_Penalty_Meal Alter Column Meal_Missed_Flat decimal(9,2)
GO
Alter table Hg_Meal_Penalty_Meal Alter Column Meal_Number int
GO
Alter table Hg_Meal_Penalty_Meal Alter Column Meal_Penalty_Detail_Id int
GO
Alter table Hg_Meal_Penalty_Meal Alter Column Meal_Penalty_Meal_Id int NOT NULL
GO
Alter table Hg_Meal_Penalty_Meal Alter Column Update_Count int
GO
Alter table Hg_Meal_Penalty_Meal Alter Column Updated_By int
GO
Alter table Hg_Meal_Penalty_Meal Alter Column Updated_On datetime
GO
Alter table Hg_Min_Call_Assignment Alter Column Budget_Type_Id tinyint
GO
Alter table Hg_Min_Call_Assignment Alter Column Contract_Id int
GO
Alter table Hg_Min_Call_Assignment Alter Column Contract_Type_Id smallint
GO
Alter table Hg_Min_Call_Assignment Alter Column Day_Number varchar(10)
GO
Alter table Hg_Min_Call_Assignment Alter Column Day_Of_Week varchar(10)
GO
Alter table Hg_Min_Call_Assignment Alter Column Day_Type varchar(15)
GO
Alter table Hg_Min_Call_Assignment Alter Column Hg_Min_Call_Assignment_Id int NOT NULL
GO
Alter table Hg_Min_Call_Assignment Alter Column Hire_Location_Id smallint
GO
Alter table Hg_Min_Call_Assignment Alter Column Is_Deleted bit
GO
Alter table Hg_Min_Call_Assignment Alter Column Is_Prod varchar(5)
GO
Alter table Hg_Min_Call_Assignment Alter Column Min_Call_Hours decimal(9,2)
GO
Alter table Hg_Min_Call_Assignment Alter Column Number_Of_Days_Worked int
GO
Alter table Hg_Min_Call_Assignment Alter Column Project_Category_Id tinyint
GO
Alter table Hg_Min_Call_Assignment Alter Column Project_Special_Rule_Id smallint
GO
Alter table Hg_Min_Call_Assignment Alter Column Rpv_Min_Call_Hours decimal(9,2)
GO
Alter table Hg_Min_Call_Assignment Alter Column Rpv_Min_Call_Mult int
GO
Alter table Hg_Min_Call_Assignment Alter Column Schedule_Id int
GO
Alter table Hg_Min_Call_Assignment Alter Column Schedule_Occupation_Id int
GO
Alter table Hg_Min_Call_Assignment Alter Column Union_Contract_Id int
GO
Alter table Hg_Min_Call_Assignment Alter Column Update_Count int
GO
Alter table Hg_Min_Call_Assignment Alter Column Updated_By int
GO
Alter table Hg_Min_Call_Assignment Alter Column Updated_On datetime
GO
Alter table Hg_Min_Call_Assignment Alter Column Work_Zone varchar(20)
GO
Alter table Hg_Night_Premium Alter Column Description varchar(255)
GO
Alter table Hg_Night_Premium Alter Column Is_Deleted bit
GO
Alter table Hg_Night_Premium Alter Column Night_Premium_Id int NOT NULL
GO
Alter table Hg_Night_Premium Alter Column Np_Name varchar(45)
GO
Alter table Hg_Night_Premium Alter Column Update_Count int
GO
Alter table Hg_Night_Premium Alter Column Updated_By int
GO
Alter table Hg_Night_Premium Alter Column Updated_On datetime
GO
Alter table Hg_Night_Premium_Assignment Alter Column Budget_Type_Id tinyint
GO
Alter table Hg_Night_Premium_Assignment Alter Column Contract_Id int
GO
Alter table Hg_Night_Premium_Assignment Alter Column Contract_Type_Id smallint
GO
Alter table Hg_Night_Premium_Assignment Alter Column Effective_Date date
GO
Alter table Hg_Night_Premium_Assignment Alter Column Hire_Location_Id smallint
GO
Alter table Hg_Night_Premium_Assignment Alter Column Is_Deleted bit
GO
Alter table Hg_Night_Premium_Assignment Alter Column Is_Prod varchar(5)
GO
Alter table Hg_Night_Premium_Assignment Alter Column Night_Premium_Assignment_Id int NOT NULL
GO
Alter table Hg_Night_Premium_Assignment Alter Column Night_Premium_Id int
GO
Alter table Hg_Night_Premium_Assignment Alter Column Project_Category_Id tinyint
GO
Alter table Hg_Night_Premium_Assignment Alter Column Project_Special_Rule_Id smallint
GO
Alter table Hg_Night_Premium_Assignment Alter Column Schedule_Id int
GO
Alter table Hg_Night_Premium_Assignment Alter Column Schedule_Occupation_Id int
GO
Alter table Hg_Night_Premium_Assignment Alter Column Union_Contract_Id int
GO
Alter table Hg_Night_Premium_Assignment Alter Column Update_Count int
GO
Alter table Hg_Night_Premium_Assignment Alter Column Updated_By int
GO
Alter table Hg_Night_Premium_Assignment Alter Column Updated_On datetime
GO
Alter table Hg_Night_Premium_Assignment Alter Column Work_State varchar(5)
GO
Alter table Hg_Night_Premium_Assignment Alter Column Work_Zone varchar(20)
GO
Alter table Hg_Night_Premium_Detail Alter Column Called_To_Work_Begin decimal(9,2)
GO
Alter table Hg_Night_Premium_Detail Alter Column Called_To_Work_End decimal(9,2)
GO
Alter table Hg_Night_Premium_Detail Alter Column Effective_Date date
GO
Alter table Hg_Night_Premium_Detail Alter Column Is_Deleted bit
GO
Alter table Hg_Night_Premium_Detail Alter Column Is_Incl_Mkup_Am bit
GO
Alter table Hg_Night_Premium_Detail Alter Column Is_Incl_Mkup_Pm bit
GO
Alter table Hg_Night_Premium_Detail Alter Column Is_Incl_Travel_Am bit
GO
Alter table Hg_Night_Premium_Detail Alter Column Is_Incl_Travel_Pm bit
GO
Alter table Hg_Night_Premium_Detail Alter Column Is_Pay_At_1X_Only bit
GO
Alter table Hg_Night_Premium_Detail Alter Column Is_Pay_On_1X_Only bit
GO
Alter table Hg_Night_Premium_Detail Alter Column Is_Pay_On_Gold_Time bit
GO
Alter table Hg_Night_Premium_Detail Alter Column Is_Pay_Worked_Only bit
GO
Alter table Hg_Night_Premium_Detail Alter Column Max_Hourly_Rate decimal(16,6)
GO
Alter table Hg_Night_Premium_Detail Alter Column Night_Premium_Detail_Id int NOT NULL
GO
Alter table Hg_Night_Premium_Detail Alter Column Night_Premium_Id int
GO
Alter table Hg_Night_Premium_Detail Alter Column Premium_Percentage decimal(9,2)
GO
Alter table Hg_Night_Premium_Detail Alter Column Update_Count int
GO
Alter table Hg_Night_Premium_Detail Alter Column Updated_By int
GO
Alter table Hg_Night_Premium_Detail Alter Column Updated_On datetime
GO
Alter table Hg_Night_Premium_Detail Alter Column Work_Day_Start_Begin decimal(9,2)
GO
Alter table Hg_Night_Premium_Detail Alter Column Work_Day_Start_End decimal(9,2)
GO
Alter table Hg_Ot_Rule Alter Column Description varchar(255)
GO
Alter table Hg_Ot_Rule Alter Column Is_Active bit
GO
Alter table Hg_Ot_Rule Alter Column Is_Deleted bit
GO
Alter table Hg_Ot_Rule Alter Column Is_Standard_Rule bit
GO
Alter table Hg_Ot_Rule Alter Column Ot_Rule_Id SMALLINT
GO
Alter table Hg_Ot_Rule Alter Column Rule_Name varchar(100)
GO
Alter table Hg_Ot_Rule Alter Column Update_Count int
GO
Alter table Hg_Ot_Rule Alter Column Updated_By int
GO
Alter table Hg_Ot_Rule Alter Column Updated_On datetime
GO
Alter table Hg_Ot_Rule_Assignment Alter Column Budget_Type_Id tinyint
GO
Alter table Hg_Ot_Rule_Assignment Alter Column Contract_Id int
GO
Alter table Hg_Ot_Rule_Assignment Alter Column Contract_Type_Id smallint
GO
Alter table Hg_Ot_Rule_Assignment Alter Column Day_Number varchar(10)
GO
Alter table Hg_Ot_Rule_Assignment Alter Column Day_Of_Week varchar(10)
GO
Alter table Hg_Ot_Rule_Assignment Alter Column Day_Type varchar(15)
GO
Alter table Hg_Ot_Rule_Assignment Alter Column Effective_Date date
GO
Alter table Hg_Ot_Rule_Assignment Alter Column Hire_Location_Id smallint
GO
Alter table Hg_Ot_Rule_Assignment Alter Column Holiday_Code varchar(20)
GO
Alter table Hg_Ot_Rule_Assignment Alter Column Is_Deleted bit
GO
Alter table Hg_Ot_Rule_Assignment Alter Column Is_Prod varchar(5)
GO
Alter table Hg_Ot_Rule_Assignment Alter Column Number_Of_Days_Worked int
GO
Alter table Hg_Ot_Rule_Assignment Alter Column Ot_Rule_Assignment_Id bigint
GO
Alter table Hg_Ot_Rule_Assignment Alter Column Ot_Rule_Id SMALLINT
GO
Alter table Hg_Ot_Rule_Assignment Alter Column Project_Category_Id tinyint
GO
Alter table Hg_Ot_Rule_Assignment Alter Column Project_Special_Rule_Id smallint
GO
Alter table Hg_Ot_Rule_Assignment Alter Column Schedule_Id int
GO
Alter table Hg_Ot_Rule_Assignment Alter Column Schedule_Occupation_Id int
GO
Alter table Hg_Ot_Rule_Assignment Alter Column Union_Contract_Id int
GO
Alter table Hg_Ot_Rule_Assignment Alter Column Update_Count int
GO
Alter table Hg_Ot_Rule_Assignment Alter Column Updated_By int
GO
Alter table Hg_Ot_Rule_Assignment Alter Column Updated_On datetime
GO
Alter table Hg_Ot_Rule_Assignment Alter Column Work_State varchar(5)
GO
Alter table Hg_Ot_Rule_Assignment Alter Column Work_Status_Desc varchar(20)
GO
Alter table Hg_Ot_Rule_Assignment Alter Column Work_Zone varchar(20)
GO
Alter table Hg_Ot_Rule_Detail Alter Column Day_Code varchar(5)
GO
Alter table Hg_Ot_Rule_Detail Alter Column Gold_Time_After decimal(9,2)
GO
Alter table Hg_Ot_Rule_Detail Alter Column Is_Apply_Ot_Ceiling bit
GO
Alter table Hg_Ot_Rule_Detail Alter Column Is_Deleted bit
GO
Alter table Hg_Ot_Rule_Detail Alter Column Is_Gold_Time_Round_1St_Hour bit
GO
Alter table Hg_Ot_Rule_Detail Alter Column Is_Multi_Gold_Time_Rule bit
GO
Alter table Hg_Ot_Rule_Detail Alter Column Is_Travel_In_Min_Call bit
GO
Alter table Hg_Ot_Rule_Detail Alter Column Is_Travel_Outside_Mc_Counts_To_Gold bit
GO
Alter table Hg_Ot_Rule_Detail Alter Column Ot_Premium decimal(7,6)
GO
Alter table Hg_Ot_Rule_Detail Alter Column Ot_Rule_Detail_Id bigint
GO
Alter table Hg_Ot_Rule_Detail Alter Column Ot_Rule_Header_Id bigint
GO
Alter table Hg_Ot_Rule_Detail Alter Column Past_Midnight_Percent decimal(9,4)
GO
Alter table Hg_Ot_Rule_Detail Alter Column Short_Week_Proration_Percent decimal(9,6)
GO
Alter table Hg_Ot_Rule_Detail Alter Column Travel_Max_Mult int
GO
Alter table Hg_Ot_Rule_Detail Alter Column Travel_Min_Mult int
GO
Alter table Hg_Ot_Rule_Header Alter Column Daily_Unpaid_Travel decimal(9,2)
GO
Alter table Hg_Ot_Rule_Header Alter Column Default_100X decimal(5,2)
GO
Alter table Hg_Ot_Rule_Header Alter Column Default_150X decimal(5,2)
GO
Alter table Hg_Ot_Rule_Header Alter Column Default_200X decimal(5,2)
GO
Alter table Hg_Ot_Rule_Header Alter Column Effective_Date date
GO
Alter table Hg_Ot_Rule_Header Alter Column Is_Deleted bit
GO
Alter table Hg_Ot_Rule_Header Alter Column Is_Gold_Calc_Elapsed bit
GO
Alter table Hg_Ot_Rule_Header Alter Column Is_Ot_Calc_Elapsed bit
GO
Alter table Hg_Ot_Rule_Header Alter Column Is_Prev_Wk_Consec_Days bit
GO
Alter table Hg_Ot_Rule_Header Alter Column Is_Sunday_Is_Day_7 bit
GO
Alter table Hg_Ot_Rule_Header Alter Column Is_Wk_Tot_Include_Travel bit
GO
Alter table Hg_Ot_Rule_Header Alter Column Ot_Rule_Header_Id bigint
GO
Alter table Hg_Ot_Rule_Header Alter Column Ot_Rule_Id SMALLINT
GO
Alter table Hg_Ot_Rule_Header Alter Column Rule_Calc_Method varchar(10)
GO
Alter table Hg_Ot_Rule_Header Alter Column Rule_Long_Day_Id int
GO
Alter table Hg_Ot_Rule_Header Alter Column Update_Count int
GO
Alter table Hg_Ot_Rule_Header Alter Column Updated_By int
GO
Alter table Hg_Ot_Rule_Header Alter Column Updated_On datetime
GO
Alter table Hg_Ot_Rule_Header Alter Column Wk_Tot_1X decimal(9,2)
GO
Alter table Hg_Ot_Rule_Header Alter Column Wk_Tot_Calc_Method varchar(5)
GO
Alter table Hg_Ot_Rule_Header Alter Column Wk_Tot_Days_To_Count varchar(5)
GO
Alter table Hg_Ot_Rule_Multiplier Alter Column Created_On datetime
GO
Alter table Hg_Ot_Rule_Multiplier Alter Column Is_Deleted bit
GO
Alter table Hg_Ot_Rule_Multiplier Alter Column Ot_Rule_Multiplier_Id int
GO
Alter table Hg_Ot_Rule_Multiplier Alter Column Rule_Multiplier_Name varchar(128)
GO
Alter table Hg_Ot_Rule_Multiplier Alter Column Rule_Sort_Index int
GO
Alter table Hg_Ot_Rule_Multiplier Alter Column Updated_By int
GO
Alter table Hg_Ot_Rule_Multiplier Alter Column Updated_On datetime
GO
Alter table Hg_Ot_Rule_Multiplier_Detail Alter Column Created_On datetime
GO
Alter table Hg_Ot_Rule_Multiplier_Detail Alter Column Is_Deleted bit
GO
Alter table Hg_Ot_Rule_Multiplier_Detail Alter Column Ot_Rule_Detail_Id bigint
GO
Alter table Hg_Ot_Rule_Multiplier_Detail Alter Column Ot_Rule_Multiplier_Detail_Id bigint
GO
Alter table Hg_Ot_Rule_Multiplier_Detail Alter Column Ot_Rule_Multiplier_Id int
GO
Alter table Hg_Ot_Rule_Multiplier_Detail Alter Column Rule_Hours decimal(5,2)
GO
Alter table Hg_Ot_Rule_Multiplier_Detail Alter Column Rule_Multiplier DECIMAL(12,6)
GO
Alter table Hg_Ot_Rule_Multiplier_Detail Alter Column Updated_By int
GO
Alter table Hg_Ot_Rule_Multiplier_Detail Alter Column Updated_On datetime
GO
Alter table Hg_Prod_Fee_Assignment Alter Column Budget_Type_Id tinyint
GO
Alter table Hg_Prod_Fee_Assignment Alter Column Contract_Id int
GO
Alter table Hg_Prod_Fee_Assignment Alter Column Day_Number varchar(10)
GO
Alter table Hg_Prod_Fee_Assignment Alter Column Day_Of_Week varchar(10)
GO
Alter table Hg_Prod_Fee_Assignment Alter Column Hire_Location_Id smallint
GO
Alter table Hg_Prod_Fee_Assignment Alter Column Is_Deleted bit
GO
Alter table Hg_Prod_Fee_Assignment Alter Column Is_Pay_Prod_Fee bit
GO
Alter table Hg_Prod_Fee_Assignment Alter Column Is_Prod varchar(5)
GO
Alter table Hg_Prod_Fee_Assignment Alter Column Prod_Fee_Assignment_Id int NOT NULL
GO
Alter table Hg_Prod_Fee_Assignment Alter Column Project_Category_Id tinyint
GO
Alter table Hg_Prod_Fee_Assignment Alter Column Project_Special_Rule_Id smallint
GO
Alter table Hg_Prod_Fee_Assignment Alter Column Schedule_Id int
GO
Alter table Hg_Prod_Fee_Assignment Alter Column Schedule_Occupation_Id int
GO
Alter table Hg_Prod_Fee_Assignment Alter Column Union_Contract_Id int
GO
Alter table Hg_Prod_Fee_Assignment Alter Column Update_Count int
GO
Alter table Hg_Prod_Fee_Assignment Alter Column Updated_By int
GO
Alter table Hg_Prod_Fee_Assignment Alter Column Updated_On datetime
GO
Alter table Hg_Prod_Fee_Assignment Alter Column Work_Status varchar(15)
GO
Alter table Hg_Prod_Fee_Assignment Alter Column Work_Status_Desc varchar(20)
GO
Alter table Hg_Prod_Fee_Assignment Alter Column Work_Zone varchar(20)
GO
Alter table Hg_Rest_Violation_Rule Alter Column Description varchar(255)
GO
Alter table Hg_Rest_Violation_Rule Alter Column Hg_Rest_Violation_Rule_Id int NOT NULL
GO
Alter table Hg_Rest_Violation_Rule Alter Column Is_Active bit
GO
Alter table Hg_Rest_Violation_Rule Alter Column Is_Deleted bit
GO
Alter table Hg_Rest_Violation_Rule Alter Column Rule_Name varchar(100)
GO
Alter table Hg_Rest_Violation_Rule Alter Column Update_Count int
GO
Alter table Hg_Rest_Violation_Rule Alter Column Updated_By int
GO
Alter table Hg_Rest_Violation_Rule Alter Column Updated_On datetime
GO
Alter table Hg_Rest_Violation_Rule_Assignment Alter Column Budget_Type_Id tinyint
GO
Alter table Hg_Rest_Violation_Rule_Assignment Alter Column Contract_Id int
GO
Alter table Hg_Rest_Violation_Rule_Assignment Alter Column Contract_Type_Id smallint
GO
Alter table Hg_Rest_Violation_Rule_Assignment Alter Column Day_Number varchar(10)
GO
Alter table Hg_Rest_Violation_Rule_Assignment Alter Column Day_of_Week varchar(10)
GO
Alter table Hg_Rest_Violation_Rule_Assignment Alter Column Hg_Rest_Violation_Rule_Assignment_Id int NOT NULL
GO
Alter table Hg_Rest_Violation_Rule_Assignment Alter Column Hg_Rest_Violation_Rule_Id int
GO
Alter table Hg_Rest_Violation_Rule_Assignment Alter Column Hire_Location_Id smallint
GO
Alter table Hg_Rest_Violation_Rule_Assignment Alter Column Is_Deleted bit
GO
Alter table Hg_Rest_Violation_Rule_Assignment Alter Column Is_Prod varchar(5)
GO
Alter table Hg_Rest_Violation_Rule_Assignment Alter Column Prior_Day_Elapsed_Hrs decimal(9,2)
GO
Alter table Hg_Rest_Violation_Rule_Assignment Alter Column Project_Category_Id tinyint
GO
Alter table Hg_Rest_Violation_Rule_Assignment Alter Column project_special_rule varchar(50)
GO
Alter table Hg_Rest_Violation_Rule_Assignment Alter Column Schedule_Id int
GO
Alter table Hg_Rest_Violation_Rule_Assignment Alter Column Schedule_Occupation_Id int
GO
Alter table Hg_Rest_Violation_Rule_Assignment Alter Column Union_Contract_Id int
GO
Alter table Hg_Rest_Violation_Rule_Assignment Alter Column Update_Count int
GO
Alter table Hg_Rest_Violation_Rule_Assignment Alter Column Updated_By int
GO
Alter table Hg_Rest_Violation_Rule_Assignment Alter Column Updated_On datetime
GO
Alter table Hg_Rest_Violation_Rule_Assignment Alter Column Work_Zone varchar(20)
GO
Alter table Hg_Rest_Violation_Rule_Detail Alter Column Am_Adjustment_Hrs decimal(9,2)
GO
Alter table Hg_Rest_Violation_Rule_Detail Alter Column Band_1_Daily decimal(4,2)
GO
Alter table Hg_Rest_Violation_Rule_Detail Alter Column Band_2_Daily decimal(4,2)
GO
Alter table Hg_Rest_Violation_Rule_Detail Alter Column Band_3_Daily decimal(4,2)
GO
Alter table Hg_Rest_Violation_Rule_Detail Alter Column Effective_Date date
GO
Alter table Hg_Rest_Violation_Rule_Detail Alter Column Hg_Rest_Violation_Rule_Detail_Id int NOT NULL
GO
Alter table Hg_Rest_Violation_Rule_Detail Alter Column Hg_Rest_Violation_Rule_Id int
GO
Alter table Hg_Rest_Violation_Rule_Detail Alter Column Interval int
GO
Alter table Hg_Rest_Violation_Rule_Detail Alter Column Is_Allow_Overrides bit
GO
Alter table Hg_Rest_Violation_Rule_Detail Alter Column Is_Calc_On_Elapsed bit
GO
Alter table Hg_Rest_Violation_Rule_Detail Alter Column Is_Deleted bit
GO
Alter table Hg_Rest_Violation_Rule_Detail Alter Column Is_Incl_Mkup_Am bit
GO
Alter table Hg_Rest_Violation_Rule_Detail Alter Column Is_Incl_Mkup_Pm bit
GO
Alter table Hg_Rest_Violation_Rule_Detail Alter Column Is_Incl_Travel_Am bit
GO
Alter table Hg_Rest_Violation_Rule_Detail Alter Column Is_Incl_Travel_Pm bit
GO
Alter table Hg_Rest_Violation_Rule_Detail Alter Column Is_Multi_Band bit
GO
Alter table Hg_Rest_Violation_Rule_Detail Alter Column Is_Portal_To_Portal bit
GO
Alter table Hg_Rest_Violation_Rule_Detail Alter Column Pm_Adjustment_Hrs decimal(9,2)
GO
Alter table Hg_Rest_Violation_Rule_Detail Alter Column Rule_1_Duration_Daily varchar(10)
GO
Alter table Hg_Rest_Violation_Rule_Detail Alter Column Rule_1_Payment_Daily varchar(10)
GO
Alter table Hg_Rest_Violation_Rule_Detail Alter Column Rule_2_Duration_Daily varchar(10)
GO
Alter table Hg_Rest_Violation_Rule_Detail Alter Column Rule_2_Payment_Daily varchar(10)
GO
Alter table Hg_Rest_Violation_Rule_Detail Alter Column Rule_3_Duration_Daily varchar(10)
GO
Alter table Hg_Rest_Violation_Rule_Detail Alter Column Rule_3_Payment_Daily varchar(10)
GO
Alter table Hg_Rest_Violation_Rule_Detail Alter Column Rv_Multiplier_Cap int
GO
Alter table Hg_Rest_Violation_Rule_Detail Alter Column Rv_Total_Cap decimal(9,2)
GO
Alter table Hg_Rest_Violation_Rule_Detail Alter Column Weekly_5Day_Duration_Band1 varchar(15)
GO
Alter table Hg_Rest_Violation_Rule_Detail Alter Column Weekly_5Day_Duration_Band2 varchar(15)
GO
Alter table Hg_Rest_Violation_Rule_Detail Alter Column Weekly_5Day_Payment_Band1 varchar(15)
GO
Alter table Hg_Rest_Violation_Rule_Detail Alter Column Weekly_5Day_Payment_Band2 varchar(15)
GO
Alter table Hg_Rest_Violation_Rule_Detail Alter Column Weekly_5Day_Weekend_Len_Band1 decimal(4,2)
GO
Alter table Hg_Rest_Violation_Rule_Detail Alter Column Weekly_5Day_Weekend_Len_Band2 decimal(4,2)
GO
Alter table Hg_Rest_Violation_Rule_Detail Alter Column Weekly_6Day_Duration varchar(15)
GO
Alter table Hg_Rest_Violation_Rule_Detail Alter Column Weekly_6Day_Payment varchar(15)
GO
Alter table Hg_Rest_Violation_Rule_Detail Alter Column Weekly_6Day_Weekend_Len decimal(4,2)
GO
Alter table Hg_Rest_Violation_Rule_Detail Alter Column Weekly_7Day_Duration varchar(15)
GO
Alter table Hg_Rest_Violation_Rule_Detail Alter Column Weekly_7Day_Payment varchar(15)
GO
Alter table Hg_Rest_Violation_Rule_Detail Alter Column Weekly_7Day_Weekend_Len decimal(4,2)
GO
Alter table Hg_Rest_Violation_Rule_Detail Alter Column Weekly_Day1_Start_Time decimal(4,2)
GO
Alter table Hg_Rule_Long_Day Alter Column Description varchar(255)
GO
Alter table Hg_Rule_Long_Day Alter Column Is_Active bit
GO
Alter table Hg_Rule_Long_Day Alter Column Is_Deleted bit
GO
Alter table Hg_Rule_Long_Day Alter Column Is_Elapsed_Hours bit
GO
Alter table Hg_Rule_Long_Day Alter Column Is_Include_Travel bit
GO
Alter table Hg_Rule_Long_Day Alter Column Is_Replace_Hours_After_Penalty bit
GO
Alter table Hg_Rule_Long_Day Alter Column Long_Day_Name varchar(45)
GO
Alter table Hg_Rule_Long_Day Alter Column Number_Of_Hours decimal(9,2)
GO
Alter table Hg_Rule_Long_Day Alter Column Penalty_Start_Hours decimal(9,2)
GO
Alter table Hg_Rule_Long_Day Alter Column Rule_Long_Day_Id int NOT NULL
GO
Alter table Hg_Rule_Long_Day Alter Column Update_Count int
GO
Alter table Hg_Rule_Long_Day Alter Column Updated_By int
GO
Alter table Hg_Rule_Long_Day Alter Column Updated_On datetime
GO
Alter table Hg_Rule_Long_Day_Detail Alter Column Band_Num int
GO
Alter table Hg_Rule_Long_Day_Detail Alter Column Day_5_Penalty varchar(5)
GO
Alter table Hg_Rule_Long_Day_Detail Alter Column Day_5_Type varchar(5)
GO
Alter table Hg_Rule_Long_Day_Detail Alter Column Day_6_Penalty varchar(5)
GO
Alter table Hg_Rule_Long_Day_Detail Alter Column Day_6_Type varchar(5)
GO
Alter table Hg_Rule_Long_Day_Detail Alter Column Day_7_Penalty varchar(5)
GO
Alter table Hg_Rule_Long_Day_Detail Alter Column Day_7_Type varchar(5)
GO
Alter table Hg_Rule_Long_Day_Detail Alter Column Effective_Date date
GO
Alter table Hg_Rule_Long_Day_Detail Alter Column Hol_Penalty varchar(5)
GO
Alter table Hg_Rule_Long_Day_Detail Alter Column Hol_Type varchar(5)
GO
Alter table Hg_Rule_Long_Day_Detail Alter Column Intervals int
GO
Alter table Hg_Rule_Long_Day_Detail Alter Column Is_Deleted bit
GO
Alter table Hg_Rule_Long_Day_Detail Alter Column Length_Mins int
GO
Alter table Hg_Rule_Long_Day_Detail Alter Column Rule_Long_Day_Detail_Id int NOT NULL
GO
Alter table Hg_Rule_Long_Day_Detail Alter Column Rule_Long_Day_Id int
GO
Alter table Hg_Scale_Rate Alter Column Benefit_Hourly_Scale_Rate decimal(16,6)
GO
Alter table Hg_Scale_Rate Alter Column Contract_Type_Id smallint
GO
Alter table Hg_Scale_Rate Alter Column Distant_Hourly_Scale_Ot_Rate decimal(16,6)
GO
Alter table Hg_Scale_Rate Alter Column Distant_Hourly_Scale_Rate decimal(16,6)
GO
Alter table Hg_Scale_Rate Alter Column Distant_Scale_Prod_Fee decimal(16,6)
GO
Alter table Hg_Scale_Rate Alter Column Distant_Scale_Rate decimal(16,6)
GO
Alter table Hg_Scale_Rate Alter Column Effective_Date date
GO
Alter table Hg_Scale_Rate Alter Column Hourly_Scale_Ot_Rate decimal(16,6)
GO
Alter table Hg_Scale_Rate Alter Column Hourly_Scale_Rate decimal(16,6)
GO
Alter table Hg_Scale_Rate Alter Column Import_Datetime datetime
GO
Alter table Hg_Scale_Rate Alter Column Import_File_Name varchar(255)
GO
Alter table Hg_Scale_Rate Alter Column Is_Deleted bit
GO
Alter table Hg_Scale_Rate Alter Column Is_Prod varchar(50)
GO
Alter table Hg_Scale_Rate Alter Column Rate_Units varchar(3)
GO
Alter table Hg_Scale_Rate Alter Column Scale_Prod_Fee decimal(16,6)
GO
Alter table Hg_Scale_Rate Alter Column Scale_Prod_Fee_Units varchar(3)
GO
Alter table Hg_Scale_Rate Alter Column Scale_Rate decimal(16,6)
GO
Alter table Hg_Scale_Rate Alter Column Scale_Rate_Id int NOT NULL
GO
Alter table Hg_Scale_Rate Alter Column Schedule_Occupation_Id int
GO
Alter table Hg_Scale_Rate Alter Column Update_Count int
GO
Alter table Hg_Scale_Rate Alter Column Updated_By int
GO
Alter table Hg_Scale_Rate Alter Column Updated_On datetime
GO
Alter table Hg_Scale_Rate Alter Column Work_Zone varchar(20)
GO
Alter table Hg_Schedule Alter Column Description varchar(255)
GO
Alter table Hg_Schedule Alter Column Distant_Guarantee_Days int
GO
Alter table Hg_Schedule Alter Column Distant_Guarantee_Hrs decimal(9,2)
GO
Alter table Hg_Schedule Alter Column Gold_Time_Paid_Gap_Interval decimal(9,2)
GO
Alter table Hg_Schedule Alter Column Gold_Time_Unpaid_Gap_Interval decimal(9,2)
GO
Alter table Hg_Schedule Alter Column Guarantee_Days int
GO
Alter table Hg_Schedule Alter Column Guarantee_Hrs decimal(9,2)
GO
Alter table Hg_Schedule Alter Column Is_2X_After_8Hrs_1_Pnt_5X bit
GO
Alter table Hg_Schedule Alter Column Is_Auto_Apply_Wrap_Grace bit
GO
Alter table Hg_Schedule Alter Column Is_Deleted bit
GO
Alter table Hg_Schedule Alter Column Is_Disallow_Hourly_Guarantee bit
GO
Alter table Hg_Schedule Alter Column Is_Disallow_Pay_Daily bit
GO
Alter table Hg_Schedule Alter Column Is_Disallow_Pay_Hourly bit
GO
Alter table Hg_Schedule Alter Column Is_Disallow_Pay_Weekly bit
GO
Alter table Hg_Schedule Alter Column Is_Display_Mp_Msg bit
GO
Alter table Hg_Schedule Alter Column Is_Exempt_Ind bit
GO
Alter table Hg_Schedule Alter Column Is_Hide_Drive_Time bit
GO
Alter table Hg_Schedule Alter Column Is_Hide_Guarantee_Hrs bit
GO
Alter table Hg_Schedule Alter Column Is_On_Call_Ind bit
GO
Alter table Hg_Schedule Alter Column Is_On_Call_Pay_Gold_Ot_Only bit
GO
Alter table Hg_Schedule Alter Column Is_On_Call_Pay_Ld bit
GO
Alter table Hg_Schedule Alter Column Is_On_Call_Pay_Mp bit
GO
Alter table Hg_Schedule Alter Column Is_On_Call_Pay_Np bit
GO
Alter table Hg_Schedule Alter Column Is_On_Call_Pay_Rv bit
GO
Alter table Hg_Schedule Alter Column Is_On_Call_Pay_Same_As_Non_Exempt bit
GO
Alter table Hg_Schedule Alter Column Is_One_Idle_Breaks_Wk bit
GO
Alter table Hg_Schedule Alter Column Is_Pay_2Nd_Meal bit
GO
Alter table Hg_Schedule Alter Column Is_Pay_At_Scale_Rate bit
GO
Alter table Hg_Schedule Alter Column Is_Pay_Prod_Fee bit
GO
Alter table Hg_Schedule Alter Column Is_Pay_Short_Week_Studio bit
GO
Alter table Hg_Schedule Alter Column Is_Pay_Wkly_Unworked_Hrs_At_1X bit
GO
Alter table Hg_Schedule Alter Column Is_Scale_Ot_Ind bit
GO
Alter table Hg_Schedule Alter Column Is_Stay_On_Day7_Until_Break bit
GO
Alter table Hg_Schedule Alter Column Is_Suppress_Daily_Guar_For_Wkly bit
GO
Alter table Hg_Schedule Alter Column Is_Suppress_Mp_Waived_Msg bit
GO
Alter table Hg_Schedule Alter Column Is_Venue_Const_Time bit
GO
Alter table Hg_Schedule Alter Column Is_Venue_High_Time bit
GO
Alter table Hg_Schedule Alter Column Is_Venue_Job_Title_Day_Split bit
GO
Alter table Hg_Schedule Alter Column Is_Venue_Loading_Time bit
GO
Alter table Hg_Schedule Alter Column Is_Venue_Maint_Costcode_Time bit
GO
Alter table Hg_Schedule Alter Column Is_Venue_Rigging_Time bit
GO
Alter table Hg_Schedule Alter Column Is_Waive_2_Of_150 bit
GO
Alter table Hg_Schedule Alter Column Is_Weekly_Ot bit
GO
Alter table Hg_Schedule Alter Column Max_Basic_Hourly_Rate decimal(16,6)
GO
Alter table Hg_Schedule Alter Column Max_Mult_When_Ot_Cap_Reached decimal(4,2)
GO
Alter table Hg_Schedule Alter Column Min_Call_Hrs decimal(9,2)
GO
Alter table Hg_Schedule Alter Column Ot_Hourly_Cap decimal(20,6)
GO
Alter table Hg_Schedule Alter Column Prem_Cap_Day_6 decimal(9,2)
GO
Alter table Hg_Schedule Alter Column Prem_Cap_Day_7 decimal(9,2)
GO
Alter table Hg_Schedule Alter Column Schedule_Code varchar(20)
GO
Alter table Hg_Schedule Alter Column Schedule_Id int NOT NULL
GO
Alter table Hg_Schedule Alter Column Schedule_Name varchar(50)
GO
Alter table Hg_Schedule Alter Column Sum_To_Total varchar(2)
GO
Alter table Hg_Schedule Alter Column Timecard_Type_Id tinyint
GO
Alter table Hg_Schedule Alter Column Union_Contract_Id int
GO
Alter table Hg_Schedule Alter Column Update_Count int
GO
Alter table Hg_Schedule Alter Column Updated_By int
GO
Alter table Hg_Schedule Alter Column Updated_On datetime
GO
Alter table Hg_Schedule Alter Column Venue_Maint_Costcode_Value varchar(15)
GO
Alter table Hg_Schedule Alter Column Weekly_Cap decimal(9,2)
GO
Alter table Hg_Schedule_Occupation Alter Column Am_Occ_Code varchar(20)
GO
Alter table Hg_Schedule_Occupation Alter Column Description varchar(255)
GO
Alter table Hg_Schedule_Occupation Alter Column Distant_Guarantee_Days int
GO
Alter table Hg_Schedule_Occupation Alter Column Distant_Guarantee_Hours decimal(9,2)
GO
Alter table Hg_Schedule_Occupation Alter Column Guarantee_Days int
GO
Alter table Hg_Schedule_Occupation Alter Column Guarantee_Hours decimal(9,2)
GO
Alter table Hg_Schedule_Occupation Alter Column Is_Active bit
GO
Alter table Hg_Schedule_Occupation Alter Column Is_Allowed_For_Corp bit
GO
Alter table Hg_Schedule_Occupation Alter Column Is_Calc_Prod_Fee bit
GO
Alter table Hg_Schedule_Occupation Alter Column Is_Deleted bit
GO
Alter table Hg_Schedule_Occupation Alter Column Is_Executive bit
GO
Alter table Hg_Schedule_Occupation Alter Column Is_Nymtf bit
GO
Alter table Hg_Schedule_Occupation Alter Column Is_Talent bit
GO
Alter table Hg_Schedule_Occupation Alter Column Occ_Code varchar(20)
GO
Alter table Hg_Schedule_Occupation Alter Column Schedule_Id int
GO
Alter table Hg_Schedule_Occupation Alter Column Schedule_Occupation_Id int NOT NULL
GO
Alter table Hg_Schedule_Occupation Alter Column Union_Occ_Code varchar(20)
GO
Alter table Hg_Schedule_Occupation Alter Column Update_Count int
GO
Alter table Hg_Schedule_Occupation Alter Column Updated_By int
GO
Alter table Hg_Schedule_Occupation Alter Column Updated_On datetime
GO
Alter table Hg_Schedule_Occupation Alter Column Wcomp_Fee_Override varchar(15)
GO
Alter table Hg_Schedule_Occupation Alter Column Wcomp_Type_Code varchar(15)
GO
Alter table Hg_State_Min_Wage Alter Column Effective_Date date
GO
Alter table Hg_State_Min_Wage Alter Column Is_Deleted bit
GO
Alter table Hg_State_Min_Wage Alter Column Location_Id smallint
GO
Alter table Hg_State_Min_Wage Alter Column Min_Wage decimal(9,2)
GO
Alter table Hg_State_Min_Wage Alter Column State_Code varchar(20)
GO
Alter table Hg_State_Min_Wage Alter Column State_Min_Wage_Id smallint NOT NULL
GO
Alter table Hg_State_Min_Wage Alter Column Update_Count int
GO
Alter table Hg_State_Min_Wage Alter Column Updated_By int
GO
Alter table Hg_State_Min_Wage Alter Column Updated_On datetime
GO
Alter table Hg_Union_Contract Alter Column Contract_Id int
GO
Alter table Hg_Union_Contract Alter Column Is_Deleted bit
GO
Alter table Hg_Union_Contract Alter Column Union_Contract_Id int NOT NULL
GO
Alter table Hg_Union_Contract Alter Column Union_Local_Id int
GO
Alter table Hg_Union_Contract Alter Column Update_Count int
GO
Alter table Hg_Union_Contract Alter Column Updated_By int
GO
Alter table Hg_Union_Contract Alter Column Updated_On datetime
GO
Alter table Hg_Union_Contract_Benefit_Group Alter Column Benefit_Group_Id tinyint
GO
Alter table Hg_Union_Contract_Benefit_Group Alter Column Created_On datetime
GO
Alter table Hg_Union_Contract_Benefit_Group Alter Column Effective_Date date
GO
Alter table Hg_Union_Contract_Benefit_Group Alter Column Is_Deleted bit
GO
Alter table Hg_Union_Contract_Benefit_Group Alter Column Production_Code varchar(20)
GO
Alter table Hg_Union_Contract_Benefit_Group Alter Column Rate_Group varchar(20)
GO
Alter table Hg_Union_Contract_Benefit_Group Alter Column Union_Code varchar(20)
GO
Alter table Hg_Union_Contract_Benefit_Group Alter Column Union_Contract_Benefit_Group_Id int NOT NULL
GO
Alter table Hg_Union_Contract_Benefit_Group Alter Column Union_Contract_Id int
GO
Alter table Hg_Union_Contract_Benefit_Group Alter Column Update_Count int
GO
Alter table Hg_Union_Contract_Benefit_Group Alter Column Updated_By int
GO
Alter table Hg_Union_Contract_Benefit_Group Alter Column Updated_On datetime
GO
Alter table Hg_Union_Contract_Deduction Alter Column Calc_By varchar(5)
GO
Alter table Hg_Union_Contract_Deduction Alter Column Calc_On varchar(5)
GO
Alter table Hg_Union_Contract_Deduction Alter Column Calc_Rate decimal(16,6)
GO
Alter table Hg_Union_Contract_Deduction Alter Column Cap_Check_Amt decimal(16,2)
GO
Alter table Hg_Union_Contract_Deduction Alter Column Cap_Lifetime_Amt decimal(16,2)
GO
Alter table Hg_Union_Contract_Deduction Alter Column Cap_Month_Amt decimal(16,2)
GO
Alter table Hg_Union_Contract_Deduction Alter Column Cap_Work_Period_Amt decimal(16,2)
GO
Alter table Hg_Union_Contract_Deduction Alter Column Cap_Ytd_Amt decimal(16,2)
GO
Alter table Hg_Union_Contract_Deduction Alter Column Cap_Ytd_Catchup_Amt decimal(16,2)
GO
Alter table Hg_Union_Contract_Deduction Alter Column Created_On datetime
GO
Alter table Hg_Union_Contract_Deduction Alter Column Deduction_Type_Id int
GO
Alter table Hg_Union_Contract_Deduction Alter Column Effective_Date datetime
GO
Alter table Hg_Union_Contract_Deduction Alter Column Emp_Match_Amt decimal(16,2)
GO
Alter table Hg_Union_Contract_Deduction Alter Column Emp_Match_Pct decimal(16,4)
GO
Alter table Hg_Union_Contract_Deduction Alter Column Inactive_Reason varchar(30)
GO
Alter table Hg_Union_Contract_Deduction Alter Column Is_Active bit
GO
Alter table Hg_Union_Contract_Deduction Alter Column Is_Billable_Deduction bit
GO
Alter table Hg_Union_Contract_Deduction Alter Column Is_Deleted bit
GO
Alter table Hg_Union_Contract_Deduction Alter Column Is_Exclude_Hol bit
GO
Alter table Hg_Union_Contract_Deduction Alter Column Is_Exclude_Vac bit
GO
Alter table Hg_Union_Contract_Deduction Alter Column Is_Reduce_Pensionable_Wages bit
GO
Alter table Hg_Union_Contract_Deduction Alter Column Is_Zero_Net bit
GO
Alter table Hg_Union_Contract_Deduction Alter Column Net_Check_Min decimal(16,2)
GO
Alter table Hg_Union_Contract_Deduction Alter Column Pay_Cycle varchar(2)
GO
Alter table Hg_Union_Contract_Deduction Alter Column Pr_Vendor_Id int
GO
Alter table Hg_Union_Contract_Deduction Alter Column Priority smallint
GO
Alter table Hg_Union_Contract_Deduction Alter Column Union_Contract_Deduction_Id int NOT NULL
GO
Alter table Hg_Union_Contract_Deduction Alter Column Union_Contract_Id int
GO
Alter table Hg_Union_Contract_Deduction Alter Column Update_Count int
GO
Alter table Hg_Union_Contract_Deduction Alter Column Updated_By int
GO
Alter table Hg_Union_Contract_Deduction Alter Column Updated_On datetime
GO
Alter table Mpiphp_Qualifying_Period Alter Column Created_On datetime
GO
Alter table Mpiphp_Qualifying_Period Alter Column Is_Deleted bit
GO
Alter table Mpiphp_Qualifying_Period Alter Column Qualifying_Period_End_Date datetime
GO
Alter table Mpiphp_Qualifying_Period Alter Column Qualifying_Period_Id smallint NOT NULL
GO
Alter table Mpiphp_Qualifying_Period Alter Column Qualifying_Period_Start_Date datetime
GO
Alter table Mpiphp_Qualifying_Period Alter Column Update_Count int
GO
Alter table Mpiphp_Qualifying_Period Alter Column Updated_By int
GO
Alter table Mpiphp_Qualifying_Period Alter Column Updated_On datetime
GO
Alter table Pa_Batch Alter Column Am_Transaction_Num varchar(5)
GO
Alter table Pa_Batch Alter Column Batch_Description varchar(255)
GO
Alter table Pa_Batch Alter Column Batch_Id bigint NOT NULL
GO
Alter table Pa_Batch Alter Column Batch_Status varchar(15)
GO
Alter table Pa_Batch Alter Column Batch_Type varchar(15)
GO
Alter table Pa_Batch Alter Column Check_Memo varchar(45)
GO
Alter table Pa_Batch Alter Column Check_Pay_Period_Override varchar(25)
GO
Alter table Pa_Batch Alter Column Client_Prod_Job_Num_Id int
GO
Alter table Pa_Batch Alter Column Created_On datetime
GO
Alter table Pa_Batch Alter Column Default_Work_Zone varchar(20)
GO
Alter table Pa_Batch Alter Column Due_Date date
GO
Alter table Pa_Batch Alter Column French_Hours_Day_1 date
GO
Alter table Pa_Batch Alter Column French_Hours_Day_2 date
GO
Alter table Pa_Batch Alter Column French_Hours_Day_3 date
GO
Alter table Pa_Batch Alter Column French_Hours_Day_4 date
GO
Alter table Pa_Batch Alter Column French_Hours_Day_5 date
GO
Alter table Pa_Batch Alter Column French_Hours_Day_6 date
GO
Alter table Pa_Batch Alter Column French_Hours_Day_7 date
GO
Alter table Pa_Batch Alter Column Invoice_Id bigint
GO
Alter table Pa_Batch Alter Column Invoice_Office_Id tinyint
GO
Alter table Pa_Batch Alter Column Is_Allow_Premium_Ot bit
GO
Alter table Pa_Batch Alter Column Is_Allow_Walking_Meals bit
GO
Alter table Pa_Batch Alter Column Is_Cfwt_Exempt bit
GO
Alter table Pa_Batch Alter Column Is_Default_On_Prod bit
GO
Alter table Pa_Batch Alter Column Is_Deleted bit
GO
Alter table Pa_Batch Alter Column Is_Etc_Batch bit
GO
Alter table Pa_Batch Alter Column Is_Ignore_Premium_Ot bit
GO
Alter table Pa_Batch Alter Column Is_Ignore_Producers_Week bit
GO
Alter table Pa_Batch Alter Column Is_Internal_Use bit
GO
Alter table Pa_Batch Alter Column Is_Reviewed bit
GO
Alter table Pa_Batch Alter Column Is_Rxd_From_Client bit
GO
Alter table Pa_Batch Alter Column Is_Suppress_Reg_Pay bit
GO
Alter table Pa_Batch Alter Column Is_Travel_At_Ot_Prem_Rate bit
GO
Alter table Pa_Batch Alter Column Is_Use_French_Hours bit
GO
Alter table Pa_Batch Alter Column Is_Waive_Mp bit
GO
Alter table Pa_Batch Alter Column Location_Id smallint
GO
Alter table Pa_Batch Alter Column Office_Id tinyint
GO
Alter table Pa_Batch Alter Column Pay_Date date
GO
Alter table Pa_Batch Alter Column Pre_Consol_Status varchar(15)
GO
Alter table Pa_Batch Alter Column Process_Status varchar(15)
GO
Alter table Pa_Batch Alter Column Project_Id int
GO
Alter table Pa_Batch Alter Column Project_Location_Id int
GO
Alter table Pa_Batch Alter Column Project_Special_Rule_Id smallint
GO
Alter table Pa_Batch Alter Column Signatory_Account varchar(10)
GO
Alter table Pa_Batch Alter Column Signatory_Number varchar(10)
GO
Alter table Pa_Batch Alter Column Update_Count int
GO
Alter table Pa_Batch Alter Column Updated_By int
GO
Alter table Pa_Batch Alter Column Updated_On datetime
GO
Alter table Pa_Batch Alter Column Work_Start_Date date
GO
Alter table Pa_Batch_Am_Tran Alter Column Batch_Am_Tran_Id int NOT NULL
GO
Alter table Pa_Batch_Am_Tran Alter Column Batch_Id bigint
GO
Alter table Pa_Batch_Am_Tran Alter Column Job_Number varchar(10)
GO
Alter table Pa_Batch_Am_Tran Alter Column State varchar(10)
GO
Alter table Pa_Batch_Am_Tran Alter Column Transno varchar(10)
GO
Alter table Pa_Batch_Billing Alter Column Amount decimal(18,2)
GO
Alter table Pa_Batch_Billing Alter Column Batch_Billing_Id int NOT NULL
GO
Alter table Pa_Batch_Billing Alter Column Batch_Id bigint
GO
Alter table Pa_Batch_Billing Alter Column Calc_By varchar(5)
GO
Alter table Pa_Batch_Billing Alter Column Created_On datetime
GO
Alter table Pa_Batch_Billing Alter Column Description varchar(255)
GO
Alter table Pa_Batch_Billing Alter Column Fee_Type_Id int
GO
Alter table Pa_Batch_Billing Alter Column Is_Deleted bit
GO
Alter table Pa_Batch_Billing Alter Column Tk1_Val varchar(20)
GO
Alter table Pa_Batch_Billing Alter Column Tk10_Val varchar(20)
GO
Alter table Pa_Batch_Billing Alter Column Tk2_Val varchar(20)
GO
Alter table Pa_Batch_Billing Alter Column Tk3_Val varchar(20)
GO
Alter table Pa_Batch_Billing Alter Column Tk4_Val varchar(20)
GO
Alter table Pa_Batch_Billing Alter Column Tk5_Val varchar(20)
GO
Alter table Pa_Batch_Billing Alter Column Tk6_Val varchar(20)
GO
Alter table Pa_Batch_Billing Alter Column Tk7_Val varchar(20)
GO
Alter table Pa_Batch_Billing Alter Column Tk8_Val varchar(20)
GO
Alter table Pa_Batch_Billing Alter Column Tk9_Val varchar(20)
GO
Alter table Pa_Batch_Billing Alter Column Update_Count int
GO
Alter table Pa_Batch_Billing Alter Column Updated_By int
GO
Alter table Pa_Batch_Billing Alter Column Updated_On datetime
GO
Alter table Pa_Batch_Deduction Alter Column Batch_Deduction_Id smallint NOT NULL
GO
Alter table Pa_Batch_Deduction Alter Column Batch_Id bigint
GO
Alter table Pa_Batch_Deduction Alter Column Calc_By varchar(5)
GO
Alter table Pa_Batch_Deduction Alter Column Calc_Rate decimal(16,6)
GO
Alter table Pa_Batch_Deduction Alter Column Created_On datetime
GO
Alter table Pa_Batch_Deduction Alter Column Deduction_Date date
GO
Alter table Pa_Batch_Deduction Alter Column Deduction_Type_Id int
GO
Alter table Pa_Batch_Deduction Alter Column Is_Billable_Deduction bit
GO
Alter table Pa_Batch_Deduction Alter Column Is_Deleted bit
GO
Alter table Pa_Batch_Deduction Alter Column Note varchar(255)
GO
Alter table Pa_Batch_Deduction Alter Column Pr_Vendor_Id int
GO
Alter table Pa_Batch_Deduction Alter Column Tk1_Val varchar(20)
GO
Alter table Pa_Batch_Deduction Alter Column Tk10_Val varchar(20)
GO
Alter table Pa_Batch_Deduction Alter Column Tk2_Val varchar(20)
GO
Alter table Pa_Batch_Deduction Alter Column Tk3_Val varchar(20)
GO
Alter table Pa_Batch_Deduction Alter Column Tk4_Val varchar(20)
GO
Alter table Pa_Batch_Deduction Alter Column Tk5_Val varchar(20)
GO
Alter table Pa_Batch_Deduction Alter Column Tk6_Val varchar(20)
GO
Alter table Pa_Batch_Deduction Alter Column Tk7_Val varchar(20)
GO
Alter table Pa_Batch_Deduction Alter Column Tk8_Val varchar(20)
GO
Alter table Pa_Batch_Deduction Alter Column Tk9_Val varchar(20)
GO
Alter table Pa_Batch_Deduction Alter Column Update_Count int
GO
Alter table Pa_Batch_Deduction Alter Column Updated_By int
GO
Alter table Pa_Batch_Deduction Alter Column Updated_On datetime
GO
Alter table Pa_Batch_Defaults Alter Column Batch_Defaults_Id int NOT NULL
GO
Alter table Pa_Batch_Defaults Alter Column Batch_Id bigint
GO
Alter table Pa_Batch_Defaults Alter Column Crew_Call_Time decimal(5,2)
GO
Alter table Pa_Batch_Defaults Alter Column Is_Deleted bit
GO
Alter table Pa_Batch_Defaults Alter Column Is_Grace_Meal1 bit
GO
Alter table Pa_Batch_Defaults Alter Column Is_Grace_Meal2 bit
GO
Alter table Pa_Batch_Defaults Alter Column Is_Grace_Wrap bit
GO
Alter table Pa_Batch_Defaults Alter Column Is_Ndb_Flag bit
GO
Alter table Pa_Batch_Defaults Alter Column Is_Walking_Meal bit
GO
Alter table Pa_Batch_Defaults Alter Column Shoot_Date date
GO
Alter table Pa_Batch_Defaults Alter Column Time_In decimal(5,2)
GO
Alter table Pa_Batch_Defaults Alter Column Time_M1_In decimal(5,2)
GO
Alter table Pa_Batch_Defaults Alter Column Time_M1_Out decimal(5,2)
GO
Alter table Pa_Batch_Defaults Alter Column Time_Out decimal(5,2)
GO
Alter table Pa_Batch_Defaults Alter Column Tk1_Val varchar(20)
GO
Alter table Pa_Batch_Defaults Alter Column Tk10_Val varchar(20)
GO
Alter table Pa_Batch_Defaults Alter Column Tk2_Val varchar(20)
GO
Alter table Pa_Batch_Defaults Alter Column Tk3_Val varchar(20)
GO
Alter table Pa_Batch_Defaults Alter Column Tk4_Val varchar(20)
GO
Alter table Pa_Batch_Defaults Alter Column Tk5_Val varchar(20)
GO
Alter table Pa_Batch_Defaults Alter Column Tk6_Val varchar(20)
GO
Alter table Pa_Batch_Defaults Alter Column Tk7_Val varchar(20)
GO
Alter table Pa_Batch_Defaults Alter Column Tk8_Val varchar(20)
GO
Alter table Pa_Batch_Defaults Alter Column Tk9_Val varchar(20)
GO
Alter table Pa_Batch_Defaults Alter Column Update_Count int
GO
Alter table Pa_Batch_Defaults Alter Column Updated_By int
GO
Alter table Pa_Batch_Defaults Alter Column Updated_On datetime
GO
Alter table Pa_Batch_Defaults Alter Column Work_Zone varchar(20)
GO
Alter table Pa_Batch_Expense_Costcode_Mapping Alter Column Batch_Expense_Costcode_Mapping_Id smallint NOT NULL
GO
Alter table Pa_Batch_Expense_Costcode_Mapping Alter Column Batch_Id bigint
GO
Alter table Pa_Batch_Expense_Costcode_Mapping Alter Column Budget_Type_Id tinyint
GO
Alter table Pa_Batch_Expense_Costcode_Mapping Alter Column Contract_Id int
GO
Alter table Pa_Batch_Expense_Costcode_Mapping Alter Column Contract_Type_Id smallint
GO
Alter table Pa_Batch_Expense_Costcode_Mapping Alter Column Expense_Definition_Id smallint
GO
Alter table Pa_Batch_Expense_Costcode_Mapping Alter Column Hire_Location_Id smallint
GO
Alter table Pa_Batch_Expense_Costcode_Mapping Alter Column Is_Deleted bit
GO
Alter table Pa_Batch_Expense_Costcode_Mapping Alter Column Is_Prod varchar(5)
GO
Alter table Pa_Batch_Expense_Costcode_Mapping Alter Column Schedule_Id int
GO
Alter table Pa_Batch_Expense_Costcode_Mapping Alter Column Schedule_Occupation_Id int
GO
Alter table Pa_Batch_Expense_Costcode_Mapping Alter Column Tk1_Val varchar(20)
GO
Alter table Pa_Batch_Expense_Costcode_Mapping Alter Column Tk10_Val varchar(20)
GO
Alter table Pa_Batch_Expense_Costcode_Mapping Alter Column Tk2_Val varchar(20)
GO
Alter table Pa_Batch_Expense_Costcode_Mapping Alter Column Tk3_Val varchar(20)
GO
Alter table Pa_Batch_Expense_Costcode_Mapping Alter Column Tk4_Val varchar(20)
GO
Alter table Pa_Batch_Expense_Costcode_Mapping Alter Column Tk5_Val varchar(20)
GO
Alter table Pa_Batch_Expense_Costcode_Mapping Alter Column Tk6_Val varchar(20)
GO
Alter table Pa_Batch_Expense_Costcode_Mapping Alter Column Tk7_Val varchar(20)
GO
Alter table Pa_Batch_Expense_Costcode_Mapping Alter Column Tk8_Val varchar(20)
GO
Alter table Pa_Batch_Expense_Costcode_Mapping Alter Column Tk9_Val varchar(20)
GO
Alter table Pa_Batch_Expense_Costcode_Mapping Alter Column Union_Contract_Id int
GO
Alter table Pa_Batch_Expense_Costcode_Mapping Alter Column Update_Count int
GO
Alter table Pa_Batch_Expense_Costcode_Mapping Alter Column Updated_By int
GO
Alter table Pa_Batch_Expense_Costcode_Mapping Alter Column Updated_On datetime
GO
Alter table Pa_Batch_Expense_Costcode_Mapping Alter Column Work_Zone varchar(20)
GO
Alter table Pa_Batch_Fee Alter Column Amount decimal(18,2)
GO
Alter table Pa_Batch_Fee Alter Column Batch_Fee_Id int NOT NULL
GO
Alter table Pa_Batch_Fee Alter Column Batch_Id bigint
GO
Alter table Pa_Batch_Fee Alter Column Cap_Person_Day_Invoice_Amt decimal(16,2)
GO
Alter table Pa_Batch_Fee Alter Column Cap_Person_Invoice_Amt decimal(16,2)
GO
Alter table Pa_Batch_Fee Alter Column Cap_Person_Period_Invoice_Amt decimal(16,2)
GO
Alter table Pa_Batch_Fee Alter Column Cap_Total_Invoice_Amt decimal(16,2)
GO
Alter table Pa_Batch_Fee Alter Column Created_On datetime
GO
Alter table Pa_Batch_Fee Alter Column Fee_Type_Id int
GO
Alter table Pa_Batch_Fee Alter Column Is_Default bit
GO
Alter table Pa_Batch_Fee Alter Column Is_Deleted bit
GO
Alter table Pa_Batch_Fee Alter Column Is_Flat_Fee_For_Batch bit
GO
Alter table Pa_Batch_Fee Alter Column Min_Invoice_Amt decimal(16,2)
GO
Alter table Pa_Batch_Fee Alter Column Min_Person_Day_Invoice_Amt decimal(16,2)
GO
Alter table Pa_Batch_Fee Alter Column Min_Person_Invoice_Amt decimal(16,2)
GO
Alter table Pa_Batch_Fee Alter Column Min_Person_Period_Invoice_Amt decimal(16,2)
GO
Alter table Pa_Batch_Fee Alter Column Rate decimal(16,6)
GO
Alter table Pa_Batch_Fee Alter Column Tk1_Val varchar(20)
GO
Alter table Pa_Batch_Fee Alter Column Tk10_Val varchar(20)
GO
Alter table Pa_Batch_Fee Alter Column Tk2_Val varchar(20)
GO
Alter table Pa_Batch_Fee Alter Column Tk3_Val varchar(20)
GO
Alter table Pa_Batch_Fee Alter Column Tk4_Val varchar(20)
GO
Alter table Pa_Batch_Fee Alter Column Tk5_Val varchar(20)
GO
Alter table Pa_Batch_Fee Alter Column Tk6_Val varchar(20)
GO
Alter table Pa_Batch_Fee Alter Column Tk7_Val varchar(20)
GO
Alter table Pa_Batch_Fee Alter Column Tk8_Val varchar(20)
GO
Alter table Pa_Batch_Fee Alter Column Tk9_Val varchar(20)
GO
Alter table Pa_Batch_Fee Alter Column Update_Count int
GO
Alter table Pa_Batch_Fee Alter Column Updated_By int
GO
Alter table Pa_Batch_Fee Alter Column Updated_On datetime
GO
Alter table Pa_Batch_Gross_Costcode_Mapping Alter Column Batch_Gross_Costcode_Mapping_Id int NOT NULL
GO
Alter table Pa_Batch_Gross_Costcode_Mapping Alter Column Batch_Id bigint
GO
Alter table Pa_Batch_Gross_Costcode_Mapping Alter Column Contract_Id int
GO
Alter table Pa_Batch_Gross_Costcode_Mapping Alter Column Day_Number varchar(10)
GO
Alter table Pa_Batch_Gross_Costcode_Mapping Alter Column Day_Of_Week varchar(10)
GO
Alter table Pa_Batch_Gross_Costcode_Mapping Alter Column G_Mult int
GO
Alter table Pa_Batch_Gross_Costcode_Mapping Alter Column Htg_Pay_Code varchar(15)
GO
Alter table Pa_Batch_Gross_Costcode_Mapping Alter Column Is_Deleted bit
GO
Alter table Pa_Batch_Gross_Costcode_Mapping Alter Column Not_Null_Count int
GO
Alter table Pa_Batch_Gross_Costcode_Mapping Alter Column Schedule_Id int
GO
Alter table Pa_Batch_Gross_Costcode_Mapping Alter Column Schedule_Occupation_Id int
GO
Alter table Pa_Batch_Gross_Costcode_Mapping Alter Column Tk1_Val varchar(20)
GO
Alter table Pa_Batch_Gross_Costcode_Mapping Alter Column Tk10_Val varchar(20)
GO
Alter table Pa_Batch_Gross_Costcode_Mapping Alter Column Tk2_Val varchar(20)
GO
Alter table Pa_Batch_Gross_Costcode_Mapping Alter Column Tk3_Val varchar(20)
GO
Alter table Pa_Batch_Gross_Costcode_Mapping Alter Column Tk4_Val varchar(20)
GO
Alter table Pa_Batch_Gross_Costcode_Mapping Alter Column Tk5_Val varchar(20)
GO
Alter table Pa_Batch_Gross_Costcode_Mapping Alter Column Tk6_Val varchar(20)
GO
Alter table Pa_Batch_Gross_Costcode_Mapping Alter Column Tk7_Val varchar(20)
GO
Alter table Pa_Batch_Gross_Costcode_Mapping Alter Column Tk8_Val varchar(20)
GO
Alter table Pa_Batch_Gross_Costcode_Mapping Alter Column Tk9_Val varchar(20)
GO
Alter table Pa_Batch_Gross_Costcode_Mapping Alter Column Union_Contract_Id int
GO
Alter table Pa_Batch_Gross_Costcode_Mapping Alter Column Update_Count int
GO
Alter table Pa_Batch_Gross_Costcode_Mapping Alter Column Updated_By int
GO
Alter table Pa_Batch_Gross_Costcode_Mapping Alter Column Updated_On datetime
GO
Alter table Pa_Batch_Other_Pay_Costcode_Mapping Alter Column Batch_Id bigint
GO
Alter table Pa_Batch_Other_Pay_Costcode_Mapping Alter Column Batch_Other_Pay_Costcode_Mapping_Id smallint NOT NULL
GO
Alter table Pa_Batch_Other_Pay_Costcode_Mapping Alter Column Budget_Type_Id tinyint
GO
Alter table Pa_Batch_Other_Pay_Costcode_Mapping Alter Column Contract_Id int
GO
Alter table Pa_Batch_Other_Pay_Costcode_Mapping Alter Column Contract_Type_Id smallint
GO
Alter table Pa_Batch_Other_Pay_Costcode_Mapping Alter Column Effective_Date date
GO
Alter table Pa_Batch_Other_Pay_Costcode_Mapping Alter Column Hire_Location_Id smallint
GO
Alter table Pa_Batch_Other_Pay_Costcode_Mapping Alter Column Is_Deleted bit
GO
Alter table Pa_Batch_Other_Pay_Costcode_Mapping Alter Column Is_Prod varchar(5)
GO
Alter table Pa_Batch_Other_Pay_Costcode_Mapping Alter Column Other_Pay_Definition_Id smallint
GO
Alter table Pa_Batch_Other_Pay_Costcode_Mapping Alter Column Schedule_Id int
GO
Alter table Pa_Batch_Other_Pay_Costcode_Mapping Alter Column Schedule_Occupation_Id int
GO
Alter table Pa_Batch_Other_Pay_Costcode_Mapping Alter Column Tk1_Val varchar(20)
GO
Alter table Pa_Batch_Other_Pay_Costcode_Mapping Alter Column Tk10_Val varchar(20)
GO
Alter table Pa_Batch_Other_Pay_Costcode_Mapping Alter Column Tk2_Val varchar(20)
GO
Alter table Pa_Batch_Other_Pay_Costcode_Mapping Alter Column Tk3_Val varchar(20)
GO
Alter table Pa_Batch_Other_Pay_Costcode_Mapping Alter Column Tk4_Val varchar(20)
GO
Alter table Pa_Batch_Other_Pay_Costcode_Mapping Alter Column Tk5_Val varchar(20)
GO
Alter table Pa_Batch_Other_Pay_Costcode_Mapping Alter Column Tk6_Val varchar(20)
GO
Alter table Pa_Batch_Other_Pay_Costcode_Mapping Alter Column Tk7_Val varchar(20)
GO
Alter table Pa_Batch_Other_Pay_Costcode_Mapping Alter Column Tk8_Val varchar(20)
GO
Alter table Pa_Batch_Other_Pay_Costcode_Mapping Alter Column Tk9_Val varchar(20)
GO
Alter table Pa_Batch_Other_Pay_Costcode_Mapping Alter Column Union_Contract_Id int
GO
Alter table Pa_Batch_Other_Pay_Costcode_Mapping Alter Column Update_Count int
GO
Alter table Pa_Batch_Other_Pay_Costcode_Mapping Alter Column Updated_By int
GO
Alter table Pa_Batch_Other_Pay_Costcode_Mapping Alter Column Updated_On datetime
GO
Alter table Pa_Batch_Other_Pay_Costcode_Mapping Alter Column Work_Zone varchar(20)
GO
Alter table Pr_Deduction_Class Alter Column Created_On datetime
GO
Alter table Pr_Deduction_Class Alter Column Deduction_Class_Id tinyint NOT NULL
GO
Alter table Pr_Deduction_Class Alter Column Description varchar(40)
GO
Alter table Pr_Deduction_Class Alter Column Is_Deleted bit
GO
Alter table Pr_Deduction_Class Alter Column Symmetry_Tax_Id int
GO
Alter table Pr_Deduction_Class Alter Column Update_Count int
GO
Alter table Pr_Deduction_Class Alter Column Updated_By int
GO
Alter table Pr_Deduction_Class Alter Column Updated_On datetime
GO
Alter table Pr_Deduction_Limit Alter Column Created_On datetime
GO
Alter table Pr_Deduction_Limit Alter Column Deduction_Limit_Id tinyint NOT NULL
GO
Alter table Pr_Deduction_Limit Alter Column Is_Deleted bit
GO
Alter table Pr_Deduction_Limit Alter Column Min_Age_For_Top_Up int
GO
Alter table Pr_Deduction_Limit Alter Column Symmetry_Tax_Id int
GO
Alter table Pr_Deduction_Limit Alter Column Top_Up_Limit decimal(16,2)
GO
Alter table Pr_Deduction_Limit Alter Column Update_Count int
GO
Alter table Pr_Deduction_Limit Alter Column Updated_By int
GO
Alter table Pr_Deduction_Limit Alter Column Updated_On datetime
GO
Alter table Pr_Deduction_Limit Alter Column Year int
GO
Alter table Pr_Deduction_Limit Alter Column Ytd_Limit decimal(16,2)
GO
Alter table Pr_Deduction_Type Alter Column Calc_By varchar(5)
GO
Alter table Pr_Deduction_Type Alter Column Calc_On varchar(5)
GO
Alter table Pr_Deduction_Type Alter Column Calc_Rate decimal(16,6)
GO
Alter table Pr_Deduction_Type Alter Column Cap_Check_Amt decimal(16,2)
GO
Alter table Pr_Deduction_Type Alter Column Cap_Lifetime_Amt decimal(16,2)
GO
Alter table Pr_Deduction_Type Alter Column Cap_Month_Amt decimal(16,2)
GO
Alter table Pr_Deduction_Type Alter Column Cap_Work_Period_Amt decimal(16,2)
GO
Alter table Pr_Deduction_Type Alter Column Cap_Ytd_Amt decimal(16,2)
GO
Alter table Pr_Deduction_Type Alter Column Created_On datetime
GO
Alter table Pr_Deduction_Type Alter Column Deduction_Class_Id tinyint
GO
Alter table Pr_Deduction_Type Alter Column Deduction_Limit decimal(16,2)
GO
Alter table Pr_Deduction_Type Alter Column Deduction_Type varchar(20)
GO
Alter table Pr_Deduction_Type Alter Column Deduction_Type_Id int NOT NULL
GO
Alter table Pr_Deduction_Type Alter Column Description varchar(50)
GO
Alter table Pr_Deduction_Type Alter Column Gl_Acct varchar(30)
GO
Alter table Pr_Deduction_Type Alter Column Is_Allow_For_Batch bit
GO
Alter table Pr_Deduction_Type Alter Column Is_Allow_For_Tc bit
GO
Alter table Pr_Deduction_Type Alter Column Is_Billable_Deduction bit
GO
Alter table Pr_Deduction_Type Alter Column Is_Deleted bit
GO
Alter table Pr_Deduction_Type Alter Column Is_Dga_Ee_Pension bit
GO
Alter table Pr_Deduction_Type Alter Column Is_Restrict_To_Client bit
GO
Alter table Pr_Deduction_Type Alter Column Is_Union_Deduction bit
GO
Alter table Pr_Deduction_Type Alter Column Short_Description varchar(16)
GO
Alter table Pr_Deduction_Type Alter Column Update_Count int
GO
Alter table Pr_Deduction_Type Alter Column Updated_By int
GO
Alter table Pr_Deduction_Type Alter Column Updated_On datetime
GO
Alter table Pr_Deduction_Type Alter Column W2_Code varchar(2)
GO
Alter table Pr_Futa_Credit_Reduction Alter Column Created_On datetime
GO
Alter table Pr_Futa_Credit_Reduction Alter Column Effective_Date date
GO
Alter table Pr_Futa_Credit_Reduction Alter Column Futa_Credit_Reduction_Id smallint NOT NULL
GO
Alter table Pr_Futa_Credit_Reduction Alter Column Is_Deleted bit
GO
Alter table Pr_Futa_Credit_Reduction Alter Column Rate decimal(16,6)
GO
Alter table Pr_Futa_Credit_Reduction Alter Column State varchar(2)
GO
Alter table Pr_Futa_Credit_Reduction Alter Column Update_Count int
GO
Alter table Pr_Futa_Credit_Reduction Alter Column Updated_By int
GO
Alter table Pr_Futa_Credit_Reduction Alter Column Updated_On datetime
GO
Alter table Pr_Futa_Credit_Reduction Alter Column Year int
GO
Alter table Pr_Futa_Credit_Reduction_Billing Alter Column Created_On datetime
GO
Alter table Pr_Futa_Credit_Reduction_Billing Alter Column Effective_Date date
GO
Alter table Pr_Futa_Credit_Reduction_Billing Alter Column Futa_Credit_Reduction_Billing_Id smallint NOT NULL
GO
Alter table Pr_Futa_Credit_Reduction_Billing Alter Column Is_Deleted bit
GO
Alter table Pr_Futa_Credit_Reduction_Billing Alter Column Rate decimal(16,6)
GO
Alter table Pr_Futa_Credit_Reduction_Billing Alter Column State varchar(2)
GO
Alter table Pr_Futa_Credit_Reduction_Billing Alter Column Update_Count int
GO
Alter table Pr_Futa_Credit_Reduction_Billing Alter Column Updated_By int
GO
Alter table Pr_Futa_Credit_Reduction_Billing Alter Column Updated_On datetime
GO
Alter table Pr_Futa_Credit_Reduction_Billing Alter Column Year int
GO
Alter table Pr_Garnishment_Type Alter Column Garnishment_Type varchar(30)
GO
Alter table Pr_Garnishment_Type Alter Column Garnishment_Type_Description varchar(255)
GO
Alter table Pr_Garnishment_Type Alter Column Garnishment_Type_Id tinyint
GO
Alter table Pr_Garnishment_Type Alter Column Gl_Acct varchar(30)
GO
Alter table Pr_Garnishment_Type Alter Column Is_Deleted bit
GO
Alter table Pr_Garnishment_Type Alter Column Update_Count int
GO
Alter table Pr_Garnishment_Type Alter Column Updated_By int
GO
Alter table Pr_Garnishment_Type Alter Column Updated_On datetime
GO
Alter table Pr_Garnishment_Type Alter Column Value_Number decimal(12,6)
GO
Alter table Pr_Gl_Acct Alter Column Description varchar(80)
GO
Alter table Pr_Gl_Acct Alter Column Eor_Id tinyint
GO
Alter table Pr_Gl_Acct Alter Column Gl_Acct varchar(30)
GO
Alter table Pr_Gl_Acct Alter Column Glacct_Id int NOT NULL
GO
Alter table Pr_Gl_Acct Alter Column Is_Deleted bit
GO
Alter table Pr_Gl_Acct Alter Column Overhead_Type_Id smallint
GO
Alter table Pr_Gl_Acct Alter Column Update_Count int
GO
Alter table Pr_Gl_Acct Alter Column Updated_By int
GO
Alter table Pr_Gl_Acct Alter Column Updated_On datetime
GO
Alter table Pr_Invoice Alter Column Created_On datetime
GO
Alter table Pr_Invoice Alter Column Invoice_Group_Id bigint
GO
Alter table Pr_Invoice Alter Column Invoice_Id bigint NOT NULL
GO
Alter table Pr_Invoice Alter Column Invoice_Num Bigint
GO
Alter table Pr_Invoice Alter Column Is_Deleted bit
GO
Alter table Pr_Invoice Alter Column Update_Count int
GO
Alter table Pr_Invoice Alter Column Updated_By int
GO
Alter table Pr_Invoice Alter Column Updated_On datetime
GO
Alter table Pr_Invoice_Group Alter Column Bank_Dd_Id TINYINT
GO
Alter table Pr_Invoice_Group Alter Column Bank_Id tinyint
GO
Alter table Pr_Invoice_Group Alter Column Client_Id int
GO
Alter table Pr_Invoice_Group Alter Column Created_On datetime
GO
Alter table Pr_Invoice_Group Alter Column Due_Date date
GO
Alter table Pr_Invoice_Group Alter Column Eor_Id tinyint
GO
Alter table Pr_Invoice_Group Alter Column Finalized_Date datetime
GO
Alter table Pr_Invoice_Group Alter Column Invoice_Group_Id bigint NOT NULL
GO
Alter table Pr_Invoice_Group Alter Column Invoice_Office_Id tinyint
GO
Alter table Pr_Invoice_Group Alter Column Is_Adjusted_Pre_Close_W2 bit
GO
Alter table Pr_Invoice_Group Alter Column Is_Check_Numbers_Assigned bit
GO
Alter table Pr_Invoice_Group Alter Column Is_Check_Reissue bit
GO
Alter table Pr_Invoice_Group Alter Column Is_Checks_Printed bit
GO
Alter table Pr_Invoice_Group Alter Column Is_Dd_Created bit
GO
Alter table Pr_Invoice_Group Alter Column Is_Deleted bit
GO
Alter table Pr_Invoice_Group Alter Column Is_Error bit
GO
Alter table Pr_Invoice_Group Alter Column Is_Executive_Pay bit
GO
Alter table Pr_Invoice_Group Alter Column Is_Finalized bit
GO
Alter table Pr_Invoice_Group Alter Column Is_Gtn_Ran bit
GO
Alter table Pr_Invoice_Group Alter Column Is_On_Hold bit
GO
Alter table Pr_Invoice_Group Alter Column Is_Prior_Year_W2 bit
GO
Alter table Pr_Invoice_Group Alter Column Is_Sent_To_Accounting bit
GO
Alter table Pr_Invoice_Group Alter Column Office_Id tinyint
GO
Alter table Pr_Invoice_Group Alter Column Pay_Date date
GO
Alter table Pr_Invoice_Group Alter Column Pay_Period_A int
GO
Alter table Pr_Invoice_Group Alter Column Pay_Period_Bw int
GO
Alter table Pr_Invoice_Group Alter Column Pay_Period_D int
GO
Alter table Pr_Invoice_Group Alter Column Pay_Period_M int
GO
Alter table Pr_Invoice_Group Alter Column Pay_Period_Q int
GO
Alter table Pr_Invoice_Group Alter Column Pay_Period_Sa int
GO
Alter table Pr_Invoice_Group Alter Column Pay_Period_Sm int
GO
Alter table Pr_Invoice_Group Alter Column Pay_Period_W int
GO
Alter table Pr_Invoice_Group Alter Column Project_Id int
GO
Alter table Pr_Invoice_Group Alter Column Status varchar(15)
GO
Alter table Pr_Invoice_Group Alter Column Update_Count int
GO
Alter table Pr_Invoice_Group Alter Column Updated_By int
GO
Alter table Pr_Invoice_Group Alter Column Updated_On datetime
GO
Alter table Pr_Invoice_Group Alter Column Wc_Group_Id int
GO
Alter table Pr_Invoice_Messages Alter Column Created_By int
GO
Alter table Pr_Invoice_Messages Alter Column Created_On datetime
GO
Alter table Pr_Invoice_Messages Alter Column Invoice_Group_Id bigint
GO
Alter table Pr_Invoice_Messages Alter Column Invoice_Id bigint
GO
Alter table Pr_Invoice_Messages Alter Column Invoice_Messages_Id int NOT NULL
GO
Alter table Pr_Invoice_Messages Alter Column Invoice_Sheet_Id int
GO
Alter table Pr_Invoice_Messages Alter Column Is_Deleted bit
GO
Alter table Pr_Invoice_Messages Alter Column Message varchar(255)
GO
Alter table Pr_Invoice_Messages Alter Column Message_Type VARCHAR(10)
GO
Alter table Pr_Invoice_Sheet Alter Column Created_On datetime
GO
Alter table Pr_Invoice_Sheet Alter Column Eor_Employee_Id int
GO
Alter table Pr_Invoice_Sheet Alter Column Invoice_Id bigint
GO
Alter table Pr_Invoice_Sheet Alter Column Invoice_Sheet_Id int NOT NULL
GO
Alter table Pr_Invoice_Sheet Alter Column Is_Deleted bit
GO
Alter table Pr_Invoice_Sheet Alter Column Is_Error bit
GO
Alter table Pr_Invoice_Sheet Alter Column Pay_Date date
GO
Alter table Pr_Invoice_Sheet Alter Column Pay_Year int
GO
Alter table Pr_Invoice_Sheet Alter Column Pay_Year_Month int
GO
Alter table Pr_Invoice_Sheet Alter Column Project_Employee_Id int
GO
Alter table Pr_Invoice_Sheet Alter Column Update_Count int
GO
Alter table Pr_Invoice_Sheet Alter Column Updated_By int
GO
Alter table Pr_Invoice_Sheet Alter Column Updated_On datetime
GO
Alter table Pr_Pay_Type Alter Column Created_On datetime
GO
Alter table Pr_Pay_Type Alter Column Description varchar(40)
GO
Alter table Pr_Pay_Type Alter Column Exp_Mask varchar(30)
GO
Alter table Pr_Pay_Type Alter Column Exp_Mask_Corp varchar(30)
GO
Alter table Pr_Pay_Type Alter Column Is_Artist bit
GO
Alter table Pr_Pay_Type Alter Column Is_Commissionable bit
GO
Alter table Pr_Pay_Type Alter Column Is_Compable bit
GO
Alter table Pr_Pay_Type Alter Column Is_Deleted bit
GO
Alter table Pr_Pay_Type Alter Column Is_Expense bit
GO
Alter table Pr_Pay_Type Alter Column Is_Feesable bit
GO
Alter table Pr_Pay_Type Alter Column Is_Fringeable bit
GO
Alter table Pr_Pay_Type Alter Column Is_Holiday bit
GO
Alter table Pr_Pay_Type Alter Column Is_Misc bit
GO
Alter table Pr_Pay_Type Alter Column Is_Multiple bit
GO
Alter table Pr_Pay_Type Alter Column Is_Other_Pay bit
GO
Alter table Pr_Pay_Type Alter Column Is_Overtime_Pay bit
GO
Alter table Pr_Pay_Type Alter Column Is_Regular_Pay bit
GO
Alter table Pr_Pay_Type Alter Column Is_Show_Hours bit
GO
Alter table Pr_Pay_Type Alter Column Is_Show_Location bit
GO
Alter table Pr_Pay_Type Alter Column Is_Sicktime_Accrual bit
GO
Alter table Pr_Pay_Type Alter Column Is_Supplemental_Pay bit
GO
Alter table Pr_Pay_Type Alter Column Is_Taxable bit
GO
Alter table Pr_Pay_Type Alter Column Is_Usage bit
GO
Alter table Pr_Pay_Type Alter Column Is_Vacation bit
GO
Alter table Pr_Pay_Type Alter Column Pay_Type varchar(20)
GO
Alter table Pr_Pay_Type Alter Column Pay_Type_Id int NOT NULL
GO
Alter table Pr_Pay_Type Alter Column Rev_Mask varchar(30)
GO
Alter table Pr_Pay_Type Alter Column Rev_Mask_Corp varchar(30)
GO
Alter table Pr_Pay_Type Alter Column Scale decimal(16,6)
GO
Alter table Pr_Pay_Type Alter Column Sort_Order smallint
GO
Alter table Pr_Pay_Type Alter Column Status varchar(1)
GO
Alter table Pr_Pay_Type Alter Column Update_Count int
GO
Alter table Pr_Pay_Type Alter Column Updated_By int
GO
Alter table Pr_Pay_Type Alter Column Updated_On datetime
GO
Alter table Pr_Pay_Type_Fee_Class Alter Column Created_On datetime
GO
Alter table Pr_Pay_Type_Fee_Class Alter Column Fee_Class varchar(10)
GO
Alter table Pr_Pay_Type_Fee_Class Alter Column Fee_Class_Id tinyint
GO
Alter table Pr_Pay_Type_Fee_Class Alter Column Is_Active bit
GO
Alter table Pr_Pay_Type_Fee_Class Alter Column Is_Deleted bit
GO
Alter table Pr_Pay_Type_Fee_Class Alter Column Pay_Type_Fee_Class_Id int NOT NULL
GO
Alter table Pr_Pay_Type_Fee_Class Alter Column Pay_Type_Id int
GO
Alter table Pr_Pay_Type_Fee_Class Alter Column Update_Count int
GO
Alter table Pr_Pay_Type_Fee_Class Alter Column Updated_By int
GO
Alter table Pr_Pay_Type_Fee_Class Alter Column Updated_On datetime
GO
Alter table Pr_Tax_Non_Symmetry Alter Column Calc_By varchar(5)
GO
Alter table Pr_Tax_Non_Symmetry Alter Column Calc_On varchar(5)
GO
Alter table Pr_Tax_Non_Symmetry Alter Column Country varchar(2)
GO
Alter table Pr_Tax_Non_Symmetry Alter Column Effective_Date date
GO
Alter table Pr_Tax_Non_Symmetry Alter Column Employee_Type_Id smallint
GO
Alter table Pr_Tax_Non_Symmetry Alter Column Exclude_Wcomp_Type_Code varchar(15)
GO
Alter table Pr_Tax_Non_Symmetry Alter Column Is_Active bit
GO
Alter table Pr_Tax_Non_Symmetry Alter Column Is_All_Employee_Types_Except_Corps bit
GO
Alter table Pr_Tax_Non_Symmetry Alter Column Is_Based_On_Location bit
GO
Alter table Pr_Tax_Non_Symmetry Alter Column Is_Billing_Tax bit
GO
Alter table Pr_Tax_Non_Symmetry Alter Column Is_Credit_Fwt bit
GO
Alter table Pr_Tax_Non_Symmetry Alter Column Is_Deleted bit
GO
Alter table Pr_Tax_Non_Symmetry Alter Column Is_Eor_Tax bit
GO
Alter table Pr_Tax_Non_Symmetry Alter Column Is_Exclude_Client bit
GO
Alter table Pr_Tax_Non_Symmetry Alter Column Is_Flat bit
GO
Alter table Pr_Tax_Non_Symmetry Alter Column Is_Replace_Other_Local_Tax bit
GO
Alter table Pr_Tax_Non_Symmetry Alter Column State varchar(2)
GO
Alter table Pr_Tax_Non_Symmetry Alter Column Tax_Non_Symmetry_Id smallint NOT NULL
GO
Alter table Pr_Tax_Non_Symmetry Alter Column Tax_Rate decimal(16,6)
GO
Alter table Pr_Tax_Non_Symmetry Alter Column Tax_Type_Id int
GO
Alter table Pr_Tax_Non_Symmetry Alter Column Tax_Type_To_Replace_Id int
GO
Alter table Pr_Tax_Non_Symmetry Alter Column Update_Count int
GO
Alter table Pr_Tax_Non_Symmetry Alter Column Updated_By int
GO
Alter table Pr_Tax_Non_Symmetry Alter Column Updated_On datetime
GO
Alter table Pr_Tax_Non_Symmetry Alter Column Wage_Base_A decimal(9,2)
GO
Alter table Pr_Tax_Non_Symmetry Alter Column Wage_Base_Bw decimal(9,2)
GO
Alter table Pr_Tax_Non_Symmetry Alter Column Wage_Base_D decimal(9,2)
GO
Alter table Pr_Tax_Non_Symmetry Alter Column Wage_Base_M decimal(9,2)
GO
Alter table Pr_Tax_Non_Symmetry Alter Column Wage_Base_Q decimal(9,2)
GO
Alter table Pr_Tax_Non_Symmetry Alter Column Wage_Base_Sa decimal(9,2)
GO
Alter table Pr_Tax_Non_Symmetry Alter Column Wage_Base_Sm decimal(9,2)
GO
Alter table Pr_Tax_Non_Symmetry Alter Column Wage_Base_W decimal(9,2)
GO
Alter table Pr_Tax_Non_Symmetry Alter Column Wage_Min_A decimal(9,2)
GO
Alter table Pr_Tax_Non_Symmetry Alter Column Wage_Min_Bw decimal(9,2)
GO
Alter table Pr_Tax_Non_Symmetry Alter Column Wage_Min_D decimal(9,2)
GO
Alter table Pr_Tax_Non_Symmetry Alter Column Wage_Min_M decimal(9,2)
GO
Alter table Pr_Tax_Non_Symmetry Alter Column Wage_Min_Q decimal(9,2)
GO
Alter table Pr_Tax_Non_Symmetry Alter Column Wage_Min_Sa decimal(9,2)
GO
Alter table Pr_Tax_Non_Symmetry Alter Column Wage_Min_Sm decimal(9,2)
GO
Alter table Pr_Tax_Non_Symmetry Alter Column Wage_Min_W decimal(9,2)
GO
Alter table Pr_Tax_Non_Symmetry Alter Column Wcomp_Type_Code varchar(15)
GO
Alter table Pr_Tax_Non_Symmetry_Client Alter Column Client_Id int
GO
Alter table Pr_Tax_Non_Symmetry_Client Alter Column Is_Deleted bit
GO
Alter table Pr_Tax_Non_Symmetry_Client Alter Column Tax_Non_Symmetry_Client_Id smallint NOT NULL
GO
Alter table Pr_Tax_Non_Symmetry_Client Alter Column Tax_Non_Symmetry_Id smallint
GO
Alter table Pr_Tax_Non_Symmetry_Client Alter Column Update_Count int
GO
Alter table Pr_Tax_Non_Symmetry_Client Alter Column Updated_By int
GO
Alter table Pr_Tax_Non_Symmetry_Client Alter Column Updated_On datetime
GO
Alter table Pr_Tax_Non_Symmetry_Location Alter Column Is_Deleted bit
GO
Alter table Pr_Tax_Non_Symmetry_Location Alter Column Location_Id smallint
GO
Alter table Pr_Tax_Non_Symmetry_Location Alter Column Location_Level int
GO
Alter table Pr_Tax_Non_Symmetry_Location Alter Column Tax_Non_Symmetry_Id smallint
GO
Alter table Pr_Tax_Non_Symmetry_Location Alter Column Tax_Non_Symmetry_Location_Id smallint NOT NULL
GO
Alter table Pr_Tax_Non_Symmetry_Location Alter Column Update_Count int
GO
Alter table Pr_Tax_Non_Symmetry_Location Alter Column Updated_By int
GO
Alter table Pr_Tax_Non_Symmetry_Location Alter Column Updated_On datetime
GO
Alter table Pr_Tax_Payment Alter Column Amount decimal(18,2)
GO
Alter table Pr_Tax_Payment Alter Column Bank_Id tinyint
GO
Alter table Pr_Tax_Payment Alter Column Check_Date date
GO
Alter table Pr_Tax_Payment Alter Column Check_Number varchar(20)
GO
Alter table Pr_Tax_Payment Alter Column Check_Type varchar(1)
GO
Alter table Pr_Tax_Payment Alter Column Eor_Id tinyint
GO
Alter table Pr_Tax_Payment Alter Column Is_Deleted bit
GO
Alter table Pr_Tax_Payment Alter Column Is_Sent_To_Gl bit
GO
Alter table Pr_Tax_Payment Alter Column Liability_Date date
GO
Alter table Pr_Tax_Payment Alter Column Payment_Comment varchar(255)
GO
Alter table Pr_Tax_Payment Alter Column Pmt_Year_Month int
GO
Alter table Pr_Tax_Payment Alter Column Tax_Payment_Id int NOT NULL
GO
Alter table Pr_Tax_Payment Alter Column Tax_Type_Id int
GO
Alter table Pr_Tax_Payment Alter Column Tax_Year_Month int
GO
Alter table Pr_Tax_Payment Alter Column Update_Count int
GO
Alter table Pr_Tax_Payment Alter Column Updated_By int
GO
Alter table Pr_Tax_Payment Alter Column Updated_On datetime
GO
Alter table Pr_Tax_States Alter Column Created_On datetime
GO
Alter table Pr_Tax_States Alter Column Is_Default_Fed_W4 bit
GO
Alter table Pr_Tax_States Alter Column Is_Deleted bit
GO
Alter table Pr_Tax_States Alter Column Pr_Tax_States_Id smallint
GO
Alter table Pr_Tax_States Alter Column State_Code varchar(2)
GO
Alter table Pr_Tax_States Alter Column State_Name varchar(25)
GO
Alter table Pr_Tax_States Alter Column State_Num varchar(2)
GO
Alter table Pr_Tax_States Alter Column Updated_By int
GO
Alter table Pr_Tax_States Alter Column Updated_On datetime
GO
Alter table Pr_Tax_States_Non_Res_Cert Alter Column Is_Deleted bit
GO
Alter table Pr_Tax_States_Non_Res_Cert Alter Column Res_State varchar(2)
GO
Alter table Pr_Tax_States_Non_Res_Cert Alter Column Tax_State_Non_Res_Cert_Id smallint NOT NULL
GO
Alter table Pr_Tax_States_Non_Res_Cert Alter Column Updated_By int
GO
Alter table Pr_Tax_States_Non_Res_Cert Alter Column Updated_On datetime
GO
Alter table Pr_Tax_States_Non_Res_Cert Alter Column Work_State varchar(2)
GO
Alter table Pr_Tax_Type Alter Column Created_On datetime
GO
Alter table Pr_Tax_Type Alter Column Description varchar(255)
GO
Alter table Pr_Tax_Type Alter Column Exp_Gl_Acct varchar(30)
GO
Alter table Pr_Tax_Type Alter Column Is_Deleted bit
GO
Alter table Pr_Tax_Type Alter Column Is_Employer bit
GO
Alter table Pr_Tax_Type Alter Column Is_Exclude_Billing bit
GO
Alter table Pr_Tax_Type Alter Column Is_Exclude_Eor bit
GO
Alter table Pr_Tax_Type Alter Column Is_Fed bit
GO
Alter table Pr_Tax_Type Alter Column Is_Local bit
GO
Alter table Pr_Tax_Type Alter Column Is_Rate_Available bit
GO
Alter table Pr_Tax_Type Alter Column Is_State bit
GO
Alter table Pr_Tax_Type Alter Column Is_Symmetry bit
GO
Alter table Pr_Tax_Type Alter Column Lia_Gl_Acct varchar(30)
GO
Alter table Pr_Tax_Type Alter Column Mastertax_Code varchar(30)
GO
Alter table Pr_Tax_Type Alter Column Overhead_Type varchar(10)
GO
Alter table Pr_Tax_Type Alter Column Overhead_Type_Cc varchar(10)
GO
Alter table Pr_Tax_Type Alter Column Overhead_Type_Uf varchar(10)
GO
Alter table Pr_Tax_Type Alter Column Rev_Gl_Acct varchar(30)
GO
Alter table Pr_Tax_Type Alter Column Sort_Order smallint
GO
Alter table Pr_Tax_Type Alter Column State varchar(2)
GO
Alter table Pr_Tax_Type Alter Column Symmetry_Id bigint
GO
Alter table Pr_Tax_Type Alter Column Tax_Type varchar(50)
GO
Alter table Pr_Tax_Type Alter Column Tax_Type_Id int NOT NULL
GO
Alter table Pr_Tax_Type Alter Column Update_Count int
GO
Alter table Pr_Tax_Type Alter Column Updated_By int
GO
Alter table Pr_Tax_Type Alter Column Updated_On datetime
GO
Alter table Pr_Tax_Type Alter Column Wage_Base_Type varchar(2)
GO
Alter table Pr_Tax_Type_Rate Alter Column Effective_Date date
GO
Alter table Pr_Tax_Type_Rate Alter Column Is_Deleted bit
GO
Alter table Pr_Tax_Type_Rate Alter Column Tax_Nonres_Rate decimal(16,6)
GO
Alter table Pr_Tax_Type_Rate Alter Column Tax_Res_Rate decimal(16,6)
GO
Alter table Pr_Tax_Type_Rate Alter Column Tax_Type_Id int
GO
Alter table Pr_Tax_Type_Rate Alter Column Tax_Type_Rates_Id smallint NOT NULL
GO
Alter table Pr_Tax_Type_Rate Alter Column Updated_By int
GO
Alter table Pr_Tax_Type_Rate Alter Column Updated_On datetime
GO
Alter table Pr_Vendor Alter Column Addr_Line_1 varchar(50)
GO
Alter table Pr_Vendor Alter Column Addr_Line_2 varchar(50)
GO
Alter table Pr_Vendor Alter Column Am_Vendor_No varchar(20)
GO
Alter table Pr_Vendor Alter Column City varchar(50)
GO
Alter table Pr_Vendor Alter Column Country varchar(25)
GO
Alter table Pr_Vendor Alter Column Created_On datetime
GO
Alter table Pr_Vendor Alter Column Eor_Id tinyint
GO
Alter table Pr_Vendor Alter Column Is_Active bit
GO
Alter table Pr_Vendor Alter Column Is_Deleted bit
GO
Alter table Pr_Vendor Alter Column Pr_Vendor_Id int NOT NULL
GO
Alter table Pr_Vendor Alter Column State varchar(15)
GO
Alter table Pr_Vendor Alter Column Update_Count int
GO
Alter table Pr_Vendor Alter Column Updated_By int
GO
Alter table Pr_Vendor Alter Column Updated_On datetime
GO
Alter table Pr_Vendor Alter Column Vendor_Name varchar(100)
GO
Alter table Pr_Vendor Alter Column Zip varchar(10)
GO
Alter table Ps_Deduction Alter Column Amount decimal(18,2)
GO
Alter table Ps_Deduction Alter Column Amount_Calculated_On decimal(18,2)
GO
Alter table Ps_Deduction Alter Column Calc_By varchar(5)
GO
Alter table Ps_Deduction Alter Column Created_On datetime
GO
Alter table Ps_Deduction Alter Column Deduction_Date date
GO
Alter table Ps_Deduction Alter Column Eor_Employee_Garnishment_Id int
GO
Alter table Ps_Deduction Alter Column Eor_Employee_Minor_Trust_Fund_Id int
GO
Alter table Ps_Deduction Alter Column Is_Deleted bit
GO
Alter table Ps_Deduction Alter Column Is_Not_Taken bit
GO
Alter table Ps_Deduction Alter Column Pay_Sheet_Id bigint
GO
Alter table Ps_Deduction Alter Column Ps_Deduction_Id bigint NOT NULL
GO
Alter table Ps_Deduction Alter Column Update_Count int
GO
Alter table Ps_Deduction Alter Column Updated_By int
GO
Alter table Ps_Deduction Alter Column Updated_On datetime
GO
Alter table Ps_Eor_Tax Alter Column Amount decimal(18,2)
GO
Alter table Ps_Eor_Tax Alter Column Amount_Calculated_On decimal(18,2)
GO
Alter table Ps_Eor_Tax Alter Column Country varchar(2)
GO
Alter table Ps_Eor_Tax Alter Column Created_On datetime
GO
Alter table Ps_Eor_Tax Alter Column Geocode varchar(40)
GO
Alter table Ps_Eor_Tax Alter Column Is_Deleted bit
GO
Alter table Ps_Eor_Tax Alter Column Is_Employee_Tax bit
GO
Alter table Ps_Eor_Tax Alter Column Is_Pending bit
GO
Alter table Ps_Eor_Tax Alter Column Is_Supplemental_Pay bit
GO
Alter table Ps_Eor_Tax Alter Column Orig_Pay_Year_Month int
GO
Alter table Ps_Eor_Tax Alter Column Pay_Year_Month int
GO
Alter table Ps_Eor_Tax Alter Column Ps_Eor_Tax_Id bigint NOT NULL
GO
Alter table Ps_Eor_Tax Alter Column State varchar(2)
GO
Alter table Ps_Eor_Tax Alter Column Tax_Rate decimal(16,6)
GO
Alter table Ps_Eor_Tax Alter Column Tax_Type_Id int
GO
Alter table Ps_Eor_Tax Alter Column Taxable_Amount decimal(18,2)
GO
Alter table Ps_Eor_Tax Alter Column Timecard_Header_Id bigint
GO
Alter table Ps_Eor_Tax Alter Column Update_Count int
GO
Alter table Ps_Eor_Tax Alter Column Updated_By int
GO
Alter table Ps_Eor_Tax Alter Column Updated_On datetime
GO
Alter table Ps_Garnishment Alter Column Amount decimal(18,2)
GO
Alter table Ps_Garnishment Alter Column Amount_Calculated_On decimal(18,2)
GO
Alter table Ps_Garnishment Alter Column Created_On datetime
GO
Alter table Ps_Garnishment Alter Column Eor_Employee_Garnishment_Id int
GO
Alter table Ps_Garnishment Alter Column Garnishment_Date date
GO
Alter table Ps_Garnishment Alter Column Is_Deleted bit
GO
Alter table Ps_Garnishment Alter Column Is_Not_Taken bit
GO
Alter table Ps_Garnishment Alter Column Pay_Sheet_Id bigint
GO
Alter table Ps_Garnishment Alter Column Ps_Garnishment_Id tinyint NOT NULL
GO
Alter table Ps_Garnishment Alter Column Update_Count int
GO
Alter table Ps_Garnishment Alter Column Updated_By int
GO
Alter table Ps_Garnishment Alter Column Updated_On datetime
GO
Alter table Ps_Gtn_Messages Alter Column Created_By int
GO
Alter table Ps_Gtn_Messages Alter Column Created_On datetime
GO
Alter table Ps_Gtn_Messages Alter Column Gtn_Messages_Id int NOT NULL
GO
Alter table Ps_Gtn_Messages Alter Column Invoice_Group_Id bigint
GO
Alter table Ps_Gtn_Messages Alter Column Is_Deleted bit
GO
Alter table Ps_Gtn_Messages Alter Column Message varchar(255)
GO
Alter table Ps_Gtn_Messages Alter Column Message_Type char(1)
GO
Alter table Ps_Gtn_Messages Alter Column Pay_Sheet_Id bigint
GO
Alter table Ps_Pay_Sheet Alter Column Agent_Id int
GO
Alter table Ps_Pay_Sheet Alter Column Check_Number int
GO
Alter table Ps_Pay_Sheet Alter Column Created_On datetime
GO
Alter table Ps_Pay_Sheet Alter Column Employee_Type_Id smallint
GO
Alter table Ps_Pay_Sheet Alter Column Eor_Employee_Address_Mail_Id bigint
GO
Alter table Ps_Pay_Sheet Alter Column Eor_Employee_Address_Res_Id bigint
GO
Alter table Ps_Pay_Sheet Alter Column Eor_Employee_Id int
GO
Alter table Ps_Pay_Sheet Alter Column Eor_Employee_W4_Fed_Id bigint
GO
Alter table Ps_Pay_Sheet Alter Column Eor_Loan_Out_Corp_Id int
GO
Alter table Ps_Pay_Sheet Alter Column Expense_Check_Number int
GO
Alter table Ps_Pay_Sheet Alter Column First_Name varchar(50)
GO
Alter table Ps_Pay_Sheet Alter Column Invoice_Group_Id bigint
GO
Alter table Ps_Pay_Sheet Alter Column Is_Deleted bit
GO
Alter table Ps_Pay_Sheet Alter Column Is_Error bit
GO
Alter table Ps_Pay_Sheet Alter Column Is_Pay_To_Agent bit
GO
Alter table Ps_Pay_Sheet Alter Column Last_Name varchar(50)
GO
Alter table Ps_Pay_Sheet Alter Column Middle_Initial varchar(2)
GO
Alter table Ps_Pay_Sheet Alter Column Net_Amount decimal(18,2)
GO
Alter table Ps_Pay_Sheet Alter Column Pay_Date date
GO
Alter table Ps_Pay_Sheet Alter Column Pay_Frequency varchar(2)
GO
Alter table Ps_Pay_Sheet Alter Column Pay_Period_Bw int
GO
Alter table Ps_Pay_Sheet Alter Column Pay_Period_D int
GO
Alter table Ps_Pay_Sheet Alter Column Pay_Period_M int
GO
Alter table Ps_Pay_Sheet Alter Column Pay_Period_Q int
GO
Alter table Ps_Pay_Sheet Alter Column Pay_Period_Sa int
GO
Alter table Ps_Pay_Sheet Alter Column Pay_Period_Sm int
GO
Alter table Ps_Pay_Sheet Alter Column Pay_Period_W int
GO
Alter table Ps_Pay_Sheet Alter Column Pay_Sheet_Id bigint NOT NULL
GO
Alter table Ps_Pay_Sheet Alter Column Pay_Sheet_Reprint_Id bigint
GO
Alter table Ps_Pay_Sheet Alter Column Pay_Year int
GO
Alter table Ps_Pay_Sheet Alter Column Pay_Year_Month int
GO
Alter table Ps_Pay_Sheet Alter Column Payee varchar(200)
GO
Alter table Ps_Pay_Sheet Alter Column Project_Employee_Id int
GO
Alter table Ps_Pay_Sheet Alter Column Ssn varchar(10)
GO
Alter table Ps_Pay_Sheet Alter Column State_W4_Effective_Date date
GO
Alter table Ps_Pay_Sheet Alter Column Update_Count int
GO
Alter table Ps_Pay_Sheet Alter Column Updated_By int
GO
Alter table Ps_Pay_Sheet Alter Column Updated_On datetime
GO
Alter table Ps_Payment Alter Column Acct_Type varchar(10)
GO
Alter table Ps_Payment Alter Column Amount decimal(18,2)
GO
Alter table Ps_Payment Alter Column Bank_Acct varchar(20)
GO
Alter table Ps_Payment Alter Column Bank_Id tinyint
GO
Alter table Ps_Payment Alter Column Bank_Name varchar(45)
GO
Alter table Ps_Payment Alter Column Bank_Route varchar(15)
GO
Alter table Ps_Payment Alter Column Check_Number int
GO
Alter table Ps_Payment Alter Column Cleared_Datetime datetime
GO
Alter table Ps_Payment Alter Column Created_On datetime
GO
Alter table Ps_Payment Alter Column Is_Deleted bit
GO
Alter table Ps_Payment Alter Column Is_Sep_Expense bit
GO
Alter table Ps_Payment Alter Column Limit_Amount decimal(16,2)
GO
Alter table Ps_Payment Alter Column Memo_Line varchar(80)
GO
Alter table Ps_Payment Alter Column Pay_Sheet_Id bigint
GO
Alter table Ps_Payment Alter Column Payment_Number smallint
GO
Alter table Ps_Payment Alter Column Payment_Status varchar(1)
GO
Alter table Ps_Payment Alter Column Payment_Type varchar(1)
GO
Alter table Ps_Payment Alter Column Ps_Payment_Id bigint NOT NULL
GO
Alter table Ps_Payment Alter Column Ps_Payment_Reissue_From_Id bigint
GO
Alter table Ps_Payment Alter Column Ps_Payment_Void_From_Id bigint
GO
Alter table Ps_Payment Alter Column Update_Count int
GO
Alter table Ps_Payment Alter Column Updated_By int
GO
Alter table Ps_Payment Alter Column Updated_On datetime
GO
Alter table Rp_Acaquery Alter Column Actual_Work_Hours decimal(9,2)
GO
Alter table Rp_Acaquery Alter Column Date_Of_Birth date
GO
Alter table Rp_Acaquery Alter Column First_Name varchar(50)
GO
Alter table Rp_Acaquery Alter Column Gender varchar(50)
GO
Alter table Rp_Acaquery Alter Column Last_Name varchar(50)
GO
Alter table Rp_Acaquery Alter Column Location varchar(50)
GO
Alter table Rp_Acaquery Alter Column Occ_Description varchar(128)
GO
Alter table Rp_Acaquery Alter Column Parent_Client_Name varchar(50)
GO
Alter table Rp_Acaquery Alter Column Pay_Units decimal(9,2)
GO
Alter table Rp_Acaquery Alter Column Phbp_Ind varchar(50)
GO
Alter table Rp_Acaquery Alter Column Rate_Units varchar(3)
GO
Alter table Rp_Acaquery Alter Column Rp_Acaquery_Id int NOT NULL
GO
Alter table Rp_Acaquery Alter Column Ssn varchar(11)
GO
Alter table Rp_Acaquery Alter Column Union_Ind varchar(10)
GO
Alter table Rp_Acaquery Alter Column Wk_End_Date date
GO
Alter table Rp_Acaquery Alter Column Work_End_Date date
GO
Alter table Rp_Acaquery Alter Column Work_Start_Date date
GO
Alter table Rp_Acaquery Alter Column Zip varchar(10)
GO
Alter table Rp_Category Alter Column Category_Id smallint NOT NULL
GO
Alter table Rp_Category Alter Column Display_Order smallint
GO
Alter table Rp_Category Alter Column Is_Deleted bit
GO
Alter table Rp_Category Alter Column Report_Category varchar(50)
GO
Alter table Rp_Category Alter Column Update_Count int
GO
Alter table Rp_Category Alter Column Updated_By int
GO
Alter table Rp_Category Alter Column Updated_On datetime
GO
Alter table Rp_Param Alter Column Default_Sql varchar(4000)
GO
Alter table Rp_Param Alter Column Filter varchar(255)
GO
Alter table Rp_Param Alter Column Is_Deleted bit
GO
Alter table Rp_Param Alter Column Is_Fixed_Dependent bit
GO
Alter table Rp_Param Alter Column Is_Ignore_If_Empty bit
GO
Alter table Rp_Param Alter Column Param_Dependent varchar(50)
GO
Alter table Rp_Param Alter Column Param_Id smallint NOT NULL
GO
Alter table Rp_Param Alter Column Param_Java_Type varchar(100)
GO
Alter table Rp_Param Alter Column Param_Name varchar(50)
GO
Alter table Rp_Param Alter Column Param_Prompt varchar(255)
GO
Alter table Rp_Param Alter Column Param_Type varchar(100)
GO
Alter table Rp_Param Alter Column Source_Display_Value varchar(50)
GO
Alter table Rp_Param Alter Column Source_Report_Value varchar(50)
GO
Alter table Rp_Param Alter Column Source_Sql varchar(4000)
GO
Alter table Rp_Param Alter Column Source_Table varchar(50)
GO
Alter table Rp_Param Alter Column Update_Count int
GO
Alter table Rp_Param Alter Column Updated_By int
GO
Alter table Rp_Param Alter Column Updated_On datetime
GO
Alter table Rp_Print_Audit Alter Column Created_On datetime
GO
Alter table Rp_Print_Audit Alter Column Err_Msg varchar(255)
GO
Alter table Rp_Print_Audit Alter Column File_Name varchar(128)
GO
Alter table Rp_Print_Audit Alter Column Invoice_Group_Id bigint
GO
Alter table Rp_Print_Audit Alter Column Is_Error bit
GO
Alter table Rp_Print_Audit Alter Column Office_Id tinyint
GO
Alter table Rp_Print_Audit Alter Column Print_Audit_Id int NOT NULL
GO
Alter table Rp_Print_Audit Alter Column Printer_Name varchar(45)
GO
Alter table Rp_Print_Audit Alter Column Report_Audit_Id int
GO
Alter table Rp_Print_Audit Alter Column Report_Name_Id varchar(200)
GO
Alter table Rp_Print_Audit Alter Column Report_Type varchar(10)
GO
Alter table Rp_Print_Audit Alter Column Updated_By int
GO
Alter table Rp_Report Alter Column Child_Report_Code varchar(50)
GO
Alter table Rp_Report Alter Column Export_Dir varchar(100)
GO
Alter table Rp_Report Alter Column File_Name varchar(100)
GO
Alter table Rp_Report Alter Column Is_Check bit
GO
Alter table Rp_Report Alter Column Is_Crystal bit
GO
Alter table Rp_Report Alter Column Is_Database_Connection bit
GO
Alter table Rp_Report Alter Column Is_Deleted bit
GO
Alter table Rp_Report Alter Column Is_Exportpdf bit
GO
Alter table Rp_Report Alter Column Is_Generic_Disk_Export bit
GO
Alter table Rp_Report Alter Column Is_Kodak_Report bit
GO
Alter table Rp_Report Alter Column Is_Run_By_Cpjn bit
GO
Alter table Rp_Report Alter Column Is_Run_By_Invoice bit
GO
Alter table Rp_Report Alter Column Is_Usercol bit
GO
Alter table Rp_Report Alter Column Output_File_Name_Style smallint
GO
Alter table Rp_Report Alter Column Report_Code varchar(50)
GO
Alter table Rp_Report Alter Column Report_Formats varchar(45)
GO
Alter table Rp_Report Alter Column Report_Id int NOT NULL
GO
Alter table Rp_Report Alter Column Report_Name varchar(100)
GO
Alter table Rp_Report Alter Column Sproc varchar(45)
GO
Alter table Rp_Report Alter Column Update_Count int
GO
Alter table Rp_Report Alter Column Updated_By int
GO
Alter table Rp_Report Alter Column Updated_On datetime
GO
Alter table Rp_Report_Audit Alter Column Batch_Id bigint
GO
Alter table Rp_Report_Audit Alter Column Build_Elap_Time time
GO
Alter table Rp_Report_Audit Alter Column Created_On datetime
GO
Alter table Rp_Report_Audit Alter Column Eor_Id tinyint
GO
Alter table Rp_Report_Audit Alter Column File_Ext varchar(8)
GO
Alter table Rp_Report_Audit Alter Column File_Name varchar(128)
GO
Alter table Rp_Report_Audit Alter Column Invoice_Group_Id bigint
GO
Alter table Rp_Report_Audit Alter Column Is_Crystal bit
GO
Alter table Rp_Report_Audit Alter Column Is_Error bit
GO
Alter table Rp_Report_Audit Alter Column Is_Pdf_Only bit
GO
Alter table Rp_Report_Audit Alter Column Is_User_Viewable bit
GO
Alter table Rp_Report_Audit Alter Column Project_Id int
GO
Alter table Rp_Report_Audit Alter Column Remove_Datetime datetime
GO
Alter table Rp_Report_Audit Alter Column Report_Audit_Id int NOT NULL
GO
Alter table Rp_Report_Audit Alter Column Report_Complete_Datetime datetime
GO
Alter table Rp_Report_Audit Alter Column Report_Group_Id smallint
GO
Alter table Rp_Report_Audit Alter Column Report_Id int
GO
Alter table Rp_Report_Audit Alter Column Report_Name_Id varchar(100)
GO
Alter table Rp_Report_Audit Alter Column Report_Params varchar(4000)
GO
Alter table Rp_Report_Audit Alter Column Report_Submit_Type varchar(45)
GO
Alter table Rp_Report_Audit Alter Column Security_User_Id int
GO
Alter table Rp_Report_Audit Alter Column Viewed_Count smallint
GO
Alter table Rp_Report_Audit Alter Column Viewed_Datetime datetime
GO
Alter table Rp_Report_Audit Alter Column Viewer_Id int
GO
Alter table Rp_Report_Audit_Error Alter Column Err_Msg varchar(Max)
GO
Alter table Rp_Report_Audit_Error Alter Column Report_Audit_Error_Id int NOT NULL
GO
Alter table Rp_Report_Audit_Error Alter Column Report_Audit_Id int
GO
Alter table Rp_Report_Category Alter Column Category_Id smallint
GO
Alter table Rp_Report_Category Alter Column Display_Order smallint
GO
Alter table Rp_Report_Category Alter Column Is_Deleted bit
GO
Alter table Rp_Report_Category Alter Column Report_Category_Id int NOT NULL
GO
Alter table Rp_Report_Category Alter Column Report_Id int
GO
Alter table Rp_Report_Category Alter Column Update_Count int
GO
Alter table Rp_Report_Category Alter Column Updated_By int
GO
Alter table Rp_Report_Category Alter Column Updated_On datetime
GO
Alter table Rp_Report_Column Alter Column Column_Id varchar(15)
GO
Alter table Rp_Report_Column Alter Column Column_Name varchar(20)
GO
Alter table Rp_Report_Column Alter Column Is_Deduct bit
GO
Alter table Rp_Report_Column Alter Column Is_Deleted bit
GO
Alter table Rp_Report_Column Alter Column Is_Fee bit
GO
Alter table Rp_Report_Column Alter Column Is_Payment bit
GO
Alter table Rp_Report_Column Alter Column Is_Perf bit
GO
Alter table Rp_Report_Column Alter Column Report_Code varchar(15)
GO
Alter table Rp_Report_Column Alter Column Report_Column_Id smallint NOT NULL
GO
Alter table Rp_Report_Column Alter Column Report_Id int
GO
Alter table Rp_Report_Column Alter Column Update_Count int
GO
Alter table Rp_Report_Column Alter Column Updated_By int
GO
Alter table Rp_Report_Column Alter Column Updated_On datetime
GO
Alter table Rp_Report_Group Alter Column Description varchar(50)
GO
Alter table Rp_Report_Group Alter Column Invoice_Copies smallint
GO
Alter table Rp_Report_Group Alter Column Is_Break_On_Cpjn bit
GO
Alter table Rp_Report_Group Alter Column Is_Deleted bit
GO
Alter table Rp_Report_Group Alter Column Is_Edit_Copies bit
GO
Alter table Rp_Report_Group Alter Column Report_Group_Code varchar(20)
GO
Alter table Rp_Report_Group Alter Column Report_Group_Id smallint NOT NULL
GO
Alter table Rp_Report_Group Alter Column Update_Count int
GO
Alter table Rp_Report_Group Alter Column Updated_By int
GO
Alter table Rp_Report_Group Alter Column Updated_On datetime
GO
Alter table Rp_Report_Group_Detail Alter Column Invoice_Copies smallint
GO
Alter table Rp_Report_Group_Detail Alter Column Is_Batch_Copies bit
GO
Alter table Rp_Report_Group_Detail Alter Column Is_Break_Cost_Code bit
GO
Alter table Rp_Report_Group_Detail Alter Column Is_Deleted bit
GO
Alter table Rp_Report_Group_Detail Alter Column Is_Edit_Copies bit
GO
Alter table Rp_Report_Group_Detail Alter Column Report_Group_Detail_Id int NOT NULL
GO
Alter table Rp_Report_Group_Detail Alter Column Report_Group_Id smallint
GO
Alter table Rp_Report_Group_Detail Alter Column Report_Id int
GO
Alter table Rp_Report_Group_Detail Alter Column Report_Order smallint
GO
Alter table Rp_Report_Group_Detail Alter Column Update_Count int
GO
Alter table Rp_Report_Group_Detail Alter Column Updated_By int
GO
Alter table Rp_Report_Group_Detail Alter Column Updated_On datetime
GO
Alter table Rp_Report_Group_Detail_Project Alter Column Invoice_Copies smallint
GO
Alter table Rp_Report_Group_Detail_Project Alter Column Is_Batch_Copies bit
GO
Alter table Rp_Report_Group_Detail_Project Alter Column is_break_cost_code smallint
GO
Alter table Rp_Report_Group_Detail_Project Alter Column Is_Deleted bit
GO
Alter table Rp_Report_Group_Detail_Project Alter Column Is_Edit_Copies bit
GO
Alter table Rp_Report_Group_Detail_Project Alter Column Project_Id int
GO
Alter table Rp_Report_Group_Detail_Project Alter Column Report_Group_Detail_Project_Id smallint NOT NULL
GO
Alter table Rp_Report_Group_Detail_Project Alter Column Report_Group_Id smallint
GO
Alter table Rp_Report_Group_Detail_Project Alter Column Report_Id int
GO
Alter table Rp_Report_Group_Detail_Project Alter Column Report_Order smallint
GO
Alter table Rp_Report_Group_Detail_Project Alter Column Update_Count int
GO
Alter table Rp_Report_Group_Detail_Project Alter Column Updated_By int
GO
Alter table Rp_Report_Group_Detail_Project Alter Column Updated_On datetime
GO
Alter table Rp_Report_Param Alter Column Default_Sql varchar(4000)
GO
Alter table Rp_Report_Param Alter Column Display_Order smallint
GO
Alter table Rp_Report_Param Alter Column Is_Deleted bit
GO
Alter table Rp_Report_Param Alter Column Is_Ignore_If_Empty bit
GO
Alter table Rp_Report_Param Alter Column Is_Required bit
GO
Alter table Rp_Report_Param Alter Column Param_Code varchar(255)
GO
Alter table Rp_Report_Param Alter Column Param_Id smallint
GO
Alter table Rp_Report_Param Alter Column Param_Prompt varchar(255)
GO
Alter table Rp_Report_Param Alter Column Report_Id int
GO
Alter table Rp_Report_Param Alter Column Report_Param_Id int NOT NULL
GO
Alter table Rp_Report_Param Alter Column Source_Sql varchar(4000)
GO
Alter table Rp_Report_Param Alter Column Update_Count int
GO
Alter table Rp_Report_Param Alter Column Updated_By int
GO
Alter table Rp_Report_Param Alter Column Updated_On datetime
GO
Alter table Rp_Report_Securable Alter Column Is_Deleted bit
GO
Alter table Rp_Report_Securable Alter Column Report_Id int
GO
Alter table Rp_Report_Securable Alter Column Report_Securable_Id tinyint NOT NULL
GO
Alter table Rp_Report_Securable Alter Column Security_Securable_Id int
GO
Alter table Rp_Report_Securable Alter Column Update_Count int
GO
Alter table Rp_Report_Securable Alter Column Updated_By int
GO
Alter table Rp_Report_Securable Alter Column Updated_On datetime
GO
Alter table Sick_Time_Accrual_Caps_Weekly_Data Alter Column Accrual_Data_Id int NOT NULL
GO
Alter table Sick_Time_Accrual_Caps_Weekly_Data Alter Column City varchar(50)
GO
Alter table Sick_Time_Accrual_Caps_Weekly_Data Alter Column Client_Employee_Count int
GO
Alter table Sick_Time_Accrual_Caps_Weekly_Data Alter Column Client_Id int
GO
Alter table Sick_Time_Accrual_Caps_Weekly_Data Alter Column Employee_Work_Days int
GO
Alter table Sick_Time_Accrual_Caps_Weekly_Data Alter Column Eor_Employee_Id int
GO
Alter table Sick_Time_Accrual_Caps_Weekly_Data Alter Column Hire_Date date
GO
Alter table Sick_Time_Accrual_Caps_Weekly_Data Alter Column Is_Processed bit
GO
Alter table Sick_Time_Accrual_Caps_Weekly_Data Alter Column Last_Paid_Date date
GO
Alter table Sick_Time_Accrual_Caps_Weekly_Data Alter Column Last_Run_Date date
GO
Alter table Sick_Time_Accrual_Caps_Weekly_Data Alter Column Last_Worked_Date date
GO
Alter table Sick_Time_Accrual_Caps_Weekly_Data Alter Column Rehire_Date date
GO
Alter table Sick_Time_Accrual_Caps_Weekly_Data Alter Column Sick_Time_Applied_Hours decimal(6,2)
GO
Alter table Sick_Time_Accrual_Caps_Weekly_Data Alter Column Work_State varchar(50)
GO
Alter table Sick_Time_Accrual_Caps_Weekly_Data Alter Column Worked_Hours decimal(6,2)
GO
Alter table Sick_Time_Accrual_Processed_Data Alter Column City varchar(50)
GO
Alter table Sick_Time_Accrual_Processed_Data Alter Column Client_Id int
GO
Alter table Sick_Time_Accrual_Processed_Data Alter Column Employee_Accrual_Id int NOT NULL
GO
Alter table Sick_Time_Accrual_Processed_Data Alter Column Eor_Employee_Id int
GO
Alter table Sick_Time_Accrual_Processed_Data Alter Column Is_Eligible bit
GO
Alter table Sick_Time_Accrual_Processed_Data Alter Column Last_Paid_Date date
GO
Alter table Sick_Time_Accrual_Processed_Data Alter Column Last_Run_Date date
GO
Alter table Sick_Time_Accrual_Processed_Data Alter Column Last_Worked_Date date
GO
Alter table Sick_Time_Accrual_Processed_Data Alter Column Num_Worked_Days int
GO
Alter table Sick_Time_Accrual_Processed_Data Alter Column Rehire_Date date
GO
Alter table Sick_Time_Accrual_Processed_Data Alter Column Total_Sick_Time_Availble decimal(8,2)
GO
Alter table Sick_Time_Accrual_Processed_Data Alter Column Total_Sick_Time_Taken decimal(8,2)
GO
Alter table Sick_Time_Accrual_Processed_Data Alter Column Total_Worked_Hours decimal(8,2)
GO
Alter table Sick_Time_Accrual_Processed_Data Alter Column Work_State varchar(50)
GO
Alter table Sick_Time_Accrual_Processed_History_Data Alter Column City varchar(50)
GO
Alter table Sick_Time_Accrual_Processed_History_Data Alter Column Client_Id int
GO
Alter table Sick_Time_Accrual_Processed_History_Data Alter Column Eor_Employee_Id int
GO
Alter table Sick_Time_Accrual_Processed_History_Data Alter Column Is_Eligible bit
GO
Alter table Sick_Time_Accrual_Processed_History_Data Alter Column Last_Paid_Date date
GO
Alter table Sick_Time_Accrual_Processed_History_Data Alter Column Last_Run_Date date
GO
Alter table Sick_Time_Accrual_Processed_History_Data Alter Column Last_Worked_Date date
GO
Alter table Sick_Time_Accrual_Processed_History_Data Alter Column Num_Worked_Days int
GO
Alter table Sick_Time_Accrual_Processed_History_Data Alter Column Processeed_History_Id int NOT NULL
GO
Alter table Sick_Time_Accrual_Processed_History_Data Alter Column Rehire_Date date
GO
Alter table Sick_Time_Accrual_Processed_History_Data Alter Column Total_Sick_Time_Availble decimal(8,2)
GO
Alter table Sick_Time_Accrual_Processed_History_Data Alter Column Total_Sick_Time_Taken decimal(8,2)
GO
Alter table Sick_Time_Accrual_Processed_History_Data Alter Column Total_Worked_Hours decimal(8,2)
GO
Alter table Sick_Time_Accrual_Processed_History_Data Alter Column Work_State varchar(50)
GO
Alter table Sick_Time_Accrual_Rule Alter Column Accrual_Min_Hours int
GO
Alter table Sick_Time_Accrual_Rule Alter Column Accrual_Rate decimal(4,2)
GO
Alter table Sick_Time_Accrual_Rule Alter Column City varchar(50)
GO
Alter table Sick_Time_Accrual_Rule Alter Column Effective_Date date
GO
Alter table Sick_Time_Accrual_Rule Alter Column Employee_Min_Weekly_Work_Hours int
GO
Alter table Sick_Time_Accrual_Rule Alter Column Employee_Min_Work_Days int
GO
Alter table Sick_Time_Accrual_Rule Alter Column Employee_Min_Work_Hours int
GO
Alter table Sick_Time_Accrual_Rule Alter Column Is_Active bit
GO
Alter table Sick_Time_Accrual_Rule Alter Column Is_Balance_Carry_Over bit
GO
Alter table Sick_Time_Accrual_Rule Alter Column Is_Carry_On_Rehire bit
GO
Alter table Sick_Time_Accrual_Rule Alter Column Is_Deleted bit
GO
Alter table Sick_Time_Accrual_Rule Alter Column Is_Payout bit
GO
Alter table Sick_Time_Accrual_Rule Alter Column Max_Accrual_Per_Year int
GO
Alter table Sick_Time_Accrual_Rule Alter Column Max_Employee_Count int
GO
Alter table Sick_Time_Accrual_Rule Alter Column Min_Employees_Count int
GO
Alter table Sick_Time_Accrual_Rule Alter Column Rehired_Months int
GO
Alter table Sick_Time_Accrual_Rule Alter Column Rule_Id int NOT NULL
GO
Alter table Sick_Time_Accrual_Rule Alter Column Rule_Name varchar(100)
GO
Alter table Sick_Time_Accrual_Rule Alter Column Rule_Order int
GO
Alter table Sick_Time_Accrual_Rule Alter Column State varchar(20)
GO
Alter table Sick_Time_Accrual_Rule Alter Column Wait_Period_Days int
GO
Alter table Sick_Time_City_Zip_Code_Mapping Alter Column City varchar(50)
GO
Alter table Sick_Time_City_Zip_Code_Mapping Alter Column County varchar(100)
GO
Alter table Sick_Time_City_Zip_Code_Mapping Alter Column Sick_Time_City_Zip_Code_Mapping_Id int NOT NULL
GO
Alter table Sick_Time_City_Zip_Code_Mapping Alter Column State varchar(50)
GO
Alter table Sick_Time_City_Zip_Code_Mapping Alter Column Zip varchar(10)
GO
Alter table Su_Hire_Location Alter Column Hire_Location_Code varchar(20)
GO
Alter table Su_Hire_Location Alter Column Hire_Location_Id smallint NOT NULL
GO
Alter table Su_Hire_Location Alter Column Hire_Location_Name varchar(50)
GO
Alter table Su_Hire_Location Alter Column Is_Deleted bit
GO
Alter table Su_Hire_Location Alter Column Update_Count int
GO
Alter table Su_Hire_Location Alter Column Updated_By int
GO
Alter table Su_Hire_Location Alter Column Updated_On datetime
GO
Alter table Su_Holiday_Date Alter Column Holiday_Date date
GO
Alter table Su_Holiday_Date Alter Column Holiday_Date_Id smallint NOT NULL
GO
Alter table Su_Holiday_Date Alter Column Holiday_Def_Id smallint
GO
Alter table Su_Holiday_Date Alter Column Is_Deleted bit
GO
Alter table Su_Holiday_Date Alter Column Update_Count int
GO
Alter table Su_Holiday_Date Alter Column Updated_By int
GO
Alter table Su_Holiday_Date Alter Column Updated_On datetime
GO
Alter table Su_Holiday_Def Alter Column Holiday_Code varchar(20)
GO
Alter table Su_Holiday_Def Alter Column Holiday_Def_Id smallint NOT NULL
GO
Alter table Su_Holiday_Def Alter Column Holiday_Group varchar(5)
GO
Alter table Su_Holiday_Def Alter Column Holiday_Name varchar(255)
GO
Alter table Su_Holiday_Def Alter Column Holiday_Order varchar(5)
GO
Alter table Su_Holiday_Def Alter Column Is_Deleted bit
GO
Alter table Su_Holiday_Def Alter Column Update_Count int
GO
Alter table Su_Holiday_Def Alter Column Updated_By int
GO
Alter table Su_Holiday_Def Alter Column Updated_On datetime
GO
Alter table Su_Location Alter Column Addr_Line_1 varchar(50)
GO
Alter table Su_Location Alter Column City varchar(50)
GO
Alter table Su_Location Alter Column Country varchar(25)
GO
Alter table Su_Location Alter Column Geocode varchar(40)
GO
Alter table Su_Location Alter Column Is_Deleted bit
GO
Alter table Su_Location Alter Column Is_Hide_On_External bit
GO
Alter table Su_Location Alter Column Loc_Code varchar(15)
GO
Alter table Su_Location Alter Column Loc_Local_Tax_Code varchar(15)
GO
Alter table Su_Location Alter Column Loc_Name varchar(45)
GO
Alter table Su_Location Alter Column Loc_State varchar(2)
GO
Alter table Su_Location Alter Column Location_Id smallint NOT NULL
GO
Alter table Su_Location Alter Column Municipality_Code varchar(10)
GO
Alter table Su_Location Alter Column School_District_Code varchar(10)
GO
Alter table Su_Location Alter Column State varchar(15)
GO
Alter table Su_Location Alter Column Transit_District_Code varchar(10)
GO
Alter table Su_Location Alter Column Update_Count int
GO
Alter table Su_Location Alter Column Updated_By int
GO
Alter table Su_Location Alter Column Updated_On datetime
GO
Alter table Su_Location Alter Column Zip varchar(10)
GO
Alter table Su_Lookup Alter Column Description varchar(255)
GO
Alter table Su_Lookup Alter Column Is_Deleted bit
GO
Alter table Su_Lookup Alter Column Lookup_Id smallint NOT NULL
GO
Alter table Su_Lookup Alter Column Lookup_Name varchar(45)
GO
Alter table Su_Lookup Alter Column Update_Count int
GO
Alter table Su_Lookup Alter Column Updated_By int
GO
Alter table Su_Lookup Alter Column Updated_On datetime
GO
Alter table Su_Lookup Alter Column Value varchar(255)
GO
Alter table Su_Lookup Alter Column Value_Number decimal(12,6)
GO
Alter table Su_Minor_Trust Alter Column Cutoff_Age int
GO
Alter table Su_Minor_Trust Alter Column Gl_Acct varchar(30)
GO
Alter table Su_Minor_Trust Alter Column Is_Talent_Only bit
GO
Alter table Su_Minor_Trust Alter Column Minimum_Contract_Amount decimal(9,2)
GO
Alter table Su_Minor_Trust Alter Column Minor_Trust_Id tinyint NOT NULL
GO
Alter table Su_Minor_Trust Alter Column Percentage decimal(5,2)
GO
Alter table Su_Minor_Trust Alter Column State varchar(2)
GO
Alter table Su_Paytype_Mapping Alter Column Contract_Id int
GO
Alter table Su_Paytype_Mapping Alter Column Day_Number varchar(10)
GO
Alter table Su_Paytype_Mapping Alter Column G_Mult DECIMAL(12,6)
GO
Alter table Su_Paytype_Mapping Alter Column Gross_Mapping_Id int NOT NULL
GO
Alter table Su_Paytype_Mapping Alter Column Htg_Pay_Code varchar(15)
GO
Alter table Su_Paytype_Mapping Alter Column Incl_Gold_Hrs_In_Weekly_Gty varchar(4)
GO
Alter table Su_Paytype_Mapping Alter Column Is_Billable bit
GO
Alter table Su_Paytype_Mapping Alter Column Is_Compable bit
GO
Alter table Su_Paytype_Mapping Alter Column Is_Deleted bit
GO
Alter table Su_Paytype_Mapping Alter Column Is_Holidayable bit
GO
Alter table Su_Paytype_Mapping Alter Column Is_Taxable bit
GO
Alter table Su_Paytype_Mapping Alter Column Is_Vacationable bit
GO
Alter table Su_Paytype_Mapping Alter Column Meal_Penalty smallint
GO
Alter table Su_Paytype_Mapping Alter Column Not_Null_Count int
GO
Alter table Su_Paytype_Mapping Alter Column Pay_Type_Code varchar(5)
GO
Alter table Su_Paytype_Mapping Alter Column Schedule_Id int
GO
Alter table Su_Paytype_Mapping Alter Column Schedule_Occupation_Id int
GO
Alter table Su_Paytype_Mapping Alter Column Sort_Order int
GO
Alter table Su_Paytype_Mapping Alter Column Union_Contract_Id int
GO
Alter table Su_Paytype_Mapping Alter Column Update_Count int
GO
Alter table Su_Paytype_Mapping Alter Column Updated_By int
GO
Alter table Su_Paytype_Mapping Alter Column Updated_On datetime
GO
Alter table Su_Paytype_Mapping Alter Column Work_Status_Desc varchar(20)
GO
Alter table Su_Tax_Rate Alter Column Effective_Date date
GO
Alter table Su_Tax_Rate Alter Column Is_Deleted bit
GO
Alter table Su_Tax_Rate Alter Column Location_Id smallint
GO
Alter table Su_Tax_Rate Alter Column Print_Order int
GO
Alter table Su_Tax_Rate Alter Column Tax_Name varchar(45)
GO
Alter table Su_Tax_Rate Alter Column Tax_Rate decimal(16,6)
GO
Alter table Su_Tax_Rate Alter Column Tax_Rate_Id tinyint NOT NULL
GO
Alter table Su_Tax_Rate Alter Column Tax_State varchar(2)
GO
Alter table Su_Tax_Rate Alter Column Update_Count int
GO
Alter table Su_Tax_Rate Alter Column Updated_By int
GO
Alter table Su_Tax_Rate Alter Column Updated_On datetime
GO
Alter table Su_Tax_Rate Alter Column Wage_Base int
GO
Alter table Su_Text Alter Column Comment varchar(Max)
GO
Alter table Su_Text Alter Column Is_Deleted bit
GO
Alter table Su_Text Alter Column Is_Show_On_Invoice bit
GO
Alter table Su_Text Alter Column Parent_Key BIGINT
GO
Alter table Su_Text Alter Column Parent_Table varchar(5)
GO
Alter table Su_Text Alter Column Text_Id int NOT NULL
GO
Alter table Su_Text Alter Column Update_Count int
GO
Alter table Su_Text Alter Column Updated_By int
GO
Alter table Su_Text Alter Column Updated_On datetime
GO
Alter table Su_Tracking_Key_Set Alter Column Is_Deleted bit
GO
Alter table Su_Tracking_Key_Set Alter Column Is_Tk1_Allow bit
GO
Alter table Su_Tracking_Key_Set Alter Column Is_Tk1_Req bit
GO
Alter table Su_Tracking_Key_Set Alter Column Is_Tk10_Allow bit
GO
Alter table Su_Tracking_Key_Set Alter Column Is_Tk10_Req bit
GO
Alter table Su_Tracking_Key_Set Alter Column Is_Tk2_Allow bit
GO
Alter table Su_Tracking_Key_Set Alter Column Is_Tk2_Req bit
GO
Alter table Su_Tracking_Key_Set Alter Column Is_Tk3_Allow bit
GO
Alter table Su_Tracking_Key_Set Alter Column Is_Tk3_Req bit
GO
Alter table Su_Tracking_Key_Set Alter Column Is_Tk4_Allow bit
GO
Alter table Su_Tracking_Key_Set Alter Column Is_Tk4_Req bit
GO
Alter table Su_Tracking_Key_Set Alter Column Is_Tk5_Allow bit
GO
Alter table Su_Tracking_Key_Set Alter Column Is_Tk5_Req bit
GO
Alter table Su_Tracking_Key_Set Alter Column Is_Tk6_Allow bit
GO
Alter table Su_Tracking_Key_Set Alter Column Is_Tk6_Req bit
GO
Alter table Su_Tracking_Key_Set Alter Column Is_Tk7_Allow bit
GO
Alter table Su_Tracking_Key_Set Alter Column Is_Tk7_Req bit
GO
Alter table Su_Tracking_Key_Set Alter Column Is_Tk8_Allow bit
GO
Alter table Su_Tracking_Key_Set Alter Column Is_Tk8_Req bit
GO
Alter table Su_Tracking_Key_Set Alter Column Is_Tk9_Allow bit
GO
Alter table Su_Tracking_Key_Set Alter Column Is_Tk9_Req bit
GO
Alter table Su_Tracking_Key_Set Alter Column Set_Name varchar(45)
GO
Alter table Su_Tracking_Key_Set Alter Column Tk1_Name varchar(15)
GO
Alter table Su_Tracking_Key_Set Alter Column Tk10_Name varchar(15)
GO
Alter table Su_Tracking_Key_Set Alter Column Tk2_Name varchar(15)
GO
Alter table Su_Tracking_Key_Set Alter Column Tk3_Name varchar(15)
GO
Alter table Su_Tracking_Key_Set Alter Column Tk4_Name varchar(15)
GO
Alter table Su_Tracking_Key_Set Alter Column Tk5_Name varchar(15)
GO
Alter table Su_Tracking_Key_Set Alter Column Tk6_Name varchar(15)
GO
Alter table Su_Tracking_Key_Set Alter Column Tk7_Name varchar(15)
GO
Alter table Su_Tracking_Key_Set Alter Column Tk8_Name varchar(15)
GO
Alter table Su_Tracking_Key_Set Alter Column Tk9_Name varchar(15)
GO
Alter table Su_Tracking_Key_Set Alter Column Tracking_Key_Set_Id smallint NOT NULL
GO
Alter table Su_Tracking_Key_Set Alter Column Update_Count int
GO
Alter table Su_Tracking_Key_Set Alter Column Updated_By int
GO
Alter table Su_Tracking_Key_Set Alter Column Updated_On datetime
GO
Alter table Su_Versions Alter Column Admin_War varchar(80)
GO
Alter table Su_Versions Alter Column Gtn_War varchar(80)
GO
Alter table Su_Versions Alter Column Is_Deleted bit
GO
Alter table Su_Versions Alter Column Main_War varchar(80)
GO
Alter table Su_Versions Alter Column Timecard_War varchar(80)
GO
Alter table Su_Versions Alter Column Version_Id tinyint NOT NULL
GO
Alter table Su_Work_Status Alter Column Contract_Type_Id smallint
GO
Alter table Su_Work_Status Alter Column Is_Deleted bit
GO
Alter table Su_Work_Status Alter Column Union_Local_Id int
GO
Alter table Su_Work_Status Alter Column Update_Count int
GO
Alter table Su_Work_Status Alter Column Updated_By int
GO
Alter table Su_Work_Status Alter Column Updated_On datetime
GO
Alter table Su_Work_Status Alter Column Work_Status varchar(15)
GO
Alter table Su_Work_Status Alter Column Work_Status_Desc varchar(20)
GO
Alter table Su_Work_Status Alter Column Work_Status_Id smallint NOT NULL
GO
Alter table Su_Work_Status Alter Column Work_Status_Order int
GO
Alter table Su_Work_Zone Alter Column Contract_Type_Id smallint
GO
Alter table Su_Work_Zone Alter Column Is_Deleted bit
GO
Alter table Su_Work_Zone Alter Column Union_Local_Id int
GO
Alter table Su_Work_Zone Alter Column Update_Count int
GO
Alter table Su_Work_Zone Alter Column Updated_By int
GO
Alter table Su_Work_Zone Alter Column Updated_On datetime
GO
Alter table Su_Work_Zone Alter Column Work_Zone varchar(20)
GO
Alter table Su_Work_Zone Alter Column Work_Zone_Desc varchar(20)
GO
Alter table Su_Work_Zone Alter Column Work_Zone_Id smallint NOT NULL
GO
Alter table Su_Work_Zone Alter Column Work_Zone_Order int
GO
Alter table Sys_Iso_Country Alter Column Country varchar(128)
GO
Alter table Sys_Iso_Country Alter Column Display_Order smallint
GO
Alter table Sys_Iso_Country Alter Column Iso varchar(2)
GO
Alter table Sys_Iso_Country Alter Column Iso_Country_Id smallint NOT NULL
GO
Alter table Sys_Printer Alter Column Created_On datetime
GO
Alter table Sys_Printer Alter Column Is_Check_Printer bit
GO
Alter table Sys_Printer Alter Column Is_Deleted bit
GO
Alter table Sys_Printer Alter Column Is_Report_Printer bit
GO
Alter table Sys_Printer Alter Column Office_Id tinyint
GO
Alter table Sys_Printer Alter Column Printer_Id tinyint NOT NULL
GO
Alter table Sys_Printer Alter Column Printer_Name varchar(45)
GO
Alter table Sys_Printer Alter Column Update_Count int
GO
Alter table Sys_Printer Alter Column Updated_By int
GO
Alter table Sys_Printer Alter Column Updated_On datetime
GO
Alter table Sys_Security_Question Alter Column Security_Question_Id int NOT NULL
GO
Alter table Sys_Security_Question Alter Column Security_Question_Text varchar(100)
GO
Alter table Sys_Security_Role Alter Column Description varchar(255)
GO
Alter table Sys_Security_Role Alter Column Is_Deleted bit
GO
Alter table Sys_Security_Role Alter Column Role_Name varchar(25)
GO
Alter table Sys_Security_Role Alter Column Security_Role_Id smallint NOT NULL
GO
Alter table Sys_Security_Role Alter Column Update_Count int
GO
Alter table Sys_Security_Role Alter Column Updated_By int
GO
Alter table Sys_Security_Role Alter Column Updated_On datetime
GO
Alter table Sys_Security_Role_Securable Alter Column Is_Deleted bit
GO
Alter table Sys_Security_Role_Securable Alter Column Security_Role_Id smallint
GO
Alter table Sys_Security_Role_Securable Alter Column Security_Securable_Id int
GO
Alter table Sys_Security_Role_Securable Alter Column Sys_Security_Role_Securable_Id int NOT NULL
GO
Alter table Sys_Security_Role_Securable Alter Column Update_Count int
GO
Alter table Sys_Security_Role_Securable Alter Column Updated_By int
GO
Alter table Sys_Security_Role_Securable Alter Column Updated_On datetime
GO
Alter table Sys_Security_Securable Alter Column Description varchar(255)
GO
Alter table Sys_Security_Securable Alter Column Is_Deleted bit
GO
Alter table Sys_Security_Securable Alter Column Securable_Name varchar(45)
GO
Alter table Sys_Security_Securable Alter Column Security_Securable_Id int NOT NULL
GO
Alter table Sys_Security_Securable Alter Column Update_Count int
GO
Alter table Sys_Security_Securable Alter Column Updated_By int
GO
Alter table Sys_Security_Securable Alter Column Updated_On datetime
GO
Alter table Sys_Security_User Alter Column Client_Id int
GO
Alter table Sys_Security_User Alter Column Email varchar(100)
GO
Alter table Sys_Security_User Alter Column First_Name varchar(50)
GO
Alter table Sys_Security_User Alter Column Is_Active bit
GO
Alter table Sys_Security_User Alter Column Is_Client_Coordinator bit
GO
Alter table Sys_Security_User Alter Column Is_Deleted bit
GO
Alter table Sys_Security_User Alter Column Is_Enforce_Password_Expire bit
GO
Alter table Sys_Security_User Alter Column Is_Internal_Ops bit
GO
Alter table Sys_Security_User Alter Column Is_Locked bit
GO
Alter table Sys_Security_User Alter Column Is_Supervisor_Flag bit
GO
Alter table Sys_Security_User Alter Column Last_Name varchar(200)
GO
Alter table Sys_Security_User Alter Column Last_Pwd_Updated_Date datetime
GO
Alter table Sys_Security_User Alter Column Num_Of_Failed_Attempts smallint
GO
Alter table Sys_Security_User Alter Column Office_Id tinyint
GO
Alter table Sys_Security_User Alter Column Password_Expiry_Date datetime
GO
Alter table Sys_Security_User Alter Column Password_Hash varchar(Max)
GO
Alter table Sys_Security_User Alter Column Project_Id int
GO
Alter table Sys_Security_User Alter Column Salt varchar(Max)
GO
Alter table Sys_Security_User Alter Column Security_Answer_1_Hash varchar(500)
GO
Alter table Sys_Security_User Alter Column Security_Answer_2_Hash varchar(500)
GO
Alter table Sys_Security_User Alter Column Security_Answer_3_Hash varchar(500)
GO
Alter table Sys_Security_User Alter Column Security_Answer_Salt varchar(500)
GO
Alter table Sys_Security_User Alter Column Security_Question_1_Id int
GO
Alter table Sys_Security_User Alter Column Security_Question_2_Id int
GO
Alter table Sys_Security_User Alter Column Security_Question_3_Id int
GO
Alter table Sys_Security_User Alter Column Security_User_Id int NOT NULL
GO
Alter table Sys_Security_User Alter Column Supervisor_User_Key int
GO
Alter table Sys_Security_User Alter Column Update_Count int
GO
Alter table Sys_Security_User Alter Column Updated_By int
GO
Alter table Sys_Security_User Alter Column Updated_On datetime
GO
Alter table Sys_Security_User Alter Column User_Id varchar(20)
GO
Alter table Sys_Security_User_History Alter Column Created_On datetime
GO
Alter table Sys_Security_User_History Alter Column Password nvarchar(Max)
GO
Alter table Sys_Security_User_History Alter Column Salt nvarchar(100)
GO
Alter table Sys_Security_User_History Alter Column Security_User_History_Id int NOT NULL
GO
Alter table Sys_Security_User_History Alter Column Security_User_Id int
GO
Alter table Sys_Security_User_Role Alter Column Is_Deleted bit
GO
Alter table Sys_Security_User_Role Alter Column Security_Role_Id smallint
GO
Alter table Sys_Security_User_Role Alter Column Security_User_Id int
GO
Alter table Sys_Security_User_Role Alter Column Security_User_Role_Id int NOT NULL
GO
Alter table Sys_Security_User_Role Alter Column Update_Count int
GO
Alter table Sys_Security_User_Role Alter Column Updated_By int
GO
Alter table Sys_Security_User_Role Alter Column Updated_On datetime
GO
Alter table Sys_System_Status Alter Column Is_Deleted bit
GO
Alter table Sys_System_Status Alter Column Is_System_Down bit
GO
Alter table Sys_System_Status Alter Column System_Message varchar(255)
GO
Alter table Sys_System_Status Alter Column System_Status_Id tinyint NOT NULL
GO
Alter table Sys_System_Status Alter Column Update_Count int
GO
Alter table Sys_System_Status Alter Column Updated_By int
GO
Alter table Sys_System_Status Alter Column Updated_On datetime
GO
Alter table Tc_Expense Alter Column Client_Prod_Job_Num_Id int
GO
Alter table Tc_Expense Alter Column Expense_Amount decimal(13,4)
GO
Alter table Tc_Expense Alter Column Expense_Date date
GO
Alter table Tc_Expense Alter Column Expense_Definition_Id smallint
GO
Alter table Tc_Expense Alter Column Expense_Location varchar(50)
GO
Alter table Tc_Expense Alter Column Expense_Quantity decimal(13,4)
GO
Alter table Tc_Expense Alter Column Expense_Rate decimal(16,6)
GO
Alter table Tc_Expense Alter Column Is_Deleted bit
GO
Alter table Tc_Expense Alter Column Location_Id smallint
GO
Alter table Tc_Expense Alter Column Project_Location_Id int
GO
Alter table Tc_Expense Alter Column Temp_Id bigint
GO
Alter table Tc_Expense Alter Column Timecard_Expense_Id bigint NOT NULL
GO
Alter table Tc_Expense Alter Column Timecard_Header_Id bigint
GO
Alter table Tc_Expense Alter Column Tk1_Val varchar(20)
GO
Alter table Tc_Expense Alter Column Tk10_Val varchar(20)
GO
Alter table Tc_Expense Alter Column Tk2_Val varchar(20)
GO
Alter table Tc_Expense Alter Column Tk3_Val varchar(20)
GO
Alter table Tc_Expense Alter Column Tk4_Val varchar(20)
GO
Alter table Tc_Expense Alter Column Tk5_Val varchar(20)
GO
Alter table Tc_Expense Alter Column Tk6_Val varchar(20)
GO
Alter table Tc_Expense Alter Column Tk7_Val varchar(20)
GO
Alter table Tc_Expense Alter Column Tk8_Val varchar(20)
GO
Alter table Tc_Expense Alter Column Tk9_Val varchar(20)
GO
Alter table Tc_Expense Alter Column Update_Count int
GO
Alter table Tc_Expense Alter Column Updated_By int
GO
Alter table Tc_Expense Alter Column Updated_On datetime
GO
Alter table Tc_Fringe Alter Column Calc_By varchar(5)
GO
Alter table Tc_Fringe Alter Column Client_Prod_Job_Num_Id int
GO
Alter table Tc_Fringe Alter Column Fr_Fringe_Line_Id int
GO
Alter table Tc_Fringe Alter Column Fringe_Amount decimal(13,2)
GO
Alter table Tc_Fringe Alter Column Fringe_Effective_Date date
GO
Alter table Tc_Fringe Alter Column Fringe_Quantity decimal(13,4)
GO
Alter table Tc_Fringe Alter Column Fringe_Rate decimal(16,6)
GO
Alter table Tc_Fringe Alter Column Is_Deleted SMALLINT
GO
Alter table Tc_Fringe Alter Column Is_Payout_Pending bit
GO
Alter table Tc_Fringe Alter Column Multiplier_Code varchar(20)
GO
Alter table Tc_Fringe Alter Column Schedule_Occupation_Id int
GO
Alter table Tc_Fringe Alter Column Tc_Fringe_Id bigint NOT NULL
GO
Alter table Tc_Fringe Alter Column Temp_Id bigint
GO
Alter table Tc_Fringe Alter Column Timecard_Day_Id bigint
GO
Alter table Tc_Fringe Alter Column Timecard_Header_Id bigint
GO
Alter table Tc_Fringe Alter Column Tk1_Val varchar(20)
GO
Alter table Tc_Fringe Alter Column Tk1_Val_Fringe varchar(20)
GO
Alter table Tc_Fringe Alter Column Tk10_Val varchar(20)
GO
Alter table Tc_Fringe Alter Column Tk2_Val varchar(20)
GO
Alter table Tc_Fringe Alter Column Tk3_Val varchar(20)
GO
Alter table Tc_Fringe Alter Column Tk4_Val varchar(20)
GO
Alter table Tc_Fringe Alter Column Tk5_Val varchar(20)
GO
Alter table Tc_Fringe Alter Column Tk6_Val varchar(20)
GO
Alter table Tc_Fringe Alter Column Tk7_Val varchar(20)
GO
Alter table Tc_Fringe Alter Column Tk8_Val varchar(20)
GO
Alter table Tc_Fringe Alter Column Tk9_Val varchar(20)
GO
Alter table Tc_Fringe Alter Column Update_Count int
GO
Alter table Tc_Fringe Alter Column Updated_By int
GO
Alter table Tc_Fringe Alter Column Updated_On datetime
GO
Alter table Tc_Other_Pay Alter Column Is_Deleted bit
GO
Alter table Tc_Other_Pay Alter Column Other_Pay_Date date
GO
Alter table Tc_Other_Pay Alter Column Other_Pay_Definition_Id smallint
GO
Alter table Tc_Other_Pay Alter Column Other_Pay_Quantity decimal(13,4)
GO
Alter table Tc_Other_Pay Alter Column Other_Pay_Rate decimal(16,6)
GO
Alter table Tc_Other_Pay Alter Column Other_Pay_Total_Gross decimal(13,2)
GO
Alter table Tc_Other_Pay Alter Column Temp_Id bigint
GO
Alter table Tc_Other_Pay Alter Column Timecard_Day_Id bigint
GO
Alter table Tc_Other_Pay Alter Column Timecard_Header_Id bigint
GO
Alter table Tc_Other_Pay Alter Column Timecard_Other_Pay_Id int NOT NULL
GO
Alter table Tc_Other_Pay Alter Column Tk1_Val varchar(20)
GO
Alter table Tc_Other_Pay Alter Column Tk10_Val varchar(20)
GO
Alter table Tc_Other_Pay Alter Column Tk2_Val varchar(20)
GO
Alter table Tc_Other_Pay Alter Column Tk3_Val varchar(20)
GO
Alter table Tc_Other_Pay Alter Column Tk4_Val varchar(20)
GO
Alter table Tc_Other_Pay Alter Column Tk5_Val varchar(20)
GO
Alter table Tc_Other_Pay Alter Column Tk6_Val varchar(20)
GO
Alter table Tc_Other_Pay Alter Column Tk7_Val varchar(20)
GO
Alter table Tc_Other_Pay Alter Column Tk8_Val varchar(20)
GO
Alter table Tc_Other_Pay Alter Column Tk9_Val varchar(20)
GO
Alter table Tc_Other_Pay Alter Column Update_Count int
GO
Alter table Tc_Other_Pay Alter Column Updated_By int
GO
Alter table Tc_Other_Pay Alter Column Updated_On datetime
GO
Alter table Tc_Timecard_Day Alter Column Actual_Unpaid_Travel_Hours decimal(9,2)
GO
Alter table Tc_Timecard_Day Alter Column CD_rule_name varchar(100)
GO
Alter table Tc_Timecard_Day Alter Column Client_Prod_Job_Num_Id int
GO
Alter table Tc_Timecard_Day Alter Column COD_rule_name varchar(100)
GO
Alter table Tc_Timecard_Day Alter Column G_Allowance decimal(9,2)
GO
Alter table Tc_Timecard_Day Alter Column G_Bump decimal(9,2)
GO
Alter table Tc_Timecard_Day Alter Column G_Date date
GO
Alter table Tc_Timecard_Day Alter Column G_Day_Of_Week int
GO
Alter table Tc_Timecard_Day Alter Column G_Grid_Index int
GO
Alter table Tc_Timecard_Day Alter Column G_Guarantee_Hours decimal(9,2)
GO
Alter table Tc_Timecard_Day Alter Column G_Is_Additional_Spot bit
GO
Alter table Tc_Timecard_Day Alter Column G_Is_Apply_Grace_Period_1 bit
GO
Alter table Tc_Timecard_Day Alter Column G_Is_Apply_Grace_Period_2 bit
GO
Alter table Tc_Timecard_Day Alter Column G_Is_Apply_Wrap_Period bit
GO
Alter table Tc_Timecard_Day Alter Column G_Is_Calc_Prod_Fee bit
GO
Alter table Tc_Timecard_Day Alter Column G_Is_Dust bit
GO
Alter table Tc_Timecard_Day Alter Column G_Is_Foreign_Use bit
GO
Alter table Tc_Timecard_Day Alter Column G_Is_Half_Day bit
GO
Alter table Tc_Timecard_Day Alter Column G_Is_Holiday bit
GO
Alter table Tc_Timecard_Day Alter Column G_Is_Idle bit
GO
Alter table Tc_Timecard_Day Alter Column G_Is_Integration bit
GO
Alter table Tc_Timecard_Day Alter Column G_Is_Makeup bit
GO
Alter table Tc_Timecard_Day Alter Column G_Is_Ndb bit
GO
Alter table Tc_Timecard_Day Alter Column G_Is_On_Prod bit
GO
Alter table Tc_Timecard_Day Alter Column G_Is_Photodouble bit
GO
Alter table Tc_Timecard_Day Alter Column G_Is_Smoke bit
GO
Alter table Tc_Timecard_Day Alter Column G_Is_Snow bit
GO
Alter table Tc_Timecard_Day Alter Column G_Is_Travel bit
GO
Alter table Tc_Timecard_Day Alter Column G_Is_Waive_Mp1 bit
GO
Alter table Tc_Timecard_Day Alter Column G_Is_Waive_Mp2 bit
GO
Alter table Tc_Timecard_Day Alter Column G_Is_Walking_M1 bit
GO
Alter table Tc_Timecard_Day Alter Column G_Is_Walking_M2 bit
GO
Alter table Tc_Timecard_Day Alter Column G_Is_Wet bit
GO
Alter table Tc_Timecard_Day Alter Column G_Is_Wig bit
GO
Alter table Tc_Timecard_Day Alter Column G_Is_Work bit
GO
Alter table Tc_Timecard_Day Alter Column G_Other_Adjustment decimal(9,2)
GO
Alter table Tc_Timecard_Day Alter Column G_Pension_Hours decimal(9,2)
GO
Alter table Tc_Timecard_Day Alter Column G_Punch_Time_In decimal(9,2)
GO
Alter table Tc_Timecard_Day Alter Column G_Punch_Time_M1_In decimal(9,2)
GO
Alter table Tc_Timecard_Day Alter Column G_Punch_Time_M1_Out decimal(9,2)
GO
Alter table Tc_Timecard_Day Alter Column G_Punch_Time_Out decimal(9,2)
GO
Alter table Tc_Timecard_Day Alter Column G_Stunt_Adjustment decimal(9,2)
GO
Alter table Tc_Timecard_Day Alter Column G_Time_In decimal(9,2)
GO
Alter table Tc_Timecard_Day Alter Column G_Time_M1_In decimal(9,2)
GO
Alter table Tc_Timecard_Day Alter Column G_Time_M1_Out decimal(9,2)
GO
Alter table Tc_Timecard_Day Alter Column G_Time_M2_In decimal(9,2)
GO
Alter table Tc_Timecard_Day Alter Column G_Time_M2_Out decimal(9,2)
GO
Alter table Tc_Timecard_Day Alter Column G_Time_Ndb_In decimal(9,2)
GO
Alter table Tc_Timecard_Day Alter Column G_Time_Ndb_Out decimal(9,2)
GO
Alter table Tc_Timecard_Day Alter Column G_Time_Out decimal(9,2)
GO
Alter table Tc_Timecard_Day Alter Column G_Time_Set_Dismissal decimal(9,2)
GO
Alter table Tc_Timecard_Day Alter Column G_Travel_Hours decimal(9,2)
GO
Alter table Tc_Timecard_Day Alter Column G_Unpaid_Travel_Hours_From decimal(9,2)
GO
Alter table Tc_Timecard_Day Alter Column G_Unpaid_Travel_Hours_To decimal(9,2)
GO
Alter table Tc_Timecard_Day Alter Column G_Work_Day_Num int
GO
Alter table Tc_Timecard_Day Alter Column G_Work_Zone varchar(20)
GO
Alter table Tc_Timecard_Day Alter Column Hg_Change_Of_Day_Rule_Id int
GO
Alter table Tc_Timecard_Day Alter Column Hg_Consec_Day_Rule_Id int
GO
Alter table Tc_Timecard_Day Alter Column Hg_Rest_Violation_Rule_Id int
GO
Alter table Tc_Timecard_Day Alter Column Hourly_Ot_Rate decimal(16,6)
GO
Alter table Tc_Timecard_Day Alter Column Hourly_Pay_Rate decimal(16,6)
GO
Alter table Tc_Timecard_Day Alter Column Is_Day_Ended_In_Gold bit
GO
Alter table Tc_Timecard_Day Alter Column Is_Deleted bit
GO
Alter table Tc_Timecard_Day Alter Column Is_Hourcard_Day bit
GO
Alter table Tc_Timecard_Day Alter Column Is_Truck_Loading_Bump bit
GO
Alter table Tc_Timecard_Day Alter Column Is_Venue_Meal_Paid bit
GO
Alter table Tc_Timecard_Day Alter Column Is_Wk_Tot_Include_Travel bit
GO
Alter table Tc_Timecard_Day Alter Column Job_100 decimal(5,2)
GO
Alter table Tc_Timecard_Day Alter Column Job_150 decimal(5,2)
GO
Alter table Tc_Timecard_Day Alter Column Job_200 decimal(5,2)
GO
Alter table Tc_Timecard_Day Alter Column Location_Id smallint
GO
Alter table Tc_Timecard_Day Alter Column Meal_Penalty_Id int
GO
Alter table Tc_Timecard_Day Alter Column MP_rule_name varchar(100)
GO
Alter table Tc_Timecard_Day Alter Column Night_Premium_Id int
GO
Alter table Tc_Timecard_Day Alter Column NP_rule_name varchar(100)
GO
Alter table Tc_Timecard_Day Alter Column Occupation_Id int
GO
Alter table Tc_Timecard_Day Alter Column Ot_Premium_Based_On decimal(6,4)
GO
Alter table Tc_Timecard_Day Alter Column Ot_Rule_Id SMALLINT
GO
Alter table Tc_Timecard_Day Alter Column OT_rule_name varchar(100)
GO
Alter table Tc_Timecard_Day Alter Column Paid_1X_Hours decimal(5,2)
GO
Alter table Tc_Timecard_Day Alter Column Paid_All_Hours decimal(5,2)
GO
Alter table Tc_Timecard_Day Alter Column Pay_Rate decimal(16,6)
GO
Alter table Tc_Timecard_Day Alter Column Project_Location_Id int
GO
Alter table Tc_Timecard_Day Alter Column Rv_Hours decimal(4,2)
GO
Alter table Tc_Timecard_Day Alter Column Rv_Hours_Override decimal(4,2)
GO
Alter table Tc_Timecard_Day Alter Column RV_rule_name varchar(100)
GO
Alter table Tc_Timecard_Day Alter Column Sag_Makeup_Ward_From_In decimal(9,2)
GO
Alter table Tc_Timecard_Day Alter Column Sag_Makeup_Ward_From_Out decimal(9,2)
GO
Alter table Tc_Timecard_Day Alter Column Sag_Makeup_Ward_To_In decimal(9,2)
GO
Alter table Tc_Timecard_Day Alter Column Sag_Makeup_Ward_To_Out decimal(9,2)
GO
Alter table Tc_Timecard_Day Alter Column Sag_Nude_Pay decimal(9,2)
GO
Alter table Tc_Timecard_Day Alter Column Sag_Smoke_Pay decimal(9,2)
GO
Alter table Tc_Timecard_Day Alter Column Sag_Stunt_Adj decimal(9,2)
GO
Alter table Tc_Timecard_Day Alter Column Sag_Wardrobe decimal(9,2)
GO
Alter table Tc_Timecard_Day Alter Column Sag_Wet_Pay decimal(9,2)
GO
Alter table Tc_Timecard_Day Alter Column Schedule_Occupation_Id int
GO
Alter table Tc_Timecard_Day Alter Column Sick_Or_Vacation varchar(10)
GO
Alter table Tc_Timecard_Day Alter Column Sick_Or_Vacation_Hrs decimal(9,2)
GO
Alter table Tc_Timecard_Day Alter Column Temp_Id bigint
GO
Alter table Tc_Timecard_Day Alter Column Timecard_Day_Id bigint NOT NULL
GO
Alter table Tc_Timecard_Day Alter Column Timecard_Header_Id bigint
GO
Alter table Tc_Timecard_Day Alter Column Tk1_Val varchar(20)
GO
Alter table Tc_Timecard_Day Alter Column Tk10_Val varchar(20)
GO
Alter table Tc_Timecard_Day Alter Column Tk2_Val varchar(20)
GO
Alter table Tc_Timecard_Day Alter Column Tk3_Val varchar(20)
GO
Alter table Tc_Timecard_Day Alter Column Tk4_Val varchar(20)
GO
Alter table Tc_Timecard_Day Alter Column Tk5_Val varchar(20)
GO
Alter table Tc_Timecard_Day Alter Column Tk6_Val varchar(20)
GO
Alter table Tc_Timecard_Day Alter Column Tk7_Val varchar(20)
GO
Alter table Tc_Timecard_Day Alter Column Tk8_Val varchar(20)
GO
Alter table Tc_Timecard_Day Alter Column Tk9_Val varchar(20)
GO
Alter table Tc_Timecard_Day Alter Column Travel_From_Arrive decimal(9,2)
GO
Alter table Tc_Timecard_Day Alter Column Travel_From_Leave decimal(9,2)
GO
Alter table Tc_Timecard_Day Alter Column Travel_To_Arrive decimal(9,2)
GO
Alter table Tc_Timecard_Day Alter Column Travel_To_Leave decimal(9,2)
GO
Alter table Tc_Timecard_Day Alter Column Unworked_Paid_Hrs decimal(9,2)
GO
Alter table Tc_Timecard_Day Alter Column Update_Count int
GO
Alter table Tc_Timecard_Day Alter Column Updated_By int
GO
Alter table Tc_Timecard_Day Alter Column Updated_On datetime
GO
Alter table Tc_Timecard_Day Alter Column Venue_Base_Maint_100 decimal(5,2)
GO
Alter table Tc_Timecard_Day Alter Column Venue_Base_Maint_150 decimal(5,2)
GO
Alter table Tc_Timecard_Day Alter Column Venue_Base_Maint_200 decimal(5,2)
GO
Alter table Tc_Timecard_Day Alter Column Venue_Construct_Hours decimal(5,2)
GO
Alter table Tc_Timecard_Day Alter Column Venue_Construct_Maint decimal(5,2)
GO
Alter table Tc_Timecard_Day Alter Column Venue_High_Hours decimal(5,2)
GO
Alter table Tc_Timecard_Day Alter Column Venue_High_Maint decimal(5,2)
GO
Alter table Tc_Timecard_Day Alter Column Venue_Loading_100 decimal(5,2)
GO
Alter table Tc_Timecard_Day Alter Column Venue_Loading_150 decimal(5,2)
GO
Alter table Tc_Timecard_Day Alter Column Venue_Loading_200 decimal(5,2)
GO
Alter table Tc_Timecard_Day Alter Column Venue_Rigging_Hours decimal(5,2)
GO
Alter table Tc_Timecard_Day Alter Column Venue_Rigging_Maint decimal(5,2)
GO
Alter table Tc_Timecard_Day Alter Column Work_Status varchar(30)
GO
Alter table Tc_Timecard_Day Alter Column Worked_1X_Hours decimal(5,2)
GO
Alter table Tc_Timecard_Day Alter Column Worked_All_Hours decimal(5,2)
GO
Alter table Tc_Timecard_Day_Row Alter Column Grid_Row int
GO
Alter table Tc_Timecard_Day_Row Alter Column Timecard_Day_Row_Id int NOT NULL
GO
Alter table Tc_Timecard_Deduction Alter Column Amount decimal(18,2)
GO
Alter table Tc_Timecard_Deduction Alter Column Amount_Calculated_On decimal(18,2)
GO
Alter table Tc_Timecard_Deduction Alter Column Calc_By varchar(5)
GO
Alter table Tc_Timecard_Deduction Alter Column Calc_Rate decimal(16,6)
GO
Alter table Tc_Timecard_Deduction Alter Column Client_Prod_Job_Num_Id int
GO
Alter table Tc_Timecard_Deduction Alter Column Created_On datetime
GO
Alter table Tc_Timecard_Deduction Alter Column Deduction_Date date
GO
Alter table Tc_Timecard_Deduction Alter Column Deduction_Type_Id int
GO
Alter table Tc_Timecard_Deduction Alter Column Eor_Employee_Deduction_Id int
GO
Alter table Tc_Timecard_Deduction Alter Column Eor_Employee_Garnishment_Id int
GO
Alter table Tc_Timecard_Deduction Alter Column Eor_Employee_Minor_Trust_Fund_Id int
GO
Alter table Tc_Timecard_Deduction Alter Column Is_Deleted bit
GO
Alter table Tc_Timecard_Deduction Alter Column Is_Not_Taken bit
GO
Alter table Tc_Timecard_Deduction Alter Column Is_One_Time_Deduction bit
GO
Alter table Tc_Timecard_Deduction Alter Column Is_Zero_Net bit
GO
Alter table Tc_Timecard_Deduction Alter Column Note varchar(255)
GO
Alter table Tc_Timecard_Deduction Alter Column Pr_Vendor_Id int
GO
Alter table Tc_Timecard_Deduction Alter Column Timecard_Deduction_Id bigint NOT NULL
GO
Alter table Tc_Timecard_Deduction Alter Column Timecard_Header_Id bigint
GO
Alter table Tc_Timecard_Deduction Alter Column Tk1_Val varchar(20)
GO
Alter table Tc_Timecard_Deduction Alter Column Tk10_Val varchar(20)
GO
Alter table Tc_Timecard_Deduction Alter Column Tk2_Val varchar(20)
GO
Alter table Tc_Timecard_Deduction Alter Column Tk3_Val varchar(20)
GO
Alter table Tc_Timecard_Deduction Alter Column Tk4_Val varchar(20)
GO
Alter table Tc_Timecard_Deduction Alter Column Tk5_Val varchar(20)
GO
Alter table Tc_Timecard_Deduction Alter Column Tk6_Val varchar(20)
GO
Alter table Tc_Timecard_Deduction Alter Column Tk7_Val varchar(20)
GO
Alter table Tc_Timecard_Deduction Alter Column Tk8_Val varchar(20)
GO
Alter table Tc_Timecard_Deduction Alter Column Tk9_Val varchar(20)
GO
Alter table Tc_Timecard_Deduction Alter Column Union_Contract_Deduction_Id int
GO
Alter table Tc_Timecard_Deduction Alter Column Update_Count int
GO
Alter table Tc_Timecard_Deduction Alter Column Updated_By int
GO
Alter table Tc_Timecard_Deduction Alter Column Updated_On datetime
GO
Alter table Tc_Timecard_Header Alter Column Batch_Id bigint
GO
Alter table Tc_Timecard_Header Alter Column Check_Memo varchar(45)
GO
Alter table Tc_Timecard_Header Alter Column Client_Prod_Job_Num_Id int
GO
Alter table Tc_Timecard_Header Alter Column Contract_Id int
GO
Alter table Tc_Timecard_Header Alter Column Created_By int
GO
Alter table Tc_Timecard_Header Alter Column Estimated_Gross decimal(20,2)
GO
Alter table Tc_Timecard_Header Alter Column Guarantee_Days smallint
GO
Alter table Tc_Timecard_Header Alter Column Guarantee_Hours decimal(5,2)
GO
Alter table Tc_Timecard_Header Alter Column Hire_Location_Id smallint
GO
Alter table Tc_Timecard_Header Alter Column Hourly_Ot_Rate decimal(16,6)
GO
Alter table Tc_Timecard_Header Alter Column Hourly_Pay_Rate decimal(16,6)
GO
Alter table Tc_Timecard_Header Alter Column Is_Allow_Partial_Work_Week bit
GO
Alter table Tc_Timecard_Header Alter Column Is_Calc_Error bit
GO
Alter table Tc_Timecard_Header Alter Column Is_Cfwt_Exempt bit
GO
Alter table Tc_Timecard_Header Alter Column Is_Deductions_Calced bit
GO
Alter table Tc_Timecard_Header Alter Column Is_Deleted bit
GO
Alter table Tc_Timecard_Header Alter Column Is_Flagged bit
GO
Alter table Tc_Timecard_Header Alter Column Is_Fringes_Calced bit
GO
Alter table Tc_Timecard_Header Alter Column Is_New_Commercial bit
GO
Alter table Tc_Timecard_Header Alter Column Is_No_Pension bit
GO
Alter table Tc_Timecard_Header Alter Column Is_Override_Consec_Days bit
GO
Alter table Tc_Timecard_Header Alter Column Is_Pay_Premium_Ot bit
GO
Alter table Tc_Timecard_Header Alter Column Is_Payout_Holiday bit
GO
Alter table Tc_Timecard_Header Alter Column Is_Payout_Ot_Only bit
GO
Alter table Tc_Timecard_Header Alter Column Is_Payout_St_Only bit
GO
Alter table Tc_Timecard_Header Alter Column Is_Payout_Vacation bit
GO
Alter table Tc_Timecard_Header Alter Column Is_Sick_Time_Accrual bit
GO
Alter table Tc_Timecard_Header Alter Column Location_Id smallint
GO
Alter table Tc_Timecard_Header Alter Column Min_Call_Hrs decimal(5,2)
GO
Alter table Tc_Timecard_Header Alter Column Occupation_Id int
GO
Alter table Tc_Timecard_Header Alter Column Ot_Premium_Based_On decimal(6,4)
GO
Alter table Tc_Timecard_Header Alter Column Pay_Freq varchar(10)
GO
Alter table Tc_Timecard_Header Alter Column Pay_Rate decimal(16,6)
GO
Alter table Tc_Timecard_Header Alter Column Pay_Sheet_Id bigint
GO
Alter table Tc_Timecard_Header Alter Column Prev_Timecard_Type_Id tinyint
GO
Alter table Tc_Timecard_Header Alter Column Prior_Period_Work_Days int
GO
Alter table Tc_Timecard_Header Alter Column Project_Employee_Id int
GO
Alter table Tc_Timecard_Header Alter Column Project_Location_Id int
GO
Alter table Tc_Timecard_Header Alter Column Rate_Units varchar(3)
GO
Alter table Tc_Timecard_Header Alter Column Resident_Geocode varchar(40)
GO
Alter table Tc_Timecard_Header Alter Column Start_Of_Week date
GO
Alter table Tc_Timecard_Header Alter Column Temp_Id bigint
GO
Alter table Tc_Timecard_Header Alter Column Timecard_Header_Adjusted_From_Id bigint
GO
Alter table Tc_Timecard_Header Alter Column Timecard_Header_Id bigint NOT NULL
GO
Alter table Tc_Timecard_Header Alter Column Timecard_Type_Id tinyint
GO
Alter table Tc_Timecard_Header Alter Column Total_Expenses decimal(20,2)
GO
Alter table Tc_Timecard_Header Alter Column Total_Gross decimal(20,2)
GO
Alter table Tc_Timecard_Header Alter Column Total_Otherpay decimal(20,2)
GO
Alter table Tc_Timecard_Header Alter Column Union_Local_Id int
GO
Alter table Tc_Timecard_Header Alter Column Update_Count int
GO
Alter table Tc_Timecard_Header Alter Column Updated_By int
GO
Alter table Tc_Timecard_Header Alter Column Updated_On datetime
GO
Alter table Tc_Timecard_Header Alter Column Voucher_Number varchar(15)
GO
Alter table Tc_Timecard_Header Alter Column Work_Period_A int
GO
Alter table Tc_Timecard_Header Alter Column Work_Period_Bw int
GO
Alter table Tc_Timecard_Header Alter Column Work_Period_D int
GO
Alter table Tc_Timecard_Header Alter Column Work_Period_M int
GO
Alter table Tc_Timecard_Header Alter Column Work_Period_Q int
GO
Alter table Tc_Timecard_Header Alter Column Work_Period_Sa int
GO
Alter table Tc_Timecard_Header Alter Column Work_Period_Sm int
GO
Alter table Tc_Timecard_Header Alter Column Work_Period_W int
GO
Alter table Tc_Timecard_Msgs Alter Column Batch_Id bigint
GO
Alter table Tc_Timecard_Msgs Alter Column Compute_Msg varchar(255)
GO
Alter table Tc_Timecard_Msgs Alter Column Created_On datetime
GO
Alter table Tc_Timecard_Msgs Alter Column Is_Deleted smallint
GO
Alter table Tc_Timecard_Msgs Alter Column Message_Id bigint
GO
Alter table Tc_Timecard_Msgs Alter Column Process_Type varchar(10)
GO
Alter table Tc_Timecard_Msgs Alter Column Severity varchar(3)
GO
Alter table Tc_Timecard_Msgs Alter Column SSN varchar(10)
GO
Alter table Tc_Timecard_Msgs Alter Column Timecard_Header_Id BIGINT
GO
Alter table Tc_Timecard_Msgs Alter Column Updated_By INT
GO
Alter table Tc_Timecard_Punch Alter Column Card_Number varchar(25)
GO
Alter table Tc_Timecard_Punch Alter Column Client_Id int
GO
Alter table Tc_Timecard_Punch Alter Column Is_Deleted smallint
GO
Alter table Tc_Timecard_Punch Alter Column Is_Processed bit
GO
Alter table Tc_Timecard_Punch Alter Column Project_Employee_Id int
GO
Alter table Tc_Timecard_Punch Alter Column Punch_Date date
GO
Alter table Tc_Timecard_Punch Alter Column Punch_Datetime datetime
GO
Alter table Tc_Timecard_Punch Alter Column Punch_Source varchar(5)
GO
Alter table Tc_Timecard_Punch Alter Column Punch_Time decimal(9,2)
GO
Alter table Tc_Timecard_Punch Alter Column Punch_Type varchar(5)
GO
Alter table Tc_Timecard_Punch Alter Column Timecard_Punch_Id bigint
GO
Alter table Tc_Timecard_Punch Alter Column Updated_On datetime
GO
Alter table Tc_Timecard_Type Alter Column Created_By int
GO
Alter table Tc_Timecard_Type Alter Column Created_On datetime
GO
Alter table Tc_Timecard_Type Alter Column Is_Deleted bit
GO
Alter table Tc_Timecard_Type Alter Column Timecard_Type varchar(5)
GO
Alter table Tc_Timecard_Type Alter Column Timecard_Type_Id tinyint
GO
Alter table Tc_Timecard_Type Alter Column Updated_By int
GO
Alter table Tc_Timecard_Type Alter Column Updated_On datetime
GO
ALTER TABLE dbo.Tc_Timecard_Deduction ALTER COLUMN Batch_Deduction_Id SMALLINT
GO
ALTER TABLE Pr_Tax_Non_Symmetry ALTER COLUMN Eor_Id TINYINT
GO
Alter table Pr_Tax_Limits Alter Column Tax_Type_Id INT
GO
Alter table Pr_Tax_Limits Alter Column City_Tax_Type_Id INT
GO
--Alter table Ps_Deduction Alter Column Is_Void BIT
--GO
--ALTER TABLE Ps_Deduction ADD CONSTRAINT DF_Ps_Deduction_Is_Void DEFAULT 0 FOR Is_Void
--GO
--UPDATE dbo.ps_deduction
--SET is_void=ISNULL(is_void,0)

Alter table Eo_Eor_Employee_Garnishment Alter Column Employee_Ganishment_Description VARCHAR(255)
GO