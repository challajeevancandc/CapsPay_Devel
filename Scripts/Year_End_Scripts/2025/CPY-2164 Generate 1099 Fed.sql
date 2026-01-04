DECLARE @pay_year INT = 2025,
        @eor_id INT = 1;
BEGIN

    DECLARE @paytypeid INT =
            (
                SELECT Pay_Type_Id
                FROM CapsPay.Pr_Pay_Type
                WHERE Pay_Type = '71'
                      AND Is_Deleted = 0
            );

    DROP TABLE IF EXISTS #tmp_box_rental_details;
    CREATE TABLE #tmp_box_rental_details
    (
        eor_id INT,
        eor_employee_id INT,
        box_1_amount DECIMAL(18, 2)
    );

    INSERT INTO #tmp_box_rental_details
    (
        eor_id,
        eor_employee_id,
        box_1_amount
    )
    SELECT ig.Eor_Id,
           tch.Eor_Employee_Id,
           tcg.G_Gross
    FROM CapsPay.Pr_Invoice_Group ig (NOLOCK)
        INNER JOIN CapsPay.Ps_Pay_Sheet ps
            ON ps.Invoice_Group_Id = ig.Invoice_Group_Id
               AND ps.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Timecard_Header tch (NOLOCK)
            ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
               AND tch.Is_Deleted = 0
        INNER JOIN CapsPay.vw_Tc_Timecard_Gross tcg (NOLOCK)
            ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
               AND tcg.Is_Deleted = 0
    WHERE ig.Eor_Id = @eor_id
          AND ig.Is_Deleted = 0
          AND ig.Is_Sent_To_Accounting = 1
          AND tcg.Pay_Type_Id = @paytypeid
          AND ps.Pay_Year = @pay_year
    UNION ALL
    SELECT ig.Eor_Id,
           tch.Eor_Employee_Id,
           tcg.[Expense_Amount] AS box_1_amount
    FROM CapsPay.Pr_Invoice_Group ig (NOLOCK)
        INNER JOIN CapsPay.Ps_Pay_Sheet ps
            ON ps.Invoice_Group_Id = ig.Invoice_Group_Id
               AND ps.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Timecard_Header tch (NOLOCK)
            ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
               AND tch.Is_Deleted = 0
        INNER JOIN CapsPay.vw_Tc_Expense tcg (NOLOCK)
            ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
               AND tcg.Is_Deleted = 0
    WHERE ig.Eor_Id = @eor_id
          AND ig.Is_Deleted = 0
          AND ig.Is_Sent_To_Accounting = 1
          AND ig.Is_Finalized = 1
          AND tcg.Pay_Type_Id = @paytypeid
          AND ps.Pay_Year = @pay_year
    UNION ALL
    SELECT ig.Eor_Id,
           tch.Eor_Employee_Id,
           tcg.[Other_Pay_Total_Gross] AS box_1_amount
    FROM CapsPay.Pr_Invoice_Group ig (NOLOCK)
        INNER JOIN CapsPay.Ps_Pay_Sheet ps
            ON ps.Invoice_Group_Id = ig.Invoice_Group_Id
               AND ps.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Timecard_Header tch (NOLOCK)
            ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
               AND tch.Is_Deleted = 0
        INNER JOIN CapsPay.vw_Tc_Other_Pay tcg (NOLOCK)
            ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
               AND tcg.Is_Deleted = 0
    WHERE ig.Eor_Id = @eor_id
          AND ig.Is_Deleted = 0
          AND ig.Is_Sent_To_Accounting = 1
          AND ig.Is_Finalized = 1
          AND tcg.Pay_Type_Id = @paytypeid
          AND ps.Pay_Year = @pay_year;

    DROP TABLE IF EXISTS #tmp_box_rentals;
    CREATE TABLE #tmp_box_rentals
    (
        eor_id INT,
        eor_employee_id INT,
        box_1_amount DECIMAL(18, 2)
    );

    INSERT INTO #tmp_box_rentals
    (
        eor_id,
        eor_employee_id,
        box_1_amount
    )
    SELECT eor_id,
           eor_employee_id,
           SUM(box_1_amount)
    FROM #tmp_box_rental_details
    WHERE eor_employee_id=1031924
    GROUP BY eor_id,
             eor_employee_id;
             DROP TABLE IF EXISTS #latestmailingaddresseff
    SELECT addr.Eor_Employee_Id,MAX(addr.Effective_Date) AS Effective_Date
    INTO #latestmailingaddresseff
    FROM #tmp_box_rentals t
    JOIN CapsPay.Eo_Eor_Employee_Address addr ON addr.Eor_Employee_Id = t.eor_employee_id AND addr.Is_Deleted=0
    WHERE addr.Addr_Type='M' AND addr.Is_Latest=1
    GROUP BY addr.Eor_Employee_Id

             SELECT CONCAT('CastCrew_TCAPSState_1099MISC_Data_File',IIF(@eor_id=1,'1_','2_'),FORMAT(GETDATE(),'MMddyyyyhhmm')) AS fileName

    SELECT UPPER(eor.Corp_Name) Payer_Name1,
           '' Payer_Name2,
           UPPER(CONCAT(eor.Addr_Line_1, ' ', eor.Addr_Line_2)) Payer_Street_Address,
           UPPER(eor.City) Payer_City,
           UPPER(eor.State) Payer_State,
           UPPER(eor.Zip) Payer_Zip,
           '8188486022' Payer_Phone,
           eor.Fed_Id Payer_TIN,
           CASE
               WHEN loc.Fed_Id IS NOT NULL THEN
                   CONCAT(SUBSTRING(loc.Fed_Id, 1, 2), '-', SUBSTRING(loc.Fed_Id, 3, LEN(loc.Fed_Id)))
               ELSE
                   CONCAT(SUBSTRING(empm.SSN, 1, 3), '-', SUBSTRING(empm.SSN, 4, 2), '-', SUBSTRING(empm.SSN, 6, 9))
           END Recipient_TIN,
           UPPER(CASE
               WHEN loc.Fed_Id IS NOT NULL THEN
                   loc.Corp_Name
               ELSE
                   CONCAT(
                             empm.First_Name,
                             ' ',
                             IIF(ISNULL(empm.Middle_Initial, '') != '', ISNULL(empm.Middle_Initial, ''), ''),
                             IIF(ISNULL(empm.Middle_Initial, '') != '', ' ', ''),
                             empm.Last_Name
                         )
           END) Recipient_Name1,
           '' Recipient_Name2,
           UPPER(CASE
               WHEN loc.Fed_Id IS NOT NULL THEN
                   CONCAT(loc.Addr_Line_1, ' ', ISNULL(loc.Addr_Line_2, ''))
               ELSE
                   CONCAT(addr.Addr_Line_1, ' ', ISNULL(addr.Addr_Line_2, ''))
           END) AS Recipient_Street_Address,
           UPPER(CASE
               WHEN loc.Fed_Id IS NOT NULL THEN
                   loc.City
               ELSE
                   addr.City
           END) Recipient_City,
           UPPER(CASE
               WHEN loc.Fed_Id IS NOT NULL THEN
                   loc.State
               ELSE
                   addr.State
           END) Recipient_State,
           UPPER(CASE
               WHEN loc.Fed_Id IS NOT NULL THEN
                   loc.Zip
               ELSE
                   addr.Zip
           END) Recipient_Zip,
           '' Account_Number,
           '' FATCA,
           '' [2nd_TIN],
           tax.box_1_amount Box1_Rents,
           '' Box2_Royalties,
           '' Box3_OtherInc,
           '' Box4_FedIncTax,
           '' Box5_Boat,
           '' Box6_Medical,
           '' Box7_NonEmp,
           '' Box8_SubstPmt,
           '' Box9_Sales,
           '' Box10_Crop,
           '' Box13_Gpara,
           '' Box14_PmtAtty,
           '' Box15A_409ADefer,
           '' Box15B_409AInc,
           '' Box16A_State1Tax,
           '' Box16B_State2Tax,
           '' Box17A_State1PayerNum,
           '' Box17B_State2PayerNum,
           '' Box18A_State1Inc,
           '' Box18B_State2Inc
    FROM #tmp_box_rentals tax
        JOIN CapsPay.Aa_Eor eor
            ON eor.Eor_Id = tax.eor_id
               AND eor.Is_Deleted = 0
        JOIN CapsPay.Eo_Eor_Employee emp
            ON emp.Eor_Id = eor.Eor_Id
               AND emp.Eor_Employee_Id = tax.eor_employee_id
               AND emp.Is_Deleted = 0
        LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp loc
            ON loc.Eor_Loan_Out_Corp_Id = emp.Eor_Loan_Out_Corp_Id
               AND loc.Is_Deleted = 0
        JOIN CapsPay.Eo_Eor_Employee_Master empm
            ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
               AND empm.Is_Deleted = 0
        JOIN #latestmailingaddresseff addreff ON addreff.Eor_Employee_Id = emp.Eor_Employee_Id
        JOIN CapsPay.Eo_Eor_Employee_Address addr
            ON addr.Eor_Employee_Id = emp.Eor_Employee_Id
            AND addreff.Effective_Date=addr.Effective_Date
               AND addr.Is_Deleted = 0
               AND addr.Is_Latest = 1
               AND addr.Addr_Type = 'M'
    WHERE eor.Is_Deleted = 0
          AND tax.box_1_amount >=600
END;
