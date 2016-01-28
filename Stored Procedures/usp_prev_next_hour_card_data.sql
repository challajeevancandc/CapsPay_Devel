DROP PROCEDURE CapsPay.usp_prev_next_hour_card_data

GO

CREATE PROCEDURE CapsPay.usp_prev_next_hour_card_data (@p_batch_id           BIGINT,
                                                       @p_Timecard_header_Id BIGINT,
                                                       @p_Last_Name          VARCHAR(45),
                                                       @p_show_flagged       BIT,
                                                       @p_show_errors        BIT,
                                                       @p_show_notes         BIT,
                                                       @p_order_by           VARCHAR(100),
											@p_is_client_user BIT,
											@p_PageOffset		  INT,
											@p_PageLimit		  INT,
                                                       @p_move               SMALLINT) -- -2 First, 2 Last, -1 Prev, 1 Next
AS
  BEGIN
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      DECLARE @v_Timecard_header_Id BIGINT

      IF OBJECT_ID('tempdb..#tmp_tc') IS NOT NULL
        DROP TABLE #tmp_tc

      CREATE TABLE #tmp_tc
        (
           row_id               INT IDENTITY,
           lastname             VARCHAR(45),
           firstname            VARCHAR(45),
           ssn                  VARCHAR(10),
           startofweek          DATE,
           occupationcode       VARCHAR(20),
           jobtitle             VARCHAR(255),
           totalgross           DECIMAL(20, 2),
           estimatedgross       DECIMAL(20, 2),
           timecardtype         VARCHAR(5),
           previoustimecardtype VARCHAR(5),
           batchid              BIGINT,
           projectemployeeid    INT,
           occupationid         INT,
           timecardheaderid     BIGINT,
           deleted              BIT,
           updatecount          INT,
           updateuser           INT,
           isflagged            BIT,
           checkmemo            VARCHAR(45),
           batchadjustedfrom    BIGINT,
           batchadjustedto      BIGINT,
           notes                INT,
           eoremployeeid        INT,
           payfrequency         VARCHAR(2),
           workperiod           VARCHAR(2),
           adjustmenttype       VARCHAR(15),
           voidtype             VARCHAR(10),
           unions               VARCHAR(8000)
        )

      INSERT INTO #tmp_tc
      EXEC [CapsPay].[usp_get_timecard_list]
        @p_batch_id=@p_batch_id,
        @p_Last_Name=@p_Last_Name,
        @p_show_flagged=@p_show_flagged,
        @p_show_errors=@p_show_errors,
        @p_show_notes=@p_show_notes,
        @p_order_by=@p_order_by,
	   @p_is_client_user=@p_is_client_user,
        @p_PageOffset=@p_PageOffset,
        @p_PageLimit=@p_PageLimit

      IF(@p_move = 1)
        BEGIN
            SELECT TOP 1 @v_Timecard_header_Id = t.timecardheaderid
            FROM   #tmp_tc t
            JOIN   #tmp_tc o ON t.row_id > o.row_id
            WHERE  t.timecardtype = 'HRC'
                   AND o.timecardheaderid = @p_Timecard_header_Id
		  ORDER BY t.row_id
        END
      ELSE IF (@p_move = -1)
        BEGIN
            SELECT TOP 1 @v_Timecard_header_Id = t.timecardheaderid
            FROM   #tmp_tc t
            JOIN   #tmp_tc o ON t.row_id < o.row_id
            WHERE  t.timecardtype = 'HRC'
                   AND o.timecardheaderid = @p_Timecard_header_Id
		  ORDER BY t.row_id DESC
        END
      ELSE IF (@p_move = -2)
        BEGIN
            SELECT TOP 1 @v_Timecard_header_Id = t.timecardheaderid
            FROM   #tmp_tc t
            WHERE  t.timecardtype = 'HRC'
            ORDER  BY
              t.row_id
        END
      ELSE IF (@p_move = 2)
        BEGIN
            SELECT TOP 1 @v_Timecard_header_Id = t.timecardheaderid
            FROM   #tmp_tc t
            WHERE  t.timecardtype = 'HRC'
            ORDER  BY
              t.row_id DESC
        END

      EXEC CapsPay.usp_get_hour_card_data
        @v_Timecard_header_Id
  END 
