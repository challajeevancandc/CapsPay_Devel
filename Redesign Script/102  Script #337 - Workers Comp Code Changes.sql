DECLARE
  @Len_Wc_Code       INT,
  @I                 INT=1,
  @J                 INT=1,
  @Tbl_Row_Count     INT,
  @Numeric_Max_Index INT,
  @Char_Min_Index    INT,
  @Is_Char           INT

BEGIN
SET NOCOUNT ON
    SET @Tbl_Row_Count=(SELECT COUNT(*)
                        FROM   Capspay.Cf_Wc_Code)

    IF OBJECT_ID('tempdb..#tmp_cf_wc_code') IS NOT NULL
      DROP TABLE #tmp_cf_wc_code

    CREATE TABLE #tmp_cf_wc_code
      (
         wc_code_id    SMALLINT,
         wc_code       VARCHAR(10),
         [description] VARCHAR(40),
         is_deleted    BIT,
         update_count  INT,
         updated_on    DATETIME,
         updated_by    INT,
         sub_wc_code   VARCHAR(10) NULL,
         orig_wc_code  VARCHAR(10)
      )

    IF OBJECT_ID('tempdb..#tmp') IS NOT NULL
      DROP TABLE #tmp

    SELECT *,
           row_number()
             OVER(
               ORDER BY wc_code_id ASC) AS rownum
    INTO   #tmp
    FROM   Capspay.Cf_Wc_Code

    WHILE (@I <= @Tbl_Row_Count)
      BEGIN
          SET @Len_Wc_Code=(SELECT LEN(wc_code)
                            FROM   #tmp
                            WHERE  rownum = @I)

          WHILE (@J <= @Len_Wc_Code)
            BEGIN
                SELECT @Is_Char = 1,
                       @Numeric_Max_Index = @J - 1,
                       @Char_Min_Index = @J
                FROM   #tmp
                WHERE  rownum = @I
                       AND isnumeric(SUBSTRING(wc_code, 1, @J)) = 0

                IF (@Is_Char IS NULL)
                  BEGIN
                      SET @J=@J + 1
                  END
                ELSE IF(@Is_Char = 1)
                  BEGIN
                      INSERT INTO #tmp_cf_wc_code
                                  (wc_code_id,
                                   wc_code,
                                   description,
                                   is_deleted,
                                   update_count,
                                   updated_on,
                                   updated_by,
                                   sub_wc_code,
                                   orig_wc_code)
                      SELECT wc_code_id,
                             SUBSTRING(wc_code, 1, @Numeric_Max_Index) AS numeric_part,
                             description,
                             is_deleted,
                             update_count,
                             updated_on,
                             updated_by,
                             SUBSTRING(wc_code, @Char_Min_Index, @Len_Wc_Code) AS string_part,
                             wc_code
                      FROM   #tmp
                      WHERE  rownum = @I

                      SET @J=1
                      SET @Is_Char=NULL

                      GOTO T
                  END
            END

          T:
		SET @J=1
          SET @I=@I + 1
      END
END


SELECT *
INTO   Capspay.Cf_Wc_Code_Bkp
FROM   Capspay.Cf_Wc_Code


SELECT *
INTO   Capspay.Cf_Wc_State_Bkp
FROM   Capspay.Cf_Wc_State



ALTER TABLE Capspay.Cf_Wc_State
  ADD sub_wc_code VARCHAR(20)


UPDATE Capspay.Cf_Wc_State
SET    sub_wc_code = wc.sub_wc_code
FROM   Capspay.Cf_Wc_State ws
       JOIN #tmp_cf_wc_code wc ON wc.wc_code_id = ws.wc_code_id



--Alter table CapsPay.Cf_Wc_State DROP Constraint FK_Cf_Wc_State_Wc_Code_Id_Cf_Wc_Code


SELECT *,NULL AS new_wc_code_id
INTO #tmp_cf_wc_code_final
FROM #tmp_cf_wc_code

INSERT INTO #tmp_cf_wc_code_final
        ( wc_code_id ,
          wc_code ,
          description ,
          is_deleted ,
          update_count ,
          updated_on ,
          updated_by ,
          sub_wc_code ,
          orig_wc_code
        )

SELECT c.wc_code_id ,
          c.wc_code ,
          c.description ,
          c.is_deleted ,
          c.update_count ,
          c.updated_on ,
          c.updated_by ,
          NULL AS sub_wc_code ,
          c.wc_code AS orig_wc_code
FROM CapsPay.Cf_Wc_Code c
LEFT OUTER JOIN #tmp_cf_wc_code t ON t.wc_code_id = c.Wc_Code_Id
WHERE t.wc_code_id IS null


TRUNCATE TABLE Capspay.Cf_Wc_Code

--ALTER TABLE CapsPay.Cf_Wc_Code ALTER COLUMN Wc_Code INT

SET IDENTITY_INSERT Capspay.Cf_wc_code ON

