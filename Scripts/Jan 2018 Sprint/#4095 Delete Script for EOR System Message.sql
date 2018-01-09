TRUNCATE TABLE capspay.sys_system_status

SET IDENTITY_INSERT capspay.sys_system_status ON;
INSERT INTO capspay.Sys_System_Status (   System_Status_Id,Is_System_Down ,
                                  System_Message ,
                                  Is_Deleted ,
                                  Update_Count ,
                                  Updated_On ,
                                  Updated_By
                              )
SELECT 1 AS System_Status_Id,0 AS Is_System_Down,'' AS System_Message,0 AS Is_Deleted,0 AS Update_Count,GETDATE() AS Updated_On,15201 AS Updated_By
SET IDENTITY_INSERT capspay.sys_system_status OFF;