SET QUOTED_IDENTIFIER ON
GO 
SET ANSI_NULLS ON
GO 
CREATE PROCEDURE CapsPay.get_client_detail_by_client_id 
    @P_Client_id INT,
    @P_User_id INT
AS
BEGIN
SET TRAN ISOLATION LEVEL READ UNCOMMITTED 
    SELECT t1.Client_Id AS clientId,
           CONCAT(COALESCE(t1.Client_Name, ''), ' - ', COALESCE(t1.Am_Customer_Num, '')) AS clientName,
           clt.Client_Type AS clientType,
           clt.Client_Type_Id AS clientTypeId,
           t1.Tracking_Key_Set_Id AS trackingKeySetId,
           t1.Wcomp_Type_Code AS wcompTypeCode,
           t1.User_Id_Prefix AS userIdPrefix,
           t1.Time_Card_Sow AS timeCardSow,
           t1.Is_Waive_Mp AS waiveMp,
           t1.Ignore_Premium_Ot AS ignorePremiumOt,
           t1.Is_Calc_Taxes AS calcTaxes,
           t1.Is_Allow_Client_Use AS allowClientUse,
           psr.Project_Special_Rule_Id AS projectSpecialRuleId,
           psr.Project_Special_Rule AS projectSpecialRule,
           t1.Am_Customer_Num AS amCustomerNum,
           t1.Client_Coordinator_Email AS clientCoordinatorEmail,
           COALESCE(t1.Client_Parent_Id, '') AS clientParentId,
           t1.Producers_Week_Sow AS producersWeekSow,
           t1.Is_Use_Costcode_Mapping AS useCostcodeMapping,
           COALESCE(t1.Is_Hide_Gross_From_Project_User, 0) AS hideGrossFromProjectUser,
           t1.Start_Of_Producers_Week AS startOfProducersWeek,
           COALESCE(t1.Is_Unlock_Comm_Occ_Pay_Rates, 0) AS unlockCommercialOccPayRates,
           COALESCE(t1.Eor_Id, '') AS eorId,
           COALESCE(t1.Client_Billing_Pool_Id, '') AS clientBillingPoolId,
           COALESCE(t1.Report_Group_Id, '') AS reportGroupId,
           COALESCE(t1.Disk_Format_Id, '') AS diskFormatId,
           COALESCE(t1.Cost_Group_Id, '') AS costGroupId,
           COALESCE(t1.Product_Line_Id, '') AS productLineId,
           COALESCE(t1.Wc_Group_Id, '') AS wcGroupId,
           COALESCE(t1.Home_Venue, '') AS homeVenue,
           COALESCE(t1.Is_Auto_Timecard_Refresh, 0) AS isAutoTimecardRefresh,
           COALESCE(t1.Is_Send_Check_To_Client, 0) AS isSendCheckToClient,
           COALESCE(t1.Check_Stub_Detail, 'none') AS checkStubDetail,
           COALESCE(t1.Is_No_Billing_Cutoffs, 0) AS isNoBillingCutoffs,
           COALESCE(t1.Project_Category_Id, '') AS projectCategoryId,
           t1.Is_Allow_Employee_Punches AS isAllowEmployeePunch,
           t1.Is_Force_Sui_On_Res AS isForceSuiOnRes,
           t1.Is_Force_Wc_On_Res AS isForceWcOnRes,
           t1.Is_Force_No_Fringe_Calc AS isForceNoFringeCalc,
           t1.Is_No_Bill_Futa_Cr AS isNoBillFutaCr,
           t1.Is_Active AS isActive,
           t1.External_Client_Id AS externalClientId,
           t1.External_Client_Id_Len AS externalClientIdLen,
           COALESCE(t1.Credit_Limit, 0) AS creditLimit,
           COALESCE(t1.Credit_Terms, '') AS creditTerms,
           COALESCE(CONVERT(VARCHAR, t1.Created_On, 121), 'UNKNOWN') AS createDate,
           COALESCE(t1.Start_Of_Work_Period, '') AS startOfWorkPeriod,
           t1.Has_Outstanding_Balance AS isHasOutstandingBalance,
           t1.Is_Deleted AS deleted,
           dpt.Department_Id AS departmentId,
           dpt.Department_Name AS amDepartment,
           t1.Update_Count AS updateCount,
           COALESCE(t1.Updated_On, '') AS updateDatetime,
           (
               SELECT COUNT(*)
               FROM CapsPay.Cl_Project p
               WHERE p.Client_Id = t1.Client_Id
                     AND p.Is_Deleted = 0
           ) AS projectCount,
           t1.Is_Wage_Base_Per_Client AS wageBasePerClient,
           t1.Fein_Number AS feinNumber,
           (
               SELECT COALESCE(COUNT(Invoice_Group_Id), '0')
               FROM CapsPay.Pr_Invoice_Group ig
               WHERE ig.Client_Id = t1.Client_Id
                     AND ig.Is_Deleted = 0
                     AND ig.Is_Finalized = 1
           ) AS invoiceGroupCount,
           t1.Is_Sick_Time_Accrual AS isSickTimeAccrual,
           ISNULL(t1.ACH_Debit_Consolidate_To_One_Transaction, 0) AS isACHDebitConsolidateToOneTransaction,
           ISNULL(t1.ACH_Debit_Special_Requirements, 0) AS isACHDebitSpecialRequirements,
           t1.Is_Allow_Special_Character_TK_Values AS isAllowSpecialCharacterTKValues,
           t1.ACH_Debit_Notes AS achDebitNotes,
           t1.Client_Org_Id AS clientOrgId,
           t1.Parent_Client_Org_Id AS parentClientOrgId,
           ISNULL(t1.Is_Enabled_For_Automation, 0) AS isEnabledForAutomation,
           ISNULL(t1.Is_Studio_Plus_Folder_Created, 0) AS isOnboardedToStudioPlus,
		   ISNULL(t1.Is_Pay_Sheet_Per_Timecard, 0) AS isPaySheetPerTimecard,
		   ISNULL(t1.is_standard_time, 0) AS isStandardTime
    FROM CapsPay.Cl_Client t1 WITH (NOLOCK)
        LEFT JOIN CapsPay.Cl_Client_Type clt WITH (NOLOCK)
            ON clt.Client_Type_Id = t1.Client_Type_Id
               AND clt.Is_Deleted = 0
        LEFT JOIN CapsPay.Cl_Project_Special_Rule psr WITH (NOLOCK)
            ON t1.Project_Special_Rule_Id = psr.Project_Special_Rule_Id
               AND psr.Is_Deleted = 0
        LEFT OUTER JOIN CapsPay.Sys_Security_User t2 WITH (NOLOCK)
            ON t1.Updated_By = t2.Security_User_Id
        LEFT OUTER JOIN CapsPay.Sys_Security_User t3 WITH (NOLOCK)
            ON t3.Security_User_Id = @P_User_id
        LEFT OUTER JOIN CapsPay.Cl_Department dpt WITH (NOLOCK)
            ON dpt.Department_Id = t1.Department_Id
               AND dpt.Is_Deleted = 0
    WHERE t1.Is_Deleted = 0
          AND t1.Client_Id = @P_Client_id
          AND
          (
              EXISTS
    (
        SELECT 1
        FROM CapsPay.Sys_Security_User
        WHERE Security_User_Id = @P_User_id
              AND Is_Deleted = 0
              AND Is_Active = 1
              AND Is_External_For_All_Clients = 1
    )
              OR EXISTS
    (
        SELECT 1
        FROM CapsPay.Sys_Security_User
        WHERE Security_User_Id = @P_User_id
              AND Is_Deleted = 0
              AND Is_Active = 1
              AND Client_Id = @P_Client_id
    )
          );
END;