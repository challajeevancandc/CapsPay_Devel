ALTER TABLE CapsPay.Sick_Time_Accrual_Processed_Data ADD Is_Deleted BIT NOT NULL DEFAULT 0
ALTER TABLE CapsPay.Sick_Time_Accrual_Processed_History_Data ADD Is_Deleted BIT NOT NULL DEFAULT 0
ALTER TABLE CapsPay.Sick_Time_Accrual_Caps_Weekly_Data ADD Is_Deleted BIT NOT NULL DEFAULT 0
ALTER TABLE CapsPay.Sick_Time_Accrual_Caps_Weekly_Data ADD first_worked_date DATE
ALTER TABLE CapsPay.Sick_Time_Accrual_Caps_Weekly_Data ADD Processed_Week_Number INT
ALTER TABLE CapsPay.Sick_Time_Accrual_Processed_Data ADD Processed_Week_Number INT
ALTER TABLE CapsPay.Sick_Time_Accrual_Processed_History_Data ADD Processed_Week_Number INT


INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping
        ( State,
          City,
          County,
          zip_from,
          zip_to,
          effective_date
        )
VALUES  ( 'NY', -- State - varchar(50)
          'New York City', -- City - varchar(100)
          '', -- County - varchar(100)
          '10001', -- zip_from - varchar(10)
          '11103', -- zip_to - varchar(10)
          '2014-01-01'  -- effective_date - date
        )

