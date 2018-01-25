SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[vi_interface_fix_zip_codes] (@Idinterface_Batch BIGINT)
AS
  BEGIN
      DECLARE
        @Idclient             BIGINT,
        @Idproject            BIGINT,
        @Idbatch              BIGINT,
        @Earnings_Code        VARCHAR(40),
        @Idcontract           BIGINT,
        @Idinterface_Timecard BIGINT,
        @Idtimecard_Header    BIGINT,
        @Paid_Rate            DECIMAL(16, 4),
        @Performance_Type     VARCHAR(20),
        @Work_Start_Date      DATE,
        @Work_State           VARCHAR(2),
        @Work_Zip             VARCHAR(10);
      DECLARE
        @Idlocation         BIGINT,
        @Idproject_Location BIGINT;
  /*
  SELECT * FROM vi_interface_batch where idInterface_batch = 11810;
  SELECT * FROM vi_interface_timecard where idInterface_batch = 11810 and work_state = 'PA';
  SELECT * FROM pc_pay_card_gross where idtimecard_header in (2657577, 2657593);
  select * from cl_project_location where idproject_location = 62575;
  EXEC vi_interface_fix_zip_codes 11810;
  EXEC CapsPay.vi_interface_fix_zip_codes 11966;
  SET ANSI_PADDING OFF
  GO
  PRINT 'Testing with ANSI_PADDING OFF'
  GO
  
  CREATE TABLE t2 
  (charcol char(16) NULL, 
  varcharcol varchar(16) NULL, 
  varbinarycol varbinary(8))
  GO
  INSERT INTO t2 VALUES ('No blanks', 'No blanks', 0x00ee)
  INSERT INTO t2 VALUES ('Trailing blank ', 'Trailing blank ', 0x00ee00)
  
  SELECT 'CHAR'='>' + charcol + '<', 'VARCHAR'='>' + varcharcol + '<',
     varbinarycol
  FROM t2
  GO
  
  DROP TABLE t1
  DROP TABLE t2
  GO
  
  
  select top 5 * from vi_interface_timecard
  */
      -- DECLARE @idInterface_batch BIGINT;
      -- SET @idInterface_batch = 11960;
      DECLARE C1 CURSOR FOR
        SELECT b.client_id AS idClient,
               b.project_id AS idProject,
               b.batch_id AS idBatch,
               tc.earnings_code,
               tc.contract_id AS idContract,
               tc.interface_timecard_id,
               tc.timecard_header_id,
               tc.paid_rate,
               tc.performance_type,
               tc.work_start_date,
               tc.work_state,
               tc.work_zip
        FROM   Capspay.Vi_Interface_Batch b
        JOIN   Capspay.Vi_Interface_Timecard tc ON b.interface_batch_id = tc.interface_batch_id
                                                   AND b.is_deleted = 0
                                                   AND tc.is_deleted = 0
                                                   AND b.interface_batch_id = @Idinterface_Batch
                                                   AND tc.interface_batch_id = @Idinterface_Batch;

      OPEN C1;

      FETCH Next FROM C1 INTO @Idclient,
                              @Idproject,
                              @Idbatch,
                              @Earnings_Code,
                              @Idcontract,
                              @Idinterface_Timecard,
                              @Idtimecard_Header,
                              @Paid_Rate,
                              @Performance_Type,
                              @Work_Start_Date,
                              @Work_State,
                              @Work_Zip;

      WHILE @@FETCH_STATUS = 0
        BEGIN
            SELECT     TOP 1 @Idproject_Location = t1.project_location_id,
                             @Idlocation = t1.location_id
            FROM       Capspay.Cl_Project_Location t1
            INNER JOIN Capspay.Su_Location sul ON sul.location_id = t1.location_id
            WHERE      t1.is_deleted = 0
                       AND sul.is_deleted = 0
                       AND t1.project_id = @Idproject
                       AND t1.state = @Work_State
                       AND t1.zip = @Work_Zip;

            IF @Idlocation IS NULL
               AND @Work_Zip IS NOT NULL
              BEGIN
                  SELECT     TOP 1 @Idproject_Location = t1.project_location_id,
                                   @Idlocation = t1.location_id,
                                   @Work_State = t1.state
                  FROM       Capspay.Cl_Project_Location t1
                  INNER JOIN Capspay.Su_Location sul ON sul.location_id = t1.location_id
                  WHERE      t1.is_deleted = 0
                             AND sul.is_deleted = 0
                             AND t1.project_id = @Idproject
                             AND t1.zip = @Work_Zip;
              END;

            IF @Idlocation IS NOT NULL
               AND (@Earnings_Code != '193'
                    AND @Earnings_Code != '192'
                    AND @Earnings_Code != 'PD'
                    AND @Earnings_Code != 'ADV')
              BEGIN
                  UPDATE [CapsPay].Tc_Timecard_Gross
                  SET    location_id = @Idlocation,
                         project_location_id = @Idproject_Location,
                         work_state = @Work_State
                  WHERE  timecard_header_id = @Idtimecard_Header
                         -- AND idBatch = @idBatch
                         AND work_start_date = @Work_Start_Date
                         AND contract_id = @Idcontract
                         AND is_deleted = 0;
              END;

            PRINT concat('rows updated: ', CONVERT(VARCHAR(20), @@ROWCOUNT));

            FETCH Next FROM C1 INTO @Idclient,
                                    @Idproject,
                                    @Idbatch,
                                    @Earnings_Code,
                                    @Idcontract,
                                    @Idinterface_Timecard,
                                    @Idtimecard_Header,
                                    @Paid_Rate,
                                    @Performance_Type,
                                    @Work_Start_Date,
                                    @Work_State,
                                    @Work_Zip;
        END;

      CLOSE C1;

      DEALLOCATE C1;
  END; 



GO
