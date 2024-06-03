SET QUOTED_IDENTIFIER ON;

GO

SET ANSI_NULLS ON

GO

CREATE PROCEDURE [CapsPay].[rp_wc_groups] @P_Wc_Group_Ids VARCHAR(MAX),
                                          @P_Print_Params BIT,
                                          @P_Eor_Id       SMALLINT,
                                          @P_User_Id      INT
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      DECLARE @Swgv_Param_Str VARCHAR(8000)
      DECLARE @Swgv_User_Name VARCHAR(8000)
      DECLARE @Swgv_Corp_Name VARCHAR(8000)
      DECLARE @Sql NVARCHAR(MAX);

      CREATE TABLE #tmp_wc_group
        (
           wc_group_id INT
        );

      SET @Sql = 'INSERT INTO #tmp_wc_group Select '
                 + REPLACE(@P_Wc_Group_Ids, ',', ' UNION ALL Select ');

      EXEC sp_executesql
        @Sql;

      IF OBJECT_ID('tempdb..#tmp_tResult') IS NOT NULL
        DROP TABLE #tmp_tresult

      CREATE TABLE #tmp_tresult
        (
           cwcgrpgrp      VARCHAR(10),
           grpcdescript   VARCHAR(40),
           cwcgrpstat     VARCHAR(10),
           cstate         VARCHAR(2),
           nrate          DECIMAL(16, 4),
           nlimit         DECIMAL(16, 4),
           cwccode        VARCHAR(10),
           wccodedescript VARCHAR(40),
           user_name      VARCHAR(50),
           eor_corp_name  VARCHAR(50),
           parameters     VARCHAR(MAX)
        )

      SET @Swgv_Param_Str = ''

      IF @P_Wc_Group_Ids IS NOT NULL
        BEGIN
            SET @Swgv_Param_Str = CONCAT(@Swgv_Param_Str, 'WC Group: ', (SELECT STUFF((SELECT DISTINCT
                                                                                              CONCAT(';', icl.wc_group)
                                                                                       FROM   Capspay.Cf_Wc_Group icl
                                                                                       JOIN   #tmp_wc_group tc ON tc.wc_group_id = icl.wc_group_id
                                                                                       ORDER  BY
                                                                                        CONCAT(';', icl.wc_group)
                                                                                       FOR XML PATH ('')), 1, 1, '') AS Wc_Group), ';    ')
        END

      SET @Swgv_User_Name = (SELECT ISNULL(first_name, '') + ' '
                                    + ISNULL(last_name, '')
                             FROM   Capspay.Sys_Security_User
                             WHERE  is_deleted = 0
                                    AND security_user_id = @P_User_Id)
      SET @Swgv_Corp_Name = (SELECT corp_name
                             FROM   Capspay.Aa_Eor
                             WHERE  eor_id = @P_Eor_Id)

      INSERT INTO #tmp_tresult
                  (cwcgrpgrp,
                   grpcdescript,
                   cwcgrpstat,
                   cstate,
                   nrate,
                   nlimit,
                   cwccode,
                   wccodedescript,
                   user_name,
                   eor_corp_name,
                   parameters)
      SELECT     Cf_Wc_Group.wc_group AS cwcgrpgrp,
                 Cf_Wc_Group.description AS grpcdescript,
                 Cf_Wc_Group.wc_group AS cwcgrpstat,
                 Cf_Wc_State.state AS cstate,
                 Cf_Wc_State.rate AS nrate,
                 Cf_Wc_State.limit AS nlimit,
                 Cf_Wc_Code.wc_code AS cwccode,
                 Cf_Wc_Code.description AS wccodedescript,
                 @Swgv_User_Name,
                 @Swgv_Corp_Name,
                 (CASE
                    WHEN @P_Print_Params = 1 THEN
                      @Swgv_Param_Str
                    ELSE
                      ''
                  END)
      FROM       Capspay.Cf_Wc_Group
      INNER JOIN Capspay.Cf_Wc_State ON Cf_Wc_State.wc_group_id = Cf_Wc_Group.wc_group_id
                                        AND Cf_Wc_State.is_deleted = 0
                                        AND Cf_Wc_Group.is_deleted = 0
                                        AND Cf_Wc_State.is_employee_workers_comp = 0
      INNER JOIN Cf_Wc_Code ON Cf_Wc_Code.wc_code_id = Cf_Wc_State.wc_code_id
                               AND Cf_Wc_Code.is_deleted = 0
      WHERE      @P_Wc_Group_Ids IS NULL
                  OR Cf_Wc_Group.wc_group_id IN (SELECT *
                                                 FROM   #tmp_wc_group)

      SELECT *
      FROM   #tmp_tresult
      ORDER  BY
        cwcgrpgrp,
        cstate

      IF OBJECT_ID('tempdb..#tmp_tResult') IS NOT NULL
        DROP TABLE #tmp_tresult
  END

GO 
