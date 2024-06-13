CREATE TABLE [CapsPay].[Sick_Time_City_Zip_Code_Mapping]
  (
     [sick_time_city_zip_code_mapping_id] [INT] NOT NULL IDENTITY(607, 1) NOT FOR REPLICATION,
     [state]                              [VARCHAR] (50) COLLATE sql_latin1_general_cp1_ci_as NULL,
     [city]                               [VARCHAR] (100) COLLATE sql_latin1_general_cp1_ci_as NULL,
     [county]                             [VARCHAR] (100) COLLATE sql_latin1_general_cp1_ci_as NULL,
     [zip_from]                           [VARCHAR] (10) COLLATE sql_latin1_general_cp1_ci_as NULL,
     [zip_to]                             [VARCHAR] (10) COLLATE sql_latin1_general_cp1_ci_as NULL,
     [effective_date]                     [DATE] NULL,
     [is_deleted]                         [BIT] NULL,
     [updated_on]                         [DATETIME] NULL,
     [updated_by]                         [INT] NULL,
     [update_count]                       [INT] NULL,
     [sick_rule_id]                       [INT] NULL
     --[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
     --[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL,
 CONSTRAINT [PK_Sick_Time_City_Zip_Code_Mapping] PRIMARY KEY CLUSTERED 
(
	[sick_time_city_zip_code_mapping_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Sick_Time_City_Zip_Code_Mapping] )
--)
--GO

--ALTER TABLE [CapsPay].[Sick_Time_City_Zip_Code_Mapping]
--  ADD CONSTRAINT [PK_Sick_Time_City_Zip_Code_Mapping] PRIMARY KEY CLUSTERED ([sick_time_city_zip_code_mapping_id]) ON [PRIMARY]
--  GO 

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Sick_Time_City_Zip_Code_Mapping]
ON [CapsPay].[Sick_Time_City_Zip_Code_Mapping]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Sick_Time_City_Zip_Code_Mapping (Sick_Time_City_Zip_Code_Mapping_Id,
                                                                               State,
                                                                               City,
                                                                               County,
                                                                               zip_from,
                                                                               zip_to,
                                                                               effective_date,
                                                                               is_deleted,
                                                                               updated_on,
                                                                               updated_by,
                                                                               update_count,
                                                                               sick_rule_id)
    SELECT      dd.Sick_Time_City_Zip_Code_Mapping_Id,
                dd.State,
                dd.City,
                dd.County,
                dd.zip_from,
                dd.zip_to,
                dd.effective_date,
                dd.is_deleted,
                dd.updated_on,
                dd.updated_by,
                dd.update_count,
                dd.sick_rule_id
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.Sick_Time_City_Zip_Code_Mapping_Id = dd.Sick_Time_City_Zip_Code_Mapping_Id
     WHERE      (   ISNULL(id.State, '') != ISNULL(dd.State, '')
               OR   ISNULL(id.City, '') != ISNULL(dd.City, '')
               OR   ISNULL(id.County, '') != ISNULL(dd.County, '')
               OR   ISNULL(id.zip_from, '') != ISNULL(dd.zip_from, '')
               OR   ISNULL(id.zip_to, '') != ISNULL(dd.zip_to, '')
               OR   ISNULL(id.effective_date, '') != ISNULL(dd.effective_date, '')
               OR   ISNULL(id.is_deleted, 0) != ISNULL(dd.is_deleted, 0)
               OR   ISNULL(id.updated_on, '') != ISNULL(dd.updated_on, '')
               OR   ISNULL(id.updated_by, 0) != ISNULL(dd.updated_by, 0)
               OR   ISNULL(id.update_count, 0) != ISNULL(dd.update_count, 0)
               OR   ISNULL(id.sick_rule_id, 0) != ISNULL(dd.sick_rule_id, 0));
END;

GO