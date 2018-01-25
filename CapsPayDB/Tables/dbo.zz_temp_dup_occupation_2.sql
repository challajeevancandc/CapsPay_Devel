CREATE TABLE [dbo].[zz_temp_dup_occupation_2]
(
[idProject_employee] [bigint] NOT NULL,
[idScheduleOccupation] [bigint] NOT NULL,
[idOccupation] [bigint] NOT NULL CONSTRAINT [DF__zz_temp_d__idOcc__2A0C1F93] DEFAULT ((0))
) ON [PRIMARY]
GO
