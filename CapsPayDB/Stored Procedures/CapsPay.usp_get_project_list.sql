SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_get_project_list] (@P_Client_Id    INT,
                                                   @P_Project_Id   INT,
                                                   @P_Order_By     VARCHAR(100),
                                                   @P_Page_Offset  SMALLINT,
                                                   @P_Page_Limit   SMALLINT,
                                                   @P_Filter_Param VARCHAR(200))
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @Sql NVARCHAR(4000);

      IF OBJECT_ID('tempdb..#tmp_pre_results') IS NOT NULL
        DROP TABLE #tmp_pre_results

      IF OBJECT_ID('tempdb..#tmp_proj_loc') IS NOT NULL
        DROP TABLE #tmp_proj_loc

      IF OBJECT_ID('tempdb..#project_list') IS NOT NULL
        DROP TABLE #project_list

      IF OBJECT_ID('tempdb..#tmp_projects') IS NOT NULL
        DROP TABLE #tmp_projects

      IF OBJECT_ID('tempdb..#tmp_results') IS NOT NULL
        DROP TABLE #tmp_results

      SELECT *
      INTO   #tmp_proj_loc
      FROM   (SELECT     projloc.project_id,
                         projloc.project_location_id,
                         projloc.location_id,
                         projloc.state AS location_state,
                         projloc.zip,
                         projloc.geocode,
                         projloc.update_count AS updatecount,
                         row_number()
                           OVER (
                             Partition BY proj.project_id
                             ORDER BY projloc.project_location_id ASC ) AS ROWNUM
              FROM       Capspay.Cl_Project_Location projloc
              INNER JOIN Capspay.Cl_Project proj ON proj.project_id = projloc.project_id
                                                    AND projloc.is_deleted = 0
              WHERE      proj.client_id = @P_Client_Id
                         AND proj.is_deleted = 0) AS a
      WHERE  a.rownum <= 4;

      CREATE INDEX Ix_#tmp_proj_loc_project_id
        ON #tmp_proj_loc(project_id)
        Include(Project_location_id, Location_state, Geocode, Zip, Updatecount);

      SELECT          loc1.project_location_id AS projectLocationId1,
                      loc2.project_location_id AS projectLocationId2,
                      loc3.project_location_id AS projectLocationId3,
                      loc4.project_location_id AS projectLocationId4,
                      loc1.location_id AS locationId1,
                      loc2.location_id AS locationId2,
                      loc3.location_id AS locationId3,
                      loc4.location_id AS locationId4,
                      loc1.location_state AS locationState1,
                      loc2.location_state AS locationState2,
                      loc3.location_state AS locationState3,
                      loc4.location_state AS locationState4,
                      loc1.geocode AS locationGeocode1,
                      loc2.geocode AS locationGeocode2,
                      loc3.geocode AS locationGeocode3,
                      loc4.geocode AS locationGeocode4,
                      loc1.zip AS locationZip1,
                      loc2.zip AS locationZip2,
                      loc3.zip AS locationZip3,
                      loc4.zip AS locationZip4,
                      loc1.updatecount AS projectLocationUpdateCount1,
                      loc2.updatecount AS projectLocationUpdateCount2,
                      loc3.updatecount AS projectLocationUpdateCount3,
                      loc4.updatecount AS projectLocationUpdateCount4,
                      t1.project_id AS projectId,
                      t1.proj_name AS projectName,
                      t1.description AS description,
                      ct.contract_type_id AS contractTypeId,
                      ct.contract_type AS contractType,
                      bt.budget_type AS budget,
                      bt.budget_type_id AS budgetTypeId,
                      COALESCE(t1.is_allow_walking_meals, 1) AS isAllowWalkingMeals,
                      t1.is_waive_mp AS isWaiveMP,
                      t1.is_no_billing_cutoffs AS isNoBillingCutOffs,
                      t1.is_option_to_waive_mp AS isOptionToWaiveMP,
                      t1.job_number AS jobNumber,
                      t1.is_use_french_hours AS isUseFrenchHours,
                      t1.is_ignore_premium_ot AS isIgnorePremiumOT,
                      t1.is_force_zero_scale AS isForceZeroScale,
                      t1.is_active AS isActive,
                      t1.contact_name AS contactName,
                      t1.contact_email AS contactEmail,
                      t1.contact_phone AS contactPhone,
                      t1.start_of_producers_week AS startOfProducersWeek,
                      t1.am_job_num AS amJobNumber,
                      tks.tracking_key_set_id AS trackingKeySetId,
                      t1.client_id AS clientId,
                      COALESCE(hl.hire_location_id, '') AS hireLocationId,
                      t1.is_allow_pay_below_scale AS isAllowPayBelowScale,
                      dpt.department_id AS departmentId,
                      dpt.department_name AS amDepartment,
					  COALESCE(t1.product_line_id, 0) AS productLineId,
                      COALESCE(t1.default_work_zone, '') AS defaultWorkZone,
                      COALESCE(t1.is_default_on_prod, '0') AS isDefaultOnProd,
                      COALESCE(t1.default_time_in, '0') AS defaultTimeIn,
                      COALESCE(t1.default_time_m1_out, '0') AS defaultTimeM1Out,
                      COALESCE(t1.default_time_m1_in, '0') AS defaultTimeM1In,
                      COALESCE(t1.default_time_out, '0') AS defaultTimeOut,
                      pc.project_category_id AS projectCategoryId,
                      COALESCE(pc.project_category, '') AS projectCategory,
                      psr.project_special_rule_id AS projectSpecialRuleId,
                      COALESCE(psr.project_special_rule, '') AS projectSpecialRule,
                      COALESCE(usr.user_id, '') AS projectUserId,
                      t1.is_use_costcode_mapping AS isUseCostCodeMapping,
                      t1.is_travel_at_ot_prem_rate AS isTravelAtOTpremiumRate,
                      t1.is_deleted AS deleted,
                      t1.update_count AS updateCount,
                      t1.updated_on AS updateDatetime,
                      t1.updated_by AS updateUser,
                      COALESCE(usr2.user_id, '') AS userId,
                      COALESCE(pl.project_location_id, '-1') AS idProjectLocation,
                      COALESCE(pl.location_id, '-1') AS idLocation,
                      COALESCE(pl.zip, '') AS locationZip,
                      COALESCE(pl.state, '') AS locationState,
                      COALESCE(pl.geocode, '') AS locationGeocode,
                      COALESCE(pl.update_count, '0') AS plUpdateCount,
                      COALESCE(rg.report_group_id, '0') AS reportGroupId,
                      t1.principal_photo_start_date AS principalPhotoStartDate,
                      COALESCE(t1.is_other_pay, '1') AS isSession,
                      COALESCE(cpjn.client_prod_job_num_id, 0) AS clientProductionJobNumberId,
                      t1.signatory_number AS signatoryNumber,
                      COALESCE(cbc.client_billing_contact_id, 0) AS clientBillingContactId,
                      COALESCE(wc.wc_group_id, 0) AS wcGroupId,
                      COALESCE(cg.cost_group_id, '') AS costGroupId,
                      COALESCE(t1.default_tk1_val, '') AS defaultTK1Value,
                      COALESCE(t1.default_tk2_val, '') AS defaultTK2Value,
                      COALESCE(t1.default_tk3_val, '') AS defaultTK3Value,
                      COALESCE(t1.default_tk4_val, '') AS defaultTK4Value,
                      COALESCE(t1.default_tk5_val, '') AS defaultTK5Value,
                      COALESCE(t1.default_tk6_val, '') AS defaultTK6Value,
                      COALESCE(t1.default_tk7_val, '') AS defaultTK7Value,
                      COALESCE(t1.default_tk8_val, '') AS defaultTK8Value,
                      COALESCE(t1.default_tk9_val, '') AS defaultTK9Value,
                      COALESCE(t1.default_tk10_val, '') AS defaultTK10Value,
                      COALESCE(tks.tk1_name, '') AS tk1Name,
                      COALESCE(tks.is_tk1_allow, '0') AS tk1Allow,
                      COALESCE(tks.tk2_name, '') AS tk2Name,
                      COALESCE(tks.is_tk2_allow, '0') AS tk2Allow,
                      COALESCE(tks.tk3_name, '') AS tk3Name,
                      COALESCE(tks.is_tk3_allow, '0') AS tk3Allow,
                      COALESCE(tks.tk4_name, '') AS tk4Name,
                      COALESCE(tks.is_tk4_allow, '0') AS tk4Allow,
                      COALESCE(tks.tk5_name, '') AS tk5Name,
                      COALESCE(tks.is_tk5_allow, '0') AS tk5Allow,
                      COALESCE(tks.tk6_name, '') AS tk6Name,
                      COALESCE(tks.is_tk6_allow, '0') AS tk6Allow,
                      COALESCE(tks.tk7_name, '') AS tk7Name,
                      COALESCE(tks.is_tk7_allow, '0') AS tk7Allow,
                      COALESCE(tks.tk8_name, '') AS tk8Name,
                      COALESCE(tks.is_tk8_allow, '0') AS tk8Allow,
                      COALESCE(tks.tk9_name, '') AS tk9Name,
                      COALESCE(tks.is_tk9_allow, '0') AS tk9Allow,
                      COALESCE(tks.tk10_name, '') AS tk10Name,
                      COALESCE(tks.is_tk10_allow, '0') AS tk10Allow,
                      batches.num_batches AS numberOfBatches,
                      t1.is_cfwt_exempt AS isCFWTExempt,
                      t1.is_sick_time_accrual AS isSickTimeAccrual,
                      t2.is_sick_time_accrual AS isSickTimeAccrualForClient,
                      COALESCE(df.disk_format_id, '') AS diskFormatId,
                      COALESCE(t1.credit_terms, '') AS creditTerms,
					  t1.garnishment_work_week AS garnishmentWorkWeek,
					  t1.is_allow_special_character_tk_values AS isAllowSpecialCharacterTKValues,
                      t1.CC_Project AS ccProjectNumber,
					  NULL AS offsetRecordCount,
                      '01-details' AS detail_type,
					  t1.Pay_Frequency AS payFrequency,
					  t1.Extras_Project_Type_Id AS extrasProjectTypeId,
					  t1.Is_Tax_Incentive_Project AS isTaxIncentiveProject,
					  t1.Is_Exclude_From_WComp_Validation AS isExcludeFromWCompValidation,
					  t1.Is_Studio_Plus_Folder_Created AS isOnboardedToStudioPlus,
					  t2.Client_Name AS clientname,
					  ISNULL(t1.Is_White_Listed_In_IPCP,0) AS isWhiteListedInIPCP,
                      ISNULL(t1.IPCP_Assessment_Type,0) AS ipcpAssessmentType,
					  ISNULL(t1.Is_Use_Nondiscretionary_Paycodes, 0) AS isUseNondiscretionaryPaycodes,
					  t1.Tenant_Id AS tenantId,
					  t1.source AS source,
					  ISNULL(t1.Is_Pay_Sheet_Per_Timecard, 0) AS isPaySheetPerTimecard,
					  t1.Estimated_Wrap_Date AS estimatedWrapDate,
					  t1.[start_date] AS startDate,
                      t1.Project_End_Date AS projectEndDate,
					  ISNULL(t1.Is_Standard_Time, 0)  AS isStandardTime,
					  ISNULL(t1.Is_111_Line_Producer_OT_Approved, 0) AS is111LineProducerOtApproved,
					  ISNULL(t1.Is_111_MP_Approved, 0) AS is111MpApproved
      INTO            #project_list
      FROM            Capspay.Cl_Project t1 WITH ( Nolock )
      LEFT JOIN       Capspay.Cl_Project_Special_Rule psr WITH ( Nolock ) ON t1.project_special_rule_id = psr.project_special_rule_id
                                                                             AND psr.is_deleted = 0
      LEFT JOIN       Capspay.Cl_Project_Category pc WITH ( Nolock ) ON t1.project_category_id = pc.project_category_id
                                                                        AND pc.is_deleted = 0
      LEFT JOIN       Capspay.Hg_Contract_Type ct WITH ( Nolock ) ON t1.contract_type_id = ct.contract_type_id
                                                                     AND ct.is_deleted = 0
      LEFT JOIN       Capspay.Cl_Budget_Type bt WITH ( Nolock ) ON t1.budget_type_id = bt.budget_type_id
                                                                   AND bt.is_deleted = 0
      LEFT OUTER JOIN Capspay.Cl_Project_Location pl WITH ( Nolock ) ON t1.project_id = pl.project_id
                                                                        AND pl.is_deleted = 0
      LEFT OUTER JOIN (SELECT project_id,
                              MIN(security_user_id) AS security_user_id
                       FROM   Capspay.Sys_Security_User u1 WITH ( Nolock )
                       WHERE  u1.is_deleted = 0 AND (@P_Project_Id IS NULL OR project_id=@P_Project_Id)
                       GROUP  BY
                        u1.project_id) umax ON t1.project_id = umax.project_id
      LEFT OUTER JOIN Capspay.Sys_Security_User usr WITH ( Nolock ) ON umax.security_user_id = usr.security_user_id
      LEFT OUTER JOIN Capspay.Sys_Security_User usr2 WITH ( Nolock ) ON usr2.security_user_id = t1.updated_by
      LEFT OUTER JOIN Capspay.Su_Tracking_Key_Set tks WITH ( Nolock ) ON t1.tracking_key_set_id = tks.tracking_key_set_id
                                                                         AND tks.is_deleted = 0
      LEFT OUTER JOIN (SELECT project_id,
                              COUNT(*) AS num_batches
                       FROM   Capspay.Pa_Batch bax WITH ( Nolock )
                       WHERE  bax.is_deleted = 0 AND (@P_Project_Id IS NULL OR project_id=@P_Project_Id)
                       GROUP  BY
                        project_id) batches ON batches.project_id = t1.project_id
      LEFT OUTER JOIN Capspay.Cl_Client t2 WITH ( Nolock ) ON t1.client_id = t2.client_id AND (@P_Client_Id IS NULL OR t2.Client_Id=@P_Client_Id)
      LEFT OUTER JOIN #tmp_proj_loc AS loc1 ON loc1.project_id = t1.project_id
                                               AND loc1.rownum = 1
      LEFT OUTER JOIN #tmp_proj_loc AS loc2 ON loc2.project_id = t1.project_id
                                               AND loc2.rownum = 2
      LEFT OUTER JOIN #tmp_proj_loc AS loc3 ON loc3.project_id = t1.project_id
                                               AND loc3.rownum = 3
      LEFT OUTER JOIN #tmp_proj_loc AS loc4 ON loc4.project_id = t1.project_id
                                               AND loc4.rownum = 4
      LEFT OUTER JOIN Capspay.Cl_Department dpt ON dpt.department_id = t1.department_id
                                                   AND dpt.is_deleted = 0
      LEFT OUTER JOIN Capspay.Ax_Disk_Format df ON df.disk_format_id = t1.disk_format_id
                                                   AND df.is_deleted = 0
      LEFT OUTER JOIN Capspay.Cf_Wc_Group wc ON wc.wc_group_id = t1.wc_group_id
                                                AND wc.is_deleted = 0
      LEFT OUTER JOIN Capspay.Cc_Cost_Group cg ON cg.cost_group_id = t1.cost_group_id
                                                  AND cg.is_deleted = 0
      LEFT OUTER JOIN Capspay.Cl_Client_Prod_Job_Num cpjn ON cpjn.client_prod_job_num_id = t1.client_prod_job_num_id
                                                             AND cpjn.is_deleted = 0
      LEFT OUTER JOIN Capspay.Rp_Report_Group rg ON rg.report_group_id = t1.report_group_id
                                                    AND rg.is_deleted = 0
      LEFT OUTER JOIN Capspay.Su_Hire_Location hl ON hl.hire_location_id = t1.hire_location_id
                                                     AND hl.is_deleted = 0
      LEFT JOIN       Capspay.Cl_Client_Billing_Contact cbc ON cbc.client_billing_contact_id = t1.client_billing_contact_id
                                                               AND cbc.is_deleted = 0
      WHERE           t1.is_deleted = 0
                      AND t1.client_id = @P_Client_Id
                      AND (@P_Project_Id IS NULL
                            OR t1.project_id = @P_Project_Id)
      ORDER           BY
        t1.proj_name,
        pl.project_location_id;

      SELECT TOP 0 *
      INTO   #tmp_pre_results
      FROM   #project_list;

      SET @Sql = 'INSERT INTO #tmp_pre_results Select * From #project_list Where 1=1 '
                 + @P_Filter_Param


      EXEC sp_executesql
        @Sql;

      CREATE INDEX Ix_#tmp_pre_results_projectid
        ON [dbo].[#tmp_pre_results] ([projectid])
        Include ([projectLocationId1], [projectLocationId2], [projectLocationId3], [projectLocationId4], [locationId1], [locationId2], [locationId3], [locationId4], [locationState1], [locationState2],
      [locationState3], [locationState4], [locationGeocode1], [locationGeocode2], [locationGeocode3], [locationGeocode4], [locationZip1], [locationZip2], [locationZip3], [locationZip4],
      [projectLocationUpdateCount1], [projectLocationUpdateCount2], [projectLocationUpdateCount3], [projectLocationUpdateCount4], [projectName], [description], [contractTypeId], [contractType],
      [budget]
      , [budgetTypeId], [isAllowWalkingMeals], [isWaiveMP], [isNoBillingCutOffs], [isOptionToWaiveMP], [jobNumber], [isUseFrenchHours], [isIgnorePremiumOT], [isForceZeroScale], [isActive],
      [contactName]
      , [contactEmail], [contactPhone], [startOfProducersWeek], [amJobNumber], [trackingKeySetId], [clientId], [hireLocationId], [isAllowPayBelowScale], [departmentId], [amDepartment], [productLineId],
      [defaultWorkZone]
      , [isDefaultOnProd], [defaultTimeIn], [defaultTimeM1Out], [defaultTimeM1In], [defaultTimeOut], [projectCategoryId], [projectCategory], [projectSpecialRuleId], [projectSpecialRule],
      [projectUserId]
      , [isUseCostCodeMapping], [isTravelAtOTpremiumRate], [deleted], [updateCount], [updateDatetime], [updateUser], [userId], [idProjectLocation], [idLocation], [locationZip], [locationState],
      [locationGeocode], [plUpdateCount], [reportGroupId], [principalPhotoStartDate], [isSession], [clientProductionJobNumberId], [signatoryNumber], [clientBillingContactId], [wcGroupId],
      [costGroupId],
      [defaultTK1Value], [defaultTK2Value], [defaultTK3Value], [defaultTK4Value], [defaultTK5Value], [defaultTK6Value], [defaultTK7Value], [defaultTK8Value], [defaultTK9Value], [defaultTK10Value],
      [tk1Name], [tk1Allow], [tk2Name], [tk2Allow], [tk3Name], [tk3Allow], [tk4Name], [tk4Allow], [tk5Name], [tk5Allow], [tk6Name], [tk6Allow], [tk7Name], [tk7Allow], [tk8Name], [tk8Allow], [tk9Name],
      [tk9Allow], [tk10Name], [tk10Allow], [numberOfBatches], [isCFWTExempt], [isSickTimeAccrual], [isSickTimeAccrualForClient], [diskFormatId], [creditTerms], [offsetRecordCount], [detail_type])

	 CREATE INDEX IX_#tmp_pre_results_project_location_id1 ON #tmp_pre_results(projectLocationId1)
	 CREATE INDEX IX_#tmp_pre_results_project_location_id2 ON #tmp_pre_results(projectLocationId2)
	 CREATE INDEX IX_#tmp_pre_results_project_location_id3 ON #tmp_pre_results(projectLocationId3)
	 CREATE INDEX IX_#tmp_pre_results_project_location_id4 ON #tmp_pre_results(projectLocationId4)

	 SELECT DISTINCT projectLocationId1
	 INTO #tmp_projectLocationId1_in_use 
	 FROM (
	 SELECT DISTINCT t.projectLocationId1
	 FROM #tmp_pre_results t
	 WHERE EXISTS(SELECT * From CapsPay.Tc_Timecard_Header tch WHERE t.projectLocationId1=tch.Project_Location_Id AND tch.Is_Deleted=0) AND t.projectLocationId1 IS NOT NULL
	 UNION ALL
	 SELECT DISTINCT t.projectLocationId1
	 FROM #tmp_pre_results t
	 WHERE EXISTS(SELECT * From CapsPay.Tc_Timecard_Day tch WHERE t.projectLocationId1=tch.Project_Location_Id AND tch.Is_Deleted=0) AND t.projectLocationId1 IS NOT NULL
	 UNION ALL
	 SELECT DISTINCT t.projectLocationId1
	 FROM #tmp_pre_results t
	 WHERE EXISTS(SELECT * From CapsPay.tc_timecard_gross tch WHERE t.projectLocationId1=tch.Project_Location_Id AND tch.Is_Deleted=0) AND t.projectLocationId1 IS NOT NULL
	 UNION ALL
	 SELECT DISTINCT t.projectLocationId1
	 FROM #tmp_pre_results t
	 WHERE EXISTS(SELECT * From CapsPay.tc_expense tch WHERE t.projectLocationId1=tch.Project_Location_Id AND tch.Is_Deleted=0) AND t.projectLocationId1 IS NOT NULL) AS a

	 SELECT DISTINCT projectLocationId2
	 INTO #tmp_projectLocationId2_in_use
	 FROM (
	 SELECT DISTINCT t.projectLocationId2
	 FROM #tmp_pre_results t
	 WHERE EXISTS(SELECT * From CapsPay.Tc_Timecard_Header tch WHERE t.projectLocationId2=tch.Project_Location_Id AND tch.Is_Deleted=0) AND t.projectLocationId2 IS NOT NULL
	 UNION ALL
	 SELECT DISTINCT t.projectLocationId2
	 FROM #tmp_pre_results t
	 WHERE EXISTS(SELECT * From CapsPay.Tc_Timecard_Day tch WHERE t.projectLocationId2=tch.Project_Location_Id AND tch.Is_Deleted=0) AND t.projectLocationId2 IS NOT NULL
	 UNION ALL
	 SELECT DISTINCT t.projectLocationId2
	 FROM #tmp_pre_results t
	 WHERE EXISTS(SELECT * From CapsPay.tc_timecard_gross tch WHERE t.projectLocationId2=tch.Project_Location_Id AND tch.Is_Deleted=0) AND t.projectLocationId2 IS NOT NULL
	 UNION ALL
	 SELECT DISTINCT t.projectLocationId2
	 FROM #tmp_pre_results t
	 WHERE EXISTS(SELECT * From CapsPay.tc_expense tch WHERE t.projectLocationId2=tch.Project_Location_Id AND tch.Is_Deleted=0) AND t.projectLocationId2 IS NOT NULL) AS a

	 SELECT DISTINCT projectLocationId3
	 INTO #tmp_projectLocationId3_in_use
	 FROM (
	 SELECT DISTINCT t.projectLocationId3
	 FROM #tmp_pre_results t
	 WHERE EXISTS(SELECT * From CapsPay.Tc_Timecard_Header tch WHERE t.projectLocationId3=tch.Project_Location_Id AND tch.Is_Deleted=0) AND t.projectLocationId3 IS NOT NULL
	 UNION ALL
	 SELECT DISTINCT t.projectLocationId3
	 FROM #tmp_pre_results t
	 WHERE EXISTS(SELECT * From CapsPay.Tc_Timecard_Day tch WHERE t.projectLocationId3=tch.Project_Location_Id AND tch.Is_Deleted=0) AND t.projectLocationId3 IS NOT NULL
	 UNION ALL
	 SELECT DISTINCT t.projectLocationId3
	 FROM #tmp_pre_results t
	 WHERE EXISTS(SELECT * From CapsPay.Tc_Timecard_Day tch WHERE t.projectLocationId3=tch.Project_Location_Id AND tch.Is_Deleted=0) AND t.projectLocationId3 IS NOT NULL
	 UNION ALL
	 SELECT DISTINCT t.projectLocationId3
	 FROM #tmp_pre_results t
	 WHERE EXISTS(SELECT * From CapsPay.tc_expense tch WHERE t.projectLocationId3=tch.Project_Location_Id AND tch.Is_Deleted=0) AND t.projectLocationId3 IS NOT NULL) AS a

	 SELECT DISTINCT projectLocationId4
	 INTO #tmp_projectLocationId4_in_use
	 FROM (
	 SELECT DISTINCT t.projectLocationId4
	 FROM #tmp_pre_results t
	 WHERE EXISTS(SELECT * From CapsPay.Tc_Timecard_Header tch WHERE t.projectLocationId4=tch.Project_Location_Id AND tch.Is_Deleted=0) AND t.projectLocationId4 IS NOT NULL
	 UNION ALL
	 SELECT DISTINCT t.projectLocationId4
	 FROM #tmp_pre_results t
	 WHERE EXISTS(SELECT * From CapsPay.Tc_Timecard_Day tch WHERE t.projectLocationId4=tch.Project_Location_Id AND tch.Is_Deleted=0) AND t.projectLocationId4 IS NOT NULL
	 UNION ALL
	 SELECT DISTINCT t.projectLocationId4
	 FROM #tmp_pre_results t
	 WHERE EXISTS(SELECT * From CapsPay.tc_timecard_gross tch WHERE t.projectLocationId4=tch.Project_Location_Id AND tch.Is_Deleted=0) AND t.projectLocationId4 IS NOT NULL
	 UNION ALL
	 SELECT DISTINCT t.projectLocationId4
	 FROM #tmp_pre_results t
	 WHERE EXISTS(SELECT * From CapsPay.tc_expense tch WHERE t.projectLocationId4=tch.Project_Location_Id AND tch.Is_Deleted=0) AND t.projectLocationId4 IS NOT NULL) AS a


	   ALTER TABLE #tmp_pre_results
        ADD isPL1InUse BIT DEFAULT 0;

      ALTER TABLE #tmp_pre_results
        ADD isPL2InUse BIT DEFAULT 0;

      ALTER TABLE #tmp_pre_results
        ADD isPL3InUse BIT DEFAULT 0;

      ALTER TABLE #tmp_pre_results
        ADD isPL4InUse BIT DEFAULT 0;

      SELECT TOP 0 *
      INTO   #tmp_results
      FROM   #tmp_pre_results;


      --ALTER TABLE #tmp_pre_results
      --  ADD id INT IDENTITY;

      ALTER TABLE #tmp_results
        ADD id INT IDENTITY;

	   UPDATE #tmp_pre_results
	   SET isPL1InUse=1
	   FROM #tmp_pre_results t
	   INNER JOIN #tmp_projectLocationId1_in_use p1 ON t.projectLocationId1 = p1.projectLocationId1

	   UPDATE #tmp_pre_results
	   SET isPL2InUse=1
	   FROM #tmp_pre_results t
	   INNER JOIN #tmp_projectLocationId2_in_use p2 ON t.projectLocationId2 = p2.projectLocationId2

	   UPDATE #tmp_pre_results
	   SET isPL3InUse=1
	   FROM #tmp_pre_results t
	   INNER JOIN #tmp_projectLocationId3_in_use p3 ON t.projectLocationId3 = p3.projectLocationId3

	   UPDATE #tmp_pre_results
	   SET isPL4InUse=1
	   FROM #tmp_pre_results t
	   INNER JOIN #tmp_projectLocationId4_in_use p4 ON t.projectLocationId4 = p4.projectLocationId4

      CREATE TABLE #tmp_projects
        (
           id            INT IDENTITY,
           orderbycolumn VARCHAR(4000),
           projectid     INT
        )

      SET @Sql = 'INSERT Into #tmp_projects Select distinct '
                 + isnull(SUBSTRING(@P_Order_By, 1, LEN(@P_Order_By)-3), 'projectId')
                 + ',projectId  From #tmp_pre_results'
                 + ' ORDER BY '
                 + isnull(@P_Order_By, 'projectId')
                 + ',projectId OFFSET '
                 + CONVERT(VARCHAR, @P_Page_Offset)
                 + ' ROWS FETCH NEXT '
                 + CONVERT(VARCHAR, @P_Page_Limit)
                 + ' ROWS ONLY';

      EXEC sp_executesql
        @Sql;

      SET @Sql = 'INSERT INTO #tmp_results Select t.* From #tmp_pre_results t join #tmp_projects p on t.projectId=p.projectId order by id'

      EXEC sp_executesql
        @Sql;

      INSERT INTO #tmp_results
	  (
	  projectLocationId1,  
	  projectLocationId2,
	  projectLocationId3,
	  projectLocationId4,
	  locationId1,
	  locationId2,
	  locationId3,
	  locationId4,
	  locationState1,
	  locationState2,
	  locationState3,
	  locationState4,
	  locationGeocode1,
	  locationGeocode2,
	  locationGeocode3,
	  locationGeocode4,
	  locationZip1,
	  locationZip2,
	  locationZip3,
	  locationZip4,
	  projectLocationUpdateCount1,
	  projectLocationUpdateCount2,
	  projectLocationUpdateCount3,
	  projectLocationUpdateCount4,
	  projectId,
	  projectName,
	  description,
	  contractTypeId,
	  contractType,
	  budget,
	  budgetTypeId,
	  isAllowWalkingMeals,
	  isWaiveMP,
	  isNoBillingCutOffs,
	  isOptionToWaiveMP,
	   jobNumber,
	  isUseFrenchHours,
	  isIgnorePremiumOT,
	  isForceZeroScale,
	  isActive,
	  contactName,
	  contactEmail,
	  contactPhone,
	  startOfProducersWeek,
	  amJobNumber,
	  trackingKeySetId,
	  clientId,
	  hireLocationId,
	  isAllowPayBelowScale,
	  departmentId,
	  amDepartment,
	  productLineId,
	  defaultWorkZone,
	  isDefaultOnProd,
	  defaultTimeIn,
	  defaultTimeM1Out,
	  defaultTimeM1In,
	  defaultTimeOut,
	  projectCategoryId,
	  projectCategory,
	  projectSpecialRuleId,
	  projectSpecialRule,
	  projectUserId,
	  isUseCostCodeMapping,
	  isTravelAtOTpremiumRate,
	  deleted,
	  updateCount,
	  updateDatetime,
	  updateUser,
	  userId,
	  idProjectLocation,
	  idLocation,
	  locationZip,
	  locationState,
	  locationGeocode,
	  plUpdateCount,
	  reportGroupId,
	  principalPhotoStartDate,
	  isSession,
	  clientProductionJobNumberId,
	  signatoryNumber,
	  clientBillingContactId,
	  wcGroupId,
	  costGroupId,
	  defaultTK1Value,
	  defaultTK2Value,
	  defaultTK3Value,
	  defaultTK4Value,
	  defaultTK5Value,
	  defaultTK6Value,
	  defaultTK7Value,
	  defaultTK8Value,
	  defaultTK9Value,
	  defaultTK10Value,
	  tk1Name,
	  tk1Allow,
	  tk2Name,
	  tk2Allow,
	  tk3Name,
	  tk3Allow,
	  tk4Name,
	  tk4Allow,
	  tk5Name,
	  tk5Allow,
	  tk6Name,
	  tk6Allow,
	  tk7Name,
	  tk7Allow,
	  tk8Name,
	  tk8Allow,
	  tk9Name,
	  tk9Allow,
	  tk10Name,
	  tk10Allow,
	  numberOfBatches,
	  isCFWTExempt,
	  isSickTimeAccrual,
	  isSickTimeAccrualForClient,
	  diskFormatId,
	  creditTerms,
	  garnishmentWorkWeek,
	  isAllowSpecialCharacterTKValues,
	  ccProjectNumber,
	  offsetRecordCount,
	  detail_type,
	  isPL1InUse,
	  isPL2InUse,
	  isPL3InUse,
	  isPL4InUse,
	  payFrequency,
	  extrasProjectTypeId,
	  isTaxIncentiveProject,
	  isExcludeFromWCompValidation,
	  isOnboardedToStudioPlus,
	  clientname,
	  isWhiteListedInIPCP,
	  ipcpAssessmentType,
	  isUseNondiscretionaryPaycodes,
	  tenantId,
	  source,
	  isPaySheetPerTimecard,
	  estimatedWrapDate,
	  startDate,
      projectEndDate,
	  isStandardTime,
	  is111LineProducerOtApproved,
	  is111MpApproved
	  )
      SELECT 0 AS projectLocationId1,
             0 AS projectLocationId2,
             0 AS projectLocationId3,
             0 AS projectLocationId4,
             0 AS locationId1,
             0 AS locationId2,
             0 AS locationId3,
             0 AS locationId4,
             '' AS locationState1,
             '' AS locationState2,
             '' AS locationState3,
             '' AS locationState4,
             '' AS locationGeocode1,
             '' AS locationGeocode2,
             '' AS locationGeocode3,
             '' AS locationGeocode4,
             '' AS locationZip1,
             '' AS locationZip2,
             '' AS locationZip3,
             '' AS locationZip4,
             0 AS projectLocationUpdateCount1,
             0 AS projectLocationUpdateCount2,
             0 AS projectLocationUpdateCount3,
             0 AS projectLocationUpdateCount4,
             0 AS projectId,
             '' AS projectName,
             '' AS description,
             0 AS contractTypeId,
             '' AS contractType,
             '' AS budget,
             0 AS budgetTypeId,
             0 AS isAllowWalkingMeals,
             0 AS isWaiveMP,
             0 AS isNoBillingCutOffs,
             0 AS isOptionToWaiveMP,
             '' AS jobNumber,
             0 AS isUseFrenchHours,
             0 AS isIgnorePremiumOT,
             0 AS isForceZeroScale,
             0 AS isActive,
             '' AS contactName,
             '' AS contactEmail,
             '' AS contactPhone,
             '' AS startOfProducersWeek,
             '' AS amJobNumber,
             0 AS trackingKeySetId,
             0 AS clientId,
             0 AS hireLocationId,
             0 AS isAllowPayBelowScale,
             0 AS departmentId,
             '' AS amDepartment,
			 0 AS productLineId,
             '' AS defaultWorkZone,
             0 AS isDefaultOnProd,
             0 AS defaultTimeIn,
             0 AS defaultTimeM1Out,
             0 AS defaultTimeM1In,
             0 AS defaultTimeOut,
             0 AS projectCategoryId,
             '' AS projectCategory,
             0 AS projectSpecialRuleId,
             '' AS projectSpecialRule,
             0 AS projectUserId,
             0 AS isUseCostCodeMapping,
             0 AS isTravelAtOTpremiumRate,
             '' AS deleted,
             '' AS updateCount,
             '' AS updateDatetime,
             '' AS updateUser,
             0 AS userId,
             '' AS idProjectLocation,
             0 AS idLocation,
             '' AS locationZip,
             '' AS locationState,
             '' AS locationGeocode,
             '' AS plUpdateCount,
             0 AS reportGroupId,
             '' AS principalPhotoStartDate,
             0 AS isSession,
             0 AS clientProductionJobNumberId,
             '' AS signatoryNumber,
             0 AS clientBillingContactId,
             0 AS wcGroupId,
             0 AS costGroupId,
             '' AS defaultTK1Value,
             '' AS defaultTK2Value,
             '' AS defaultTK3Value,
             '' AS defaultTK4Value,
             '' AS defaultTK5Value,
             '' AS defaultTK6Value,
             '' AS defaultTK7Value,
             '' AS defaultTK8Value,
             '' AS defaultTK9Value,
             '' AS defaultTK10Value,
             '' AS tk1Name,
             '' AS tk1Allow,
             '' AS tk2Name,
             '' AS tk2Allow,
             '' AS tk3Name,
             '' AS tk3Allow,
             '' AS tk4Name,
             '' AS tk4Allow,
             '' AS tk5Name,
             '' AS tk5Allow,
             '' AS tk6Name,
             '' AS tk6Allow,
             '' AS tk7Name,
             '' AS tk7Allow,
             '' AS tk8Name,
             '' AS tk8Allow,
             '' AS tk9Name,
             '' AS tk9Allow,
             '' AS tk10Name,
             '' AS tk10Allow,
             0 AS numberOfBatches,
             0 AS isCFWTExempt,
             0 AS isSickTimeAccrual,
             0 AS isSickTimeAccrualForClient,
             0 AS diskFormatId,
             '' AS creditTerms,
			 0 AS garnishmentWorkWeek,
			 0 AS isAllowSpecialCharacterTKValues,
			 '' AS ccProjectNumber,
             COUNT(DISTINCT projectid) AS offsetRecordCount,
             '02-Totals' AS detail_type,
			 0 AS isPL1InUse,
			 0 AS isPL2InUse,
			 0 AS isPL3InUse,
			 0 AS isPL4InUse,
			 '' AS payFrequency,
			 0 AS extrasProjectTypeId,
			 0 AS isTaxIncentiveProject,
			 0 AS isExcludeFromWCompValidation,
			 0 AS isOnboardedToStudioPlus,
			 '' AS clientname,
			 0  AS isWhiteListedInIPCP,
             0 AS  ipcpAssessmentType,
			 0 AS isUseNondiscretionaryPaycodes,
			 0 AS tenantId,
			 '' AS source,
			 0 AS isPaySheetPerTimecard,
			 '' AS estimatedWrapDate,
			 '' AS startDate,
            '' AS projectEndDate,
			'' AS isStandardTime,
			'' AS is111LineProducerOtApproved,
			'' AS is111MpApproved
      FROM   #tmp_pre_results;

      SELECT *
      FROM   #tmp_results
      ORDER  BY
        id;

      IF OBJECT_ID('tempdb..#tmp_proj_loc') IS NOT NULL
        DROP TABLE #tmp_proj_loc;

      IF OBJECT_ID('tempdb..#project_list') IS NOT NULL
        DROP TABLE #project_list;

      IF OBJECT_ID('tempdb..#tmp_results') IS NOT NULL
        DROP TABLE #tmp_results;
  END;

GO

