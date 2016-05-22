SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [CapsPay].[fn_group_concat_batches]
(
	@P_Invoice_Group_id int
)
RETURNS VARCHAR(MAX)
AS
BEGIN
Declare @return_val VARCHAR(MAX);

SELECT  @return_val = CAST((
			SELECT CONVERT(varchar(max), ba.Batch_Id) +', '
          FROM CapsPay.Pa_Batch ba
		  INNER JOIN CapsPay.Pr_Invoice pri		on ba.Invoice_Id = pri.Invoice_Id
													and pri.Is_deleted =0
													and ba.Is_Deleted = 0
		  INNER JOIN CapsPay.Pr_Invoice_Group inv_grp	on pri.Invoice_Group_Id = inv_grp.Invoice_Group_Id
														and inv_grp.Is_Deleted = 0
          WHERE ig.Invoice_Group_Id = pri.Invoice_Group_Id
          FOR XML PATH(''))as varchar(max))
FROM	CapsPay.Pr_Invoice_Group ig		
		INNER JOIN CapsPay.Pr_Invoice inv	on ig.Invoice_Group_Id = inv.Invoice_Group_Id
												and ig.Is_Deleted = 0
												and inv.Is_Deleted = 0
		INNER JOIN CapsPay.Pa_Batch batch		on inv.Invoice_Id = batch.Invoice_Id
												and batch.Is_Deleted = 0
WHERE 
		ig.Invoice_Group_Id = @P_Invoice_Group_id
GROUP BY ig.Invoice_Group_Id
RETURN LEFT(@return_val,LEN(@return_val)-1);
END
GO
