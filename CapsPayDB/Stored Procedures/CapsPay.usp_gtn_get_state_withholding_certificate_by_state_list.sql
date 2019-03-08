SET QUOTED_IDENTIFIER ON

GO

SET ANSI_NULLS ON

GO

CREATE PROCEDURE [CapsPay].[usp_gtn_get_state_withholding_certificate_by_state_list] @P_Eor_Employee_Id INT,
                                                                                     @P_State           VARCHAR(2),
                                                                                     @P_Effective_Date  DATE
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      DECLARE @V_Parm_Rows INT=0

      BEGIN TRY
          IF @P_Eor_Employee_Id IS NULL
              OR @P_State IS NULL
              OR @P_Effective_Date IS NULL
            RETURN;

          IF OBJECT_ID('tempdb..#tmp_state_parms') IS NOT NULL
            DROP TABLE #tmp_state_parms;

          IF OBJECT_ID('tempdb..#temp_Sym') IS NOT NULL
            DROP TABLE #temp_Sym;
          
          CREATE TABLE #temp_Sym
            (
               stateabbrev        VARCHAR(10),
               stateno            CHAR(2),
               description        VARCHAR(128),
               internalparmname   VARCHAR(128),
               internaluseonly    SMALLINT,
               taxeffectivedate   DATE,
               taxterminationdate DATE,
               defaultvalue       VARCHAR(30)
            );
          
          INSERT INTO #temp_Sym
                      (stateabbrev,
                       stateno,
                       description,
                       internalparmname,
                       internaluseonly,
                       taxeffectivedate,
                       taxterminationdate,
                       defaultvalue)
          SELECT sym.stateabbrev,
                 sym.stateno,
                 sym.description,
                 sym.internalparmname,
                 sym.internaluseonly,
                 sym.taxeffectivedate,
                 sym.taxterminationdate,
                 sym.defaultvalue
          FROM   SymmetryTaxes..State_Parms sym
          UNION
          SELECT ste.stateabbrev,
                 ste.stateno,
                 ste.description,
                 ste.internalparmname,
                 ste.internaluseonly,
                 ste.taxactivationdate,
                 ste.taxterminationdate,
                 ste.defaultvalue
          FROM   dbo.Symmetry_Taxes_State_Parms ste
          WHERE  NOT EXISTS(SELECT 1
                            FROM   SymmetryTaxes..State_Parms st
                            WHERE  ste.stateabbrev = st.stateabbrev
                                   AND ste.internalparmname = st.internalparmname); 
          
          
		  SELECT     W4_state.[state] AS [state],
                     Tax_states.state_num AS Statenum,
                     W4_state.internal_param_name AS Internalparmname,
                     W4_state.value AS Parmvalue,
                     W4_state.effective_date AS Statew4effectivedate,
                     'EOR STATE' AS W4source
          INTO       #tmp_state_parms
          FROM       Capspay.Eo_Eor_Employee eor_emp
          INNER JOIN Capspay.Eo_Eor_Employee_W4_State w4_state ON Eor_emp.eor_employee_id = W4_state.eor_employee_id
                                                                  AND W4_state.[state] = @P_State
                                                                  AND CAST(W4_state.effective_date AS DATE) <= @P_Effective_Date
                                                                  AND W4_state.is_deleted = 0
          INNER JOIN Capspay.Pr_Tax_States tax_states ON W4_state.[state] = Tax_states.state_code
          WHERE      Eor_emp.eor_employee_id = @P_Eor_Employee_Id
                     AND (W4_state.eor_employee_w4_state_id IS NULL
                           OR W4_state.eor_employee_w4_state_id = (SELECT W4_state2.eor_employee_w4_state_id
                                                                   FROM   Capspay.Eo_Eor_Employee_W4_State w4_state2
                                                                   WHERE  W4_state2.eor_employee_id = Eor_emp.eor_employee_id
                                                                          AND W4_state2.[state] = @P_State
                                                                          AND W4_state2.eor_employee_id = @P_Eor_Employee_Id
                                                                          AND W4_state2.internal_param_name = W4_state.internal_param_name
                                                                          AND CAST(W4_state2.effective_date AS DATE) <= @P_Effective_Date
                                                                          AND W4_state2.is_deleted = 0
                                                                   ORDER  BY
                                                                    W4_state2.effective_date DESC
                                                                    OFFSET 0 ROWS FETCH NEXT 1 ROW ONLY))

          SET @V_Parm_Rows = @@ROWCOUNT;

          /* No EOR Employee State W4 Parms, look-up Federal values (for certain States) */
          IF @V_Parm_Rows < 1
            BEGIN
                IF OBJECT_ID('tempdb..#tmp_state_parms1') IS NOT NULL
                  DROP TABLE #tmp_state_parms1

                SELECT     Tax_states.state_code AS [state],
                           Tax_states.state_num AS Statenum,
                           Sym.internalparmname AS Internalparmname,
                           CASE
                             WHEN Sym.internalparmname = 'FILINGSTATUS' THEN
                               CASE
                                 WHEN @P_State = 'GA' THEN
                                   CASE
                                     WHEN W4_fed.filing_status = 2 THEN
                                       'B'
                                     ELSE
                                       'A'
                                   END
                                 ELSE
                                   CASE
                                     WHEN W4_fed.filing_status = 2
                                          AND (w4_fed.is_fwt_exempt = 0
                                                OR (w4_fed.is_fwt_exempt = 1
                                                    AND @P_Effective_Date < w4_fed.exempt_expiry)) THEN
                                       'M'
                                     ELSE
                                       'S'
                                   END
                               END
                             WHEN Sym.internalparmname = 'EXEMPT' THEN
                               CASE
                                 WHEN W4_fed.is_fwt_exempt = 1
                                      AND (w4_fed.is_fwt_exempt = 0
                                            OR (w4_fed.is_fwt_exempt = 1
                                                AND @P_Effective_Date < w4_fed.exempt_expiry)) THEN
                                   'TRUE'
                                 ELSE
                                   'FALSE'
                               END
                             WHEN Sym.internalparmname = 'REGULARALLOWANCES' THEN
                               CASE
                                 WHEN (w4_fed.is_fwt_exempt = 0
                                        OR (w4_fed.is_fwt_exempt = 1
                                            AND @P_Effective_Date < w4_fed.exempt_expiry)) THEN
                                   concat('0', W4_fed.num_allowances)
                                 ELSE
                                   '0'
                               END
                             ELSE
                               concat('0', W4_fed.num_allowances)
                           END AS Parmvalue,
                           W4_fed.effective_date AS Statew4effectivedate,
                           'EOR FEDERAL' AS W4source
                INTO       #tmp_state_parms1
                FROM       Capspay.Eo_Eor_Employee eor_emp
                INNER JOIN Capspay.Pr_Tax_States tax_states ON Tax_states.state_code = @P_State
                                                               AND Tax_states.is_default_fed_w4 = 1
                INNER JOIN Capspay.Eo_Eor_Employee_W4_Fed w4_fed ON Eor_emp.eor_employee_id = W4_fed.eor_employee_id
                                                                    AND CAST(W4_fed.effective_date AS DATE) <= @P_Effective_Date
                                                                    AND W4_fed.is_deleted = 0
                INNER JOIN #temp_Sym sym ON Sym.stateabbrev = @P_State
                                                                AND (Sym.internalparmname = 'FILINGSTATUS'
                                                                      OR Sym.internalparmname = 'REGULARALLOWANCES'
                                                                      OR Sym.internalparmname = 'TOTALALLOWANCES'
                                                                      OR Sym.internalparmname = 'EXEMPT'
                                                                      OR Sym.internalparmname = 'DEPENDENTS') -- AL
                                                                AND Sym.taxEffectiveDate <= @P_Effective_Date
                                                                AND Sym.taxterminationdate > @P_Effective_Date
                WHERE      Eor_emp.eor_employee_id = @P_Eor_Employee_Id
                           AND W4_fed.eor_employee_w4_fed_id = (SELECT W4_fed2.eor_employee_w4_fed_id
                                                                FROM   Capspay.Eo_Eor_Employee_W4_Fed w4_fed2
                                                                WHERE  W4_fed2.eor_employee_id = Eor_emp.eor_employee_id
                                                                       AND CAST(W4_fed2.effective_date AS DATE) <= @P_Effective_Date
                                                                       AND W4_fed2.is_deleted = 0
                                                                ORDER  BY
                                                                 W4_fed2.effective_date DESC
													OFFSET 0 ROWS FETCH NEXT 1 ROW ONLY)

                SET @V_Parm_Rows = @@ROWCOUNT;

                IF @V_Parm_Rows = 0
                  -- Last resort look-up Symmetry State defaults
                  BEGIN
                      IF OBJECT_ID('tempdb..#tmp_state_parms2') IS NOT NULL
                        DROP TABLE #tmp_state_parms2;

                      SELECT     Tax_states.state_code AS [state],
                                 Tax_states.state_num AS Statenum,
                                 W4_state.internalparmname AS Internalparmname,
                                 W4_state.defaultvalue AS Parmvalue,
                                 CASE
                                   WHEN W4_state.taxEffectiveDate = '1900-01-01' THEN
                                     '2000-01-01'
                                   ELSE
                                     W4_state.taxEffectiveDate
                                 END AS Statew4effectivedate,
                                 'SYMMETRY STATE' AS W4source
                      INTO       #tmp_state_parms2
                      FROM       Capspay.Eo_Eor_Employee eor_emp
                      INNER JOIN Capspay.Pr_Tax_States tax_states ON Tax_states.state_code = @P_State
                      INNER JOIN #temp_Sym w4_state ON W4_state.stateabbrev = @P_State
                                                                           AND W4_state.taxEffectiveDate <= @P_Effective_Date
                                                                           AND W4_state.taxterminationdate > @P_Effective_Date
                      WHERE      Eor_emp.eor_employee_id = @P_Eor_Employee_Id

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
      END TRY

      BEGIN CATCH
          THROW;
      END CATCH
  END

GO 
