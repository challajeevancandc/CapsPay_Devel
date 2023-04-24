SELECT *
FROM CapsPay.Cl_Client_Protocol
WHERE Client_Protocol_Id NOT IN
      (
          SELECT MAX(Client_Protocol_Id) AS MaxRecordID
          FROM CapsPay.Cl_Client_Protocol
          GROUP BY Client_Id
      );

--TO REMOVE DUPLICATE DATA EXCLUDING RECENT RECORD REPLACE SELECT WITH DELETE STATEMENT