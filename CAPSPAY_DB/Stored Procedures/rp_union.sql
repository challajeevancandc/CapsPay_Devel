SET Quoted_identifier ON

Go

SET Ansi_nulls ON

Go

CREATE PROCEDURE [CapsPay].[rp_union] @P_Office              TINYINT,
                                      @P_Client_Id           VARCHAR(MAX),
                                      @P_Project_Id          VARCHAR(MAX),
                                      @P_Invoice_Group_From  BIGINT,
                                      @P_Invoice_Group_To    BIGINT,
                                      @P_Invoice_From        BIGINT,
                                      @P_Invoice_To          BIGINT,
                                      @P_Batch_From          BIGINT,
                                      @P_Batch_To            BIGINT,
                                      @P_Union_Local_Id_From BIGINT,
                                      @P_Union_Local_Id_To   BIGINT,
                                      @P_Contract_Id_From    BIGINT,
                                      @P_Contract_Id_To      BIGINT,
                                      @P_Work_State_From     VARCHAR(20),
                                      @P_Work_State_To       VARCHAR(20),
                                      @P_Rate_Group_From     VARCHAR(20),
                                      @P_Rate_Group_To       VARCHAR(20),
                                      @P_Invoice_Date_From   DATE,
                                      @P_Invoice_Date_To     DATE,
                                      @P_Check_Date_From     DATE,
                                      @P_Check_Date_To       DATE,
                                      @P_Work_Date_From      DATE,
                                      @P_Work_Date_To        DATE,
                                      @P_Sort_By             VARCHAR(50),
                                      @P_Aggregate_By        VARCHAR(50),
                                      @P_Show_Adjustment     SMALLINT,-- 0 - exclude, 1 - include (default), 2 - adjustments only
                                      @P_Print_Params        VARCHAR(1),
                                      @P_Eor_Id              BIGINT,
                                      @P_User_Id             BIGINT
