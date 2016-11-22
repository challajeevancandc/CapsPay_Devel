INSERT INTO CapsPay.Sys_Security_Securable
        ( Securable_Name ,
          Description ,
          Is_Deleted ,
          Update_Count ,
          Updated_On ,
          Updated_By
        )
VALUES  ( 'Report_Customer_Revenue_Analysis' , -- Securable_Name - varchar(45)
          'Customer Revenue Analysis Report' , -- Description - varchar(255)
          0 , -- Is_Deleted - bit
          0 , -- Update_Count - int
          GETDATE() , -- Updated_On - datetime
          0  -- Updated_By - int
        ),
		( 'Report_Tax_Federal_Tax_Deposit_Report' , -- Securable_Name - varchar(45)
          'Tax - Federal Tax Deposit Report' , -- Description - varchar(255)
          0 , -- Is_Deleted - bit
          0 , -- Update_Count - int
          GETDATE() , -- Updated_On - datetime
          0  -- Updated_By - int
        ),
		( 'Report_Tax_Local_Tax_Deposit_Report' , -- Securable_Name - varchar(45)
          'Tax - Local Tax Deposit Report' , -- Description - varchar(255)
          0 , -- Is_Deleted - bit
          0 , -- Update_Count - int
          GETDATE() , -- Updated_On - datetime
          0  -- Updated_By - int
        ),
		( 'Report_Tax_State_Tax_Deposit_Report' , -- Securable_Name - varchar(45)
          'Tax - State Tax Deposit Report' , -- Description - varchar(255)
          0 , -- Is_Deleted - bit
          0 , -- Update_Count - int
          GETDATE() , -- Updated_On - datetime
          0  -- Updated_By - int
        )