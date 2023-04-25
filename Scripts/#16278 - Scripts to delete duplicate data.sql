DELETE FROM CapsPay.Cl_Client_Protocol
WHERE Client_Protocol_Id NOT IN
      (
          SELECT MAX(Client_Protocol_Id) AS MaxRecordID
          FROM CapsPay.Cl_Client_Protocol WITH (NOLOCK)
          WHERE Is_Deleted = 0
          GROUP BY Client_Id
      );

