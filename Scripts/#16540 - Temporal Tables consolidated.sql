DROP TABLE IF EXISTS #temporal_tables;
CREATE TABLE #temporal_tables
(
    id INT IDENTITY(1, 1),
    name VARCHAR(300)
);

INSERT INTO #temporal_tables
(
    name
)
VALUES
('Aa_Bank'),
('Aa_Bank_Info'),
('Aa_Employee_Type'),
('Aa_Eor'),
('Aa_Eor_State'),
('Aa_Eor_Status'),
('Aa_Eor_Sui'),
('Aa_Sequence'),
('Aa_Signatory'),
('API_URLs'),
('As_Day_Type_Code'),
('As_Expense_Assignment'),
('As_Expense_Definition'),
('As_Expense_Scale_Rate'),
('As_Other_Pay_Assignment'),
('As_Other_Pay_Definition'),
('As_Other_Pay_Scale_Rate'),
('Ax_Agent'),
('Ax_Disk_Format'),
('Ax_Office'),
('Ax_Product_Line'),
('Ax_Sales_Person'),
('Ax_Union_Holiday'),
('Ax_Union_Local'),
('Ax_Work_Comp_Def'),
('Cc_Acct_Type'),
('Cc_Benefit_Group'),
('Cc_Cat_Type'),
('Cc_Cost_Code'),
('Cc_Cost_Group'),
('Cc_Cost_Group_Detail'),
('Cc_Cost_Group_Overhead'),
('Cc_Overhead_Type'),
('Cf_Fee_Class'),
('Cf_Fee_Gl'),
('Cf_Fee_Type'),
('Cf_Fee_Wcomp'),
('Cf_Wc_Code'),
('Cf_Wc_Cost'),
('Cf_Wc_Department_Type'),
('Cf_Wc_Group'),
('Cf_Wc_State'),
('Cf_Wc_Type'),
('Cl_Benefit_Project_Mapping'),
('Cl_Benefit_Sub_Project_Mapping'),
('Cl_Budget_Type'),
('Cl_Client_Bank'),
('Cl_Client_Benefit_Grp'),
('Cl_Client_Billing_Pool'),
('Cl_Client_Coi'),
('Cl_Client_Coordinators'),
('Cl_Client_Costcode_Mapping'),
('Cl_Client_Fee'),
('Cl_Client_Fee_Loc'),
('Cl_Client_Ot_Prem_Mult'),
('Cl_Client_Prod_Job_Num'),
('Cl_Client_Rebates'),
('Cl_Client_Salesperson'),
('Cl_Client_Sick_Time_Pool'),
('Cl_Client_Sui'),
('Cl_Client_Training_Trust_Limit_Met'),
('Cl_Client_Type'),
('Cl_Client_Venue_Load_Detail'),
('Cl_Department'),
('Cl_Project_Category'),
('Cl_Project_Payfreq_Override'),
('Cl_Project_Show'),
('Cl_Project_Special_Rule'),
('Eo_Eor_Employee_Client'),
('Eo_Eor_Employee_Client_Rehire'),
('Eo_Eor_Employee_Garnishment_Credit'),
('Eo_Eor_Employee_Head_Tax_Opt_Out'),
('Eo_Eor_Employee_Minor_Trust_Fund_Credit'),
('Fr_Fringe_Line'),
('Fr_Fringe_Line_Detail'),
('Fr_Fringe_Mapping'),
('Fr_Fringe_Rule'),
('Fr_Fringe_Rule_Assignment'),
('Fr_Fringe_Type'),
('Hg_Change_Of_Day_Rule'),
('Hg_Change_Of_Day_Rule_Assignment'),
('Hg_Change_Of_Day_Rule_Detail'),
('Hg_Consec_Day_Pay_Band'),
('Hg_Consec_Day_Pay_Band_Detail'),
('Hg_Consec_Day_Rule'),
('Hg_Consec_Day_Rule_Assignment'),
('Hg_Consec_Day_Rule_Detail'),
('Hg_Contract'),
('Hg_Contract_Hire_Location'),
('Hg_Contract_Type'),
('Hg_Contract_Work_Location'),
('Hg_Meal_Penalty'),
('Hg_Meal_Penalty_Assignment'),
('Hg_Meal_Penalty_Detail'),
('Hg_Meal_Penalty_Meal'),
('Hg_Min_Call_Assignment'),
('Hg_Night_Premium'),
('Hg_Night_Premium_Assignment'),
('Hg_Night_Premium_Detail'),
('Hg_Ot_Rule'),
('Hg_Ot_Rule_Assignment'),
('Hg_Ot_Rule_Detail'),
('Hg_Ot_Rule_Header'),
('Hg_Ot_Rule_Multiplier'),
('Hg_Ot_Rule_Multiplier_Detail'),
('Hg_Prod_Fee_Assignment'),
('Hg_Rest_Violation_Rule'),
('Hg_Rest_Violation_Rule_Assignment'),
('Hg_Rest_Violation_Rule_Detail'),
('Hg_Rule_Long_Day'),
('Hg_Rule_Long_Day_Detail'),
('Hg_Scale_Rate'),
('Hg_Schedule'),
--('Hg_Schedule_Occupation'),
('Hg_Spread_Of_Hours_Rule'),
('Hg_Spread_Of_Hours_Rule_Header'),
('Hg_State_Min_Wage'),
('Hg_Union_Contract'),
('Hg_Union_Contract_Benefit_Group'),
('Hg_Union_Contract_Deduction'),
('Mpiphp_Qualifying_Period'),
('Office_Bank_Mapping'),
('Payroll_Source'),
('Pr_Deduction_Class'),
('Pr_Deduction_Limit'),
('Pr_Futa_Credit_Reduction'),
('Pr_Futa_Credit_Reduction_Billing'),
('Pr_Gl_Acct'),
('Pr_Pay_Type'),
('Pr_Pay_Type_Fee_Class'),
('Pr_Tax_Limits'),
('Pr_Tax_Non_Symmetry'),
('Pr_Tax_Non_Symmetry_Client'),
('Pr_Tax_Non_Symmetry_Employee_Type'),
('Cf_Wc_Occ_Code_Department_Mapping'),
('Cl_Project_Batch_Fee'),
('Em_Project_Employee_Expense'),
('File_Formats'),
('Pa_Batch_Deduction'),
('Pa_Batch_Expense_Costcode_Mapping'),
('Pa_Batch_Gross_Costcode_Mapping'),
('Pa_Batch_Other_Pay_Costcode_Mapping'),
('Ax_Work_Comp_Mapping'),
('Cl_Project_Benefit_Grp'),
('Em_Occupation'),
('Eo_Eor_Employee_Deduction'),
('Rp_Report_Category'),
('Rp_Report_Column'),
('Rp_Report_Securable'),
('Schedule_Days'),
('Schedule_Interval_Mapping'),
('Schedule_Intervals'),
('Schedule_Jobs'),
('User_Preference_Page_View'),
('Em_Employee'),
('Em_Project_Employee'),
('Pr_Tax_Non_Symmetry_Location'),
('Pr_Tax_Payment'),
('Pr_Tax_States'),
('Pr_Tax_States_Non_Res_Cert'),
('Pr_Tax_Type'),
('Pr_Tax_Type_Rate'),
('Pr_Vendor'),
('Pr_W2_Code'),
('Sag_Xml_Contract_Type'),
('Su_Hire_Location'),
('Su_Holiday_Date'),
('Su_Holiday_Def'),
('Su_Location'),
('Su_Lookup'),
('Su_Minor_Trust'),
('Su_Paytype_Mapping'),
('Su_Tax_Rate'),
('Su_Tracking_Key_Set'),
('Su_Work_Status'),
('Su_Work_Zone'),
('Sys_Iso_Country'),
('Sys_Printer'),
('Sys_Security_Department'),
('Sys_Security_Question'),
('Sys_Security_Role'),
('Sys_Security_Role_Securable'),
('Sys_Security_Securable'),
('Sys_Security_Securable_API_URL'),
('Sys_Security_Titles'),
('Sys_Security_User_Role'),
('Sys_System_Status'),
('Tc_Timecard_Punch'),
('Tc_Timecard_Type'),
( N'Eo_Eor_Employee_Emergency_Contact' ),
( N'Eo_Eor_Employee_Minor_Trust_Fund' ),
( N'Eo_Eor_Loan_Out_Corp' ),
( N'Eo_Eor_Loan_Out_Corp_State' ),
( N'Pr_Tax_Non_Symmetry_Citizen_Status' ),
( N'Symmetry_Taxes_State_Parms' ),
( N'Symmetry_Taxes_Tax_Info' ),
( N'Symmetry_Taxes_Tax_Locals' ),
( N'Symmetry_Taxes_Version' )



