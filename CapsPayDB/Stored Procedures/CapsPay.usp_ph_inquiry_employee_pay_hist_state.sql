

CREATE PROCEDURE [CapsPay].[usp_ph_inquiry_employee_pay_hist_state] @P_Eor_Employee_Id INT,
                                                                    @P_Pay_Sheet_Id    BIGINT,
                                                                    @P_All_Chk_Dates   BIT,
                                                                    @P_CheckNumber     INT,
                                                                    @P_Chk_Date_From   DATE,
                                                                    @P_Chk_Date_To     DATE,
                                                                    @P_Tax_Year        INT,
                                                                    @P_Quarter         INT-- 1 Q1, -- 2 Q2, -- 3 Q3, --4 Q4, --5 YTD
AS
    SET Nocount ON;
    SET TRANSACTION Isolation Level READ Uncommitted;

  BEGIN
      DECLARE @V_Pay_Year_Month_To INT
      DECLARE @V_Pay_Year_Month_From INT
      DECLARE @V_Pay_Period_Q INT

	  SELECT TOP 1 @P_Pay_Sheet_Id=ISNULL(@P_Pay_Sheet_Id, pay_sheet_id)
      FROM   CapsPay.Ps_Pay_Sheet
      WHERE  check_number = @P_CheckNumber
             AND is_deleted = 0 
      

	  IF OBJECT_ID('tempdb..#tmp_results') IS NOT NULL
	  DROP TABLE #tmp_results

	  IF OBJECT_ID('tempdb..#state_gross') IS NOT NULL
	  DROP TABLE #state_gross

      SET @V_Pay_Period_Q=concat(@P_Tax_Year, format(@P_Quarter, '00'))

      BEGIN Try
          IF @P_Quarter = 5
            BEGIN
                SET @V_Pay_Year_Month_To = (@P_Tax_Year * 100) + 12
                SET @V_Pay_Year_Month_From = (@P_Tax_Year * 100) + 01
            END
          ELSE
            BEGIN
                SET @V_Pay_Year_Month_To = (@P_Tax_Year * 100) + (3 * @P_Quarter)
                SET @V_Pay_Year_Month_From = @V_Pay_Year_Month_To - 2
            END

          CREATE TABLE #tmp_results
            (
               totals           VARCHAR(10),
               sutagross        DECIMAL(18, 2),
               sutawh           DECIMAL(18, 2),
               stategross       DECIMAL(18, 2),
               statewh          DECIMAL(18, 2),
               statesdigross    DECIMAL(18, 2),
               statesdiwh       DECIMAL(18, 2),
               stateothergross  DECIMAL(18, 2),
               stateotherwh     DECIMAL(18, 2),
			   pflWh			DECIMAL(18,2),
               [state]          VARCHAR(2),
               taxtype          VARCHAR(50),
               statedescription VARCHAR(255),
               statetaxtotal    DECIMAL(18, 2)
            )

          CREATE TABLE #state_gross
            (
               eoremployeeid INT,
               paysheetid    BIGINT,timecard_header_id BIGINT,
               work_state    VARCHAR(5) NULL,
			   res_state     VARCHAR(5) NULL,
               taxablewages  DECIMAL(18, 2),
			   nontaxablewages  DECIMAL(18, 2),
			   stategrosspercent DECIMAL(9,6),
			   grossExclPreTax  DECIMAL(18, 2)
            )

			IF OBJECT_ID('tempdb..#nontaxablestates') IS NOT NULL
			DROP TABLE #nontaxablestates;
			
			CREATE TABLE #nontaxablestates
			(nst VARCHAR(2) NULL);

			INSERT INTO #nontaxablestates
			        ( nst )
			VALUES  ( 'FL');
			INSERT INTO #nontaxablestates
			        ( nst )
			VALUES  ('AK'); 
			INSERT INTO #nontaxablestates
			        ( nst )
			VALUES  ('NV');
			INSERT INTO #nontaxablestates
			        ( nst )
			VALUES  ('NH');
						INSERT INTO #nontaxablestates
			        ( nst )
			VALUES  ('SD');
			INSERT INTO #nontaxablestates
			        ( nst )
			VALUES  ('TN');
			INSERT INTO #nontaxablestates
			        ( nst )
			VALUES  ('TX');
			INSERT INTO #nontaxablestates
			        ( nst )
			VALUES  ('WA');
			INSERT INTO #nontaxablestates
			        ( nst )
			VALUES  ('WY')  -- nst - varchar(2)
			          

          INSERT INTO #state_gross
          SELECT A.eoremployeeid,
                 a.paysheetid,a.timecard_header_id,
                 A.work_state,
				 NULL,
                 SUM(taxablewages) AS taxableWages,
				 SUM(A.nontaxablewages) AS taxableWages,
				 0.00,
				 0.00
          FROM   (
                 --Gross
                 SELECT     CASE
                              WHEN tcg.is_taxable = 1 THEN
                                Tcg.g_gross
                              ELSE
                                0
                            END AS taxableWages,
							CASE
                              WHEN tcg.is_taxable = 0 THEN
                                Tcg.g_gross
                              ELSE
                                0
                            END AS nontaxablewages,
                            Ps.eor_employee_id AS Eoremployeeid,
                            ps.Pay_Sheet_Id Paysheetid,
                            IIF(projloc.country!='US',addr.state,tcg.work_state) AS work_state,tcg.timecard_header_id
                 FROM       Capspay.Tc_Timecard_Gross tcg
                 INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.timecard_header_id = Tcg.timecard_header_id
                                                              AND Tch.is_deleted = 0
                 INNER JOIN Capspay.Em_Project_Employee proj_emp ON Proj_emp.project_employee_id = Tch.project_employee_id
                                                                    AND Proj_emp.is_deleted = 0
                 INNER JOIN Capspay.Em_Employee cl_emp ON Cl_emp.employee_id = Proj_emp.employee_id
                                                          AND Cl_emp.is_deleted = 0
                 INNER JOIN Capspay.Ps_Pay_Sheet ps ON Ps.pay_sheet_id = Tch.pay_sheet_id
                                                       AND Ps.is_deleted = 0
                                                       AND Ps.eor_employee_id = @P_Eor_Employee_Id
                                                       AND (@P_Pay_Sheet_Id IS NULL
                                                             OR Ps.pay_sheet_id = @P_Pay_Sheet_Id)
                 INNER JOIN Capspay.Pr_Invoice_Group ig ON Ps.invoice_group_id = Ig.invoice_group_id
                                                           AND Ig.is_checks_printed = 1
				 INNER JOIN CapsPay.Eo_Eor_Employee_Address addr ON addr.Eor_Employee_Address_Id = ps.Eor_Employee_Address_Res_Id AND addr.Is_Deleted=0
				 INNER JOIN CapsPay.cl_project_location projloc on projloc.project_location_id=ISNULL(tcg.project_location_id,tch.project_location_id) and projloc.is_deleted=0
				 LEFT JOIN #nontaxablestates nst ON nst.nst=tcg.Work_State
                 WHERE      Cl_emp.eor_employee_id = @P_Eor_Employee_Id
				 AND tcg.Is_Taxable=1
                            AND Tcg.is_deleted = 0
                            AND (@P_All_Chk_Dates = 1
                                  OR (@P_Chk_Date_From IS NULL
                                       OR Ps.pay_date BETWEEN @P_Chk_Date_From AND @P_Chk_Date_To))
                            AND (1900 > @P_Tax_Year
                                  OR @P_Tax_Year IS NULL
                                  OR (COALESCE(Ps.pay_year, 2011) = @P_Tax_Year
                                      AND (@P_Quarter = 5
                                            OR Ps.pay_period_q = @V_Pay_Period_Q)))
                 UNION ALL
                 --Expenses
                 SELECT     CASE
                              WHEN tce.is_taxable = 1 THEN
                                Tce.expense_amount
                              ELSE
                                0
                            END AS taxableWages,
							CASE
                              WHEN tce.is_taxable = 0 THEN
                                tce.expense_amount
                              ELSE
                                0
                            END AS nontaxablewages,
                            Ps.eor_employee_id AS Eoremployeeid,
                            ps.Pay_Sheet_Id Paysheetid,
                            IIF(projloc.country!='US',addr.state,tce.work_state) AS work_state,tce.timecard_header_id
                 FROM       Capspay.Tc_Expense Tce
                 INNER JOIN Capspay.Tc_Timecard_Header Tch ON Tch.timecard_header_id = Tce.timecard_header_id
                                                              AND Tch.is_deleted = 0
                                                              AND Tch.timecard_type_id != 5
                 INNER JOIN Capspay.Em_Project_Employee Proj_emp ON Proj_emp.project_employee_id = Tch.project_employee_id
                                                                    AND Proj_emp.is_deleted = 0
                 INNER JOIN Capspay.Em_Employee Cl_emp ON Cl_emp.employee_id = Proj_emp.employee_id
                                                          AND Cl_emp.is_deleted = 0
                 INNER JOIN Capspay.Ps_Pay_Sheet Ps ON Ps.pay_sheet_id = Tch.pay_sheet_id
                                                       AND Ps.is_deleted = 0
                                                       AND Ps.eor_employee_id = @P_Eor_Employee_Id
                                                       AND (@P_Pay_Sheet_Id IS NULL
                                                             OR Ps.pay_sheet_id = @P_Pay_Sheet_Id)
                 INNER JOIN Capspay.Pr_Invoice_Group Ig ON Ps.invoice_group_id = Ig.invoice_group_id
                                                           AND Ig.is_checks_printed = 1
                 INNER JOIN Capspay.As_Expense_Definition Exp_def ON Exp_def.expense_definition_id = Tce.expense_definition_id
                                                                     AND Exp_def.is_deleted = 0
				 INNER JOIN CapsPay.Eo_Eor_Employee_Address addr ON addr.Eor_Employee_Address_Id = ps.Eor_Employee_Address_Res_Id AND addr.Is_Deleted=0
				 LEFT JOIN CapsPay.cl_project_location projloc on projloc.project_location_id=coalesce(Tce.project_location_id,tch.project_location_id) and projloc.is_deleted=0
				 LEFT JOIN #nontaxablestates nst ON nst.nst=Tce.Work_State
                 WHERE      Cl_emp.eor_employee_id = @P_Eor_Employee_Id
				 AND Tce.Is_Taxable=1
                            AND Tce.is_deleted = 0
                            AND (@P_All_Chk_Dates = 1
                                  OR (@P_Chk_Date_From IS NULL
                                       OR Ps.pay_date BETWEEN @P_Chk_Date_From AND @P_Chk_Date_To))
                            AND (1900 > @P_Tax_Year
                                  OR @P_Tax_Year IS NULL
                                  OR (COALESCE(Ps.pay_year, 2011) = @P_Tax_Year
                                      AND (@P_Quarter = 5
                                            OR Ps.pay_period_q = @V_Pay_Period_Q)))
                  UNION ALL
                  --Other Pay
                  SELECT     CASE
                               WHEN tco.is_taxable = 1  THEN
                                 Tco.other_pay_total_gross
                               ELSE
                                 0
                             END AS taxableWages,
							CASE
                              WHEN tco.is_taxable = 0 THEN
                                tco.other_pay_total_gross
                              ELSE
                                0
                            END AS nontaxablewages,
                             Ps.eor_employee_id AS Eoremployeeid,
                             ps.Pay_Sheet_Id Paysheetid,
                             IIF(projloc.country!='US',addr.state,tco.work_state) AS work_state,tco.timecard_header_id
                  FROM       Capspay.Tc_Other_Pay tco
                  INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.timecard_header_id = Tco.timecard_header_id
                                                               AND Tch.is_deleted = 0
                                                               AND Tch.timecard_type_id != 5
                  INNER JOIN Capspay.Em_Project_Employee proj_emp ON Proj_emp.project_employee_id = Tch.project_employee_id
                                                                     AND Proj_emp.is_deleted = 0
                  INNER JOIN Capspay.Em_Employee cl_emp ON Cl_emp.employee_id = Proj_emp.employee_id
                                                           AND Cl_emp.is_deleted = 0
                  INNER JOIN Capspay.Ps_Pay_Sheet ps ON Ps.pay_sheet_id = Tch.pay_sheet_id
                                                        AND Ps.is_deleted = 0
                                                        AND Ps.eor_employee_id = @P_Eor_Employee_Id
                                                        AND (@P_Pay_Sheet_Id IS NULL
                                                              OR Ps.pay_sheet_id = @P_Pay_Sheet_Id)
                  INNER JOIN Capspay.Pr_Invoice_Group ig ON Ps.invoice_group_id = Ig.invoice_group_id
                                                            AND Ig.is_checks_printed = 1
                  INNER JOIN Capspay.As_Other_Pay_Definition other_pay_def ON Other_pay_def.other_pay_definition_id = Tco.other_pay_definition_id
                                                                              AND Other_pay_def.is_deleted = 0
				 INNER JOIN CapsPay.Eo_Eor_Employee_Address addr ON addr.Eor_Employee_Address_Id = ps.Eor_Employee_Address_Res_Id AND addr.Is_Deleted=0
				 LEFT JOIN CapsPay.cl_project_location projloc on projloc.project_location_id=tch.project_location_id and projloc.is_deleted=0
				 LEFT JOIN #nontaxablestates nst ON nst.nst=tco.Work_State
                  WHERE      Cl_emp.eor_employee_id = @P_Eor_Employee_Id
				  AND tco.Is_Taxable=1
                             AND Tco.is_deleted = 0
                             AND (@P_All_Chk_Dates = 1
                                   OR (@P_Chk_Date_From IS NULL
                                        OR Ps.pay_date BETWEEN @P_Chk_Date_From AND @P_Chk_Date_To))
                             AND (1900 > @P_Tax_Year
                                   OR @P_Tax_Year IS NULL
                                   OR (COALESCE(Ps.pay_year, 2011) = @P_Tax_Year
                                       AND (@P_Quarter = 5
                                             OR Ps.pay_period_q = @V_Pay_Period_Q)))) AS A
          GROUP  BY
            A.eoremployeeid,
            a.paysheetid,a.Timecard_Header_Id,
            A.work_state

			UPDATE sg SET sg.res_state=addr.state
			FROM #state_gross sg
			JOIN CapsPay.Ps_Pay_Sheet ps ON sg.paysheetid=ps.Pay_Sheet_Id AND ps.Is_Deleted=0
			JOIN CapsPay.Eo_Eor_Employee_Address addr ON addr.Eor_Employee_Address_Id = ps.Eor_Employee_Address_Res_Id

			UPDATE sg SET sg.stategrosspercent=ISNULL(iif (ISNULL(paygross.totalwages, 0.00) = 0, 0, sg.taxablewages/paygross.totalwages),0.00)
			FROM #state_gross sg
			INNER JOIN (
			SELECT paysheetid,SUM(ISNULL(taxablewages,0)+ISNULL(nontaxablewages,0)) AS totalwages
			FROM #state_gross
			WHERE work_state NOT IN (SELECT * FROM #nontaxablestates)
			AND work_state != (CASE WHEN work_state='DC' AND res_state!='DC' THEN 'DC' ELSE '' END)
			GROUP BY paysheetid) AS paygross ON paygross.paysheetid = sg.paysheetid
			WHERE sg.work_state NOT IN (SELECT * FROM #nontaxablestates)
			AND sg.work_state != (CASE WHEN sg.work_state='DC' AND sg.res_state!='DC' THEN 'DC' ELSE '' END)

			
			IF OBJECT_ID('tempdb..#pre_ded_details') IS NOT NULL
			DROP TABLE #pre_ded_details;

			SELECT DISTINCT tcded.Timecard_Deduction_Id,tcded.Amount,tcded.Timecard_Header_Id
			INTO #pre_ded_details
			FROM #state_gross tcg
			JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tcg.timecard_header_id AND tch.Is_Deleted=0
			JOIN CapsPay.Tc_Timecard_Deduction tcded ON tcded.Timecard_Header_Id = tch.Timecard_Header_Id AND tcded.Is_Deleted=0
			JOIN CapsPay.Pr_Deduction_Type dedtype ON dedtype.Deduction_Type_Id = tcded.Deduction_Type_Id AND dedtype.Is_Deleted=0
			JOIN CapsPay.Pr_Deduction_Class dedclass ON dedclass.Deduction_Class_Id = dedtype.Deduction_Class_Id AND dedclass.Is_Deleted=0
			WHERE dedclass.Symmetry_Tax_Id>0
			
			UPDATE sg SET sg.grossExclPreTax=IIF(ISNULL(pd.Amount,0)!=0,sg.taxablewages-(pd.Amount*sg.stategrosspercent),sg.taxablewages)
			FROM #state_gross sg
			LEFT JOIN (SELECT pd.Timecard_Header_Id,SUM(pd.Amount) AS Amount
			FROM #pre_ded_details pd
			GROUP BY pd.Timecard_Header_Id) AS pd ON pd.Timecard_Header_Id = sg.timecard_header_id
			AND sg.work_state NOT IN (SELECT * FROM #nontaxablestates)

			UPDATE sg SET sg.res_state=addr.state
			FROM #state_gross sg
			JOIN CapsPay.Ps_Pay_Sheet ps ON sg.paysheetid=ps.Pay_Sheet_Id AND ps.Is_Deleted=0
			JOIN CapsPay.Eo_Eor_Employee_Address addr ON addr.Eor_Employee_Address_Id = ps.Eor_Employee_Address_Res_Id

          INSERT INTO #tmp_results
          SELECT *,
                 isnull(statewh, 0) + isnull(statesdiwh, 0)
                 + isnull(stateotherwh, 0)+ISNULL(pflWh,0) AS stateTaxTotal
          FROM   (SELECT     'Totals' AS Totals,
                             SUM(CASE
                                   WHEN tax_type.is_employer = 1
                                        AND eor_tax.amount != 0
                                        AND tax_type.tax_type LIKE '%-ER_SUTA-%' THEN
                                     eor_tax.amount_calculated_on
                                   ELSE
                                     0
                                 END) AS sutaTaxableGross,
                             SUM(CASE
                                   WHEN tax_type.is_employer = 1
                                        AND tax_type.tax_type LIKE '%-ER_SUTA%' THEN
                                     eor_tax.amount
                                   ELSE
                                     0
                                 END) AS sutaWh,
                             SUM(CASE
                                   WHEN eor_tax.is_courtesy_tax = 1
                                        AND tax_type.state = sg.work_state THEN
                                     sg.grossExclPreTax
                                   WHEN eor_tax.is_courtesy_tax = 1
                                        AND tax_type.state != isnull(sg.work_state, '') THEN
                                     0
                                   WHEN tax_type.is_employer = 0
                                        AND tax_type.tax_type LIKE '%-SIT-%' THEN
                                     eor_tax.amount_calculated_on
                                   ELSE
                                     0
                                 END) AS stateTaxableGross,
                             SUM(CASE
                                   WHEN tax_type.is_employer = 0
                                        AND tax_type.tax_type LIKE '%-SIT-%' THEN
                                     eor_tax.amount
                                   ELSE
                                     0
                                 END) AS stateWh,
                             SUM(CASE
                                   WHEN tax_type.is_employer = 0
                                        AND tax_type.tax_type LIKE '%-SDI-%' THEN
                                     eor_tax.amount_calculated_on
                                   ELSE
                                     0
                                 END) AS stateSDIGross,
                             SUM(CASE
                                   WHEN tax_type.is_employer = 0
                                        AND tax_type.tax_type LIKE '%-SDI-%' THEN
                                     eor_tax.amount
                                   ELSE
                                     0
                                 END) AS stateSDIWh,
                             SUM(CASE
                                   WHEN tax_type.is_employer = 0
                                        AND tax_type.tax_type NOT LIKE '%-SIT-%'
                                        AND tax_type.tax_type NOT LIKE '%-SDI-%' THEN
                                     eor_tax.amount_calculated_on
                                   ELSE
                                     0
                                 END) AS stateOtherTaxableGross,
                             SUM(CASE
                                   WHEN tax_type.is_employer = 0
                                        AND tax_type.tax_type NOT LIKE '%-SIT-%'
                                        AND tax_type.tax_type NOT LIKE '%-SDI-%'
										AND tax_type.tax_type NOT LIKE '%-FLI-%' THEN
                                     eor_tax.amount
                                   ELSE
                                     0
                                 END) AS stateOtherWh,
                             SUM(CASE
                                   WHEN tax_type.is_employer = 0
                                        AND tax_type.tax_type LIKE '%-FLI-%' THEN
                                     eor_tax.amount
                                   ELSE
                                     0
                                 END) AS pflWh,
                             tax_type.[state] AS [state],
                             MAX(tax_type.tax_type) AS taxType,
                             MAX(tax_type.[description]) AS stateDescription
                  FROM       Capspay.Ps_Eor_Tax eor_tax
                  INNER JOIN Capspay.Pr_Tax_Type tax_type ON eor_tax.tax_type_id = tax_type.tax_type_id
                                                             AND tax_type.is_state = 1
                                                             AND tax_type.is_deleted = 0
                                                             AND (1900 > @P_Tax_Year
                                                                   OR @P_Tax_Year IS NULL
                                                                   OR (eor_tax.pay_year_month BETWEEN @V_Pay_Year_Month_From AND @V_Pay_Year_Month_To))
                  INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = eor_tax.timecard_header_id
                                                               AND tch.is_deleted = 0
                  INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                        AND (@P_Eor_Employee_Id IS NULL
                                                              OR ps.eor_employee_id = @P_Eor_Employee_Id)
                                                        AND ps.is_deleted = 0
                                                        AND (@P_Pay_Sheet_Id IS NULL
                                                              OR ps.pay_sheet_id = @P_Pay_Sheet_Id)
                  INNER JOIN Capspay.Pr_Invoice_Group ig ON ps.invoice_group_id = ig.invoice_group_id
                                                            AND ig.is_checks_printed = 1
                  LEFT JOIN  #state_gross sg ON tax_type.state = sg.work_state
                                                AND sg.eoremployeeid = ps.eor_employee_id
												AND tch.timecard_header_id=sg.timecard_header_id
                                                AND (sg.paysheetid = ps.pay_sheet_id)
                  WHERE      eor_tax.is_deleted = 0
                             AND (@P_All_Chk_Dates = 1
                                   OR (ps.pay_date BETWEEN @P_Chk_Date_From AND @P_Chk_Date_To))
                             AND (@P_CheckNumber IS NULL
                                   OR ps.check_number = @P_CheckNumber)
                  
                  GROUP      BY
                    tax_type.[state]
                  UNION ALL
                  SELECT 'Totals' AS Totals,
                         0 AS sutaTaxableGross,
                         0 AS sutaWh,
                         SUM(sg.taxablewages) AS stateTaxableGross,
                         0 AS stateWh,
                         0 AS stateSDIGross,
                         0 AS stateSDIWh,
                         0 AS stateOtherTaxableGross,
                         0 AS stateOtherWh,
						 0 AS pflWh,
                         sg.work_state AS [state],
                         '' AS taxType,
                         '' AS stateDescription
                  FROM   #state_gross sg
                  WHERE  sg.work_state IN ('FL', 'AK', 'NV', 'NH',
                                           'SD', 'TN', 'TX', 'WA', 'WY')
                  GROUP  BY
                    sg.work_state
                  UNION ALL
                  SELECT     'Totals' AS Totals,
                             SUM(CASE
                                   WHEN tax_type.is_employer = 1
                                        AND eor_tax.amount != 0
                                        AND tax_type.tax_type LIKE '%-ER_SUTA-%' THEN
                                     eor_tax.amount_calculated_on
                                   ELSE
                                     0
                                 END) AS sutaTaxableGross,
                             SUM(CASE
                                   WHEN tax_type.is_employer = 1
                                        AND tax_type.tax_type LIKE '%-ER_SUTA%' THEN
                                     eor_tax.amount
                                   ELSE
                                     0
                                 END) AS sutaWh,
                             SUM(CASE
                                   WHEN tax_type.is_employer = 0
                                        AND tax_type.tax_type LIKE '%-SIT-%' THEN
                                     eor_tax.amount_calculated_on
                                   ELSE
                                     0
                                 END) AS stateTaxableGross,
                             SUM(CASE
                                   WHEN tax_type.is_employer = 0
                                        AND tax_type.tax_type LIKE '%-SIT-%' THEN
                                     eor_tax.amount
                                   ELSE
                                     0
                                 END) AS stateWh,
                             SUM(CASE
                                   WHEN tax_type.is_employer = 0
                                        AND tax_type.tax_type LIKE '%-SDI-%' THEN
                                     eor_tax.amount_calculated_on
                                   ELSE
                                     0
                                 END) AS stateSDIGross,
                             SUM(CASE
                                   WHEN tax_type.is_employer = 0
                                        AND tax_type.tax_type LIKE '%-SDI-%' THEN
                                     eor_tax.amount
                                   ELSE
                                     0
                                 END) AS stateSDIWh,
                             SUM(CASE
                                   WHEN tax_type.is_employer = 0
                                        AND tax_type.tax_type NOT LIKE '%-SIT-%'
                                        AND tax_type.tax_type NOT LIKE '%-SDI-%' THEN
                                     eor_tax.amount_calculated_on
                                   ELSE
                                     0
                                 END) AS stateOtherTaxableGross,
                             SUM(CASE
                                   WHEN tax_type.is_employer = 0
                                        AND tax_type.tax_type NOT LIKE '%-SIT-%'
                                        AND tax_type.tax_type NOT LIKE '%-SDI-%' THEN
                                     eor_tax.amount
                                   ELSE
                                     0
                                 END) AS stateOtherWh,
								 0 AS pflWh,
                             'WA' AS [state],
                             MAX(tax_type.tax_type) AS taxType,
                             MAX(tax_type.[description]) AS stateDescription
                  FROM       Capspay.Ps_Eor_Tax eor_tax
                  INNER JOIN Capspay.Pr_Tax_Type tax_type ON eor_tax.tax_type_id = tax_type.tax_type_id
                                                             --AND tax_type.is_state = 1
                                                             AND tax_type.is_deleted = 0
                                                             AND (1900 > @P_Tax_Year
                                                                   OR @P_Tax_Year IS NULL
                                                                   OR (eor_tax.pay_year_month BETWEEN @V_Pay_Year_Month_From AND @V_Pay_Year_Month_To))
                  INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = eor_tax.timecard_header_id
                                                               AND tch.is_deleted = 0
                  INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                        AND (@P_Eor_Employee_Id IS NULL
                                                              OR ps.eor_employee_id = @P_Eor_Employee_Id)
                                                        AND ps.is_deleted = 0
                                                        AND (@P_Pay_Sheet_Id IS NULL
                                                              OR ps.pay_sheet_id = @P_Pay_Sheet_Id)
                  INNER JOIN Capspay.Pr_Invoice_Group ig ON ps.invoice_group_id = ig.invoice_group_id
                                                            AND ig.is_checks_printed = 1
                  WHERE      eor_tax.is_deleted = 0
                             AND tax_type.description = 'Washington Industrial Insurance'
                             AND (@P_All_Chk_Dates = 1
                                   OR (ps.pay_date BETWEEN @P_Chk_Date_From AND @P_Chk_Date_To))
                             AND (@P_CheckNumber IS NULL
                                   OR ps.check_number = @P_CheckNumber)
                  GROUP      BY
                    tax_type.[state]) AS a

          SELECT SUM(sutagross) AS sutaTaxableGross,
                 SUM(sutawh) AS sutaWh,
                 SUM(stategross) AS stateTaxableGross,
                 SUM(statewh) AS stateWh,
                 SUM(statesdigross) AS stateSDIGross,
                 SUM(statesdiwh) AS stateSDIWh,
                 SUM(stateothergross) AS stateOtherTaxableGross,
                 SUM(stateotherwh) AS stateOtherWh,
				 SUM(pflWh) AS pflWh,
                 SUM(statetaxtotal) AS stateTaxTotal,
                 [state],
                 MAX(taxtype) AS taxtype,
                 MAX(statedescription) AS statedescription
          FROM   #tmp_results
          GROUP  BY
            Grouping Sets(([state]), (totals))
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END