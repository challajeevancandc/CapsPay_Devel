IF NOT EXISTS ( SELECT 1
			FROM CapsPay.Pr_Tax_Type
			WHERE Tax_Type = '30-000-0000-SIT-CORP'
				AND Description = 'MT Corp Tax'
				AND Is_Deleted = 0 )
BEGIN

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
  (N'30-000-0000-SIT-CORP',
   N'MT Corp Tax',
   -1,
   N'OTHER',
   N'OTHER',
   N'OTHER',
   N'MT',
   0,
   0,
   1,
   0,
   0,
   0,
   1,
   0,
   330,
   N'4270-00-00',
   N'5690-00-00',
   N'2460-MT-10',
   N'MTCORP',
   NULL,
   0,
   0,
   GETDATE(),
   GETDATE(),
   707);
END;