SET QUOTED_IDENTIFIER ON

GO

SET ANSI_NULLS ON

GO

CREATE PROCEDURE [CapsPay].[usp_gtn_get_state_withholding_certificate_by_state_list](@P_Invoice_Group_Id		BIGINT ,
                                                                                     @P_State           VARCHAR(2),
                                                                                     @P_Effective_Date  DATE)
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      DECLARE @V_Parm_Rows INT=0

      BEGIN TRY
          IF @P_Invoice_Group_Id IS NULL
              OR @P_Effective_Date IS NULL
            RETURN;

		IF OBJECT_ID('tempdb..#emp_fed_id') IS NOT NULL
		DROP TABLE #emp_fed_id

		CREATE TABLE #emp_fed_id
		(Eor_Employee_W4_Fed_Id BIGINT,
		 Eor_Employee_Id BIGINT,
		 Effective_Date VARCHAR(30));

		INSERT INTO #emp_fed_id(Eor_Employee_W4_Fed_Id,Eor_Employee_Id,Effective_Date)
		EXEC CapsPay.usp_eor_employee_w4_fed_details @P_Invoice_Group_Id,NULL,NULL,@P_Effective_Date;
		
		DROP TABLE IF EXISTS #empList;
		 SELECT DISTINCT ps.eor_employee_id
		 Into #empList
		 From CapsPay.Ps_Pay_Sheet ps
		 Where ps.Invoice_Group_Id = @P_Invoice_Group_Id
		 AND ps.is_deleted=0;

		 Create Index IX_#empList_eor_employee_id on #empList (eor_employee_id)

          IF OBJECT_ID('tempdb..#tmp_state_parms') IS NOT NULL
            DROP TABLE #tmp_state_parms;

		;WITH maxStateW4List
		AS
		(SELECT empList.Eor_Employee_Id as eorEmployeeId, w4_state2.[State], max(w4_state2.Effective_date) as Effective_date
		 FROM   #emplist empList
		 INNER JOIN Capspay.Eo_Eor_Employee_W4_State w4_state2
		 ON empList.Eor_Employee_Id=w4_state2.Eor_Employee_Id
		 LEFT JOIN CapsPay.Eo_Eor_Employee_W4_State exemptexpiry
			ON exemptexpiry.Eor_Employee_Id = w4_state2.Eor_Employee_Id
			AND exemptexpiry.State=w4_state2.State
			AND exemptexpiry.Internal_Param_Name='EXEMPTEXPIRY'
			AND exemptexpiry.Is_Deleted=0
		 WHERE  (@P_State is null or W4_state2.[state] = @P_State)
		         AND CAST(W4_state2.effective_date AS DATE) <= @P_Effective_Date
		         AND W4_state2.is_deleted = 0
				 AND CASE WHEN w4_state2.Internal_Param_Name='EXEMPT' AND w4_state2.Value='true'
				 AND exemptexpiry.Eor_Employee_W4_State_Id IS NOT NULL
						THEN CONVERT(DATE,ISNULL(exemptexpiry.Value,''))
						ELSE DATEADD(DAY,1,@P_Effective_Date) END >@P_Effective_Date
		 Group By empList.Eor_Employee_Id, w4_state2.[State])
		 
		  SELECT     DISTINCT W4_state.[state] AS [state],
                     Tax_states.state_num AS Statenum,
                     W4_state.internal_param_name AS Internalparmname,
                     CASE WHEN W4_state.internal_param_name='Exempt'
					  AND W4_state.Value='true'
					 AND ISNULL(exemptexpiry.Value,'')='' THEN 'true'
					 WHEN W4_state.internal_param_name='Exempt'
					 AND W4_state.Value='true'
					 AND TRY_CONVERT(DATE,exemptexpiry.Value)<CONVERT(DATE,GETDATE()) THEN 'false'
					 ELSE W4_state.Value END AS Parmvalue,
                     W4_state.effective_date AS Statew4effectivedate,
                     'EOR STATE' AS W4source,
					 sym.uTaxID AS uTaxId,
					 empList.Eor_Employee_Id as eorEmployeeId
          INTO       #tmp_state_parms
          FROM       #empList empList
		  INNER JOIN Capspay.Eo_Eor_Employee eor_emp on empList.eor_employee_id=eor_emp.eor_employee_id and eor_emp.Is_Deleted=0
          INNER JOIN Capspay.Eo_Eor_Employee_W4_State w4_state ON Eor_emp.eor_employee_id = W4_state.eor_employee_id
                                                                  AND (@P_State is null or W4_state.[state] = @P_State)
                                                                  AND CAST(W4_state.effective_date AS DATE) <= @P_Effective_Date
                                                                  AND W4_state.is_deleted = 0
		 LEFT JOIN CapsPay.Eo_Eor_Employee_W4_State exemptexpiry ON exemptexpiry.Eor_Employee_Id = w4_state.Eor_Employee_Id
																  AND exemptexpiry.State=w4_state.State
																  AND exemptexpiry.Internal_Param_Name='EXEMPTEXPIRY'
																  AND exemptexpiry.Effective_Date = w4_state.Effective_Date
																  AND exemptexpiry.Is_Deleted=0
																  --AND CASE WHEN w4_state.Internal_Param_Name='EXEMPT' AND w4_state.Value='true'
																  --AND exemptexpiry.Eor_Employee_W4_State_Id IS NOT NULL
																		--THEN CONVERT(DATE,ISNULL(exemptexpiry.Value,''))
																		--ELSE DATEADD(DAY,1,@P_Effective_Date) END >@P_Effective_Date
          INNER JOIN Capspay.Pr_Tax_States tax_states ON W4_state.[state] = Tax_states.state_code
		  INNER JOIN CapsPay.Symmetry_Taxes_State_Parms sym ON sym.internalparmname = IIF(w4_state.Internal_Param_Name='SUPPLEMENTALTYPE','SUPPLEMENTAL',w4_state.Internal_Param_Name)
																and w4_state.[state]=sym.stateabbrev
																AND (@P_State is null or sym.stateabbrev = @P_State)
          JOIN maxStateW4List on maxStateW4List.eorEmployeeId=empList.Eor_Employee_Id
		  and maxStateW4List.[state]=w4_state.[State] and maxStateW4List.effective_date=w4_state.Effective_Date
		  --Where (w4_state.Eor_Employee_W4_State_Id is null or (maxStateW4List.eorEmployeeId is not null and w4_state.Eor_Employee_W4_State_Id is not null))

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
                           'EOR FEDERAL' AS W4source,
						   sym.uTaxID AS uTaxId,
						   empList.Eor_Employee_Id as eorEmployeeId
                INTO       #tmp_state_parms1
                FROM       #empList empList
				INNER JOIN Capspay.Eo_Eor_Employee eor_emp on empList.eor_employee_id=eor_emp.eor_employee_id and eor_emp.is_deleted=0
                INNER JOIN Capspay.Pr_Tax_States tax_states ON (@P_State is null or Tax_states.state_code = @P_State)
                                                               AND Tax_states.is_default_fed_w4 = 1
				INNER JOIN Capspay.Eo_Eor_Employee_W4_Fed w4_fed ON Eor_emp.eor_employee_id = W4_fed.eor_employee_id
                                                                    AND CAST(W4_fed.effective_date AS DATE) <= @P_Effective_Date
                                                                    AND W4_fed.is_deleted = 0
                INNER JOIN CapsPay.Symmetry_Taxes_State_Parms sym ON (@P_State is null or Sym.stateabbrev = @P_State)
				and sym.stateabbrev= tax_states.State_Code
                                                                AND (Sym.internalparmname = 'FILINGSTATUS'
                                                                      OR Sym.internalparmname = 'REGULARALLOWANCES'
                                                                      OR Sym.internalparmname = 'TOTALALLOWANCES'
                                                                      OR Sym.internalparmname = 'EXEMPT'
                                                                      OR Sym.internalparmname = 'DEPENDENTS') -- AL
                                                                AND Sym.taxactivationdate <= @P_Effective_Date
                                                                AND Sym.taxterminationdate > @P_Effective_Date
				WHERE      W4_fed.eor_employee_w4_fed_id in (SELECT Eor_Employee_W4_Fed_Id FROM #emp_fed_id)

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
                                   WHEN W4_state.taxactivationdate = '1900-01-01' THEN
                                     '2000-01-01'
                                   ELSE
                                     W4_state.taxactivationdate
                                 END AS Statew4effectivedate,
                                 'SYMMETRY STATE' AS W4source,
								 w4_state.uTaxID AS uTaxId,
								 empList.Eor_Employee_Id as eorEmployeeId
                      INTO       #tmp_state_parms2
                      FROM       #empList empList
					  INNER JOIN Capspay.Eo_Eor_Employee eor_emp on empList.eor_employee_id=eor_emp.eor_employee_id and eor_emp.is_deleted=0
                      INNER JOIN Capspay.Pr_Tax_States tax_states ON (@P_State is null or Tax_states.state_code = @P_State)
                      INNER JOIN CapsPay.Symmetry_Taxes_State_Parms w4_state ON (@P_State is null or W4_state.stateabbrev = @P_State)
					  AND w4_state.stateabbrev=tax_states.state_code
                                                                           AND W4_state.taxactivationdate <= @P_Effective_Date
                                                                           AND W4_state.taxterminationdate > @P_Effective_Date

                      --  return rows
                      SELECT *
                      FROM   #tmp_state_parms2
					  Order By eorEmployeeId,state,Internalparmname
                  END
                ELSE
                  BEGIN
                      --  return rows
                      SELECT *
                      FROM   #tmp_state_parms1
					  Order By eorEmployeeId,state,Internalparmname
                  END
            END
          ELSE
            BEGIN
                --  return rows
                SELECT *
                FROM   #tmp_state_parms
				Order By eorEmployeeId,state,Internalparmname
            END
			
      END TRY

      BEGIN CATCH
          THROW;
      END CATCH
  END
GO