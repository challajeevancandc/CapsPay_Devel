SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

CREATE  PROCEDURE [CapsPay].[rp_stt_get_dates_list] @pDateStart DATE,
	@pDateEnd DATE 
AS

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

BEGIN
-- This procedure was converted on Wed Feb 18 22:27:27 2015 using Ispirer SQLWays 6.0 Build 2631 64bit Licensed to CAPS Payroll - David Lee - US (Professional License, Ispirer SQLWays 6.0 MySQL to MSSQLServer Database Migration Tool, 200 GB, 3000 Tables, 175000 LOC, 12 Months, 20150815).

-- --------------------------------------------------------------------------------
-- History:
--
--		10/15/13 - Jack Gaw - Created procedure
--
--		call rp_stt_get_dates_list ('2013-01-01', '2013-01-15');
--
-- --------------------------------------------------------------------------------
   DECLARE @vDateIncrement DATE
   SET @vDateIncrement = @pDateStart
   --IF EXISTS(SELECT * FROM dbo.sysobjects WHERE id = object_id(N'#stt_dates_list') AND OBJECTPROPERTY(id,N'ISUSERTABLE') = 1)
   --   DROP TABLE   #stt_dates_list
   --CREATE TABLE #stt_dates_list 
   --(
   --   date_value  DATE
   --)
   INSERT INTO #stt_dates_list(date_value)
VALUES(@vDateIncrement)

   WHILE @vDateIncrement < @pDateEnd
   BEGIN
      SET @vDateIncrement = DATEADD(DAY,1,@vDateIncrement)
      INSERT INTO #stt_dates_list(date_value)
	VALUES(@vDateIncrement)
   END
END

GO
GRANT EXECUTE ON  [CapsPay].[rp_stt_get_dates_list] TO [db_executor]
GO
