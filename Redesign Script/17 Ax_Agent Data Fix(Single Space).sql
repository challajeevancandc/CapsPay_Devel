UPDATE dbo.Ax_Agent
SET Email=''
WHERE email=' '
GO
UPDATE dbo.Ax_Agent
SET Phone1=''
WHERE Phone1=' '
GO
UPDATE dbo.Ax_Agent
SET Phone2=''
WHERE Phone2=' '
GO
UPDATE dbo.Ax_Agent
SET Fax=''
WHERE Fax=' '
GO
UPDATE dbo.Ax_Agent
SET Country=''
WHERE Country=' '
GO
UPDATE dbo.Ax_Agent
SET Country='US'
WHERE Country='USA'
GO
UPDATE dbo.Ax_Agent
SET Country='US'
WHERE Country=' USA'
GO