  CREATE PROCEDURE CapsPay.usp_get_address_details_by_state
    (
        @P_State VARCHAR(2),
        @P_Limit INT
    )
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
        SELECT
            addr.Eor_Employee_Address_Id           AS addressId,
            ISNULL(addr.Addr_Line_1, '')           AS addrLine1,
            ISNULL(addr.Addr_Line_2, '')           AS addrLine2,
            ISNULL(addr.City, '')                  AS city,
            ISNULL(addr.State, '')                 AS state,
            ISNULL(addr.Zip, '')                   AS zip,
            ISNULL(addr.Country, '')               AS country,
            ISNULL(addr.Addr_Geocode, '')          AS geoCode,
            ISNULL(addr.Municipality_Code, '')     AS municipalityCode,
            ISNULL(addr.School_District_Code, '')  AS schoolDistrictCode,
            ISNULL(addr.Transit_District_Code, '') AS transitDistrictCode
        FROM
            CapsPay.Eo_Eor_Employee_Address addr
        WHERE
            addr.Is_Deleted = 0
            AND addr.State = @P_State
            AND addr.Addr_Type = 'P'
            AND addr.Is_Latest = 1
        ORDER BY
            addr.Eor_Employee_Address_Id DESC OFFSET 0 ROWS FETCH NEXT @P_Limit ROWS ONLY;
    END;