DROP TABLE IF EXISTS #histbatch;
SELECT DISTINCT
       pb.Batch_Id,
       pb.Updated_By AS currupdatedby,
       pbb.Updated_By AS histupdatedby,
       ROW_NUMBER() OVER (PARTITION BY pb.Batch_Id ORDER BY pbb.Updated_On DESC) AS rownum
INTO #histbatch
FROM CapsPay.Pa_Batch pb
    JOIN CapsPay.Pr_Invoice inv
        ON inv.Invoice_Id = pb.Invoice_Id
           AND inv.Is_Deleted = 0
    JOIN CapsPay.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
           AND ig.Is_Deleted = 0
    JOIN HIST.Pa_Batch pbb
        ON pbb.Batch_Id = pb.Batch_Id
WHERE ISNULL(pbb.ECAD,'')='' AND ISNULL(pbb.Is_Do_Not_Display_Checks,0)=0
      AND ig.Is_Deleted = 0
      --AND pb.Batch_Id=1621978
      AND CONVERT(DATE, ig.Hold_Release_On) > '03-14-2024'
      AND CONVERT(DATE, ig.Hold_Release_On) <= '04-04-2024'




DROP TABLE IF EXISTS #histinvoice;
SELECT ig.Invoice_Group_Id,
       ing.Updated_By AS histupdated,
       ig.Updated_By AS cuurupdated,
       (ROW_NUMBER() OVER (PARTITION BY ing.Invoice_Group_Id ORDER BY ing.Updated_On DESC)) AS rownum
INTO #histinvoice
FROM CapsPay.Pr_Invoice_Group ig
    JOIN HIST.Pr_Invoice_Group ing
        ON ig.Invoice_Group_Id = ing.Invoice_Group_Id
WHERE ing.Hold_Release_On IS NULL
      AND ig.Is_Deleted = 0
      AND ing.Is_Sent_To_Accounting = 0
      AND CONVERT(DATE,ig.Hold_Release_On) > '03-14-2024'
      AND CONVERT(DATE, ig.Hold_Release_On) <= '04-04-2024'


DROP TABLE IF EXISTS #updatedlist;
CREATE TABLE #updatedlist
(
    Batch_Id BIGINT,
    cuurentrecord INT,
    oldrecord INT,
    record_type VARCHAR(10)
);

BEGIN TRY
    BEGIN TRANSACTION p1;

    UPDATE pb
    SET pb.Updated_By = pbb.histupdatedby
    OUTPUT Inserted.Batch_Id,
           Inserted.Updated_By AS cuurentrecord,
           Deleted.Updated_By AS oldrecord,
           'batch' AS record_type
    INTO #updatedlist
    FROM CapsPay.Pa_Batch pb
        JOIN #histbatch pbb
            ON pbb.Batch_Id = pb.Batch_Id
               AND pb.Is_Deleted = 0
               AND pb.Updated_By != pbb.histupdatedby
               AND pbb.rownum = 1;



    UPDATE ig
    SET ig.Updated_By = ing.histupdated
    OUTPUT Inserted.Invoice_Group_Id AS Batch_Id,
           Inserted.Updated_By AS cuurentrecord,
           Deleted.Updated_By AS oldrecord,
           'Invoice' AS record_type
    INTO #updatedlist
    FROM CapsPay.Pr_Invoice_Group ig
        JOIN #histinvoice ing
            ON ing.Invoice_Group_Id = ig.Invoice_Group_Id
               AND ig.Is_Deleted = 0
    WHERE ing.rownum = 1
          AND ig.Updated_By != ing.histupdated;

    SELECT u.Batch_Id AS batchidinvoicegroupid,
           u.cuurentrecord,
		   usr.User_Id AS cuurentrecordusername,
           u.oldrecord,
		   oldusr.User_Id AS oldrecordusername,
           u.record_type
    FROM #updatedlist u
	JOIN CapsPay.Sys_Security_User usr 
	ON u.cuurentrecord=usr.Security_User_Id
	AND usr.Is_Deleted=0
	JOIN CapsPay.Sys_Security_User oldusr
	ON u.oldrecord=oldusr.Security_User_Id
	AND oldusr.Is_Deleted=0

    COMMIT TRANSACTION p1;
END TRY
BEGIN CATCH
    SELECT 'Not Upadted';
    ROLLBACK TRANSACTION p1;
END CATCH;