SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_get_project_list_external] (@P_Client_Id    INT,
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
      FROM   (SELECT     Projloc.project_id,
                         Projloc.project_location_id,
                         Projloc.location_id,
                         Projloc.state AS Location_state,
                         Projloc.zip,
                         Projloc.geocode,
                         Projloc.update_count AS Updatecount,
                         row_number()
                           OVER (
                             Partition BY Proj.project_id
                             ORDER BY Projloc.project_location_id ASC ) AS Rownum
              FROM       Capspay.Cl_Project_Location projloc
              INNER JOIN Capspay.Cl_Project proj ON Proj.project_id = Projloc.project_id
                                                    AND Projloc.is_deleted = 0
              WHERE      Proj.client_id = @P_Client_Id
                         AND Proj.is_deleted = 0) AS A
      WHERE  A.rownum <= 4;

      CREATE INDEX Ix_#tmp_proj_loc_project_id
        ON #tmp_proj_loc(project_id)
        Include(Project_location_id, Location_state, Geocode, Zip, Updatecount);

      SELECT          Loc1.project_location_id AS Projectlocationid1,
                      Loc2.project_location_id AS Projectlocationid2,
                      Loc3.project_location_id AS Projectlocationid3,
                      Loc4.project_location_id AS Projectlocationid4,
                      Loc1.location_id AS Locationid1,
                      Loc2.location_id AS Locationid2,
                      Loc3.location_id AS Locationid3,
                      Loc4.location_id AS Locationid4,
                      Loc1.location_state AS Locationstate1,
                      Loc2.location_state AS Locationstate2,
                      Loc3.location_state AS Locationstate3,
                      Loc4.location_state AS Locationstate4,
                      Loc1.geocode AS Locationgeocode1,
                      Loc2.geocode AS Locationgeocode2,
                      Loc3.geocode AS Locationgeocode3,
                      Loc4.geocode AS Locationgeocode4,
                      Loc1.zip AS Locationzip1,
                      Loc2.zip AS Locationzip2,
                      Loc3.zip AS Locationzip3,
                      Loc4.zip AS Locationzip4,
                      Loc1.updatecount AS Projectlocationupdatecount1,
                      Loc2.updatecount AS Projectlocationupdatecount2,
                      Loc3.updatecount AS Projectlocationupdatecount3,
                      Loc4.updatecount AS Projectlocationupdatecount4,
                      Proj.project_id AS Projectid,
                      Proj.proj_name AS Projectname,
                      Proj.description AS Description,
                      Ct.contract_type_id AS Contracttypeid,
                      Ct.contract_type AS Contracttype,
                      Bt.budget_type AS Budget,
                      Bt.budget_type_id AS Budgettypeid,
                      COALESCE(Proj.is_allow_walking_meals, 1) AS Isallowwalkingmeals,
                      Proj.is_waive_mp AS Iswaivemp,
                      Proj.is_no_billing_cutoffs AS Isnobillingcutoffs,
                      Proj.is_option_to_waive_mp AS Isoptiontowaivemp,
                      Proj.job_number AS Jobnumber,
                      Proj.is_use_french_hours AS Isusefrenchhours,
                      Proj.is_ignore_premium_ot AS Isignorepremiumot,
                      Proj.is_force_zero_scale AS Isforcezeroscale,
                      Proj.is_active AS Isactive,
                      Proj.contact_name AS Contactname,
                      Proj.contact_email AS Contactemail,
                      Proj.contact_phone AS Contactphone,
                      Proj.start_of_producers_week AS Startofproducersweek,
                      Proj.am_job_num AS Amjobnumber,
                      Tks.tracking_key_set_id AS Trackingkeysetid,
                      Proj.client_id AS Clientid,
                      COALESCE(Hl.hire_location_id, '') AS Hirelocationid,
                      Proj.is_allow_pay_below_scale AS Isallowpaybelowscale,
                      Dpt.department_id AS Departmentid,
                      Dpt.department_name AS Amdepartment,
					  COALESCE(Proj.product_line_id, 0) AS productLineId,
                      COALESCE(Proj.default_work_zone, '') AS Defaultworkzone,
                      COALESCE(Proj.is_default_on_prod, '0') AS Isdefaultonprod,
                      COALESCE(Proj.default_time_in, '0') AS Defaulttimein,
                      COALESCE(Proj.default_time_m1_out, '0') AS Defaulttimem1out,
                      COALESCE(Proj.default_time_m1_in, '0') AS Defaulttimem1in,
                      COALESCE(Proj.default_time_out, '0') AS Defaulttimeout,
                      Pc.project_category_id AS Projectcategoryid,
                      COALESCE(Pc.project_category, '') AS Projectcategory,
                      Psr.project_special_rule_id AS Projectspecialruleid,
                      COALESCE(Psr.project_special_rule, '') AS Projectspecialrule,
                      COALESCE(Usr.user_id, '') AS Projectuserid,
                      Proj.is_use_costcode_mapping AS Isusecostcodemapping,
                      Proj.is_travel_at_ot_prem_rate AS Istravelatotpremiumrate,
                      Proj.is_deleted AS Deleted,
                      Proj.update_count AS Updatecount,
                      Proj.updated_on AS Updatedatetime,
                      Proj.updated_by AS Updateuser,
                      COALESCE(Usr2.user_id, '') AS Userid,
                      COALESCE(Pl.project_location_id, '-1') AS Idprojectlocation,
                      COALESCE(Pl.location_id, '-1') AS Idlocation,
                      COALESCE(Pl.zip, '') AS Locationzip,
                      COALESCE(Pl.state, '') AS Locationstate,
                      COALESCE(Pl.geocode, '') AS Locationgeocode,
                      COALESCE(Pl.update_count, '0') AS Plupdatecount,
                      COALESCE(Rg.report_group_id, '0') AS Reportgroupid,
                      Proj.principal_photo_start_date AS Principalphotostartdate,
                      COALESCE(Proj.is_other_pay, '1') AS Issession,
                      COALESCE(Cpjn.client_prod_job_num_id, 0) AS Clientproductionjobnumberid,
                      Proj.signatory_number AS Signatorynumber,
                      COALESCE(Cbc.client_billing_contact_id, 0) AS Clientbillingcontactid,
                      COALESCE(Wc.wc_group_id, 0) AS Wcgroupid,
                      COALESCE(Cg.cost_group_id, '') AS Costgroupid,
                      COALESCE(Proj.default_tk1_val, '') AS Defaulttk1value,
                      COALESCE(Proj.default_tk2_val, '') AS Defaulttk2value,
                      COALESCE(Proj.default_tk3_val, '') AS Defaulttk3value,
                      COALESCE(Proj.default_tk4_val, '') AS Defaulttk4value,
                      COALESCE(Proj.default_tk5_val, '') AS Defaulttk5value,
                      COALESCE(Proj.default_tk6_val, '') AS Defaulttk6value,
                      COALESCE(Proj.default_tk7_val, '') AS Defaulttk7value,
                      COALESCE(Proj.default_tk8_val, '') AS Defaulttk8value,
                      COALESCE(Proj.default_tk9_val, '') AS Defaulttk9value,
                      COALESCE(Proj.default_tk10_val, '') AS Defaulttk10value,
                      COALESCE(Tks.tk1_name, '') AS Tk1name,
                      COALESCE(Tks.is_tk1_allow, '0') AS Tk1allow,
                      COALESCE(Tks.tk2_name, '') AS Tk2name,
                      COALESCE(Tks.is_tk2_allow, '0') AS Tk2allow,
                      COALESCE(Tks.tk3_name, '') AS Tk3name,
                      COALESCE(Tks.is_tk3_allow, '0') AS Tk3allow,
                      COALESCE(Tks.tk4_name, '') AS Tk4name,
                      COALESCE(Tks.is_tk4_allow, '0') AS Tk4allow,
                      COALESCE(Tks.tk5_name, '') AS Tk5name,
                      COALESCE(Tks.is_tk5_allow, '0') AS Tk5allow,
                      COALESCE(Tks.tk6_name, '') AS Tk6name,
                      COALESCE(Tks.is_tk6_allow, '0') AS Tk6allow,
                      COALESCE(Tks.tk7_name, '') AS Tk7name,
                      COALESCE(Tks.is_tk7_allow, '0') AS Tk7allow,
                      COALESCE(Tks.tk8_name, '') AS Tk8name,
                      COALESCE(Tks.is_tk8_allow, '0') AS Tk8allow,
                      COALESCE(Tks.tk9_name, '') AS Tk9name,
                      COALESCE(Tks.is_tk9_allow, '0') AS Tk9allow,
                      COALESCE(Tks.tk10_name, '') AS Tk10name,
                      COALESCE(Tks.is_tk10_allow, '0') AS Tk10allow,
                      Batches.num_batches AS Numberofbatches,
                      Proj.is_cfwt_exempt AS Iscfwtexempt,
                      Proj.is_sick_time_accrual AS Issicktimeaccrual,
                      T2.is_sick_time_accrual AS Issicktimeaccrualforclient,
                      COALESCE(Df.disk_format_id, '') AS Diskformatid,
                      COALESCE(Proj.credit_terms, '') AS Creditterms,
                      Proj.garnishment_work_week AS Garnishmentworkweek,
					  Proj.is_allow_special_character_tk_values AS isAllowSpecialCharacterTKValues,
					  proj.CC_Project AS ccProjectNumber,
					  proj.Is_Exclude_From_WComp_Validation AS isExcludeFromWCompValidation,
					  proj.Is_Studio_Plus_Folder_Created AS isOnboardedToStudioPlus,
                      NULL AS Offsetrecordcount,
                      '01-details' AS Detail_type,
					  ISNULL(proj.Is_Tax_Incentive_Project,0) AS isTaxIncentiveProject,
					  proj.Tenant_Id AS tenantId,
					  proj.source AS source,
					  proj.estimated_wrap_date AS estimatedWrapDate,
					  proj.[start_date] AS startDate,
                      ISNULL(proj.Is_Standard_Time, 0)  AS isStandardTime,
					  ISNULL(proj.Is_111_Line_Producer_OT_Approved, 0) AS is111LineProducerOtApproved,
					  ISNULL(proj.Is_111_MP_Approved, 0) AS is111MpApproved
      INTO            #project_list
      FROM            Capspay.Cl_Project proj
      INNER JOIN      Capspay.Sys_Security_User proj_usr ON proj_usr.security_user_id = proj.updated_by
                                                            AND proj_usr.is_deleted = 0
      LEFT JOIN       Capspay.Cl_Project_Special_Rule psr ON Proj.project_special_rule_id = Psr.project_special_rule_id
                                                             AND Psr.is_deleted = 0
      LEFT JOIN       Capspay.Cl_Project_Category pc ON Proj.project_category_id = Pc.project_category_id
                                                        AND Pc.is_deleted = 0
      LEFT JOIN       Capspay.Hg_Contract_Type ct ON Proj.contract_type_id = Ct.contract_type_id
                                                     AND Ct.is_deleted = 0
      LEFT JOIN       Capspay.Cl_Budget_Type bt ON Proj.budget_type_id = Bt.budget_type_id
                                                   AND Bt.is_deleted = 0
      LEFT OUTER JOIN Capspay.Cl_Project_Location pl ON Proj.project_id = Pl.project_id
                                                        AND Pl.is_deleted = 0
      LEFT OUTER JOIN (SELECT     proj.project_id,
                                  MAX(pb.updated_on) AS batch_work_date
                       FROM       Capspay.Cl_Project proj
                       INNER JOIN Capspay.Pa_Batch pb ON proj.project_id = pb.project_id
                                                         AND pb.is_deleted = 0
                       WHERE      proj.client_id = @P_Client_Id
                                  AND proj.is_deleted = 0 AND (@P_Project_Id IS NULL OR proj.Project_Id=@P_Project_Id)
                       GROUP      BY
                        proj.project_id) max_batch_work_date ON proj.project_id = max_batch_work_date.project_id
      LEFT OUTER JOIN (SELECT project_id,
                              MIN(security_user_id) AS Security_user_id
                       FROM   Capspay.Sys_Security_User u1
                       WHERE  U1.is_deleted = 0 AND (@P_Project_Id IS NULL OR project_id=@P_Project_Id)
                       GROUP  BY
                        U1.project_id) umax ON Proj.project_id = Umax.project_id
      LEFT OUTER JOIN Capspay.Sys_Security_User usr ON Umax.security_user_id = Usr.security_user_id
      LEFT OUTER JOIN Capspay.Sys_Security_User usr2 ON Usr2.security_user_id = Proj.updated_by
      LEFT OUTER JOIN Capspay.Su_Tracking_Key_Set tks ON Proj.tracking_key_set_id = Tks.tracking_key_set_id
                                                         AND Tks.is_deleted = 0
      LEFT OUTER JOIN (SELECT project_id,
                              COUNT(*) AS Num_batches
                       FROM   Capspay.Pa_Batch pb
                       WHERE  pb.is_deleted = 0 AND (@P_Project_Id IS NULL OR project_id=@P_Project_Id)
                       GROUP  BY
                        project_id) batches ON Batches.project_id = Proj.project_id
      LEFT OUTER JOIN Capspay.Cl_Client t2 ON Proj.client_id = T2.client_id
      LEFT OUTER JOIN #tmp_proj_loc AS Loc1 ON Loc1.project_id = Proj.project_id
                                               AND Loc1.rownum = 1
      LEFT OUTER JOIN #tmp_proj_loc AS Loc2 ON Loc2.project_id = Proj.project_id
                                               AND Loc2.rownum = 2
      LEFT OUTER JOIN #tmp_proj_loc AS Loc3 ON Loc3.project_id = Proj.project_id
                                               AND Loc3.rownum = 3
      LEFT OUTER JOIN #tmp_proj_loc AS Loc4 ON Loc4.project_id = Proj.project_id
                                               AND Loc4.rownum = 4
      LEFT OUTER JOIN Capspay.Cl_Department dpt ON Dpt.department_id = Proj.department_id
                                                   AND Dpt.is_deleted = 0
      LEFT OUTER JOIN Capspay.Ax_Disk_Format df ON Df.disk_format_id = Proj.disk_format_id
                                                   AND Df.is_deleted = 0
      LEFT OUTER JOIN Capspay.Cf_Wc_Group wc ON Wc.wc_group_id = Proj.wc_group_id
                                                AND Wc.is_deleted = 0
      LEFT OUTER JOIN Capspay.Cc_Cost_Group cg ON Cg.cost_group_id = Proj.cost_group_id
                                                  AND Cg.is_deleted = 0
      LEFT OUTER JOIN Capspay.Cl_Client_Prod_Job_Num cpjn ON Cpjn.client_prod_job_num_id = Proj.client_prod_job_num_id
                                                             AND Cpjn.is_deleted = 0
      LEFT OUTER JOIN Capspay.Rp_Report_Group rg ON Rg.report_group_id = Proj.report_group_id
                                                    AND Rg.is_deleted = 0
      LEFT OUTER JOIN Capspay.Su_Hire_Location hl ON Hl.hire_location_id = Proj.hire_location_id
                                                     AND Hl.is_deleted = 0
      LEFT JOIN       Capspay.Cl_Client_Billing_Contact cbc ON Cbc.client_billing_contact_id = Proj.client_billing_contact_id
                                                               AND Cbc.is_deleted = 0
      WHERE           Proj.is_deleted = 0
                      AND isnull(max_batch_work_date.batch_work_date, proj.updated_on) >= DATEADD(Month, -6, format(GETDATE(), 'yyyy-MM-dd'))
                      AND Proj.client_id = @P_Client_Id
                      AND (@P_Project_Id IS NULL
                            OR Proj.project_id = @P_Project_Id)
                      AND proj.is_active = 1
      ORDER           BY
        Proj.proj_name,
        Pl.project_location_id;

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

      PRINT @Sql

      EXEC sp_executesql
        @Sql;

      SET @Sql = 'INSERT INTO #tmp_results Select t.* From #tmp_pre_results t join #tmp_projects p on t.projectId=p.projectId order by id'

      EXEC sp_executesql
        @Sql;

      INSERT INTO #tmp_results
	   (      Projectlocationid1,
              Projectlocationid2,
              Projectlocationid3,
              Projectlocationid4,
              Locationid1,
              Locationid2,
              Locationid3,
              Locationid4,
              Locationstate1,
              Locationstate2,
              Locationstate3,
              Locationstate4,
              Locationgeocode1,
              Locationgeocode2,
              Locationgeocode3,
              Locationgeocode4,
              Locationzip1,
              Locationzip2,
              Locationzip3,
              Locationzip4,
              Projectlocationupdatecount1,
              Projectlocationupdatecount2,
              Projectlocationupdatecount3,
              Projectlocationupdatecount4,
              Projectid,
              Projectname,
              Description,
              Contracttypeid,
              Contracttype,
              Budget,
              Budgettypeid,
              Isallowwalkingmeals,
              Iswaivemp,
              Isnobillingcutoffs,
              Isoptiontowaivemp,
              Jobnumber,
              Isusefrenchhours,
              Isignorepremiumot,
              Isforcezeroscale,
              Isactive,
              Contactname,
              Contactemail,
              Contactphone,
              Startofproducersweek,
              Amjobnumber,
              Trackingkeysetid,
              Clientid,
              Hirelocationid,
              Isallowpaybelowscale,
              Departmentid,
              Amdepartment,
			  productLineId,
              Defaultworkzone,
              Isdefaultonprod,
              Defaulttimein,
              Defaulttimem1out,
              Defaulttimem1in,
              Defaulttimeout,
              Projectcategoryid,
              Projectcategory,
              Projectspecialruleid,
              Projectspecialrule,
              Projectuserid,
              Isusecostcodemapping,
              Istravelatotpremiumrate,
              Deleted,
              Updatecount,
              Updatedatetime,
              Updateuser,
              Userid,
              Idprojectlocation,
              Idlocation,
              Locationzip,
              Locationstate,
              Locationgeocode,
              Plupdatecount,
              Reportgroupid,
              Principalphotostartdate,
              Issession,
              Clientproductionjobnumberid,
              Signatorynumber,
              Clientbillingcontactid,
              Wcgroupid,
              Costgroupid,
              Defaulttk1value,
              Defaulttk2value,
              Defaulttk3value,
              Defaulttk4value,
              Defaulttk5value,
              Defaulttk6value,
              Defaulttk7value,
              Defaulttk8value,
              Defaulttk9value,
              Defaulttk10value,
              Tk1name,
              Tk1allow,
              Tk2name,
              Tk2allow,
              Tk3name,
              Tk3allow,
              Tk4name,
              Tk4allow,
              Tk5name,
              Tk5allow,
              Tk6name,
              Tk6allow,
              Tk7name,
              Tk7allow,
              Tk8name,
              Tk8allow,
              Tk9name,
              Tk9allow,
              Tk10name,
              Tk10allow,
              Numberofbatches,
              Iscfwtexempt,
              Issicktimeaccrual,
              Issicktimeaccrualforclient,
              Diskformatid,
              Creditterms,
              Garnishmentworkweek,
			  isAllowSpecialCharacterTKValues,
			  ccProjectNumber,
			  isExcludeFromWCompValidation,
			  isOnboardedToStudioPlus,
              Offsetrecordcount,
              Detail_type,
		      isPL1InUse,
		      isPL2InUse,
		      isPL3InUse,
		      isPL4InUse,
		      isTaxIncentiveProject,
		      tenantId,
		      source,
		      estimatedWrapDate,
		      startDate,
              isStandardTime,
			  is111LineProducerOtApproved,
	          is111MpApproved) 
      SELECT 0 AS Projectlocationid1,
             0 AS Projectlocationid2,
             0 AS Projectlocationid3,
             0 AS Projectlocationid4,
             0 AS Locationid1,
             0 AS Locationid2,
             0 AS Locationid3,
             0 AS Locationid4,
             '' AS Locationstate1,
             '' AS Locationstate2,
             '' AS Locationstate3,
             '' AS Locationstate4,
             '' AS Locationgeocode1,
             '' AS Locationgeocode2,
             '' AS Locationgeocode3,
             '' AS Locationgeocode4,
             '' AS Locationzip1,
             '' AS Locationzip2,
             '' AS Locationzip3,
             '' AS Locationzip4,
             0 AS Projectlocationupdatecount1,
             0 AS Projectlocationupdatecount2,
             0 AS Projectlocationupdatecount3,
             0 AS Projectlocationupdatecount4,
             0 AS Projectid,
             '' AS Projectname,
             '' AS Description,
             0 AS Contracttypeid,
             '' AS Contracttype,
             '' AS Budget,
             0 AS Budgettypeid,
             0 AS Isallowwalkingmeals,
             0 AS Iswaivemp,
             0 AS Isnobillingcutoffs,
             0 AS Isoptiontowaivemp,
             '' AS Jobnumber,
             0 AS Isusefrenchhours,
             0 AS Isignorepremiumot,
             0 AS Isforcezeroscale,
             0 AS Isactive,
             '' AS Contactname,
             '' AS Contactemail,
             '' AS Contactphone,
             '' AS Startofproducersweek,
             '' AS Amjobnumber,
             0 AS Trackingkeysetid,
             0 AS Clientid,
             0 AS Hirelocationid,
             0 AS Isallowpaybelowscale,
             0 AS Departmentid,
             '' AS Amdepartment,
			 0 AS productLineId,
             '' AS Defaultworkzone,
             0 AS Isdefaultonprod,
             0 AS Defaulttimein,
             0 AS Defaulttimem1out,
             0 AS Defaulttimem1in,
             0 AS Defaulttimeout,
             0 AS Projectcategoryid,
             '' AS Projectcategory,
             0 AS Projectspecialruleid,
             '' AS Projectspecialrule,
             0 AS Projectuserid,
             0 AS Isusecostcodemapping,
             0 AS Istravelatotpremiumrate,
             '' AS Deleted,
             '' AS Updatecount,
             '' AS Updatedatetime,
             '' AS Updateuser,
             0 AS Userid,
             '' AS Idprojectlocation,
             0 AS Idlocation,
             '' AS Locationzip,
             '' AS Locationstate,
             '' AS Locationgeocode,
             '' AS Plupdatecount,
             0 AS Reportgroupid,
             '' AS Principalphotostartdate,
             0 AS Issession,
             0 AS Clientproductionjobnumberid,
             '' AS Signatorynumber,
             0 AS Clientbillingcontactid,
             0 AS Wcgroupid,
             0 AS Costgroupid,
             '' AS Defaulttk1value,
             '' AS Defaulttk2value,
             '' AS Defaulttk3value,
             '' AS Defaulttk4value,
             '' AS Defaulttk5value,
             '' AS Defaulttk6value,
             '' AS Defaulttk7value,
             '' AS Defaulttk8value,
             '' AS Defaulttk9value,
             '' AS Defaulttk10value,
             '' AS Tk1name,
             '' AS Tk1allow,
             '' AS Tk2name,
             '' AS Tk2allow,
             '' AS Tk3name,
             '' AS Tk3allow,
             '' AS Tk4name,
             '' AS Tk4allow,
             '' AS Tk5name,
             '' AS Tk5allow,
             '' AS Tk6name,
             '' AS Tk6allow,
             '' AS Tk7name,
             '' AS Tk7allow,
             '' AS Tk8name,
             '' AS Tk8allow,
             '' AS Tk9name,
             '' AS Tk9allow,
             '' AS Tk10name,
             '' AS Tk10allow,
             0 AS Numberofbatches,
             0 AS Iscfwtexempt,
             0 AS Issicktimeaccrual,
             0 AS Issicktimeaccrualforclient,
             0 AS Diskformatid,
             '' AS Creditterms,
             0 AS Garnishmentworkweek,
			 0 AS isAllowSpecialCharacterTKValues,
			 '' AS ccProjectNumber,
			 0 AS isExcludeFromWCompValidation,
			 0 AS isOnboardedToStudioPlus,
             COUNT(DISTINCT projectid) AS Offsetrecordcount,
             '02-Totals' AS Detail_type,
		     0 AS isPL1InUse,
		     0 AS isPL2InUse,
		     0 AS isPL3InUse,
		     0 AS isPL4InUse,
		     0 AS isTaxIncentiveProject,
		     0 AS tenantId,
		     '' AS source,
		     null AS estimatedWrapDate,
		     null AS startDate,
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

