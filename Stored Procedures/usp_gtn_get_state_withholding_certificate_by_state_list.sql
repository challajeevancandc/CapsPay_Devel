DROP PROCEDURE [CapsPay].[usp_gtn_get_state_withholding_certificate_by_state_list]

Go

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

          SELECT     w4_state.[state] AS [state],
                     tax_states.state_num AS stateNum,
                     w4_state.internal_param_name AS internalParmName,
                     w4_state.value AS parmValue,
                     w4_state.effective_date AS stateW4EffectiveDate,
                     'EOR STATE' AS w4Source
          INTO       #tmp_state_parms
          FROM       Capspay.Eo_Eor_Employee eor_emp
          INNER JOIN Capspay.Eo_Eor_Employee_W4_State w4_state ON eor_emp.eor_employee_id = w4_state.eor_employee_id
                                                                  AND w4_state.[state] = @P_State
                                                                  AND CAST(w4_state.effective_date AS DATE) <= @P_Effective_Date
                                                                  AND w4_state.is_deleted = 0
          INNER JOIN Capspay.Pr_Tax_States tax_states ON w4_state.[state] = tax_states.state_code
          WHERE      eor_emp.eor_employee_id = @P_Eor_Employee_Id
                     AND (w4_state.eor_employee_w4_state_id IS NULL
                           OR w4_state.eor_employee_w4_state_id = (SELECT w4_state2.eor_employee_w4_state_id
                                                                   FROM   Capspay.Eo_Eor_Employee_W4_State w4_state2
                                                                   WHERE  w4_state2.eor_employee_id = eor_emp.eor_employee_id
                                                                          AND w4_state2.[state] = @P_State
														    AND w4_state2.Eor_Employee_Id=@P_Eor_Employee_Id
                                                                          AND w4_state2.internal_param_name = w4_state.internal_param_name
                                                                          AND CAST(w4_state2.effective_date AS DATE) <= @P_Effective_Date
                                                                          AND w4_state2.is_deleted = 0
                                                                   ORDER  BY
                                                                    w4_state2.effective_date DESC OFFSET 0 ROWS FETCH NEXT 1 ROW ONLY))

          SET @V_Parm_Rows = @@ROWCOUNT;

          /* No EOR Employee State W4 Parms, look-up Federal values (for certain States) */
          IF @V_Parm_Rows < 1
            BEGIN
                IF OBJECT_ID('tempdb..#tmp_state_parms1') IS NOT NULL
                  DROP TABLE #tmp_state_parms1

                SELECT     tax_states.state_code AS [state],
                           tax_states.state_num AS stateNum,
                           sym.internalparmname AS internalParmName,
                           CASE
                             WHEN sym.internalparmname = 'FILINGSTATUS' THEN
                               CASE
                                 WHEN @P_State = 'GA' THEN
                                   CASE
                                     WHEN w4_fed.filing_status = 2 THEN
                                       'B'
                                     ELSE
                                       'A'
                                   END
                                 ELSE
                                   CASE
                                     WHEN w4_fed.filing_status = 2 THEN
                                       'M'
                                     ELSE
                                       'S'
                                   END
                               END
                             WHEN sym.internalparmname = 'EXEMPT' THEN
                               CASE
                                 WHEN w4_fed.is_fwt_exempt = 1 THEN
                                   'TRUE'
                                 ELSE
                                   'FALSE'
                               END
                             ELSE
                               concat('0', w4_fed.num_allowances)
                           END AS parmValue,
                           w4_fed.effective_date AS stateW4EffectiveDate,
                           'EOR FEDERAL' AS w4Source
                INTO       #tmp_state_parms1
                FROM       Capspay.Eo_Eor_Employee eor_emp
                INNER JOIN Capspay.Pr_Tax_States tax_states ON tax_states.state_code = @P_State
                                                               AND tax_states.is_default_fed_w4 = 1
                INNER JOIN Capspay.Eo_Eor_Employee_W4_Fed w4_fed ON eor_emp.eor_employee_id = w4_fed.eor_employee_id
                                                                    AND CAST(w4_fed.effective_date AS DATE) <= @P_Effective_Date
                                                                    AND w4_fed.is_deleted = 0
                INNER JOIN Symmetrytaxes.Dbo.State_Parms sym ON sym.stateabbrev = @P_State
                                                                AND (sym.internalparmname = 'FILINGSTATUS'
                                                                      OR sym.internalparmname = 'REGULARALLOWANCES'
                                                                      OR sym.internalparmname = 'TOTALALLOWANCES'
                                                                      OR sym.internalparmname = 'EXEMPT'
                                                                      OR sym.internalparmname = 'DEPENDENTS') -- AL
                                                                AND sym.taxactivationdate <= @P_Effective_Date
                                                                AND sym.taxterminationdate > @P_Effective_Date
                WHERE      eor_emp.eor_employee_id = @P_Eor_Employee_Id
                           AND w4_fed.eor_employee_w4_fed_id = (SELECT w4_fed2.eor_employee_w4_fed_id
                                                                FROM   Capspay.Eo_Eor_Employee_W4_Fed w4_fed2
                                                                WHERE  w4_fed2.eor_employee_id = eor_emp.eor_employee_id
                                                                       AND CAST(w4_fed2.effective_date AS DATE) <= @P_Effective_Date
                                                                       AND w4_fed2.is_deleted = 0
                                                                ORDER  BY
                                                                 w4_fed2.effective_date DESC  OFFSET 0 ROWS FETCH NEXT 1 ROW ONLY)

                SET @V_Parm_Rows = @@ROWCOUNT;

                IF @V_Parm_Rows = 0
                  -- Last resort look-up Symmetry State defaults
                  BEGIN
                      IF OBJECT_ID('tempdb..#tmp_state_parms2') IS NOT NULL
                        DROP TABLE #tmp_state_parms2;

                      SELECT     tax_states.state_code AS [state],
                                 tax_states.state_num AS stateNum,
                                 w4_state.internalparmname AS internalParmName,
                                 w4_state.defaultvalue AS parmValue,
                                 CASE
                                   WHEN w4_state.taxactivationdate = '1900-01-01' THEN
                                     '2000-01-01'
                                   ELSE
                                     w4_state.taxactivationdate
                                 END AS stateW4EffectiveDate,
                                 'SYMMETRY STATE' AS w4Source
                      INTO       #tmp_state_parms2
                      FROM       Capspay.Eo_Eor_Employee eor_emp
                      INNER JOIN Capspay.Pr_Tax_States tax_states ON tax_states.state_code = @P_State
                      INNER JOIN Symmetrytaxes.Dbo.State_Parms w4_state ON w4_state.stateabbrev = @P_State
                                                                           AND w4_state.taxactivationdate <= @P_Effective_Date
                                                                           AND w4_state.taxterminationdate > @P_Effective_Date
                      WHERE      eor_emp.eor_employee_id = @P_Eor_Employee_Id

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

Go 
