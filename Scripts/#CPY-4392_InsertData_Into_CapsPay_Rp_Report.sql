IF NOT EXISTS (
    SELECT 1
    FROM CapsPay.Rp_Report
    WHERE Report_Code = 'TJ_INVC_PARENT'
)

BEGIN
	DECLARE @Report_Name VARCHAR(50) = 'Invoice Report - Client Parent Top Sheet',
	 @Report_Code VARCHAR(50) = 'TJ_INVC_PARENT';
    INSERT INTO CapsPay.Rp_Report
    (
        Report_Code,
        Report_Name,
        Is_Usercol,
        Is_Kodak_Report,
        Export_Dir,
        Child_Report_Code,
        Is_Exportpdf,
        Is_Check,
        Is_Run_By_Invoice,
        Is_Run_By_Cpjn,
        Is_Generic_Disk_Export,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By,
        Is_Crystal,
        File_Name,
        Output_File_Name_Style,
        Is_Database_Connection,
        Report_Formats
    )
    SELECT @Report_Code,
           @Report_Name,
           Is_Usercol,
           Is_Kodak_Report,
           Export_Dir,
           Child_Report_Code,
           Is_Exportpdf,
           Is_Check,
           Is_Run_By_Invoice,
           Is_Run_By_Cpjn,
           Is_Generic_Disk_Export,
           Is_Deleted,
           Update_Count,
           GETDATE(),
           30819,
           Is_Crystal,
           'InvoiceReport_ClientParent.jasper',
           Output_File_Name_Style,
           Is_Database_Connection,
           Report_Formats
    FROM CapsPay.Rp_Report
    WHERE Report_Id = 716;

    DECLARE @P_Report_id INT =
            (
                SELECT Report_Id
                FROM CapsPay.Rp_Report
                WHERE Report_Name = @Report_Name
                      AND Is_Deleted = 0
            );
	INSERT INTO CapsPay.Rp_Report_Param
    (
        Report_Id,
        Param_Id,
        Display_Order,
        Param_Code,
        Param_Prompt,
        Source_Sql,
        Default_Sql,
        Is_Required,
        Is_Ignore_If_Empty,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By
    )
    SELECT @P_Report_id,
           Param_Id,
           Display_Order,
           Param_Code,
           Param_Prompt,
           Source_Sql,
           Default_Sql,
           Is_Required,
           Is_Ignore_If_Empty,
           Is_Deleted,
           Update_Count,
           GETDATE(),
           10347
    FROM CapsPay.Rp_Report_Param rp
	WHERE Report_Id = 716
          AND rp.Is_Deleted = 0;

END;
ELSE
BEGIN
    PRINT 'Already Exists';
END;