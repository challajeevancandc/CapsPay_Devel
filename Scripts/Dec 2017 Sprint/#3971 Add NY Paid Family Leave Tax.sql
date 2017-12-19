INSERT INTO CapsPay.Pr_Tax_Type
        ( Tax_Type ,
          Description ,
          Symmetry_Id ,
          Overhead_Type ,
          Overhead_Type_Cc ,
          Overhead_Type_Uf ,
          State ,
          Is_Employer ,
          Is_Fed ,
          Is_State ,
          Is_Local ,
          Is_Symmetry ,
          Is_Rate_Available ,
          Is_Exclude_Billing ,
          Is_Exclude_Eor ,
          Sort_Order ,
          Rev_Gl_Acct ,
          Exp_Gl_Acct ,
          Lia_Gl_Acct ,
          Mastertax_Code ,
          Wage_Base_Type ,
          Is_Deleted ,
          Update_Count ,
          Created_On ,
          Updated_On ,
          Updated_By
        )
VALUES  ( '36-000-0000-FLI-000' , -- Tax_Type - varchar(50)
          'NY Paid Family Leave' , -- Description - varchar(255)
          -1, -- Symmetry_Id - bigint
          'SUI' , -- Overhead_Type - varchar(10)
          'SUI' , -- Overhead_Type_Cc - varchar(10)
          'SUI' , -- Overhead_Type_Uf - varchar(10)
          'NY' , -- State - varchar(2)
          1 , -- Is_Employer - bit
          0 , -- Is_Fed - bit
          1 , -- Is_State - bit
          0 , -- Is_Local - bit
          0 , -- Is_Symmetry - bit
          0 , -- Is_Rate_Available - bit
          0 , -- Is_Exclude_Billing - bit
          0 , -- Is_Exclude_Eor - bit
          330 , -- Sort_Order - smallint
          '4270-00-00' , -- Rev_Gl_Acct - varchar(30)
          '5610-00-00' , -- Exp_Gl_Acct - varchar(30)
          '2470-NY-00' , -- Lia_Gl_Acct - varchar(30)
          'NYNYFLI' , -- Mastertax_Code - varchar(30)
          'Y' , -- Wage_Base_Type - varchar(2)
          0 , -- Is_Deleted - bit
          0 , -- Update_Count - int
          GETDATE() , -- Created_On - datetime
          GETDATE() , -- Updated_On - datetime
          6736  -- Updated_By - int
        )