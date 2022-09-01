SET Nocount ON;
SET TRANSACTION Isolation Level READ Uncommitted;

DECLARE @tax_type_to_copy VARCHAR(50) = '13-000-0000-SIT-CORP', @new_tax_type VARCHAR(50) ='22-000-0000-SIT-CORP';
DECLARE @new_tax_description VARCHAR(255)= 'LA Corp Tax', @tax_state VARCHAR(2) = 'LA', @tax_effective_date DATE = '2022-01-01';
DECLARE @lia_gl_code VARCHAR(20) = '2460-LA-10', @mastertax_code VARCHAR(20) =  'LACORP', @tax_rate decimal(16, 6) = 0.000;
DECLARE @user_id INT = 707;
DECLARE @new_tax_id BIGINT, @tax_type_id BIGINT, @tax_non_symmetry_id SMALLINT, @employee_type_id INT = 2, @copy_tax_type_id INT, @tax_non_symmetry_employee_type_id SMALLINT;

/*
SELECT * FROM capspay.pr_tax_type where is_deleted = 0 order by 1 desc;
SELECT * FROM capspay.pr_tax_type where tax_type = '22-000-0000-SIT-CORP';
select * from [CapsPay].[Pr_Tax_Non_Symmetry]  where is_deleted = 0 order by 1 desc;
select * from [CapsPay].[Pr_Tax_Non_Symmetry]  where is_deleted = 0 and tax_type_id = 13258;

Ticket #14169 - Louisiana Corp Tax

01/01/2022, Louisiana requires withholding on payments made to loan out companies and independent contractors.

Adding rows to tables:
1.)  [CapsPay].[Pr_Tax_Type]
2.)  [CapsPay].[Pr_Tax_Non_Symmetry]
3.)  [CapsPay].[Pr_Tax_Non_Symmetry_Employee_Type]


TEST: to see what records exist:  using Georgia corp tax.  GA corp tax is on all loan-outs working in GA.

Note: setting up Louisiana corp tax to behave the same way as Georgia corp tax.

select tt.*, sym.* , et.*
from [CapsPay].[Pr_Tax_Type] tt
left join [CapsPay].[Pr_Tax_Non_Symmetry] sym
on sym.Tax_Type_Id = tt.Tax_Type_Id
and sym.is_deleted = 0
and tt.is_deleted = 0
and tt.Description like '%corp%'
and (tt.is_state = 1 and tt.state IN ('GA', 'LA'))
left join [CapsPay].[Pr_Tax_Non_Symmetry_Employee_Type] et
on sym.tax_non_symmetry_id = et.tax_non_symmetry_id
and et.is_deleted = 0
where (tt.is_state = 1 and tt.state IN ('GA', 'LA') and tt.is_employer=0) and tt.Description like '%corp%'
select top 5 * from capspay.pr_tax_type where is_deleted = 0 and description like '%corp%' order by 1 desc;
select * from [CapsPay].[Pr_Tax_Non_Symmetry] where is_deleted = 0 order by 1 desc;


*/


IF EXISTS(SELECT 1 FROM Capspay.Pr_Tax_Type WHERE is_deleted = 0 AND tax_type = @new_tax_type)
BEGIN
	PRINT CONCAT('Not adding: tax_type already exists in CapsPay.Pr_Tax_Type: ', @new_tax_type);
END
ELSE
BEGIN
	INSERT INTO [CapsPay].[Pr_Tax_Type]
			   ([Tax_Type]
			   ,[Description]
			   ,[Symmetry_Id]
			   ,[Overhead_Type]
			   ,[Overhead_Type_Cc]
			   ,[Overhead_Type_Uf]
			   ,[State]
			   ,[Is_Employer]
			   ,[Is_Fed]
			   ,[Is_State]
			   ,[Is_Local]
			   ,[Is_Symmetry]
			   ,[Is_Rate_Available]
			   ,[Is_Exclude_Billing]
			   ,[Is_Exclude_Eor]
			   ,[Sort_Order]
			   ,[Rev_Gl_Acct]
			   ,[Exp_Gl_Acct]
			   ,[Lia_Gl_Acct]
			   ,[Mastertax_Code]
			   ,[Wage_Base_Type]
			   ,[Is_Deleted]
			   ,[Update_Count]
			   ,[Created_On]
			   ,[Updated_On]
			   ,[Updated_By])
	SELECT
				@new_tax_type AS [Tax_Type]
			   ,@new_tax_description AS [Description]
			   ,[Symmetry_Id]
			   ,[Overhead_Type]
			   ,[Overhead_Type_Cc]
			   ,[Overhead_Type_Uf]
			   ,@tax_state AS [State]
			   ,[Is_Employer]
			   ,[Is_Fed]
			   ,[Is_State]
			   ,[Is_Local]
			   ,[Is_Symmetry]
			   ,[Is_Rate_Available]
			   ,[Is_Exclude_Billing]
			   ,[Is_Exclude_Eor]
			   ,[Sort_Order]
			   ,[Rev_Gl_Acct]
			   ,[Exp_Gl_Acct]
			   ,@lia_gl_code AS [Lia_Gl_Acct]
			   ,@mastertax_code AS [Mastertax_Code]
			   ,[Wage_Base_Type]
			   ,[Is_Deleted]
			   ,0 as [Update_Count]
			   ,GETDATE() AS [Created_On]
			   ,GETDATE() AS [Updated_On]
			   ,@user_id AS [Updated_By]
	FROM capspay.Pr_Tax_Type where tax_type = @tax_type_to_copy AND is_deleted = 0;
	SET @new_tax_id = SCOPE_IDENTITY();

