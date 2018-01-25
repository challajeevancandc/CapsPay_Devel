SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_gtn_get_state_withholding_certificate_by_state_list] @P_Eor_Employee_Id INT,
                                                                                     @P_State           VARCHAR(2),
                                                                                     @P_Effective_Date  DATE
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @V_Parm_Rows INT=0

      BEGIN Try
          IF @P_Eor_Employee_Id IS NULL
              OR @P_State IS NULL
              OR @P_Effective_Date IS NULL
            RETURN;

          IF OBJECT_ID('tempdb..#tmp_state_parms') IS NOT NULL
            DROP TABLE #tmp_state_parms;

          SELECT     W4_state.[state] AS [state],
                     Tax_states.State_num AS Statenum,
                     W4_state.Internal_param_name AS Internalparmname,
                     W4_state.Value AS Parmvalue,
                     W4_state.Effective_date AS Statew4effectivedate,
                     'EOR STATE' AS W4source
          INTO       #tmp_state_parms
          FROM       Capspay.Eo_eor_employee eor_emp
          INNER JOIN Capspay.Eo_eor_employee_w4_state w4_state ON Eor_emp.Eor_employee_id = W4_state.Eor_employee_id
                                                                  AND W4_state.[state] = @P_State
                                                                  AND CAST(W4_state.Effective_date AS DATE) <= @P_Effective_Date
                                                                  AND W4_state.Is_deleted = 0
          INNER JOIN Capspay.Pr_tax_states tax_states ON W4_state.[state] = Tax_states.State_code
          WHERE      Eor_emp.Eor_employee_id = @P_Eor_Employee_Id
                     AND (W4_state.Eor_employee_w4_state_id IS NULL
                           OR W4_state.Eor_employee_w4_state_id = (SELECT W4_state2.Eor_employee_w4_state_id
                                                                   FROM   Capspay.Eo_eor_employee_w4_state w4_state2
                                                                   WHERE  W4_state2.Eor_employee_id = Eor_emp.Eor_employee_id
                                                                          AND W4_state2.[state] = @P_State
														    AND W4_state2.Eor_employee_id=@P_Eor_Employee_Id
                                                                          AND W4_state2.Internal_param_name = W4_state.Internal_param_name
                                                                          AND CAST(W4_state2.Effective_date AS DATE) <= @P_Effective_Date
                                                                          AND W4_state2.Is_deleted = 0
                                                                   ORDER  BY
                                                                    W4_state2.Effective_date DESC Offset 0 Rows FETCH Next 1 Row Only))

          SET @V_Parm_Rows = @@ROWCOUNT;

          /* No EOR Employee State W4 Parms, look-up Federal values (for certain States) */
          IF @V_Parm_Rows < 1
            BEGIN
                IF OBJECT_ID('tempdb..#tmp_state_parms1') IS NOT NULL
                  DROP TABLE #tmp_state_parms1

                SELECT     Tax_states.State_code AS [state],
                           Tax_states.State_num AS Statenum,
                           Sym.Internalparmname AS Internalparmname,
                           CASE
                             WHEN Sym.Internalparmname = 'FILINGSTATUS' THEN
                               CASE
                                 WHEN @P_State = 'GA' THEN
                                   CASE
                                     WHEN W4_fed.Filing_status = 2 THEN
                                       'B'
                                     ELSE
                                       'A'
                                   END
                                 ELSE
                                   CASE
                                     WHEN W4_fed.Filing_status = 2 THEN
                                       'M'
                                     ELSE
                                       'S'
                                   END
                               END
                             WHEN Sym.Internalparmname = 'EXEMPT' THEN
                               CASE
                                 WHEN W4_fed.Is_fwt_exempt = 1 THEN
                                   'TRUE'
                                 ELSE
                                   'FALSE'
                               END
                             ELSE
                               concat('0', W4_fed.Num_allowances)
                           END AS Parmvalue,
                           W4_fed.Effective_date AS Statew4effectivedate,
                           'EOR FEDERAL' AS W4source
                INTO       #tmp_state_parms1
                FROM       Capspay.Eo_eor_employee eor_emp
                INNER JOIN Capspay.Pr_tax_states tax_states ON Tax_states.State_code = @P_State
                                                               AND Tax_states.Is_default_fed_w4 = 1
                INNER JOIN Capspay.Eo_eor_employee_w4_fed w4_fed ON Eor_emp.Eor_employee_id = W4_fed.Eor_employee_id
                                                                    AND CAST(W4_fed.Effective_date AS DATE) <= @P_Effective_Date
                                                                    AND W4_fed.Is_deleted = 0
                INNER JOIN Symmetrytaxes.Dbo.State_parms sym ON Sym.Stateabbrev = @P_State
                                                                AND (Sym.Internalparmname = 'FILINGSTATUS'
                                                                      OR Sym.Internalparmname = 'REGULARALLOWANCES'
                                                                      OR Sym.Internalparmname = 'TOTALALLOWANCES'
                                                                      OR Sym.Internalparmname = 'EXEMPT'
                                                                      OR Sym.Internalparmname = 'DEPENDENTS') -- AL
                                                                AND Sym.Taxactivationdate <= @P_Effective_Date
                                                                AND Sym.Taxterminationdate > @P_Effective_Date
                WHERE      Eor_emp.Eor_employee_id = @P_Eor_Employee_Id
                           AND W4_fed.Eor_employee_w4_fed_id = (SELECT W4_fed2.Eor_employee_w4_fed_id
                                                                FROM   Capspay.Eo_eor_employee_w4_fed w4_fed2
                                                                WHERE  W4_fed2.Eor_employee_id = Eor_emp.Eor_employee_id
                                                                       AND CAST(W4_fed2.Effective_date AS DATE) <= @P_Effective_Date
                                                                       AND W4_fed2.Is_deleted = 0
                                                                ORDER  BY
                                                                 W4_fed2.Effective_date DESC  Offset 0 Rows FETCH Next 1 Row Only)

                SET @V_Parm_Rows = @@ROWCOUNT;

                IF @V_Parm_Rows = 0
                  -- Last resort look-up Symmetry State defaults
                  BEGIN
                      IF OBJECT_ID('tempdb..#tmp_state_parms2') IS NOT NULL
                        DROP TABLE #tmp_state_parms2;

                      SELECT     Tax_states.State_code AS [state],
                                 Tax_states.State_num AS Statenum,
                                 W4_state.Internalparmname AS Internalparmname,
                                 W4_state.Defaultvalue AS Parmvalue,
                                 CASE
                                   WHEN W4_state.Taxactivationdate = '1900-01-01' THEN
                                     '2000-01-01'
                                   ELSE
                                     W4_state.Taxactivationdate
                                 END AS Statew4effectivedate,
                                 'SYMMETRY STATE' AS W4source
                      INTO       #tmp_state_parms2
                      FROM       Capspay.Eo_eor_employee eor_emp
                      INNER JOIN Capspay.Pr_tax_states tax_states ON Tax_states.State_code = @P_State
                      INNER JOIN Symmetrytaxes.Dbo.State_parms w4_state ON W4_state.Stateabbrev = @P_State
                                                                           AND W4_state.Taxactivationdate <= @P_Effective_Date
                                                                           AND W4_state.Taxterminationdate > @P_Effective_Date
                      WHERE      Eor_emp.Eor_employee_id = @P_Eor_Employee_Id

                      --  return rows
                      SELECT *
                      FROM   #tmp_state_parms2
                  END
                ELSE
                  BEGIN
                      --  return rows
                      SELECT *
                      FROM   #tmp_state_parms1
                  END
            END
          ELSE
            BEGIN
                --  return rows
                SELECT *
                FROM   #tmp_state_parms
            END
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END




GO