AS
    SPROC:

  /*
  EXEC CapsPay.rp_union  @P_Office              = NULL,
                                   @P_Client_Id = NULL,
                                   @P_Project_Id = NULL,
                                   @P_Invoice_Group_From = NULL,
                                   @P_Invoice_Group_To = NULL,
                                   @P_Invoice_From = NULL,
                                   @P_Invoice_To = NULL,
                                   @P_Batch_From = 419506,
                                   @P_Batch_To = 419506,
                                   @P_Union_Local_Id_From = NULL,
                                   @P_Union_Local_Id_To = NULL,
                                   @P_Contract_Id_From = NULL,
                                   @P_Contract_Id_To = NULL,
                                   @P_Work_State_From = NULL,
                                   @P_Work_State_To= NULL,
                                   @P_Rate_Group_From = NULL,
                                   @P_Rate_Group_To = NULL,
                                   @P_Invoice_Date_From = NULL,
                                   @P_Invoice_Date_To= NULL,
                                   @P_Check_Date_From = NULL,
                                   @P_Check_Date_To = NULL,
                                   @P_Work_Date_From = NULL,
                                   @P_Work_Date_To = NULL,
                                   @P_Sort_By = 'SSN',
                                   @P_Aggregate_By = 'Invoice',
                                   @P_Show_Adjustment = 1,
                                   @P_Print_Params = '1',
                                   @P_Eor_Id = 1,
                                   @P_User_Id = 707

  EXEC CapsPay.rp_union  @P_Office              = NULL,
                                   @P_Client_Id = NULL,
                                   @P_Project_Id = NULL,
                                   @P_Invoice_Group_From = NULL,
                                   @P_Invoice_Group_To = NULL,
                                   @P_Invoice_From = NULL,
                                   @P_Invoice_To = NULL,
                                   @P_Batch_From = NULL,
                                   @P_Batch_To = NULL,
                                   @P_Union_Local_Id_From = NULL,
                                   @P_Union_Local_Id_To = NULL,
                                   @P_Contract_Id_From = NULL,
                                   @P_Contract_Id_To = NULL,
                                   @P_Work_State_From = NULL,
                                   @P_Work_State_To= NULL,
                                   @P_Rate_Group_From = '32',
                                   @P_Rate_Group_To = '32',
                                   @P_Invoice_Date_From = '2016-07-24',
                                   @P_Invoice_Date_To= '2016-07-30',
                                   @P_Check_Date_From = NULL,
                                   @P_Check_Date_To = NULL,
                                   @P_Work_Date_From = NULL,
                                   @P_Work_Date_To = NULL,
                                   @P_Sort_By = 'SSN',
                                   @P_Aggregate_By = 'Invoice',
                                   @P_Show_Adjustment = 1,
                                   @P_Print_Params = '1',
                                   @P_Eor_Id = 1,
                                   @P_User_Id = 707

  EXEC CapsPay.rp_union  @P_Office              = NULL,
                                   @P_Client_Id = NULL,
                                   @P_Project_Id = NULL,
                                   @P_Invoice_Group_From = NULL,
                                   @P_Invoice_Group_To = NULL,
                                   @P_Invoice_From = NULL,
                                   @P_Invoice_To = NULL,
                                   @P_Batch_From = NULL,
                                   @P_Batch_To = NULL,
                                   @P_Union_Local_Id_From = NULL,
                                   @P_Union_Local_Id_To = NULL,
                                   @P_Contract_Id_From = NULL,
                                   @P_Contract_Id_To = NULL,
                                   @P_Work_State_From = NULL,
                                   @P_Work_State_To= NULL,
                                   @P_Rate_Group_From = '32',
                                   @P_Rate_Group_To = '32',
                                   @P_Invoice_Date_From = '2016-07-31',
                                   @P_Invoice_Date_To= '2016-08-06',
                                   @P_Check_Date_From = NULL,
                                   @P_Check_Date_To = NULL,
                                   @P_Work_Date_From = NULL,
                                   @P_Work_Date_To = NULL,
                                   @P_Sort_By = 'SSN',
                                   @P_Aggregate_By = 'Invoice',
                                   @P_Show_Adjustment = 1,
                                   @P_Print_Params = '1',
                                   @P_Eor_Id = 1,
                                   @P_User_Id = 707

  EXEC CapsPay.rp_union  @P_Office              = NULL,
                                   @P_Client_Id = NULL,
                                   @P_Project_Id = NULL,
                                   @P_Invoice_Group_From = NULL,
                                   @P_Invoice_Group_To = NULL,
                                   @P_Invoice_From = NULL,
                                   @P_Invoice_To = NULL,
                                   @P_Batch_From = 422099,
                                   @P_Batch_To = 422099,
                                   @P_Union_Local_Id_From = NULL,
                                   @P_Union_Local_Id_To = NULL,
                                   @P_Contract_Id_From = NULL,
                                   @P_Contract_Id_To = NULL,
                                   @P_Work_State_From = NULL,
                                   @P_Work_State_To= NULL,
                                   @P_Rate_Group_From = NULL,
                                   @P_Rate_Group_To = NULL,
                                   @P_Invoice_Date_From = NULL,
                                   @P_Invoice_Date_To= NULL,
                                   @P_Check_Date_From = NULL,
                                   @P_Check_Date_To = NULL,
                                   @P_Work_Date_From = NULL,
                                   @P_Work_Date_To = NULL,
                                   @P_Sort_By = 'SSN',
                                   @P_Aggregate_By = 'Invoice',
                                   @P_Show_Adjustment = 1,
                                   @P_Print_Params = '1',
                                   @P_Eor_Id = 1,
                                   @P_User_Id = 707




select * from capspay.ax_union_local order by union_id;
	exec capspay.rp_union NULL,NULL,NULL,NULL,NULL,NULL,NULL,N'419506',N'419506',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,N'Invoice',1,1,N'1',N'707'
	exec capspay.rp_union null,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,null, null,NULL,NULL,NULL,NULL,NULL,NULL,N'2016-08-16',N'2016-08-16',NULL,NULL,NULL,NULL,NULL,N'Invoice',1,N'1',1,707
	exec sp_execute 1,N'1',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,N'621',N'621',NULL,NULL,NULL,NULL,NULL,NULL,N'2016-08-01',N'2016-08-31',NULL,NULL,NULL,NULL,N'SSN',N'Invoice',1,0,N'1',N'707'

  EXEC CapsPay.rp_union  @P_Office              = NULL,
                                   @P_Client_Id = NULL,
                                   @P_Project_Id = NULL,
                                   @P_Invoice_Group_From = NULL,
                                   @P_Invoice_Group_To = NULL,
                                   @P_Invoice_From = NULL,
                                   @P_Invoice_To = NULL,
                                   @P_Batch_From = 419366,
                                   @P_Batch_To = 419366,
                                   @P_Union_Local_Id_From = NULL,
                                   @P_Union_Local_Id_To = NULL,
                                   @P_Contract_Id_From = NULL,
                                   @P_Contract_Id_To = NULL,
                                   @P_Work_State_From = NULL,
                                   @P_Work_State_To= NULL,
                                   @P_Rate_Group_From = '32',
                                   @P_Rate_Group_To = NULL,
                                   @P_Invoice_Date_From = NULL,
                                   @P_Invoice_Date_To= NULL,
                                   @P_Check_Date_From = NULL,
                                   @P_Check_Date_To = NULL,
                                   @P_Work_Date_From = NULL,
                                   @P_Work_Date_To = NULL,
                                   @P_Sort_By = 'SSN',
                                   @P_Aggregate_By = 'Invoice',
                                   @P_Show_Adjustment = 1,
                                   @P_Print_Params = '1',
                                   @P_Eor_Id = 1,
                                   @P_User_Id = 707
								  select * from capspay.cl_client where am_customer_num like '%rad%'; 
  EXEC CapsPay.rp_union  @P_Office              = 1,
                                   @P_Client_Id = 8112,
                                   @P_Project_Id = NULL,
                                   @P_Invoice_Group_From = NULL,
                                   @P_Invoice_Group_To = NULL,
                                   @P_Invoice_From = NULL,
                                   @P_Invoice_To = NULL,
                                   @P_Batch_From = null,
                                   @P_Batch_To = null,
                                   @P_Union_Local_Id_From = 621,
                                   @P_Union_Local_Id_To = 621,
                                   @P_Contract_Id_From = NULL,
                                   @P_Contract_Id_To = NULL,
                                   @P_Work_State_From = NULL,
                                   @P_Work_State_To= NULL,
                                   @P_Rate_Group_From = NULL,
                                   @P_Rate_Group_To = NULL,
                                   @P_Invoice_Date_From = '2016-08-01',
                                   @P_Invoice_Date_To= '2016-08-31',
                                   @P_Check_Date_From = NULL,
                                   @P_Check_Date_To = NULL,
                                   @P_Work_Date_From = NULL,
                                   @P_Work_Date_To = NULL,
                                   @P_Sort_By = 'SSN',
                                   @P_Aggregate_By = 'Invoice',
                                   @P_Show_Adjustment = 1,
                                   @P_Print_Params = '1',
                                   @P_Eor_Id = 1,
                                   @P_User_Id = 707

  EXEC CapsPay.rp_union  @P_Office              = NULL,
                                   @P_Client_Id = '10843',
                                   @P_Project_Id = NULL,
                                   @P_Invoice_Group_From = NULL,
                                   @P_Invoice_Group_To = NULL,
                                   @P_Invoice_From = NULL,
                                   @P_Invoice_To = NULL,
                                   @P_Batch_From = NULL,
                                   @P_Batch_To = NULL,
                                   @P_Union_Local_Id_From = NULL,
                                   @P_Union_Local_Id_To = NULL,
                                   @P_Contract_Id_From = NULL,
                                   @P_Contract_Id_To = NULL,
                                   @P_Work_State_From = NULL,
                                   @P_Work_State_To= NULL,
                                   @P_Rate_Group_From = NULL,
                                   @P_Rate_Group_To = NULL,
                                   @P_Invoice_Date_From = '2016-01-03',
                                   @P_Invoice_Date_To= '2016-01-09',
                                   @P_Check_Date_From = NULL,
                                   @P_Check_Date_To = NULL,
                                   @P_Work_Date_From = NULL,
                                   @P_Work_Date_To = NULL,
                                   @P_Sort_By = 'SSN',
                                   @P_Aggregate_By = 'Invoice',
                                   @P_Show_Adjustment = 1,
                                   @P_Print_Params = '1',
                                   @P_Eor_Id = 1,
                                   @P_User_Id = 707

  */
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @Swgv_Paramstr VARCHAR(8000)
      DECLARE @P_Office_From VARCHAR(100)
      DECLARE @P_Office_To VARCHAR(100)
      DECLARE @P_Union_From VARCHAR(100)
      DECLARE @P_Union_To VARCHAR(100)
      DECLARE @Swgv_Username VARCHAR(200)
      DECLARE @Swgv_Logo_Path VARCHAR(8000)
      DECLARE @Swgv_Corp_Name VARCHAR(200)
      DECLARE @Swgv_Reporttitle VARCHAR(200)
      DECLARE @Swgv_Emptystring VARCHAR(100)
	  DECLARE @Sql NVARCHAR(Max);

      IF isnull(CONVERT(VARCHAR, @P_Eor_Id), '') = '57' -- running from CR, not Application (or DB verify)
        BEGIN
            SET @P_Eor_Id = '1'
            SET @P_Office = NULL
            SET @P_Client_Id = NULL
            SET @P_Project_Id = NULL
            SET @P_Invoice_Group_From = NULL
            SET @P_Invoice_Group_To = NULL
            SET @P_Invoice_From = NULL
            SET @P_Invoice_To = NULL
            SET @P_Batch_From = '87420'
            SET @P_Batch_To = '87420'
            SET @P_Union_Local_Id_From = NULL
            SET @P_Union_Local_Id_To = NULL
            SET @P_Contract_Id_From = NULL
            SET @P_Contract_Id_To = NULL
            SET @P_Work_State_From = NULL
            SET @P_Work_State_To = NULL
            SET @P_Rate_Group_From = NULL
            SET @P_Rate_Group_To = NULL
            SET @P_Invoice_Date_From = NULL
            SET @P_Invoice_Date_To = NULL
            SET @P_Check_Date_From = NULL
            SET @P_Check_Date_To = NULL
            SET @P_Work_Date_From = NULL
            SET @P_Work_Date_To = NULL
            SET @P_Sort_By = 'SSN'
            SET @P_Show_Adjustment = 1
            SET @P_Aggregate_By = 'Invoice'
            SET @P_User_Id =(SELECT security_user_id
                             FROM   Capspay.Sys_Security_User
                             WHERE  user_id = 'manusd'
                                    AND is_deleted = 0)
        END

      --  -----------------------------------
      --  check for valid parameters/set defaults
      --  -----------------------------------
      IF @P_Sort_By IS NULL
        SET @P_Sort_By = 'SSN'

      IF @P_Aggregate_By IS NULL
        SET @P_Aggregate_By = 'Invoice'

      IF @P_Show_Adjustment IS NULL
        SET @P_Show_Adjustment = 0 -- include

      --  -----------------------------------
      --  Parameter/criteria string
      --  -----------------------------------
      SET @Swgv_Paramstr = ''

      IF @P_Office IS NOT NULL
        BEGIN
			SELECT @P_Office_From = Process_Center_Name FROM capspay.ax_office WHERE Office_Id = @P_Office;
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Office: ', CONVERT(VARCHAR(MAX), @P_Office_From))

            --IF @P_Office_To IS NOT NULL
            --   AND @P_Office_To != @P_Office_From
            --  SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ' to ', CONVERT(VARCHAR(MAX), @P_Office_To), ';    ')
            --ELSE
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ';    ')
        END

      IF @P_Client_Id IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Client: ', CONVERT(VARCHAR(MAX), @P_Client_Id))

            --IF @P_Client_Id_To IS NOT NULL
            --   AND @P_Client_Id_To != @P_Client_Id
            --  SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ' to ', @P_Client_Id_To, ';    ')
            --ELSE
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ';    ')
        END

      IF @P_Project_Id IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Project: ', @P_Project_Id)

            --IF @P_Project_Id_To IS NOT NULL
            --   AND @P_Project_Id_To != @P_Project_Id
            --  SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ' to ', @P_Project_Id_To, ';    ')
            --ELSE
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ';    ')
        END

      IF @P_Invoice_Group_From IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Invoice Group: ', CONVERT(VARCHAR(MAX), @P_Invoice_Group_From))

            IF @P_Invoice_Group_To IS NOT NULL
               AND @P_Invoice_Group_To != @P_Invoice_Group_From
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ' to ', CONVERT(VARCHAR(MAX), @P_Invoice_Group_To), ';    ')
            ELSE
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ';    ')
        END

      IF @P_Invoice_From IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Invoice: ', CONVERT(VARCHAR(MAX), @P_Invoice_From))

            IF @P_Invoice_To IS NOT NULL
               AND @P_Invoice_To != @P_Invoice_From
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ' to ', CONVERT(VARCHAR(MAX), @P_Invoice_To), ';    ')
            ELSE
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ';    ')
        END
      IF @P_Batch_From IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Batch: ', CONVERT(VARCHAR(MAX), @P_Batch_From))

            IF @P_Batch_To IS NOT NULL
               AND @P_Batch_To != @P_Batch_From
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ' to ', CONVERT(VARCHAR(MAX), @P_Batch_To), ';    ')
            ELSE
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ';    ')
        END

      IF @P_Union_Local_Id_From IS NOT NULL
        BEGIN
			SELECT @P_Union_From =Union_Id FROM CapsPay.ax_union_local WHERE Union_Local_Id = @P_Union_Local_Id_From;
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Union: ', CONVERT(VARCHAR(MAX), @P_Union_From))

            IF @P_Union_Local_Id_To IS NOT NULL
               AND @P_Union_Local_Id_To != @P_Union_Local_Id_From
			BEGIN
			   SELECT @P_Union_To =Union_Id FROM CapsPay.ax_union_local WHERE Union_Local_Id = @P_Union_Local_Id_To;
               SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ' to ', CONVERT(VARCHAR(MAX), @P_Union_To), ';    ')
			END
            ELSE
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ';    ')
        END

      IF @P_Contract_Id_From IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Contract: ', CONVERT(VARCHAR(MAX), @P_Contract_Id_From))

            IF @P_Contract_Id_To IS NOT NULL
               AND @P_Contract_Id_To != @P_Contract_Id_From
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ' to ', CONVERT(VARCHAR(MAX), @P_Contract_Id_To), ';    ')
            ELSE
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ';    ')
        END

      IF @P_Work_State_From IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Work State: ', @P_Work_State_From)

            IF @P_Work_State_To IS NOT NULL
               AND @P_Work_State_To != @P_Work_State_From
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ' to ', @P_Work_State_To, ';    ')
            ELSE
              SET @Swgv_Paramstr =concat(@Swgv_Paramstr, ';    ')
        END

      IF @P_Rate_Group_From IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Rate Group: ', @P_Rate_Group_From)

            IF @P_Rate_Group_To IS NOT NULL
               AND @P_Rate_Group_To != @P_Rate_Group_From
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ' to ', @P_Rate_Group_To, ';    ')
            ELSE
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ';    ')
        END

      IF @P_Invoice_Date_From IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Invoice Date: ', format(CAST(@P_Invoice_Date_From AS DATE), 'MM/dd/yyyy'))

            IF @P_Invoice_Date_To IS NOT NULL
               AND @P_Invoice_Date_To != @P_Invoice_Date_From
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ' to ', format(CAST(@P_Invoice_Date_To AS DATE), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ';    ')
        END

      IF @P_Check_Date_From IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Check Date: ', format(CAST(@P_Check_Date_From AS DATE), 'MM/dd/yyyy'))

            IF @P_Check_Date_To IS NOT NULL
               AND @P_Check_Date_To != @P_Check_Date_From
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ' to ', format(CAST(@P_Check_Date_To AS DATE), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ';    ')
        END

      IF @P_Work_Date_From IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Work Date: ', format(CAST(@P_Work_Date_From AS DATE), 'MM/dd/yyyy'))

            IF @P_Work_Date_To IS NOT NULL
               AND @P_Work_Date_To != @P_Work_Date_From
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ' to ', format(CAST(@P_Work_Date_To AS DATE), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ';    ')
        END

      IF @P_Sort_By IS NOT NULL
        SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Sort By: ', @P_Sort_By)
      ELSE
        SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ';    ')

      IF @P_Aggregate_By IS NOT NULL
        SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Aggregate By: ', @P_Aggregate_By, ';    ')

      IF @P_Show_Adjustment IS NOT NULL
        SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Adjustments: ', (CASE @P_Show_Adjustment
                                                                        WHEN 0 THEN
                                                                          'Exclude'
                                                                        WHEN 1 THEN
                                                                          'Include'
                                                                        WHEN 2 THEN
                                                                          'Adjustments only'
                                                                      END), ';    ')

      --	---------------------------
      -- 	Temporary tables/globals
      --	---------------------------
      SET @Swgv_Username = (SELECT concat(isnull(usr.first_name, ''), ' ', isnull(usr.last_name, ''))
                            FROM   Capspay.Sys_Security_User usr
                            WHERE  usr.security_user_id = @P_User_Id)
      SET @Swgv_Logo_Path = (SELECT logo_path
                             FROM   Capspay.Aa_Eor
                             WHERE  eor_id = @P_Eor_Id
                                    AND is_deleted = 0)
      SET @Swgv_Corp_Name = (SELECT corp_name
                             FROM   Capspay.Aa_Eor
                             WHERE  eor_id = @P_Eor_Id
                                    AND is_deleted = 0)
      SET @Swgv_Reporttitle = 'Monthly Union Report'
      SET @Swgv_Emptystring = SPACE(20)

      ----------------------------------------------------------------------------------------------------
      -- Temp tables
      --	tables created in called SP
      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id

      IF OBJECT_ID('tempdb..#generic_union_keys') IS NOT NULL
        DROP TABLE #generic_union_keys

      IF OBJECT_ID('tempdb..#generic_union_data') IS NOT NULL
        DROP TABLE #generic_union_data

      --	local tables
      IF OBJECT_ID('tempdb..#tmpAddr') IS NOT NULL
        DROP TABLE #tmpaddr

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult

      IF OBJECT_ID('tempdb..#tmpBatches') IS NOT NULL
        DROP TABLE #tmpbatches

      
        CREATE TABLE #tmp_client_id
        (
           client_id INT
        )

      SET @Sql='INSERT INTO #tmp_client_id Select '
               + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      CREATE TABLE #tmp_project_id
        (
           project_id INT
        )

      SET @Sql='INSERT INTO #tmp_project_id Select '
               + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql


	  

	  
	  ----------------------------------------------------------------------------------------------------
      --	
      --	create output table for Crystal
      --	


      CREATE TABLE #tresult
        (
           aggregate_by          VARCHAR(50),
           record_type           VARCHAR(20),
           idpay_sheet           BIGINT,
           is_negative           SMALLINT,
           invoice_number        VARCHAR(20),
           batch                 VARCHAR(1000),
           client_name           VARCHAR(200),
           project_name          VARCHAR(100),
           product_line          VARCHAR(50),
           job_number            VARCHAR(50),
           union_id              VARCHAR(50),
           union_name            VARCHAR(150),
           contract_type         VARCHAR(50),
           contract_name         VARCHAR(150),
           rate_group            VARCHAR(50),
           is_dga_vacation       SMALLINT,
           fringe_effective_date DATETIME,
           benefit_grp_id        VARCHAR(20),
           benefit_group         VARCHAR(50),
           process_center_name   VARCHAR(50),
           payroll_end_date      DATE,
           pay_date              DATETIME,
           am_customer_num       VARCHAR(20),
           employee_number       VARCHAR(20),
           employee_name         VARCHAR(150),
           first_name            VARCHAR(50),
           last_name             VARCHAR(50),
           middle_initial        VARCHAR(50),
           ssn                   VARCHAR(11),
           address               VARCHAR(150),
           city                  VARCHAR(50),
           state                 VARCHAR(50),
           zip                   VARCHAR(10),
           corp_name             VARCHAR(150),
           fed_id                VARCHAR(20),
           work_dates            VARCHAR(8000),
           work_start_date       DATE,
           work_end_date         DATE,
           work_days             DECIMAL(10, 2),
           occ_code              VARCHAR(50),
           occ_description       VARCHAR(150),
           fringe_sub_type       VARCHAR(70),
           fringe_type           VARCHAR(70),
           fringe_description    VARCHAR(70),
           fringe_rate           DECIMAL(16, 4),
           display_rate          DECIMAL(16, 4),
           display_rate_type     VARCHAR(50),
           fringe_amount         DECIMAL(16, 2),
           total_gross           DECIMAL(16, 2),
           scale_wages           DECIMAL(16, 2),
           emp_gross             DECIMAL(16, 2),
           emp_hours             DECIMAL(16, 2),
           emp_days              DECIMAL(16, 2),
           pension_gross         DECIMAL(16, 2),
           pension_hours         DECIMAL(16, 2),
           pension_days          DECIMAL(16, 2),
           union_dues            DECIMAL(16, 2),
           [401k]                DECIMAL(16, 2),
           iap_amount            DECIMAL(16, 2),
           health_welfare_amount DECIMAL(16, 2),
           pension_amount        DECIMAL(16, 2),
           annuity_amount        DECIMAL(16, 2),
           eor_corp_name         VARCHAR(150),
           report_title          VARCHAR(50),
           username              VARCHAR(50),
           parameters            VARCHAR(1500),
           fein_number           VARCHAR(10)
        )

      IF @P_Eor_Id IS NULL -- Crystal Verify
        BEGIN
            SELECT aggregate_by,
                   record_type,
                   idpay_sheet,
                   invoice_number,
                   batch,
                   client_name,
                   project_name,
                   product_line,
                   job_number,
                   union_id,
                   union_name,
                   contract_type,
                   contract_name,
                   rate_group,
                   is_dga_vacation,
                   fringe_effective_date,
                   benefit_grp_id,
                   benefit_group,
                   process_center_name,
                   payroll_end_date,
                   pay_date,
                   am_customer_num,
                   employee_number,
                   employee_name,
                   first_name,
                   last_name,
                   middle_initial,
                   ssn,
                   address,
                   city,
                   state,
                   zip,
                   corp_name,
                   fed_id,
                   work_dates,
                   work_start_date,
                   work_end_date,
                   work_days,
                   occ_code,
                   occ_description,
                   fringe_sub_type,
                   fringe_type,
                   fringe_description,
                   fringe_rate,
                   display_rate,
                   display_rate_type,
                   fringe_amount,
                   total_gross,
                   scale_wages,
                   emp_gross,
                   emp_hours,
                   emp_days,
                   pension_gross,
                   pension_hours,
                   pension_days,
                   union_dues,
                   [401k],
                   iap_amount,
                   health_welfare_amount,
                   pension_amount,
                   annuity_amount,
                   eor_corp_name,
                   report_title,
                   username,
                   parameters
            FROM   #tresult

            RETURN
        END

      -- creation of temp tables
      CREATE TABLE #generic_union_keys
        (
           id                    INT IDENTITY PRIMARY KEY,
           aggregate_by          VARCHAR(50),
           idinvoice             BIGINT,
           ideor_employee        BIGINT,
           ssn                   VARCHAR(20),
           ideor_loan_out_corp   BIGINT,
           process_center_name   VARCHAR(45) NOT NULL,
           idpay_sheet           BIGINT NOT NULL DEFAULT '0',
           payee                 VARCHAR(200) DEFAULT NULL,
           idtimecard_header     BIGINT NOT NULL DEFAULT '0',
           idtimecard_day        BIGINT NOT NULL DEFAULT '0',
           is_fringeable_day     TINYINT NOT NULL DEFAULT '0',
           is_negative           TINYINT NOT NULL DEFAULT '0',
           fringe_effective_date DATE,
           idclient              BIGINT NOT NULL DEFAULT '0',
           idproject             BIGINT NOT NULL DEFAULT '0',
           idproject_employee    BIGINT NOT NULL DEFAULT '0',
           payroll_end_date      VARCHAR(10) DEFAULT NULL,
           idscheduleoccupation  BIGINT DEFAULT NULL,
           idcontract            BIGINT DEFAULT NULL,
           contract_type         VARCHAR(20) NOT NULL,
           contract_name         VARCHAR(128) NOT NULL,
           idunionlocal          BIGINT DEFAULT NULL,
           rate_group            VARCHAR(20) NOT NULL DEFAULT '',
           union_id              VARCHAR(20) NOT NULL DEFAULT '',
           union_name            VARCHAR(255) NOT NULL,
           parent_union          VARCHAR(20) NOT NULL DEFAULT '',
           non_union             TINYINT NOT NULL DEFAULT '0',
           occ_code              VARCHAR(20) NOT NULL DEFAULT '',
           occ_description       VARCHAR(255) NOT NULL DEFAULT '',
           scale_rate            DECIMAL(20, 6) NOT NULL DEFAULT '0.000000',
           work_start_date       DATE,
           work_end_date         DATE,
           is_date_range         TINYINT,
           work_dates            VARCHAR(4000),
           work_days             INT DEFAULT NULL,
           actual_work_hours     DECIMAL(18, 2),
           pay_units             DECIMAL(18, 2),
           is_dga_vacation       TINYINT,
           pension_days          INT DEFAULT NULL,
           pension_hours         DECIMAL(18, 2) DEFAULT NULL,
           pension_gross         DECIMAL(18, 2) DEFAULT NULL,
           total_gross           DECIMAL(18, 2) DEFAULT NULL,
           scale_gross           DECIMAL(18, 2) DEFAULT NULL
     --      union_contract_id     BIGINT DEFAULT NULL,
		   --contract_start_date   DATETIME DEFAULT NULL,
		   --contract_end_date	 DATETIME DEFAULT NULL,
		   --union_contract_benefit_group_id BIGINT DEFAULT NULL
        );

      CREATE INDEX Ix_aggregate_by
        ON #generic_union_keys(aggregate_by);

      CREATE INDEX Ix_generic_union_keys_ssn
        ON #generic_union_keys(ssn);

      CREATE INDEX Ix_generic_union_keys_idinvoice
        ON #generic_union_keys(idinvoice);

      CREATE INDEX Ix_generic_union_keys_ideor_employee
        ON #generic_union_keys(ideor_employee);

      CREATE INDEX Ix_generic_union_keys_idtimecard_header
        ON #generic_union_keys(idtimecard_header);

      CREATE INDEX Ix_generic_union_keys_iidtimecard_day
        ON #generic_union_keys(idtimecard_day);

      CREATE INDEX Ix_generic_union_keys_idunionlocal
        ON #generic_union_keys(idunionlocal);

      CREATE INDEX Ix_generic_union_keys_idcontract
        ON #generic_union_keys(idcontract);

      CREATE INDEX Ix_igeneric_union_keys_dscheduleoccupation
        ON #generic_union_keys(idscheduleoccupation);

      CREATE INDEX Ix_generic_union_keys_idclient
        ON #generic_union_keys(idclient);

      CREATE INDEX Ix_generic_union_keys_occ_description
        ON #generic_union_keys(occ_description);

      CREATE TABLE #generic_union_data
        (
           idtable                BIGINT PRIMARY KEY IDENTITY(1, 1),
           idproject              BIGINT,
           aggregate_by           VARCHAR(50),
           idinvoice              BIGINT,
           ideor_employee         BIGINT,
           ssn                    VARCHAR(20),
           ideor_loan_out_corp    BIGINT,
           idpay_sheet            BIGINT,
           idtimecard_header      BIGINT,
           is_negative            BIGINT,
           idunionlocal           BIGINT,
           idcontract             BIGINT,
           idscheduleoccupation   BIGINT,
           is_dga_vacation        SMALLINT,
           fringe_effective_date  DATE,
           rownumber              SMALLINT,
           union_id               VARCHAR (50),
           union_name             VARCHAR (150),
           contract_type          VARCHAR(50),
           contract_name          VARCHAR(150),
           rate_group             VARCHAR(50),
           benefit_union_code     VARCHAR (50),
           parent_union           VARCHAR (50),
           non_union              SMALLINT,
           txtype                 VARCHAR(10),
           occ_code               VARCHAR(100),
           occ_description        VARCHAR(150),
           payroll_end_date       DATE,
           work_dates             VARCHAR(8000),
           work_start_date        DATE,
           work_end_date          DATE,
           work_days              DECIMAL(18, 2),
           actual_work_hours      DECIMAL(18, 2),
           pay_units              DECIMAL(18, 2),
           emp_days               DECIMAL(18, 2),
           emp_hours              DECIMAL(18, 2),
           emp_gross              DECIMAL(18, 2),
           pension_days           DECIMAL(18, 2),
           pension_hours          DECIMAL(18, 2),
           pension_gross          DECIMAL(18, 2),
           total_gross            DECIMAL(18, 2),
           scale_gross            DECIMAL(18, 2),
           pay_rate               DECIMAL(20, 6),
           scale_rate             DECIMAL(20, 6),
           fringe_type            VARCHAR(50),
           fringe_sub_type        VARCHAR(50),
           fringe_description     VARCHAR(150),
           is_holiday             SMALLINT,
           is_vacation            SMALLINT,
           is_pension             SMALLINT,
           is_welfare             SMALLINT,
           is_annuity             SMALLINT,
           is_iap                 SMALLINT,
           is_401k                SMALLINT,
           is_dues                SMALLINT,
           benefit_group          VARCHAR(50),
           benefit_grp_id         VARCHAR(20),
           fringe_rate            DECIMAL(16, 4),
           display_rate           DECIMAL(16, 4),
           display_rate_type      VARCHAR(50),
           calc_by                VARCHAR(50),
           multiplier_code        VARCHAR(50),
           fringe_multiplier_desc VARCHAR(150),
           fringe_quantity        DECIMAL(18, 2),
           fringe_amount          DECIMAL(18, 2),
        )

      CREATE INDEX Ix_generic_union_data_aggregate_by
        ON #generic_union_data(aggregate_by)

      CREATE INDEX Ix_generic_union_data_ssn
        ON #generic_union_data(ssn)

      CREATE INDEX Ix_generic_union_data_idpay_sheet
        ON #generic_union_data(idpay_sheet)

      CREATE INDEX Ix_generic_union_data_idtimecard_header
        ON #generic_union_data(idtimecard_header)

      CREATE INDEX Ix_generic_union_data_idunionlocal
        ON #generic_union_data(idunionlocal)

      CREATE INDEX Ix_generic_union_data_idcontract
        ON #generic_union_data(idcontract)

      CREATE INDEX Ix_generic_union_data_idscheduleoccupation
        ON #generic_union_data(idscheduleoccupation)

      CREATE INDEX Ix_generic_union_data_occ_description
        ON #generic_union_data(occ_description)

      CREATE TABLE #generic_keys
        (
           aggregate_by         VARCHAR(50),
           idinvoice            BIGINT,
           ideor_employee       BIGINT,
           ssn                  VARCHAR(20),
           ideor_loan_out_corp  BIGINT,
           idpay_sheet          BIGINT NOT NULL DEFAULT '0',
           idclient             BIGINT NOT NULL DEFAULT '0',
           idtimecard_header    BIGINT NOT NULL DEFAULT '0',
           idtimecard_day       BIGINT NOT NULL DEFAULT '0',
           is_date_range        TINYINT,
           payroll_end_date     VARCHAR(10) DEFAULT NULL,
           idunionlocal         BIGINT DEFAULT NULL,
           idcontract           BIGINT DEFAULT NULL,
           idscheduleoccupation BIGINT DEFAULT NULL
		   -- fringe_effective_date DATE NULL
        );

      CREATE INDEX Ix_generic_keys_aggregate_by
        ON #generic_keys(aggregate_by);

      CREATE INDEX Ix_generic_keys_ssn
        ON #generic_keys(ssn);

      CREATE INDEX Ix_generic_keys_idinvoice
        ON #generic_keys(idinvoice);

      CREATE INDEX Ix_generic_keys_ideor_employee
        ON #generic_keys(ideor_employee);

      CREATE INDEX Ix_generic_keys_idtimecard_header
        ON #generic_keys(idtimecard_header);

      CREATE INDEX Ix_generic_keys_idclient
        ON #generic_keys(idclient);

      --	call to get generic_union_data
      EXECUTE Capspay.rp_generic_union
        @P_Office,
        @P_Client_Id,
        @P_Project_Id,
        @P_Invoice_Group_From,
        @P_Invoice_Group_To,
        @P_Invoice_From,
        @P_Invoice_To,
        @P_Batch_From,
        @P_Batch_To,
        @P_Union_Local_Id_From,
        @P_Union_Local_Id_To,
        @P_Contract_Id_From,
        @P_Contract_Id_To,
        @P_Work_State_From,
        @P_Work_State_To,
        @P_Rate_Group_From,
        @P_Rate_Group_To,
        @P_Invoice_Date_From,
        @P_Invoice_Date_To,
        @P_Check_Date_From,
        @P_Check_Date_To,
        @P_Work_Date_From,
        @P_Work_Date_To,
        @P_Sort_By,
        @P_Aggregate_By,
        @P_Show_Adjustment,
        @P_Print_Params,
        @P_Eor_Id,
        @P_User_Id

      --
      --	--------------------------
      --	process final resultset
      --	--------------------------
      --
      --	most recent permanent address
      --

      CREATE TABLE #tmpaddr
        (
           ideor_employee     BIGINT,
           max_effective_date DATETIME
        )

      --
      --	aggregated batches
      --
      SELECT     DISTINCT
                 tmpWork.aggregate_by,
                 office.process_center_name,
                 inv.invoice_num,
                 inv_grp.pay_date,
                 --,GROUP_CONCAT(DISTINCT batch.idbatch ORDER BY batch.idBatch) AS batch -- this is an my sql field with group_concat, converted below with stuff function
                 STUFF((SELECT DISTINCT
                               concat(',', ibatch.batch_id)
                        FROM   Capspay.Pa_Batch ibatch
                        WHERE  inv.invoice_id = ibatch.invoice_id
                               AND batch.is_deleted = 0
                        --ORDER BY ibatch.idBatch
                        FOR Xml Path('')), 1, 1, '') AS batch
      INTO       #tmpbatches
      FROM       #generic_union_data tmpWork
      INNER JOIN Capspay.Pr_Invoice inv ON tmpWork.idinvoice = inv.invoice_id
                                           AND inv.is_deleted = 0
                                           AND @P_Aggregate_By = 'Invoice'
      INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                           AND batch.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id
                                                     AND inv_grp.is_deleted = 0
      LEFT JOIN  Capspay.Ax_Office office ON inv_grp.office_id = office.office_id

      --
      --	employee detail (invoice,union,contract,fringe_included_pay,fringe,employee ("01-empdtl")
      --
      INSERT #tresult
      SELECT     tmpWork.aggregate_by AS aggregate_by,
                 '01-empdtl' AS record_type,
                 MAX(tmpWork.idpay_sheet) AS idPay_sheet,
                 tmpWork.is_negative,
                 CASE
                   WHEN @P_Aggregate_By = 'Invoice' THEN
                     MAX(#tmpbatches.invoice_num)
                   ELSE
                     ''
                 END AS invoice_number,
                 CASE
                   WHEN @P_Aggregate_By = 'Invoice' THEN
                     MAX(#tmpbatches.batch)
                   ELSE
                     ''
                 END AS batch,
                 cli.client_name AS client_name,
                 proj.proj_name AS proj_name,
                 MAX(ct.contract_type) AS product_line,
                 --	PL.description AS product_line,
                 MAX(proj.job_number) AS job_number,
                 tmpWork.union_id,
                 MAX(tmpWork.union_name) AS union_name,
                 tmpWork.contract_type AS contract_type,
                 tmpWork.contract_name AS contract_name,
                 tmpWork.rate_group AS rate_group,
                 tmpWork.is_dga_vacation,
                 tmpWork.fringe_effective_date,
                 MAX(tmpWork.benefit_grp_id) AS benefit_grp_id,
                 MAX(tmpWork.benefit_group) AS benefit_group,
                 MAX(#tmpbatches.process_center_name) AS Process_Center_Name,
                 CASE
                   WHEN @P_Aggregate_By = 'Invoice' THEN
                     MAX(tmpWork.payroll_end_date)
                   ELSE
                     NULL
                 END AS payroll_end_date,
                 CASE
                   WHEN @P_Aggregate_By = 'Invoice' THEN
                     MAX(#tmpbatches.pay_date)
                   ELSE
                     NULL
                 END AS pay_date,
                 MAX(cli.am_customer_num),
                 NULL AS am_employee_num,
                 concat(MAX(eem.last_name), ', ', MAX(eem.first_name), ' ', MAX(eem.middle_initial)) AS employee_name,
                 MAX(eem.first_name) AS first_name,
                 MAX(eem.last_name) AS last_name,
                 MAX(eem.middle_initial) AS middle_initial,
                 CASE
                   WHEN LEN(tmpWork.ssn) > 8 THEN
                     STUFF((STUFF(tmpWork.ssn, 4, 0, '-')), 7, 0, '-')
                   ELSE
                     tmpWork.ssn
                 END AS ssn,
                 concat(isnull(MAX(eor_emp_addr.addr_line_1), NULL), ' ', isnull(MAX(eor_emp_addr.addr_line_2), '')) AS address,
                 MAX(eor_emp_addr.city) AS city,
                 MAX(eor_emp_addr.state) AS state,
                 MAX(eor_emp_addr.zip) AS zip,
                 MAX(loan_out.corp_name) AS corp_name,
                 MAX(loan_out.fed_id) AS fed_id,
                 MAX(tmpWork.work_dates) AS work_dates,
                 MAX(tmpWork.work_start_date) AS work_start_date,
                 MAX(tmpWork.work_end_date) AS work_end_date,
                 MAX(tmpWork.work_days) AS work_days,
                 MAX(tmpWork.occ_code) AS occ_code,
                 tmpWork.occ_description AS occ_description,
                 MAX(tmpWork.fringe_sub_type) AS fringe_sub_type,
                 MAX(tmpWork.fringe_type) AS fringe_type,-- '401K' or 'UNION DUES' or ...
                 MAX(tmpWork.fringe_description) AS fringe_description,
                 MAX(tmpWork.fringe_rate) AS fringe_rate,
                 MAX(tmpWork.display_rate) AS display_rate,
                 MAX(tmpWork.display_rate_type) AS display_rate_type,
                 SUM(isnull(tmpWork.fringe_amount, 0)) AS fringe_amount,
                 SUM(CASE
                       WHEN tmpWork.rownumber = 1 THEN
                         isnull(tmpWork.total_gross, 0)
                       ELSE
                         0
                     END) AS total_gross,
                 SUM(CASE
                       WHEN tmpWork.rownumber = 1 THEN
                         isnull(tmpWork.scale_rate, 0) * isnull(tmpWork.pension_hours, 0)
                       ELSE
                         0
                     END) AS scale_wages,
                 SUM(CASE
                       WHEN tmpWork.rownumber = 1 THEN
                         isnull(tmpWork.emp_gross, 0)
                       ELSE
                         0
                     END) AS emp_gross,
                 SUM(CASE
                       WHEN tmpWork.rownumber = 1 THEN
                         isnull(tmpWork.emp_hours, 0)
                       ELSE
                         0
                     END) AS emp_hours,
                 SUM(CASE
                       WHEN tmpWork.rownumber = 1 THEN
                         isnull(tmpWork.emp_days, 0)
                       ELSE
                         0
                     END) AS emp_days,
                 SUM(CASE
                       WHEN tmpWork.rownumber = 1 THEN
                         isnull(tmpWork.pension_gross, 0)
                       ELSE
                         0
                     END) AS pension_gross,
                 SUM(CASE
                       WHEN tmpWork.rownumber = 1 THEN
                         isnull(tmpWork.pension_hours, 0)
                       ELSE
                         0
                     END) AS pension_hours,
                 SUM(CASE
                       WHEN tmpWork.rownumber = 1 THEN
                         isnull(tmpWork.pension_days, 0)
                       ELSE
                         0
                     END) AS pension_days,
                 SUM(CASE
                       WHEN tmpWork.is_dues = 1 THEN
                         isnull(tmpWork.fringe_amount, 0)
                       ELSE
                         0
                     END) AS union_dues,
                 SUM(CASE
                       WHEN tmpWork.is_401k = 1 THEN
                         isnull(tmpWork.fringe_amount, 0)
                       ELSE
                         0
                     END) AS [401k],
                 SUM(CASE
                       WHEN tmpWork.fringe_sub_type LIKE '%IAP%' THEN
                         isnull(tmpWork.fringe_amount, 0)
                       ELSE
                         0
                     END) AS iap_amount,
                 SUM(CASE
                       WHEN tmpWork.is_welfare <> 0 THEN
                         isnull(tmpWork.fringe_amount, 0)
                       ELSE
                         0
                     END) AS health_welfare_amount,
                 SUM(CASE
                       WHEN tmpWork.is_pension <> 0 THEN
                         isnull(tmpWork.fringe_amount, 0)
                       ELSE
                         0
                     END) AS pension_amount,
                 SUM(CASE
                       WHEN tmpWork.is_annuity <> 0 THEN
                         isnull(tmpWork.fringe_amount, 0)
                       ELSE
                         0
                     END) AS annuity_amount,
                 @Swgv_Corp_Name AS eor_name,
                 @Swgv_Reporttitle AS report_title,
                 @Swgv_Username AS username,
                 CASE
                   WHEN @P_Print_Params = 1 THEN
                     @Swgv_Paramstr
                   ELSE
                     ''
                 END AS paramStr,
                 MAX(cli.fein_number) AS fein_number
      FROM       #generic_union_data tmpWork
      INNER JOIN Capspay.Cl_Project proj ON tmpWork.idproject = proj.project_id
      INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
      INNER JOIN Capspay.Hg_Contract_Type ct ON ct.contract_type_id = proj.contract_type_id
      LEFT JOIN  #tmpbatches ON tmpWork.aggregate_by = #tmpbatches.aggregate_by
      INNER JOIN Capspay.Eo_Eor_Employee eor_emp ON tmpWork.ideor_employee = eor_emp.eor_employee_id
      INNER JOIN Capspay.Eo_Eor_Employee_Master eem ON eor_emp.[eor_employee_master_id] = eem.[eor_employee_master_id]
                                                       AND eor_emp.is_deleted = 0
                                                       AND eem.is_deleted = 0
      LEFT JOIN  #tmpaddr ON tmpWork.ideor_employee = #tmpaddr.ideor_employee
      LEFT JOIN  Capspay.Eo_Eor_Employee_Address eor_emp_addr ON #tmpaddr.ideor_employee = eor_emp_addr.eor_employee_id
                                                                 AND #tmpaddr.max_effective_date = eor_emp_addr.effective_date
                                                                 AND eor_emp_addr.is_deleted = 0
      LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loan_out ON tmpWork.ideor_loan_out_corp = loan_out.eor_loan_out_corp_id
      GROUP      BY
        client_name,
        proj_name,
        tmpWork.aggregate_by,
        tmpWork.union_id,
        tmpWork.contract_type,
        tmpWork.contract_name,
        tmpWork.occ_description,
        tmpWork.is_dga_vacation,
        tmpWork.fringe_effective_date,
        tmpWork.ssn,
        tmpWork.ideor_loan_out_corp,
        tmpWork.is_negative,
		tmpwork.rate_group;
      --
      -- fringe summary (agg. by invoice,union,contract,fringe_included_pay,fringe,rate,rate type ("02-feedtot")
      --	
      INSERT #tresult
      SELECT     tmpWork.aggregate_by AS aggregate_by,
                 '02-feedtot' AS record_type,
                 NULL AS idPay_sheet,
                 NULL AS is_negative,
                 CASE
                   WHEN @P_Aggregate_By = 'Invoice' THEN
                     MAX(#tmpbatches.invoice_num)
                   ELSE
                     ''
                 END AS invoice_number,
                 CASE
                   WHEN @P_Aggregate_By = 'Invoice' THEN
                     MAX(#tmpbatches.batch)
                   ELSE
                     ''
                 END AS batch,
                 MAX(cli.client_name) AS client_name,
                 MAX(proj.proj_name) AS proj_name,
                 MAX(ct.contract_type) AS product_line,
                 --	PL.description AS product_line,
                 MAX(proj.job_number) AS job_number,
                 tmpWork.union_id,
                 MAX(tmpWork.union_name) AS union_name,
                 tmpWork.contract_type,
                 tmpWork.contract_name,
                 tmpWork.rate_group AS rate_group,
                 tmpWork.is_dga_vacation,
                 tmpWork.fringe_effective_date,
                 MAX(tmpWork.benefit_grp_id) AS benefit_grp_id,
                 MAX(tmpWork.benefit_group) AS benefit_group,
                 MAX(#tmpbatches.process_center_name) AS Process_Center_Name,
                 CASE
                   WHEN @P_Aggregate_By = 'Invoice' THEN
                     MAX(tmpWork.payroll_end_date)
                   ELSE
                     NULL
                 END AS payroll_end_date,
                 CASE
                   WHEN @P_Aggregate_By = 'Invoice' THEN
                     MAX(#tmpbatches.pay_date)
                   ELSE
                     NULL
                 END AS pay_date,
                 MAX(cli.am_customer_num) AS am_customer_num,
                 NULL,
                 NULL,
                 NULL,
                 NULL,
                 NULL,
                 NULL,
                 NULL,
                 NULL,
                 NULL,
                 NULL,
                 NULL,
                 NULL,
                 NULL,
                 NULL,
                 NULL,
                 NULL,
                 NULL,
                 NULL,
                 MAX(tmpWork.fringe_sub_type) AS fringe_sub_type,
                 MAX(tmpWork.fringe_type) AS fringe_type,-- '401K' or 'UNION DUES' or ...
                 tmpWork.fringe_description,
                 tmpWork.fringe_rate,
                 MAX(tmpWork.display_rate) AS display_rate,
                 tmpWork.display_rate_type,
                 SUM(isnull(tmpWork.fringe_amount, 0)) AS fringe_amount,
                 NULL,
                 NULL,
                 NULL,
                 NULL,
                 NULL,
                 SUM(CASE
                       WHEN display_rate_type NOT IN('Per Hour', 'Per Day') THEN
                         tmpWork.fringe_quantity
                       ELSE
                         0
                     END) AS pension_gross,
                 SUM(CASE
                       WHEN display_rate_type = 'Per Hour' THEN
                         tmpWork.fringe_quantity
                       ELSE
                         0
                     END) AS pension_hours,
                 SUM(CASE
                       WHEN display_rate_type = 'Per Day' THEN
                         tmpWork.fringe_quantity
                       ELSE
                         0
                     END) AS pension_days,
                 0 AS union_dues,
                 0 AS [401k],
                 0 AS iap_amount,
                 0 AS health_welfare_amount,
                 0 AS pension_amount,
                 0 AS annuity_amount,
                 @Swgv_Corp_Name AS eor_name,
                 @Swgv_Reporttitle AS report_title,
                 @Swgv_Username AS username,
                 CASE
                   WHEN @P_Print_Params = 1 THEN
                     @Swgv_Paramstr
                   ELSE
                     ''
                 END AS paramStr,
                 MAX(cli.fein_number) AS fein_number
      FROM       #generic_union_data tmpWork
      INNER JOIN Capspay.Cl_Project proj ON tmpWork.idproject = proj.project_id
      INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
      INNER JOIN Capspay.Hg_Contract_Type ct ON ct.contract_type_id = proj.contract_type_id
      LEFT JOIN  #tmpbatches ON tmpWork.aggregate_by = #tmpbatches.aggregate_by
      WHERE      tmpWork.txtype = 'F'
      GROUP      BY
        CASE
          WHEN @P_Aggregate_By != 'Venue' THEN
            proj_name
          ELSE
            ''
        END,
        tmpWork.aggregate_by,
        tmpWork.union_id,
        tmpWork.contract_type,
        tmpWork.contract_name,
        tmpWork.is_dga_vacation,
        tmpWork.fringe_effective_date,
        tmpWork.fringe_description,
        tmpWork.fringe_rate,
        tmpWork.display_rate_type,
		tmpWork.rate_group;


	  IF LEN(LTRIM(RTRIM(ISNULL(@P_Rate_Group_From, '')))) > 0
		DELETE FROM #tResult WHERE rate_group != @P_Rate_Group_From;

      --	----------------------------
      --	final, sorted resultset
      --	----------------------------
      SELECT aggregate_by,
             record_type,
             idpay_sheet,
             invoice_number,
             batch,
             client_name,
             project_name,
             product_line,
             job_number,
             union_id,
             union_name,
             contract_type,
             contract_name,
             rate_group,
             is_dga_vacation,
             fringe_effective_date AS fringe_effective_date,
             benefit_grp_id,
             benefit_group,
             benefit_grp_id AS signatory_number,
             benefit_group AS signatory_name,
             process_center_name,
             payroll_end_date,
             pay_date AS pay_date,
             am_customer_num,
             employee_number,
             employee_name,
             first_name,
             last_name,
             middle_initial,
             ssn,
             address,
             city,
             state,
             zip,
             corp_name,
             fed_id,
             work_dates,
             work_start_date,
             work_end_date,
             work_days,
             occ_code,
             occ_description,
             fringe_sub_type,
             fringe_type,
             fringe_description,
             fringe_rate,
             display_rate,
             display_rate_type,
             fringe_amount,
             total_gross,
             scale_wages,
             emp_gross,
             emp_hours,
             emp_days,
             pension_gross,
             pension_hours,
             pension_days,
             union_dues,
             [401k],
             iap_amount,
             health_welfare_amount,
             pension_amount,
             annuity_amount,
             eor_corp_name,
             report_title,
             username,
             parameters,
             fein_number
      FROM   #tresult
      ORDER  BY
        benefit_group,
        rate_group,
        aggregate_by,
        union_id,
        contract_type,
        contract_name,
        is_dga_vacation,
        fringe_effective_date,
        record_type,
        ssn,
        work_dates,
        occ_description,
        is_negative DESC,
        fringe_description

      ----------------------------------------------------------------------------------------------------
      -- Drop Temp tables
      --	tables created in called SP
	  -- select * from #generic_union_keys;
-- SELECT * FROM #generic_union_keys order by ssn;
-- SELECT * FROM #generic_union_data order by ssn;

      IF OBJECT_ID('tempdb..#generic_union_keys') IS NOT NULL
--        DROP TABLE #generic_union_keys

      IF OBJECT_ID('tempdb..#generic_keys') IS NOT NULL
        DROP TABLE #generic_keys

      IF OBJECT_ID('tempdb..#generic_union_data') IS NOT NULL
        DROP TABLE #generic_union_data

      --	local tables
      IF OBJECT_ID('tempdb..#tmpAddr') IS NOT NULL
        DROP TABLE #tmpaddr

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult

      IF OBJECT_ID('tempdb..#tmpBatches') IS NOT NULL
        DROP TABLE #tmpbatches

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id

  ----------------------------------------------------------------------------------------------------
  END

Go

GRANT EXECUTE ON [CapsPay].[rp_union] TO [db_executor]

Go 
