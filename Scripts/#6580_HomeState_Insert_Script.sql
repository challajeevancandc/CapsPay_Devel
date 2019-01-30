IF NOT EXISTS (SELECT DISTINCT
                      1
               FROM   CapsPay.Su_Location
               WHERE  loc_code = 'HS'
                      AND is_deleted = 0)
  BEGIN


  
      INSERT INTO CapsPay.Sys_Iso_Country
                  (display_order,
                   iso,
                   country)
      VALUES      ( 955,-- Display_Order - smallint
                    'HC',-- Iso - varchar(2)
                    'HOME COUNTRY' -- Country - varchar(128)
      )
      INSERT INTO CapsPay.Su_Location
                  (loc_code,
                   loc_name,
                   loc_state,
                   loc_local_tax_code,
                   addr_line_1,
                   city,
                   state,
                   zip,
                   country,
                   geocode,
                   municipality_code,
                   school_district_code,
                   transit_district_code,
                   is_hide_on_external,
                   is_deleted,
                   update_count,
                   updated_on,
                   updated_by)
      VALUES      ( 'HS',-- Loc_Code - varchar(15)
                    'HOME STATE',-- Loc_Name - varchar(45)
                    '',-- Loc_State - varchar(2)
                    '',-- Loc_Local_Tax_Code - varchar(15)
                    NULL,-- Addr_Line_1 - varchar(50)
                    NULL,-- City - varchar(50)
                    NULL,-- State - varchar(15)
                    'HS',-- Zip - varchar(10)
                    'HC',-- Country - varchar(25)
                    '',-- Geocode - varchar(40)
                    NULL,-- Municipality_Code - varchar(10)
                    NULL,-- School_District_Code - varchar(10)
                    NULL,-- Transit_District_Code - varchar(10)
                    0,-- Is_Hide_On_External - bit
                    0,-- Is_Deleted - bit
                    0,-- Update_Count - int
                    GETDATE(),-- Updated_On - datetime
                    6737 -- Updated_By - int
      )

  END 
