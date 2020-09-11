
/* Filegroups for holding 7 years of data Inception-2013, 2014-2018 , 2019-2023 */

--SELECT DB_NAME()

/* Create File Group*/
ALTER DATABASE Caps_Pay_Payroll_Dev_Redesign ADD FILEGROUP FG_2013
GO                   
ALTER DATABASE Caps_Pay_Payroll_Dev_Redesign ADD FILEGROUP FG_2018
GO                   
    
/* Create Secondory files , Change path if needed */

ALTER DATABASE Caps_Pay_Payroll_Dev_Redesign
    ADD FILE 
    (
    NAME = [FL_2013],
    FILENAME = 'H:\Program Files\Microsoft SQL Server\CapsPay\FL_2013.ndf',
        SIZE = 5080 KB, 
        MAXSIZE = UNLIMITED, 
        FILEGROWTH = 2040 KB
    ) TO FILEGROUP [FG_2013]   
GO

ALTER DATABASE Caps_Pay_Payroll_Dev_Redesign
    ADD FILE 
    (
    NAME = [FL_2018],
    FILENAME = 'H:\Program Files\Microsoft SQL Server\CapsPay\FL_2018.ndf',
        SIZE = 5080 KB, 
        MAXSIZE = UNLIMITED, 
        FILEGROWTH = 2040 KB
    ) TO FILEGROUP [FG_2018]        

GO
---------------------------------------------------------------