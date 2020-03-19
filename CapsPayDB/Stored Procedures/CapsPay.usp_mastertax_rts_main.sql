SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [CapsPay].[usp_mastertax_rts_main]
(
	@P_Quarter_Start_Date DATETIME,
	@P_Quarter_End_Date DATETIME,
	@P_E_Mail_List VARCHAR(MAX),
	@P_User_Id BIGINT
)
AS
BEGIN
/*
select * from zz_tables.sui_601;
DECLARE @RC int
DECLARE @P_Quarter_Start_Date datetime = '2018-01-01 00:00:00'
DECLARE @P_Quarter_End_Date datetime = '2018-03-31 23:59:59'
DECLARE @P_E_Mail_List varchar(max) = 'dwayne.bilka@castandcrew.com'
DECLARE @P_User_Id bigint = 707

EXECUTE @RC = [CapsPay].[Usp_Mastertax_RTS_Main] 
   @P_Quarter_Start_Date
  ,@P_Quarter_End_Date
  ,@P_E_Mail_List
  ,@P_User_Id
GO

SELECT CASE WHEN DATEPART(MONTH, GETDATE()) BETWEEN 1 AND 1 THEN 4TH QUARTER 
ELSE WHEN BETWEEN 2 AND 4 THEN 1ST QUARTER
ELSE WHEN BETWEEN 5 AND 7 THEN 2ND QUARTER
ELSE WHEN BETWEEN 8 AND 10 THEN 3RD QUARTER
ELSE WHEN BETWEEN 11 AND 12 THEN 4TH QUARTER
SELECT DATEPART(QUARTER, GETDATE())
SELECT DATEPART(YEAR, GETDATE())



*/
	IF @P_Quarter_Start_Date IS NULL
		SET @P_Quarter_Start_Date = CONVERT(DATETIME, '2018-01-01 00:00:00');
	IF @P_Quarter_End_Date IS NULL
		SET @P_Quarter_End_Date = CONVERT(DATETIME, '2018-03-31 23:59:59');
	IF @P_E_Mail_List IS NULL
		SET @P_E_Mail_List = 'dwayne.bilka@castandcrew.com';
	IF @P_User_Id IS NULL
		SET @P_User_Id = 707;
	EXEC [CapsPay].[usp_mastertax_rts_ddl] @P_Quarter_Start_Date, @P_Quarter_End_Date, @P_E_Mail_List, @P_User_Id;
	EXEC [CapsPay].[usp_mastertax_rts_sui_stats] @P_Quarter_Start_Date, @P_Quarter_End_Date, @P_E_Mail_List, @P_User_Id;
	EXEC [CapsPay].[usp_mastertax_rts_fui_stats] @P_Quarter_Start_Date, @P_Quarter_End_Date, @P_E_Mail_List, @P_User_Id;
	EXEC [CapsPay].[usp_mastertax_rts_local_stats] @P_Quarter_Start_Date, @P_Quarter_End_Date, @P_E_Mail_List, @P_User_Id;
	EXEC [CapsPay].[usp_mastertax_rts_sui_wages] @P_Quarter_Start_Date, @P_Quarter_End_Date, @P_E_Mail_List, @P_User_Id;
	EXEC [CapsPay].[usp_mastertax_rts_sui_wages_ytd] @P_Quarter_Start_Date, @P_Quarter_End_Date, @P_E_Mail_List, @P_User_Id;
	EXEC [CapsPay].[usp_mastertax_rts_ny_sui_wages_ytd] @P_Quarter_Start_Date, @P_Quarter_End_Date, @P_E_Mail_List, @P_User_Id;
	EXEC [CapsPay].[usp_mastertax_rts_sui_600] @P_Quarter_Start_Date, @P_Quarter_End_Date, @P_E_Mail_List, @P_User_Id;
	EXEC [CapsPay].[usp_mastertax_rts_sui_601] @P_Quarter_Start_Date, @P_Quarter_End_Date, @P_E_Mail_List, @P_User_Id;
END

GO
GRANT EXECUTE ON  [CapsPay].[usp_mastertax_rts_main] TO [db_executor]
GO
