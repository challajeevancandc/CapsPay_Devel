USE caps_pay_payroll_dev_redesign
GO

SET ANSI_NULLS ON

GO

SET QUOTED_IDENTIFIER ON

GO

SET ANSI_PADDING ON

GO

CREATE TABLE dbo.hg_ot_rule_multiplier
  (
     hg_ot_rule_multiplier_ID INT IDENTITY(1735, 1) PRIMARY KEY,
     [Rule_Sort_Index]        [INT] NULL,
     [Rule_Multiplier_Name]   [VARCHAR](128) NULL,
     Deleted                  BIT,
     create_datetime          DATETIME,
     update_datetime          DATETIME,
     update_user              INT
  )

GO

SET IDENTITY_INSERT [dbo].[hg_ot_rule_multiplier] ON

INSERT [dbo].[hg_ot_rule_multiplier]
       ([hg_ot_rule_multiplier_ID],
        [Rule_Sort_Index],
        [Rule_Multiplier_Name],
        [Deleted],
        [create_datetime],
        [update_datetime],
        [update_user])
VALUES (1735,
        1,
        N'r1_100x',
        0,
        CAST(0x0000A55700486B31 AS DATETIME),
        CAST(0x0000A55700486B31 AS DATETIME),
        1)

INSERT [dbo].[hg_ot_rule_multiplier]
       ([hg_ot_rule_multiplier_ID],
        [Rule_Sort_Index],
        [Rule_Multiplier_Name],
        [Deleted],
        [create_datetime],
        [update_datetime],
        [update_user])
VALUES (1736,
        2,
        N'r2_150x',
        0,
        CAST(0x0000A55700486B31 AS DATETIME),
        CAST(0x0000A55700486B31 AS DATETIME),
        1)

INSERT [dbo].[hg_ot_rule_multiplier]
       ([hg_ot_rule_multiplier_ID],
        [Rule_Sort_Index],
        [Rule_Multiplier_Name],
        [Deleted],
        [create_datetime],
        [update_datetime],
        [update_user])
VALUES (1737,
        3,
        N'r3_200x',
        0,
        CAST(0x0000A55700486B31 AS DATETIME),
        CAST(0x0000A55700486B31 AS DATETIME),
        1)

INSERT [dbo].[hg_ot_rule_multiplier]
       ([hg_ot_rule_multiplier_ID],
        [Rule_Sort_Index],
        [Rule_Multiplier_Name],
        [Deleted],
        [create_datetime],
        [update_datetime],
        [update_user])
VALUES (1738,
        4,
        N'r4_250x',
        0,
        CAST(0x0000A55700486B31 AS DATETIME),
        CAST(0x0000A55700486B31 AS DATETIME),
        1)

INSERT [dbo].[hg_ot_rule_multiplier]
       ([hg_ot_rule_multiplier_ID],
        [Rule_Sort_Index],
        [Rule_Multiplier_Name],
        [Deleted],
        [create_datetime],
        [update_datetime],
        [update_user])
VALUES (1739,
        5,
        N'r5_300x',
        0,
        CAST(0x0000A55700486B31 AS DATETIME),
        CAST(0x0000A55700486B31 AS DATETIME),
        1)

INSERT [dbo].[hg_ot_rule_multiplier]
       ([hg_ot_rule_multiplier_ID],
        [Rule_Sort_Index],
        [Rule_Multiplier_Name],
        [Deleted],
        [create_datetime],
        [update_datetime],
        [update_user])
VALUES (1740,
        6,
        N'r6_400x',
        0,
        CAST(0x0000A55700486B31 AS DATETIME),
        CAST(0x0000A55700486B31 AS DATETIME),
        1)

INSERT [dbo].[hg_ot_rule_multiplier]
       ([hg_ot_rule_multiplier_ID],
        [Rule_Sort_Index],
        [Rule_Multiplier_Name],
        [Deleted],
        [create_datetime],
        [update_datetime],
        [update_user])
VALUES (1741,
        7,
        N'r7_500x',
        0,
        CAST(0x0000A55700486B31 AS DATETIME),
        CAST(0x0000A55700486B31 AS DATETIME),
        1)

INSERT [dbo].[hg_ot_rule_multiplier]
       ([hg_ot_rule_multiplier_ID],
        [Rule_Sort_Index],
        [Rule_Multiplier_Name],
        [Deleted],
        [create_datetime],
        [update_datetime],
        [update_user])
VALUES (1742,
        8,
        N'r8_600x',
        0,
        CAST(0x0000A55700486B31 AS DATETIME),
        CAST(0x0000A55700486B31 AS DATETIME),
        1)

INSERT [dbo].[hg_ot_rule_multiplier]
       ([hg_ot_rule_multiplier_ID],
        [Rule_Sort_Index],
        [Rule_Multiplier_Name],
        [Deleted],
        [create_datetime],
        [update_datetime],
        [update_user])
VALUES (1743,
        9,
        N'gold_time_after',
        0,
        CAST(0x0000A55700486B31 AS DATETIME),
        CAST(0x0000A55700486B31 AS DATETIME),
        1)

SET IDENTITY_INSERT [dbo].[hg_ot_rule_multiplier] OFF

GO

