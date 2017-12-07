CREATE TABLE [CapsPay].[Sick_Time_Audit]
  (
     [sick_time_audit_id] INT IDENTITY(1, 1) NOT NULL,
     [invoice_groups]            NVARCHAR(MAX) NULL,
     [rerun_start_date]          VARCHAR(100) NULL,
     [rerun_end_date]            VARCHAR(100) NULL,
     [run_on]                    DATETIME NULL,
     [run_by]                    INT NULL
  )
ON [PRIMARY]

GO 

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

INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping
            (state,
             city,
             county,
             zip_from,
             zip_to,
             effective_date)
VALUES      ( 'CA',-- State - varchar(50)
              '',-- City - varchar(100)
              '',-- County - varchar(100)
              '',-- zip_from - varchar(10)
              '',-- zip_to - varchar(10)
              '2017-01-01' -- effective_date - date
) 
