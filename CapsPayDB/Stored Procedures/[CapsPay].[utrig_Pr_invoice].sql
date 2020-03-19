USE [Caps_Pay_Payroll_Dev_Redesign]
GO

/****** Object:  Trigger [CapsPay].[utrig_Pr_invoice]    Script Date: 2/3/2020 4:19:56 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

ALTER TRIGGER [CapsPay].[utrig_Pr_invoice]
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
