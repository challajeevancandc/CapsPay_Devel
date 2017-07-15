--Invoice

DELETE FROM Dbo.Invchrg;

INSERT INTO Dbo.Invchrg
            (invoice_number,
             pay_code,
             description,
             rate_description,
             charge_amount,
             account_number,
             series_code,
             location_code,
             set_code,
             insurance_code,
             free_field_code,
             free_field_code2,
             free_field_code3,
             free_field_code4,
             free_field_code5,
             free_field_code6,
             free_field_code7,
             free_field_code8,
             episode_id,
             date_calculated,
             special_options,
             entry_login_name,
             date_entered,
             time_entered,
             in_use)
SELECT 
t1.invoice_number AS INVOICE_NUMBER,
           CASE
             WHEN feetype.fee_type IN ('POS', 'POSG', 'POST') THEN
               'POSTAGE'
             WHEN feetype.fee_type LIKE 'HF%' THEN
               'HANDLING'
             WHEN feetype.fee_type = 'PENADJ' THEN
               'PENSION'
             ELSE
               feetype.fee_type
           END AS PAY_CODE,/*Assigned paycodes matching with C&C remaing loading as it is. Please confirm */
           feetype.description AS DESCRIPTION,
           NULL AS RATE_DESCRIPTION,/*Found all null values in C&C table, no relevant column found in Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.*/
           SUM(pbf.amount) AS CHARGE_AMOUNT,
           pbf.tk1_val AS ACCOUNT_NUMBER,/*as per discussed with patil*/
           NULL AS SERIES_CODE,/*need to understand what this field is*/
           NULL AS LOCATION_CODE,/*as per discussed with patil*/
           NULL AS SET_CODE,/*no clue what this field is*/
           NULL AS INSURANCE_CODE,/*Found all null values in C&C table, no relevant column found in Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.*/
           NULL AS FREE_FIELD_CODE,/*no clue what this field is*/
           NULL AS FREE_FIELD_CODE2,/*no clue what this field is*/
           NULL AS FREE_FIELD_CODE3,/*no clue what this field is*/
           NULL AS FREE_FIELD_CODE4,/*no clue what this field is*/
           NULL AS FREE_FIELD_CODE5,/*no clue what this field is*/
           NULL AS FREE_FIELD_CODE6,/*no clue what this field is*/
           NULL AS FREE_FIELD_CODE7,/*no clue what this field is*/
           NULL AS FREE_FIELD_CODE8,/*no clue what this field is*/
           NULL AS EPISODE_ID,/*Found all null values in C&C table, no relevant column found in Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.*/
           NULL AS DATE_CALCULATED,/*Found all null values in C&C table, no relevant column found in Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.*/
           NULL AS SPECIAL_OPTIONS,/*Found all null values in C&C table, no relevant column found in Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.*/
           'caps' AS ENTRY_LOGIN_NAME,
           UPPER(format(MAX(inv.created_on), 'MM/dd/yyyy')) AS DATE_ENTERED,
           UPPER(format(MAX(inv.created_on), 'hh:mm')) AS TIME_ENTERED,
           0 AS IN_USE
FROM       Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Pr_Invoice inv
INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                  AND pb.is_deleted = 0
INNER JOIN Dbo.Invoice t1 ON t1.invoice_number = inv.invoice_num -- CONCAT('9', RIGHT(inv.invoice_num, 7))
INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Pr_Invoice_Group invg ON invg.invoice_group_id = inv.invoice_group_id
                                            AND invg.is_deleted = 0
INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Pa_Batch_Fee pbf ON pbf.Batch_Id = pb.Batch_Id AND pbf.Is_Deleted = 0
LEFT JOIN  Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Cf_Fee_Type feetype ON feetype.fee_type_id = pbf.fee_type_id
                                          AND feetype.is_deleted = 0
WHERE      inv.is_deleted = 0
           AND invg.eor_id = 3
		 AND pb.Batch_Type = 'FeeOnly'
GROUP      BY
  t1.invoice_number,
  CASE
    WHEN feetype.fee_type IN ('POS', 'POSG', 'POST') THEN
      'POSTAGE'
    WHEN feetype.fee_type LIKE 'HF%' THEN
      'HANDLING'
    WHEN feetype.fee_type = 'PENADJ' THEN
      'PENSION'
    ELSE
      feetype.fee_type
  END,
  feetype.description,
  pbf.tk1_val
