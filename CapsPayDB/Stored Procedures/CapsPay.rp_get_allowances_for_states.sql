SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[rp_get_allowances_for_states]
AS
    SET Nocount ON;

  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      BEGIN Try
          
		  IF OBJECT_ID('tempdb..#temp_Symm') IS NOT NULL
			DROP TABLE #temp_Symm;
          
		  CREATE TABLE #temp_Symm
			(
			   stateabbrev        VARCHAR(10),
			   stateno            CHAR(2),
			   description        VARCHAR(128),
			   internalparmname   VARCHAR(128),
			   internaluseonly    SMALLINT,
			   taxEffectiveDate  DATE,
			   taxterminationdate DATE,
			   defaultvalue		  VARCHAR(30)
			);
      
		  INSERT INTO #temp_Symm
					  (stateabbrev,
					   stateno,
					   description,
					   internalparmname,
					   internaluseonly,
					   taxEffectiveDate,
					   taxterminationdate,
					   defaultvalue)
		  SELECT sym.stateabbrev,
				 sym.stateno,
				 sym.description,
				 sym.internalparmname,
				 sym.internaluseonly,
				 sym.taxeffectivedate,
				 sym.taxterminationdate,
				 sym.defaultValue
		  FROM   SymmetryTaxes.dbo.State_Parms sym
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
							FROM   SymmetryTaxes.dbo.State_Parms st
							WHERE  ste.stateabbrev = st.stateabbrev
								   AND ste.internalparmname = st.internalparmname);
		  --
          -- First look-up EOR-employee values 
          --
          INSERT INTO #tmp_ig_employee_state_w4
                      (eor_employee_id,
                       [state],
                       info_date,
                       w4source,
                       w4_parms)
          SELECT     zz.eor_employee_id,
                     zz.[state],
                     zz.info_date,
                     'EOR STATE' AS w4Source,
                     STUFF((SELECT     DISTINCT
                                       concat('    ', sym1.description, ': ', CASE
                                                                                WHEN w4_state1.internal_param_name = 'EXEMPT' THEN
                                                                                  iif((isnull(w4_state1.value, '') = '1')
                                                                                       OR (isnull(w4_state1.value, '') = 'TRUE'), 'Yes', 'No')
                                                                                ELSE
                                                                                  isnull(w4_state1.value, '')
                                                                              END)
                            FROM       Capspay.Eo_Eor_Employee_W4_State w4_state1
                            INNER JOIN #temp_Symm sym1 ON sym1.stateabbrev = zz.[state]
                                                                             AND w4_state1.internal_param_name = sym1.internalparmname
                                                                             AND sym1.taxactivationdate <= zz.info_date
                                                                             AND sym1.taxterminationdate > zz.info_date
                            WHERE      zz.eor_employee_id = w4_state1.eor_employee_id
                                       AND w4_state1.[state] = zz.[state]
                                       AND (w4_state1.internal_param_name = 'FILINGSTATUS'
                                             OR w4_state1.internal_param_name = 'EXEMPT'
                                             OR w4_state1.internal_param_name = 'REGULARALLOWANCES'
                                             OR w4_state1.internal_param_name = 'TOTALALLOWANCES'
                                             OR w4_state1.internal_param_name = 'PERCENTSTATE'
                                             OR w4_state1.internal_param_name = 'DEPENDENTS'
                                             OR w4_state1.internal_param_name = 'ADDITIONALWITHHOLDING'
                                             OR (w4_state1.internal_param_name = 'BASICALLOWANCES'
                                                 AND isnull(CONVERT(VARCHAR, w4_state1.value), '0') != '0')
                                             OR (w4_state1.internal_param_name = 'ADDITIONALALLOWANCES'
                                                 AND isnull(CONVERT(VARCHAR, w4_state1.value), '0') != '0')
                                             OR w4_state1.internal_param_name = 'PERSONALEXEMPTIONS')
                                       AND w4_state1.effective_date <= zz.info_date
                                       AND w4_state1.is_deleted = 0
                                       AND (w4_state1.eor_employee_w4_state_id IS NULL
                                             OR w4_state1.eor_employee_w4_state_id = (SELECT TOP(1) w4_state3.eor_employee_w4_state_id
                                                                                      FROM   Capspay.Eo_Eor_Employee_W4_State w4_state3
                                                                                      WHERE  w4_state3.eor_employee_id = zz.eor_employee_id
                                                                                             AND w4_state3.[state] = zz.[state]
                                                                                             AND w4_state3.internal_param_name = w4_state1.internal_param_name
                                                                                             AND w4_state3.effective_date <= zz.info_date
                                                                                             AND w4_state3.is_deleted = 0
                                                                                      ORDER  BY
                                                                                       w4_state3.effective_date DESC))
                            ORDER      BY
                             concat('    ', sym1.description, ': ', CASE
                                                                      WHEN w4_state1.internal_param_name = 'EXEMPT' THEN
                                                                        iif((isnull(w4_state1.value, '') = '1')
                                                                             OR (isnull(w4_state1.value, '') = 'TRUE'), 'Yes', 'No')
                                                                      ELSE
                                                                        isnull(w4_state1.value, '')
                                                                    END)
                            FOR Xml Path(''), Type).value('.', 'NVARCHAR(MAX)'), 1, 1, '') AS w4_parms
          FROM       #tmp_ig_employee_states zz
          INNER JOIN Capspay.Eo_Eor_Employee eor_emp ON eor_emp.eor_employee_id = zz.eor_employee_id
          -- EOR Employee State
          INNER JOIN Capspay.Eo_Eor_Employee_W4_State w4_state ON eor_emp.eor_employee_id = w4_state.eor_employee_id
                                                                  AND w4_state.[state] = zz.[state]
                                                                  AND (w4_state.internal_param_name = 'FILINGSTATUS'
                                                                        OR w4_state.internal_param_name = 'EXEMPT'
                                                                        OR w4_state.internal_param_name = 'REGULARALLOWANCES'
                                                                        OR w4_state.internal_param_name = 'TOTALALLOWANCES'
                                                                        OR w4_state.internal_param_name = 'PERCENTSTATE'
                                                                        OR w4_state.internal_param_name = 'DEPENDENTS'
                                                                        OR w4_state.internal_param_name = 'ADDITIONALWITHHOLDING'
                                                                        OR (w4_state.internal_param_name = 'BASICALLOWANCES'
                                                                            AND isnull(CONVERT(VARCHAR, w4_state.value), '0') != '0')
                                                                        OR (w4_state.internal_param_name = 'ADDITIONALALLOWANCES'
                                                                            AND isnull(CONVERT(VARCHAR, w4_state.value), '0') != '0')
                                                                        OR w4_state.internal_param_name = 'PERSONALEXEMPTIONS')
                                                                  AND w4_state.effective_date <= zz.info_date
                                                                  AND w4_state.is_deleted = 0
          INNER JOIN #temp_Symm sym ON sym.stateabbrev = zz.state
                                                          AND w4_state.internal_param_name = sym.internalparmname
                                                          AND sym.taxactivationdate <= zz.info_date
                                                          AND sym.taxterminationdate > zz.info_date
          WHERE      eor_emp.eor_employee_id = zz.eor_employee_id
                     AND (w4_state.eor_employee_w4_state_id IS NULL
                           OR w4_state.eor_employee_w4_state_id = (SELECT TOP(1) w4_state2.eor_employee_w4_state_id
                                                                   FROM   Capspay.Eo_Eor_Employee_W4_State w4_state2
                                                                   WHERE  w4_state2.eor_employee_id = eor_emp.eor_employee_id
                                                                          AND w4_state2.[state] = zz.[state]
                                                                          AND w4_state2.internal_param_name = w4_state.internal_param_name
                                                                          AND w4_state2.effective_date <= zz.info_date
                                                                          AND w4_state2.is_deleted = 0
                                                                   ORDER  BY
                                                                    w4_state2.effective_date DESC))
          GROUP      BY
            zz.eor_employee_id,
            zz.[state],
            zz.info_date
          ORDER      BY
            zz.eor_employee_id,
            zz.[state],
            zz.info_date

          --
          IF OBJECT_ID('tempdb..#tmp_ig_employee_state_w42') IS NOT NULL
            DROP TABLE #tmp_ig_employee_state_w42

          SELECT *
          INTO   #tmp_ig_employee_state_w42
          FROM   #tmp_ig_employee_state_w4

          --
          -- 	Now look-up Federal values (for certain States that allow default to federal) 
          --	create duplicate of 'states' table
          --
          INSERT INTO #tmp_ig_employee_state_w4
                      (eor_employee_id,
                       [state],
                       info_date,
                       w4source,
                       w4_parms)
          SELECT          zz.eor_employee_id,
                          zz.[state],
                          zz.info_date,
                          'EOR FEDERAL' AS w4Source,
                          STUFF((SELECT     DISTINCT
                                            concat('    ', sym1.description, ': ', CASE
                                                                                     WHEN sym1.internalparmname = 'FILINGSTATUS' THEN
                                                                                       CASE
                                                                                         WHEN zz.state = 'GA' THEN
                                                                                           CASE
                                                                                             WHEN w4_fed1.filing_status = 2 THEN
                                                                                               'B'
                                                                                             ELSE
                                                                                               'A'
                                                                                           END
                                                                                         ELSE
                                                                                           CASE
                                                                                             WHEN w4_fed1.filing_status = 2 THEN
                                                                                               'M'
                                                                                             ELSE
                                                                                               'S'
                                                                                           END
                                                                                       END
                                                                                     WHEN sym1.internalparmname = 'EXEMPT' THEN
                                                                                       iif(w4_fed1.is_fwt_exempt = 1, 'Yes', 'No')
                                                                                     ELSE
                                                                                       CONVERT(VARCHAR, w4_fed1.num_allowances)
                                                                                   END)
                                 FROM       Capspay.Eo_Eor_Employee_W4_Fed w4_fed1
                                 INNER JOIN #temp_Symm sym1 ON sym1.stateabbrev = zz.state
                                                                                  AND (sym1.internalparmname = 'FILINGSTATUS'
                                                                                        OR sym1.internalparmname = 'REGULARALLOWANCES'
                                                                                        OR sym1.internalparmname = 'TOTALALLOWANCES'
                                                                                        OR sym1.internalparmname = 'EXEMPT'
                                                                                        OR sym1.internalparmname = 'DEPENDENTS') -- AL
                                                                                  AND sym1.taxactivationdate <= zz.info_date
                                                                                  AND sym1.taxterminationdate > zz.info_date
                                 WHERE      MAX(w4_effective.eor_employee_id) = w4_fed1.eor_employee_id
                                            AND MAX(w4_effective.max_effective_date) = w4_fed1.effective_date
                                            AND w4_fed1.is_deleted = 0
                                 ORDER      BY
                                  concat('    ', sym1.description, ': ', CASE
                                                                           WHEN sym1.internalparmname = 'FILINGSTATUS' THEN
                                                                             CASE
                                                                               WHEN zz.state = 'GA' THEN
                                                                                 CASE
                                                                                   WHEN w4_fed1.filing_status = 2 THEN
                                                                                     'B'
                                                                                   ELSE
                                                                                     'A'
                                                                                 END
                                                                               ELSE
                                                                                 CASE
                                                                                   WHEN w4_fed1.filing_status = 2 THEN
                                                                                     'M'
                                                                                   ELSE
                                                                                     'S'
                                                                                 END
                                                                             END
                                                                           WHEN sym1.internalparmname = 'EXEMPT' THEN
                                                                             iif(w4_fed1.is_fwt_exempt = 1, 'Yes', 'No')
                                                                           ELSE
                                                                             CONVERT(VARCHAR, w4_fed1.num_allowances)
                                                                         END)
                                 FOR Xml Path(''), Type).value('.', 'NVARCHAR(MAX)'), 1, 1, '') AS w4_parms
          FROM            #tmp_ig_employee_states zz
          INNER JOIN      Capspay.Eo_Eor_Employee eor_emp ON eor_emp.eor_employee_id = zz.eor_employee_id
          INNER JOIN      Capspay.Pr_Tax_States taxState ON taxState.state_code = zz.[state]
                                                            AND taxState.is_default_fed_w4 = 1
          --  W4 Fed
          INNER JOIN      (SELECT     w4_fed_max.eor_employee_id,
                                      MAX(w4_fed_max.effective_date) AS max_effective_date
                           FROM       #tmp_ig_employee_states s2
                           INNER JOIN Capspay.Eo_Eor_Employee_W4_Fed w4_fed_max ON s2.eor_employee_id = w4_fed_max.eor_employee_id
                           WHERE      w4_fed_max.is_deleted = 0
                                      AND CONVERT(DATE, w4_fed_max.effective_date) <= s2.info_date
                           GROUP      BY
                            w4_fed_max.eor_employee_id) w4_effective ON eor_emp.eor_employee_id = w4_effective.eor_employee_id
          INNER JOIN      Capspay.Eo_Eor_Employee_W4_Fed w4_fed ON w4_effective.eor_employee_id = w4_fed.eor_employee_id
                                                                   AND w4_effective.max_effective_date = w4_fed.effective_date
                                                                   AND w4_fed.is_deleted = 0
          INNER JOIN      #temp_Symm sym ON sym.stateabbrev = zz.[state]
                                                               AND (sym.internalparmname = 'FILINGSTATUS'
                                                                     OR sym.internalparmname = 'REGULARALLOWANCES'
                                                                     OR sym.internalparmname = 'TOTALALLOWANCES'
                                                                     OR sym.internalparmname = 'EXEMPT'
                                                                     OR sym.internalparmname = 'DEPENDENTS') -- AL
                                                               AND sym.taxactivationdate <= zz.info_date
                                                               AND sym.taxterminationdate > zz.info_date
          LEFT OUTER JOIN #tmp_ig_employee_state_w42 z2 ON z2.eor_employee_id = zz.eor_employee_id
                                                           AND z2.[state] = zz.[state]
          WHERE           eor_emp.eor_employee_id = zz.eor_employee_id
                          AND z2.eor_employee_id IS NULL
          GROUP           BY
            zz.eor_employee_id,
            zz.[state],
            zz.info_date
          ORDER           BY
            zz.eor_employee_id,
            zz.[state],
            zz.info_date

          TRUNCATE TABLE #tmp_ig_employee_state_w42;

          INSERT #tmp_ig_employee_state_w42
          SELECT *
          FROM   #tmp_ig_employee_state_w4

          INSERT INTO #tmp_ig_employee_state_w4
                      (eor_employee_id,
                       [state],
                       info_date,
                       w4source,
                       w4_parms)
          SELECT          zz.eor_employee_id,
                          zz.[state],
                          zz.info_date,
                          'SYMMETRY STATE' AS w4Source,
                          STUFF((SELECT DISTINCT
                                        concat('    ', w4_state1.description, ': ', CASE
                                                                                      WHEN w4_state1.internalparmname = 'EXEMPT' THEN
                                                                                        iif(isnull(CONVERT(VARCHAR, w4_state1.defaultvalue), '') = '1', 'Yes', 'No')
                                                                                      ELSE
                                                                                        isnull(CONVERT(VARCHAR(Max), w4_state1.defaultvalue), '')
                                                                                    END)
                                 FROM   #temp_Symm w4_state1
                                 WHERE  w4_state1.stateabbrev = zz.[state]
                                        AND (w4_state1.internalparmname = 'FILINGSTATUS'
                                              OR w4_state1.internalparmname = 'EXEMPT'
                                              OR w4_state1.internalparmname = 'REGULARALLOWANCES'
                                              OR w4_state1.internalparmname = 'TOTALALLOWANCES'
                                              OR (w4_state1.internalparmname = 'BASICALLOWANCES'
                                                  AND isnull(CONVERT(VARCHAR, w4_state1.defaultvalue), '0') != '0')
                                              OR (w4_state1.internalparmname = 'ADDITIONALALLOWANCES'
                                                  AND isnull(CONVERT(VARCHAR, w4_state1.defaultvalue), '0') != '0')
                                              OR w4_state1.internalparmname = 'PERCENTSTATE' -- AZ
                                              OR w4_state1.internalparmname = 'DEPENDENTS') -- AL
                                        AND w4_state1.taxactivationdate <= zz.info_date
                                        AND w4_state1.taxterminationdate > zz.info_date
                                 ORDER  BY
                                  concat('    ', w4_state1.description, ': ', CASE
                                                                                WHEN w4_state1.internalparmname = 'EXEMPT' THEN
                                                                                  iif(isnull(CONVERT(VARCHAR, w4_state1.defaultvalue), '') = '1', 'Yes', 'No')
                                                                                ELSE
                                                                                  isnull(CONVERT(VARCHAR(Max), w4_state1.defaultvalue), '')
                                                                              END)
                                 FOR Xml Path(''), Type).value('.', 'NVARCHAR(MAX)'), 1, 0, '') AS w4_parms
          FROM            #tmp_ig_employee_states zz
          INNER JOIN      Capspay.Eo_Eor_Employee eor_emp ON eor_emp.eor_employee_id = zz.eor_employee_id
          INNER JOIN      #temp_Symm w4_state ON w4_state.stateabbrev = zz.[state]
                                                                    AND (w4_state.internalparmname = 'FILINGSTATUS'
                                                                          OR w4_state.internalparmname = 'EXEMPT'
                                                                          OR w4_state.internalparmname = 'REGULARALLOWANCES'
                                                                          OR w4_state.internalparmname = 'TOTALALLOWANCES'
                                                                          OR (w4_state.internalparmname = 'BASICALLOWANCES'
                                                                              AND isnull(CONVERT(VARCHAR, w4_state.defaultvalue), '0') != '0')
                                                                          OR (w4_state.internalparmname = 'ADDITIONALALLOWANCES'
                                                                              AND isnull(CONVERT(VARCHAR, w4_state.defaultvalue), '0') != '0')
                                                                          OR w4_state.internalparmname = 'PERCENTSTATE' -- AZ
                                                                          OR w4_state.internalparmname = 'DEPENDENTS') -- AL
                                                                    AND w4_state.taxactivationdate <= zz.info_date
                                                                    AND w4_state.taxterminationdate > zz.info_date
          LEFT OUTER JOIN #tmp_ig_employee_state_w42 z2 ON z2.eor_employee_id = zz.eor_employee_id
                                                           AND z2.[state] = zz.[state]
          WHERE           eor_emp.eor_employee_id = zz.eor_employee_id
                          AND z2.eor_employee_id IS NULL
          GROUP           BY
            zz.eor_employee_id,
            zz.state,
            zz.info_date
          ORDER           BY
            zz.eor_employee_id,
            zz.state,
            zz.info_date

          --
          --	cleanup
          --		
          IF OBJECT_ID('#tmp_ig_employee_state_w42') IS NOT NULL
            DROP TABLE #tmp_ig_employee_state_w42
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END

GO
