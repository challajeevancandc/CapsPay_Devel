DECLARE @ssn VARCHAR(20)

--SET @ssn='548686277'

DROP TABLE IF EXISTS #hasnoswtstates
SELECT State_Num,State_Code,State_Name
INTO #hasnoswtstates
FROM CapsPay.Pr_Tax_States
WHERE State_Num IN (02,12,32,33,46,47,48,53,56)


DROP TABLE IF EXISTS #employees;
SELECT ps.Ssn,ps.First_Name,ps.Last_Name,ps.Eor_Employee_Id,ps.Check_Number,ps.Pay_Date,ps.Pay_Sheet_Id,ps.Invoice_Group_Id
INTO #employees
FROM CapsPay.Ps_Pay_Sheet ps
JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted=0
WHERE ps.Is_Deleted=0 AND ps.Employee_Type_Id!=2
AND YEAR(ps.Pay_Date)=2024 AND ps.Check_Number IS NOT NULL
AND ig.Is_Sent_To_Accounting=1
AND (@ssn IS NULL OR ps.Ssn=@ssn)
CREATE INDEX ixemp ON #employees(Check_Number,Ssn,Pay_Sheet_Id)


DROP TABLE IF EXISTS #tch
SELECT tch.Timecard_Header_Id,emp.Check_Number,emp.Ssn,emp.Pay_Sheet_Id
INTO #tch
FROM #employees emp
JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = emp.Pay_Sheet_Id AND tch.Is_Deleted=0

CREATE INDEX ixtch ON #tch(Timecard_Header_Id,Check_Number,Pay_Sheet_Id)


DROP TABLE IF EXISTS #gross
CREATE TABLE #gross(timecard_header_id bigint, pay_sheet_id BIGINT,work_state VARCHAR(20),res_state VARCHAR(20), gross DECIMAL(36,2),check_number BIGINT,is_non_taxable_state BIT,is_foreign_resident BIT,is_foreign_work_location BIT)


DROP TABLE IF EXISTS #gross_details
CREATE TABLE #gross_details(timecard_header_id bigint, pay_sheet_id BIGINT,work_state VARCHAR(20),res_state VARCHAR(20), gross DECIMAL(36,2),check_number BIGINT,is_non_taxable_state BIT,is_foreign_resident BIT,is_foreign_work_location BIT)

DROP TABLE IF EXISTS #gross_aggregated
CREATE TABLE #gross_aggregated(timecard_header_id bigint, pay_sheet_id BIGINT,work_state VARCHAR(20),res_state VARCHAR(20), gross DECIMAL(36,2),check_number BIGINT,is_non_taxable_state BIT)

INSERT INTO #gross_details
    (
        timecard_header_id,
        pay_sheet_id,
		work_state,
		res_state,
        gross,
		check_number,
		is_non_taxable_state,
		is_foreign_resident,
		is_foreign_work_location
    )
SELECT t.Timecard_Header_Id,t.Pay_Sheet_Id,tcg.Work_State,addr.State, tcg.G_Gross AS gross,t.Check_Number,CASE WHEN nontaxstate.State_Code IS NOT NULL THEN 1 ELSE 0 END,CASE WHEN addr.Country!='US' THEN 1 ELSE 0 END,
CASE WHEN projloc.Country!='US' THEN 1 ELSE 0 END
FROM #tch t
JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.Timecard_Header_Id = t.Timecard_Header_Id AND tcg.Is_Deleted=0
JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = t.Pay_Sheet_Id AND ps.Is_Deleted=0
JOIN CapsPay.Eo_Eor_Employee_Address addr ON addr.Eor_Employee_Address_Id = ps.Eor_Employee_Address_Res_Id
LEFT JOIN #hasnoswtstates nontaxstate ON nontaxstate.State_Code=tcg.Work_State
JOIN CapsPay.Cl_Project_Location projloc ON projloc.Project_Location_Id = tcg.Project_Location_Id AND projloc.Is_Deleted=0
WHERE tcg.Is_Taxable=1 


INSERT INTO #gross_details
    (
        timecard_header_id,
        pay_sheet_id,
		work_state,
		res_state,
        gross,
		check_number,
		is_non_taxable_state,
		is_foreign_resident,
		is_foreign_work_location
    )
