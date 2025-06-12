SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO
  
CREATE PROCEDURE CapsPay.usp_get_view_fringes_by_timecard_header_id  
    (  
        @P_Timecard_Header_Id      BIGINT,  
        @P_IsShow_Employee_Fringes INT  
    )  
AS  
    BEGIN  
        SET NOCOUNT ON;  
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;  
  
        BEGIN TRY  
            SELECT  
                    MAX(tcf.Tc_Fringe_Id)                                    AS timecardFringeId,  
                    tcf.Fringe_Effective_Date                                AS fringeEffectiveDate,  
                    tcf.Timecard_Header_Id                                   AS timecardHeaderId,  
                    tcf.Timecard_Day_Id                                      AS timecardDayId,  
                    tcf.Fr_Fringe_Line_Id                                    AS fringeLineId,  
                    tcf.Multiplier_Code                                      AS multiplierCode,  
                    fl.Is_Pay_To_Employee                                    AS isPayToEmployee,  
                    fl.Is_Bill_To_Client                                     AS isBillToClient,  
                    CONCAT(FORMAT(tcd.G_Date, 'MM/dd'), ' ', fr.Fringe_Code) AS fringeDescription,  
                    CONCAT(  
                              ft.Fringe_Type, CASE  
                                                  WHEN ft.Fringe_Sub_Type > ''  
                                                      THEN  
                                                      CONCAT(' - ', ft.Fringe_Sub_Type)  
                                                  ELSE  
                                                      ''  
                                              END, CASE  
                                                       WHEN fl.Is_Pay_To_Employee = 1  
                                                           THEN  
                                                           ' (Employee)'  
                                                       WHEN fl.Is_Bill_To_Client = 1  
                                                           THEN  
                                                           ' (Employer)'  
                                                       ELSE  
                                                           ' (Accrue)'  
                                                   END,  
                              CASE  
                                  WHEN tcf.Er_Match_Max_Percent > 0  
                                      THEN  
                                      CONCAT(  
                                                tcf.Multiplier_Code, ' @ ', tcf.Fringe_Quantity, ' X ', tcf.Fringe_Rate,  
                                                ' X ', tcf.Er_Match_Max_Percent  
                                            )  
                                  ELSE  
                                      CONCAT(tcf.Multiplier_Code, ' @ ', tcf.Fringe_Quantity, ' X ', tcf.Fringe_Rate)  
                              END  
                          )                                                  AS fringeDescription2,  
                    tcf.Fringe_Rate                                          AS fringeRate,  
                    tcf.Calc_By                                              AS calculatedBy,  
                    tcf.Fringe_Quantity                                      AS fringeQuantity,  
                    tcf.Fringe_Amount                                        AS fringeAmount,  
                    tcf.Tk1_Val                                              AS tk1Value,  
                    tcf.Tk2_Val                                              AS tk2Value,  
                    tcf.Tk3_Val                                              AS tk3Value,  
                    tcf.Tk4_Val                                              AS tk4Value,  
                    tcf.Tk5_Val                                              AS tk5Value,  
                    tcf.Tk6_Val                                              AS tk6Value,  
 tcf.Tk7_Val                                              AS tk7Value,  
                    tcf.Tk8_Val                                              AS tk8Value,  
                    tcf.Tk9_Val                                              AS tk9Value,  
                    tcf.Tk10_Val                                             AS tk10Value,  
                    tcf.Is_Deleted                                           AS deleted,  
                    tcf.Update_Count                                         AS updateCount,  
                    tcf.Updated_By                                           AS updateUser  
            FROM  
                    CapsPay.Tc_Fringe       tcf WITH (NOLOCK)  
                INNER JOIN  
                    CapsPay.Fr_Fringe_Line  fl WITH (NOLOCK)  
                        ON fl.Fr_Fringe_Line_Id = tcf.Fr_Fringe_Line_Id  
                INNER JOIN  
                    CapsPay.Fr_Fringe_Type  ft WITH (NOLOCK)  
                        ON ft.Fr_Fringe_Type_Id = fl.Fr_Fringe_Type_Id  
                           AND ft.Is_Deleted = 0  
                INNER JOIN  
                    CapsPay.Fr_Fringe_Rule  fr WITH (NOLOCK)  
                        ON fr.Fr_Fringe_Rule_Id = fl.Fr_Fringe_Rule_Id  
                           AND fr.Is_Deleted = 0  
                LEFT OUTER JOIN  
                    CapsPay.Tc_Timecard_Day tcd WITH (NOLOCK)  
                        ON tcd.Timecard_Day_Id = tcf.Timecard_Day_Id  
                           AND tcd.Is_Deleted = 0  
            WHERE  
                    tcf.Timecard_Header_Id = @P_Timecard_Header_Id  
                    AND tcf.Fringe_Amount != 0  
                    AND tcf.Is_Deleted = 0  
                    AND  
                        (  
                            (fl.Is_Pay_To_Employee = 0)  
                            OR 1 = @P_IsShow_Employee_Fringes  
                        )  
            GROUP BY  
                    tcf.Fringe_Effective_Date,  
                    tcf.Timecard_Header_Id,  
                    tcf.Timecard_Day_Id,  
                    tcf.Fr_Fringe_Line_Id,  
                    tcf.Multiplier_Code,  
                    fl.Is_Pay_To_Employee,  
                    fl.Is_Bill_To_Client,  
                    CONCAT(FORMAT(tcd.G_Date, 'MM/dd'), ' ', fr.Fringe_Code),  
                    CONCAT(  
                              ft.Fringe_Type, CASE  
                                                  WHEN ft.Fringe_Sub_Type > ''  
                                                      THEN  
                                                      CONCAT(' - ', ft.Fringe_Sub_Type)  
                                                  ELSE  
                                                      ''  
                                              END, CASE  
                                                       WHEN fl.Is_Pay_To_Employee = 1  
                                                           THEN  
                                                           ' (Employee)'  
                                                       WHEN fl.Is_Bill_To_Client = 1  
                                                           THEN  
                                                           ' (Employer)'  
                                                       ELSE  
                                                           ' (Accrue)'  
                                                   END,  
                              CASE  
                                  WHEN tcf.Er_Match_Max_Percent > 0  
                                      THEN  
                                      CONCAT(  
                                                tcf.Multiplier_Code, ' @ ', tcf.Fringe_Quantity, ' X ', tcf.Fringe_Rate,  
                                                ' X ', tcf.Er_Match_Max_Percent  
                                            )  
                                  ELSE  
                                      CONCAT(tcf.Multiplier_Code, ' @ ', tcf.Fringe_Quantity, ' X ', tcf.Fringe_Rate)  
                              END  
                          ),  
                    tcf.Fringe_Rate,  
                    tcf.Calc_By,  
                    tcf.Fringe_Quantity,  
                    tcf.Fringe_Amount,  
                    tcf.Tk1_Val,  
                    tcf.Tk2_Val,  
                    tcf.Tk3_Val,  
                    tcf.Tk4_Val,  
                    tcf.Tk5_Val,  
                    tcf.Tk6_Val,  
                    tcf.Tk7_Val,  
                    tcf.Tk8_Val,  
                    tcf.Tk9_Val,  
                    tcf.Tk10_Val,  
                    tcf.Is_Deleted,  
                    tcf.Update_Count,  
                    tcf.Updated_By;  
        END TRY  
        BEGIN CATCH  
            DECLARE @ErrorMessage NVARCHAR(4000);  
            DECLARE @ErrorSeverity INT;  
            DECLARE @ErrorState INT;  
  
            SET @ErrorMessage  
                = CONCAT(  
                            'Error occured in procedure ', ISNULL(ERROR_PROCEDURE(), 'no sproc'), ' at line number ',  
                            ISNULL(ERROR_NUMBER(), '0'), ' and error message is ', ERROR_MESSAGE()  
                        );  
            SET @ErrorSeverity = ERROR_SEVERITY();  
            SET @ErrorState = ERROR_STATE();  
  
            RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);  
        END CATCH;  
    END;