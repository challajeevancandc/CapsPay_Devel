UPDATE CapsPay.Pr_Tax_Type SET State='WA' WHERE Tax_Type_Id=(SELECT Tax_Type_Id  FROM  CapsPay.Pr_Tax_Type WHERE Tax_Type='24-043-0000-CNTY-000') 

