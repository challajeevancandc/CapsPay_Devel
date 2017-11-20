ALTER TABLE CapsPay.Sick_Time_Accrual_Processed_Data
  ADD is_deleted BIT NOT NULL DEFAULT 0, processed_week_number INT, tmp_id INT

ALTER TABLE CapsPay.Sick_Time_Accrual_Processed_History_Data
  ADD is_deleted BIT NOT NULL DEFAULT 0, processed_week_number INT

ALTER TABLE CapsPay.Sick_Time_Accrual_Caps_Weekly_Data
  ADD is_deleted BIT NOT NULL DEFAULT 0, first_worked_date DATE, processed_week_number INT, total_worked_hours DECIMAL NOT NULL DEFAULT 0

INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping
            (state,
             city,
             county,
             zip_from,
             zip_to,
             effective_date)
VALUES      ( 'NY',-- State - varchar(50)
              'New York City',-- City - varchar(100)
              '',-- County - varchar(100)
              '10001',-- zip_from - varchar(10)
              '11103',-- zip_to - varchar(10)
              '2014-01-01' -- effective_date - date
)

INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping
            (state,
             city,
             county,
             zip_from,
             zip_to,
             effective_date)
VALUES      ( 'MD',-- State - varchar(50)
              ' ',-- City - varchar(100)
              '',-- County - varchar(100)
              '20601',-- zip_from - varchar(10)
              '21930',-- zip_to - varchar(10)
              '2014-01-01' -- effective_date - date
) 

