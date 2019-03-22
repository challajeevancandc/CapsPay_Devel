INSERT INTO CapsPay.Sys_Security_Securable
        ( Securable_Name ,
          Description ,
          Is_Deleted ,
          Update_Count ,
          Updated_On ,
          Updated_By
        )
VALUES  ( 'ClClientProtocols' , -- Securable_Name - varchar(45)
          'Client Protocols' , -- Description - varchar(255)
          0 , -- Is_Deleted - bit
          0 , -- Update_Count - int
          GETDATE() , -- Updated_On - datetime
          0  -- Updated_By - int
        ),
		( 'ClClientProtocols_RO' , -- Securable_Name - varchar(45)
          'Client Protocols **READ ONLY**' , -- Description - varchar(255)
          0 , -- Is_Deleted - bit
          0 , -- Update_Count - int
          GETDATE() , -- Updated_On - datetime
          0  -- Updated_By - int
        ) 