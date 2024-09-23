SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE PROCEDURE CapsPay.get_Invoice_Group_Totals_By_Report 
(
    @P_Invoice_Group_Id BIGINT,
    @P_User_Id INT
)
WITH RECOMPILE
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    DECLARE @eor_id TINYINT =
            (
                SELECT DISTINCT
                       Eor_Id
                FROM CapsPay.Pr_Invoice_Group
                WHERE Invoice_Group_Id = @P_Invoice_Group_Id
                      AND Is_Deleted = 0
            );

    IF ISNULL(@P_User_Id, 0) = 0
        SET @P_User_Id =
    (
        SELECT DISTINCT TOP 1
               Updated_By
        FROM CapsPay.Pr_Invoice_Group
        WHERE Invoice_Group_Id = @P_Invoice_Group_Id
              AND Is_Deleted = 0
    )   ;

    DROP TABLE IF EXISTS #getInvoiceGroupTotalsByReport;

    SELECT 1 AS gatherTotals
    INTO #getInvoiceGroupTotalsByReport;

    DROP TABLE IF EXISTS #invoiceIds;
    CREATE TABLE #invoiceIds
    (
        id INT IDENTITY(1, 1),
        Invoice_Id BIGINT
    );
    INSERT INTO #invoiceIds
    (
        Invoice_Id
    )
    SELECT DISTINCT
           inv.Invoice_Id
    FROM CapsPay.Pr_Invoice inv
    WHERE inv.Invoice_Group_Id = @P_Invoice_Group_Id;


    DROP TABLE IF EXISTS #invoice_group_totals;
    CREATE TABLE #invoice_group_totals
    (
        Invoice_Group_Id BIGINT,
        Report_Id INT,
        SP_Name VARCHAR(200),
        Invoice_Total DECIMAL(18, 2),
        Sub_Report_Id INT NULL
    );

    DROP TABLE IF EXISTS #Invoice_Total_Reports_List;
    CREATE TABLE #Invoice_Total_Reports_List
    (
        Report_Id INT NOT NULL
    );

    INSERT INTO #Invoice_Total_Reports_List
    (
        Report_Id
    )
    VALUES
    (716 -- Report_Id - int
        ),
    (391 -- Report_Id - int
    ),
    (670 -- Report_Id - int
    ),
    (835 -- Report_Id - int
    ),
    (984 -- Report_Id - int
    ),
    (985 -- Report_Id - int
    ),
    (996 -- Report_Id - int
    ),
    (1055 -- Report_Id - int
    ),
    (1069 -- Report_Id - int
    ),
    (1094 -- Report_Id - int
    ),
    (1052 -- Report_Id - int
    ),
    (990 -- Report_Id - int
    ),
    (1033 -- Report_Id - int
    ),
    (1092 -- Report_Id - int
    ),
    (1026 -- Report_Id - int
    ),
    (878 -- Report_Id - int
    ),
    (763 -- Report_Id - int
    ),
    (764 -- Report_Id - int
    ),
    (974 -- Report_Id - int
    ),
    (995 -- Report_Id - int
    ),
    (1011 -- Report_Id - int
    ),
    (762 -- Report_Id - int
    ),
    (992 -- Report_Id - int
    );

    DROP TABLE IF EXISTS #Available_Reports;
    CREATE TABLE #Available_Reports
    (
        Report_Id INT NOT NULL
    );


    INSERT INTO #Available_Reports
    (
        Report_Id
    )
    SELECT DISTINCT
           rgd.Report_Id
    FROM CapsPay.Pr_Invoice_Group ig
	 JOIN CapsPay.Pr_Invoice inv
        ON inv.Invoice_Group_Id = ig.Invoice_Group_Id 
		 AND inv.Is_Deleted = 0 
		  JOIN CapsPay.Pa_Batch pb
        ON pb.Invoice_Id = inv.Invoice_Id
           AND pb.Is_Deleted = 0
        JOIN CapsPay.Cl_Project proj
            ON proj.Project_Id = ig.Project_Id
               AND proj.Is_Deleted = 0
        JOIN CapsPay.Cl_Client cl
            ON cl.Client_Id = proj.Client_Id
               AND cl.Is_Deleted = 0
        JOIN CapsPay.Rp_Report_Group rg
            ON rg.Report_Group_Id = COALESCE(pb.Report_Group_Id,proj.Report_Group_Id, cl.Report_Group_Id)
               AND rg.Is_Deleted = 0
        JOIN CapsPay.Rp_Report_Group_Detail rgd
            ON rgd.Report_Group_Id = rg.Report_Group_Id
               AND rgd.Is_Deleted = 0
    WHERE ig.Is_Deleted = 0
          AND ig.Invoice_Group_Id = @P_Invoice_Group_Id;

    IF EXISTS (SELECT 1 FROM #Available_Reports WHERE Report_Id = 391)
    BEGIN
        INSERT INTO #invoice_group_totals
        (
            Invoice_Group_Id,
            Report_Id,
            SP_Name,
            Invoice_Total,
            Sub_Report_Id
        )
        EXEC CapsPay.rp_batch_entry_audit @P_Client_Id = NULL,                            -- varchar(max)
                                          @P_Project_Id = NULL,                           -- varchar(max)
                                          @P_Client_Prod_Job_Num_Id = NULL,               -- varchar(max)
                                          @P_Invoice_Group_Id_From = @P_Invoice_Group_Id, -- bigint
                                          @P_Invoice_Group_Id_To = @P_Invoice_Group_Id,   -- bigint
                                          @P_Invoice_Num_From = NULL,                     -- bigint
                                          @P_Invoice_Num_To = NULL,                       -- bigint
                                          @P_Batch_Id_From = NULL,                        -- bigint
                                          @P_Batch_Id_To = NULL,                          -- bigint
                                          @P_Ssn_From = NULL,                             -- varchar(10)
                                          @P_Ssn_To = NULL,                               -- varchar(10)
                                          @P_Invoice_Date_From = NULL,                    -- date
                                          @P_Invoice_Date_To = NULL,                      -- date
                                          @P_Aggregate_By = 'Invoice',                    -- varchar(50)
                                          @P_Eor_Id = @eor_id,                            -- tinyint
                                          @P_User_Id = @P_User_Id,                        -- int
                                          @P_Report_Id = 1,                               -- tinyint
                                          @P_Is_Gtn_Process = 1,                          -- bit
                                          @P_Is_Gtn = 1,                                  -- bit
                                          @P_ReportId = 391;                              -- int
        INSERT INTO #invoice_group_totals
        (
            Invoice_Group_Id,
            Report_Id,
            SP_Name,
            Invoice_Total,
            Sub_Report_Id
        )
        EXECUTE CapsPay.rp_transaction_audit_fees @P_Client_Id = NULL,                            -- varchar(max)
                                                  @P_Project_Id = NULL,                           -- varchar(max)
                                                  @P_Client_Prod_Job_Num_Id = NULL,               -- varchar(max)
                                                  @P_Invoice_Group_Id_From = @P_Invoice_Group_Id, -- bigint
                                                  @P_Invoice_Group_Id_To = @P_Invoice_Group_Id,   -- bigint
                                                  @P_Invoice_Num_From = NULL,                     -- bigint
                                                  @P_Invoice_Num_To = NULL,                       -- bigint
                                                  @P_Batch_Id_From = NULL,                        -- bigint
                                                  @P_Batch_Id_To = NULL,                          -- bigint
                                                  @P_Ssn_From = NULL,                             -- varchar(10)
                                                  @P_Ssn_To = NULL,                               -- varchar(10)
                                                  @P_Invoice_Date_From = NULL,                    -- date
                                                  @P_Invoice_Date_To = NULL,                      -- date
                                                  @P_Aggregate_By = 'Invoice',                    -- varchar(50)
                                                  @P_Eor_Id = @eor_id,                            -- tinyint
                                                  @P_User_Id = @P_User_Id,                        -- int
                                                  @P_Is_Gtn_Process = NULL,                       -- bit
                                                  @P_Is_Gtn = 1,                                  -- bit
                                                  @P_ReportId = 391;                              -- int
    END;

    IF EXISTS (SELECT 1 FROM #Available_Reports WHERE Report_Id = 996)
    BEGIN
        INSERT INTO #invoice_group_totals
        (
            Invoice_Group_Id,
            Report_Id,
            SP_Name,
            Invoice_Total,
            Sub_Report_Id
        )
        EXEC CapsPay.rp_batch_entry_audit @P_Client_Id = NULL,                            -- varchar(max)
                                          @P_Project_Id = NULL,                           -- varchar(max)
                                          @P_Client_Prod_Job_Num_Id = NULL,               -- varchar(max)
                                          @P_Invoice_Group_Id_From = @P_Invoice_Group_Id, -- bigint
                                          @P_Invoice_Group_Id_To = @P_Invoice_Group_Id,   -- bigint
                                          @P_Invoice_Num_From = NULL,                     -- bigint
                                          @P_Invoice_Num_To = NULL,                       -- bigint
                                          @P_Batch_Id_From = NULL,                        -- bigint
                                          @P_Batch_Id_To = NULL,                          -- bigint
                                          @P_Ssn_From = NULL,                             -- varchar(10)
                                          @P_Ssn_To = NULL,                               -- varchar(10)
                                          @P_Invoice_Date_From = NULL,                    -- date
                                          @P_Invoice_Date_To = NULL,                      -- date
                                          @P_Aggregate_By = 'Invoice',                    -- varchar(50)
                                          @P_Eor_Id = @eor_id,                            -- tinyint
                                          @P_User_Id = @P_User_Id,                        -- int
                                          @P_Report_Id = 3,                               -- tinyint
                                          @P_Is_Gtn_Process = 1,                          -- bit
                                          @P_Is_Gtn = 1,                                  -- bit
                                          @P_ReportId = 996;                              -- int

        INSERT INTO #invoice_group_totals
        (
            Invoice_Group_Id,
            Report_Id,
            SP_Name,
            Invoice_Total,
            Sub_Report_Id
        )
        EXECUTE CapsPay.rp_transaction_audit_fees @P_Client_Id = NULL,                            -- varchar(max)
                                                  @P_Project_Id = NULL,                           -- varchar(max)
                                                  @P_Client_Prod_Job_Num_Id = NULL,               -- varchar(max)
                                                  @P_Invoice_Group_Id_From = @P_Invoice_Group_Id, -- bigint
                                                  @P_Invoice_Group_Id_To = @P_Invoice_Group_Id,   -- bigint
                                                  @P_Invoice_Num_From = NULL,                     -- bigint
                                                  @P_Invoice_Num_To = NULL,                       -- bigint
                                                  @P_Batch_Id_From = NULL,                        -- bigint
                                                  @P_Batch_Id_To = NULL,                          -- bigint
                                                  @P_Ssn_From = NULL,                             -- varchar(10)
                                                  @P_Ssn_To = NULL,                               -- varchar(10)
                                                  @P_Invoice_Date_From = NULL,                    -- date
                                                  @P_Invoice_Date_To = NULL,                      -- date
                                                  @P_Aggregate_By = 'Invoice',                    -- varchar(50)
                                                  @P_Eor_Id = @eor_id,                            -- tinyint
                                                  @P_User_Id = @P_User_Id,                        -- int
                                                  @P_Is_Gtn_Process = NULL,                       -- bit
                                                  @P_Is_Gtn = 1,                                  -- bit
                                                  @P_ReportId = 996;                              -- int

    END;

    IF EXISTS (SELECT 1 FROM #Available_Reports WHERE Report_Id = 995)
    BEGIN
        INSERT INTO #invoice_group_totals
        (
            Invoice_Group_Id,
            Report_Id,
            SP_Name,
            Invoice_Total,
            Sub_Report_Id
        )
        EXECUTE CapsPay.rp_invoice_bmp @P_Office = NULL,                               -- tinyint
                                       @P_Client_Id = NULL,                            -- varchar(max)
                                       @P_Project_Id = NULL,                           -- varchar(max)
                                       @P_Invoice_Group_Id_From = @P_Invoice_Group_Id, -- bigint
                                       @P_Invoice_Group_Id_To = @P_Invoice_Group_Id,   -- bigint
                                       @P_Invoice_Id_From = NULL,                      -- bigint
                                       @P_Invoice_Id_To = NULL,                        -- bigint
                                       @P_Batch_Id_From = NULL,                        -- bigint
                                       @P_Batch_Id_To = NULL,                          -- bigint
                                       @P_Invoice_Date_From = NULL,                    -- date
                                       @P_Invoice_Date_To = NULL,                      -- date
                                       @P_Work_Date_From = NULL,                       -- date
                                       @P_Work_Date_To = NULL,                         -- date
                                       @P_Invoice_State = 0,                           -- smallint
                                       @P_Radio_Button = 0,                            -- smallint
                                       @P_Order_By = NULL,                             -- varchar(50)
                                       @P_Eor_Id = @eor_id,                            -- tinyint
                                       @P_User_Id = @P_User_Id,                        -- int
                                       @P_Is_Gtn = 1;                                  -- bit

        DECLARE @number_of_invoice INT =
                (
                    SELECT COUNT(*)FROM #invoiceIds
                );
        DECLARE @i INT = 1;
        DECLARE @invoice_Id BIGINT;
        WHILE (@i <= @number_of_invoice)
        BEGIN
            SELECT @invoice_Id = Invoice_Id
            FROM #invoiceIds
            WHERE id = @i;
            INSERT INTO #invoice_group_totals
            (
                Invoice_Group_Id,
                Report_Id,
                SP_Name,
                Invoice_Total,
                Sub_Report_Id
            )
            EXECUTE CapsPay.rp_invoice_details @P_Invoice_Id = @invoice_Id, -- bigint
                                               @P_Is_Feedetail = 0,         -- smallint
                                               @P_Is_Bmp = 1,               -- smallint
                                               @P_Is_Gtn = 1,               -- bit
                                               @P_ReportId = 995;           -- int
            SET @i = @i + 1;
        END;

    END;

    IF EXISTS (SELECT 1 FROM #Available_Reports WHERE Report_Id = 716)
    BEGIN
        INSERT INTO #invoice_group_totals
        (
            Invoice_Group_Id,
            Report_Id,
            SP_Name,
            Invoice_Total,
            Sub_Report_Id
        )
        EXECUTE CapsPay.rp_invoice @P_Office = NULL,                            -- tinyint
                                   @P_Client_Id = NULL,                         -- varchar(max)
                                   @P_Project_Id = NULL,                        -- varchar(max)
                                   @P_Invoice_Group_From = @P_Invoice_Group_Id, -- bigint
                                   @P_Invoice_Group_To = @P_Invoice_Group_Id,   -- bigint
                                   @P_Invoice_Num_From = NULL,                  -- bigint
                                   @P_Invoice_Num_To = NULL,                    -- bigint
                                   @P_Batch_Id_From = NULL,                     -- bigint
                                   @P_Batch_Id_To = NULL,                       -- bigint
                                   @P_Invoice_Date_From = NULL,                 -- date
                                   @P_Invoice_Date_To = NULL,                   -- date
                                   @P_Work_Date_From = NULL,                    -- date
                                   @P_Work_Date_To = NULL,                      -- date
                                   @P_Invoice_State = 2,                        -- tinyint
                                   @P_Show_Batch_Comments= NULL,                -- smallint
                                   @P_Order_By = NULL,                          -- varchar(50)
                                   @P_Eor = @eor_id,                            -- tinyint
                                   @P_User_Id = @P_User_Id,                     -- int
                                   @P_Is_Gtn = 1;                               -- bit


        DECLARE @number_of_invoice_716 INT =
                (
                    SELECT COUNT(*)FROM #invoiceIds
                );
        DECLARE @j INT = 1;
        DECLARE @invoice_Id_716 BIGINT;
        WHILE (@j <= @number_of_invoice_716)
        BEGIN
            SELECT @invoice_Id_716 = Invoice_Id
            FROM #invoiceIds
            WHERE id = @j;
            INSERT INTO #invoice_group_totals
            (
                Invoice_Group_Id,
                Report_Id,
                SP_Name,
                Invoice_Total,
                Sub_Report_Id
            )
            EXECUTE CapsPay.rp_invoice_details @P_Invoice_Id = @invoice_Id_716, -- bigint
                                               @P_Is_Feedetail = 0,             -- smallint
                                               @P_Is_Bmp = 0,                   -- smallint
                                               @P_Is_Gtn = 1,                   -- bit
                                               @P_ReportId = 716;               -- int
            SET @j = @j + 1;
        END;


    END;

    IF EXISTS (SELECT 1 FROM #Available_Reports WHERE Report_Id = 1011)
    BEGIN
        INSERT INTO #invoice_group_totals
        (
            Invoice_Group_Id,
            Report_Id,
            SP_Name,
            Invoice_Total,
            Sub_Report_Id
        )
        EXECUTE CapsPay.rp_invoice_details_by_show_ids @P_Office = NULL,                               -- tinyint
                                                       @P_Client_Id = NULL,                            -- bigint
                                                       @P_Project_Id = NULL,                           -- bigint
                                                       @P_Invoice_Group_Id_From = @P_Invoice_Group_Id, -- bigint
                                                       @P_Invoice_Group_Id_To = @P_Invoice_Group_Id,   -- bigint
                                                       @P_Invoice_Num_From = NULL,                     -- bigint
                                                       @P_Invoice_Num_To = NULL,                       -- bigint
                                                       @P_Batch_Id_From = NULL,                        -- bigint
                                                       @P_Batch_Id_To = NULL,                          -- bigint
                                                       @P_Invoice_Date_From = NULL,                    -- date
                                                       @P_Invoice_Date_To = NULL,                      -- date
                                                       @P_Work_Date_From = NULL,                       -- date
                                                       @P_Work_Date_To = NULL,                         -- date
                                                       @P_Invoice_State = NULL,                        -- tinyint
                                                       @P_Order_By = NULL,                             -- varchar(50)
                                                       @P_Eor_Id = @eor_id,                            -- tinyint
                                                       @P_User_Id = @P_User_Id,                        -- int
                                                       @P_Is_Gtn = 1;                                  -- bit
    END;

    IF EXISTS (SELECT 1 FROM #Available_Reports WHERE Report_Id = 992)
    BEGIN
        INSERT INTO #invoice_group_totals
        (
            Invoice_Group_Id,
            Report_Id,
            SP_Name,
            Invoice_Total,
            Sub_Report_Id
        )
        EXECUTE CapsPay.rp_invoice_fee_summary_bmp @P_Office = NULL,                               -- tinyint
                                                   @P_Client_Id = NULL,                            -- varchar(max)
                                                   @P_Project_Id = NULL,                           -- varchar(max)
                                                   @P_Invoice_Group_Id_From = @P_Invoice_Group_Id, -- bigint
                                                   @P_Invoice_Group_Id_To = @P_Invoice_Group_Id,   -- bigint
                                                   @P_Invoice_Id_From = NULL,                      -- bigint
                                                   @P_Invoice_Id_To = NULL,                        -- bigint
                                                   @P_Batch_Id_From = NULL,                        -- bigint
                                                   @P_Batch_Id_To = NULL,                          -- bigint
                                                   @P_Invoice_Date_From = NULL,                    -- date
                                                   @P_Invoice_Date_To = NULL,                      -- date
                                                   @P_Work_Date_From = NULL,                       -- date
                                                   @P_Work_Date_To = NULL,                         -- date
                                                   @P_Aggregate_By = 'Invoice',                    -- varchar(50)
                                                   @P_Order_By = NULL,                             -- varchar(50)
                                                   @P_Eor_Id = @eor_id,                            -- tinyint
                                                   @P_User_Id = @P_User_Id,                        -- int
                                                   @P_Is_Gtn = 1;                                  -- bit
        DECLARE @number_of_invoice_992 INT =
                (
                    SELECT COUNT(*)FROM #invoiceIds
                );
        DECLARE @k INT = 1;
        DECLARE @invoice_Id_992 BIGINT;
        WHILE (@k <= @number_of_invoice_992)
        BEGIN
            SELECT @invoice_Id_992 = Invoice_Id
            FROM #invoiceIds
            WHERE id = @k;
            INSERT INTO #invoice_group_totals
            (
                Invoice_Group_Id,
                Report_Id,
                SP_Name,
                Invoice_Total,
                Sub_Report_Id
            )
            EXECUTE CapsPay.rp_invoice_details @P_Invoice_Id = @invoice_Id_992, -- bigint
                                               @P_Is_Feedetail = 1,             -- smallint
                                               @P_Is_Bmp = 1,                   -- smallint
                                               @P_Is_Gtn = 1,                   -- bit
                                               @P_ReportId = 992;               -- int
            SET @k = @k + 1;
        END;

    END;

    IF EXISTS (SELECT 1 FROM #Available_Reports WHERE Report_Id = 762)
    BEGIN
        INSERT INTO #invoice_group_totals
        (
            Invoice_Group_Id,
            Report_Id,
            SP_Name,
            Invoice_Total,
            Sub_Report_Id
        )
        EXECUTE CapsPay.rp_invoice_fee_summary @P_Office = 0,                               -- tinyint
                                               @P_Client_Id = NULL,                         -- varchar(max)
                                               @P_Project_Id = NULL,                        -- varchar(max)
                                               @P_Invoice_Group_From = @P_Invoice_Group_Id, -- bigint
                                               @P_Invoice_Group_To = @P_Invoice_Group_Id,   -- bigint
                                               @P_Invoice_Num_From = NULL,                  -- bigint
                                               @P_Invoice_Num_To = NULL,                    -- bigint
                                               @P_Batch_From = NULL,                        -- bigint
                                               @P_Batch_To = NULL,                          -- bigint
                                               @P_Invoice_Date_From = NULL,                 -- date
                                               @P_Invoice_Date_To = NULL,                   -- date
                                               @P_Work_Date_From = NULL,                    -- date
                                               @P_Work_Date_To = NULL,                      -- date
                                               @P_Aggregate_By = 'Invoice',                 -- varchar(50)
                                               @P_Order_By = NULL,                          -- varchar(50)
                                               @P_Eor = @eor_id,                            -- tinyint
                                               @P_User_Id = @P_User_Id,                     -- int
                                               @P_Is_Gtn = 1;                               -- bit

        DECLARE @number_of_invoice_762 INT =
                (
                    SELECT COUNT(*)FROM #invoiceIds
                );
        DECLARE @l INT = 1;
        DECLARE @invoice_Id_762 BIGINT;
        WHILE (@l <= @number_of_invoice_762)
        BEGIN
            SELECT @invoice_Id_762 = Invoice_Id
            FROM #invoiceIds
            WHERE id = @l;
            INSERT INTO #invoice_group_totals
            (
                Invoice_Group_Id,
                Report_Id,
                SP_Name,
                Invoice_Total,
                Sub_Report_Id
            )
            EXECUTE CapsPay.rp_invoice_details @P_Invoice_Id = @invoice_Id_762, -- bigint
                                               @P_Is_Feedetail = 1,             -- smallint
                                               @P_Is_Bmp = 0,                   -- smallint
                                               @P_Is_Gtn = 1,                   -- bit
                                               @P_ReportId = 762;               -- int
            SET @l = @l + 1;
        END;
    END;

    IF EXISTS (SELECT 1 FROM #Available_Reports WHERE Report_Id = 763)
    BEGIN
        INSERT INTO #invoice_group_totals
        (
            Invoice_Group_Id,
            Report_Id,
            SP_Name,
            Invoice_Total,
            Sub_Report_Id
        )
        EXECUTE CapsPay.rp_fringe_recap @P_Office_Id = NULL,                            -- varchar(50)
                                        @P_Client_Id = NULL,                            -- varchar(max)
                                        @P_Project_Id = NULL,                           -- varchar(max)
                                        @P_Client_Prod_Job_Num_Id = NULL,               -- varchar(max)
                                        @P_Invoice_Group_Id_From = @P_Invoice_Group_Id, -- varchar(50)
                                        @P_Invoice_Group_Id_To = @P_Invoice_Group_Id,   -- varchar(50)
                                        @P_Invoice_Num_From = NULL,                     -- varchar(50)
                                        @P_Invoice_Num_To = NULL,                       -- varchar(50)
                                        @P_Batch_From = NULL,                           -- varchar(20)
                                        @P_Batch_To = NULL,                             -- varchar(20)
                                        @P_Invoice_Date_From = NULL,                    -- varchar(30)
                                        @P_Invoice_Date_To = NULL,                      -- varchar(30)
                                        @P_Work_Date_From = NULL,                       -- varchar(30)
                                        @P_Work_Date_To = NULL,                         -- varchar(30)
                                        @P_Ssn_From = NULL,                             -- varchar(50)
                                        @P_Ssn_To = NULL,                               -- varchar(50)
                                        @P_Work_State = NULL,                           -- varchar(50)
                                        @P_Res_State = NULL,                            -- varchar(50)
                                        @P_Aggregate_By = 'Invoice',                    -- varchar(50)
                                        @P_Eor = @eor_id,                               -- bigint
                                        @P_User_Id = @P_User_Id,                        -- bigint
                                        @P_Report_id = 0,                               -- int
                                        @P_Is_Gtn = 1;                                  -- bit
    END;

    IF EXISTS (SELECT 1 FROM #Available_Reports WHERE Report_Id = 764)
    BEGIN
        INSERT INTO #invoice_group_totals
        (
            Invoice_Group_Id,
            Report_Id,
            SP_Name,
            Invoice_Total,
            Sub_Report_Id
        )
        EXECUTE CapsPay.rp_fringe_recap_aeg @P_Office = NULL,                            -- varchar(50)
                                            @P_Client_Ids = NULL,                        -- varchar(max)
                                            @P_Project_Ids = NULL,                       -- varchar(max)
                                            @P_Cpjob_Ids = NULL,                         -- varchar(max)
                                            @P_Invoice_Group_From = @P_Invoice_Group_Id, -- varchar(50)
                                            @P_Invoice_Group_To = @P_Invoice_Group_Id,   -- varchar(50)
                                            @P_Invoice_From = NULL,                      -- varchar(50)
                                            @P_Invoice_To = NULL,                        -- varchar(50)
                                            @P_Batch_From = NULL,                        -- varchar(20)
                                            @P_Batch_To = NULL,                          -- varchar(20)
                                            @P_Invoice_Date_From = NULL,                 -- varchar(50)
                                            @P_Invoice_Date_To = NULL,                   -- varchar(50)
                                            @P_Work_Date_From = NULL,                    -- varchar(50)
                                            @P_Work_Date_To = NULL,                      -- varchar(50)
                                            @P_Ssn_From = NULL,                          -- varchar(50)
                                            @P_Ssn_To = NULL,                            -- varchar(50)
                                            @P_Aggregate_By = 'Invoice',                 -- varchar(50)
                                            @P_Print_Params = NULL,                      -- smallint
                                            @P_Eor = @eor_id,                            -- bigint
                                            @P_User_Id = @P_User_Id,                     -- bigint
                                            @P_Is_Gtn = 1;                               -- bit
    END;

    IF EXISTS (SELECT 1 FROM #Available_Reports WHERE Report_Id = 974)
    BEGIN
        INSERT INTO #invoice_group_totals
        (
            Invoice_Group_Id,
            Report_Id,
            SP_Name,
            Invoice_Total,
            Sub_Report_Id
        )
        EXECUTE CapsPay.rp_fringe_recap @P_Office_Id = NULL,                            -- varchar(50)
                                        @P_Client_Id = NULL,                            -- varchar(max)
                                        @P_Project_Id = NULL,                           -- varchar(max)
                                        @P_Client_Prod_Job_Num_Id = NULL,               -- varchar(max)
                                        @P_Invoice_Group_Id_From = @P_Invoice_Group_Id, -- varchar(50)
                                        @P_Invoice_Group_Id_To = @P_Invoice_Group_Id,   -- varchar(50)
                                        @P_Invoice_Num_From = NULL,                     -- varchar(50)
                                        @P_Invoice_Num_To = NULL,                       -- varchar(50)
                                        @P_Batch_From = NULL,                           -- varchar(20)
                                        @P_Batch_To = NULL,                             -- varchar(20)
                                        @P_Invoice_Date_From = NULL,                    -- varchar(30)
                                        @P_Invoice_Date_To = NULL,                      -- varchar(30)
                                        @P_Work_Date_From = NULL,                       -- varchar(30)
                                        @P_Work_Date_To = NULL,                         -- varchar(30)
                                        @P_Ssn_From = NULL,                             -- varchar(50)
                                        @P_Ssn_To = NULL,                               -- varchar(50)
                                        @P_Work_State = NULL,                           -- varchar(50)
                                        @P_Res_State = NULL,                            -- varchar(50)
                                        @P_Aggregate_By = 'Invoice',                    -- varchar(50)
                                        @P_Eor = @eor_id,                               -- bigint
                                        @P_User_Id = @P_User_Id,                        -- bigint
                                        @P_Report_id = 1,                               -- int
                                        @P_Is_Gtn = 1;                                  -- bit
    END;

    IF EXISTS (SELECT 1 FROM #Available_Reports WHERE Report_Id = 835)
    BEGIN
        INSERT INTO #invoice_group_totals
        (
            Invoice_Group_Id,
            Report_Id,
            SP_Name,
            Invoice_Total,
            Sub_Report_Id
        )
        EXECUTE CapsPay.rp_cost_code_new @P_Office_Id = NULL,                            -- int
                                         @P_Client_Id = NULL,                            -- varchar(max)
                                         @P_Project_Id = NULL,                           -- varchar(max)
                                         @P_Invoice_Group_Id_From = @P_Invoice_Group_Id, -- int
                                         @P_Invoice_Group_Id_To = @P_Invoice_Group_Id,   -- int
                                         @P_Invoice_Number_From = NULL,                  -- bigint
                                         @P_Invoice_Number_To = NULL,                    -- bigint
                                         @P_Client_Prod_Job_Num_Id = NULL,               -- varchar(max)
                                         @P_Batch_Id_From = NULL,                        -- int
                                         @P_Batch_Id_To = NULL,                          -- int
                                         @P_Work_State_From = NULL,                      -- varchar(20)
                                         @P_Resident_State = NULL,                       -- varchar(20)
                                         @P_Invoice_Date_From = NULL,                    -- date
                                         @P_Invoice_Date_To = NULL,                      -- date
                                         @P_Work_Date_From = NULL,                       -- date
                                         @P_Work_Date_To = NULL,                         -- date
                                         @P_Aggregate_By = 'Invoice',                    -- varchar(50)
                                         @P_Print_Params = NULL,                         -- varchar(1)
                                         @P_Eor_Id = @eor_id,                            -- tinyint
                                         @P_User_Id = @P_User_Id,                        -- int
                                         @P_Report_Id = NULL,                            -- tinyint
                                         @P_Is_Gtn_Process = 1,                          -- bit
                                         @P_Is_Gtn = 1;                                  -- bit
    END;

    IF EXISTS (SELECT 1 FROM #Available_Reports WHERE Report_Id = 1094)
    BEGIN
        INSERT INTO #invoice_group_totals
        (
            Invoice_Group_Id,
            Report_Id,
            SP_Name,
            Invoice_Total,
            Sub_Report_Id
        )
        EXECUTE CapsPay.rp_cost_code_occ_new @P_Office_Id = NULL,                            -- int
                                             @P_Client_Id = NULL,                            -- varchar(max)
                                             @P_Project_Id = NULL,                           -- varchar(max)
                                             @P_Invoice_Group_Id_From = @P_Invoice_Group_Id, -- int
                                             @P_Invoice_Group_Id_To = @P_Invoice_Group_Id,   -- int
                                             @P_Invoice_Number_From = NULL,                  -- bigint
                                             @P_Invoice_Number_To = NULL,                    -- bigint
                                             @P_Client_Prod_Job_Num_Id = NULL,               -- varchar(max)
                                             @P_Batch_Id_From = NULL,                        -- int
                                             @P_Batch_Id_To = NULL,                          -- int
                                             @P_Work_State_From = NULL,                      -- varchar(20)
                                             @P_Resident_State = NULL,                       -- varchar(20)
                                             @P_Invoice_Date_From = NULL,                    -- date
                                             @P_Invoice_Date_To = NULL,                      -- date
                                             @P_Work_Date_From = NULL,                       -- date
                                             @P_Work_Date_To = NULL,                         -- date
                                             @P_Aggregate_By = 'Invoice',                    -- varchar(50)
                                             @P_Print_Params = NULL,                         -- varchar(1)
                                             @P_Eor_Id = @eor_id,                            -- tinyint
                                             @P_User_Id = @P_User_Id,                        -- int
                                             @P_Report_Id = NULL,                            -- tinyint
                                             @P_Is_Gtn_Process = 1,                          -- bit
                                             @P_Is_Gtn = 1;                                  -- bit
    END;
	/*
    IF EXISTS (SELECT 1 FROM #Available_Reports WHERE Report_Id = 1052)
    BEGIN
        INSERT INTO #invoice_group_totals
        (
            Invoice_Group_Id,
            Report_Id,
            SP_Name,
            Invoice_Total,
            Sub_Report_Id
        )
        EXECUTE CapsPay.rp_cost_code @P_Office_Id = NULL,                            -- int
                                     @P_Client_Id = NULL,                            -- varchar(max)
                                     @P_Project_Id = NULL,                           -- varchar(max)
                                     @P_Invoice_Group_Id_From = @P_Invoice_Group_Id, -- int
                                     @P_Invoice_Group_Id_To = @P_Invoice_Group_Id,   -- int
                                     @P_Invoice_Number_From = NULL,                  -- bigint
                                     @P_Invoice_Number_To = NULL,                    -- bigint
                                     @P_Client_Prod_Job_Num_Id = NULL,               -- varchar(max)
                                     @P_Batch_Id_From = NULL,                        -- int
                                     @P_Batch_Id_To = NULL,                          -- int
                                     @P_Work_State_From = NULL,                      -- varchar(20)
                                     @P_Resident_State = NULL,                       -- varchar(20)
                                     @P_Invoice_Date_From = NULL,                    -- date
                                     @P_Invoice_Date_To = NULL,                      -- date
                                     @P_Work_Date_From = NULL,                       -- date
                                     @P_Work_Date_To = NULL,                         -- date
                                     @P_Aggregate_By = 'Invoice',                    -- varchar(50)
                                     @P_Print_Params = NULL,                         -- varchar(1)
                                     @P_Eor_Id = @eor_id,                            -- tinyint
                                     @P_User_Id = @P_User_Id,                        -- int
                                     @P_Report_Id = 0,                               -- tinyint
                                     @P_Is_Gtn_Process = 1,                          -- bit
                                     @P_Is_GTN = 1;                                  -- bit
    END;
*/
    IF EXISTS (SELECT 1 FROM #Available_Reports WHERE Report_Id = 990)
    BEGIN
        INSERT INTO #invoice_group_totals
        (
            Invoice_Group_Id,
            Report_Id,
            SP_Name,
            Invoice_Total,
            Sub_Report_Id
        )
        EXECUTE CapsPay.rp_cost_code_bmp @P_Office_Id = NULL,                            -- tinyint
                                         @P_Client_Id = NULL,                            -- varchar(max)
                                         @P_Project_Id = NULL,                           -- varchar(max)
                                         @P_Invoice_Group_Id_From = @P_Invoice_Group_Id, -- bigint
                                         @P_Invoice_Group_Id_To = @P_Invoice_Group_Id,   -- bigint
                                         @P_Invoice_Id_From = NULL,                      -- bigint
                                         @P_Invoice_Id_To = NULL,                        -- bigint
                                         @P_Client_Prod_Job_Num_Id = NULL,               -- varchar(max)
                                         @P_Batch_Id_From = NULL,                        -- bigint
                                         @P_Batch_Id_To = NULL,                          -- bigint
                                         @P_Work_State = NULL,                           -- varchar(20)
                                         @P_Resident_State = NULL,                       -- varchar(20)
                                         @P_Invoice_Date_From = NULL,                    -- date
                                         @P_Invoice_Date_To = NULL,                      -- date
                                         @P_Work_Date_From = NULL,                       -- date
                                         @P_Work_Date_To = NULL,                         -- date
                                         @P_Aggregate_By = 'Invoice',                    -- varchar(50)
                                         @P_Print_Params = NULL,                         -- bit
                                         @P_Eor_Id = @eor_id,                            -- tinyint
                                         @P_User_Id = @P_User_Id,                        -- int
                                         @P_Report_Id = NULL,                            -- tinyint
                                         @P_Is_Gtn_Process = 1,                          -- bit
                                         @P_Is_Gtn = 1;                                  -- bit
    END;

    IF EXISTS (SELECT 1 FROM #Available_Reports WHERE Report_Id = 1033)
    BEGIN
        INSERT INTO #invoice_group_totals
        (
            Invoice_Group_Id,
            Report_Id,
            SP_Name,
            Invoice_Total,
            Sub_Report_Id
        )
        EXECUTE CapsPay.rp_cost_code_gnet @P_Office_Id = NULL,                            -- tinyint
                                          @P_Client_Id = NULL,                            -- varchar(max)
                                          @P_Project_Id = NULL,                           -- varchar(max)
                                          @P_Invoice_Group_Id_From = @P_Invoice_Group_Id, -- bigint
                                          @P_Invoice_Group_Id_To = @P_Invoice_Group_Id,   -- bigint
                                          @P_Invoice_Id_From = NULL,                      -- bigint
                                          @P_Invoice_Id_To = NULL,                        -- bigint
                                          @P_Client_Prod_Job_Num_Id = NULL,               -- varchar(max)
                                          @P_Batch_Id_From = NULL,                        -- bigint
                                          @P_Batch_Id_To = NULL,                          -- bigint
                                          @P_Work_State = NULL,                           -- varchar(20)
                                          @P_Resident_State = NULL,                       -- varchar(20)
                                          @P_Invoice_Date_From = NULL,                    -- date
                                          @P_Invoice_Date_To = NULL,                      -- date
                                          @P_Work_Date_From = NULL,                       -- date
                                          @P_Work_Date_To = NULL,                         -- date
                                          @P_Aggregate_By = 'Invoice',                    -- varchar(50)
                                          @P_Print_Params = NULL,                         -- bit
                                          @P_Eor_Id = @eor_id,                            -- tinyint
                                          @P_User_Id = @P_User_Id,                        -- int
                                          @P_Report_Id = NULL,                            -- tinyint
                                          @P_Is_Gtn_Process = 1,                          -- bit
                                          @P_Is_Gtn = 1;                                  -- bit
    END;

    IF EXISTS (SELECT 1 FROM #Available_Reports WHERE Report_Id = 1092)
    BEGIN
        INSERT INTO #invoice_group_totals
        (
            Invoice_Group_Id,
            Report_Id,
            SP_Name,
            Invoice_Total,
            Sub_Report_Id
        )
        EXECUTE CapsPay.rp_cost_code_MS @P_Office_Id = NULL,                            -- int
                                        @P_Client_Id = NULL,                            -- varchar(max)
                                        @P_Project_Id = NULL,                           -- varchar(max)
                                        @P_Invoice_Group_Id_From = @P_Invoice_Group_Id, -- int
                                        @P_Invoice_Group_Id_To = @P_Invoice_Group_Id,   -- int
                                        @P_Invoice_From = NULL,                         -- bigint
                                        @P_Invoice_To = NULL,                           -- bigint
                                        @P_Client_Prod_Job_Num_Id = NULL,               -- varchar(max)
                                        @P_Batch_Id_From = NULL,                        -- int
                                        @P_Batch_Id_To = NULL,                          -- int
                                        @P_Work_State_From = NULL,                      -- varchar(20)
                                        @P_Resident_State = NULL,                       -- varchar(20)
                                        @P_Invoice_Date_From = NULL,                    -- date
                                        @P_Invoice_Date_To = NULL,                      -- date
                                        @P_Work_Date_From = NULL,                       -- date
                                        @P_Work_Date_To = NULL,                         -- date
                                        @P_Aggregate_By = 'Invoice',                    -- varchar(50)
                                        @P_Print_Params = NULL,                         -- varchar(1)
                                        @P_Eor_Id = @eor_id,                            -- tinyint
                                        @P_User_Id = @P_User_Id,                        -- int
                                        @P_Report_Id = NULL,                            -- tinyint
                                        @P_Is_Gtn_Process = 1,                          -- bit
                                        @P_Is_Gtn = 1;                                  -- bit
    END;

    IF EXISTS (SELECT 1 FROM #Available_Reports WHERE Report_Id = 1026)
    BEGIN
        INSERT INTO #invoice_group_totals
        (
            Invoice_Group_Id,
            Report_Id,
            SP_Name,
            Invoice_Total,
            Sub_Report_Id
        )
        EXECUTE CapsPay.rp_cost_code_smug @P_Office_Id = NULL,                               -- int
                                          @P_Client_Id = NULL,                            -- varchar(max)
                                          @P_Project_Id = NULL,                           -- varchar(max)
                                          @P_Invoice_Group_Id_From = @P_Invoice_Group_Id, -- int
                                          @P_Invoice_Group_Id_To = @P_Invoice_Group_Id,   -- int
                                          @P_Invoice_Number_From = NULL,                  -- bigint
                                          @P_Invoice_Number_To = NULL,                    -- bigint
                                          @P_Client_Prod_Job_Num_Id = NULL,               -- varchar(max)
                                          @P_Batch_Id_From = NULL,                        -- int
                                          @P_Batch_Id_To = NULL,                          -- int
                                          @P_Work_State_From = NULL,                      -- varchar(20)
                                          @P_Resident_State = NULL,                       -- varchar(20)
                                          @P_Invoice_Date_From = NULL,                    -- date
                                          @P_Invoice_Date_To = NULL,                      -- date
                                          @P_Work_Date_From = NULL,                       -- date
                                          @P_Work_Date_To = NULL,                         -- date
                                          @P_Aggregate_By = 'Invoice',                    -- varchar(50)
                                          @P_Print_Params = NULL,                         -- varchar(1)
                                          @P_Eor_Id = @eor_id,                            -- tinyint
                                          @P_User_Id = @P_User_Id,                        -- int
                                          @P_Report_Id = NULL,                            -- tinyint
                                          @P_Is_Gtn_Process = 1,                          -- tinyint
                                          @P_Is_Gtn = 1;                                  -- bit
    END;
	/*
    IF EXISTS (SELECT 1 FROM #Available_Reports WHERE Report_Id = 878)
    BEGIN
        INSERT INTO #invoice_group_totals
        (
            Invoice_Group_Id,
            Report_Id,
            SP_Name,
            Invoice_Total,
            Sub_Report_Id
        )
        EXECUTE CapsPay.rp_cost_code_summary @P_Office = NULL,                            -- varchar(50)
                                             @P_Client_Id = NULL,                         -- varchar(max)
                                             @P_Project_Id = NULL,                        -- varchar(max)
                                             @P_Invoice_Group_From = @P_Invoice_Group_Id, -- varchar(50)
                                             @P_Invoice_Group_To = @P_Invoice_Group_Id,   -- varchar(50)
                                             @P_Invoice_From = NULL,                      -- varchar(50)
                                             @P_Invoice_To = NULL,                        -- varchar(50)
                                             @P_Cpjob_Id = NULL,                          -- varchar(max)
                                             @P_Batch_From = NULL,                        -- varchar(50)
                                             @P_Batch_To = NULL,                          -- varchar(50)
                                             @P_Invoice_Date_From = NULL,                 -- varchar(50)
                                             @P_Invoice_Date_To = NULL,                   -- varchar(50)
                                             @P_Work_Date_From = NULL,                    -- varchar(50)
                                             @P_Work_Date_To = NULL,                      -- varchar(50)
                                             @P_Aggregate_By = 'Invoice',                 -- varchar(50)
                                             @P_Print_Params = NULL,                      -- varchar(1)
                                             @P_Eor = @eor_id,                            -- bigint
                                             @P_User_Id = @P_User_Id,                     -- bigint
                                             @P_Is_Gtn = 1;                               -- bit
    END;
*/
    IF EXISTS (SELECT 1 FROM #Available_Reports WHERE Report_Id = 1069)
    BEGIN
        INSERT INTO #invoice_group_totals
        (
            Invoice_Group_Id,
            Report_Id,
            SP_Name,
            Invoice_Total,
            Sub_Report_Id
        )
        EXEC CapsPay.rp_batch_entry_audit @P_Client_Id = NULL,                            -- varchar(max)
                                          @P_Project_Id = NULL,                           -- varchar(max)
                                          @P_Client_Prod_Job_Num_Id = NULL,               -- varchar(max)
                                          @P_Invoice_Group_Id_From = @P_Invoice_Group_Id, -- bigint
                                          @P_Invoice_Group_Id_To = @P_Invoice_Group_Id,   -- bigint
                                          @P_Invoice_Num_From = NULL,                     -- bigint
                                          @P_Invoice_Num_To = NULL,                       -- bigint
                                          @P_Batch_Id_From = NULL,                        -- bigint
                                          @P_Batch_Id_To = NULL,                          -- bigint
                                          @P_Ssn_From = NULL,                             -- varchar(10)
                                          @P_Ssn_To = NULL,                               -- varchar(10)
                                          @P_Invoice_Date_From = NULL,                    -- date
                                          @P_Invoice_Date_To = NULL,                      -- date
                                          @P_Aggregate_By = 'Invoice',                    -- varchar(50)
                                          @P_Eor_Id = @eor_id,                            -- tinyint
                                          @P_User_Id = @P_User_Id,                        -- int
                                          @P_Report_Id = 1,                               -- tinyint
                                          @P_Is_Gtn_Process = 1,                          -- bit
                                          @P_Is_Gtn = 1,                                  -- bit
                                          @P_ReportId = 1069;                             -- int								  
        INSERT INTO #invoice_group_totals
        (
            Invoice_Group_Id,
            Report_Id,
            SP_Name,
            Invoice_Total,
            Sub_Report_Id
        )
        EXECUTE CapsPay.rp_transaction_audit_fees @P_Client_Id = NULL,                            -- varchar(max)
                                                  @P_Project_Id = NULL,                           -- varchar(max)
                                                  @P_Client_Prod_Job_Num_Id = NULL,               -- varchar(max)
                                                  @P_Invoice_Group_Id_From = @P_Invoice_Group_Id, -- bigint
                                                  @P_Invoice_Group_Id_To = @P_Invoice_Group_Id,   -- bigint
                                                  @P_Invoice_Num_From = NULL,                     -- bigint
                                                  @P_Invoice_Num_To = NULL,                       -- bigint
                                                  @P_Batch_Id_From = NULL,                        -- bigint
                                                  @P_Batch_Id_To = NULL,                          -- bigint
                                                  @P_Ssn_From = NULL,                             -- varchar(10)
                                                  @P_Ssn_To = NULL,                               -- varchar(10)
                                                  @P_Invoice_Date_From = NULL,                    -- date
                                                  @P_Invoice_Date_To = NULL,                      -- date
                                                  @P_Aggregate_By = 'Invoice',                    -- varchar(50)
                                                  @P_Eor_Id = @eor_id,                            -- tinyint
                                                  @P_User_Id = @P_User_Id,                        -- int
                                                  @P_Is_Gtn_Process = NULL,                       -- bit
                                                  @P_Is_Gtn = 1,                                  -- bit
                                                  @P_ReportId = 1069;                             --INT 

    END;

    IF EXISTS (SELECT 1 FROM #Available_Reports WHERE Report_Id = 984)
    BEGIN
        INSERT INTO #invoice_group_totals
        (
            Invoice_Group_Id,
            Report_Id,
            SP_Name,
            Invoice_Total,
            Sub_Report_Id
        )
        EXEC CapsPay.rp_batch_entry_audit @P_Client_Id = NULL,                            -- varchar(max)
                                          @P_Project_Id = NULL,                           -- varchar(max)
                                          @P_Client_Prod_Job_Num_Id = NULL,               -- varchar(max)
                                          @P_Invoice_Group_Id_From = @P_Invoice_Group_Id, -- bigint
                                          @P_Invoice_Group_Id_To = @P_Invoice_Group_Id,   -- bigint
                                          @P_Invoice_Num_From = NULL,                     -- bigint
                                          @P_Invoice_Num_To = NULL,                       -- bigint
                                          @P_Batch_Id_From = NULL,                        -- bigint
                                          @P_Batch_Id_To = NULL,                          -- bigint
                                          @P_Ssn_From = NULL,                             -- varchar(10)
                                          @P_Ssn_To = NULL,                               -- varchar(10)
                                          @P_Invoice_Date_From = NULL,                    -- date
                                          @P_Invoice_Date_To = NULL,                      -- date
                                          @P_Aggregate_By = 'Invoice',                    -- varchar(50)
                                          @P_Eor_Id = @eor_id,                            -- tinyint
                                          @P_User_Id = @P_User_Id,                        -- int
                                          @P_Report_Id = 2,                               -- tinyint
                                          @P_Is_Gtn_Process = 1,                          -- bit
                                          @P_Is_Gtn = 1,                                  -- bit
                                          @P_ReportId = 984;                              -- int

        INSERT INTO #invoice_group_totals
        (
            Invoice_Group_Id,
            Report_Id,
            SP_Name,
            Invoice_Total,
            Sub_Report_Id
        )
        EXECUTE CapsPay.rp_transaction_audit_fees @P_Client_Id = NULL,                            -- varchar(max)
                                                  @P_Project_Id = NULL,                           -- varchar(max)
                                                  @P_Client_Prod_Job_Num_Id = NULL,               -- varchar(max)
                                                  @P_Invoice_Group_Id_From = @P_Invoice_Group_Id, -- bigint
                                                  @P_Invoice_Group_Id_To = @P_Invoice_Group_Id,   -- bigint
                                                  @P_Invoice_Num_From = NULL,                     -- bigint
                                                  @P_Invoice_Num_To = NULL,                       -- bigint
                                                  @P_Batch_Id_From = NULL,                        -- bigint
                                                  @P_Batch_Id_To = NULL,                          -- bigint
                                                  @P_Ssn_From = NULL,                             -- varchar(10)
                                                  @P_Ssn_To = NULL,                               -- varchar(10)
                                                  @P_Invoice_Date_From = NULL,                    -- date
                                                  @P_Invoice_Date_To = NULL,                      -- date
                                                  @P_Aggregate_By = 'Invoice',                    -- varchar(50)
                                                  @P_Eor_Id = @eor_id,                            -- tinyint
                                                  @P_User_Id = @P_User_Id,                        -- int
                                                  @P_Is_Gtn_Process = NULL,                       -- bit
                                                  @P_Is_Gtn = 1,                                  -- bit
                                                  @P_ReportId = 984;                              --INT 
    END;

    IF EXISTS (SELECT 1 FROM #Available_Reports WHERE Report_Id = 1055)
    BEGIN
        INSERT INTO #invoice_group_totals
        (
            Invoice_Group_Id,
            Report_Id,
            SP_Name,
            Invoice_Total,
            Sub_Report_Id
        )
        EXEC CapsPay.rp_batch_entry_audit @P_Client_Id = NULL,                            -- varchar(max)
                                          @P_Project_Id = NULL,                           -- varchar(max)
                                          @P_Client_Prod_Job_Num_Id = NULL,               -- varchar(max)
                                          @P_Invoice_Group_Id_From = @P_Invoice_Group_Id, -- bigint
                                          @P_Invoice_Group_Id_To = @P_Invoice_Group_Id,   -- bigint
                                          @P_Invoice_Num_From = NULL,                     -- bigint
                                          @P_Invoice_Num_To = NULL,                       -- bigint
                                          @P_Batch_Id_From = NULL,                        -- bigint
                                          @P_Batch_Id_To = NULL,                          -- bigint
                                          @P_Ssn_From = NULL,                             -- varchar(10)
                                          @P_Ssn_To = NULL,                               -- varchar(10)
                                          @P_Invoice_Date_From = NULL,                    -- date
                                          @P_Invoice_Date_To = NULL,                      -- date
                                          @P_Aggregate_By = 'Invoice',                    -- varchar(50)
                                          @P_Eor_Id = @eor_id,                            -- tinyint
                                          @P_User_Id = @P_User_Id,                        -- int
                                          @P_Report_Id = 2,                               -- tinyint
                                          @P_Is_Gtn_Process = 1,                          -- bit
                                          @P_Is_Gtn = 1,                                  -- bit
                                          @P_ReportId = 1055;                             -- int	

        INSERT INTO #invoice_group_totals
        (
            Invoice_Group_Id,
            Report_Id,
            SP_Name,
            Invoice_Total,
            Sub_Report_Id
        )
        EXECUTE CapsPay.rp_transaction_audit_fees @P_Client_Id = NULL,                            -- varchar(max)
                                                  @P_Project_Id = NULL,                           -- varchar(max)
                                                  @P_Client_Prod_Job_Num_Id = NULL,               -- varchar(max)
                                                  @P_Invoice_Group_Id_From = @P_Invoice_Group_Id, -- bigint
                                                  @P_Invoice_Group_Id_To = @P_Invoice_Group_Id,   -- bigint
                                                  @P_Invoice_Num_From = NULL,                     -- bigint
                                                  @P_Invoice_Num_To = NULL,                       -- bigint
                                                  @P_Batch_Id_From = NULL,                        -- bigint
                                                  @P_Batch_Id_To = NULL,                          -- bigint
                                                  @P_Ssn_From = NULL,                             -- varchar(10)
                                                  @P_Ssn_To = NULL,                               -- varchar(10)
                                                  @P_Invoice_Date_From = NULL,                    -- date
                                                  @P_Invoice_Date_To = NULL,                      -- date
                                                  @P_Aggregate_By = 'Invoice',                    -- varchar(50)
                                                  @P_Eor_Id = @eor_id,                            -- tinyint
                                                  @P_User_Id = @P_User_Id,                        -- int
                                                  @P_Is_Gtn_Process = NULL,                       -- bit
                                                  @P_Is_Gtn = 1,                                  -- bit
                                                  @P_ReportId = 1055;                             --INT 
    END;

    IF EXISTS (SELECT 1 FROM #Available_Reports WHERE Report_Id = 985)
    BEGIN
        INSERT INTO #invoice_group_totals
        (
            Invoice_Group_Id,
            Report_Id,
            SP_Name,
            Invoice_Total,
            Sub_Report_Id
        )
        EXEC CapsPay.rp_batch_entry_audit @P_Client_Id = NULL,                            -- varchar(max)
                                          @P_Project_Id = NULL,                           -- varchar(max)
                                          @P_Client_Prod_Job_Num_Id = NULL,               -- varchar(max)
                                          @P_Invoice_Group_Id_From = @P_Invoice_Group_Id, -- bigint
                                          @P_Invoice_Group_Id_To = @P_Invoice_Group_Id,   -- bigint
                                          @P_Invoice_Num_From = NULL,                     -- bigint
                                          @P_Invoice_Num_To = NULL,                       -- bigint
                                          @P_Batch_Id_From = NULL,                        -- bigint
                                          @P_Batch_Id_To = NULL,                          -- bigint
                                          @P_Ssn_From = NULL,                             -- varchar(10)
                                          @P_Ssn_To = NULL,                               -- varchar(10)
                                          @P_Invoice_Date_From = NULL,                    -- date
                                          @P_Invoice_Date_To = NULL,                      -- date
                                          @P_Aggregate_By = 'Invoice',                    -- varchar(50)
                                          @P_Eor_Id = @eor_id,                            -- tinyint
                                          @P_User_Id = @P_User_Id,                        -- int
                                          @P_Report_Id = 1,                               -- tinyint
                                          @P_Is_Gtn_Process = 1,                          -- bit
                                          @P_Is_Gtn = 1,                                  -- bit
                                          @P_ReportId = 985;                              -- int	
        INSERT INTO #invoice_group_totals
        (
            Invoice_Group_Id,
            Report_Id,
            SP_Name,
            Invoice_Total,
            Sub_Report_Id
        )
        EXECUTE CapsPay.rp_transaction_audit_fees @P_Client_Id = NULL,                            -- varchar(max)
                                                  @P_Project_Id = NULL,                           -- varchar(max)
                                                  @P_Client_Prod_Job_Num_Id = NULL,               -- varchar(max)
                                                  @P_Invoice_Group_Id_From = @P_Invoice_Group_Id, -- bigint
                                                  @P_Invoice_Group_Id_To = @P_Invoice_Group_Id,   -- bigint
                                                  @P_Invoice_Num_From = NULL,                     -- bigint
                                                  @P_Invoice_Num_To = NULL,                       -- bigint
                                                  @P_Batch_Id_From = NULL,                        -- bigint
                                                  @P_Batch_Id_To = NULL,                          -- bigint
                                                  @P_Ssn_From = NULL,                             -- varchar(10)
                                                  @P_Ssn_To = NULL,                               -- varchar(10)
                                                  @P_Invoice_Date_From = NULL,                    -- date
                                                  @P_Invoice_Date_To = NULL,                      -- date
                                                  @P_Aggregate_By = 'Invoice',                    -- varchar(50)
                                                  @P_Eor_Id = @eor_id,                            -- tinyint
                                                  @P_User_Id = @P_User_Id,                        -- int
                                                  @P_Is_Gtn_Process = NULL,                       -- bit
                                                  @P_Is_Gtn = 1,                                  -- bit
                                                  @P_ReportId = 985;                              --INT 
    END;

    IF EXISTS (SELECT 1 FROM #Available_Reports WHERE Report_Id = 670)
    BEGIN
        INSERT INTO #invoice_group_totals
        (
            Invoice_Group_Id,
            Report_Id,
            SP_Name,
            Invoice_Total,
            Sub_Report_Id
        )
        EXECUTE CapsPay.rp_client_batch_entry_audit @P_Client_Id = NULL,                            -- varchar(max)
                                                    @P_Project_Id = NULL,                           -- varchar(max)
                                                    @P_Client_Prod_Job_Num_Id = NULL,               -- varchar(max)
                                                    @P_Invoice_Group_Id_From = @P_Invoice_Group_Id, -- bigint
                                                    @P_Invoice_Group_Id_To = @P_Invoice_Group_Id,   -- bigint
                                                    @P_Invoice_Num_From = NULL,                     -- bigint
                                                    @P_Invoice_Num_To = NULL,                       -- bigint
                                                    @P_Batch_Id_From = NULL,                        -- bigint
                                                    @P_Batch_Id_To = NULL,                          -- bigint
                                                    @P_Ssn_From = NULL,                             -- varchar(10)
                                                    @P_Ssn_To = NULL,                               -- varchar(10)
                                                    @P_Invoice_Date_From = NULL,                    -- date
                                                    @P_Invoice_Date_To = NULL,                      -- date
                                                    @P_Aggregate_By = 'Invoice',                    -- varchar(50)
                                                    @P_Eor_Id = @eor_id,                            -- tinyint
                                                    @P_User_Id = @P_User_Id,                        -- int
                                                    @P_Report_Id = 0,                               -- tinyint
                                                    @P_Is_Gtn_Process = 1,                          -- bit
                                                    @P_Is_Gtn = 1;                                  -- bit

        INSERT INTO #invoice_group_totals
        (
            Invoice_Group_Id,
            Report_Id,
            SP_Name,
            Invoice_Total,
            Sub_Report_Id
        )
        EXECUTE CapsPay.rp_transaction_audit_fees @P_Client_Id = NULL,                            -- varchar(max)
                                                  @P_Project_Id = NULL,                           -- varchar(max)
                                                  @P_Client_Prod_Job_Num_Id = NULL,               -- varchar(max)
                                                  @P_Invoice_Group_Id_From = @P_Invoice_Group_Id, -- bigint
                                                  @P_Invoice_Group_Id_To = @P_Invoice_Group_Id,   -- bigint
                                                  @P_Invoice_Num_From = NULL,                     -- bigint
                                                  @P_Invoice_Num_To = NULL,                       -- bigint
                                                  @P_Batch_Id_From = NULL,                        -- bigint
                                                  @P_Batch_Id_To = NULL,                          -- bigint
                                                  @P_Ssn_From = NULL,                             -- varchar(10)
                                                  @P_Ssn_To = NULL,                               -- varchar(10)
                                                  @P_Invoice_Date_From = NULL,                    -- date
                                                  @P_Invoice_Date_To = NULL,                      -- date
                                                  @P_Aggregate_By = 'Invoice',                    -- varchar(50)
                                                  @P_Eor_Id = @eor_id,                            -- tinyint
                                                  @P_User_Id = @P_User_Id,                        -- int
                                                  @P_Is_Gtn_Process = NULL,                       -- bit
                                                  @P_Is_Gtn = 1,                                  -- bit
                                                  @P_ReportId = 670;                              --INT 
    END;


    SELECT DISTINCT
           Invoice_Group_Id AS invoiceGroupId,
           Report_Id AS reportId,
           SP_Name AS spName,
           CONVERT(DECIMAL(18, 2), Invoice_Total) AS invoiceTotal,
           0 AS isDeleted,
           GETDATE() AS createdOn,
           @P_User_Id AS createdBy,
           Sub_Report_Id AS subReportId
    FROM #invoice_group_totals;
END;


