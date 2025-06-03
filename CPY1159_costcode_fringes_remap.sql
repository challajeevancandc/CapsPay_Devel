DECLARE @RC INT;
DECLARE @P_Invoice_Group_Id BIGINT;
DECLARE @P_User_Id INT = 10347;
DECLARE @batch INT = 1801500;

SELECT
        @P_Invoice_Group_Id = ig.Invoice_Group_Id
FROM
        CapsPay.Pr_Invoice_Group ig
    JOIN
        CapsPay.Pr_Invoice       inv
            ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
               AND inv.Is_Deleted = 0
               AND ig.Is_Deleted = 0
    JOIN
        CapsPay.Pa_Batch         ba
            ON inv.Invoice_Id = ba.Invoice_Id
               AND ba.Is_Deleted = 0
WHERE
        ba.Batch_Id = @batch;


SELECT
    @P_Invoice_Group_Id;
EXECUTE [CapsPay].[usp_remap_tk1_val_fringe]
    @P_Invoice_Group_Id, -- bigint
    @P_User_Id;          -- int


