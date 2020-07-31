SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [CapsPay].[usp_reject_etc_batch] (@P_Batch_Id BIGINT,
                                                  @P_User_Id  INT)
AS
       SET NOCOUNT ON;
     SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	 SET XACT_ABORT ON;
  BEGIN

         DECLARE @v_sqlstatement NVARCHAR(MAX);
         DECLARE @v_linked_servername NVARCHAR(MAX);

             IF @@SERVERNAME = 'CHQWVPCPSQL01\CAPSPAY'
            BEGIN
                SET @v_linked_servername = 'ETCPROD';
        END;
            ELSE
            IF @@SERVERNAME = 'CHQWVSCPSQL01\CAPSPAY'
                BEGIN
                    SET @v_linked_servername = 'ETCSTAGE';
            END;
                ELSE
                IF @@SERVERNAME = 'CHQWVUCPSQL01\CAPSPAY'
                    BEGIN
                        SET @v_linked_servername = 'ETCUAT';
                END;
                    ELSE
                    IF @@SERVERNAME = 'CHQWVQCPSQL01\CAPSPAY'
                        BEGIN
                            SET @v_linked_servername = 'ETCQA';
                    END;
                                 ELSE
                    IF @@SERVERNAME = 'CHQWVDCPSQL01\CAPSPAY'
                        BEGIN
                            SET @v_linked_servername = 'ETCDEV';
                    END;

					UPDATE  CapsPay.pa_batch
                    SET     batch_status = 'Submitted',
                               is_rxd_from_client = 0,
                            updated_on = GETDATE(),
                            updated_by = @P_User_Id,
                            is_reviewed = 0
                    WHERE   batch_id = @P_Batch_Id
                            AND batch_status NOT IN ( 'Invoiced' )
             
         
                      SET @v_sqlstatement = 'UPDATE '+@v_linked_servername+'.etc.dbo.Batch
                      SET BatchStatus = ''Open''
                      WHERE CapsPayBatchID = '+convert(varchar(100),@P_Batch_Id)


                      EXEC sp_executesql @v_sqlstatement;

                      SET @v_sqlstatement = NULL;


                      IF(ISNULL(@v_linked_servername,'') in ('ETCDEV','ETCQA'))
						BEGIN
							SELECT 'Capspay.tech@CastandCrew.com' AS projectadminemail, '' AS ccaddress,
							CASE WHEN ISNULL(@v_linked_servername,'') IN ('ETCDEV') THEN 'ETCDEV' ELSE 'ETCQA' END as subject
						END
					  ELSE IF (ISNULL(@v_linked_servername,'') in ('ETCSTAGE'))
						BEGIN
							SELECT 'SystemTesters@capspayroll.com' AS projectadminemail, 'Capspay.tech@CastandCrew.com' AS ccaddress,
							'ETCSTAGE' AS subject
					    END
                      ELSE
						BEGIN
                      
                     SET @v_sqlstatement = 'SELECT DISTINCT ee.Email AS projectadminemail,CASE WHEN '''+@v_linked_servername+''' in (''ETCDEV'',''ETCQA'') then ''Capspay.tech@CastandCrew.com''
                      when '''+@v_linked_servername+'''=''ETCSTAGE'' then ''SystemTesters@capspayroll.com'' else '''' end as ccaddress,''ETCSTAGE'' AS subject
             FROM '+@v_linked_servername+'.etc.dbo.Employee ee
                    JOIN '+@v_linked_servername+'.etc.dbo.EmployeeRole er 
                      ON er.EmployeeID = ee.EmployeeID AND er.IsActive = 1
                    JOIN '+@v_linked_servername+'.etc.dbo.Batch batch
                      ON batch.ProjectID = er.ProjectID 
             WHERE  batch.CapsPayBatchID = '+convert(varchar(100),@P_Batch_Id)+
                    ' AND er.Role = ''ProjectAdmin''
                                 AND ee.IsDeleted = 0
                                 UNION ALL

            SELECT DISTINCT ee.Email AS timecardapproveremail,
                    '''' as ccaddress,'''' as subject
             FROM '+@v_linked_servername+'.etc.dbo.Employee ee
                    JOIN '+@v_linked_servername+'.etc.dbo.TimecardApprover tar 
                      ON tar.EmployeeId = ee.EmployeeID
                    JOIN '+@v_linked_servername+'.etc.dbo.Batch batch
                      ON batch.ProjectID = tar.ProjectID 
             WHERE  batch.CapsPayBatchID = '+convert(varchar(100),@P_Batch_Id)+
                    ' AND ee.IsDeleted = 0'

             EXEC sp_executesql @v_sqlstatement;
			 END      
  END
  SET XACT_ABORT ON;
