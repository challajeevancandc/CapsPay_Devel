USE ADMINDB;
IF NOT EXISTS (SELECT * FROM ADMINDB.sys.tables WHERE name = 'Recompiled_Stored_Procedures')
BEGIN
    CREATE TABLE Recompiled_Stored_Procedures
    (
        Id INT IDENTITY (1,1),
        Obj_Name VARCHAR(5000),
		Elapsed_Time_Seconds INT,
        Created_On DATETIME NOT NULL DEFAULT GETDATE()
    );
END;

