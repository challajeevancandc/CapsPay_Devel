SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO
CREATE PROCEDURE [CapsPay].[usp_get_non_symmetry_tax_list]
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    DROP TABLE IF EXISTS #tmp;
	SELECT t1.Tax_Non_Symmetry_Id,
           STUFF(
           (
               SELECT DISTINCT
                      CONCAT(',', tax_et.Employee_Type_Id)
               FROM CapsPay.Pr_Tax_Non_Symmetry_Employee_Type tax_et
                   JOIN CapsPay.Pr_Tax_Non_Symmetry tax_sym
                       ON tax_sym.Tax_Non_Symmetry_Id = tax_et.Tax_Non_Symmetry_Id
                          AND tax_sym.Is_Deleted = 0
               WHERE tax_et.Is_Deleted = 0
                     AND tax_et.Tax_Non_Symmetry_Id = t1.Tax_Non_Symmetry_Id
               FOR XML PATH('')
           ),
           1,
           1,
           ''
                ) AS employeeTypeIdList,
           STUFF(
           (
               SELECT DISTINCT
                      CONCAT(',', emType.Employee_Type)
               FROM CapsPay.Pr_Tax_Non_Symmetry_Employee_Type tax_et
                   LEFT JOIN CapsPay.Pr_Tax_Non_Symmetry tax_sym
                       ON tax_sym.Tax_Non_Symmetry_Id = tax_et.Tax_Non_Symmetry_Id
                          AND tax_sym.Is_Deleted = 0
                   LEFT JOIN CapsPay.Aa_Employee_Type emType
                       ON emType.Employee_Type_Id = tax_et.Employee_Type_Id
                          AND emType.Is_Deleted = 0
               WHERE tax_et.Is_Deleted = 0
                     AND tax_et.Tax_Non_Symmetry_Id = t1.Tax_Non_Symmetry_Id
               FOR XML PATH('')
           ),
           1,
           1,
           ''
                ) AS employeeType
				INTO #tmp
    FROM CapsPay.Pr_Tax_Non_Symmetry t1
    WHERE t1.Is_Deleted = 0


	DROP TABLE IF EXISTS #tmpcitizen_Status;
SELECT tax_sym.Tax_Non_Symmetry_Id,
       REPLACE(STRING_AGG(tax_citsta.Tax_Non_Symmetry_Citizen_Status,','),' ','') AS citizenStatusList
INTO #tmpcitizen_Status
FROM CapsPay.Pr_Tax_Non_Symmetry_Citizen_Status tax_citsta
    JOIN CapsPay.Pr_Tax_Non_Symmetry tax_sym
        ON tax_sym.Tax_Non_Symmetry_Id = tax_citsta.Tax_Non_Symmetry_Id
           AND tax_sym.Is_Deleted = 0
