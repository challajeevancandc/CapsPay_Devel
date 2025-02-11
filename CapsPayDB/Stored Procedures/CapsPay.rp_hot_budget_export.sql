SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON 
GO 
CREATE PROCEDURE CapsPay.rp_hot_budget_export 
(
   @P_Batch_Id VARCHAR(50),
   @P_Invoice_Num VARCHAR(50),
   @P_Invoice_Group_Id VARCHAR(50),
   @P_Rpt_Fmt VARCHAR(20),
   @P_User_Id INT
)
AS
BEGIN
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

DROP TABLE IF EXISTS #results
CREATE TABLE #results(

line_number  VARCHAR(50),
Payee VARCHAR(200),
batch_number BIGINT,
weekending_date DATE,
purchase_order_number BIGINT,
fringe1_percentage DECIMAL(9,5),
fringe2_percentage DECIMAL(9,5),
overtime_base int,
work_days int,
rate  DECIMAL(9,5),
overtime_multiplier_1 DECIMAL(16,4),
overtime_multiplier_2 DECIMAL(16,4),
overtime_multiplier_3 DECIMAL(16,4),
overtime_multiplier_4 DECIMAL(16,4),
misc_taxable_column_1 DECIMAL(9,5),
misc_taxable_column_2 DECIMAL(9,5),
misc_taxable_column_3 DECIMAL(9,5),
misc_taxable_column_4 DECIMAL(9,5),
misc_non_taxable_column_1 DECIMAL(9,5),
misc_non_taxable_column_2 DECIMAL(9,5),
misc_non_taxable_column_3 DECIMAL(9,5),
misc_non_taxable_column_4 DECIMAL(9,5),
misc_non_taxable_column_5 DECIMAL(9,5),
misc_non_taxable_column_6 DECIMAL(9,5),
misc_non_taxable_column_7 DECIMAL(9,5),
misc_non_taxable_column_8 DECIMAL(9,5),
total_st DECIMAL(20,6),
total_ot DECIMAL(20,6),
fringe_1_total  DECIMAL(9,5),
fringe_2_total  DECIMAL(9,5),
line_code_description VARCHAR(200)
)

INSERT INTO #results
(
line_number,
Payee,
batch_number,
weekending_date,
purchase_order_number,
fringe1_percentage,
fringe2_percentage ,
overtime_base ,
work_days ,
rate ,
overtime_multiplier_1 ,
overtime_multiplier_2 ,
overtime_multiplier_3 ,
overtime_multiplier_4 ,
misc_taxable_column_1 ,
misc_taxable_column_2 ,
misc_taxable_column_3 ,
misc_taxable_column_4 ,
misc_non_taxable_column_1,
misc_non_taxable_column_2,
misc_non_taxable_column_3,
misc_non_taxable_column_4,
misc_non_taxable_column_5,
misc_non_taxable_column_6,
misc_non_taxable_column_7,
misc_non_taxable_column_8,
total_st ,
total_ot ,
fringe_1_total  ,
fringe_2_total  ,
line_code_description 

)

SELECT 

'001',
'test employee',
1234,
'01/01/2025',
10010,
12.5,
9.8,
12,
10,
12.5,
0.01,
0.02,
0.03,
0.04,
1.1,
1.2,
1.3,
1.4,
0.01,
0.02,
0.03,
0.04,
0.05,
0.06,
0.07,
0.08,
1200.05,
100.01,
130.01,
150.00,
'test_line'


IF @P_Rpt_Fmt = 'CSV'
                                    BEGIN
                                        SELECT
                                            CONCAT(
                                                      'Line Number', ',', 'Payee', ',', 'Batch Number',',',
													  'weekending date',',',' Purchase Order Number',',','Fringe 1 Percentage',',',
													  'Fringe 2 Percentage',',','Overtime Base',',','Days' ,',','Rate',',',
													  'Overtime multiplier 1',',','Overtime multiplier 2',',','Overtime multiplier 3',',',
													  'Overtime multiplier 4',',','Misc. Taxable Column 1',',','Misc. Taxable Column 2',',',
													  'Misc. Taxable Column 3',',','Misc. Taxable Column 4',',','Misc. Non-Taxable Column 1',',',
													  'Misc. Non-Taxable Column 2',',', 'Misc. Non-Taxable Column 3',',','Misc. Non-Taxable Column 4'
													  ,',','Misc. Non-Taxable Column 5',',','Misc. Non-Taxable Column 6',',','Misc. Non-Taxable Column 7',',',
													  'Misc. Non-Taxable Column 8',',',' Total ST',',','Total OT',',','Fringe 1 Total',',','Fringe 2 Total',',',
													  'Line Code Description'
                                                  )
                                        UNION ALL
                                      SELECT
    CONCAT(
              line_number,',', Payee,',', batch_number, ',',weekending_date,',', purchase_order_number,',', fringe1_percentage,',',
              fringe2_percentage, ',',overtime_base,',', work_days, ',',rate,',', overtime_multiplier_1,',', overtime_multiplier_2,',',
              overtime_multiplier_3,',', overtime_multiplier_4, ',',misc_taxable_column_1,',', misc_taxable_column_2,',',
              misc_taxable_column_3, ',',misc_taxable_column_4,',', Misc_non_taxable_column_1, ',',Misc_non_taxable_column_2,',',
              Misc_non_taxable_column_3,',', Misc_non_taxable_column_4, ',',Misc_non_taxable_column_5,',',
              Misc_non_taxable_column_6, ',',Misc_non_taxable_column_7, ',',Misc_non_taxable_column_8,',', total_st,',', total_ot,',',
              fringe_1_total,',', fringe_2_total, ',',line_code_description
          )
FROM
    #results;

END
END



