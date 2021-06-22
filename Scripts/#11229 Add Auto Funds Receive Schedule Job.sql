IF NOT EXISTS(SELECT 1 FROM CapsPay.Schedule_Jobs WHERE Schedule_Job IN ('Auto_Funds_Receive') AND Is_Deleted = 0)
BEGIN
INSERT INTO CapsPay.Schedule_Jobs
        ( Schedule_Job ,
          Created_On ,
          Created_By ,
          Updated_On ,
          Updated_By ,
          Is_Deleted
        )
VALUES  ( 'Auto_Funds_Receive' , -- Schedule_Job - varchar(200)
          GETDATE() , -- Created_On - datetime
          10347 , -- Created_By - int
          GETDATE() , -- Updated_On - datetime
          10347 , -- Updated_By - int
          0  -- Is_Deleted - bit
        )
END;