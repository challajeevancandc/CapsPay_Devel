IF NOT EXISTS (SELECT * FROM ADMINDB.sys.tables WHERE name = 'Recompile_SP')
BEGIN
    USE ADMINDB;
    CREATE TABLE Recompile_SP
    (
        id INT IDENTITY (1,1),
        objname VARCHAR(5000),
        created_on DATETIME NOT NULL DEFAULT GETDATE()
    );
END;