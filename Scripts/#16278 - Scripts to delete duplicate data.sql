UPDATE CapsPay.Cl_Client_Protocol
SET Is_Deleted = 1,
    Updated_By = 10347,
    Updated_On = GETDATE()
WHERE Client_Protocol_Id IN
      (
          SELECT Client_Protocol_Id
          FROM
          (
              SELECT *,
                     ROW_NUMBER() OVER (PARTITION BY Client_Id ORDER BY Client_Protocol_Id DESC) AS rn
              FROM CapsPay.Cl_Client_Protocol WITH (NOLOCK)
              WHERE Is_Deleted = 0
          ) x
          WHERE x.rn > 1
      );

