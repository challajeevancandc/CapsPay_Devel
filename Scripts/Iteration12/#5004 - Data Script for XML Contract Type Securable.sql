INSERT INTO CapsPay.Sys_Security_Securable
        ( Securable_Name,
          Description,
          Is_Deleted,
          Update_Count,
          Updated_On,
          Updated_By
        )
VALUES  ( 'ClProjectBenefitGroup_XML_Contract_Type', -- Securable_Name - varchar(45)
          'ClProjectBenefitGroup_XML_Contract_Type', -- Description - varchar(255)
          0, -- Is_Deleted - bit
          0, -- Update_Count - int
          GETDATE(), -- Updated_On - datetime
          15201  -- Updated_By - int
        )