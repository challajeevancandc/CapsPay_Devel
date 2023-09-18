SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE PROCEDURE CapsPay.getInvoiceGroupTotalsByReport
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
                SELECT Eor_Id
                FROM CapsPay.Pr_Invoice_Group
                WHERE Invoice_Group_Id = @P_Invoice_Group_Id
            );

    DROP TABLE IF EXISTS #getInvoiceGroupTotalsByReport;

    SELECT 1 AS gatherTotals
    INTO #getInvoiceGroupTotalsByReport;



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
    (1070 -- Report_Id - int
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
        JOIN CapsPay.Cl_Project proj
            ON proj.Project_Id = ig.Project_Id
               AND proj.Is_Deleted = 0
        JOIN CapsPay.Cl_Client cl
            ON cl.Client_Id = proj.Client_Id
               AND cl.Is_Deleted = 0
        JOIN CapsPay.Rp_Report_Group rg
            ON rg.Report_Group_Id = ISNULL(proj.Report_Group_Id, cl.Report_Group_Id)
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
                                   @P_Show_Batch_Comments = 0,                  -- smallint
                                   @P_Order_By = NULL,                          -- varchar(50)
                                   @P_Eor = @eor_id,                            -- tinyint
                                   @P_User_Id = @P_User_Id,                     -- int
                                   @P_Is_Gtn = 1;                               -- bit

    END;


    SELECT Invoice_Group_Id AS invoiceGroupId,
           Report_Id AS reportId,
           SP_Name AS spName,
           CONVERT(DECIMAL(18, 2), Invoice_Total) AS invoiceTotal,
           0 AS isDeleted,
           GETDATE() AS createdOn,
           @P_User_Id AS createdBy,
           Sub_Report_Id AS subReportId
    FROM #invoice_group_totals;
END;


