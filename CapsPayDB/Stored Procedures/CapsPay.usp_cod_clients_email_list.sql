SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE CapsPay.usp_cod_clients_email_list
AS
    BEGIN
        SET NOCOUNT ON;
        SELECT  DISTINCT
                cl.Client_Name,
                proj.Proj_Name,
                pb.Batch_Id,
                ''                                                                       AS work_period,
                inv.Invoice_Num,
                ig.Invoice_Amount,
                ig.FR_First_Followed_Up_On,
                cpro.FR_First_Follow_Up_Hours,
                cpro.FR_Follow_Up_Hours,
                ISNULL(cpro.Other_Invoice_Delivery, '')                                  AS emailRecipients,
                DATEDIFF(HOUR, ig.ACH_Debit_Date, GETDATE())                             AS frfirst,
                DATEDIFF(HOUR, ISNULL(ig.FR_First_Followed_Up_On, GETDATE()), GETDATE()) AS senc
        FROM
                CapsPay.Pr_Invoice_Group       ig
            JOIN
                CapsPay.Pr_Invoice             inv
                    ON inv.Invoice_Group_Id  = ig.Invoice_Group_Id
                       AND  inv.Is_Deleted   = 0
            JOIN
                CapsPay.Pa_Batch               pb
                    ON pb.Invoice_Id         = inv.Invoice_Id
                       AND  pb.Is_Deleted    = 0
            JOIN
                CapsPay.Cl_Project             proj
                    ON proj.Project_Id       = pb.Project_Id
                       AND  proj.Is_Deleted  = 0
            JOIN
                CapsPay.Cl_Client              cl
                    ON cl.Client_Id          = proj.Client_Id
                       AND  cl.Is_Deleted    = 0
            JOIN
                CapsPay.Cl_Client_Protocol     cpro
                    ON cpro.Client_Id        = cl.Client_Id
                       AND  cpro.Is_Deleted  = 0
            JOIN
                CapsPay.Cl_Client_Coordinators clcod
                    ON clcod.Client_Id       = cl.Client_Id
                       AND  clcod.Is_Deleted = 0
            JOIN
                CapsPay.Ax_Office              aa
                    ON aa.Office_Id          = ig.Office_Id
                       AND  aa.Is_Deleted    = 0
        WHERE
                inv.Credit_Terms IN (
                                        'COD CK', 'COD EFT'
                                    )
                AND ig.Is_ACH_Debit                                                       = 1
                AND ig.Is_ACH_Debit_Approved                                              = 0
                AND ig.Is_Sent_To_Accounting                                              = 0
                AND DATEDIFF(HOUR, ig.ACH_Debit_Date, GETDATE())                          >= cpro.FR_First_Follow_Up_Hours
                AND
                    (
                        ig.FR_First_Followed_Up_On IS NULL
                        OR
                            (
                                ig.FR_First_Followed_Up_On IS NOT NULL
                                AND DATEDIFF(HOUR, ig.FR_First_Followed_Up_On, GETDATE()) >= ig.FR_Followed_Up_Count
                                                                                             * cpro.FR_Follow_Up_Hours
                            )
                    );
    END;