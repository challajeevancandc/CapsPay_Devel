SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[rp_get_allowances_for_states_records]
AS
    SET Nocount ON;
    SET TRANSACTION Isolation Level READ Uncommitted;

  BEGIN
      BEGIN Try
		  IF OBJECT_ID('tempdb..#temp_Symmetry') IS NOT NULL
			DROP TABLE #temp_Symmetry;
          
		  CREATE TABLE #temp_Symmetry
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
      
		  INSERT INTO #temp_Symmetry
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
		  
		  -- First look-up EOR-employee values 
          INSERT INTO #zz_ig_employee_state_w4
                      (eor_employee_id,
                       state,
                       info_date,
                       w4source,
                       w4_key,
                       w4_value)
          SELECT     zz.eor_employee_id,
                     zz.state,
                     zz.info_date,
                     'EOR STATE' AS w4Source,
                     sym.description AS w4_key,
                     w4_state.value AS w4_value
          FROM       #zz_ig_employee_states zz
          INNER JOIN Capspay.Eo_Eor_Employee eor_emp ON eor_emp.eor_employee_id = zz.eor_employee_id
          INNER JOIN Capspay.Eo_Eor_Employee_W4_State w4_state ON eor_emp.eor_employee_id = w4_state.eor_employee_id
                                                                  AND w4_state.state = zz.state
                                                                  AND (w4_state.internal_param_name = 'FILINGSTATUS'
                                                                        OR w4_state.internal_param_name = 'REGULARALLOWANCES'
                                                                        OR w4_state.internal_param_name = 'TOTALALLOWANCES'
                                                                        OR w4_state.internal_param_name = 'PERCENTSTATE' -- AZ
                                                                        OR w4_state.internal_param_name = 'DEPENDENTS') -- AL
                                                                  AND w4_state.effective_date <= zz.info_date
                                                                  AND w4_state.is_deleted = 0
          INNER JOIN #temp_Symmetry sym ON sym.stateabbrev = zz.state
                                                          AND w4_state.internal_param_name = sym.internalparmname
                                                          AND sym.taxactivationdate <= zz.info_date
                                                          AND sym.taxterminationdate > zz.info_date
          WHERE      eor_emp.eor_employee_id = zz.eor_employee_id
                     AND (w4_state.Eor_Employee_W4_State_Id IS NULL
                           OR w4_state.eor_employee_w4_state_id = (SELECT TOP(1) w4_state2.Eor_Employee_W4_State_Id
                                                                   FROM   Capspay.Eo_Eor_Employee_W4_State w4_state2
                                                                   WHERE  w4_state2.eor_employee_id = eor_emp.eor_employee_id
                                                                          AND w4_state2.state = zz.state
                                                                          AND w4_state2.internal_param_name = w4_state.internal_param_name
                                                                          AND w4_state2.effective_date <= zz.info_date
                                                                          AND w4_state2.is_deleted = 0
                                                                   ORDER  BY
                                                                    w4_state2.effective_date DESC))
          ORDER      BY
            zz.eor_employee_id,
            zz.state,
            zz.info_date

          ----------------------------------------------------------
          SELECT *
          INTO   #zz_ig_employee_state_w42
          FROM   #zz_ig_employee_state_w4

          -- 	Now look-up Federal values (for certain States) 
          --	create duplicate of 'states' table
          SELECT *
          INTO   #zz_ig_employee_states2
          FROM   #zz_ig_employee_states

          INSERT INTO #zz_ig_employee_state_w4
                      (eor_employee_id,
                       state,
                       info_date,
                       w4source,
                       w4_key,
                       w4_value
          --	w4_parms
          )
          SELECT          zz.eor_employee_id,
                          zz.state,
                          zz.info_date,
                          'EOR FEDERAL' AS w4Source,
                          sym.description AS w4_key,
                          (CASE
                             WHEN sym.internalparmname = 'FILINGSTATUS' THEN
                               CASE
                                 WHEN zz.state = 'GA' THEN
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
                               CONVERT(VARCHAR, w4_fed.num_allowances)
                           END) AS w4_value
          FROM            #zz_ig_employee_states zz
          INNER JOIN      Capspay.Eo_Eor_Employee eor_emp ON eor_emp.eor_employee_id = zz.eor_employee_id
          --  W4 Fed
          INNER JOIN      (SELECT     w4_fed_max.eor_employee_id,
                                      MAX(w4_fed_max.effective_date) AS max_effective_date
                           FROM       #zz_ig_employee_states2 s2
                           INNER JOIN Capspay.Eo_Eor_Employee_W4_Fed w4_fed_max ON s2.eor_employee_id = w4_fed_max.eor_employee_id
                           WHERE      w4_fed_max.is_deleted = 0
                                      AND CONVERT(DATE, w4_fed_max.effective_date) <= s2.info_date
                           GROUP      BY
                            w4_fed_max.eor_employee_id) w4_effective ON eor_emp.eor_employee_id = w4_effective.eor_employee_id
          INNER JOIN      Capspay.Eo_Eor_Employee_W4_Fed w4_fed ON w4_effective.eor_employee_id = w4_fed.eor_employee_id
                                                                   AND w4_effective.max_effective_date = w4_fed.effective_date
          INNER JOIN      #temp_Symmetry sym ON sym.stateabbrev = zz.state
                                                               AND (sym.internalparmname = 'FILINGSTATUS'
                                                                     OR sym.internalparmname = 'REGULARALLOWANCES'
                                                                     OR sym.internalparmname = 'TOTALALLOWANCES'
                                                                     OR sym.internalparmname = 'DEPENDENTS') -- AL
                                                               AND sym.taxactivationdate <= zz.info_date
                                                               AND sym.taxterminationdate > zz.info_date
          LEFT OUTER JOIN #zz_ig_employee_state_w42 z2 ON z2.eor_employee_id = zz.eor_employee_id
                                                          AND z2.state = zz.state
          WHERE           eor_emp.eor_employee_id = zz.eor_employee_id
                          AND z2.eor_employee_id IS NULL
          ORDER           BY
            zz.eor_employee_id,
            zz.state,
            zz.info_date

          -------------------------------------------------------------------------------	
          INSERT #zz_ig_employee_state_w42
          SELECT *
          FROM   #zz_ig_employee_state_w4

          INSERT INTO #zz_ig_employee_state_w4
                      (eor_employee_id,
                       state,
                       info_date,
                       w4source,
                       w4_key,
                       w4_value
          --	w4_parms
          )
          SELECT          zz.eor_employee_id,
                          zz.state,
                          zz.info_date,
                          'SYMMETRY STATE' AS w4Source,
                          w4_state.description AS w4_key,
                          w4_state.defaultvalue AS w4_value
          FROM            #zz_ig_employee_states zz
          INNER JOIN      Capspay.Eo_Eor_Employee eor_emp ON eor_emp.eor_employee_id = zz.eor_employee_id
          INNER JOIN      #temp_Symmetry w4_state ON w4_state.stateabbrev = zz.state
                                                                    AND (w4_state.internalparmname = 'FILINGSTATUS'
                                                                          OR w4_state.internalparmname = 'REGULARALLOWANCES'
                                                                          OR w4_state.internalparmname = 'TOTALALLOWANCES'
                                                                          OR w4_state.internalparmname = 'BASICALLOWANCES'
                                                                          OR w4_state.internalparmname = 'PERCENTSTATE' -- AZ
                                                                          OR w4_state.internalparmname = 'DEPENDENTS') -- AL
                                                                    AND w4_state.taxactivationdate <= zz.info_date
                                                                    AND w4_state.taxterminationdate > zz.info_date
          LEFT OUTER JOIN #zz_ig_employee_state_w42 z2 ON z2.eor_employee_id = zz.eor_employee_id
                                                          AND z2.state = zz.state
          WHERE           eor_emp.eor_employee_id = zz.eor_employee_id
                          AND z2.eor_employee_id IS NULL
          ORDER           BY
            zz.eor_employee_id,
            zz.state,
            zz.info_date
      END Try

      BEGIN Catch
      END Catch
  END

GO
