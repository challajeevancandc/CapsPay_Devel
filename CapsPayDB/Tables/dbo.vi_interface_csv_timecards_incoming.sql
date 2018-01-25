CREATE TABLE [dbo].[vi_interface_csv_timecards_incoming]
(
[cempno] [char] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[cworkdiv] [char] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[cworkdept] [char] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[cprojectgl] [char] (12) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[cjobgl] [char] (12) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[dworkstart] [char] (12) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[dworkend] [char] (12) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[nunits] [decimal] (16, 4) NULL,
[cearncode] [char] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[nrate] [decimal] (16, 4) NULL,
[cdedcode] [char] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[cunionno] [char] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[cconttype] [char] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[cperftype] [char] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[cwccode] [char] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[cdeptno] [char] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[cpayperiod] [char] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[nscale] [decimal] (16, 4) NULL,
[cengageid] [char] (12) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[ccostcode] [char] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[cstate] [char] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[cworkzip] [char] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[cjobno] [char] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[ctransno] [char] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[ccustno] [char] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[cinvno] [char] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[id] [bigint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[vi_interface_csv_timecards_incoming] ADD CONSTRAINT [PK__vi_inter__3213E83F3DC7AE67] PRIMARY KEY CLUSTERED  ([id]) ON [PRIMARY]
GO
