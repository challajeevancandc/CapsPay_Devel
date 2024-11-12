
Create Table CapsPay.Fr_Fringe_Line_Detail_Welfare_Days
(
    Fringe_Line_Detail_Welfare_Day_Id INT IDENTITY(1,1) NOT FOR REPLICATION,
    Fr_Fringe_Line_Detail_Id INT NOT NULL ,
    Partial_Shifts_In_Week INT NOT NULL CONSTRAINT [DF_Fr_Fringe_Line_Detail_Welfare_Days_Partial_Shifts_In_Week] DEFAULT ((0)),
    Welfare_Days INT NOT NULL CONSTRAINT [DF_Fr_Fringe_Line_Detail_Welfare_Days_Welfare_Days] DEFAULT ((0)),
    [Is_Deleted] [bit] NULL,
	[Created_By] [int] NULL,
	[Created_On] [datetime] NULL,
	[Update_Count] [int] NULL,
	[Updated_On] [datetime] NULL,
	[Updated_By] [int] NULL,
	[Is_Shift] [BIT] NULL CONSTRAINT [DF_Fr_Fringe_Line_Detail_Welfare_Days_Is_Shift] DEFAULT ((0))
 CONSTRAINT PK_Fr_Fringe_Line_Detail_Welfare_Days PRIMARY KEY CLUSTERED
(
    [Fringe_Line_Detail_Welfare_Day_Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Fr_Fringe_Line_Detail_Welfare_Days] WITH NOCHECK ADD CONSTRAINT [FK_Fr_Fringe_Line_Detail_Welfare_Days_Fringe_Line_Detail_Id_Fr_Fringe_Line_Detail] FOREIGN KEY ([fr_fringe_line_detail_id]) REFERENCES [CapsPay].[Fr_Fringe_Line_Detail] ([fr_fringe_line_detail_id])
GO