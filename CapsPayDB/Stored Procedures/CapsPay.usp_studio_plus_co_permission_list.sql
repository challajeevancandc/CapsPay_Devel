SET QUOTED_IDENTIFIER ON;
GO

SET ANSI_NULLS ON;
GO
CREATE PROCEDURE CapsPay.usp_studio_plus_co_permission_list
    (@P_Client_Id INT)
AS
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    BEGIN

        ;WITH coordlist
         AS (   SELECT  DISTINCT
                        su.Security_User_Id AS userId,
                        su.First_Name       AS firstName,
                        su.Last_Name        AS lastName,
                        su.Email            AS email
                FROM
                        CapsPay.Cl_Client              cl WITH (NOLOCK)
                    INNER JOIN
                        CapsPay.Cl_Client_Coordinators co WITH (NOLOCK)
                            ON co.Client_Id        = cl.Client_Id
                               AND  co.Is_Deleted  = 0
                    INNER JOIN
                        CapsPay.Sys_Security_User      su WITH (NOLOCK)
                            ON su.Security_User_Id = co.Coordinator_User_Id
                               AND  su.Is_Deleted  = 0
                WHERE
                        cl.Client_Id                  = @P_Client_Id
                        AND ISNULL(su.First_Name, '') != ''
                        AND ISNULL(su.Last_Name, '')  != ''
                        AND ISNULL(su.Email, '')      != ''
                        AND cl.Is_Deleted             = 0
						AND ISNULL(cl.Is_Studio_Plus_Folder_Created,0)=1						
						),
              userpermissionlist
         AS (   SELECT  DISTINCT
                        su.Security_User_Id AS userId,
                        su.First_Name       AS firstName,
                        su.Last_Name        AS lastName,
                        su.Email            AS email
                FROM
                        CapsPay.Studio_Plus_User_Permissions up WITH (NOLOCK)
                    INNER JOIN
                        CapsPay.Sys_Security_User            su WITH (NOLOCK)
                            ON su.Security_User_Id = up.Security_User_Id
                               AND  su.Is_Deleted  = 0
                WHERE
                        up.Client_Id                  = @P_Client_Id
                        AND ISNULL(su.First_Name, '') != ''
                        AND ISNULL(su.Last_Name, '')  != ''
                        AND ISNULL(su.Email, '')      != ''
                        AND up.Is_Deleted             = 0)
        SELECT
                co.userId,
                co.firstName,
                co.lastName,
                co.email,
                1 AS isAdd,
                0 AS isRemove
        FROM
                coordlist          co
            LEFT JOIN
                userpermissionlist up
                    ON up.userId = co.userId
        WHERE
                up.userId IS NULL
        UNION ALL
        SELECT
                up.userId,
                up.firstName,
                up.lastName,
                up.email,
                0 AS isAdd,
                1 AS isRemove
        FROM
                coordlist          co
            RIGHT JOIN
                userpermissionlist up
                    ON up.userId = co.userId
        WHERE
                co.userId IS NULL;

    END;