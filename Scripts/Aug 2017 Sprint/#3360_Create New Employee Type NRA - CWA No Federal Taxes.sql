INSERT CapsPay.Aa_Employee_Type
        ( Employee_Type_Id ,
          Employee_Type ,
          Description ,
          Is_Exempt_Fwt ,
          Is_Exempt_Swt ,
          Is_Exempt_Lwt ,
          Is_Exempt_Fica ,
          Is_Exempt_Medi ,
          Is_Exempt_Futa ,
          Is_Exempt_Suta ,
          Is_Exempt_Sdi ,
          Is_Symmetry_Nra ,
          Is_Allow_Fed_W4_Override ,
          Display_Order ,
          Is_Deleted ,
          Update_Count ,
          Created_On ,
          Updated_On ,
          Updated_By
        )
VALUES  ( 14 , -- Employee_Type_Id - smallint
          'NRACW' , -- Employee_Type - varchar(5)
          'NRA - CWA No Federal' , -- Description - varchar(200)
          1 , -- Is_Exempt_Fwt - bit
          0 , -- Is_Exempt_Swt - bit
          1 , -- Is_Exempt_Lwt - bit
          1 , -- Is_Exempt_Fica - bit
          1 , -- Is_Exempt_Medi - bit
          1 , -- Is_Exempt_Futa - bit
          0 , -- Is_Exempt_Suta - bit
          0 , -- Is_Exempt_Sdi - bit
          1 , -- Is_Symmetry_Nra - bit
          1 , -- Is_Allow_Fed_W4_Override - bit
          37 , -- Display_Order - smallint
          0 , -- Is_Deleted - bit
          0 , -- Update_Count - int
          GETDATE() , -- Created_On - datetime
          GETDATE() , -- Updated_On - datetime
          6736  -- Updated_By - int
        )