SELECT t.Timecard_Header_Id,t.Pay_Sheet_Id,tcg.Work_State,addr.State, tcg.Expense_Amount AS gross,t.Check_Number,CASE WHEN nontaxstate.State_Code IS NOT NULL THEN 1 ELSE 0 END,CASE WHEN addr.Country!='US' THEN 1 ELSE 0 END,
CASE WHEN projloc.Country!='US' THEN 1 ELSE 0 END
FROM #tch t
JOIN CapsPay.Tc_Expense tcg ON tcg.Timecard_Header_Id = t.Timecard_Header_Id AND tcg.Is_Deleted=0
JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = t.Pay_Sheet_Id AND ps.Is_Deleted=0
JOIN CapsPay.Eo_Eor_Employee_Address addr ON addr.Eor_Employee_Address_Id = ps.Eor_Employee_Address_Res_Id
LEFT JOIN #hasnoswtstates nontaxstate ON nontaxstate.State_Code=tcg.Work_State
JOIN CapsPay.Cl_Project_Location projloc ON projloc.Project_Location_Id = tcg.Project_Location_Id AND projloc.Is_Deleted=0
WHERE tcg.Is_Taxable=1

INSERT INTO #gross_details
    (
        timecard_header_id,
        pay_sheet_id,
		work_state,
		res_state,
        gross,
		check_number,
		is_non_taxable_state,
		is_foreign_resident,
		is_foreign_work_location
    )
SELECT t.Timecard_Header_Id,t.Pay_Sheet_Id,tcg.Work_State,addr.State, tcg.Other_Pay_Total_Gross AS gross,t.Check_Number,CASE WHEN nontaxstate.State_Code IS NOT NULL THEN 1 ELSE 0 END,CASE WHEN addr.Country!='US' THEN 1 ELSE 0 END,
CASE WHEN projloc.Country!='US' THEN 1 ELSE 0 END
FROM #tch t
JOIN CapsPay.Tc_Other_Pay tcg ON tcg.Timecard_Header_Id = t.Timecard_Header_Id AND tcg.Is_Deleted=0
JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = t.Pay_Sheet_Id AND ps.Is_Deleted=0
JOIN CapsPay.Eo_Eor_Employee_Address addr ON addr.Eor_Employee_Address_Id = ps.Eor_Employee_Address_Res_Id
LEFT JOIN #hasnoswtstates nontaxstate ON nontaxstate.State_Code=tcg.Work_State
JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id AND tch.Is_Deleted=0
JOIN CapsPay.Cl_Project_Location projloc ON projloc.Location_Id = tch.Project_Location_Id AND projloc.Is_Deleted=0
WHERE tcg.Is_Taxable=1


CREATE INDEX ixgross ON #gross_details(timecard_header_id,pay_sheet_id) INCLUDE(gross)
CREATE INDEX ixgrossstate ON #gross_details(timecard_header_id,pay_sheet_id,work_state) INCLUDE(gross)

INSERT INTO #gross
    (
        timecard_header_id,
        pay_sheet_id,
        work_state,
		res_state,
        gross,check_number,
		is_non_taxable_state,
		is_foreign_resident,
		is_foreign_work_location
    )
SELECT timecard_header_id,pay_sheet_id,work_state,res_state,SUM(gross) AS gross,check_number,is_non_taxable_state,is_foreign_resident,is_foreign_work_location
FROM #gross_details
GROUP BY timecard_header_id,pay_sheet_id,work_state,check_number,res_state,is_non_taxable_state,is_foreign_resident,is_foreign_work_location

CREATE INDEX ixgross ON #gross(timecard_header_id,pay_sheet_id) INCLUDE(gross)
CREATE INDEX ixgrossstate ON #gross(timecard_header_id,pay_sheet_id,work_state) INCLUDE(gross)


INSERT INTO #gross_aggregated
    (
        timecard_header_id,
        pay_sheet_id,
        work_state,
        res_state,
        gross,
        check_number,
		is_non_taxable_state
    )
SELECT timecard_header_id,
       pay_sheet_id,
       CASE WHEN is_foreign_work_location=1 THEN res_state ELSE work_state END AS work_state,
       res_state,
       SUM(gross) AS gross,
       check_number,
	   is_non_taxable_state
FROM #gross
GROUP BY timecard_header_id,
       pay_sheet_id,
       CASE WHEN is_foreign_work_location=1 THEN res_state ELSE work_state END,
       res_state,
       gross,
       check_number,
	   is_non_taxable_state


