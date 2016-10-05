SET QUOTED_IDENTIFIER OFF

GO

SET ANSI_NULLS ON

GO

CREATE PROCEDURE [CapsPay].[rp_wc_codes] @P_Wc_Code_Ids VARCHAR(MAX),
                                         @P_Print_Params VARCHAR(1),
                                         @P_Eor_Id         VARCHAR(50),
                                         @P_User_Id      VARCHAR(50)
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      DECLARE @Swgv_Paramstr VARCHAR(8000);
      DECLARE @Swgv_Username VARCHAR(8000);
      DECLARE @Swgv_Corp_Name VARCHAR(8000);
      DECLARE @Sql NVARCHAR(MAX);

      CREATE TABLE #tmp_wc_code
        (
           wc_code_id INT
        );

      SET @Sql = 'INSERT INTO #tmp_wc_code Select '
                 + REPLACE(@P_Wc_Code_Ids, ',', ' UNION ALL Select ');

      EXEC sp_executesql
        @Sql;

      IF OBJECT_ID('tempdb..#tmp_tResult') IS NOT NULL
        DROP TABLE #tmp_tresult

      CREATE TABLE #tmp_tresult
        (
           cwccode       VARCHAR(10),
           cdescript     VARCHAR(40),
           user_name     VARCHAR(50),
           eor_corp_name VARCHAR(50),
           parameters    VARCHAR(500)
        )

      SET @Swgv_Paramstr = ''

      IF @P_Wc_Code_Ids IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, 'WC Code: ', (SELECT STUFF((SELECT DISTINCT
                                                                                           CONCAT(';', icl.wc_code)
                                                                                    FROM   Capspay.Cf_Wc_Code icl
                                                                                    JOIN   #tmp_wc_code tc ON tc.wc_code_id = icl.wc_code_id
                                                                                    ORDER  BY
                                                                                     CONCAT(';', icl.wc_code)
                                                                                    FOR XML PATH ('')), 1, 1, '') AS wc_Code), ';    ')
        END

      SET @Swgv_Username = (SELECT ISNULL(first_name, '') + ' '
                                   + ISNULL(last_name, '')
                            FROM   Capspay.Sys_Security_User
                            WHERE  is_deleted = 0
                                   AND security_user_id = @P_User_Id)
      SET @Swgv_Corp_Name = (SELECT corp_name
                             FROM   Capspay.Aa_Eor
                             WHERE  eor_id = @P_Eor_Id)

      INSERT INTO #tmp_tresult
                  (cwccode,
                   cdescript,
                   user_name,
                   eor_corp_name,
                   parameters)
      SELECT wc_code,
             description,
             @Swgv_Username,
             @Swgv_Corp_Name,
             (CASE
                WHEN @P_Print_Params = 1 THEN
                  @Swgv_Paramstr
                ELSE
                  ''
              END)
      FROM   Capspay.Cf_Wc_Code
      WHERE  is_deleted = 0
             AND (@P_Wc_Code_Ids IS NULL
                   OR wc_code_id IN (SELECT *
                                     FROM   #tmp_wc_code))

      SELECT *
      FROM   #tmp_tresult
      ORDER  BY
        cwccode

      IF OBJECT_ID('tempdb..#tmp_tResult') IS NOT NULL
        DROP TABLE #tmp_tresult
  END

GO 
