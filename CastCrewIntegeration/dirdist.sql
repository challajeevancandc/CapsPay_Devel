INSERT  INTO dirdist
        SELECT TOP 10
                pp.Check_Number AS check_sequence ,
                bank.Acct_Type AS account_type ,
                pp.Amount AS deposit_amount ,
                bank.Bank_Account AS dfi_account_num ,
                bank.Bank_Route AS aba_number ,
                pp.Bank_Acct AS dd_account_num ,
                pp.Bank_Route AS dd_bank_code ,
                NULL AS bacs_random_val ,
                NULL AS in_use
        FROM    CapsPay.Ps_Payment pp
                INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = pp.Pay_Sheet_Id
                                                      AND ps.Is_Deleted = 0
                INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                                                          AND ig.Is_Deleted = 0
                LEFT JOIN CapsPay.Aa_Bank bank ON bank.Bank_Id = ig.Bank_Id --AND bank.Is_Deleted=0
        WHERE   pp.Is_Deleted = 0
                AND ig.Is_Sent_To_Accounting = 1;