DECLARE @total_count INT =
        (
            SELECT COUNT(*)FROM #temporal_tables
        );
DECLARE @i INT = 1;
DECLARE @name VARCHAR(300);
DECLARE @sql NVARCHAR(MAX);


BEGIN TRY	
    BEGIN TRAN temp;

    WHILE (@i <= @total_count)
    BEGIN

        SELECT @name = name
        FROM #temporal_tables
        WHERE id = @i;

        SET @sql = N'ALTER TABLE CapsPay.' + @name + N' ADD Valid_From DATETIME2';
        EXEC sp_executesql @sql;

        SET @sql = N'ALTER TABLE CapsPay.' + @name + N' ADD Valid_To DATETIME2';
        EXEC sp_executesql @sql;

        SET @sql
            = N'UPDATE CapsPay.' + @name
              + N' SET Valid_From = ''19000101 00:00:00.0000000'', Valid_To = ''99991231 23:59:59.9999999''';
        EXEC sp_executesql @sql;

        SET @sql = N'ALTER TABLE CapsPay.' + @name + N' ALTER COLUMN Valid_From DATETIME2 NOT NULL';
        EXEC sp_executesql @sql;

        SET @sql = N'ALTER TABLE CapsPay.' + @name + N' ALTER COLUMN Valid_To DATETIME2 NOT NULL';
        EXEC sp_executesql @sql;

        SET @sql = N'ALTER TABLE CapsPay.' + @name + N' ADD PERIOD FOR SYSTEM_TIME(Valid_From, Valid_To)';
        EXEC sp_executesql @sql;

        SET @sql
            = N'ALTER TABLE CapsPay.' + @name + N' SET (SYSTEM_VERSIONING = ON (HISTORY_TABLE=HIST.' + @name
              + N', DATA_CONSISTENCY_CHECK=ON))';
        EXEC sp_executesql @sql;

        SET @i = @i + 1;
    END;

    COMMIT TRAN temp;
END TRY
BEGIN CATCH
    ROLLBACK TRAN temp;
    THROW;
END CATCH;
