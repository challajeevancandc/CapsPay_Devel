UPDATE CapsPay.Fr_Fringe_Line_Detail
   SET ER_MATCH_MAX_PERCENT = 0.00
 WHERE ER_MATCH_MAX_PERCENT IS NULL;


UPDATE CapsPay.Fr_Fringe_Line_Detail
   SET Max_Units_Weekly = 0.00
 WHERE Max_Units_Weekly IS NULL;