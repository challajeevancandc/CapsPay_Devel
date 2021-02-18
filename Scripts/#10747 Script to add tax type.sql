IF NOT EXISTS ( SELECT 1
			FROM CapsPay.Pr_Tax_Type
			WHERE Tax_Type = '23-000-0000-ER_SUTA_SC-061'
				AND Description = 'Maine Unemployment Program Administrative Fund (UPAF)'
				AND Is_Deleted = 0 )
BEGIN
DECLARE @max_symmetry_id INT=(SELECT MAX(symmetry_id)
        FROM   CapsPay.Pr_Tax_Type)
  INSERT [CapsPay].[Pr_Tax_Type]
  (
    [Tax_Type],
    [Description],
    [Symmetry_Id],
    [Overhead_Type],
    [Overhead_Type_Cc],
    [Overhead_Type_Uf],
    [State],
    [Is_Employer],
    [Is_Fed],
    [Is_State],
    [Is_Local],
    [Is_Symmetry],
    [Is_Rate_Available],
    [Is_Exclude_Billing],
    [Is_Exclude_Eor],
    [Sort_Order],
    [Rev_Gl_Acct],
    [Exp_Gl_Acct],
    [Lia_Gl_Acct],
    [Mastertax_Code],
    [Wage_Base_Type],
    [Is_Deleted],
    [Update_Count],
    [Created_On],
    [Updated_On],
    [Updated_By]
  )
  VALUES
  ('23-000-0000-ER_SUTA_SC-061',
   'Maine Unemployment Program Administrative Fund (UPAF)',
   @max_symmetry_id+1,
   'SUI',
   'SUI',
   'SUI',
   'ME',
   1,
   0,
   1,
   0,
   1,
   1,
   0,
   0,
   330,
   '4270-00-00',
   '5610-00-00',
   '2470-ME-10',
   'MEUPAF',
   'Y',
   0,
   0,
   GETDATE(),
   GETDATE(),
   15201);
END;