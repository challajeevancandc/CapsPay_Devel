SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO
CREATE PROCEDURE CapsPay.usp_get_hire_locations_by_contract_ids @P_Contract_Id  VARCHAR(max)
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    DROP TABLE IF EXISTS #tmp_contract_id;
    CREATE TABLE #tmp_contract_id
    (
        contractIds INT
    );
    DECLARE @sql NVARCHAR(MAX);
    SET @Sql='INSERT INTO #tmp_contract_id Select '+ REPLACE(@P_Contract_Id , ',', ' UNION ALL Select ')
    EXEC sp_executesql @sql;
    SELECT DISTINCT
        con_loc.Hire_Location_Id AS hireLocationId,
        loc.Hire_Location_Code AS hireLocationCode,
        loc.Hire_Location_Name AS hireLocationName
    FROM CapsPay.Hg_Contract_Hire_Location con_loc WITH (NOLOCK)
        INNER JOIN CapsPay.Su_Hire_Location loc WITH (NOLOCK) ON loc.Hire_Location_Id = con_loc.Hire_Location_Id AND loc.Is_Deleted = 0
        INNER JOIN #tmp_contract_id tmp ON tmp.contractIds = con_loc.Contract_Id
    WHERE   con_loc.Is_Deleted = 0;
END;