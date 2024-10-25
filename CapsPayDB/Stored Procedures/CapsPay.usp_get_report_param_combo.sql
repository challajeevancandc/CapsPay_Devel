SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE PROCEDURE CapsPay.usp_get_report_param_combo
    @P_Report_Id INT,
    @P_Parameter_Id SMALLINT,
    @P_Eor_Id TINYINT,
    @P_Search_Value VARCHAR(8000) --=6652
WITH  RECOMPILE
AS
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

BEGIN
    DECLARE @sourceTable NVARCHAR(MAX);
    DECLARE @sourceDisplayValue NVARCHAR(MAX);
    DECLARE @sourceReportValue NVARCHAR(MAX);
    DECLARE @parameterName VARCHAR(50);
    DECLARE @where NVARCHAR(MAX)
        = N' Where is_deleted=0 '
          + IIF(ISNULL(@P_Search_Value, '') = '', '', 'AND client_id in (' + @P_Search_Value + ')');   
    DECLARE @P_Hollywood_Report_Id BIT =0

	  SELECT @P_Hollywood_Report_Id=1
		  FROM CapsPay.Rp_Report WHERE Report_Name IN
							(						
							'Sick Time Accrual (West Hollywood)',
							'Sick Time Accrual Excel (West Hollywood)'
							) AND report_id=@P_Report_Id
    DECLARE @filter NVARCHAR(MAX);
    DECLARE @orderBy NVARCHAR(MAX);

    DECLARE @sql NVARCHAR(MAX);

    SELECT @sourceTable = par.Source_Table,
           @sourceDisplayValue = par.Source_Display_Value,
           @sourceReportValue = par.Source_Report_Value,
            @parameterName = par.Param_Name
    FROM CapsPay.Rp_Report rpt
        JOIN CapsPay.Rp_Report_Param rptparam
            ON rptparam.Report_Id = rpt.Report_Id
               AND rptparam.Is_Deleted = 0
        JOIN CapsPay.Rp_Param par
            ON par.Param_Id = rptparam.Param_Id
               AND par.Is_Deleted = 0
    WHERE rpt.Report_Id = @P_Report_Id
          AND par.Param_Id = @P_Parameter_Id;

    IF (CHARINDEX(',', @sourceDisplayValue, 1) > 0)
    BEGIN
        SET @sourceDisplayValue = REPLACE(@sourceDisplayValue, ',', ' - ');

        SET @sourceDisplayValue
            = N'CONCAT( ISNULL(' + SUBSTRING(@sourceDisplayValue, 1, CHARINDEX('-', @sourceDisplayValue, 1) - 2)
              + N',''''), '' - '' , ISNULL('
              + SUBSTRING(@sourceDisplayValue, CHARINDEX('-', @sourceDisplayValue, 1) + 1, LEN(@sourceDisplayValue))
              + N',''''))';
    END;


    SET @orderBy = N' Order By  isnull(' + @sourceDisplayValue + N','''')'
    IF (@sourceTable = 'pr_vendor')
    BEGIN

        SET @where
            = N' Where is_deleted=0 AND (' + CONVERT(VARCHAR(2), @P_Eor_Id) + N'IS NULL OR CONVERT(VARCHAR(2),Eor_Id)='
              + CONVERT(VARCHAR(2), @P_Eor_Id) + N')'
              + IIF(ISNULL(@P_Search_Value, '') = '', '', 'AND client_id in (' + @P_Search_Value + ')');
        SET @sql
            = N'Select ' + @sourceDisplayValue + N' as sourceDisplayValue, ' + @sourceReportValue
              + N' as sourceReportValue From CapsPay.' + @sourceTable + N' Where is_deleted=0 AND ('
              + CONVERT(VARCHAR(2), @P_Eor_Id) + N' IS NULL OR CONVERT(VARCHAR(2),Eor_Id)='
              + CONVERT(VARCHAR(2), @P_Eor_Id) + N')' + @orderBy;

        EXEC sp_executesql @sql;
		RETURN
    END;
    IF (@sourceTable = 'ax_office')
    BEGIN

        SET @sourceDisplayValue
            = N'COALESCE(Office_abrev,' + N'''''' + N'),' + N''' - ''' + N',' + N'COALESCE(' + @sourceDisplayValue
              + N',' + N'''''' + N')';

        SET @orderBy
            = N' Order By ' + REPLACE(REPLACE(@sourceDisplayValue, '''', ' '), ')', ''')') + N',' + @sourceReportValue;

        SET @sql
            = N'Select CONCAT(' + @sourceDisplayValue + N') as sourceDisplayValue, ' + @sourceReportValue
              + N' as sourceReportValue From CapsPay.' + @sourceTable + @where + @orderBy;

        EXEC sp_executesql @sql;
		RETURN
    END;
	IF (@sourceTable = 'su_location')
	BEGIN
	 SET @sql
            = N'Select Distinct isnull(' + @sourceDisplayValue + N','''') as sourceDisplayValue, isnull(' + @sourceReportValue
              +N','''')  as sourceReportValue From CapsPay.' + @sourceTable + @where+ 'AND loc_state != '''' ' + @orderBy;

        --PRINT @sql;
        EXEC sp_executesql @sql;
		RETURN

	END
    else IF (@parameterName = 'pJob')
	BEGIN
        SET @where = N' Where is_deleted=0 and isnull(' + @sourceDisplayValue + N','''')!='''''
          + IIF(ISNULL(@P_Search_Value, '') = '', '', 'AND client_id in (' + @P_Search_Value + ')');
        SET @sql
            = N'Select Distinct isnull(' + @sourceDisplayValue + N','''') as sourceDisplayValue, isnull(' + @sourceReportValue
              + N','''') as sourceReportValue From CapsPay.' + @sourceTable + @where + @orderBy ;

        --PRINT @sql;
        EXEC sp_executesql @sql;
		RETURN;
    END
 else IF (@parameterName = 'pRuleName' AND  @P_Hollywood_Report_Id=0)
	BEGIN
        SET @where = N' Where is_deleted=0 and is_active=1 and isnull(' + @sourceDisplayValue + N','''')!='''''
          + IIF(ISNULL(@P_Search_Value, '') = '', '', 'AND client_id in (' + @P_Search_Value + ')');
        SET @sql
            = N'Select Distinct isnull(' + @sourceDisplayValue + N','''') as sourceDisplayValue, isnull(' + @sourceReportValue
              + N','''') as sourceReportValue From CapsPay.' + @sourceTable + @where + @orderBy ;

        --PRINT @sql;
        EXEC sp_executesql @sql;
		RETURN;
    END    
	else IF (@parameterName = 'pRuleName' AND @P_Hollywood_Report_Id=1 )
	BEGIN
       
        SET @sql
            = N'SELECT isnull(sr.Rule_Name,'''') as sourceDisplayValue,isnull(sr.Rule_Id,0) as sourceReportValue       
        FROM CapsPay.Sick_Time_Accrual_Rule sr
        WHERE sr.Rule_Name IN ( ''CA WEST HOLLYWOOD COMPENSATED SICK'', ''CA WEST HOLLYWOOD COMPENSATED PTO'',
                                ''CA WEST HOLLYWOOD UNCOMPENSATED LEAVE''
                              )
              AND sr.Is_Deleted = 0
              AND sr.Is_Active = 1'
       -- PRINT @sql;
        EXEC sp_executesql @sql;
		RETURN;
    END
	ELSE IF(@P_Parameter_Id=76)
	BEGIN
		SET @sql
            = N'Select Distinct isnull(' + @sourceDisplayValue + N','''') as sourceDisplayValue, isnull(' + @sourceReportValue
              + N','''') as sourceReportValue From CapsPay.' + @sourceTable + @where+' AND ' + isnull(@sourceDisplayValue,'''')+'!=''''' + @orderBy;
		EXEC sp_executesql @sql;
		RETURN;
    END;
    ELSE
    BEGIN
	
        SET @sql
            = N'Select Distinct isnull(' + @sourceDisplayValue + N','''') as sourceDisplayValue, isnull(' + @sourceReportValue
              + N','''') as sourceReportValue From CapsPay.' + @sourceTable + @where + @orderBy ;

        --PRINT @sql;
        EXEC sp_executesql @sql;
		RETURN;
    END;

END;

