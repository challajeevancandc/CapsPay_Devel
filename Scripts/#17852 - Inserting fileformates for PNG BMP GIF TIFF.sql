
INSERT INTO CapsPay.File_Formats
(
    Category,
    File_Format_Type,
    Is_Deleted,
    Created_On,
    Created_By,
    App_Format
)
VALUES
(   
	'Batch', -- Category - varchar(50)
    'PNG', -- File_Format_Type - varchar(10)
	0, -- Is_Deleted - bit
    GETDATE(), -- Created_On - datetime
    10347, -- Created_By - int
    'image/png'  -- App_Format - varchar(150)
)

----------------------------------------------------------
INSERT INTO CapsPay.File_Formats
(
    Category,
    File_Format_Type,
    Is_Deleted,
    Created_On,
    Created_By,
    App_Format
)
VALUES
(   
	'Batch', -- Category - varchar(50)
    'TIFF', -- File_Format_Type - varchar(10)
	0, -- Is_Deleted - bit
    GETDATE(), -- Created_On - datetime
    10347, -- Created_By - int
    'image/tiff'  -- App_Format - varchar(150)
)
----------------------------------------------------------
INSERT INTO CapsPay.File_Formats
(
    Category,
    File_Format_Type,
    Is_Deleted,
    Created_On,
    Created_By,
    App_Format
)
VALUES
(   
	'Batch', -- Category - varchar(50)
    'BMP', -- File_Format_Type - varchar(10)
	0, -- Is_Deleted - bit
    GETDATE(), -- Created_On - datetime
    10347, -- Created_By - int
    'image/bmp'  -- App_Format - varchar(150)
)
----------------------------------------------------------
INSERT INTO CapsPay.File_Formats
(
    Category,
    File_Format_Type,
    Is_Deleted,
    Created_On,
    Created_By,
    App_Format
)
VALUES
(   
	'Batch', -- Category - varchar(50)
    'GIF', -- File_Format_Type - varchar(10)
	0, -- Is_Deleted - bit
    GETDATE(), -- Created_On - datetime
    10347, -- Created_By - int
    'image/gif'  -- App_Format - varchar(150)
)
--------------------------------------------------------

