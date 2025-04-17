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

    DECLARE @P_Pay_Date DATE;
    SELECT @P_Pay_Date = MAX(ps.Pay_Date)
    FROM CapsPay.Pr_Invoice_Group ps
    WHERE ps.Invoice_Group_Id = @P_Invoice_Group_Id

    DROP TABLE IF EXISTS #tmp_results;
    CREATE TABLE #tmp_results
    (
        [employeeId] [INT] NULL,
        timecardHeaderId BIGINT,
        [locationCode] VARCHAR(20),
        [wageType] VARCHAR(10),
        [calcMethodRegularWages] VARCHAR(10),
        [calcMethodSupplementalWages] VARCHAR(5),
        [hours] [DECIMAL](9, 2),
        [grossWages] [DECIMAL](20, 6),
        [payFrequency] [VARCHAR](2),
        taxTypeId INT,
        [taxType] [VARCHAR](50),
        [state] [VARCHAR](2),
        [country] [VARCHAR](2),
        [gDate] DATE,
        [payTypeId] [INT] NULL,
        [timecardGrossId] [BIGINT]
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
        payFrequency,
        taxTypeId,
        state,
        country,
        taxType,
        gDate,
        payTypeId,
        timecardGrossId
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
           ps.Pay_Frequency AS payFrequency,
           tax.Tax_Type_Id AS taxTypeId,
           loc.Loc_State AS state,
           cti.Country AS country,
           tax.Tax_Type,
           tcg.Work_Start_Date,
           tcg.Pay_Type_Id,
           tcg.Timecard_Gross_Id AS timecardGrossId
    FROM CapsPay.Ps_Pay_Sheet ps
        INNER JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
               AND tch.Is_Deleted = 0
        INNER JOIN CapsPay.vw_Tc_Timecard_Gross tcg
            ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tcg.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Project_Location proj_loc
            ON proj_loc.Project_Location_Id = tcg.Project_Location_Id
               AND proj_loc.Is_Deleted = 0
        INNER JOIN CapsPay.Su_Location loc
            ON loc.Location_Id = proj_loc.Location_Id
               AND loc.Is_Deleted = 0
        INNER JOIN CapsPay.Canada_Tax_Item cti
            ON cti.Country = ISNULL(proj_loc.Country, loc.Country)
               AND loc.Loc_State = cti.Province_Abbreviation
        INNER JOIN CapsPay.Pr_Tax_Type tax
            ON tax.Country = loc.Country
               AND tax.State = loc.Loc_State
    WHERE ps.Is_Deleted = 0
          AND ps.Invoice_Group_Id = @P_Invoice_Group_Id
          AND tcg.Is_Taxable = 1
          AND cti.Country = 'CA'
          AND COALESCE(IIF(tch.timecard_type_id = 5, tcg.Is_Cfwt_Exempt, null), tch.Is_Cfwt_Exempt, 0) = 0
          AND ISNULL(ps.Employee_Type_Id, 0) != 2;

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
        payFrequency,
        taxTypeId,
        state,
        country,
        taxType,
        gDate,
        payTypeId,
        timecardGrossId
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
           ps.Pay_Frequency AS payFreq,
           tax.Tax_Type_Id AS taxTypeId,
           loc.Loc_State AS state,
           cti.Country AS country,
           tax.Tax_Type,
           tce.Expense_Date,
           tce.Pay_Type_Id,
           tce.Timecard_Expense_Id AS timecardGrossId
    FROM CapsPay.Ps_Pay_Sheet ps
        INNER JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
               AND ps.Is_Deleted = 0
        INNER JOIN CapsPay.vw_Tc_Expense tce
            ON tce.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tce.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Project_Location proj_loc
            ON proj_loc.Project_Location_Id =  tch.Project_Location_Id
               AND proj_loc.Is_Deleted = 0
        INNER JOIN CapsPay.Su_Location loc
            ON loc.Location_Id = proj_loc.Location_Id
               AND loc.Is_Deleted = 0
        INNER JOIN CapsPay.Canada_Tax_Item cti
            ON cti.Country = ISNULL(proj_loc.Country, loc.Country)
        INNER JOIN CapsPay.Pr_Tax_Type tax
            ON  tax.Country = cti.Country
			AND tax.State=cti.Province_Abbreviation
               AND tax.Is_Deleted = 0
    WHERE ps.Is_Deleted = 0
          AND ps.Invoice_Group_Id = @P_Invoice_Group_Id
          AND tce.Is_Taxable = 1
          AND cti.Country = 'CA'
          AND loc.Loc_State = cti.Province_Abbreviation
          AND ISNULL(tch.Is_Cfwt_Exempt, 0) = 0
          AND ISNULL(ps.Employee_Type_Id, 0) != 2;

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
        payFrequency,
        taxTypeId,
        state,
        country,
        taxType,
        gDate,
        payTypeId,
        timecardGrossId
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
           ps.Pay_Frequency AS payFreq,
           tax.Tax_Type_Id AS taxTypeId,
           loc.Loc_State AS state,
           COALESCE(proj_loc.Country, loc.Country) AS country,
           tax.Tax_Type,
           tco.Other_Pay_Date,
           tco.Pay_Type_Id,
           tco.Timecard_Other_Pay_Id AS timecardGrossId
    FROM CapsPay.Ps_Pay_Sheet ps
        INNER JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
               AND ps.Is_Deleted = 0
        INNER JOIN CapsPay.vw_Tc_Other_Pay tco
            ON tco.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tco.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Project_Location proj_loc
            ON proj_loc.Project_Location_Id = tch.Project_Location_Id
               AND proj_loc.Is_Deleted = 0
        INNER JOIN CapsPay.Su_Location loc
            ON loc.Location_Id = proj_loc.Project_Location_Id
               AND loc.Is_Deleted = 0
        INNER JOIN CapsPay.Canada_Tax_Item cti
            ON cti.Country = ISNULL(proj_loc.Country, loc.Country)
			AND loc.Loc_State = cti.Province_Abbreviation
        INNER JOIN CapsPay.Pr_Tax_Type tax
            ON  tax.Country = cti.Country
			AND tax.State=cti.Province_Abbreviation
               AND tax.Is_Deleted = 0
    WHERE ps.Is_Deleted = 0
          AND ps.Invoice_Group_Id = @P_Invoice_Group_Id
          AND tco.Is_Taxable = 1
          AND cti.Country = 'CA'
          AND ISNULL(tch.Is_Cfwt_Exempt, 0) = 0
          AND ISNULL(ps.Employee_Type_Id, 0) != 2;

    SELECT employeeId,
           MAX(timecardHeaderId) AS timecardHeaderId,
           locationCode,
           wageType,
           calcMethodRegularWages,
           calcMethodSupplementalWages,
           SUM(hours) AS [hours],
           SUM(grossWages) AS grossWages,
           payFrequency,
           taxTypeId,
           taxType,
           state,
           country,
           @P_Pay_Date AS payDate
    FROM #tmp_results
    WHERE ISNULL(grossWages, 0.00) > 0.00
    GROUP BY employeeId,
             locationCode,
             wageType,
             calcMethodRegularWages,
             calcMethodSupplementalWages,
             payFrequency,
             taxTypeId,
             taxType,
             state,
             country
    ORDER BY employeeId;

END;