SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE CapsPay.get_Invoice_Data_By_Invoice_Number @P_Invoice_Groups VARCHAR(4000)
WITH RECOMPILE
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    DECLARE @V_Sql NVARCHAR(MAX);
    DROP TABLE IF EXISTS #tmp_Invoice_group;
    CREATE TABLE #tmp_Invoice_group
    (
        Invoice_group BIGINT
    );

	IF ISNULL(@P_Invoice_Groups,'')=''
	BEGIN
	RETURN;
	END;

    SET @V_Sql = N'INSERT INTO #tmp_Invoice_group Select ' + REPLACE(@P_Invoice_Groups, ',', ' UNION ALL Select ');

    EXEC sp_executesql @V_Sql;



    DROP TABLE IF EXISTS #invoicegroupdetails;
    CREATE TABLE #invoicegroupdetails
    (
        invoiceGroupId BIGINT null,
        status VARCHAR(15) null,
        ddEffectiveDate DATETIME null,
        processState INT null,
        bankNo VARCHAR(10) null,
        fromCheckNum BIGINT null,
        toCheckNum BIGINT null,
        invoiceRptName VARCHAR(300) null,
        batchEntryRptName VARCHAR(300) null,
        clientBatchEntryRptName VARCHAR(300) null,
        Office_Id TINYINT null,
        Client_Id INT null,
        invoiceTotal DECIMAL(18, 2),
        isInvoiceTotalMismatch BIT null,
        IsNetCalcError BIT null,
        errors TINYINT NULL,
		userId VARCHAR(20),
		payDate DATE,
		warnings TINYINT NULL
		 
    );

    INSERT INTO #invoicegroupdetails
    (
        invoiceGroupId,
        status,
        ddEffectiveDate,
        processState,
        bankNo,
        fromCheckNum,
        toCheckNum,
        invoiceRptName,
        batchEntryRptName,
        clientBatchEntryRptName,
        Office_Id,
        Client_Id,
        invoiceTotal,
        isInvoiceTotalMismatch,
        IsNetCalcError,
        errors,
		userId,
		payDate,		
		warnings
    )
    SELECT DISTINCT ig.Invoice_Group_Id AS invoiceGroupId,
           IIF(ig.Status = 'Processed',
               IIF(ig.Is_Sent_To_Accounting = 1,
                   'SENT TO GL',
                   IIF(
                       ig.Is_Checks_Printed = 1
                       AND Is_Sent_To_Accounting = 0
                       AND Is_On_Hold = 1,
                       Status + '-cp(H)',
                       IIF(
                           ig.Is_Checks_Printed = 1
                           AND Is_Sent_To_Accounting = 0
                           AND Is_On_Hold = 0,
                           Status + '-cp',
                           IIF(ig.Is_Ready_To_Print = 1, 'READY TO PRINT', Status)))),
               Status) AS status,
           ig.Dd_Effective_Date AS ddEffectiveDate,
           ig.Process_Status AS processState,
           NULL AS bankNo,
           NULL AS fromCheckNum,
           NULL AS toCheckNum,
           ig.Invoice_Rpt_Name AS invoiceRptName,
           ig.Batch_Entry_Rpt_Name AS batchEntryRptName,
           ig.Cl_Batch_Entry_Rpt_Name AS clientBatchEntryRptName,
           ig.Office_Id,
           ig.Client_Id,
           ig.Invoice_Amount AS invoiceTotal,
           ig.Is_Invoice_Total_Mismatch AS isInvoiceTotalMismatch,
           ig.is_net_calc_error AS isNetCalcError,
           0 AS errors,
		   sysuser.User_Id AS userId,
		   ig.Pay_Date AS payDate,
		   0 AS warnings
    FROM CapsPay.Pr_Invoice_Group ig WITH (NOLOCK)
	JOIN #tmp_Invoice_group filters ON ig.Invoice_Group_Id=filters.Invoice_group

	left JOIN CapsPay.Sys_Security_User sysuser ON sysuser.Security_User_Id = ig.Updated_By
	WHERE ig.Is_Deleted = 0	
    GROUP BY IIF(ig.Status = 'Processed',
                 IIF(ig.Is_Sent_To_Accounting = 1,
                     'SENT TO GL',
                     IIF(
                         ig.Is_Checks_Printed = 1
                         AND Is_Sent_To_Accounting = 0
                         AND Is_On_Hold = 1,
                         status + '-cp(H)',
                         IIF(
                             ig.Is_Checks_Printed = 1
                             AND Is_Sent_To_Accounting = 0
                             AND Is_On_Hold = 0,
                             status + '-cp',
                             IIF(ig.Is_Ready_To_Print = 1, 'READY TO PRINT', status)))),
                 status),
             ig.Invoice_Group_Id,
             ig.Dd_Effective_Date,
             ig.Process_Status,
             ig.Invoice_Rpt_Name,
             ig.Batch_Entry_Rpt_Name,
             ig.Cl_Batch_Entry_Rpt_Name,
             ig.Office_Id,
             ig.Client_Id,
             ig.Invoice_Amount,
             ig.Is_Invoice_Total_Mismatch,
             ig.is_net_calc_error,
			 sysuser.User_Id,
			  ig.Pay_Date;

    UPDATE tmp
    SET tmp.fromCheckNum = ISNULL(chkaud.From_Check_Num, 0),
        tmp.toCheckNum = ISNULL(chkaud.To_Check_Num, 0),
        tmp.bankNo = ISNULL(bnk.Bank_No, '')
    FROM #invoicegroupdetails tmp
        INNER JOIN CapsPay.Aa_Bank_Check_Num_Audit chkaud WITH (NOLOCK)
            ON chkaud.Invoice_Group_Id = tmp.invoiceGroupId
               AND chkaud.Is_Deleted = 0
        LEFT JOIN CapsPay.Aa_Bank bnk WITH (NOLOCK)
            ON bnk.Bank_Id = chkaud.Bank_Id
               AND bnk.Is_Deleted = 0;

     DROP TABLE IF EXISTS #InvoiceMessages
    SELECT ig.invoiceGroupId,
		   SUM(CASE WHEN igm.Severity = 'E' THEN 1 ELSE 0 END) AS errors,
           SUM(CASE WHEN igm.Severity = 'W' THEN 1 ELSE 0 END) AS warnings
    INTO #InvoiceMessages
    FROM CapsPay.Pr_Invoice_Messages igm
        JOIN #invoicegroupdetails ig
            ON ig.invoiceGroupId = igm.Invoice_Group_Id
    WHERE igm.Is_Deleted = 0
    GROUP BY ig.invoiceGroupId;
   
   
   UPDATE ig
    SET ig.errors = igm.errors,
	ig.warnings=igm.warnings
    FROM #invoicegroupdetails ig
	JOIN #InvoiceMessages igm 
	ON igm.invoiceGroupId = ig.invoiceGroupId


    DROP TABLE IF EXISTS #coordinators;
    SELECT ig.invoiceGroupId,
           STRING_AGG(CONCAT(usr.Last_Name, ' ', usr.First_Name), ', ') AS clientCoordinatorName
    INTO #coordinators
    FROM #invoicegroupdetails ig
        JOIN CapsPay.Cl_Client_Coordinators co WITH (NOLOCK)
            ON co.Client_Id = ig.Client_Id
               AND co.Is_Deleted = 0
               AND co.Coordinator_Type = 'M'
        JOIN CapsPay.Sys_Security_User usr WITH (NOLOCK)
            ON usr.Security_User_Id = co.Coordinator_User_Id
               AND usr.Is_Deleted = 0
               AND usr.Office_Id = ig.Office_Id
    GROUP BY ig.invoiceGroupId;


    SELECT ig.invoiceGroupId,
           ig.status,
           ig.ddEffectiveDate,
           ig.processState,
           ig.bankNo,
           ig.fromCheckNum,
           ig.toCheckNum,
           ig.invoiceRptName,
           ig.batchEntryRptName,
           ig.clientBatchEntryRptName,
           ISNULL(clientCoordinatorName, '') AS clientCoordinatorName,
           IIF(status = 'Running', 0, ISNULL(invoiceTotal, 0)) AS invoiceTotal,
           ISNULL(isInvoiceTotalMismatch, 0) AS isInvoiceTotalMismatch,
           ISNULL(IsNetCalcError, 0) AS isNetCalcError,
           ISNULL(errors, 0) AS errors,
		   ISNULL(UserId,'') AS userId,
		   ISNULL(ig.payDate,'') AS payDate,
		   ISNULL(inv.Credit_Terms,'') AS creditTerms,
		   ISNULL(ig.warnings ,0) AS warnings,
		   pb.Batch_Id AS batchId
    FROM #invoicegroupdetails ig
        JOIN CapsPay.Pr_Invoice inv WITH (NOLOCK)
            ON inv.Invoice_Group_Id = ig.invoiceGroupId
               AND inv.Is_Deleted = 0
        JOIN CapsPay.Pa_Batch pb WITH (NOLOCK)
            ON pb.Invoice_Id = inv.Invoice_Id
               AND pb.Is_Deleted = 0
        JOIN CapsPay.Cl_Project proj WITH (NOLOCK)
            ON proj.Project_Id = pb.Project_Id
               AND proj.Is_Deleted = 0
        JOIN CapsPay.Cl_Client cl WITH (NOLOCK)
            ON cl.Client_Id = proj.Client_Id
               AND cl.Is_Deleted = 0
        LEFT JOIN #coordinators co
            ON co.invoiceGroupId = ig.invoiceGroupId;
END;
GO