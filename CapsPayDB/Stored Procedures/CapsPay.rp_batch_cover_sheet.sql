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
			 GROUP  BY tch.Batch_Id ),
			 coordinator
			 AS
			 (SELECT DISTINCT pb.Batch_Id,CONCAT(ISNULL(coordinator.Last_Name, ''),' ',
                            ISNULL(coordinator.First_Name, '')) AS clientCoordinatorName
			 FROM CapsPay.Pa_Batch pb
               INNER JOIN CapsPay.Cl_Project proj ON proj.Project_Id = pb.Project_Id
                                                     AND proj.Is_Deleted = 0
               INNER JOIN CapsPay.Cl_Client cl ON cl.Client_Id = proj.Client_Id
                                                  AND cl.Is_Deleted = 0
               INNER JOIN CapsPay.Cl_Client_Coordinators clco ON clco.Client_Id = cl.Client_Id
                                                                 AND clco.Is_Deleted = 0
                                                                 AND clco.Coordinator_Type = 'M'
               INNER JOIN CapsPay.Sys_Security_User coordinator ON coordinator.Security_User_Id = clco.Coordinator_User_Id
                                                                   AND pb.Office_Id = coordinator.Office_Id
                                                                   AND coordinator.Is_Deleted = 0
			  WHERE pb.Batch_Id=@P_Batch_Id)
        SELECT DISTINCT pb.Batch_Id AS batchId,
                         FORMAT(pb.Work_Start_Date, 'MM/dd/yyyy') AS workStartDate,
                        cl.Am_Customer_Num AS amCustomerNum,
                        coordinator.clientCoordinatorName,
                        COALESCE(NULLIF(proj.Credit_Terms,''), cl.Credit_Terms, '') AS creditTerms,
                        cl.Client_Name AS clientName,
                        pbCreatedBy.User_Id AS createdUser,
						CASE WHEN proj.proj_name LIKE ('%#%')THEN SUBSTRING(REPLACE(proj.proj_name,',',''), 0, CHARINDEX('#', REPLACE(proj.proj_name,',','')))ELSE REPLACE(proj.proj_name,',','') END AS  projectName,
				   FORMAT(CASE
                        WHEN procOfc.Office_Abrev = 'NY' THEN
                          DATEADD(HOUR, +3, CONVERT(DATETIME, IIF(ISNULL(pb.Arrival_Time,'')='',pb.Arrival_Date_Time,CONCAT(CONVERT(DATE,pb.Arrival_Date_Time),' ',pb.Arrival_Time))))
                        ELSE
                          CONVERT(DATETIME, IIF(ISNULL(pb.Arrival_Time,'')='',pb.Arrival_Date_Time,CONVERT(DATETIME,CONCAT(CONVERT(DATE,pb.Arrival_Date_Time),' ',pb.Arrival_Time))))
                      END,'MM/dd/yyyy HH:mm') AS arrivalDate,
                        proj.job_number AS jobNumber,
                        FORMAT(pb.Due_Date, 'MM/dd/yyyy 00:00') AS dueDate,
                        ofc.Process_Center_Name AS officeName,
                        ISNULL(pb.Runner,'') AS runner,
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
                        masterFiledBy.User_Id AS masterfiledUpdatedUser,
                        tcnemplCount.corpCount AS numberOfCorp,
                        checkedKeyed.User_Id AS keyedUpdatedUser,
                        tcnemplCount.tcCount AS numberOfTimecards,
                        loc.Loc_Code city,
                        loc.Loc_State AS state,
                        QCQAUpdatedBy.User_Id AS qcqaUpdatedUser,
                        pb.WC_Type AS wcType,
                        pb.Duplicate_Check AS duplicateCheck,
                        cp.Client_Contacts AS clientContacts,		
                        CONCAT(ISNULL(proj.Contact_Name,''), IIF(ISNULL(proj.Contact_Name,'')!='' AND (ISNULL(proj.Contact_Email,'')!='' OR ISNULL(proj.Contact_Phone,'')!=''),', ',''),
						       ISNULL(proj.Contact_Email,''), IIF(ISNULL(proj.Contact_Email,'')!='' AND ISNULL(proj.Contact_Phone,'')!='',', ',''),
							   ISNULL(proj.Contact_Phone,'')) AS psuInfo,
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
                        CONCAT( FORMAT(pb.Audit_Sent, 'MM/dd/yyyy') ,' ',pb.Audit_Sent_Time) AS auditSentUpdatedOn,
						FORMAT(Pb.Invoice_Sent, 'MM/dd/yyyy HH:mm:ss') AS invoiceSent,
                        pb.Notes AS coverSheetNotes,
                        rg.Invoice_Copies AS invoiceCopies,
                        CASE 
							WHEN ofc.Office_Abrev = 'LA' THEN 
								'LA'
							WHEN ofc.Office_Abrev = 'NY' THEN 
							'NY'
						ELSE 
							'Other'
                        END AS officeAbbreviation,
                        ISNULL(pb.Is_Mail_Checks,0) AS isMailChecks,
                        ISNULL(pb.Is_Checks_Return_To_Coordinator,0) AS isChecksReturnToCoordinator,
                        ISNULL(pb.Is_Check_Copies,0) AS isCheckCopies,
						ISNULL(pb.Is_Mail_Checks_Except_For_These_Names,0) AS isMailChecksExceptForTheseNames,
                        ISNULL(pb.Is_Invoice_Only,0) AS isInvoiceOnly,
                        @V_Username AS UserName,	
						CASE
                            WHEN LEFT(  (CASE WHEN ISNULL(cp.Caps_Ext_Timecards, 0) = 1 THEN ' CapsExt' ELSE '' END) +
                                        (CASE WHEN ISNULL(cp.Etc_Timecards, 0) = 1 THEN ', ETC' ELSE '' END) +
                                        (CASE WHEN ISNULL(cp.Fps_Timecards, 0) = 1 THEN ', FPS' ELSE '' END) +
                                        (CASE WHEN ISNULL(cp.Ttco_Timecards, 0) = 1 THEN ', TTCO' ELSE '' END), 1) = 'character_to_remove' 
                                    THEN SUBSTRING((CASE WHEN ISNULL(cp.Caps_Ext_Timecards, 0) = 1 THEN ' CapsExt' ELSE '' END) +
                                        (CASE WHEN ISNULL(cp.Etc_Timecards, 0) = 1 THEN ', ETC' ELSE '' END) +
                                        (CASE WHEN ISNULL(cp.Fps_Timecards, 0) = 1 THEN ', FPS' ELSE '' END) +
                                        (CASE WHEN ISNULL(cp.Ttco_Timecards, 0) = 1 THEN ', TTCO' ELSE '' END), 2,
                                        LEN((CASE WHEN ISNULL(cp.Caps_Ext_Timecards, 0) = 1 THEN ' CapsExt' ELSE '' END) +        
                                        (CASE WHEN ISNULL(cp.Etc_Timecards, 0) = 1 THEN ', ETC' ELSE '' END) +
                                        (CASE WHEN ISNULL(cp.Fps_Timecards, 0) = 1 THEN ', FPS' ELSE '' END) +
                                        (CASE WHEN ISNULL(cp.Ttco_Timecards, 0) = 1 THEN ', TTCO' ELSE '' END)) - 1)
                                    ELSE 
                                        (CASE WHEN ISNULL(cp.Caps_Ext_Timecards, 0) = 1 THEN ' CapsExt' ELSE '' END) +
                                        (CASE WHEN ISNULL(cp.Etc_Timecards, 0) = 1 THEN ', ETC' ELSE '' END) +
                                        (CASE WHEN ISNULL(cp.Fps_Timecards, 0) = 1 THEN ', FPS' ELSE '' END) +
                                        (CASE WHEN ISNULL(cp.Ttco_Timecards, 0) = 1 THEN ', TTCO' ELSE '' END)
                                    END AS timecardsVia,
                        CASE
                            WHEN LEFT(  (CASE WHEN ISNULL(cp.Etc_Onboarding, 0) = 1 THEN ' ETC' ELSE '' END) +
                                        (CASE WHEN ISNULL(cp.Fps_Onboarding, 0) = 1 THEN ', FPS' ELSE '' END) +
                                        (CASE WHEN ISNULL(cp.Ttco_Onboarding, 0) = 1 THEN ', TTCO' ELSE '' END), 1) = 'character_to_remove' 
                                        THEN SUBSTRING((CASE WHEN ISNULL(cp.Etc_Onboarding, 0) = 1 THEN ' ETC' ELSE '' END) +
                                        (CASE WHEN ISNULL(cp.Fps_Onboarding, 0) = 1 THEN ', FPS' ELSE '' END) +
                                        (CASE WHEN ISNULL(cp.Ttco_Onboarding, 0) = 1 THEN ', TTCO' ELSE '' END), 2, LEN((CASE WHEN ISNULL(cp.Etc_Onboarding, 0) = 1 THEN ' ETC' ELSE '' END) +
                                        (CASE WHEN ISNULL(cp.Fps_Onboarding, 0) = 1 THEN ', FPS' ELSE '' END) +
                                        (CASE WHEN ISNULL(cp.Ttco_Onboarding, 0) = 1 THEN ', TTCO' ELSE '' END)) - 1)
                                    ELSE 
                                        (CASE WHEN ISNULL(cp.Etc_Onboarding, 0) = 1 THEN ' ETC' ELSE '' END) +
                                        (CASE WHEN ISNULL(cp.Fps_Onboarding, 0) = 1 THEN ', FPS' ELSE '' END) +
                                        (CASE WHEN ISNULL(cp.Ttco_Onboarding, 0) = 1 THEN ', TTCO' ELSE '' END)
                                    END AS onboardingVia
        FROM   CapsPay.Pa_Batch pb
               LEFT JOIN tcnemplCount ON tcnemplCount.Batch_Id = pb.Batch_Id
               INNER JOIN CapsPay.Cl_Project proj ON proj.Project_Id = pb.Project_Id
                                                     AND proj.Is_Deleted = 0
               INNER JOIN CapsPay.Cl_Client cl ON cl.Client_Id = proj.Client_Id
                                                  AND cl.Is_Deleted = 0
               LEFT JOIN CapsPay.Hg_Contract_Type contType ON contType.Contract_Type_Id = proj.Contract_Type_Id
                                                              AND contType.Is_Deleted = 0
			   LEFT JOIN coordinator ON coordinator.Batch_Id = pb.Batch_Id
               LEFT JOIN CapsPay.Sys_Security_User pbCreatedBy ON pbCreatedBy.Security_User_Id = ISNULL(pb.Created_By, pb.Updated_By)
                                                                   AND pbCreatedBy.Is_Deleted = 0
               LEFT JOIN CapsPay.Ax_Office ofc ON ofc.Office_Id = pb.Invoice_Office_Id
                                                   AND ofc.Is_Deleted = 0
			   INNER JOIN CapsPay.Ax_Office procOfc ON procOfc.Office_Id = pb.Office_Id AND procOfc.Is_Deleted=0
               LEFT JOIN CapsPay.Sys_Security_User masterFiledBy ON masterFiledBy.Security_User_Id = pb.Master_Filed_Updated_By
               LEFT JOIN CapsPay.Sys_Security_User checkedKeyed ON checkedKeyed.Security_User_Id = pb.Checked_Keyed_Updated_By
               LEFT JOIN CapsPay.Su_Location loc ON loc.Location_Id = pb.Location_Id
               LEFT JOIN CapsPay.Cl_Client_Protocol cp ON cp.Client_Id = cl.Client_Id AND cp.Is_Deleted=0
               LEFT JOIN CapsPay.Sys_Security_User QCQAUpdatedBy ON QCQAUpdatedBy.Security_User_Id = pb.QC_QA_Updated_By
               LEFT JOIN CapsPay.Rp_Report_Group rg ON rg.Report_Group_Id = COALESCE(pb.Report_Group_Id,proj.Report_Group_Id,cl.Report_Group_Id)
        WHERE  pb.Batch_Id = @P_Batch_Id AND pb.Is_Deleted = 0 ;
		
    END;