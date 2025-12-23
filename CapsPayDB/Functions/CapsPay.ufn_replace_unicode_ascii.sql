CREATE FUNCTION CapsPay.ufn_replace_unicode_ascii
(
    @P_Input_Value VARCHAR(100)
)
RETURNS VARCHAR(100)
AS
BEGIN
    RETURN TRANSLATE(
                        @P_Input_Value,
                        N'ÁÀÂÄÃÅáàâäãåÉÈÊËéèêëÍÌÎÏíìîïÓÒÔÖÕóòôöõÚÙÛÜúùûüÇçÑñÝý',
                        N'AAAAAAaaaaaaEEEEeeeeIIIIiiiiOOOOOoooooUUUUuuuuCcNnYy'
                    );
END;