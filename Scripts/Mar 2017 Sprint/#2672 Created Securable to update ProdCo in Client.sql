INSERT INTO CapsPay.Sys_Security_Securable
        ( Securable_Name ,
          Description ,
          Is_Deleted ,
          Update_Count ,
          Updated_On ,
          Updated_By
        )
VALUES  ( 'ClClient_ProdCo_Update' , -- Securable_Name - varchar(45)
          'ClClient ProdCo Update' , -- Description - varchar(255)
          0 , -- Is_Deleted - bit
          0 , -- Update_Count - int
          GETDATE() , -- Updated_On - datetime
          0  -- Updated_By - int
        )