SET QUOTED_IDENTIFIER ON
GO

SET ANSI_NULLS ON
GO

CREATE PROCEDURE Capspay.rp_hotbudget_report
(
  @P_Batch_Id BIGINT
 ,@P_Invoice_Group_Id BIGINT
 ,@P_Rpt_Fmt VARCHAR(20)
 ,@P_User_Id INT
 ,@P_Eor_Id  TINYINT
)
AS
  
BEGIN
	  
	  SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	  
	  DROP TABLE IF EXISTS #temp_batches
	  CREATE table #temp_batches
	  (
	  batch_id BIGINT
	  )
	  
	  

	  IF (@P_Batch_Id IS NULL AND @P_Invoice_Group_Id IS NOT NULL)
	  BEGIN
	  
	  INSERT into #temp_batches (batch_id)
	  SELECT distinct pb.Batch_Id
	  FROM CapsPay.Pa_Batch pb
	  INNER JOIN CapsPay.Pr_Invoice inv ON pb.Invoice_Id = inv.Invoice_Id AND inv.Is_Deleted = 0
	  INNER JOIN CapsPay.Pr_Invoice_Group ig ON inv.Invoice_Group_Id = ig.Invoice_Group_Id AND ig.Is_Deleted = 0
	  WHERE pb.Is_Deleted = 0
	  AND ig.Invoice_Group_Id = @P_Invoice_Group_Id
	  
	  SELECT @P_Eor_Id = eor_id from CapsPay.Pr_Invoice_Group where Invoice_Group_Id = @P_Invoice_Group_Id and Is_Deleted = 0
	  
	  END
	  ELSE
	  BEGIN
	  
	  INSERT INTO #temp_batches(batch_id)
	  SELECT @P_Batch_Id
	  
	  SELECT @P_Eor_Id = cl.Eor_Id
	  FROM #temp_batches t
	  INNER JOIN CapsPay.Pa_Batch pb on t.batch_id = pb.batch_id
	  INNER JOIN CapsPay.Cl_Project proj ON pb.Project_Id = proj.Project_Id AND proj.Is_Deleted = 0
	  INNER JOIN CapsPay.Cl_Client cl ON proj.Client_Id = cl.Client_Id AND cl.Is_Deleted = 0
	  WHERE pb.Is_Deleted = 0
	  
	  END

	  CREATE INDEX ix_temp_batches_batch_id
	  ON #temp_batches(batch_id)
	 
		

	  DROP TABLE IF EXISTS #tresult_fringes

	  CREATE TABLE #tresult_fringes
        (
		   caggregate            VARCHAR(100),
           batch_number          VARCHAR(4096),
           invoice_number        VARCHAR(255),
           work_date_first       DATE,
           tk1_val               VARCHAR(20),
           employee_name         VARCHAR(100),
           regular_unit          DECIMAL(18, 2) DEFAULT 0,
           regular_amount        DECIMAL(18, 2) DEFAULT 0,
           overtime_unit         DECIMAL(18, 2) DEFAULT 0,
           overtime_amount       DECIMAL(18, 2) DEFAULT 0,
           other_unit            DECIMAL(18, 2) DEFAULT 0,
           other_amount          DECIMAL(18, 2) DEFAULT 0,
           reimbursable_unit     DECIMAL(18, 2) DEFAULT 0,
           reimbursable_amount   DECIMAL(18, 2) DEFAULT 0,
           fica                  DECIMAL(18, 2) DEFAULT 0,
           medicare              DECIMAL(18, 2) DEFAULT 0,
           fui                   DECIMAL(18, 2) DEFAULT 0,
           sui                   DECIMAL(18, 2) DEFAULT 0,
           wc                    DECIMAL(18, 2) DEFAULT 0,
           other                 DECIMAL(18, 2) DEFAULT 0,
           phw                   DECIMAL(18, 2) DEFAULT 0,
           vacation              DECIMAL(18, 2) DEFAULT 0,
           vacation_paid         DECIMAL(18, 2) DEFAULT 0,
           holiday               DECIMAL(18, 2) DEFAULT 0,
           holiday_paid          DECIMAL(18, 2) DEFAULT 0,
           is_holiday_accrued    SMALLINT DEFAULT 0,
           other2                DECIMAL(18, 2) DEFAULT 0,
           handling_fee          DECIMAL(18, 2) DEFAULT 0,
           totalwageshours       DECIMAL(18, 2) DEFAULT 0,
           totalwagesdollars     DECIMAL(18, 2) DEFAULT 0,
           totalwageshours2      DECIMAL(18, 2) DEFAULT 0,
           totalwagesdollars2    DECIMAL(18, 2) DEFAULT 0,
           fringetotal           DECIMAL(18, 2) DEFAULT 0,
           fringetotal2          DECIMAL(18, 2) DEFAULT 0,
           linetotal             DECIMAL(18, 2) DEFAULT 0,
           eff_rate_numerator    FLOAT DEFAULT 0,
           eff_rate_denominator  FLOAT DEFAULT 0,
           ccostdesc             VARCHAR(250),
		   union_phw			 DECIMAL(18, 2) DEFAULT 0,
		   employer_fringes      DECIMAL(18, 2) DEFAULT 0
           )

	  DROP TABLE IF EXISTS #pointzerodata

	  CREATE TABLE #pointzerodata
		(
	    Timecard_Header_Id	BIGINT
		,aicpCode	VARCHAR(150)
		,employeeName	VARCHAR(150)
		,po	VARCHAR(10)
		,pAndW	VARCHAR(10)
		,otBasedOnHrs	DECIMAL(20,4)
		,numDays	INT
		,dailyRate	DECIMAL(20,4)
		,ot150Hrs	DECIMAL(20,4)
		,ot200Hrs	DECIMAL(20,4)
		,ot300Hrs	DECIMAL(20,4)
		,miscTax	DECIMAL(20,4)
		,miscNonTax	DECIMAL(20,4)
		,cost_group_id	INT
		,Eor_Id	TINYINT
		,cost_code_desc	VARCHAR(250)
		)


		INSERT INTO #pointzerodata
		(
		    --Timecard_Header_Id,
		    aicpCode,
		    employeeName,
		    po,
		    pAndW,
		    otBasedOnHrs,
		    numDays,
		    dailyRate,
		    ot150Hrs,
		    ot200Hrs,
		    ot300Hrs,
		    miscTax,
		    miscNonTax,
		    --cost_group_id,
		    --Eor_Id,
		    --cost_code_desc
		)
		EXEC Capspay.usp_pc_point_zero @P_Batch_Id

	  DROP TABLE IF EXISTS #pointzero_result
      
	  CREATE TABLE #pointzero_result
	  (
	  aicpCode	varchar(150)
      ,employeeName	varchar(150)
      ,po	varchar(10)
      ,pAndW	varchar(10)
      ,otBasedOnHrs	decimal(20,2)
      ,numDays	int
      ,dailyRate	decimal(20,2)
      ,ot150Hrs	decimal(20,2)
      ,ot200Hrs	decimal(20,2)
      ,ot300Hrs	decimal(20,2)
      ,miscTax	decimal(20,2)
      ,miscNonTax	decimal(20,2)
      ,cost_code_desc	varchar(250)
	  )

	  INSERT INTO #pointzero_result
	  (
	      aicpCode,
	      employeeName,
	      po,
	      pAndW,
	      otBasedOnHrs,
	      numDays,
	      dailyRate,
	      ot150Hrs,
	      ot200Hrs,
	      ot300Hrs,
	      miscTax,
	      miscNonTax,
	      cost_code_desc
	  )
	  SELECT          p.aicpCode,
					  p.employeeName,
					  p.po,
					  p.pAndW,
					  SUM(p.otBasedOnHrs) as otBasedOnHrs,
					  SUM(p.numDays) as numDays,
					  p.dailyRate,
					  SUM(p.ot150Hrs) as ot150Hrs,
					  SUM(p.ot200Hrs) as ot200Hrs,
					  SUM(p.ot300Hrs) as ot300Hrs,
					  SUM(p.miscTax) as miscTax,
					  SUM(p.miscNonTax) as miscNonTax,
					  p.cost_code_desc
	   FROM #pointzerodata p
	   GROUP BY p.aicpCode,
				p.employeeName,
				p.po,
				p.pAndW,
				p.dailyRate,
				p.cost_code_desc
		

		CREATE INDEX ix_pointzero_result_emp_aicp
		ON #pointzero_result (employeeName, aicpCode)
	  
	  --FINAL RESULT
	  DROP TABLE IF EXISTS #final_result

	  CREATE TABLE #final_result
	  (
      aicpCode	varchar(150)
      ,employeeName	varchar(150)
      ,po	varchar(10)
      ,pAndW	varchar(10)
      ,otBasedOnHrs	decimal(20,2)
      ,numDays	int
      ,dailyRate	decimal(20,2)
      ,ot150Hrs	decimal(20,2)
      ,ot200Hrs	decimal(20,2)
      ,ot300Hrs	decimal(20,2)
      ,miscTax	decimal(20,2)
      ,miscNonTax	decimal(20,2)
      ,lineCodeDescription	varchar(250)
      ,fringe1Total	decimal(20,2)
      ,fringe2Total	decimal(20,2)
      ,fringe1Percentage	decimal(20,2)
      ,fringe2Percentage	decimal(20,2)
      )
	  
	  INSERT INTO #final_result
	  (
	      aicpCode,
	      employeeName,
	      po,
	      pAndW,
	      otBasedOnHrs,
	      numDays,
	      dailyRate,
	      ot150Hrs,
	      ot200Hrs,
	      ot300Hrs,
	      miscTax,
	      miscNonTax,
	      lineCodeDescription,
	      fringe1Total,
	      fringe2Total,
	      fringe1Percentage,
	      fringe2Percentage
	  )
	  SELECT DISTINCT p.aicpCode,
					  p.employeeName,
					  p.po,
					  p.pAndW,
					  p.otBasedOnHrs,
					  p.numDays,
					  p.dailyRate,
					  p.ot150Hrs,
					  p.ot200Hrs,
					  p.ot300Hrs,
					  p.miscTax,
					  p.miscNonTax,
					  ISNULL(p.cost_code_desc, '') AS lineCodeDescription,
					  ISNULL(f.union_phw,0.00) AS fringe1Total,
					  ISNULL(f.employer_fringes,0.00) AS fringe2Total,
					  CASE WHEN f.eff_rate_denominator != 0 
						   THEN CONVERT(DECIMAL(20,2), (f.union_phw/f.eff_rate_denominator)*100 )
						   ELSE 0.00
		              END AS fringe1Percentage,
					  CASE WHEN f.eff_rate_denominator != 0 
						   THEN CONVERT(DECIMAL(20,2), (f.employer_fringes/f.eff_rate_denominator)*100 )
						   ELSE 0.00
		              END AS fringe2Percentage
	   FROM #pointzero_result p
	   LEFT JOIN #tresult_fringes f ON LTRIM(RTRIM(p.employeeName)) = LTRIM(RTRIM(f.employee_name)) 
									   AND ISNULL(p.aicpCode,'') = ISNULL(f.tk1_val,'')
		
									   

       IF @P_Rpt_Fmt = 'CSV'
		BEGIN
		            WITH SortedData AS (
                SELECT *,
                ROW_NUMBER() OVER (ORDER BY employeeName, aicpCode, numDays) AS rn
                FROM #final_result
            )
            SELECT FinalOutput
            FROM (
                    SELECT 0 AS rn,
                        CONCAT(
                            'AICP Code', ',', 'Employee Name', ',', 'PO', ',', 'P&W', ',', 'OT Based on Hrs', ',', 'Num Days', ',',
                            'Daily Rate', ',', 'OT 1.5 Hrs', ',', 'OT 2.0 Hrs', ',', 'OT 3.0 Hrs', ',', 'Misc Tax', ',', 'Misc Non-Tax', ',',
                            'Line Code Description', ',', 'Union PHW', ',', 'Employer Fringes', ',', 'Union PHW %', ',', 'Employer Fringes %'
                        ) AS FinalOutput
                UNION ALL
                    SELECT rn,
                        CONCAT(
                                aicpCode, ',', REPLACE(employeeName, ',', ''), ',', po, ',', pAndW, ',', otBasedOnHrs, ',', numDays, ',',
                                dailyRate, ',', ot150Hrs, ',', ot200Hrs, ',', ot300Hrs, ',', miscTax, ',', miscNonTax, ',',
                                REPLACE(lineCodeDescription, ',', ''), ',', fringe1Total, ',', fringe2Total, ',', fringe1Percentage, ',', fringe2Percentage
                    ) AS FinalOutput
                    FROM SortedData
            ) AS Combined
            ORDER BY rn;
	   END
	   ELSE
	   BEGIN
	       