CREATE TABLE [dbo].[hg_ot_rule_multiplier_detail]
  (
     [hg_ot_rule_detail_multiplier] [BIGINT] IDENTITY(1735, 1) NOT FOR REPLICATION NOT NULL,
     [Rule_Multiplier]              [INT] NULL,
     [Rule_Hours]                   [DECIMAL](5, 2) NULL,
     [Hg_Rule_Detail_ID]            [BIGINT],
     hg_ot_rule_multiplier_ID       INT,
     [Deleted]                      [SMALLINT] NOT NULL,
     Create_datetime                DATETIME,
     Update_datetime                DATETIME,
     Update_User                    INT
  )
ON [PRIMARY]

GO

SET ANSI_PADDING OFF

GO

INSERT INTO dbo.hg_ot_rule_multiplier_detail
SELECT    b.Rule_Multiplier,
          Rule_Hours,
          a.idHg_Rule_Detail,
          horm.hg_ot_rule_multiplier_ID,
          a.Deleted,
          GETDATE(),
          GETDATE(),
          1
FROM      (SELECT DISTINCT
                  idHg_Rule_Detail,
                  idhg_rule_header,
                  day_code,
                  CASE Rule_Multiplier_Name
                    WHEN 'r1_100x' THEN
                      1
                    WHEN 'r2_150x' THEN
                      2
                    WHEN 'r3_200x' THEN
                      3
                    WHEN 'r4_hours'THEN
                      4
                    WHEN 'r5_hours'THEN
                      5
                    WHEN 'r6_hours'THEN
                      6
                    WHEN 'r7_hours'THEN
                      7
                    WHEN 'r8_hours'THEN
                      8
                    WHEN 'gold_time_after'THEN
                      9
                  END Rule_Sort_Order,
                  Rule_Multiplier_Name,
                  Rule_Hours,
                  Deleted
           FROM   (SELECT idHg_Rule_Detail,
                          idhg_rule_header,
                          day_code,
                          r1_100x,
                          r2_150x,
                          r3_200x,
                          r4_hours,
                          r5_hours,
                          r6_hours,
                          r7_hours,
                          r8_hours,
                          CONVERT(DECIMAL(5, 2), gold_time_after) AS gold_time_after,
                          Deleted
                   FROM   dbo.hg_rule_detail) AS cp
                  UNPIVOT ( Rule_Hours
                          FOR Rule_Multiplier_Name IN (r1_100x,
                                                       r2_150x,
                                                       r3_200x,
                                                       r4_hours,
                                                       r5_hours,
                                                       r6_hours,
                                                       r7_hours,
                                                       r8_hours,
                                                       gold_time_after) ) AS upvt) AS a
LEFT JOIN (SELECT idHg_Rule_Detail,
                  idhg_rule_header,
                  day_code,
                  Rule_Multiplier_Name,
                  Rule_Multiplier
           FROM   (SELECT idHg_Rule_Detail,
                          idhg_rule_header,
                          day_code,
                          8 AS r1_mult,
                          10 AS r2_mult,
                          14 AS r3_mult,
                          r1_100x,
                          r2_150x,
                          r3_200x,
                          r4_mult,
                          r5_mult,
                          r6_mult,
                          r7_mult,
                          r8_mult
                   FROM   dbo.hg_rule_detail) AS cp
                  UNPIVOT ( Rule_Multiplier
                          FOR Rule_Multiplier_Name IN (r1_mult,
                                                       r2_mult,
                                                       r3_mult,
                                                       r4_mult,
                                                       r5_mult,
                                                       r6_mult,
                                                       r7_mult,
                                                       r8_mult) ) AS upvt) AS b ON a.idHg_Rule_Detail = b.idHg_Rule_Detail
                                                                                   AND a.idhg_rule_header = b.idhg_rule_header
                                                                                   AND a.day_code = b.day_code
                                                                                   AND LEFT(a.Rule_Multiplier_Name, 2) = LEFT(b.Rule_Multiplier_Name, 2)
JOIN      dbo.hg_ot_rule_multiplier horm ON horm.Rule_sort_index = a.rule_sort_order

GO 



--sp_rename 'dbo.hg_rule','hg_ot_rule'
--GO
--sp_rename 'dbo.hg_rule_assignment','hg_ot_rule_assignment'
--GO
--sp_rename 'dbo.hg_rule_detail','hg_ot_rule_detail'
--GO
--sp_rename 'dbo.hg_rule_header','hg_ot_rule_header'
--GO


--Alter table dbo.hg_ot_rule_detail Drop Column r1_100x
--GO
--Alter table dbo.hg_ot_rule_detail Drop Column r2_150x
--GO
--Alter table dbo.hg_ot_rule_detail Drop Column r3_200x
--GO
--Alter table dbo.hg_ot_rule_detail Drop Column r4_mult
--GO
--Alter table dbo.hg_ot_rule_detail Drop Column r4_hours
--GO
--Alter table dbo.hg_ot_rule_detail Drop Column r5_mult
--GO
--Alter table dbo.hg_ot_rule_detail Drop Column r5_hours
--GO
--Alter table dbo.hg_ot_rule_detail Drop Column r6_mult
--GO
--Alter table dbo.hg_ot_rule_detail Drop Column r6_hours
--GO
--Alter table dbo.hg_ot_rule_detail Drop Column r7_mult
--GO
--Alter table dbo.hg_ot_rule_detail Drop Column r7_hours
--GO
--Alter table dbo.hg_ot_rule_detail Drop Column r8_mult
--GO
--Alter table dbo.hg_ot_rule_detail Drop Column r8_hours
--GO
--Alter table dbo.hg_ot_rule_detail Drop Column gold_time_after
--GO