INSERT INTO Capspay.Cf_Wc_Code
            (wc_code_id,
             wc_code,
             description,
             is_deleted,
             update_count,
             updated_on,
             updated_by)
SELECT row_number()
         OVER(
           ORDER BY wc_code) AS Wc_Code_Id,
       wc_code,
       NULL AS description,--Description,
       is_deleted,
       MAX(update_count),
       MAX(updated_on),
       MAX(updated_by)
FROM   #tmp_cf_wc_code_final
GROUP  BY
  wc_code,--Description,
  is_deleted--,Update_Count

UPDATE #tmp_cf_wc_code_final
SET new_wc_code_id=c.Wc_Code_Id
FROM #tmp_cf_wc_code_final t
JOIN CapsPay.Cf_Wc_Code c ON t.wc_code=c.Wc_Code

SELECT ws.Wc_State_Id,ws.Wc_Code_Id,fin.new_wc_code_id AS wc_code_new_id
INTO #tmp_wc_state_wc_code_id
FROM CapsPay.Cf_Wc_State ws
LEFT JOIN #tmp_cf_wc_code_final fin ON fin.wc_code_id = ws.Wc_Code_Id


UPDATE Capspay.Cf_Wc_State
SET    wc_code_id =NULL


UPDATE Capspay.Cf_Wc_State
SET    wc_code_id = wsfin.wc_code_new_id
FROM   Capspay.Cf_Wc_State ws
JOIN #tmp_wc_state_wc_code_id wsfin ON wsfin.Wc_State_Id = ws.Wc_State_Id

SELECT *
INTO CapsPay.Cf_Wc_Code_New_Old_Id
FROM #tmp_cf_wc_code_final


UPDATE CapsPay.cf_wc_code
SET Description=b.description
FROM CapsPay.Cf_Wc_Code c
JOIN CapsPay.Cf_Wc_Code_New_Old_Id b ON c.Wc_Code=b.orig_wc_code

SELECT Timecard_Billing_Workers_Comp_Id,Wc_Code_Id AS orig_Wc_Code_Id,NULL AS new_Wc_Code_Id
INTO CapsPay.Tc_Timecard_Billing_Workers_Comp_wc_code_New_Old_Id
FROM CapsPay.Tc_Timecard_Billing_Workers_Comp

UPDATE CapsPay.Tc_Timecard_Billing_Workers_Comp_wc_code_New_Old_Id
SET new_Wc_Code_Id=c.new_wc_code_id
FROM CapsPay.Tc_Timecard_Billing_Workers_Comp_wc_code_New_Old_Id wc
JOIN CapsPay.Cf_Wc_Code_New_Old_Id c ON c.wc_code_id=wc.orig_Wc_Code_Id

UPDATE CapsPay.Tc_Timecard_Billing_Workers_Comp
SET Wc_Code_Id=new_wc_code_id
FROM CapsPay.Tc_Timecard_Billing_Workers_Comp wc
JOIN CapsPay.Tc_Timecard_Billing_Workers_Comp_wc_code_New_Old_Id c ON c.Timecard_Billing_Workers_Comp_Id=wc.Timecard_Billing_Workers_Comp_Id


--UPDATE Capspay.Cf_Wc_State
--SET    wc_code_id = wc.new_wc_code_id
--FROM   #tmp_cf_wc_code_final wc
--INNER JOIN #tmp_wc_state_id ws ON ws.Wc_Code_Id = wc.wc_code_id
--INNER JOIN CapsPay.Cf_Wc_State st ON st.Wc_State_Id=ws.Wc_State_Id


--Alter table CapsPay.Cf_Wc_State WITH NOCHECK ADD Constraint FK_Cf_Wc_State_Wc_Code_Id_Cf_Wc_Code FOREIGN KEY (Wc_Code_Id) REFERENCES CapsPay.Cf_Wc_Code(Wc_Code_Id)


--ALTER TABLE CapsPay.Ax_Work_Comp_Mapping ADD Wc_Code_Id SMALLINT

--ALTER TABLE CapsPay.Ax_Work_Comp_Mapping
--  ADD Sub_Wc_Code VARCHAR(20)

--UPDATE CapsPay.Ax_Work_Comp_Mapping
--SET Wc_Code_Id=wsfin.wc_code_new_id
--FROM CapsPay.Ax_Work_Comp_Mapping wcm
--JOIN CapsPay.Cf_Wc_Code_Bkp wcb ON wcm.Am_Wcomp_Code=wcb.Wc_Code
--JOIN #tmp_wc_state_wc_code_id wsfin ON wsfin.Wc_Code_Id = wcb.Wc_Code_Id


--UPDATE Capspay.Ax_Work_Comp_Mapping
--SET    Sub_Wc_Code = wc.sub_wc_code
--FROM   Capspay.Ax_Work_Comp_Mapping ws
--       JOIN #tmp_cf_wc_code wc ON wc.orig_wc_code = ws.Am_Wcomp_Code