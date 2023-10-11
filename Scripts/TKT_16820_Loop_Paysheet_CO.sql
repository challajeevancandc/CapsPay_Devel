
DECLARE @Invoice_Group_Id INT 
-- declare a cursor
DECLARE insert_cursor CURSOR FOR 

SELECT DISTINCT I.Invoice_Group_Id
FROM capspay.pa_batch ba 
INNER JOIN CapsPay.Pr_Invoice I ON I.Invoice_Id = ba.Invoice_Id
					AND i.Is_Deleted = 0
					AND ba.Is_Deleted = 0
WHERE ba.[Batch_Description] = 'CO FLI RETRO BILLING'
--AND ba.Created_On > '2023-09-27 12:41:23.320'
--AND I.Invoice_Group_Id <> 1103734

-- open cursor and fetch first row into variables
OPEN insert_cursor
FETCH NEXT FROM insert_cursor 
INTO @Invoice_Group_Id

WHILE (@@FETCH_STATUS=0)
BEGIN

PRINT 'Started for '+ CAST(@Invoice_Group_Id AS VARCHAR)

EXEC [CapsPay].[usp_gtn_insert_pay_sheet]    @Invoice_Group_Id, '2023-01-01', 30819 ;
WAITFOR DELAY '00:00:02';
EXEC [CapsPay].[usp_update_invoice_total] @Invoice_Group_Id ; 


PRINT 'Completed for '+CAST(@Invoice_Group_Id AS VARCHAR)

-- get next available row into variables
FETCH NEXT FROM insert_cursor
INTO @Invoice_Group_Id
END

CLOSE insert_cursor
DEALLOCATE insert_cursor
GO
