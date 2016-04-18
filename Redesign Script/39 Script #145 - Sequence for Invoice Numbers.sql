DECLARE
  @Caps_Max_Invoice_Number VARCHAR(100),
  @Pai_Max_Invoice_Number  VARCHAR(100)

BEGIN
    DECLARE @Sql VARCHAR(4000)

    SELECT @Caps_Max_Invoice_Number = last_invoice_num+1
    FROM   Capspay.Aa_Eor_Invoice_Num
    WHERE  eor_id = 1

    SELECT @Pai_Max_Invoice_Number = last_invoice_num+1
    FROM   Capspay.Aa_Eor_Invoice_Num
    WHERE  eor_id = 3

    SET @Sql= 'CREATE SEQUENCE CapsPay.seq_caps_invoice_number AS BIGINT START WITH '
              + @Caps_Max_Invoice_Number
              + ' INCREMENT BY 1 NO MINVALUE NO MAXVALUE NO CYCLE CACHE 10 '

    EXEC(@Sql)

    SET @Sql= 'CREATE SEQUENCE CapsPay.seq_pai_invoice_number AS BIGINT START WITH '
              + @Pai_Max_Invoice_Number
              + 'INCREMENT BY 1 NO MINVALUE NO MAXVALUE NO CYCLE CACHE 10'

    EXEC(@Sql)
END
