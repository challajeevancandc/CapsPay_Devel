IF NOT EXISTS (SELECT * FROM ADMINDB.sys.tables WHERE name = 'Recompile_SP')
BEGIN
    USE ADMINDB;
    CREATE TABLE Recompile_SP
    (
        Id INT IDENTITY (1,1),
        Obj_Name VARCHAR(5000),
		Elapsed_Time_Seconds INT,
        Created_On DATETIME NOT NULL DEFAULT GETDATE()
    );
END;