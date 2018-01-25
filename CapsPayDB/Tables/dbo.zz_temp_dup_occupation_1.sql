CREATE TABLE [dbo].[zz_temp_dup_occupation_1]
(
[idProject_employee] [bigint] NOT NULL,
[idScheduleOccupation] [bigint] NOT NULL,
[cnt] [bigint] NOT NULL CONSTRAINT [DF__zz_temp_dup__cnt__2823D721] DEFAULT ((0))
) ON [PRIMARY]
GO
