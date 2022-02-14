IF EXISTS (SELECT name FROM sys.schemas WHERE name = N'Hist')
   BEGIN
      DROP SCHEMA [Hist]
	END
	GO
	
	CREATE SCHEMA [Hist] 
	GO