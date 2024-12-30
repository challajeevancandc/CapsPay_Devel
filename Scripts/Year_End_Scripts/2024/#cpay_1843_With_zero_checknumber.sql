SELECT ps.Check_Number,
       ps.Pay_Date,
       ps.Net_Amount,
       pp.Amount AS paidamount
FROM CapsPay.Ps_Pay_Sheet ps
    JOIN CapsPay.Ps_Payment pp
        ON pp.Pay_Sheet_Id = ps.Pay_Sheet_Id
           AND pp.Is_Deleted = 0
WHERE ps.Is_Deleted = 0
      AND ps.Check_Number IS NOT NULL
      AND ISNULL(pp.Check_Number, 0) = 0
      AND YEAR(ps.Pay_Date) = 2024;