CREATE TABLE dbo.[Tc_Timecard_Header_Tk](
	[Timecard_Header_Tk_Id] [BIGINT] IDENTITY(2631009,1) NOT FOR REPLICATION NOT NULL,
	Timecard_Header_Id BIGINT,
	[Tk1_Val] [VARCHAR](20) NULL,
	[Tk2_Val] [VARCHAR](20) NULL,
	[Tk3_Val] [VARCHAR](20) NULL,
	[Tk4_Val] [VARCHAR](20) NULL,
	[Tk5_Val] [VARCHAR](20) NULL,
	[Tk6_Val] [VARCHAR](20) NULL,
	[Tk7_Val] [VARCHAR](20) NULL,
	[Tk8_Val] [VARCHAR](20) NULL,
	[Tk9_Val] [VARCHAR](20) NULL,
	[Tk10_Val] [VARCHAR](20) NULL,	
	[Is_Deleted] [BIT] NULL,
	[Update_Count] [INT] NULL,
	[Updated_On] [DATETIME] NULL,
	[Updated_By] [INT] NULL
 CONSTRAINT [PK_Tc_Timecard_Header_Tk] PRIMARY KEY CLUSTERED 
(
	[Timecard_Header_Tk_Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO


--ALTER TABLE dbo.[Tc_Timecard_Header_Tk]  WITH NOCHECK ADD  CONSTRAINT [FK_Tc_Timecard_Header_Timecard_Header_Id_Tc_Timecard_Header] FOREIGN KEY([Timecard_Header_Id])
--REFERENCES dbo.[Tc_Timecard_Header] ([Timecard_Header_Id])
--GO

INSERT INTO dbo.Tc_Timecard_Header_Tk
        ( Tk1_Val ,
          Tk2_Val ,
          Tk3_Val ,
          Tk4_Val ,
          Tk5_Val ,
          Tk6_Val ,
          Tk7_Val ,
          Tk8_Val ,
          Tk9_Val ,
          Tk10_Val ,
          Timecard_Header_Id ,
          Is_Deleted ,
          Update_Count ,
          Updated_On ,
          Updated_By
        )
SELECT DISTINCT Tk1_Val,Tk2_Val,Tk3_Val,Tk4_Val,Tk5_Val,Tk6_Val,Tk7_Val,Tk8_Val,Tk9_Val,Tk10_Val,idTimecard_Header,Deleted,Update_Count,update_datetime,update_user
FROM dbo.Tc_Timecard_Header
WHERE idTimecard_Header NOT in
(SELECT idTimecard_Header
FROM dbo.Tc_Timecard_Header
WHERE (tk1_val IS NULL OR tk1_val ='' OR tk1_val =' ')
AND (tk2_val IS NULL OR tk2_val ='' OR tk2_val =' ')
AND (tk3_val IS NULL OR tk3_val ='' OR tk3_val =' ')
AND (tk4_val IS NULL OR tk4_val ='' OR tk4_val =' ')
AND (tk5_val IS NULL OR tk5_val ='' OR tk5_val =' ')
AND (tk6_val IS NULL OR tk6_val ='' OR tk6_val =' ')
AND (tk7_val IS NULL OR tk7_val ='' OR tk7_val =' ')
AND (tk8_val IS NULL OR tk8_val ='' OR tk8_val =' ')
AND (tk9_val IS NULL OR tk9_val ='' OR tk9_val =' ')
AND (tk10_val IS NULL OR tk10_val ='' OR tk10_val =' ')
AND Deleted=0) AND Deleted=0


--SP_RENAME 'dbo.Tc_Timecard_Header.tk1_val','Drop_Tk1_Val','Column'
--GO
--SP_RENAME 'dbo.Tc_Timecard_Header.tk2_val','Drop_Tk2_Val','Column'
--GO
--SP_RENAME 'dbo.Tc_Timecard_Header.tk3_val','Drop_Tk3_Val','Column'
--GO
--SP_RENAME 'dbo.Tc_Timecard_Header.tk4_val','Drop_Tk4_Val','Column'
--GO
--SP_RENAME 'dbo.Tc_Timecard_Header.tk5_val','Drop_Tk5_Val','Column'
--GO
--SP_RENAME 'dbo.Tc_Timecard_Header.tk6_val','Drop_Tk6_Val','Column'
--GO
--SP_RENAME 'dbo.Tc_Timecard_Header.tk7_val','Drop_Tk7_Val','Column'
--GO
--SP_RENAME 'dbo.Tc_Timecard_Header.tk8_val','Drop_Tk8_Val','Column'
--GO
--SP_RENAME 'dbo.Tc_Timecard_Header.tk9_val','Drop_Tk9_Val','Column'
--GO
--SP_RENAME 'dbo.Tc_Timecard_Header.tk10_val','Drop_Tk10_Val','Column'
--GO