SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE PROCEDURE [CapsPay].[rp_batch_cover_sheet]
    @P_Batch_Id BIGINT,
    @P_User_Id BIGINT
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRAN ISOLATION LEVEL READ UNCOMMITTED;
        DECLARE @V_Username VARCHAR(255);
        SET @V_Username = (   SELECT CONCAT(ISNULL(usr.First_Name, ''),' ',
                                         ISNULL(usr.Last_Name, ''))
                              FROM   CapsPay.Sys_Security_User usr
                              WHERE  usr.Security_User_Id = @P_User_Id );
        ;WITH tcnemplCount
        AS ( SELECT   tch.Batch_Id,
                      COUNT(tch.Timecard_Header_Id) AS tcCount,
                      COUNT(DISTINCT ( IIF(emp.Employee_Type_Id = 2,
                                         emp.Eor_Employee_Id,
                                         NULL))) AS corpCount
             FROM     CapsPay.Tc_Timecard_Header tch
                      INNER JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Id = tch.Eor_Employee_Id
                                                                AND emp.Is_Deleted = 0
             WHERE    tch.Is_Deleted = 0
                      AND tch.Batch_Id = @P_Batch_Id
             GROUP BY tch.Batch_Id
			 UNION ALL
			 SELECT tch.Batch_Id,
				 COUNT(tch.Timecard_Header_Id)                                           AS tcCount,
				 COUNT(DISTINCT ( Iif(clemp.Is_Corp_Ind = 1, clemp.Employee_Id, NULL) )) AS corpCount
			 FROM   CapsPay.Tc_Timecard_Header tch
				 JOIN CapsPay.Em_Project_Employee projemp
					 ON projemp.Project_Employee_Id = tch.Project_Employee_Id
						 AND projemp.Is_Deleted = 0
				 JOIN CapsPay.Em_Employee clemp
					 ON clemp.Employee_Id = projemp.Employee_Id
						 AND clemp.Is_Deleted = 0
			 WHERE  tch.Eor_Employee_Id IS NULL
				 AND tch.Is_Deleted = 0
				 AND tch.Batch_Id = @P_Batch_Id
			 GROUP  BY tch.Batch_Id )
        SELECT DISTINCT pb.Batch_Id AS batchId,
                         FORMAT(pb.Work_Start_Date, 'dd-MM-yyyy') AS workStartDate,
                        cl.Am_Customer_Num AS amCustomerNum,
                        CONCAT(ISNULL(coordinator.Last_Name, ''),' ',
                            ISNULL(coordinator.First_Name, '')) AS clientCoordinatorName,
                        COALESCE(proj.Credit_Terms, cl.Credit_Terms, '') AS creditTerms,
                        cl.Client_Name AS clientName,
                        pbCreatedBy.User_Id AS createdUser,
                        proj.Proj_Name AS projectName,
                        FORMAT(pb.Arrival_Date_Time, 'dd/MM/yyyy hh:mm') AS arrivalDate,
                        proj.job_number AS jobNumber,
                        FORMAT(pb.Due_Date, 'dd/MM/yyyy hh:mm') AS dueDate,
                        ofc.Process_Center_Name AS officeName,
                        pb.Runner AS runner,
                        CASE 
							WHEN pb.Payroll_Soruce_Id = 6 THEN 
								'ETC'
							WHEN pb.Payroll_Soruce_Id = 1 THEN 
							'CAPSPAY'
						ELSE 
							'NON-EXTERNAL'
                        END AS payrollSource,
                        contType.Contract_Type AS projectType,
                        pb.Cover_Sheet_Contract_Type AS contractType,
                        CONCAT(ISNULL(SUBSTRING(masterFiledBy.Last_Name,1,1), ''),'',
                            ISNULL(SUBSTRING(masterFiledBy.First_Name,1,1), '')) AS masterfiledUpdatedUser,
                        tcnemplCount.corpCount AS numberOfCorp,
                        CONCAT(ISNULL(SUBSTRING(checkedKeyed.Last_Name,1,1), ''),'',
                            ISNULL(SUBSTRING(checkedKeyed.First_Name,1,1), '')) AS keyedUpdatedUser,
                        tcnemplCount.tcCount AS numberOfTimecards,
                        loc.Loc_Code city,
                        loc.Loc_State AS state,
                        CONCAT(ISNULL(SUBSTRING(QCQAUpdatedBy.Last_Name,1,1), ''),'',
                            ISNULL(SUBSTRING(QCQAUpdatedBy.First_Name,1,1), '')) AS qcqaUpdatedUser,
                        pb.WC_Type AS wcType,
                        pb.Duplicate_Check AS duplicateCheck,
                        cp.Client_Contacts AS clientContacts,
                        CONCAT(ISNULL(proj.Contact_Name, ''),', ',
                            ISNULL(proj.Contact_Email, ''),', ',
                            ISNULL(proj.Contact_Phone, '')) AS psuInfo,
                        cp.Check_Delivery AS checkDelivery,
                        cp.Invoice_Delivery AS invoiceDelivery,
                        cp.Is_Non_Union_Only AS isNonUnionOnly,
                        cp.Signatory_To AS signatoryTo,
                        cp.Is_Upload_Files AS isUploadFiles,
                        cp.Upload_File_Type AS uploadFileType,
                        cp.Is_Line_Numbers AS isLineNumbers,
                        cp.Uses_Software AS usesSoftware,
                        cp.Is_Accepts_Non_Union_Guarantees AS isAcceptsNonUnionGuarantees,
                        cp.Questions_Sent_To AS questionsSentTo,
                        cp.Audit_Is_Sent_To AS auditIsSentTo,
                        cp.Find_Approval_Is_From AS findApprovalIsFrom,
                        cp.Invoice_Is_Sent_To AS invoiceIsSentTo,
                        cp.Client_Setup_Notes AS clientSetUpNotes,
                        cp.Clerks AS clerks,
                        cp.Coordinators AS coordinators,
                        cp.Duplicate_Checking_For_All AS duplicateCheckingForAll,
                        cp.Notes_Processing AS notesProcessing,
                        ISNULL(pb.Is_Questions_Sent, 0) AS isQuestionsSent,
                        FORMAT(pb.Audit_Sent_Updated_On, 'dd/MM hh:mm') AS auditSentUpdatedOn,
						FORMAT(Pb.Invoice_Sent, 'yyyy-MM-dd HH:mm:ss') AS invoiceSent,
                        pb.Cover_Sheet_Notes AS coverSheetNotes,
                        rg.Invoice_Copies AS invoiceCopies,
                        CASE 
							WHEN ofc.Office_Abrev = 'LA' THEN 
								'LA'
							WHEN ofc.Office_Abrev = 'NY' THEN 
							'NY'
						ELSE 
							'Other'
                        END AS officeAbbreviation,
                        pb.Is_Mail_Checks AS isMailChecks,
                        pb.Is_Checks_Return_To_Coordinator AS isChecksReturnToCoordinator,
                        pb.Is_Check_Copies AS isCheckCopies,
						CASE 
						WHEN cp.Description = '' THEN 
							0
						ELSE 
							1
						END AS isMailChecksExceptForTheseNames,
                        pb.Is_Invoice_Only AS isInvoiceOnly,
                        @V_Username AS UserName
        FROM   CapsPay.Pa_Batch pb
               LEFT JOIN tcnemplCount ON tcnemplCount.Batch_Id = pb.Batch_Id
               INNER JOIN CapsPay.Cl_Project proj ON proj.Project_Id = pb.Project_Id
                                                     AND proj.Is_Deleted = 0
               INNER JOIN CapsPay.Cl_Client cl ON cl.Client_Id = proj.Client_Id
                                                  AND cl.Is_Deleted = 0
               LEFT JOIN CapsPay.Hg_Contract_Type contType ON contType.Contract_Type_Id = proj.Contract_Type_Id
                                                              AND contType.Is_Deleted = 0
               INNER JOIN CapsPay.Cl_Client_Coordinators clco ON clco.Client_Id = cl.Client_Id
                                                                 AND clco.Is_Deleted = 0
                                                                 AND clco.Coordinator_Type = 'M'
               INNER JOIN CapsPay.Sys_Security_User coordinator ON coordinator.Security_User_Id = clco.Coordinator_User_Id
                                                                   AND pb.Office_Id = coordinator.Office_Id
                                                                   AND coordinator.Is_Deleted = 0
               INNER JOIN CapsPay.Sys_Security_User pbCreatedBy ON pbCreatedBy.Security_User_Id = ISNULL(pb.Created_By, pb.Updated_By)
                                                                   AND pbCreatedBy.Is_Deleted = 0
               INNER JOIN CapsPay.Ax_Office ofc ON ofc.Office_Id = pb.Invoice_Office_Id
                                                   AND ofc.Is_Deleted = 0
               LEFT JOIN CapsPay.Sys_Security_User masterFiledBy ON masterFiledBy.Security_User_Id = pb.Master_Filed_Updated_By
               LEFT JOIN CapsPay.Sys_Security_User checkedKeyed ON checkedKeyed.Security_User_Id = pb.Is_Checked_Keyed
               INNER JOIN CapsPay.Su_Location loc ON loc.Location_Id = pb.Location_Id
               LEFT JOIN CapsPay.Cl_Client_Protocol cp ON cp.Client_Id = cl.Client_Id
               LEFT JOIN CapsPay.Sys_Security_User QCQAUpdatedBy ON QCQAUpdatedBy.Security_User_Id = pb.QC_QA_Updated_By
               LEFT JOIN CapsPay.Rp_Report_Group rg ON rg.Report_Group_Id = cl.Report_Group_Id
        WHERE  pb.Batch_Id = @P_Batch_Id;
    END;