CREATE INDEX ixgross ON #gross_aggregated(timecard_header_id,pay_sheet_id) INCLUDE(gross)
CREATE INDEX ixgrossstate ON #gross_aggregated(timecard_header_id,pay_sheet_id,work_state) INCLUDE(gross)
	   


DROP TABLE IF EXISTS #fedwages;
SELECT tch.Ssn,tch.Check_Number,tax.Tax_Type_Id,SUM(tax.Amount_Calculated_On) AS fedwages,tch.Pay_Sheet_Id
INTO #fedwages
FROM #tch tch
JOIN CapsPay.Ps_Eor_Tax tax ON tax.Timecard_Header_Id = tch.Timecard_Header_Id AND tax.Is_Deleted=0
WHERE tax.Tax_Type_Id=4529
GROUP BY tch.Check_Number,tax.Tax_Type_Id,tch.Ssn,tch.Pay_Sheet_Id

CREATE INDEX ixfed ON #fedwages(Check_Number,Ssn,Pay_Sheet_Id)


DROP TABLE IF EXISTS #statewages
SELECT tch.Check_Number,tch.Ssn,tax.State,SUM(tax.Amount_Calculated_On) AS stagewages,tch.Pay_Sheet_Id
INTO #statewages
FROM #tch tch
JOIN CapsPay.Ps_Eor_Tax tax ON tax.Timecard_Header_Id = tch.Timecard_Header_Id AND tax.Is_Deleted=0
WHERE tax.Tax_Type LIKE '%-SIT-%'
GROUP BY tch.Check_Number,tch.Ssn,tch.Pay_Sheet_Id,tax.State

CREATE INDEX ixstate ON #statewages(Check_Number,Ssn,Pay_Sheet_Id,State)


DROP TABLE IF EXISTS #401ks125
CREATE TABLE #401ks125(timecard_header_id BIGINT,pay_sheet_id BIGINT,amount DECIMAL(36,2),is_401k BIT,is_s125 BIT)

		

		INSERT INTO #401ks125
		    (
		        timecard_header_id,
		        pay_sheet_id,
		        amount,
		        is_401k,
		        is_s125
		    )
        SELECT t.Timecard_Header_Id,t.Pay_Sheet_Id,
               SUM(ISNULL(ded.Amount, 0)) amount,
			   1,
			   0
        FROM #tch t
             INNER JOIN CapsPay.Tc_Timecard_Deduction ded ON t.Timecard_header_Id = ded.Timecard_header_Id
                                                    AND ded.Is_deleted = 0
             INNER JOIN CapsPay.Pr_Deduction_Type dt ON ded.deduction_type_Id = dt.Deduction_Type_Id
                                                    AND dt.Is_deleted = 0
													and dt.Description like '%401%'
													AND dt.description NOT LIKE '%LOAN%'
		GROUP BY t.Timecard_Header_Id,t.Pay_Sheet_Id

		INSERT INTO #401ks125
		    (
		        timecard_header_id,
		        pay_sheet_id,
		        amount,
		        is_401k,
		        is_s125
		    )
        SELECT t.Timecard_Header_Id,t.Pay_Sheet_Id,
               SUM(ISNULL(ded.Amount, 0)) amount,
			   0,
			   1
        FROM #tch t
             INNER JOIN CapsPay.Tc_Timecard_Deduction ded ON t.Timecard_header_Id = ded.Timecard_header_Id
                                                    AND ded.Is_deleted = 0
             INNER JOIN CapsPay.Pr_Deduction_Type dt ON ded.deduction_type_Id = dt.Deduction_Type_Id
                                                    AND dt.Is_deleted = 0
													and dt.Description not like '%401%'
													AND dt.description NOT LIKE '%LOAN%'
			 INNER JOIN CapsPay.Pr_Deduction_Class dcla ON dt.Deduction_Class_Id = dcla.Deduction_Class_Id
												    AND dcla.is_deleted = 0
													AND ISNULL(dcla.symmetry_tax_id, 0) > 0
		GROUP BY t.Timecard_Header_Id,t.Pay_Sheet_Id


CREATE INDEX ixstate ON #401ks125(timecard_header_id,Pay_Sheet_Id)

