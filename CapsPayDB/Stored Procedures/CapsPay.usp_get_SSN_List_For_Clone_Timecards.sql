CREATE PROCEDURE [CapsPay].[usp_get_ssn_list_for_clone_timecards] (@P_SSN    VARCHAR(MAX),
                                                                   @P_Eor_Id TINYINT)
AS
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    BEGIN
        DECLARE @SSNList NVARCHAR(MAX) = @P_SSN;

        SET @SSNList = N'Insert into #tmp_ssn_list(SSN) Select '''
                       + REPLACE(@SSNList, ', ', ''' union all Select ''')
                       + '''';

        PRINT @SSNList;

        IF OBJECT_ID('tempdb..#tmp_ssn_list') IS NOT NULL
            DROP TABLE #tmp_ssn_list;

        CREATE TABLE #tmp_ssn_list
            (
                ssn VARCHAR(20) ,
                match BIT
                    DEFAULT 0
            );

        EXEC sp_executesql @SSNList;

        UPDATE tmp
        SET    tmp.match = 1
        FROM   #tmp_ssn_list tmp
               JOIN CapsPay.Eo_Eor_Employee_Master empm ON empm.ssn = tmp.ssn
                                                           AND empm.is_deleted = 0
               JOIN capspay.eo_eor_employee emp ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id AND emp.is_deleted=0
        WHERE  emp.eor_id = @P_Eor_Id;

        SELECT ssn ,
               CASE WHEN ISNULL(match, 0) = 0 THEN 0
                    ELSE 1
               END AS isMatch
        FROM   #tmp_ssn_list;
    END;
