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
     [sick_rule_id]                       [INT] NULL,
  )
ON [PRIMARY]

GO

ALTER TABLE [CapsPay].[Sick_Time_City_Zip_Code_Mapping]
  ADD CONSTRAINT [PK_Sick_Time_City_Zip_Code_Mapping] PRIMARY KEY CLUSTERED ([sick_time_city_zip_code_mapping_id]) ON [PRIMARY]

GO 
