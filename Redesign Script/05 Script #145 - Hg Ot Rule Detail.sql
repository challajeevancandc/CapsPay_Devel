
CREATE TABLE dbo.Hg_Ot_Rule_Multiplier
  (
     Ot_Rule_Multiplier_Id INT IDENTITY(1735, 1),
     [Rule_Sort_Index]        [INT] NULL,
     [Rule_Multiplier_Name]   [VARCHAR](128) NULL,
     Is_Deleted                  BIT,
     Created_On          DATETIME,
     Updated_On          DATETIME,
     Updated_By              INT
 CONSTRAINT [PK_Hg_Ot_Rule_Multiplier] PRIMARY KEY CLUSTERED 
(
	[Ot_Rule_Multiplier_Id] ASC
)
  )

GO

SET IDENTITY_INSERT [dbo].[hg_ot_rule_multiplier] ON

INSERT [dbo].[hg_ot_rule_multiplier]
       ([Ot_Rule_Multiplier_Id],
        [Rule_Sort_Index],
        [Rule_Multiplier_Name],
        [Is_Deleted],
        [Created_On],
        [Updated_On],
        [Updated_By])
VALUES (1735,
        1,
        N'r1',
        0,
        CAST(0x0000A55700486B31 AS DATETIME),
        CAST(0x0000A55700486B31 AS DATETIME),
        1)

INSERT [dbo].[hg_ot_rule_multiplier]
       ([Ot_Rule_Multiplier_Id],
        [Rule_Sort_Index],
        [Rule_Multiplier_Name],
        [Is_Deleted],
        [Created_On],
        [Updated_On],
        [Updated_By])
VALUES (1736,
        2,
        N'r2',
        0,
        CAST(0x0000A55700486B31 AS DATETIME),
        CAST(0x0000A55700486B31 AS DATETIME),
        1)

INSERT [dbo].[hg_ot_rule_multiplier]
       ([Ot_Rule_Multiplier_Id],
        [Rule_Sort_Index],
        [Rule_Multiplier_Name],
        [Is_Deleted],
        [Created_On],
        [Updated_On],
        [Updated_By])
VALUES (1737,
        3,
        N'r3',
        0,
        CAST(0x0000A55700486B31 AS DATETIME),
        CAST(0x0000A55700486B31 AS DATETIME),
        1)

INSERT [dbo].[hg_ot_rule_multiplier]
       ([Ot_Rule_Multiplier_Id],
        [Rule_Sort_Index],
        [Rule_Multiplier_Name],
        [Is_Deleted],
        [Created_On],
        [Updated_On],
        [Updated_By])
VALUES (1738,
        4,
        N'r4',
        0,
        CAST(0x0000A55700486B31 AS DATETIME),
        CAST(0x0000A55700486B31 AS DATETIME),
        1)

INSERT [dbo].[hg_ot_rule_multiplier]
       ([Ot_Rule_Multiplier_Id],
        [Rule_Sort_Index],
        [Rule_Multiplier_Name],
        [Is_Deleted],
        [Created_On],
        [Updated_On],
        [Updated_By])
VALUES (1739,
        5,
        N'r5',
        0,
        CAST(0x0000A55700486B31 AS DATETIME),
        CAST(0x0000A55700486B31 AS DATETIME),
        1)

INSERT [dbo].[hg_ot_rule_multiplier]
       ([Ot_Rule_Multiplier_Id],
        [Rule_Sort_Index],
        [Rule_Multiplier_Name],
        [Is_Deleted],
        [Created_On],
        [Updated_On],
        [Updated_By])
VALUES (1740,
        6,
        N'r6',
        0,
        CAST(0x0000A55700486B31 AS DATETIME),
        CAST(0x0000A55700486B31 AS DATETIME),
        1)

INSERT [dbo].[hg_ot_rule_multiplier]
       ([Ot_Rule_Multiplier_Id],
        [Rule_Sort_Index],
        [Rule_Multiplier_Name],
        [Is_Deleted],
        [Created_On],
        [Updated_On],
        [Updated_By])
VALUES (1741,
        7,
        N'r7',
        0,
        CAST(0x0000A55700486B31 AS DATETIME),
        CAST(0x0000A55700486B31 AS DATETIME),
        1)

INSERT [dbo].[hg_ot_rule_multiplier]
       ([Ot_Rule_Multiplier_Id],
        [Rule_Sort_Index],
        [Rule_Multiplier_Name],
        [Is_Deleted],
        [Created_On],
        [Updated_On],
        [Updated_By])
VALUES (1742,
        8,
        N'r8',
        0,
        CAST(0x0000A55700486B31 AS DATETIME),
        CAST(0x0000A55700486B31 AS DATETIME),
        1)

SET IDENTITY_INSERT [dbo].[hg_ot_rule_multiplier] OFF

GO

CREATE TABLE [dbo].[Hg_Ot_Rule_Multiplier_Detail]
  (
     [Ot_Rule_Multiplier_Detail_Id] [BIGINT] IDENTITY(1735, 1),
     [Rule_Multiplier]              DECIMAL(12,6) NULL,
     [Rule_Hours]                   [DECIMAL](5, 2) NULL,
     [Ot_Rule_Detail_Id]            [BIGINT],
     Ot_Rule_Multiplier_Id       INT,
     [Is_Deleted]                   BIT NOT NULL,
     Created_On                DATETIME,
     Updated_On                DATETIME,
     Updated_By                    INT
 CONSTRAINT [PK_Hg_Ot_Rule_Multiplier_Detail] PRIMARY KEY CLUSTERED 
(
	[Ot_Rule_Multiplier_Detail_Id] ASC
)
  )
ON [PRIMARY]

GO

SET ANSI_PADDING OFF

GO

INSERT INTO dbo.hg_ot_rule_multiplier_detail
SELECT    b.Rule_Multiplier,
          Rule_Hours,
          a.idHg_Rule_Detail,
          horm.Ot_Rule_Multiplier_Id,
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
                                                       r8_hours) ) AS upvt) AS a
LEFT JOIN (SELECT idHg_Rule_Detail,
                  idhg_rule_header,
                  day_code,
                  Rule_Multiplier_Name,
                  Rule_Multiplier
           FROM   (SELECT idHg_Rule_Detail,
                          idhg_rule_header,
                          day_code,
                          100 AS r1_mult,
                          150 AS r2_mult,
                          200 AS r3_mult,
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