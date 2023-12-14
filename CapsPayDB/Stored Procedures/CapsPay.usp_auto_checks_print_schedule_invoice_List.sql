CREATE PROCEDURE CapsPay.usp_auto_checks_print_schedule_invoice_List 
   @P_Invoice_Group_Id Bigint
AS
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    SET NOCOUNT ON;
    BEGIN
        DECLARE @sql NVARCHAR(MAX);
        DECLARE @halfhour INT = DATEPART(MINUTE, GETDATE());
        DECLARE @orderby VARCHAR(10) = IIF(@halfhour < 30, 'asc', 'desc');
        DECLARE @dt DATE = CONVERT(DATE, GETDATE());

		DROP TABLE IF EXISTS #invoicelist
		SELECT DISTINCT
       eig.Invoice_Group_Id
	     INTO #invoicelist
FROM CapsPay.Pr_Invoice_Group ig
    JOIN CapsPay.Ps_Pay_Sheet ps
        ON ps.Invoice_Group_Id = ig.Invoice_Group_Id
           AND ps.Is_Deleted = 0
    JOIN CapsPay.Ps_Pay_Sheet psp
        ON ps.Eor_Employee_Id = psp.Eor_Employee_Id
           AND psp.Is_Deleted = 0
    JOIN CapsPay.Pr_Invoice_Group eig
        ON eig.Invoice_Group_Id = psp.Invoice_Group_Id
           AND eig.Is_Deleted = 0		 