END

	SELECT @tax_type_id = tax_type_id FROM [CapsPay].[Pr_Tax_Type] WHERE  is_deleted = 0 AND tax_type = @new_tax_type;
	SELECT @new_tax_id = tax_non_symmetry_id FROM [CapsPay].[Pr_Tax_Non_Symmetry] WHERE is_deleted = 0 AND tax_type_id = @tax_type_id;

	SELECT @copy_tax_type_id = tax_type_id FROM [CapsPay].[Pr_Tax_Type] WHERE is_deleted = 0 AND tax_type = @tax_type_to_copy;
	PRINT CONCAT('attempting to add tax_type_id = ', @tax_type_id);

	IF (@new_tax_id IS NULL AND @copy_tax_type_id IS NOT NULL)
	BEGIN
	PRINT CONCAT ('INSERT INTO [CapsPay].[Pr_Tax_Non_Symmetry]', ISNULL(@new_tax_id, -1) );
	INSERT INTO [CapsPay].[Pr_Tax_Non_Symmetry]
			   ([Tax_Type_Id]
			   ,[Tax_Type_To_Replace_Id]
			   ,[Eor_Id]
			   ,[Is_All_Employee_Types_Except_Corps]
			   ,[Employee_Type_Id]
			   ,[Effective_Date]
			   ,[Calc_On]
			   ,[Calc_By]
			   ,[Is_Flat]
			   ,[Is_Eor_Tax]
			   ,[Is_Billing_Tax]
			   ,[Is_Exclude_Client]
			   ,[Tax_Rate]
			   ,[Wage_Min_D]
			   ,[Wage_Min_W]
			   ,[Wage_Min_Bw]
			   ,[Wage_Min_Sm]
			   ,[Wage_Min_M]
			   ,[Wage_Min_Q]
			   ,[Wage_Min_Sa]
			   ,[Wage_Min_A]
			   ,[Wage_Base_D]
			   ,[Wage_Base_W]
			   ,[Wage_Base_Bw]
			   ,[Wage_Base_Sm]
			   ,[Wage_Base_M]
			   ,[Wage_Base_Q]
			   ,[Wage_Base_Sa]
			   ,[Wage_Base_A]
			   ,[Is_Based_On_Location]
			   ,[Is_Credit_Fwt]
			   ,[Is_Replace_Other_Local_Tax]
			   ,[Country]
			   ,[State]
			   ,[Wcomp_Type_Code]
			   ,[Exclude_Wcomp_Type_Code]
			   ,[Is_Active]
			   ,[Is_Deleted]
			   ,[Update_Count]
			   ,[Updated_On]
			   ,[Updated_By]
			   ,[Is_Head_Tax]
			   ,[Is_Allow_EOR_Opt_Out]
			   ,[is_based_on_worked_hours]
			   ,[Flat_Cap_D]
			   ,[Flat_Cap_W]
			   ,[Flat_Cap_Bw]
			   ,[Flat_Cap_Sm]
			   ,[Flat_Cap_M]
			   ,[Flat_Cap_Q]
			   ,[Flat_Cap_Sa]
			   ,[Flat_Cap_A]
			   ,[Is_Tax_Relief]
			   ,[Tax_Relief_Effective_Date]
			   ,[Tax_Relief_Rate])
	SELECT
				@tax_type_id AS [Tax_Type_Id]
			   ,[Tax_Type_To_Replace_Id]
			   ,NULL AS [Eor_Id]
			   ,[Is_All_Employee_Types_Except_Corps]
			   ,[Employee_Type_Id]
			   ,@tax_effective_date AS[Effective_Date]
			   ,[Calc_On]
			   ,[Calc_By]
			   ,[Is_Flat]
			   ,[Is_Eor_Tax]
			   ,[Is_Billing_Tax]
			   ,[Is_Exclude_Client]
			   ,@tax_rate AS [Tax_Rate]
			   ,[Wage_Min_D]
			   ,[Wage_Min_W]
			   ,[Wage_Min_Bw]
			   ,[Wage_Min_Sm]
			   ,[Wage_Min_M]
			   ,[Wage_Min_Q]
			   ,[Wage_Min_Sa]
			   ,[Wage_Min_A]
			   ,[Wage_Base_D]
			   ,[Wage_Base_W]
			   ,[Wage_Base_Bw]
			   ,[Wage_Base_Sm]
			   ,[Wage_Base_M]
			   ,[Wage_Base_Q]
			   ,[Wage_Base_Sa]
			   ,[Wage_Base_A]
			   ,[Is_Based_On_Location]
			   ,[Is_Credit_Fwt]
			   ,[Is_Replace_Other_Local_Tax]
			   ,[Country]
			   ,@tax_state AS [State]
			   ,[Wcomp_Type_Code]
			   ,[Exclude_Wcomp_Type_Code]
			   ,[Is_Active]
			   ,[Is_Deleted]
			   ,0 AS [Update_Count]
			   ,GETDATE() AS [Updated_On]
			   ,@user_id AS [Updated_By]
			   ,[Is_Head_Tax]
			   ,[Is_Allow_EOR_Opt_Out]
			   ,[is_based_on_worked_hours]
			   ,[Flat_Cap_D]
			   ,[Flat_Cap_W]
			   ,[Flat_Cap_Bw]
			   ,[Flat_Cap_Sm]
			   ,[Flat_Cap_M]
			   ,[Flat_Cap_Q]
			   ,[Flat_Cap_Sa]
			   ,[Flat_Cap_A]
			   ,[Is_Tax_Relief]
			   ,[Tax_Relief_Effective_Date]
			   ,[Tax_Relief_Rate]
			   FROM capspay.Pr_Tax_Non_Symmetry WHERE Tax_Type_Id = @copy_tax_type_id and Is_Deleted = 0;
			SET @tax_non_symmetry_id = SCOPE_IDENTITY();
		END
		ELSE
		BEGIN
			IF (@new_tax_id IS NOT NULL)
				PRINT CONCAT('Not adding to [CapsPay].[Pr_Tax_Non_Symmetry], already exists', ISNULL(@new_tax_id, -1));
			IF (@copy_tax_type_id IS NULL)
				PRINT CONCAT('Not adding to [CapsPay].[Pr_Tax_Non_Symmetry], cannot find ', ISNULL(@copy_tax_type_id, -1));
		END 
		SELECT @tax_non_symmetry_id = tax_non_symmetry_id FROM [CapsPay].[Pr_Tax_Non_Symmetry] WHERE is_deleted = 0 AND tax_type_id = @tax_type_id;
		SELECT @tax_non_symmetry_employee_type_id = tax_non_symmetry_employee_type_id FROM [CapsPay].[Pr_Tax_Non_Symmetry_Employee_Type] WHERE is_deleted = 0 AND tax_non_symmetry_id = @tax_non_symmetry_id;
		PRINT CONCAT('pr_tax_non_symmetry_employee_type: ', ISNULL(@tax_non_symmetry_id, -1) , ', ', ISNULL(@tax_non_symmetry_employee_type_id, -1));
		IF @tax_non_symmetry_id IS NOT NULL AND @tax_non_symmetry_employee_type_id IS NULL
		BEGIN
		PRINT CONCAT ('INSERT INTO [CapsPay].[Pr_Tax_Non_Symmetry_Employee_Type]', ISNULL(@tax_non_symmetry_id, -1) , ', ', ISNULL(@tax_non_symmetry_employee_type_id, -1));
		INSERT INTO [CapsPay].[Pr_Tax_Non_Symmetry_Employee_Type]
				   ([Tax_Non_Symmetry_Id]
				   ,[Employee_Type_Id]
				   ,[Is_Deleted]
				   ,[Update_Count]
				   ,[Updated_On]
				   ,[Updated_By])
		SELECT	@tax_non_symmetry_id AS [Tax_Non_Symmetry_Id]
				   ,@employee_type_id AS [Employee_Type_Id]
				   ,0 AS [Is_Deleted]
				   ,0 AS [Update_Count]
				   ,GETDATE() AS [Updated_On]
				   ,@user_id AS [Updated_By]
		END
		ELSE
			PRINT CONCAT('Not adding to [CapsPay].[Pr_Tax_Non_Symmetry_Employee_Type], already exists: ', ISNULL(@tax_non_symmetry_id, -1) , ', ', ISNULL(@tax_non_symmetry_employee_type_id, -1));