;WITH overallgross
AS
(SELECT e.Eor_Employee_Id,g.pay_sheet_id,e.Check_Number,SUM(gross)  AS g
FROM #gross g
JOIN #employees e ON e.Pay_Sheet_Id = g.pay_sheet_id
GROUP BY e.Eor_Employee_Id,g.pay_sheet_id,g.pay_sheet_id,e.Check_Number),
overallfed
AS
(SELECT e.Eor_Employee_Id,f.Pay_Sheet_Id,e.Check_Number,SUM(fedwages) AS f
FROM #fedwages f
JOIN #employees e ON e.Pay_Sheet_Id = f.pay_sheet_id
GROUP BY e.Eor_Employee_Id,f.Pay_Sheet_Id,e.Check_Number),
overallstate
AS
(SELECT e.Eor_Employee_Id,s.Pay_Sheet_Id,e.Check_Number,SUM(stagewages) AS s
FROM #statewages s
JOIN #employees e ON e.Pay_Sheet_Id = s.pay_sheet_id
GROUP BY e.Eor_Employee_Id,s.Pay_Sheet_Id,e.Check_Number),
overall401ks125
AS
(SELECT e.Eor_Employee_Id,fs.pay_sheet_id,e.Check_Number,SUM(fs.amount) AS fs
FROM #401ks125 fs
JOIN #employees e ON e.Pay_Sheet_Id = fs.pay_sheet_id
GROUP BY e.Eor_Employee_Id,fs.pay_sheet_id,e.Check_Number)

SELECT emp.Ssn,emp.Last_Name,emp.First_Name,emp.Eor_Employee_Id,g.Check_Number,g.pay_sheet_id,g.Eor_Employee_Id, g.g AS gross,f.f AS fedwage,s.s AS statewage,ISNULL(fs.fs,0.00) AS s125401k, f.f+ISNULL(fs.fs,0.00)-s.s AS diff
FROM #employees emp
JOIN overallgross g ON g.pay_sheet_id = emp.Pay_Sheet_Id
LEFT JOIN overallstate s ON  s.Eor_Employee_Id = g.Eor_Employee_Id
AND s.Pay_Sheet_Id = g.pay_sheet_id
LEFT JOIN overallfed f ON f.Eor_Employee_Id = g.Eor_Employee_Id
AND f.Pay_Sheet_Id = g.pay_sheet_id
LEFT JOIN overall401ks125 fs ON fs.Eor_Employee_Id = g.Eor_Employee_Id
AND fs.pay_sheet_id=g.pay_sheet_id

--WHERE f.f+ISNULL(fs.fs,0.00)-s.s!=0
WHERE f.f-s.s!=0


/*

		SELECT DISTINCT dcla.Description AS deduction_class, dt.Description, '401k' deduction_type
		FROM CapsPay.Pr_Deduction_Type dt 
			 INNER JOIN CapsPay.Pr_Deduction_Class dcla ON dt.Deduction_Class_Id = dcla.Deduction_Class_Id
												    AND dcla.is_deleted = 0
			WHERE dt.Is_deleted = 0
													and dt.Description like '%401%'
													AND dt.description NOT LIKE '%LOAN%'


		SELECT DISTINCT dcla.Description AS deduction_class, dt.Description, 'S125'
		FROM CapsPay.Pr_Deduction_Type dt 
			 INNER JOIN CapsPay.Pr_Deduction_Class dcla ON dt.Deduction_Class_Id = dcla.Deduction_Class_Id
												    AND dcla.is_deleted = 0
													AND ISNULL(dcla.symmetry_tax_id, 0) > 0
			WHERE dt.Is_deleted = 0
													and dt.Description not like '%401%'
													AND dt.description NOT LIKE '%LOAN%'

*/


/*
/*no state wages*/
SELECT 'no state wages' AS category,
g.timecard_header_id,
       g.pay_sheet_id,
       ISNULL(IIF(g.work_state='',NULL,g.work_state),g.res_state) AS work_state,
	   g.res_state,
	   g.check_number,
	   g.is_non_taxable_state,g.is_foreign_resident,g.is_foreign_work_location,
       g.gross,s.Check_Number,s.stagewages
FROM #gross g
LEFT JOIN #statewages s ON s.Pay_Sheet_Id = g.pay_sheet_id
AND ISNULL(IIF(g.work_state='' OR g.is_foreign_work_location=1,NULL,g.work_state),g.res_state)=s.State
WHERE s.stagewages IS NULL

*/

