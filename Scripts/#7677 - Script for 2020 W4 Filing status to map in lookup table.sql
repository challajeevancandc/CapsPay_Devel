IF NOT EXISTS ( SELECT  1
                FROM    CapsPay.Su_Lookup
                WHERE   description = 'Single or Married filing separately'
                        AND is_deleted = 0 )
    BEGIN
        INSERT  INTO CapsPay.Su_Lookup
                ( lookup_name,
                  value,
                  value_number,
                  description,
                  is_deleted,
                  update_count,
                  updated_on,
                  updated_by
                )
        VALUES  ( 'FED_FILING_STATUS',-- Lookup_Name - varchar(45)
                  '5',-- Value - varchar(255)
                  0.000000,-- Value_Number - decimal
                  'Single or Married filing separately',-- Description - varchar(255)
                  0,-- Is_Deleted - bit
                  0,-- Update_Count - int
                  GETDATE(),-- Updated_On - datetime
                  15201 -- Updated_By - int
                );
    END;

IF NOT EXISTS ( SELECT  1
                FROM    CapsPay.Su_Lookup
                WHERE   description = 'Married filing jointly'
                        AND is_deleted = 0 )
    BEGIN
        INSERT  INTO CapsPay.Su_Lookup
                ( lookup_name,
                  value,
                  value_number,
                  description,
                  is_deleted,
                  update_count,
                  updated_on,
                  updated_by
                )
        VALUES  ( 'FED_FILING_STATUS',-- Lookup_Name - varchar(45)
                  '6',-- Value - varchar(255)
                  0.000000,-- Value_Number - decimal
                  'Married filing jointly',-- Description - varchar(255)
                  0,-- Is_Deleted - bit
                  0,-- Update_Count - int
                  GETDATE(),-- Updated_On - datetime
                  15201 -- Updated_By - int
                );
    END;

IF NOT EXISTS ( SELECT  1
                FROM    CapsPay.Su_Lookup
                WHERE   description = 'Head of Household'
                        AND is_deleted = 0 )
    BEGIN
        INSERT  INTO CapsPay.Su_Lookup
                ( lookup_name,
                  value,
                  value_number,
                  description,
                  is_deleted,
                  update_count,
                  updated_on,
                  updated_by
                )
        VALUES  ( 'FED_FILING_STATUS',-- Lookup_Name - varchar(45)
                  '7',-- Value - varchar(255)
                  0.000000,-- Value_Number - decimal
                  'Head of Household',-- Description - varchar(255)
                  0,-- Is_Deleted - bit
                  0,-- Update_Count - int
                  GETDATE(),-- Updated_On - datetime
                  15201 -- Updated_By - int
                );
    END;