SELECT *
FROM (
    SELECT 0 AS rn,
           CAST('AICP Code' AS VARCHAR(50)) AS aicpCode,
           CAST('Employee Name' AS VARCHAR(100)) AS employeeName,
           CAST('PO' AS VARCHAR(50)) AS po,
           CAST('P&W' AS VARCHAR(50)) AS pAndW,
           CAST('OT Based on Hrs' AS VARCHAR(50)) AS otBasedOnHrs,
           CAST('Num Days' AS VARCHAR(50)) AS numDays,
           CAST('Daily Rate' AS VARCHAR(50)) AS dailyRate,
           CAST('OT 1.5 Hrs' AS VARCHAR(50)) AS ot150Hrs,
           CAST('OT 2.0 Hrs' AS VARCHAR(50)) AS ot200Hrs,
           CAST('OT 3.0 Hrs' AS VARCHAR(50)) AS ot300Hrs,
           CAST('Misc Tax' AS VARCHAR(50)) AS miscTax,
           CAST('Misc Non-Tax' AS VARCHAR(50)) AS miscNonTax,
           CAST('Line Code Description' AS VARCHAR(100)) AS lineCodeDescription,
           CAST('Union PHW' AS VARCHAR(50)) AS fringe1Total,
           CAST('Employer Fringes' AS VARCHAR(50)) AS fringe2Total,
           CAST('Union PHW %' AS VARCHAR(50)) AS fringe1Percentage,
           CAST('Employer Fringes %' AS VARCHAR(50)) AS fringe2Percentage
    UNION ALL
    SELECT CAST(ROW_NUMBER() OVER (ORDER BY employeeName, aicpCode, numDays) AS VARCHAR(10)) AS rn,
           CAST(aicpCode AS VARCHAR(50)),
           CAST(employeeName AS VARCHAR(100)),
           CAST(po AS VARCHAR(50)),
           CAST(pAndW AS VARCHAR(50)),
           CAST(otBasedOnHrs AS VARCHAR(50)),
           CAST(numDays AS VARCHAR(50)),
           CAST(dailyRate AS VARCHAR(50)),
           CAST(ot150Hrs AS VARCHAR(50)),
           CAST(ot200Hrs AS VARCHAR(50)),
           CAST(ot300Hrs AS VARCHAR(50)),
           CAST(miscTax AS VARCHAR(50)),
           CAST(miscNonTax AS VARCHAR(50)),
           CAST(lineCodeDescription AS VARCHAR(100)),
           CAST(fringe1Total AS VARCHAR(50)),
           CAST(fringe2Total AS VARCHAR(50)),
           CAST(fringe1Percentage AS VARCHAR(50)),
           CAST(fringe2Percentage AS VARCHAR(50))
    FROM #final_result
) AS Combined
ORDER BY rn;

	   END

  END 