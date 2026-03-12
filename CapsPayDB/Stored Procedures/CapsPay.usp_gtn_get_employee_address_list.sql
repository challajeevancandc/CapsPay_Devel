SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_gtn_get_employee_address_list] @P_Eor_Employee_Id INT,
                                                               @P_Effective_Date  DATE
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      BEGIN Try
          IF @P_Eor_Employee_Id IS NULL
              OR @P_Effective_Date IS NULL
            RETURN;

          SELECT     emp_addr.addr_type AS addressType,
                     emp_addr.eor_employee_address_id AS eorEmployeeAddressId,
                     emp_addr.addr_line_1 AS address1,
                     emp_addr.city AS city,
                     CASE
                       WHEN emp_addr.country = 'US'
                            AND LEN(COALESCE(emp_addr.[state], '')) >= 2 THEN
                         emp_addr.state
                       WHEN emp_addr.country = 'US' THEN
                         'XX'
                       ELSE
                         tax_state.state_code
                     END AS [state],
                     emp_addr.zip AS zip,
                     emp_addr.country AS country,
                     CASE
                       WHEN emp_addr.country = 'US'
                            AND LEN(COALESCE(emp_addr.addr_geocode, '')) > 2 THEN
                         emp_addr.addr_geocode
                       WHEN emp_addr.country = 'US' THEN
                         '99-999-999999'
                       ELSE
                         lkp.value
                     END AS addressGeocode,
                     municipality_code AS addressMunicipalitycode,
                     school_district_code AS addressSchoolDistrictcode,
                     transit_district_code AS addressTransitDistrictcode
          FROM       Capspay.Eo_Eor_Employee_Address emp_addr
          INNER JOIN(SELECT TOP(1) iemp_addr.eor_employee_address_id
                     FROM   Capspay.Eo_Eor_Employee_Address iemp_addr
                     WHERE  iemp_addr.eor_employee_id = @P_Eor_Employee_Id
                            AND iemp_addr.addr_type = 'P'
                            AND iemp_addr.is_deleted = 0
                            AND iemp_addr.is_latest = 1
                            AND CAST(iemp_addr.effective_date AS DATE) <= @P_Effective_Date
                     ORDER  BY
                      iemp_addr.effective_date DESC) perm_addr_id ON emp_addr.eor_employee_address_id = perm_addr_id.eor_employee_address_id
                                                                     AND emp_addr.eor_employee_id = @P_Eor_Employee_Id
          INNER JOIN Capspay.Su_Lookup lkp ON lkp.lookup_name = 'OVERSEAS_EMPLOYEE_DEFAULT_RESIDENT_GEOCODE'
                                              AND lkp.is_deleted = 0
          INNER JOIN Capspay.Pr_Tax_States tax_state ON tax_state.state_num = SUBSTRING(lkp.value, 1, 2)
          UNION ALL
          SELECT     emp_addr.addr_type AS addressType,
                     emp_addr.eor_employee_address_id AS idEorEmployeeAddress,
                     emp_addr.addr_line_1 AS address1,
                     emp_addr.city,
                     emp_addr.[state],
                     emp_addr.zip,
                     emp_addr.country,
                     emp_addr.addr_geocode AS addressGeocode,
                     municipality_code AS addressMunicipalitycode,
                     school_district_code AS addressSchoolDistrictcode,
                     transit_district_code AS addressTransitDistrictcode
          FROM       Capspay.Eo_Eor_Employee_Address emp_addr
          INNER JOIN(SELECT TOP(1) eor_employee_address_id
                     FROM   Capspay.Eo_Eor_Employee_Address iemp_addr
                     WHERE  iemp_addr.eor_employee_id = @P_Eor_Employee_Id
                            AND iemp_addr.addr_type = 'M'
                            AND iemp_addr.is_mailing_active = 1
                            AND iemp_addr.is_deleted = 0
                            AND CAST(iemp_addr.effective_date AS DATE) <= @P_Effective_Date
                     ORDER  BY
                      iemp_addr.effective_date DESC) mailing_addr_id ON emp_addr.eor_employee_address_id = mailing_addr_id.eor_employee_address_id
                                                                        AND emp_addr.eor_employee_id = @P_Eor_Employee_Id
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END

GO
