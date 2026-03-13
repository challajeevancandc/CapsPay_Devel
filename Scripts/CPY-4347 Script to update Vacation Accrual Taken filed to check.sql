--=======================================
/*
   Ticket : 4347
   Decs   : Include a data script to update the “Vacation Accrual Taken” field to 1 (checked) for the following pay codes:
			101,411,383

*/
--=======================================

/*

SELECT paytype.Is_Vacation_Accrual_Taken,*
FROM capspay.pr_pay_type paytype WITH(NOLOCK)
WHERE is_deleted = 0
AND pay_type IN  ( '101','411', '383' )

*/

UPDATE paytype
SET paytype.Is_Vacation_Accrual_Taken = 1,
    paytype.Updated_On = GETDATE(),
	paytype.Updated_By = 10347
FROM capspay.pr_pay_type paytype WITH(NOLOCK)
WHERE is_deleted = 0
AND pay_type IN  ( '101','411', '383' )