CREATE PROCEDURE CapsPay.rp_nypfl_eligibility_report
@P_Eor_Id TINYINT  ,
        @P_Check_Start_Date DATE ,
        @P_Check_End_Date DATE ,
        @P_Opt_Out_Emp_Only BIT ,
        @P_SSN VARCHAR(20) 
AS
BEGIN
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    DECLARE @V_Eor_Id TINYINT = @P_Eor_Id;
    DECLARE @V_Check_Start_Date DATE = @P_Check_Start_Date;
    DECLARE @V_Check_End_Date DATE = ISNULL(
                                               @P_Check_End_Date ,
                                               @P_Check_Start_Date
                                           );
    DECLARE @V_Opt_Out_Emp_Only BIT = @P_Opt_Out_Emp_Only;
    DECLARE @V_SSN VARCHAR(20) = @P_SSN;

    IF OBJECT_ID('tempdb..#tmp') IS NOT NULL
        DROP TABLE #tmp;

    CREATE TABLE #tmp
        (
            Corp_Code VARCHAR(10) ,
            SSN VARCHAR(20) ,
            Eor_Employee_Id INT ,
            Last_Name VARCHAR(50) ,
            First_Name VARCHAR(50) ,
            nonrangeworkdates DATE ,
            rangedays INT ,
            last12nonrangedates DATE ,
            last12rangedays INT
        );

    INSERT INTO #tmp (   Corp_Code ,
                         SSN ,
                         Eor_Employee_Id ,
                         Last_Name ,
                         First_Name ,
                         nonrangeworkdates ,
                         rangedays ,
                         last12nonrangedates ,
                         last12rangedays
                     )
                SELECT DISTINCT eor.Corp_Code ,
                       ps.Ssn ,
                       ps.Eor_Employee_Id ,
                       ps.Last_Name ,
                       ps.First_Name ,
                       IIF(ISNULL(tch.Timecard_Type_Id, 0) != 5 ,
                           tcg.Work_Start_Date,
                           IIF(
                               ISNULL(tch.Timecard_Type_Id, 0) = 5
                               AND tcg.Work_Start_Date = tcg.Work_End_Date ,
                               tcg.Work_Start_Date,
                               NULL)) AS nonrangedates ,
                       IIF(
                           ISNULL(tch.Timecard_Type_Id, 0) = 5
                           AND ISNULL(tcg.Work_Start_Date, '') != ISNULL(
                                                                            tcg.Work_End_Date ,
                                                                            ''
                                                                        ) ,
                           DATEDIFF(
                                       DAY ,
                                       tcg.Work_Start_Date,
                                       tcg.Work_End_Date
                                   ) + 1,
                           0) AS rangedays ,
                       IIF(
                           tcg.Work_Start_Date >= DATEADD(
                                                             MONTH ,
                                                             -12,
                                                             GETDATE()
                                                         ) ,
                           IIF(ISNULL(tch.Timecard_Type_Id, 0) != 5 ,
                               tcg.Work_Start_Date,
                               IIF(
                                   ISNULL(tch.Timecard_Type_Id, 0) = 5
                                   AND tcg.Work_Start_Date = tcg.Work_End_Date ,
                                   tcg.Work_Start_Date,
                                   NULL)),
                           NULL) AS last12nonrangedates ,
                       IIF(
                           tcg.Work_Start_Date >= DATEADD(
                                                             MONTH ,
                                                             -12,
                                                             GETDATE()
                                                         ) ,
                           IIF(
                               ISNULL(tch.Timecard_Type_Id, 0) = 5
                               AND ISNULL(tcg.Work_Start_Date, '') != ISNULL(
                                                                                tcg.Work_End_Date ,
                                                                                ''
                                                                            ) ,
                               DATEDIFF(
                                           DAY ,
                                           tcg.Work_Start_Date,
                                           tcg.Work_End_Date
                                       ) + 1,
                               0),
                           0) AS last12rangedays
                FROM   CapsPay.Ps_Pay_Sheet ps
                       JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                                              AND tch.Is_Deleted = 0
                       JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                                                             AND tcg.Is_Deleted = 0
                       JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                                                           AND ig.Is_Deleted = 0
                       JOIN CapsPay.Aa_Eor eor ON eor.Eor_Id = ig.Eor_Id
                WHERE  ps.Is_Deleted = 0
                       AND ig.Is_Sent_To_Accounting = 1
                       AND ig.Eor_Id = @V_Eor_Id
                       AND (   @V_Check_Start_Date IS NULL
                               OR ps.Pay_Date
                       BETWEEN @P_Check_Start_Date AND @P_Check_End_Date
                           )
                       AND (   @V_SSN IS NULL
                               OR ps.Ssn = @V_SSN
                           )
                       AND (   ISNULL(@P_Opt_Out_Emp_Only, 0) = 0
                               OR EXISTS (   SELECT 1
                                             FROM   CapsPay.Eo_Eor_Employee_Head_Tax_Opt_Out emphto
                                             WHERE  ps.Eor_Employee_Id = emphto.Eor_Employee_Id
                                                    AND emphto.Is_Deleted = 0
                                         )
                           );


    SELECT   t.Corp_Code ,
             t.SSN ,
             t.Eor_Employee_Id ,
             t.Last_Name ,
             t.First_Name ,
             IIF(@P_Check_Start_Date IS NOT NULL,COUNT(DISTINCT t.nonrangeworkdates) + SUM(t.rangedays),
             COUNT(DISTINCT t.last12nonrangedates) + SUM(t.last12rangedays)) AS last12numdays ,
             IIF(
                 ( IIF(@P_Check_Start_Date IS NOT NULL,COUNT(DISTINCT t.nonrangeworkdates) + SUM(t.rangedays),
             COUNT(DISTINCT t.last12nonrangedates) + SUM(t.last12rangedays))
                 ) >= 175 ,
                 1 ,
                 0) AS IsEligible ,
             IIF(MAX(emphto.Eor_Employee_Head_Tax_Opt_Out_Id) IS NOT NULL, 1, 0) OptOut ,
             MAX(emphto.Effective_Date) OptOutEffDate
    FROM     #tmp t
             LEFT JOIN CapsPay.Eo_Eor_Employee_Head_Tax_Opt_Out emphto ON emphto.Eor_Employee_Id = t.Eor_Employee_Id
                                                                          AND emphto.Is_Deleted = 0
             LEFT JOIN CapsPay.Pr_Tax_Non_Symmetry ptn ON ptn.Tax_Non_Symmetry_Id = emphto.Tax_Non_Symmetry_Id
                                                          AND ptn.Is_Deleted = 0
             LEFT JOIN CapsPay.Pr_Tax_Type pt ON pt.Tax_Type_Id = ptn.Tax_Type_Id
                                                 AND pt.Is_Deleted = 0
                                                 AND pt.Description = 'NY Paid Family Leave'
    GROUP BY t.Corp_Code ,
             t.SSN ,
             t.Eor_Employee_Id ,
             t.Last_Name ,
             t.First_Name;


    IF OBJECT_ID('tempdb..#tmp') IS NOT NULL
        DROP TABLE #tmp;
END;