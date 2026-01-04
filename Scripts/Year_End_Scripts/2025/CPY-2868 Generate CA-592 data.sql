DECLARE @pay_year INT = 2025,
        @eor_id INT = 3;
BEGIN

--CastCrew_TCAPS_CA592B_Data_file1_120420250943
SELECT CONCAT('CastCrew_',IIF(DB_NAME()='Caps_Pay_Payroll_Prod','P','T'),'CA592B_Data_file1',IIF(@eor_id=1,'1_','2_'),FORMAT(GETDATE(),'MMddyyyyhhmm')) AS fileName

    SELECT @pay_year AS "Tax year",
           '' AS "Amended (place an 'X' in this field if appropriate)",
           '' AS "Payee's  First Name",
           '' AS "Payee's Middle Name or Middle Initial",
           UPPER(ps.Payee) AS "Payee's Last Name / Corporation Name / Partnership Name",
           '' AS "Filler",
           UPPER(CONCAT(addr.Addr_Line_1, IIF(addr.Addr_Line_2 IS NOT NULL, ' ', ''), ISNULL(addr.Addr_Line_2, ''))) AS "Payee's Address (Suite, Room, PO Box, or PMB No.)",
           '' AS "Filler",
           UPPER(addr.City) AS "Payee's City",
           UPPER(addr.State) AS "Payee's  State or Province",
           UPPER(addr.Zip) AS "Payee's ZIP Code or Foreign Postal Code",
           UPPER(addr.Country) AS "Payee's Foreign Country",
           '' AS "Payee's SSN or ITIN",
           loc.Fed_Id AS "Payee's FEIN",
           '' AS "Payee's California Corp No.",
           '' AS "Payee's California SOS File No.",
           UPPER(eor.Corp_Name) AS "Witholding Agent's (Payer/S Corporation/Partnership/LLC/Trust) Name",
           UPPER(CONCAT(eor.Addr_Line_1, IIF(eor.Addr_Line_2 IS NOT NULL, ' ', ''), ISNULL(eor.Addr_Line_2, ''))) AS "Witholding Agent's Address (Suite, Room, PO Box, or PMB No.)",
           '' AS "Filler",
           UPPER(eor.City) AS "Withholding Agent's City",
           UPPER(eor.State) AS "Withholding Agent's State",
           UPPER(eor.Zip) AS "Withholding Agent's ZIP Code",
           '' AS "Withholding Agent's SSN or ITIN",
           eor.Fed_Id AS "Withholding Agent's FEIN",
           '' AS "Withholding Agent's California Corp No.",
           '' AS "Withholding Agent's California SOS File No.",
           '8188486022' AS "Withholding Agent's Daytime telephone number in format 1234567890",
           '' AS "Payments to Independent Contractors (place an 'X' in this field if appropriate)",
           '' AS "Elective Withholding (place an 'X' in this field if appropriate)",
           '' AS "Rents or Royalties (place an 'X' in this field if appropriate)",
           '' AS "Estate Distributions (place an 'X' in this field if appropriate)",
           '' AS "Trust Distributions (place an 'X' in this field if appropriate)",
           '' AS "Allocations to Foreign (non-U.S.) Nonresident Partners/Members (place an 'X' in this field if appropriate)",
           'X' AS "Distributions to Domestic (U.S.)",
           '' AS "Elective Withholding/Indian Tribe (place an 'X' in this field if appropriate)",
           '' AS "Other (place an 'X' in this field if appropriate)",
           '' AS "Description (if Field # 36 Other is marked, you must enter a description here.  Otherwise, leave blank.)",
           SUM(tax.Amount_Calculated_On) AS "Total income subject to withholding (enter in the format 999999999.99)",
           SUM(tax.Amount) AS "Total California tax withheld excluding backup withholding (enter in the format 999999999.99)",
           '' AS "Total Backup Withholding (enter in the format 999999999.99)"
    FROM CapsPay.Pr_Invoice_Group ig
        JOIN CapsPay.Ps_Pay_Sheet ps
            ON ps.Invoice_Group_Id = ig.Invoice_Group_Id
               AND ps.Is_Deleted = 0
        JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
               AND tch.Is_Deleted = 0
        JOIN CapsPay.Ps_Eor_Tax tax
            ON tax.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tax.Is_Deleted = 0
        JOIN CapsPay.Pr_Tax_Type pt
            ON pt.Tax_Type_Id = tax.Tax_Type_Id
               AND pt.Is_Deleted = 0
        JOIN CapsPay.Eo_Eor_Employee_Address addr
            ON addr.Eor_Employee_Address_Id = ps.Eor_Employee_Address_Res_Id
        JOIN CapsPay.Eo_Eor_Loan_Out_Corp loc
            ON loc.Eor_Loan_Out_Corp_Id = ps.Eor_Loan_Out_Corp_Id
               AND loc.Is_Deleted = 0
        JOIN CapsPay.Aa_Eor eor
            ON eor.Eor_Id = ig.Eor_Id
    WHERE ig.Eor_Id = @eor_id
          AND ig.Is_Deleted = 0
          AND ig.Is_Sent_To_Accounting = 1
          AND YEAR(ig.Pay_Date) = @pay_year
          AND pt.Tax_Type_Id = 13174
    GROUP BY ps.Payee,
             CONCAT(addr.Addr_Line_1, IIF(addr.Addr_Line_2 IS NOT NULL, ' ', ''), ISNULL(addr.Addr_Line_2, '')),
             addr.City,
             addr.State,
             addr.Zip,
             addr.Country,
             loc.Fed_Id,
             eor.Corp_Name,
             CONCAT(eor.Addr_Line_1, IIF(eor.Addr_Line_2 IS NOT NULL, ' ', ''), ISNULL(eor.Addr_Line_2, '')),
             eor.City,
             eor.State,
             eor.Zip,
             eor.Fed_Id
    HAVING SUM(tax.Amount) > 0;
END;