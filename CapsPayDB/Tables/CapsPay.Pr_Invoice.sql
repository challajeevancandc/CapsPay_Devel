CREATE TABLE [CapsPay].[Pr_Invoice]
(
[Invoice_Id] [bigint] NOT NULL IDENTITY(159633, 1) NOT FOR REPLICATION,
[Invoice_Num] [bigint] NULL,
[Invoice_Group_Id] [bigint] NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Pr_Invoice_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Pr_Invoice_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL CONSTRAINT [DF_Pr_Invoice_Updated_By] DEFAULT ((0)),
[Payment_Due_On] [datetime] NULL,
[Is_Payment_On_Hold] [bit] NOT NULL CONSTRAINT [pr_invoice_is_payment_on_hold] DEFAULT ((0)),
[Credit_Terms] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [pr_invoice_credit_terms] DEFAULT (''),
[Invoice_Balance] [decimal] (18, 2) NOT NULL CONSTRAINT [pr_invoice_Invoice_Balance] DEFAULT ((0))
) ON [PRIMARY]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [CapsPay].[utrig_Pr_invoice]
ON [CapsPay].[Pr_Invoice]
FOR INSERT, UPDATE, DELETE
AS
    DECLARE
      @Bit           INT,
      @Field         INT,
      @Maxfield      INT,
      @Char          INT,
      @Fieldname     VARCHAR(128),
      @Tablename     VARCHAR(128),
      @Pkcols        VARCHAR(1000),
      @Sql           VARCHAR(2000),
      @Updatedate    VARCHAR(21),
      @Username      VARCHAR(128),
      @Type          CHAR(1),
      @Pkfieldselect VARCHAR(1000),
      @Pkvalueselect VARCHAR(1000)
    -- date and user
    SELECT @Username = (SELECT TOP 1 updated_by
                        FROM   Inserted),
           @Updatedate = CONVERT(VARCHAR(8), GETDATE(), 112) + ' '
                         + CONVERT(VARCHAR(12), GETDATE(), 114)

    -- Action
    IF EXISTS (SELECT *
               FROM   Inserted)
      IF EXISTS (SELECT *
                 FROM   Deleted)
        SELECT @Type = 'U'
      ELSE
        SELECT @Type = 'I'
    ELSE
      SELECT @Type = 'D'

    -- get list of columns
    SELECT *
    INTO   #ins
    FROM   Inserted

    SELECT *
    INTO   #del
    FROM   Deleted

	/* OLD CODE
    -- Get primary key columns for full outer join
    SELECT @Pkcols = COALESCE(@Pkcols + ' and', ' on') + ' i.'
                     + c.column_name + ' = d.' + c.column_name
    FROM   Information_schema.Table_Constraints pk,
           Information_schema.Key_Column_Usage c
    WHERE  pk.table_name = 'Pr_Invoice'
           AND constraint_type = 'PRIMARY KEY'
           AND c.table_name = pk.table_name
           AND c.constraint_name = pk.constraint_name

    -- Get primary key fields select for insert
    SELECT @Pkfieldselect = COALESCE(@Pkfieldselect+'+', '') + ''''
                            + column_name + ''''
    FROM   Information_schema.Table_Constraints pk,
           Information_schema.Key_Column_Usage c
    WHERE  pk.table_name = 'Pr_Invoice'
           AND constraint_type = 'PRIMARY KEY'
           AND c.table_name = pk.table_name
           AND c.constraint_name = pk.constraint_name

    SELECT @Pkvalueselect = COALESCE(@Pkvalueselect+'+', '')
                            + 'convert(varchar(100), coalesce(i.'
                            + column_name + ',d.' + column_name + '))'
    FROM   Information_schema.Table_Constraints pk,
           Information_schema.Key_Column_Usage c
    WHERE  pk.table_name = 'Pr_Invoice'
           AND constraint_type = 'PRIMARY KEY'
           AND c.table_name = pk.table_name
           AND c.constraint_name = pk.constraint_name
*/

    -- Get primary key columns for full outer join
    SELECT @Pkcols = COALESCE(@Pkcols + ' and', ' on') + ' i.'
                     + c.column_name + ' = d.' + c.column_name
    FROM   Information_schema.Table_Constraints pk
	INNER JOIN  Information_schema.Key_Column_Usage c ON pk.table_name = C.table_name AND pk.constraint_name = c.constraint_name
    WHERE  pk.table_name = 'Pr_Invoice'
    AND constraint_type = 'PRIMARY KEY'

    -- Get primary key fields select for insert
    SELECT @Pkfieldselect = COALESCE(@Pkfieldselect+'+', '') + ''''
                            + column_name + ''''
    FROM   Information_schema.Table_Constraints pk
	INNER JOIN  Information_schema.Key_Column_Usage c ON pk.table_name = C.table_name AND pk.constraint_name = c.constraint_name
    WHERE  pk.table_name = 'Pr_Invoice'
    AND constraint_type = 'PRIMARY KEY'

    SELECT @Pkvalueselect = COALESCE(@Pkvalueselect+'+', '')
                            + 'convert(varchar(100), coalesce(i.'
                            + column_name + ',d.' + column_name + '))'
    FROM   Information_schema.Table_Constraints pk
	INNER JOIN  Information_schema.Key_Column_Usage c ON pk.table_name = C.table_name AND pk.constraint_name = c.constraint_name
    WHERE  pk.table_name = 'Pr_Invoice'
    AND constraint_type = 'PRIMARY KEY'

    IF @Pkcols IS NULL
      BEGIN
          RAISERROR('no PK on table %s',16,-1,@Tablename)

          RETURN
      END

    SELECT @Field = 0,
           @Maxfield = MAX(ordinal_position)
    FROM   Information_schema.Columns
    WHERE  table_name = 'Pr_Invoice'

    WHILE @Field < @Maxfield
      BEGIN
          SELECT @Field = MIN(ordinal_position)
          FROM   Information_schema.Columns
          WHERE  table_name = 'Pr_Invoice'
                 AND ordinal_position > @Field

          SELECT @Bit = (@Field - 1)% 8 + 1

          SELECT @Bit = POWER(2, @Bit - 1)

          SELECT @Char = ((@Field - 1) / 8) + 1

          IF SUBSTRING(columns_updated(), @Char, 1) & @Bit > 0
              OR @Type IN ('I', 'D')
            BEGIN
                SELECT @Fieldname = column_name
                FROM   Information_schema.Columns
                WHERE  table_name = 'Pr_Invoice'
                       AND ordinal_position = @Field
					   AND column_name IN ('Payment_Due_On','Is_Payment_On_Hold','Credit_Terms','Invoice_Balance')

                SELECT @Sql = 'insert CapsPay.Audit_Trail (Type, Table_Name, PrimaryKey_Field, PrimaryKey_Value, Field_Name, Old_Value, New_Value, Updated_Date, User_Id)'

                SELECT @Sql = @Sql + ' select ''' + @Type + ''''

                SELECT @Sql = @Sql + ',''' + 'Pr_Invoice' + ''''

                SELECT @Sql = @Sql + ',' + @Pkfieldselect

                SELECT @Sql = @Sql + ',' + @Pkvalueselect

                SELECT @Sql = @Sql + ',''' + @Fieldname + ''''

                SELECT @Sql = @Sql + ',convert(varchar(1000),d.'
                              + @Fieldname + ')'

                SELECT @Sql = @Sql + ',convert(varchar(1000),i.'
                              + @Fieldname + ')'

                SELECT @Sql = @Sql + ',''' + @Updatedate + ''''

                SELECT @Sql = @Sql + ',''' + @Username + ''''

                SELECT @Sql = @Sql
                              + ' from #ins i full outer join #del d'

                SELECT @Sql = @Sql + @Pkcols

                SELECT @Sql = @Sql + ' where i.' + @Fieldname + ' <> d.'
                              + @Fieldname

                SELECT @Sql = @Sql + ' or (i.' + @Fieldname
                              + ' is null and  d.' + @Fieldname
                              + ' is not null)'

                SELECT @Sql = @Sql + ' or (i.' + @Fieldname
                              + ' is not null and  d.' + @Fieldname
                              + ' is null)'

                EXEC (@Sql)
            END
      END 
GO
DISABLE TRIGGER [CapsPay].[utrig_Pr_invoice] ON [CapsPay].[Pr_Invoice]
GO
ALTER TABLE [CapsPay].[Pr_Invoice] ADD CONSTRAINT [PK_Pr_Invoice] PRIMARY KEY CLUSTERED  ([Invoice_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Created_On] ON [CapsPay].[Pr_Invoice] ([Created_On]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Invoice_Group_Id_Is_Deleted] ON [CapsPay].[Pr_Invoice] ([Invoice_Group_Id], [Is_Deleted]) INCLUDE ([Invoice_Id], [Invoice_Num]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Invoice_Id_Is_Deleted] ON [CapsPay].[Pr_Invoice] ([Invoice_Id], [Is_Deleted]) INCLUDE ([Invoice_Group_Id], [Invoice_Num]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Invoice_Num] ON [CapsPay].[Pr_Invoice] ([Invoice_Num]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Is_Deleted ON CapsPay.Pr_Invoice (Is_Deleted) INCLUDE ( Credit_Terms, Invoice_Group_Id, Invoice_Id, Invoice_Num, Updated_On) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Pr_Invoice] WITH NOCHECK ADD CONSTRAINT [FK_Pr_Invoice_Invoice_Group_Id_Pr_Invoice_Group] FOREIGN KEY ([Invoice_Group_Id]) REFERENCES [CapsPay].[Pr_Invoice_Group] ([Invoice_Group_Id])
GO

CREATE TRIGGER [CapsPay].[utrig_Invoice_Group_List_History]
ON [CapsPay].[Pr_Invoice]
AFTER UPDATE
AS
  BEGIN
  INSERT INTO CapsPay.Pr_Invoice_History
(
    Invoice_Id,
    Invoice_Num,
    Invoice_Group_Id,
    Is_Deleted,
    Update_Count,
    Created_On,
    Updated_On,
    Updated_By,
    Payment_Due_On,
    Is_Payment_On_Hold,
    Credit_Terms,
    Invoice_Balance
)
SELECT dd.Invoice_Id,
    dd.Invoice_Num,
    dd.Invoice_Group_Id,
    dd.Is_Deleted,
    dd.Update_Count,
    dd.Created_On,
    dd.Updated_On,
    dd.Updated_By,
    dd.Payment_Due_On,
    dd.Is_Payment_On_Hold,
    dd.Credit_Terms,
    dd.Invoice_Balance
	FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Invoice_Id = dd.Invoice_Id
    WHERE (
	isnull(id.Invoice_Id,0)				!= isnull(dd.Invoice_Id,0)
    OR isnull(id.Invoice_Num,0)			!= isnull(dd.Invoice_Num,0)
    OR isnull(id.Invoice_Group_Id,0)	!= isnull(dd.Invoice_Group_Id,0)
    OR isnull(id.Is_Deleted,0)			!= isnull(dd.Is_Deleted,0)
    OR isnull(id.Update_Count,0)		!= isnull(dd.Update_Count,0)
    OR isnull(id.Created_On,'')			!= isnull(dd.Created_On,'')
    OR isnull(id.Updated_On,'')			!= isnull(dd.Updated_On,'')
    OR isnull(id.Updated_By,0)			!= isnull(dd.Updated_By,0)
    OR isnull(id.Payment_Due_On,'') 	!= isnull(dd.Payment_Due_On,'')
    OR isnull(id.Is_Payment_On_Hold,0)  != isnull(dd.Is_Payment_On_Hold,0)
    OR isnull(id.Credit_Terms,'')		!= isnull(dd.Credit_Terms,'')
    OR isnull(id.Invoice_Balance,0)		!= isnull(dd.Invoice_Balance,0)
	)
	END;