/*
DECLARE @pay_sheet_id BIGINT=13393076
SELECT TOP 10 * FROM #gross
WHERE Pay_Sheet_Id=@pay_sheet_id
SELECT TOP 10 * FROM #fedwages
WHERE Pay_Sheet_Id=@pay_sheet_id
SELECT TOP 10 * FROM #statewages
WHERE Pay_Sheet_Id=@pay_sheet_id

SELECT * FROM #gross_aggregated
WHERE pay_sheet_id=@pay_sheet_id

SELECT g.timecard_header_id,
       g.pay_sheet_id,
       g.work_state,s.Check_Number,
       g.gross,s.stagewages,f.fedwages
FROM #gross g
LEFT JOIN #fedwages f ON f.Pay_Sheet_Id = g.pay_sheet_id
LEFT JOIN #statewages s ON s.Pay_Sheet_Id = g.pay_sheet_id
AND s.State=g.work_state
WHERE g.pay_sheet_id=@pay_sheet_id


*/

/*

DROP TABLE IF EXISTS #nofedstate
SELECT DISTINCT emp.*,fed.fedwages,st.stagewages
INTO #nofedstate
FROM #employees emp
LEFT JOIN #fedwages fed ON fed.Check_Number = emp.Check_Number
AND fed.Ssn = emp.Ssn
LEFT JOIN #statewages st ON st.Check_Number = emp.Check_Number
AND st.Ssn = emp.Ssn
WHERE fed.Tax_Type_Id IS NULL AND st.stagewages IS NULL


DROP TABLE IF EXISTS #nofedstatechecks
SELECT nost.Check_Number,nost.Ssn,nost.Pay_Sheet_Id
INTO #nofedstatechecks
FROM #nofedstate nost
WHERE EXISTS(SELECT 1
FROM #gross g
WHERE nost.Pay_Sheet_Id=g.pay_sheet_id
AND g.gross!=0)

GROUP BY nost.Check_Number,nost.Ssn,nost.Pay_Sheet_Id




DROP TABLE IF EXISTS #onlyfed
SELECT DISTINCT emp.*,fed.fedwages,st.stagewages
INTO #onlyfed
FROM #employees emp
LEFT JOIN #fedwages fed ON fed.Check_Number = emp.Check_Number
AND fed.Ssn = emp.Ssn
LEFT JOIN #statewages st ON st.Check_Number = emp.Check_Number
AND st.Ssn = emp.Ssn
WHERE fed.Tax_Type_Id IS NOT NULL AND st.stagewages IS NULL


DROP TABLE IF EXISTS #onlystate
SELECT DISTINCT emp.*,fed.fedwages,st.stagewages
INTO #onlystate
FROM #employees emp
LEFT JOIN #fedwages fed ON fed.Check_Number = emp.Check_Number
AND fed.Ssn = emp.Ssn
LEFT JOIN #statewages st ON st.Check_Number = emp.Check_Number
AND st.Ssn = emp.Ssn
WHERE ISNULL(fed.Tax_Type_Id,0)=0 AND ISNULL(st.stagewages,0)!=0

DROP TABLE IF EXISTS #fedmore
SELECT DISTINCT emp.*,fed.fedwages,st.stagewages
INTO #fedmore
FROM #employees emp
LEFT JOIN #fedwages fed ON fed.Check_Number = emp.Check_Number
AND fed.Ssn = emp.Ssn
LEFT JOIN #statewages st ON st.Check_Number = emp.Check_Number
AND st.Ssn = emp.Ssn
WHERE ISNULL(fed.Tax_Type_Id,0)!=0 AND  ISNULL(st.stagewages,0)!=0
AND ISNULL(fed.Tax_Type_Id,0)> ISNULL(st.stagewages,0)


DROP TABLE IF EXISTS #statemore
SELECT DISTINCT emp.*,fed.fedwages,st.stagewages
INTO #statemore
FROM #employees emp
LEFT JOIN #fedwages fed ON fed.Check_Number = emp.Check_Number
AND fed.Ssn = emp.Ssn
LEFT JOIN #statewages st ON st.Check_Number = emp.Check_Number
AND st.Ssn = emp.Ssn
WHERE ISNULL(fed.Tax_Type_Id,0)!=0 AND  ISNULL(st.stagewages,0)!=0
AND ISNULL(fed.Tax_Type_Id,0)< ISNULL(st.stagewages,0)*/