WHERE tax_citsta.Is_Deleted = 0
GROUP BY tax_sym.Tax_Non_Symmetry_Id;

    SELECT DISTINCT
           t1.Tax_Non_Symmetry_Id AS nonSymmetryTaxId,
           t1.Tax_Type_Id AS taxTypeId,
           t1.Tax_Type_To_Replace_Id AS taxTypeToReplaceId,
           t1.Is_All_Employee_Types_Except_Corps AS isAllEmployeeTypesExceptCorporation,
		   t.employeeTypeIdList AS employeeTypeIdList,
		   t.employeeType AS employeeType,
           t1.Effective_Date AS effectiveDate,
           t1.Calc_On AS calculateOn,
           t1.Calc_By AS calculateBy,
           t1.Is_Head_Tax AS isHeadTax,
           t1.Is_Allow_EOR_Opt_Out AS isAllowEOROptOut,
           t1.Is_Flat AS isFlat,
           t1.Is_Eor_Tax AS isEorTax,
           t1.Is_Billing_Tax AS isBillingTax,
           t1.Tax_Rate AS taxRate,
           t1.Wage_Min_D AS wageMinimumDay,
           t1.Wage_Min_W AS wageMinimumWeek,
           t1.Wage_Min_Bw AS wageMinimumByWeekly,
           t1.Wage_Min_Sm AS wageMinimumSemiMonthly,
           t1.Wage_Min_M AS wageMinimumMonthly,
           t1.Wage_Min_Q AS wageMinimumQuarterly,
           t1.Wage_Min_Sa AS wageMinimumSemiAnnual,
           t1.Wage_Min_A AS wageMinimumAnnual,
           t1.Wage_Base_D AS wageBaseDay,
           t1.Wage_Base_W AS wageBaseWeek,
           t1.Wage_Base_Bw AS wageBaseByWeekly,
           t1.Wage_Base_Sm AS wageBaseSemiMonthly,
           t1.Wage_Base_M AS wageBaseMonthly,
           t1.Wage_Base_Q AS wageBaseQuarterly,
           t1.Wage_Base_Sa AS wageBaseSemiAnnual,
           t1.Wage_Base_A AS wageBaseAnnual,
           t1.Is_Based_On_Location AS isBasedOnLocation,
           t1.Is_Credit_Fwt AS isCreditFWT,
           t1.Is_Replace_Other_Local_Tax AS isReplaceOtherLocalTax,
           t1.Country AS country,
           t1.State AS state,
           t1.Wcomp_Type_Code AS workersCompensationTypeCode,
           t1.Exclude_Wcomp_Type_Code AS excludeWorkersCompensationTypeCode,
           IIF(ISNULL(eor.Corp_Code,'')='',prtt.Description,CONCAT(prtt.Description,' - ',eor.Corp_Code)) AS taxTypeDescription,
           prtt.Tax_Type AS taxType,
           COALESCE(prtt2.Tax_Type, '') AS replaceTaxType,
           t1.Is_Exclude_Client AS isExcludeClient,
           t1.Is_Active AS isActive,
           t1.Is_Deleted AS deleted,
           t1.Update_Count AS updateCount,
           t1.Updated_On AS updateDatetime,
           t1.Updated_By AS updateUser,
           t2.User_Id AS userId,
           t1.Eor_Id AS eorId,
           eor.Corp_Code AS corpCode,
           prtt.Sort_Order,
           t1.is_based_on_worked_hours AS isBasedOnWorkedHours,
           t1.Flat_Cap_D AS flatCapDaily,
           t1.Flat_Cap_W AS flatCapWeekly,
           t1.Flat_Cap_Bw AS flatCapBiWeekly,
           t1.Flat_Cap_Sm AS flatCapSemiMonthly,
           t1.Flat_Cap_M AS flatCapMonthly,
           t1.Flat_Cap_Q AS flatCapQuarterly,
           t1.Flat_Cap_Sa AS flatCapSemiAnnual,
           t1.Flat_Cap_A AS flatCapAnnual,
           t1.Is_Tax_Relief AS isTaxRelief,
           t1.Tax_Relief_Rate AS taxReliefRate,
           t1.Tax_Relief_Effective_Date AS taxReliefEffectiveDate,
           t1.Is_Calc_On_HF AS isCalcOnHandlingFee,
           t1.Is_Tax_Incentive_Only AS isTaxIncentiveOnly,
           t1.Is_Calc_On_Exepense AS isCalcOnExpense,
           t1.Is_Calc_On_Invoice_Amount AS isCalcOnInvoiceAmount,
		   #tmpcitizen_Status.citizenStatusList AS citizenStatusList
    FROM CapsPay.Pr_Tax_Non_Symmetry t1
        INNER JOIN CapsPay.Pr_Tax_Type prtt
            ON prtt.Tax_Type_Id = t1.Tax_Type_Id
               AND prtt.Is_Deleted = 0
        LEFT JOIN CapsPay.Sys_Security_User t2
            ON t2.Security_User_Id = t1.Updated_By
               AND t2.Is_Deleted = 0
        LEFT JOIN CapsPay.Pr_Tax_Type prtt2
            ON prtt2.Tax_Type_Id = t1.Tax_Type_To_Replace_Id
               AND prtt2.Is_Deleted = 0
        LEFT JOIN CapsPay.Pr_Tax_Non_Symmetry_Client tax_ns_cl
            ON tax_ns_cl.Tax_Non_Symmetry_Id = t1.Tax_Non_Symmetry_Id
               AND tax_ns_cl.Is_Deleted = 0
        LEFT JOIN CapsPay.Cl_Client cl
            ON cl.Client_Id = tax_ns_cl.Client_Id
               AND cl.Is_Deleted = 0
        LEFT JOIN CapsPay.Aa_Eor eor
            ON eor.Eor_Id = t1.Eor_Id
               AND eor.Is_Deleted = 0
		LEFT JOIN #tmp t ON t.Tax_Non_Symmetry_Id = t1.Tax_Non_Symmetry_Id
		LEFT JOIN #tmpcitizen_Status ON #tmpcitizen_Status.Tax_Non_Symmetry_Id = t1.Tax_Non_Symmetry_Id
		
    WHERE t1.Is_Deleted = 0
    ORDER BY prtt.Sort_Order,
             t1.Effective_Date;

END;
GO