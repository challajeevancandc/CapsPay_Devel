SET QUOTED_IDENTIFIER ON;

GO

SET ANSI_NULLS ON;

GO
CREATE PROCEDURE [CapsPay].[usp_get_canada_tax_wages] @P_Invoice_Group_Id BIGINT
AS
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

BEGIN
    IF @P_Invoice_Group_Id IS NULL
        RETURN;

    DROP TABLE IF EXISTS #tmp_results;
    CREATE TABLE #tmp_results
    (
        [employeeId] [INT] NULL,
        timecardHeaderId BIGINT,
        locationCode VARCHAR(20),
        wageType VARCHAR(10),
        calcMethodRegularWages VARCHAR(10),
        calcMethodSupplementalWages VARCHAR(5),
        [hours] [DECIMAL](9, 2),
        [grossWages] [DECIMAL](20, 6),
        [payFrequency] [VARCHAR](2)
    );

    INSERT INTO #tmp_results
    (
        employeeId,
        timecardHeaderId,
        locationCode,
        wageType,
        calcMethodRegularWages,
        calcMethodSupplementalWages,
        hours,
        grossWages,
        payFrequency
    )
    SELECT DISTINCT
           ps.Eor_Employee_Id,
           tch.Timecard_Header_Id,
           cti.Location_Code AS locationCode,
           'Regular' AS wageType,
           'Annualized' AS calcMethodRegularWages,
           'None' AS calcMethodSupplementalWages,
           tcg.G_Hours AS [hours],
           tcg.G_Gross AS grossWages,
           ps.Pay_Frequency AS payFrequency
    FROM CapsPay.Ps_Pay_Sheet ps
        INNER JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
               AND tch.Is_Deleted = 0
        INNER JOIN CapsPay.vw_Tc_Timecard_Gross tcg
            ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tcg.Is_Deleted = 0
        JOIN CapsPay.Eo_Eor_Employee emp
            ON emp.Eor_Employee_Id = ps.Eor_Employee_Id
               AND emp.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Project_Location proj_loc
            ON proj_loc.Project_Location_Id = tch.Project_Location_Id
               AND proj_loc.Is_Deleted = 0
        INNER JOIN CapsPay.Su_Location loc
            ON loc.Location_Id = COALESCE(tcg.Location_Id, proj_loc.Location_Id, tch.Location_Id)
               AND loc.Is_Deleted = 0
        INNER JOIN CapsPay.Canada_Tax_Item cti
            ON cti.Country = COALESCE(proj_loc.Country, loc.Country)
    WHERE ps.Is_Deleted = 0
          AND ps.Invoice_Group_Id = @P_Invoice_Group_Id
          AND tcg.Is_Taxable = 1
          AND COALESCE(proj_loc.Country, loc.Country) = 'CA';

    INSERT INTO #tmp_results
    (
        employeeId,
        timecardHeaderId,
        locationCode,
        wageType,
        calcMethodRegularWages,
        calcMethodSupplementalWages,
        hours,
        grossWages,
        payFrequency
    )
    SELECT DISTINCT
           ps.Eor_Employee_Id,
           tch.Timecard_Header_Id,
           cti.Location_Code AS locationCode,
           'Regular' AS wageType,
           'Annualized' AS calcMethodRegularWages,
           'None' AS calcMethodSupplementalWages,
           tce.Expense_Quantity AS [hours],
           tce.Expense_Amount AS grossWages,
           ps.Pay_Frequency AS payFreq
    FROM CapsPay.Ps_Pay_Sheet ps
        INNER JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
               AND ps.Is_Deleted = 0
        INNER JOIN CapsPay.vw_Tc_Expense tce
            ON tce.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tce.Is_Deleted = 0
        JOIN CapsPay.Eo_Eor_Employee emp
            ON emp.Eor_Employee_Id = ps.Eor_Employee_Id
               AND emp.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Project_Location proj_loc
            ON proj_loc.Project_Location_Id = tch.Project_Location_Id
               AND proj_loc.Is_Deleted = 0
        INNER JOIN CapsPay.Su_Location loc
            ON loc.Location_Id = COALESCE(tce.Location_Id, proj_loc.Location_Id, tch.Location_Id)
               AND loc.Is_Deleted = 0
        INNER JOIN CapsPay.Canada_Tax_Item cti
            ON cti.Country = COALESCE(proj_loc.Country, loc.Country)
    WHERE ps.Is_Deleted = 0
          AND ps.Invoice_Group_Id = @P_Invoice_Group_Id
          AND tce.Is_Taxable = 1
          AND COALESCE(proj_loc.Country, loc.Country) = 'CA';

    INSERT INTO #tmp_results
    (
        employeeId,
        timecardHeaderId,
        locationCode,
        wageType,
        calcMethodRegularWages,
        calcMethodSupplementalWages,
        hours,
        grossWages,
        payFrequency
    )
    SELECT DISTINCT
           ps.Eor_Employee_Id,
           tch.Timecard_Header_Id,
           cti.Location_Code AS locationCode,
           'Regular' AS wageType,
           'Annualized' AS calcMethodRegularWages,
           'None' AS calcMethodSupplementalWages,
           tco.Other_Pay_Quantity AS [hours],
           tco.Other_Pay_Total_Gross AS grossWages,
           ps.Pay_Frequency AS payFreq
    FROM CapsPay.Ps_Pay_Sheet ps
        INNER JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
               AND ps.Is_Deleted = 0
        INNER JOIN CapsPay.vw_Tc_Other_Pay tco
            ON tco.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tco.Is_Deleted = 0
        JOIN CapsPay.Eo_Eor_Employee emp
            ON emp.Eor_Employee_Id = ps.Eor_Employee_Id
               AND emp.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Project_Location proj_loc
            ON proj_loc.Project_Location_Id = tch.Project_Location_Id
               AND proj_loc.Is_Deleted = 0
        INNER JOIN CapsPay.Su_Location loc
            ON loc.Location_Id = COALESCE(proj_loc.Location_Id, tch.Location_Id)
               AND loc.Is_Deleted = 0
        INNER JOIN CapsPay.Canada_Tax_Item cti
            ON cti.Country = COALESCE(proj_loc.Country, loc.Country)
    WHERE ps.Is_Deleted = 0
          AND ps.Invoice_Group_Id = @P_Invoice_Group_Id
          AND tco.Is_Taxable = 1
          AND COALESCE(proj_loc.Country, loc.Country) = 'CA';

    SELECT DISTINCT
           employeeId,
           timecardHeaderId,
           locationCode,
           wageType,
           calcMethodRegularWages,
           calcMethodSupplementalWages,
           hours,
           grossWages,
           payFrequency
    FROM #tmp_results;

END;