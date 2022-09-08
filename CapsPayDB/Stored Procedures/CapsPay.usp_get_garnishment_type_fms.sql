CREATE PROCEDURE CapsPay.usp_get_garnishment_type_fms
(@P_SSN VARCHAR(20))
WITH RECOMPILE
AS
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
BEGIN

    SELECT DISTINCT 
           em.SSN,
           garnt.Garnishment_Type_Description AS garnishmentTypeDescription,
		   eegarn.Effective_Date AS effectiveDate
    FROM CapsPay.Eo_Eor_Employee_Master em
        JOIN CapsPay.Eo_Eor_Employee ee
            ON ee.Eor_Employee_Master_Id = em.Eor_Employee_Master_Id
               AND ee.Is_Deleted = 0
        JOIN CapsPay.Eo_Eor_Employee_Garnishment eegarn
            ON eegarn.Eor_Employee_Id = ee.Eor_Employee_Id
               AND eegarn.Is_Deleted = 0
        JOIN CapsPay.Pr_Garnishment_Type garnt
            ON garnt.Garnishment_Type_Id = eegarn.Garnishment_Type_Id
               AND garnt.Is_Deleted = 0
    WHERE em.Is_Deleted = 0
         AND eegarn.Is_Active=1
          AND em.SSN = @P_SSN;

END;