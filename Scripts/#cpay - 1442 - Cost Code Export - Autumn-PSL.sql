IF NOT EXISTS
(
    SELECT 1
    FROM CapsPay.Rp_Report
    WHERE Report_Name IN ( 'Cost Code Export - Autumn-PSL' )
          AND Report_Code IN ( 'TJ_COST_CODE_EXPORT_Autumn_PSL' )
          AND Is_Deleted = 0
)
    INSERT INTO [CapsPay].[Rp_Report]
    (
        [Report_Code],
        [Report_Name],
        [Is_Usercol],
        [Is_Kodak_Report],
        [Export_Dir],
        [Child_Report_Code],
        [Is_Exportpdf],
        [Is_Check],
        [Is_Run_By_Invoice],
        [Is_Run_By_Cpjn],
        [Is_Generic_Disk_Export],
        [Is_Deleted],
        [Update_Count],
        [Updated_On],
        [Updated_By],
        [Is_Crystal],
        [File_Name],
        [Output_File_Name_Style],
        [Is_Database_Connection],
        [Report_Formats],
        [Sproc]
    )
    VALUES
    ('TJ_COST_CODE_EXPORT_Autumn_PSL', 'Cost Code Export - Autumn-PSL', 0, 0, 'CLIENTDISK', NULL, 0, 0, 0, 0, 0, 0, 0,
     GETDATE(), 10347, 0, '', 0, 0, 'XLSX', 'rp_cost_code_export_Autumn_PSL');
GO

INSERT INTO [CapsPay].[Rp_Report_Param]
(
    [Report_Id],
    [Param_Id],
    [Display_Order],
    [Param_Code],
    [Param_Prompt],
    [Source_Sql],
    [Default_Sql],
    [Is_Required],
    [Is_Ignore_If_Empty],
    [Is_Deleted],
    [Update_Count],
    [Updated_On],
    [Updated_By]
)
SELECT
    (
        SELECT Report_Id
        FROM CapsPay.Rp_Report
        WHERE Report_Code = 'TJ_COST_CODE_EXPORT_Autumn_PSL'
    ),
    [Param_Id],
    1,
    rrp.Param_Prompt AS [param_code],
    [Param_Prompt],
    [Source_Sql],
    [Default_Sql],
    0 AS [is_required],
    [Is_Ignore_If_Empty],
    0,
    0,
    GETDATE(),
    10347
FROM CapsPay.Rp_Param AS rrp
WHERE Param_Id = 98;