WHERE ig.Invoice_Group_Id = @P_Invoice_Group_Id
      AND (eig.Status = 'PROCESSED' OR eig.Status ='Errored')
      AND (IIF(eig.Approval_Status = 3, ISNULL(eig.Is_Finalized, 0), ISNULL(eig.Is_Ready_To_Print, 0)) = 0)
      AND eig.Is_Auto_Mode = 1
      AND (ISNULL(eig.Is_Checks_Printed, 0) = 0)
      AND eig.Check_Print_Date <= GETDATE()
	  DROP TABLE IF EXISTS #autoiglist
		CREATE TABLE #autoiglist
		(invoiceGroupId BIGINT, 
		   eorId TINYINT, 
		   clientId INT, 
		   projectId INT, 
		   isFinalized BIT, 
		   payDate DATE, 
		   isAutoMode VARCHAR(1),
		   approvalStatus TINYINT, 
		   checkPrintDate DATE, 
		   bankId INT, 
		   officeId INT,
		   isAchdebitapproved INT,
		   isAchDebit INT,
		   creditTerms VARCHAR(15))
		   IF (@P_Invoice_Group_Id IS NULL)
		   BEGIN

        SET @sql
            = N'insert into #autoiglist
			(invoiceGroupId, 
		   eorId, 
		   clientId, 
		   projectId, 
		   isFinalized, 
		   payDate, 
		   isAutoMode,
		   approvalStatus, 
		   checkPrintDate, 
		   bankId, 
		   officeId,
		   isAchdebitapproved,
		   isAchDebit,
		   creditTerms)
			SELECT ig.invoice_group_id as invoiceGroupId, 
		   ig.eor_id as eorId, 
		   ig.client_id as clientId, 
		   ig.project_id as projectId, 
		   ig.is_finalized as isFinalized, 
		   ig.pay_date as payDate, 
		   IIF(ISNULL(ig.Is_Auto_Mode,0)=1,''Y'',''N'') as isAutoMode,
		   ig.approval_status as approvalStatus, 
		   ig.check_Print_Date as checkPrintDate, 
		   ofc.bank_id as bankId, 
		   ig.office_id as officeId,
		   ISNULL(Ig.Is_ach_debit_approved, 0) AS isAchdebitapproved,
		   ISNULL(ig.Is_ACH_Debit, 0) as isAchDebit,
		   inv.Credit_Terms as creditTerms
	FROM capspay.pr_invoice_group ig with (NOLOCK)
	INNER JOIN capspay.Office_Bank_Mapping ofc with (NOLOCK) on ig.office_id = ofc.office_id and ig.Eor_Id = ofc.eor_id and ofc.is_deleted=0
	INNER JOIN capspay.Pr_Invoice inv with (NOLOCK) on ig.invoice_group_id = inv.invoice_group_id and inv.is_deleted=0
	WHERE ig.Status=''PROCESSED'' 
			AND (IIF(ig.Approval_Status=3,ISNULL(ig.Is_Finalized,0),ISNULL(ig.is_ready_to_print,0))=0)
			AND ig.Is_Auto_Mode=1
			AND (ISNULL(ig.Is_Checks_Printed,0)=0)
			AND ig.check_Print_Date = ''' + CONVERT(VARCHAR(10), @dt) + N'''
	ORDER BY ig.invoice_group_id ' + @orderby + N' OFFSET 0 ROWS FETCH NEXT 50 ROWS ONLY';
	PRINT @sql;
        EXEC sp_executesql
            @sql;
			END 
			ELSE 
			BEGIN
			SET @sql
            = N'insert into #autoiglist
			(invoiceGroupId, 
		   eorId, 
		   clientId, 
		   projectId, 
		   isFinalized, 
		   payDate, 
		   isAutoMode,
		   approvalStatus, 
		   checkPrintDate, 
		   bankId, 
		   officeId,
		   isAchdebitapproved,
		   isAchDebit,
		   creditTerms)
			SELECT ig.invoice_group_id as invoiceGroupId, 
		   ig.eor_id as eorId, 
		   ig.client_id as clientId, 
		   ig.project_id as projectId, 
		   ig.is_finalized as isFinalized, 
		   ig.pay_date as payDate, 
		   IIF(ISNULL(ig.Is_Auto_Mode,0)=1,''Y'',''N'') as isAutoMode,
		   ig.approval_status as approvalStatus, 
		   ig.check_Print_Date as checkPrintDate, 
		   ofc.bank_id as bankId, 
		   ig.office_id as officeId,
		   ISNULL(Ig.Is_ach_debit_approved, 0) AS isAchdebitapproved,
		   ISNULL(ig.Is_ACH_Debit, 0) as isAchDebit,
		   inv.Credit_Terms as creditTerms
	FROM #invoicelist i 
	INNER JOIN capspay.pr_invoice_group ig with (NOLOCK)
	on i.invoice_group_id=ig.invoice_group_id
	INNER JOIN capspay.Office_Bank_Mapping ofc with (NOLOCK) on ig.office_id = ofc.office_id and ig.Eor_Id = ofc.eor_id and ofc.is_deleted=0
	INNER JOIN capspay.Pr_Invoice inv with (NOLOCK) on ig.invoice_group_id = inv.invoice_group_id and inv.is_deleted=0
	WHERE   (ig.Status = ''PROCESSED'' OR ig.Status =''Errored'')
		    AND (IIF(ig.Approval_Status=3,ISNULL(ig.Is_Finalized,0),ISNULL(ig.is_ready_to_print,0))=0)
			AND ig.Is_Auto_Mode=1
			AND (ISNULL(ig.Is_Checks_Printed,0)=0)
			AND ig.check_Print_Date < = ''' + CONVERT(VARCHAR(10), @dt) + N'''
	ORDER BY ig.invoice_group_id ' + @orderby + N' OFFSET 0 ROWS FETCH NEXT 50 ROWS ONLY';
	PRINT @sql;
        EXEC sp_executesql
            @sql;
			END 

	;WITH employeesinmultiig
	AS(
	SELECT ps.Eor_Employee_Id,ps.Invoice_Group_Id
	FROM #autoiglist ig
	JOIN CapsPay.Ps_Pay_Sheet ps ON ig.invoiceGroupId=ps.Invoice_Group_Id AND ps.Is_Deleted=0),
	igaggbyemp
	AS
	(SELECT ig.Eor_Employee_Id
	FROM employeesinmultiig ig
	GROUP BY ig.Eor_Employee_Id
	HAVING COUNT(DISTINCT ig.Invoice_Group_Id)>1),
	igorderby
	AS(
	SELECT emp.Invoice_Group_Id,ROW_NUMBER()OVER(PARTITION BY emp.Eor_Employee_Id ORDER BY emp.Invoice_Group_Id) AS rownum
	FROM igaggbyemp igmult
	JOIN employeesinmultiig emp ON emp.Eor_Employee_Id = igmult.Eor_Employee_Id)


	SELECT invoiceGroupId, 
		   eorId, 
		   clientId, 
		   projectId, 
		   isFinalized, 
		   payDate, 
		   isAutoMode,
		   approvalStatus, 
		   checkPrintDate, 
		   bankId, 
		   officeId,
		   isAchdebitapproved,
		   isAchDebit,
		   creditTerms
	FROM #autoiglist
	WHERE invoiceGroupId NOT IN(SELECT igorderby.Invoice_Group_Id FROM igorderby WHERE igorderby.rownum>1)
    END;