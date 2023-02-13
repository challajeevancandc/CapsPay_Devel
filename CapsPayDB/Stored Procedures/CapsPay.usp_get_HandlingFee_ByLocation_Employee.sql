SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_get_HandlingFee_ByLocation_Employee ]
@P_Invoice_Group_Id BIGINT
AS
BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      BEGIN TRY
          IF @P_Invoice_Group_Id IS NULL
            RETURN;

DROP TABLE IF EXISTS #temp_gross_list_detail;

CREATE TABLE #temp_gross_list_detail
(
	   Invoice_Group_Id BIGINT NULL,
       Location_Id INT NULL,
       Geocode VARCHAR(40) NULL,
       payamount DECIMAL(20,6) NOT NULL DEFAULT((0.00)),
       Project_Location_Id INT NULL
)
DROP TABLE IF EXISTS #temp_gross_list;

CREATE TABLE #temp_gross_list
(
	   Invoice_Group_Id BIGINT NULL,
       Location_Id INT NULL,
       Geocode VARCHAR(40) NULL,
       payamount DECIMAL(20,6) NOT NULL DEFAULT((0.00)),
       Project_Location_Id INT NULL
)

INSERT INTO #temp_gross_list_detail
(
    Invoice_Group_Id,
    Location_Id,
    Geocode,
    payamount,
    Project_Location_Id
)
    SELECT ig.Invoice_Group_Id ,
           tcg.Location_Id,
           tcg.Geocode,
           ISNULL(tcg.G_Gross,0) AS pay_amount,
           tcg.Project_Location_Id
    FROM CapsPay.Pr_Invoice_Group ig
	INNER JOIN CapsPay.Pr_Invoice inv 
			ON inv.Invoice_Group_Id = ig.Invoice_Group_Id 
				AND inv.Is_Deleted=0
	INNER JOIN CapsPay.Pa_Batch pb
			ON pb.Invoice_Id = inv.Invoice_Id 
				 AND pb.Is_Deleted=0
	INNER JOIN	CapsPay.Tc_Timecard_Header tch
			ON tch.Batch_Id = pb.Batch_Id
				 AND tch.Is_Deleted=0
    INNER JOIN CapsPay.vw_tc_timecard_gross tcg
            ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tcg.Is_Deleted = 0
	LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
			ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
				 AND tcha.Is_Deleted=0
    WHERE tch.Is_Deleted = 0
          AND ig.Invoice_Group_Id = @P_Invoice_Group_Id
		  AND ig.Is_Sent_To_Accounting = 0
          AND tcg.Is_Taxable = 1
		  AND ISNULL(tcha.Is_Negative_Adjustment,0)=0

  INSERT INTO #temp_gross_list_detail
(
    Invoice_Group_Id,
    Location_Id,
    Geocode,
    payamount,
    Project_Location_Id
)
    SELECT ig.Invoice_Group_Id,
           tce.Location_Id,
           cpl.Geocode,
           ISNULL(tce.Expense_Amount,0) AS pay_amount,
           tce.Project_Location_Id
    FROM 	CapsPay.Pr_Invoice_Group ig
	INNER JOIN CapsPay.Pr_Invoice inv 
			ON inv.Invoice_Group_Id = ig.Invoice_Group_Id 
				AND inv.Is_Deleted=0
	INNER JOIN CapsPay.Pa_Batch pb
			ON pb.Invoice_Id = inv.Invoice_Id 
				 AND pb.Is_Deleted=0
	INNER JOIN	CapsPay.Tc_Timecard_Header tch
			ON tch.Batch_Id = pb.Batch_Id
				 AND tch.Is_Deleted=0
    INNER JOIN CapsPay.vw_tc_expense tce
            ON tce.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tce.Is_Deleted = 0
    INNER JOIN CapsPay.Cl_Project_Location cpl
            ON cpl.Project_Location_Id = tce.Project_Location_Id
               AND cpl.Is_Deleted = 0
	LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
			ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
				 AND tcha.Is_Deleted=0
    WHERE tch.Is_Deleted = 0
          AND ig.Invoice_Group_Id = @P_Invoice_Group_Id
		  AND ig.Is_Sent_To_Accounting = 0
          AND tch.Timecard_Type_Id != 5
          AND tce.Is_Taxable = 1
		  AND ISNULL(tcha.Is_Negative_Adjustment,0)=0

