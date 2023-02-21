SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [CapsPay].[rp_invoice_summary] @P_Office                TINYINT,
                                                @P_Client_Id             VARCHAR(MAX),
                                                @P_Project_Id            VARCHAR(MAX),
                                                @P_Invoice_Group_Id_From BIGINT,
                                                @P_Invoice_Group_Id_To   BIGINT,
                                                @P_Invoice_Num_From      BIGINT,
                                                @P_Invoice_Num_To        BIGINT,
                                                @P_Batch_Id_From         BIGINT,
                                                @P_Batch_Id_To           BIGINT,
                                                @P_Invoice_Date_From     DATE,
                                                @P_Invoice_Date_To       DATE,
                                                @P_Work_Date_From        DATE,
                                                @P_Work_Date_To          DATE,
                                                @P_Aggregate_By          VARCHAR(50),
                                                @P_Order_By              VARCHAR(50),
                                                @P_Eor_Id                TINYINT,
                                                @P_User_Id               INT
AS
    SET Nocount ON;
    SET TRANSACTION Isolation Level READ Uncommitted;

  BEGIN
      DECLARE @Sql NVARCHAR(Max);
      DECLARE @V_Print_Params VARCHAR(Max);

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

      IF @P_Office IS NOT NULL
        BEGIN
            SET @V_Print_Params = concat(@V_Print_Params, 'Office : ', (SELECT process_center_name
                                                                        FROM   Capspay.Ax_Office
                                                                        WHERE  office_id = @P_Office), ';    ')
        END

      IF @P_Client_Id IS NOT NULL
        BEGIN
            SET @V_Print_Params = concat(@V_Print_Params, 'Client : ', (SELECT STUFF((SELECT DISTINCT
                                                                                             concat(';', client_name)
                                                                                      FROM   Capspay.Cl_Client icl
                                                                                      JOIN   #tmp_client_id ON #tmp_Client_Id.client_id = icl.client_id
                                                                                      ORDER  BY
                                                                                       concat(';', client_name)
                                                                                      FOR Xml Path ('')), 1, 1, '') AS Client_name), ';    ')
        END

      IF @P_Project_Id IS NOT NULL
        BEGIN
            SET @V_Print_Params = concat(@V_Print_Params, 'Project : ', (SELECT DISTINCT
                                                                                STUFF((SELECT DISTINCT
                                                                                              concat(';', icl.proj_name)
                                                                                       FROM   Capspay.Cl_Project icl
                                                                                       JOIN   #tmp_project_id ON #tmp_Project_Id.project_id = icl.project_id
                                                                                       ORDER  BY
                                                                                        concat(';', icl.proj_name)
                                                                                       FOR Xml Path ('')), 1, 1, '') AS Proj_Name), ';    ')
        END

      IF @P_Invoice_Group_Id_From IS NOT NULL
        BEGIN
            SET @V_Print_Params = concat(@V_Print_Params, 'Invoice Group : ', CONVERT(VARCHAR, @P_Invoice_Group_Id_From))

            IF @P_Invoice_Group_Id_To IS NOT NULL
               AND @P_Invoice_Group_Id_To != @P_Invoice_Group_Id_From
              SET @V_Print_Params = concat(@V_Print_Params, ' to ', CONVERT(VARCHAR, @P_Invoice_Group_Id_To))
            ELSE
              SET @V_Print_Params = concat(@V_Print_Params, ';    ')
        END

      IF @P_Invoice_Num_From IS NOT NULL
        BEGIN
            SET @V_Print_Params = concat(@V_Print_Params, 'Invoice : ', CONVERT(VARCHAR, @P_Invoice_Num_From))

            IF @P_Invoice_Num_To IS NOT NULL
               AND @P_Invoice_Num_To != @P_Invoice_Num_From
              SET @V_Print_Params = concat(@V_Print_Params, ' to ', CONVERT(VARCHAR, @P_Invoice_Num_To))
            ELSE
              SET @V_Print_Params = concat(@V_Print_Params, ';    ')
        END

      IF @P_Batch_Id_From IS NOT NULL
        BEGIN
            SET @V_Print_Params = concat(@V_Print_Params, 'Invoice Group : ', CONVERT(VARCHAR, @P_Batch_Id_From))

            IF @P_Batch_Id_To IS NOT NULL
               AND @P_Batch_Id_To != @P_Batch_Id_From
              SET @V_Print_Params = concat(@V_Print_Params, ' to ', CONVERT(VARCHAR, @P_Batch_Id_To))
            ELSE
              SET @V_Print_Params = concat(@V_Print_Params, ';    ')
        END

      IF @P_Invoice_Date_From IS NOT NULL
        BEGIN
            SET @V_Print_Params = concat(@V_Print_Params, 'Invoice Date : ', format(CONVERT(DATE, @P_Invoice_Date_From), 'MM/dd/yyyy'))

            IF @P_Invoice_Date_To IS NOT NULL
               AND @P_Invoice_Date_To != @P_Invoice_Date_From
              SET @V_Print_Params = concat(@V_Print_Params, ' to ', format(CONVERT(DATE, @P_Invoice_Date_To), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @V_Print_Params = concat(@V_Print_Params, ';    ')
        END

      IF @P_Work_Date_From IS NOT NULL
        BEGIN
            SET @V_Print_Params = concat(@V_Print_Params, 'Invoice Date : ', format(CONVERT(DATE, @P_Work_Date_From), 'MM/dd/yyyy'))

            IF @P_Work_Date_To IS NOT NULL
               AND @P_Work_Date_To != @P_Work_Date_From
              SET @V_Print_Params = concat(@V_Print_Params, ' to ', format(CONVERT(DATE, @P_Work_Date_To), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @V_Print_Params = concat(@V_Print_Params, ';    ')
        END

      IF @P_Aggregate_By IS NOT NULL
        SET @V_Print_Params = concat(@V_Print_Params, 'Aggregate By: ', @P_Aggregate_By, ';    ')

      IF @P_Eor_Id IS NOT NULL
        BEGIN
            SET @V_Print_Params = concat(@V_Print_Params, 'Corp : ', (SELECT corp_name
                                                                      FROM   Capspay.Aa_Eor
                                                                      WHERE  eor_id = @P_Eor_Id), ';    ')
        END

      IF @P_User_Id IS NOT NULL
        BEGIN
            SET @V_Print_Params = concat(@V_Print_Params, 'User : ', (SELECT [user_id]
                                                                      FROM   Capspay.Sys_Security_User
                                                                      WHERE  security_user_id = @P_User_Id), ';    ')
        END

      SELECT DISTINCT *, 

	   REPLACE((STUFF((SELECT DISTINCT
                                                 concat(',', proj3.proj_name)
                                          FROM   Capspay.Cl_Project proj3
										  INNER JOIN CapsPay.Pa_Batch ipb ON ipb.Project_Id = proj3.Project_Id
										  INNER JOIN CapsPay.Pr_Invoice iinv ON iinv.Invoice_Id = ipb.Invoice_Id AND iinv.Is_Deleted=0										  
                                          WHERE  iinv.Invoice_Group_Id=a.idInvoice_group
                                          ORDER  BY
                                           concat(',', proj3.proj_name)
                                          FOR Xml Path ('')), 1, 1, '')), '&amp;', '&') AS Proj_Name,
                          STUFF((SELECT DISTINCT
                                        concat(',', proj2.job_number)
                                 FROM   Capspay.Cl_Project proj2
										  INNER JOIN CapsPay.Pa_Batch ipb ON ipb.Project_Id = proj2.Project_Id
										  INNER JOIN CapsPay.Pr_Invoice iinv ON iinv.Invoice_Id = ipb.Invoice_Id AND iinv.Is_Deleted=0										  
                                          WHERE  iinv.Invoice_Group_Id=a.idInvoice_group
                                 ORDER  BY
                                  concat(',', proj2.job_number)
                                 FOR Xml Path ('')), 1, 1, '')AS job_number,
                          STUFF((SELECT DISTINCT
                                        concat(',', batch1.batch_id)
                                 FROM   Capspay.Pa_Batch batch1
										  INNER JOIN CapsPay.Pr_Invoice iinv ON iinv.Invoice_Id = batch1.Invoice_Id AND iinv.Is_Deleted=0										  
                                          WHERE  iinv.Invoice_Group_Id=a.idInvoice_group
                                        AND batch1.is_deleted = 0
                                 ORDER  BY
                                  concat(',', batch1.batch_id)
                                 FOR Xml Path ('')), 1, 1, '') AS batches--,

      INTO   #tmp_results
      FROM   
	((SELECT     DISTINCT
                          office.process_center_name AS Process_Center_Name,
                          isnull(office.addr_line_1, '') AS Addr_Line_1,
                          isnull(office.addr_line_2, '') AS Addr_Line_2,
                          isnull(office.addr_city, '') AS Addr_City,
                          isnull(office.addr_state, '') AS Addr_State,
                          isnull(office.addr_zip, '') AS Addr_Zip,
                          isnull(office.addr_country, '') AS Addr_Country,
                          isnull(office.phone, '') AS phone,
                          cl.client_id AS idClient,
                          cl.am_customer_num AS am_customer_num,
                          CASE
                            WHEN isnull(clAddr.production_company, '') != '' THEN
                              clAddr.production_company
                            ELSE
                              cl.client_name
                          END AS Client_Name,
                          cont_type.contract_type AS client_type,
            --              REPLACE((STUFF((SELECT DISTINCT
            --                                     concat(',', proj3.proj_name)
            --                              FROM   Capspay.Cl_Project proj3
										  --INNER JOIN CapsPay.Pa_Batch ipb ON ipb.Project_Id = proj3.Project_Id
										  --INNER JOIN CapsPay.Pr_Invoice iinv ON iinv.Invoice_Id = ipb.Invoice_Id AND iinv.Is_Deleted=0										  
            --                              WHERE  iinv.Invoice_Group_Id=ig.invoice_group_id
            --                              ORDER  BY
            --                               concat(',', proj3.proj_name)
            --                              FOR Xml Path ('')), 1, 1, '')), '&amp;', '&') AS Proj_Name,
            --              STUFF((SELECT DISTINCT
            --                            concat(',', proj2.job_number)
            --                     FROM   Capspay.Cl_Project proj2
										  --INNER JOIN CapsPay.Pa_Batch ipb ON ipb.Project_Id = proj2.Project_Id
										  --INNER JOIN CapsPay.Pr_Invoice iinv ON iinv.Invoice_Id = ipb.Invoice_Id AND iinv.Is_Deleted=0										  
            --                              WHERE  iinv.Invoice_Group_Id=ig.invoice_group_id
            --                     ORDER  BY
            --                      concat(',', proj2.job_number)
            --                     FOR Xml Path ('')), 1, 1, '')AS job_number,
            --              STUFF((SELECT DISTINCT
            --                            concat(',', batch1.batch_id)
            --                     FROM   Capspay.Pa_Batch batch1
										  --INNER JOIN CapsPay.Pr_Invoice iinv ON iinv.Invoice_Id = batch1.Invoice_Id AND iinv.Is_Deleted=0										  
            --                              WHERE  iinv.Invoice_Group_Id=ig.invoice_group_id
            --                            AND batch1.is_deleted = 0
            --                            AND pb.is_deleted = 0
            --                     ORDER  BY
            --                      concat(',', batch1.batch_id)
            --                     FOR Xml Path ('')), 1, 1, '') AS batches,
                          ig.invoice_group_id AS idInvoice_group,
                          ig.pay_date AS pay_date,
                          inv.invoice_id AS idInvoice,
                          inv.invoice_num AS invoice_num,
                          CONVERT(DATE, NULL) AS min_work_date,
                          CONVERT(DATE, NULL) AS max_work_date,
                          concat(isnull(usr.first_name, ''), ' ', isnull(usr.last_name, '')) AS UserName,
                          inv.invoice_num AS aggregate_by,
                          eor.corp_name AS eor_name,
                          isnull(eor.logo_path, '') AS logo_path
               FROM       Capspay.Pr_Invoice_Group ig
               INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                                    AND inv.is_deleted = 0
               INNER JOIN Capspay.Pa_Batch pb ON inv.invoice_id = pb.invoice_id
                                                 AND pb.is_deleted = 0
               INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                     AND proj.is_deleted = 0
               INNER JOIN Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                  AND cl.is_deleted = 0
               LEFT JOIN  Capspay.Cl_Client_Billing_Contact clAddr ON cl.client_id = clAddr.client_id
                                                                      AND clAddr.addr_type = 'P'
                                                                      AND clAddr.is_deleted = 0
               INNER JOIN Capspay.Ax_Office office ON COALESCE(ig.invoice_office_id, pb.invoice_office_id) = office.office_id
                                                      AND office.is_deleted = 0
               INNER JOIN Capspay.Tc_Timecard_Header tch ON pb.batch_id = tch.batch_id
                                                            AND tch.is_deleted = 0
               INNER JOIN CapsPay.tc_timecard_gross tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                           AND tcg.is_deleted = 0
               INNER JOIN Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                                     AND ps.is_deleted = 0
               INNER JOIN Capspay.Aa_Eor eor ON ig.eor_id = eor.eor_id
                                                AND eor.is_deleted = 0
               LEFT JOIN  Capspay.Sys_Security_User usr ON usr.security_user_id = @P_User_Id
               LEFT JOIN  Capspay.Hg_Contract_Type cont_type ON cont_type.contract_type_id = proj.contract_type_id
                                                                AND cont_type.is_deleted = 0
			   WHERE      ig.eor_id = @P_Eor_Id
                          AND (@P_Invoice_Group_Id_From IS NULL
                                OR (ig.invoice_group_id >= @P_Invoice_Group_Id_From
                                    AND ig.invoice_group_id <= @P_Invoice_Group_Id_To))
                          AND (@P_Invoice_Num_From IS NULL
                                OR (inv.invoice_num >= @P_Invoice_Num_From
                                    AND inv.invoice_num <= @P_Invoice_Num_To))
                          AND (@P_Batch_Id_From IS NULL
                                OR (pb.batch_id >= @P_Batch_Id_From
                                    AND pb.batch_id <= @P_Batch_Id_To))
                          AND (@P_Office IS NULL
                                OR (office.office_id = @P_Office))
                          AND (@P_Client_Id IS NULL
                                OR (Cl.client_id IN (SELECT *
                                                     FROM   #tmp_client_id)))
                          AND (@P_Project_Id IS NULL
                                OR (Proj.project_id IN (SELECT *
                                                        FROM   #tmp_project_id)))
                          AND (@P_Invoice_Date_From IS NULL
                                OR (ig.pay_date >= @P_Invoice_Date_From
                                    AND ig.pay_date <= @P_Invoice_Date_To))
                          AND (@P_Work_Date_From IS NULL
                                OR (tcg.work_start_date >= @P_Work_Date_From
                                    AND tcg.work_start_date <= @P_Work_Date_To))
                          AND ig.is_finalized = 1
                          AND ig.is_deleted = 0
               UNION ALL
               SELECT     DISTINCT
                          office.process_center_name AS Process_Center_Name,
                          isnull(office.addr_line_1, '') AS Addr_Line_1,
                          isnull(office.addr_line_2, '') AS Addr_Line_2,
                          isnull(office.addr_city, '') AS Addr_City,
                          isnull(office.addr_state, '') AS Addr_State,
                          isnull(office.addr_zip, '') AS Addr_Zip,
                          isnull(office.addr_country, '') AS Addr_Country,
                          isnull(office.phone, '') AS phone,
                          cl.client_id AS idClient,
                          cl.am_customer_num AS am_customer_num,
                          CASE
                            WHEN isnull(clAddr.production_company, '') != '' THEN
                              clAddr.production_company
                            ELSE
                              cl.client_name
                          END AS Client_Name,
                          cont_type.contract_type AS client_type,
            --              REPLACE((STUFF((SELECT DISTINCT
            --                                     concat(',', proj3.proj_name)
            --                              FROM   Capspay.Cl_Project proj3
										  --INNER JOIN CapsPay.Pa_Batch ipb ON ipb.Project_Id = proj3.Project_Id
										  --INNER JOIN CapsPay.Pr_Invoice iinv ON iinv.Invoice_Id = ipb.Invoice_Id AND iinv.Is_Deleted=0										  
            --                              WHERE  iinv.Invoice_Group_Id=ig.invoice_group_id
            --                              ORDER  BY
            --                               concat(',', proj3.proj_name)
            --                              FOR Xml Path ('')), 1, 1, '')), '&amp;', '&') AS Proj_Name,
            --              STUFF((SELECT DISTINCT
            --                            concat(',', proj2.job_number)
            --                     FROM   Capspay.Cl_Project proj2
										  --INNER JOIN CapsPay.Pa_Batch ipb ON ipb.Project_Id = proj2.Project_Id
										  --INNER JOIN CapsPay.Pr_Invoice iinv ON iinv.Invoice_Id = ipb.Invoice_Id AND iinv.Is_Deleted=0										  
            --                              WHERE  iinv.Invoice_Group_Id=ig.invoice_group_id
            --                     ORDER  BY
            --                      concat(',', proj2.job_number)
            --                     FOR Xml Path ('')), 1, 1, '')AS job_number,
            --              STUFF((SELECT DISTINCT
            --                            concat(',', batch1.batch_id)
            --                     FROM   Capspay.Pa_Batch batch1
										  --INNER JOIN CapsPay.Pr_Invoice iinv ON iinv.Invoice_Id = batch1.Invoice_Id AND iinv.Is_Deleted=0										  
            --                              WHERE  iinv.Invoice_Group_Id=ig.invoice_group_id
            --                            AND batch1.is_deleted = 0
            --                     ORDER  BY
            --                      concat(',', batch1.batch_id)
            --                     FOR Xml Path ('')), 1, 1, '') AS batches,
                          ig.invoice_group_id AS idInvoice_group,
                          ig.pay_date AS pay_date,
                          inv.invoice_id AS idInvoice,
                          inv.invoice_num AS invoice_num,
                          CONVERT(DATE, NULL) AS min_work_date,
                          CONVERT(DATE, NULL) AS max_work_date,
                          concat(isnull(usr.first_name, ''), ' ', isnull(usr.last_name, '')) AS UserName,
                          inv.invoice_num AS aggregate_by,
                          eor.corp_name AS eor_name,
                          isnull(eor.logo_path, '') AS logo_path
               FROM       Capspay.Pr_Invoice_Group ig
               INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                                    AND inv.is_deleted = 0
               INNER JOIN Capspay.Pa_Batch pb ON inv.invoice_id = pb.invoice_id
                                                 AND pb.is_deleted = 0
               INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                     AND proj.is_deleted = 0
               INNER JOIN Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                  AND cl.is_deleted = 0
               LEFT JOIN  Capspay.Cl_Client_Billing_Contact clAddr ON cl.client_id = clAddr.client_id
                                                                      AND clAddr.addr_type = 'P'
                                                                      AND clAddr.is_deleted = 0
               INNER JOIN Capspay.Ax_Office office ON COALESCE(ig.invoice_office_id, pb.invoice_office_id) = office.office_id
                                                      AND office.is_deleted = 0
               INNER JOIN Capspay.Tc_Timecard_Header tch ON pb.batch_id = tch.batch_id
                                                            AND tch.is_deleted = 0
               INNER JOIN CapsPay.tc_expense tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                    AND tcg.is_deleted = 0
               INNER JOIN Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                                     AND ps.is_deleted = 0
               INNER JOIN Capspay.Aa_Eor eor ON ig.eor_id = eor.eor_id
                                                AND eor.is_deleted = 0
               LEFT JOIN  Capspay.Sys_Security_User usr ON usr.security_user_id = @P_User_Id
               LEFT JOIN  Capspay.Hg_Contract_Type cont_type ON cont_type.contract_type_id = proj.contract_type_id
                                                                AND cont_type.is_deleted = 0
			   WHERE      ig.eor_id = @P_Eor_Id
                          AND (@P_Invoice_Group_Id_From IS NULL
                                OR (ig.invoice_group_id >= @P_Invoice_Group_Id_From
                                    AND ig.invoice_group_id <= @P_Invoice_Group_Id_To))
                          AND (@P_Invoice_Num_From IS NULL
                                OR (inv.invoice_num >= @P_Invoice_Num_From
                                    AND inv.invoice_num <= @P_Invoice_Num_To))
                          AND (@P_Batch_Id_From IS NULL
                                OR (pb.batch_id >= @P_Batch_Id_From
                                    AND pb.batch_id <= @P_Batch_Id_To))
                          AND (@P_Office IS NULL
                                OR (office.office_id = @P_Office))
                          AND (@P_Client_Id IS NULL
                                OR (Cl.client_id IN (SELECT *
                                                     FROM   #tmp_client_id)))
                          AND (@P_Project_Id IS NULL
                                OR (Proj.project_id IN (SELECT *
                                                        FROM   #tmp_project_id)))
                          AND (@P_Invoice_Date_From IS NULL
                                OR (ig.pay_date >= @P_Invoice_Date_From
                                    AND ig.pay_date <= @P_Invoice_Date_To))
                          AND (@P_Work_Date_From IS NULL
                                OR (tcg.expense_date >= @P_Work_Date_From
                                    AND tcg.expense_date <= @P_Work_Date_To))
                          AND ig.is_finalized = 1
                          AND ig.is_deleted = 0
               UNION ALL
               SELECT     DISTINCT
                          office.process_center_name AS Process_Center_Name,
                          isnull(office.addr_line_1, '') AS Addr_Line_1,
                          isnull(office.addr_line_2, '') AS Addr_Line_2,
                          isnull(office.addr_city, '') AS Addr_City,
                          isnull(office.addr_state, '') AS Addr_State,
                          isnull(office.addr_zip, '') AS Addr_Zip,
                          isnull(office.addr_country, '') AS Addr_Country,
                          isnull(office.phone, '') AS phone,
                          cl.client_id AS idClient,
                          cl.am_customer_num AS am_customer_num,
                          CASE
                            WHEN isnull(clAddr.production_company, '') != '' THEN
                              clAddr.production_company
                            ELSE
                              cl.client_name
                          END AS Client_Name,
                          cont_type.contract_type AS client_type,
            --              REPLACE((STUFF((SELECT DISTINCT
            --                                     concat(',', proj3.proj_name)
            --                              FROM   Capspay.Cl_Project proj3
										  --INNER JOIN CapsPay.Pa_Batch ipb ON ipb.Project_Id = proj3.Project_Id
										  --INNER JOIN CapsPay.Pr_Invoice iinv ON iinv.Invoice_Id = ipb.Invoice_Id AND iinv.Is_Deleted=0										  
            --                              WHERE  iinv.Invoice_Group_Id=ig.invoice_group_id
            --                              ORDER  BY
            --                               concat(',', proj3.proj_name)
            --                              FOR Xml Path ('')), 1, 1, '')), '&amp;', '&') AS Proj_Name,
            --              STUFF((SELECT DISTINCT
            --                            concat(',', proj2.job_number)
            --                     FROM   Capspay.Cl_Project proj2
										  --INNER JOIN CapsPay.Pa_Batch ipb ON ipb.Project_Id = proj2.Project_Id
										  --INNER JOIN CapsPay.Pr_Invoice iinv ON iinv.Invoice_Id = ipb.Invoice_Id AND iinv.Is_Deleted=0										  
            --                              WHERE  iinv.Invoice_Group_Id=ig.invoice_group_id
            --                     ORDER  BY
            --                      concat(',', proj2.job_number)
            --                     FOR Xml Path ('')), 1, 1, '')AS job_number,
            --              STUFF((SELECT DISTINCT
            --                            concat(',', batch1.batch_id)
            --                     FROM   Capspay.Pa_Batch batch1
										  --INNER JOIN CapsPay.Pr_Invoice iinv ON iinv.Invoice_Id = batch1.Invoice_Id AND iinv.Is_Deleted=0										  
            --                              WHERE  iinv.Invoice_Group_Id=ig.invoice_group_id
            --                            AND batch1.is_deleted = 0
            --                     ORDER  BY
            --                      concat(',', batch1.batch_id)
            --                     FOR Xml Path ('')), 1, 1, '') AS batches,
                          ig.invoice_group_id AS idInvoice_group,
                          ig.pay_date AS pay_date,
                          inv.invoice_id AS idInvoice,
                          inv.invoice_num AS invoice_num,
                          CONVERT(DATE, NULL) AS min_work_date,
                          CONVERT(DATE, NULL) AS max_work_date,
                          concat(isnull(usr.first_name, ''), ' ', isnull(usr.last_name, '')) AS UserName,
                          inv.invoice_num AS aggregate_by,
                          eor.corp_name AS eor_name,
                          isnull(eor.logo_path, '') AS logo_path
               FROM       Capspay.Pr_Invoice_Group ig
               INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                                    AND inv.is_deleted = 0
               INNER JOIN Capspay.Pa_Batch pb ON inv.invoice_id = pb.invoice_id
                                                 AND pb.is_deleted = 0
               INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                     AND proj.is_deleted = 0
               INNER JOIN Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                  AND cl.is_deleted = 0
               LEFT JOIN  Capspay.Cl_Client_Billing_Contact clAddr ON cl.client_id = clAddr.client_id
                                                                      AND clAddr.addr_type = 'P'
                                                                      AND clAddr.is_deleted = 0
               INNER JOIN Capspay.Ax_Office office ON COALESCE(ig.invoice_office_id, pb.invoice_office_id) = office.office_id
                                                      AND office.is_deleted = 0
               INNER JOIN Capspay.Tc_Timecard_Header tch ON pb.batch_id = tch.batch_id
                                                            AND tch.is_deleted = 0
               INNER JOIN CapsPay.Tc_Other_Pay tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                      AND tcg.is_deleted = 0
               INNER JOIN Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                                     AND ps.is_deleted = 0
               INNER JOIN Capspay.Aa_Eor eor ON ig.eor_id = eor.eor_id
                                                AND eor.is_deleted = 0
               LEFT JOIN  Capspay.Sys_Security_User usr ON usr.security_user_id = @P_User_Id
               LEFT JOIN  Capspay.Hg_Contract_Type cont_type ON cont_type.contract_type_id = proj.contract_type_id
                                                                AND cont_type.is_deleted = 0
			   WHERE      ig.eor_id = @P_Eor_Id
                          AND (@P_Invoice_Group_Id_From IS NULL
                                OR (ig.invoice_group_id >= @P_Invoice_Group_Id_From
                                    AND ig.invoice_group_id <= @P_Invoice_Group_Id_To))
                          AND (@P_Invoice_Num_From IS NULL
                                OR (inv.invoice_num >= @P_Invoice_Num_From
                                    AND inv.invoice_num <= @P_Invoice_Num_To))
                          AND (@P_Batch_Id_From IS NULL
                                OR (pb.batch_id >= @P_Batch_Id_From
                                    AND pb.batch_id <= @P_Batch_Id_To))
                          AND (@P_Office IS NULL
                                OR (office.office_id = @P_Office))
                          AND (@P_Client_Id IS NULL
                                OR (Cl.client_id IN (SELECT *
                                                     FROM   #tmp_client_id)))
                          AND (@P_Project_Id IS NULL
                                OR (Proj.project_id IN (SELECT *
                                                        FROM   #tmp_project_id)))
                          AND (@P_Invoice_Date_From IS NULL
                                OR (ig.pay_date >= @P_Invoice_Date_From
                                    AND ig.pay_date <= @P_Invoice_Date_To))
                          AND (@P_Work_Date_From IS NULL
                                OR (tcg.other_pay_date >= @P_Work_Date_From
                                    AND tcg.other_pay_date <= @P_Work_Date_To))
                          AND ig.is_finalized = 1
                          AND ig.is_deleted = 0)
      --        UNION
      --        (SELECT     DISTINCT
      --                    office.process_center_name AS Process_Center_Name,
      --                    isnull(office.addr_line_1, '') AS Addr_Line_1,
      --                    isnull(office.addr_line_2, '') AS Addr_Line_2,
      --                    isnull(office.addr_city, '') AS Addr_City,
      --                    isnull(office.addr_state, '') AS Addr_State,
      --                    isnull(office.addr_zip, '') AS Addr_Zip,
      --                    isnull(office.addr_country, '') AS Addr_Country,
      --                    isnull(office.phone, '') AS phone,
      --                    cl.client_id AS idClient,
      --                    cl.am_customer_num AS am_customer_num,
      --                    CASE
      --                      WHEN isnull(clAddr.production_company, '') != '' THEN
      --                        clAddr.production_company
      --                      ELSE
      --                        cl.client_name
      --                    END AS Client_Name,
      --                    cont_type.contract_type AS client_type,
      --                    REPLACE((STUFF((SELECT DISTINCT
      --                                           concat(',', proj3.proj_name)
      --                                    FROM   Capspay.Cl_Project proj3
						--				  INNER JOIN CapsPay.Pa_Batch ipb ON ipb.Project_Id = proj3.Project_Id
						--				  INNER JOIN CapsPay.Pr_Invoice iinv ON iinv.Invoice_Id = ipb.Invoice_Id AND iinv.Is_Deleted=0										  
      --                                    WHERE  iinv.Invoice_Group_Id=ig.invoice_group_id
      --                                    ORDER  BY
      --                                     concat(',', proj3.proj_name)
      --                                    FOR Xml Path ('')), 1, 1, '')), '&amp;', '&') AS Proj_Name,
      --                    STUFF((SELECT DISTINCT
      --                                  concat(',', proj2.job_number)
      --                           FROM   Capspay.Cl_Project proj2
						--				  INNER JOIN CapsPay.Pa_Batch ipb ON ipb.Project_Id = proj2.Project_Id
						--				  INNER JOIN CapsPay.Pr_Invoice iinv ON iinv.Invoice_Id = ipb.Invoice_Id AND iinv.Is_Deleted=0										  
      --                                    WHERE  iinv.Invoice_Group_Id=ig.invoice_group_id
      --                           ORDER  BY
      --                            concat(',', proj2.job_number)
      --                           FOR Xml Path ('')), 1, 1, '')AS job_number,
      --                    STUFF((SELECT DISTINCT
      --                                  concat(',', batch1.batch_id)
      --                           FROM   Capspay.Pa_Batch batch1
						--				  INNER JOIN CapsPay.Pr_Invoice iinv ON iinv.Invoice_Id = batch1.Invoice_Id AND iinv.Is_Deleted=0										  
      --                                    WHERE  iinv.Invoice_Group_Id=ig.invoice_group_id
      --                                  AND batch1.is_deleted = 0
      --                           ORDER  BY
      --                            concat(',', batch1.batch_id)
      --                           FOR Xml Path ('')), 1, 1, '') AS batches,
      --                    ig.invoice_group_id AS idInvoice_group,
      --                    ig.pay_date AS pay_date,
      --                    inv.invoice_id AS idInvoice,
      --                    inv.invoice_num AS invoice_num,
      --                    CONVERT(DATE, NULL) AS min_work_date,
      --                    CONVERT(DATE, NULL) AS max_work_date,
      --                    concat(isnull(usr.first_name, ''), ' ', isnull(usr.last_name, '')) AS UserName,
      --                    inv.invoice_num AS aggregate_by,
      --                    eor.corp_name AS eor_name,
      --                    isnull(eor.logo_path, '') AS logo_path
      --         FROM       Capspay.Pr_Invoice_Group ig
      --         INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
      --                                              AND inv.is_deleted = 0
      --         INNER JOIN Capspay.Pa_Batch pb ON inv.invoice_id = pb.invoice_id
      --                                           AND pb.is_deleted = 0
      --         INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
      --                                               AND proj.is_deleted = 0
      --         INNER JOIN Capspay.Cl_Client cl ON proj.client_id = cl.client_id
      --                                            AND cl.is_deleted = 0
      --         LEFT JOIN  Capspay.Cl_Client_Billing_Contact clAddr ON cl.client_id = clAddr.client_id
      --                                                                AND clAddr.addr_type = 'P'
      --                                                                AND clAddr.is_deleted = 0
      --         INNER JOIN Capspay.Ax_Office office ON COALESCE(ig.invoice_office_id, pb.invoice_office_id) = office.office_id
      --                                                AND office.is_deleted = 0
      --         INNER JOIN Capspay.Tc_Timecard_Header tch ON pb.batch_id = tch.batch_id
      --                                                      AND tch.is_deleted = 0
      --         INNER JOIN CapsPay.vw_Tc_Other_Pay tcg ON tch.timecard_header_id = tcg.timecard_header_id
      --                                                AND tcg.is_deleted = 0
      --         INNER JOIN Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
      --                                               AND ps.is_deleted = 0
      --         INNER JOIN Capspay.Aa_Eor eor ON ig.eor_id = eor.eor_id
      --                                          AND eor.is_deleted = 0
      --         LEFT JOIN  Capspay.Sys_Security_User usr ON usr.security_user_id = @P_User_Id
      --         LEFT JOIN  Capspay.Hg_Contract_Type cont_type ON cont_type.contract_type_id = proj.contract_type_id
      --                                                          AND cont_type.is_deleted = 0
			   --WHERE      ig.eor_id = @P_Eor_Id
      --                    AND (@P_Invoice_Group_Id_From IS NULL
      --                          OR (ig.invoice_group_id >= @P_Invoice_Group_Id_From
      --                              AND ig.invoice_group_id <= @P_Invoice_Group_Id_To))
      --                    AND (@P_Invoice_Num_From IS NULL
      --                          OR (inv.invoice_num >= @P_Invoice_Num_From
      --                              AND inv.invoice_num <= @P_Invoice_Num_To))
      --                    AND (@P_Batch_Id_From IS NULL
      --                          OR (pb.batch_id >= @P_Batch_Id_From
      --                              AND pb.batch_id <= @P_Batch_Id_To))
      --         UNION ALL
      --         SELECT     DISTINCT
      --                    office.process_center_name AS Process_Center_Name,
      --                    isnull(office.addr_line_1, '') AS Addr_Line_1,
      --                    isnull(office.addr_line_2, '') AS Addr_Line_2,
      --                    isnull(office.addr_city, '') AS Addr_City,
      --                    isnull(office.addr_state, '') AS Addr_State,
      --                    isnull(office.addr_zip, '') AS Addr_Zip,
      --                    isnull(office.addr_country, '') AS Addr_Country,
      --                    isnull(office.phone, '') AS phone,
      --                    cl.client_id AS idClient,
      --                    cl.am_customer_num AS am_customer_num,
      --                    CASE
      --                      WHEN isnull(clAddr.production_company, '') != '' THEN
      --                        clAddr.production_company
      --                      ELSE
      --                        cl.client_name
      --                    END AS Client_Name,
      --                    cont_type.contract_type AS client_type,
      --                    REPLACE((STUFF((SELECT DISTINCT
      --                                           concat(',', proj3.proj_name)
      --                                    FROM   Capspay.Cl_Project proj3
						--				  INNER JOIN CapsPay.Pa_Batch ipb ON ipb.Project_Id = proj3.Project_Id
						--				  INNER JOIN CapsPay.Pr_Invoice iinv ON iinv.Invoice_Id = ipb.Invoice_Id AND iinv.Is_Deleted=0										  
      --                                    WHERE  iinv.Invoice_Group_Id=ig.invoice_group_id
      --                                    ORDER  BY
      --                                     concat(',', proj3.proj_name)
      --                                    FOR Xml Path ('')), 1, 1, '')), '&amp;', '&') AS Proj_Name,
      --                    STUFF((SELECT DISTINCT
      --                                  concat(',', proj2.job_number)
      --                           FROM   Capspay.Cl_Project proj2
						--				  INNER JOIN CapsPay.Pa_Batch ipb ON ipb.Project_Id = proj2.Project_Id
						--				  INNER JOIN CapsPay.Pr_Invoice iinv ON iinv.Invoice_Id = ipb.Invoice_Id AND iinv.Is_Deleted=0										  
      --                                    WHERE  iinv.Invoice_Group_Id=ig.invoice_group_id
      --                           ORDER  BY
      --                            concat(',', proj2.job_number)
      --                           FOR Xml Path ('')), 1, 1, '')AS job_number,
      --                    STUFF((SELECT DISTINCT
      --                                  concat(',', batch1.batch_id)
      --                           FROM   Capspay.Pa_Batch batch1
						--				  INNER JOIN CapsPay.Pr_Invoice iinv ON iinv.Invoice_Id = batch1.Invoice_Id AND iinv.Is_Deleted=0										  
      --                                    WHERE  iinv.Invoice_Group_Id=ig.invoice_group_id
      --                                  AND batch1.is_deleted = 0
      --                           ORDER  BY
      --                            concat(',', batch1.batch_id)
      --                           FOR Xml Path ('')), 1, 1, '') AS batches,
      --                    ig.invoice_group_id AS idInvoice_group,
      --                    ig.pay_date AS pay_date,
      --                    inv.invoice_id AS idInvoice,
      --                    inv.invoice_num AS invoice_num,
      --                    CONVERT(DATE, NULL) AS min_work_date,
      --                    CONVERT(DATE, NULL) AS max_work_date,
      --                    concat(isnull(usr.first_name, ''), ' ', isnull(usr.last_name, '')) AS UserName,
      --                    inv.invoice_num AS aggregate_by,
      --                    eor.corp_name AS eor_name,
      --                    isnull(eor.logo_path, '') AS logo_path
      --         FROM       Capspay.Pr_Invoice_Group ig
      --         INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
      --                                              AND inv.is_deleted = 0
      --         INNER JOIN Capspay.Pa_Batch pb ON inv.invoice_id = pb.invoice_id
      --                                           AND pb.is_deleted = 0
      --         INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
      --                                               AND proj.is_deleted = 0
      --         INNER JOIN Capspay.Cl_Client cl ON proj.client_id = cl.client_id
      --                                            AND cl.is_deleted = 0
      --         LEFT JOIN  Capspay.Cl_Client_Billing_Contact clAddr ON cl.client_id = clAddr.client_id
      --                                                                AND clAddr.addr_type = 'P'
      --                                                                AND clAddr.is_deleted = 0
      --         INNER JOIN Capspay.Ax_Office office ON COALESCE(ig.invoice_office_id, pb.invoice_office_id) = office.office_id
      --                                                AND office.is_deleted = 0
      --         INNER JOIN Capspay.Tc_Timecard_Header tch ON pb.batch_id = tch.batch_id
      --                                                      AND tch.is_deleted = 0
      --         INNER JOIN CapsPay.vw_tc_expense tcg ON tch.timecard_header_id = tcg.timecard_header_id
      --                                              AND tcg.is_deleted = 0
      --         INNER JOIN Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
      --                                               AND ps.is_deleted = 0
      --         INNER JOIN Capspay.Aa_Eor eor ON ig.eor_id = eor.eor_id
      --                                          AND eor.is_deleted = 0
      --         LEFT JOIN  Capspay.Sys_Security_User usr ON usr.security_user_id = @P_User_Id
      --         LEFT JOIN  Capspay.Hg_Contract_Type cont_type ON cont_type.contract_type_id = proj.contract_type_id
      --                                                          AND cont_type.is_deleted = 0 
      --         WHERE      ig.eor_id = @P_Eor_Id
      --                    AND (@P_Invoice_Group_Id_From IS NULL
      --                          OR (ig.invoice_group_id >= @P_Invoice_Group_Id_From
      --                              AND ig.invoice_group_id <= @P_Invoice_Group_Id_To))
      --                    AND (@P_Invoice_Num_From IS NULL
      --                          OR (inv.invoice_num >= @P_Invoice_Num_From
      --                              AND inv.invoice_num <= @P_Invoice_Num_To))
      --                    AND (@P_Batch_Id_From IS NULL
      --                          OR (pb.batch_id >= @P_Batch_Id_From
      --                              AND pb.batch_id <= @P_Batch_Id_To))
      --         UNION ALL
      --         SELECT     DISTINCT
      --                    office.process_center_name AS Process_Center_Name,
      --                    isnull(office.addr_line_1, '') AS Addr_Line_1,
      --                    isnull(office.addr_line_2, '') AS Addr_Line_2,
      --                    isnull(office.addr_city, '') AS Addr_City,
      --                    isnull(office.addr_state, '') AS Addr_State,
      --                    isnull(office.addr_zip, '') AS Addr_Zip,
      --                    isnull(office.addr_country, '') AS Addr_Country,
      --                    isnull(office.phone, '') AS phone,
      --                    cl.client_id AS client_id,
      --                    cl.am_customer_num AS am_customer_num,
      --                    CASE
      --                      WHEN isnull(clAddr.production_company, '') != '' THEN
      --                        clAddr.production_company
      --                      ELSE
      --                        cl.client_name
      --                    END AS Client_Name,
      --                    cont_type.contract_type AS client_type,
      --                    REPLACE((STUFF((SELECT DISTINCT
      --                                           concat(',', proj3.proj_name)
      --                                    FROM   Capspay.Cl_Project proj3
						--				  INNER JOIN CapsPay.Pa_Batch ipb ON ipb.Project_Id = proj3.Project_Id
						--				  INNER JOIN CapsPay.Pr_Invoice iinv ON iinv.Invoice_Id = ipb.Invoice_Id AND iinv.Is_Deleted=0										  
      --                                    WHERE  iinv.Invoice_Group_Id=ig.invoice_group_id
      --                                    ORDER  BY
      --                                     concat(',', proj3.proj_name)
      --                                    FOR Xml Path ('')), 1, 1, '')), '&amp;', '&') AS Proj_Name,
      --                    STUFF((SELECT DISTINCT
      --                                  concat(',', proj2.job_number)
      --                           FROM   Capspay.Cl_Project proj2
						--				  INNER JOIN CapsPay.Pa_Batch ipb ON ipb.Project_Id = proj2.Project_Id
						--				  INNER JOIN CapsPay.Pr_Invoice iinv ON iinv.Invoice_Id = ipb.Invoice_Id AND iinv.Is_Deleted=0										  
      --                                    WHERE  iinv.Invoice_Group_Id=ig.invoice_group_id
      --                           ORDER  BY
      --                            concat(',', proj2.job_number)
      --                           FOR Xml Path ('')), 1, 1, '')AS job_number,
      --                    STUFF((SELECT DISTINCT
      --                                  concat(',', batch1.batch_id)
      --                           FROM   Capspay.Pa_Batch batch1
						--				  INNER JOIN CapsPay.Pr_Invoice iinv ON iinv.Invoice_Id = batch1.Invoice_Id AND iinv.Is_Deleted=0										  
      --                                    WHERE  iinv.Invoice_Group_Id=ig.invoice_group_id
      --                                  AND batch1.is_deleted = 0
      --                           ORDER  BY
      --                            concat(',', batch1.batch_id)
      --                           FOR Xml Path ('')), 1, 1, '') AS batches,
      --                    ig.invoice_group_id AS idInvoice_group,
      --                    ig.pay_date AS pay_date,
      --                    inv.invoice_id AS idInvoice,
      --                    inv.invoice_num AS invoice_num,
      --                    CONVERT(DATE, NULL) AS min_work_date,
      --                    CONVERT(DATE, NULL) AS max_work_date,
      --                    concat(isnull(usr.first_name, ''), ' ', isnull(usr.last_name, '')) AS UserName,
      --                    inv.invoice_num AS aggregate_by,
      --                    eor.corp_name AS eor_name,
      --                    isnull(eor.logo_path, '') AS logo_path
      --         FROM       Capspay.Pr_Invoice_Group ig
      --         INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
      --                                              AND inv.is_deleted = 0
      --         INNER JOIN Capspay.Pa_Batch pb ON inv.invoice_id = pb.invoice_id
      --                                           AND pb.is_deleted = 0
      --         INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
      --                                               AND proj.is_deleted = 0
      --         INNER JOIN Capspay.Cl_Client cl ON proj.client_id = cl.client_id
      --                                            AND cl.is_deleted = 0
      --         LEFT JOIN  Capspay.Cl_Client_Billing_Contact clAddr ON cl.client_id = clAddr.client_id
      --                                                                AND clAddr.addr_type = 'P'
      --                                                                AND clAddr.is_deleted = 0
      --         INNER JOIN Capspay.Ax_Office office ON COALESCE(ig.invoice_office_id, pb.invoice_office_id) = office.office_id
      --                                                AND office.is_deleted = 0
      --         INNER JOIN Capspay.Tc_Timecard_Header tch ON pb.batch_id = tch.batch_id
      --                                                      AND tch.is_deleted = 0
      --         INNER JOIN CapsPay.vw_Tc_Other_Pay tcg ON tch.timecard_header_id = tcg.timecard_header_id
      --                                                AND tcg.is_deleted = 0
      --         INNER JOIN Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
      --                                               AND ps.is_deleted = 0
      --         INNER JOIN Capspay.Aa_Eor eor ON ig.eor_id = eor.eor_id
      --                                          AND eor.is_deleted = 0
      --         LEFT JOIN  Capspay.Sys_Security_User usr ON usr.security_user_id = @P_User_Id
      --         LEFT JOIN  Capspay.Hg_Contract_Type cont_type ON cont_type.contract_type_id = proj.contract_type_id
      --                                                          AND cont_type.is_deleted = 0
			   --WHERE      ig.eor_id = @P_Eor_Id
      --                    AND (@P_Invoice_Group_Id_From IS NULL
      --                          OR (ig.invoice_group_id >= @P_Invoice_Group_Id_From
      --                              AND ig.invoice_group_id <= @P_Invoice_Group_Id_To))
      --                    AND (@P_Invoice_Num_From IS NULL
      --                          OR (inv.invoice_num >= @P_Invoice_Num_From
      --                              AND inv.invoice_num <= @P_Invoice_Num_To))
      --                    AND (@P_Batch_Id_From IS NULL
      --                          OR (pb.batch_id >= @P_Batch_Id_From
      --                              AND pb.batch_id <= @P_Batch_Id_To)))
									) AS a


      SELECT invoice_id,
             MIN(work_start_date) AS min_work_date,
             MAX(work_end_date) AS max_work_date
      INTO   #tmp_invoice_work_dates
      FROM   (SELECT          pb.invoice_id,
                              CASE
                                WHEN isnull(tcha.is_negative_adjustment, 0) = 1 THEN
                                  NULL
                                ELSE
                                  tcg.work_start_date
                              END AS work_start_date,
                              CASE
                                WHEN isnull(tcha.is_negative_adjustment, 0) = 1 THEN
                                  NULL
                                ELSE
                                  tcg.work_end_date
                              END AS work_end_date
              FROM            Capspay.Pa_Batch pb
              INNER JOIN      Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                                AND tch.is_deleted = 0
              INNER JOIN      #tmp_results tmp ON tmp.idInvoice = pb.invoice_id
              INNER JOIN      CapsPay.tc_timecard_gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                               AND tcg.is_deleted = 0
              LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                            AND tcha.is_deleted = 0
              UNION ALL
              SELECT          pb.invoice_id,
                              CASE
                                WHEN isnull(tcha.is_negative_adjustment, 0) = 1 THEN
                                  NULL
                                ELSE
                                  tcg.expense_date
                              END,
                              CASE
                                WHEN isnull(tcha.is_negative_adjustment, 0) = 1 THEN
                                  NULL
                                ELSE
                                  tcg.expense_date
                              END
              FROM            Capspay.Pa_Batch pb
              INNER JOIN      Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                                AND tch.is_deleted = 0
              INNER JOIN      #tmp_results tmp ON tmp.idInvoice = pb.invoice_id
              INNER JOIN      CapsPay.tc_expense tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                        AND tcg.is_deleted = 0
              LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                            AND tcha.is_deleted = 0
              UNION ALL
              SELECT          pb.invoice_id,
                              CASE
                                WHEN isnull(tcha.is_negative_adjustment, 0) = 1 THEN
                                  NULL
                                ELSE
                                  tcg.other_pay_date
                              END,
                              CASE
                                WHEN isnull(tcha.is_negative_adjustment, 0) = 1 THEN
                                  NULL
                                ELSE
                                  tcg.other_pay_date
                              END
              FROM            Capspay.Pa_Batch pb
              INNER JOIN      Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                                AND tch.is_deleted = 0
              INNER JOIN      #tmp_results tmp ON tmp.idInvoice = pb.invoice_id
              INNER JOIN      CapsPay.Tc_Other_Pay tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                          AND tcg.is_deleted = 0
              LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                            AND tcha.is_deleted = 0) AS a
      GROUP  BY
        a.invoice_id

      UPDATE #tmp_results
      SET    min_work_date = w.min_work_date,
             max_work_date = w.max_work_date
      FROM   #tmp_results t
             INNER JOIN #tmp_invoice_work_dates w ON t.idInvoice = w.invoice_id

      SELECT Process_Center_Name,
			Addr_Line_1,
			Addr_Line_2,
			Addr_city,
			Addr_State,
			Addr_Zip,
			Addr_Country,
			Phone,
			idClient,
			am_customer_num,
			Client_Name,
			client_type,
			Proj_Name,
			job_number,
			batches,
			idInvoice_group,
			pay_date,
			idInvoice,
			invoice_num,
			min_work_date,
			max_work_date,
			UserName,
			aggregate_by,
			eor_name,
			logo_path,
			@V_Print_Params AS params
      FROM   #tmp_results
      ORDER  BY
        client_name,
        invoice_num
  END

