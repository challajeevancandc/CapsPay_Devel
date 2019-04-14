INSERT INTO CapsPay.Sys_Iso_Country
            (display_order,
             iso,
             country)
VALUES      ( 955,-- Display_Order - smallint
              'HC',-- Iso - varchar(2)
              'HOME COUNTRY' -- Country - varchar(128)
)

UPDATE CapsPay.Su_Location
SET    loc_name = 'HOME STATE',
       loc_state = 'HS',
       loc_local_tax_code = '',
       addr_line_1 = NULL,
       city = NULL,
       state = 'HS',
       zip = 'HS',
       country = 'HC',
       geocode = '',
       municipality_code = NULL,
       school_district_code = NULL,
       transit_district_code = NULL,
       is_hide_on_external = 0,
       is_deleted = 0,
       update_count = 0,
       updated_on = GETDATE(),
       updated_by = 6737
WHERE  loc_code = 'HS' 