INSERT INTO #temp_gross_list_detail
(
    Invoice_Group_Id,
    Location_Id,
    Geocode,
    payamount,
    Project_Location_Id
)
    SELECT ig.Invoice_Group_Id,
           tch.Location_Id,
           cpl.Geocode,
           ISNULL(tco.Other_Pay_Total_Gross,0) AS pay_amount,
           tch.Project_Location_Id
    FROM CapsPay.Pr_Invoice_Group ig
	INNER JOIN CapsPay.Pr_Invoice inv 
			ON inv.Invoice_Group_Id = ig.Invoice_Group_Id 
				AND inv.Is_Deleted=0
	INNER JOIN CapsPay.Pa_Batch pb
			ON pb.Invoice_Id = inv.Invoice_Id 
				 AND pb.Is_Deleted=0
	INNER JOIN	CapsPay.Tc_Timecard_Header tch
			ON tch.Batch_Id = pb.Batch_Id
				 AND tch.Is_Deleted=0
    INNER JOIN CapsPay.vw_Tc_Other_Pay tco
            ON tco.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tco.Is_Deleted = 0
    INNER JOIN CapsPay.Cl_Project_Location cpl
            ON cpl.Project_Location_Id = tch.Project_Location_Id
               AND cpl.Is_Deleted = 0
    INNER JOIN CapsPay.Pr_Pay_Type pt
            ON pt.Pay_Type_Id = tco.Pay_Type_Id
               AND pt.Is_Deleted = 0
	LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
			ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
				 AND tcha.Is_Deleted=0
    WHERE tch.Is_Deleted = 0
          AND ig.Invoice_Group_Id = @P_Invoice_Group_Id
		  AND ig.Is_Sent_To_Accounting = 0
          AND tch.Timecard_Type_Id != 5
          AND tco.Is_Taxable = 1
		  AND ISNULL(tcha.Is_Negative_Adjustment,0)=0

		  INSERT INTO #temp_gross_list
		  (
		      Invoice_Group_Id,
		      Location_Id,
		      Geocode,
		      payamount,
		      Project_Location_Id
		  )
		  SELECT Invoice_Group_Id,
		      Location_Id,
		      Geocode,
		      SUM(payamount) AS payamount,
		      Project_Location_Id
			  FROM #temp_gross_list_detail
		  GROUP BY Invoice_Group_Id,
		      Location_Id,
		      Geocode,
		      Project_Location_Id



DROP TABLE IF EXISTS #temp_handling_fee;
SELECT inv.Invoice_Group_Id AS invoicegroupid,
       ISNULL(SUM(fee.Amount), 0) AS amount
INTO #temp_handling_fee
FROM CapsPay.Pr_Invoice inv
	JOIN CapsPay.Pa_Batch pb
		ON pb.Invoice_Id = inv.Invoice_Id
			AND pb.Is_Deleted=0
	JOIN CapsPay.Tc_Timecard_Header tch
		ON tch.Batch_Id = pb.Batch_Id
			AND tch.Is_Deleted=0
    JOIN CapsPay.Tc_Timecard_Billing_Fee fee
        ON fee.Timecard_Header_Id = tch.Timecard_Header_Id
           AND fee.Is_Deleted = 0
WHERE  fee.Description LIKE '%Handling%'
		AND inv.Invoice_Group_Id=@P_Invoice_Group_Id
		AND inv.Is_Deleted=0
GROUP BY inv.Invoice_Group_Id;

DROP TABLE IF EXISTS #tresult;
SELECT tcg.Invoice_Group_Id AS invoicegroupid,
       tcg.Location_Id AS locationId,
       CASE
           WHEN COALESCE(tcg.Geocode, '') > ' ' THEN
               tcg.Geocode
           WHEN COALESCE(proj_loc.Geocode, '') > ' ' THEN
               proj_loc.Geocode
           WHEN COALESCE(loc.Geocode, '') > ' ' THEN
               loc.Geocode
           ELSE
               '99-999-999999'
       END AS workGeoCode,
       COALESCE(proj_loc.City, loc.City, '') AS workCity,
       COALESCE(proj_loc.Zip, loc.Zip, '') AS workZip,
       COALESCE(st.State_Code, 'XX') AS workState,
       SUM(tcg.payamount) AS sumTaxableAmount
INTO #tresult
FROM  #temp_gross_list tcg
    INNER JOIN CapsPay.Cl_Project_Location proj_loc
        ON tcg.Project_Location_Id = proj_loc.Project_Location_Id
           AND proj_loc.Is_Deleted = 0
   INNER JOIN CapsPay.Su_Location loc
        ON proj_loc.Location_Id = loc.Location_Id
           AND loc.Is_Deleted = 0
    INNER JOIN CapsPay.Pr_Tax_States st
        ON (
               COALESCE(tcg.Geocode, '') > ''
               AND SUBSTRING(tcg.Geocode, 1, 2) = st.State_Num
           )
GROUP BY tcg.Invoice_Group_Id,
       tcg.Location_Id ,
       CASE
           WHEN COALESCE(tcg.Geocode, '') > ' ' THEN
               tcg.Geocode
           WHEN COALESCE(proj_loc.Geocode, '') > ' ' THEN
               proj_loc.Geocode
           WHEN COALESCE(loc.Geocode, '') > ' ' THEN
               loc.Geocode
           ELSE
               '99-999-999999'
       END ,
       COALESCE(proj_loc.City, loc.City, ''),
       COALESCE(proj_loc.Zip, loc.Zip, ''),
       COALESCE(st.State_Code, 'XX');

DROP TABLE IF EXISTS #totalamount;
SELECT invoicegroupid,
       SUM(sumTaxableAmount) AS amount
INTO #totalamount
FROM #tresult
GROUP BY invoicegroupid;

SELECT t1.locationId,
       t1.workGeoCode,
       t1.workCity,
       t1.workState,
       t1.workZip,
       CONVERT(DECIMAL(16, 2), fee.amount * (t1.sumTaxableAmount / t2.amount)) AS hfByEmpLocation
FROM #tresult t1
    JOIN #totalamount t2
        ON t2.invoicegroupid = t1.invoicegroupid
    JOIN #temp_handling_fee fee
        ON fee.invoicegroupid = t1.invoicegroupid;

		  END TRY

      BEGIN CATCH
          THROW;
      END CATCH
  END

GO 