SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE CapsPay.usp_get_contract_schedule_occupation_details 
@P_UnionLocal_Id INT,
@P_Client_Id INT,
@P_Project_Id INT,
@P_Location_Id INT,
@P_Contract_Type VARCHAR(50),
@P_Schedule_Occupation_Id INT,
@P_Hirelocation_Id INT,
@P_Occupation_Code VARCHAR(50)

AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    		DROP TABLE IF EXISTS #contractDetail;  
			CREATE TABLE #contractDetail
                        (
							contractId INT,
							contractUnionId INT,
							scheduleOccupationId INT,
							scheduleId INT
						);

			INSERT INTO #contractDetail
			(
					contractId,
					contractUnionId,
					scheduleOccupationId,
					scheduleId
			)

            SELECT  DISTINCT
                    cont.Contract_Id AS contractId,
                    sched.Union_Contract_Id AS contractUnionId,
                    sched_occ.Schedule_Occupation_Id AS scheduleOccupationId,
                    sched.Schedule_Id scheduleId

			FROM	CapsPay.Ax_Union_Local            un
                INNER JOIN
                    CapsPay.Hg_Union_Contract         un_cont
                        ON un_cont.Union_Local_Id = un.Union_Local_Id
                           AND un_cont.Is_Deleted = 0
                INNER JOIN
                    CapsPay.Hg_Contract               cont
                        ON cont.Contract_Id = un_cont.Contract_Id
                           AND cont.Is_Deleted = 0
                           AND cont.Is_Active = 1
                INNER JOIN
                    CapsPay.Hg_Contract_Type          ct
                        ON ct.Contract_Type_Id = cont.Contract_Type_Id
                           AND ct.Is_Deleted = 0
                INNER JOIN
                    CapsPay.Hg_Schedule               sched
                        ON un_cont.Union_Contract_Id = sched.Union_Contract_Id
                           AND sched.Is_Deleted = 0
                INNER JOIN
                    CapsPay.Hg_Schedule_Occupation    sched_occ
                        ON sched.Schedule_Id = sched_occ.Schedule_Id
                           AND sched_occ.Is_Active = 1
                           AND sched_occ.Is_Deleted = 0
                INNER JOIN
                    CapsPay.Hg_Contract_Work_Location cont_work_loc
                        ON cont_work_loc.Contract_Id = cont.Contract_Id
                           AND cont_work_loc.Is_Deleted = 0
                INNER JOIN
                    CapsPay.Cl_Client_Contract        cl_cont
                        ON cl_cont.Contract_Id = cont.Contract_Id
                           AND cl_cont.Is_Deleted = 0
                           AND cl_cont.Client_Id = @P_Client_Id
                LEFT JOIN
                    CapsPay.Hg_Contract_Hire_Location cont_hloc
                        ON cont_hloc.Contract_Id = cont.Contract_Id
                           AND cont_hloc.Is_Deleted = 0
            WHERE	
					un.Union_Local_Id = @P_UnionLocal_Id
                    AND cont_work_loc.Location_Id = @P_Location_Id
                    AND ct.Contract_Type = @P_Contract_Type
                    AND un.Is_Deleted = 0
                    AND cl_cont.Contract_Id IS NOT NULL
                    AND
                        (
                            cont_hloc.Hire_Location_Id = @P_Hirelocation_Id
                            OR @P_Hirelocation_Id IS NULL
                        )
					AND 
						(
							sched_occ.Occ_Code = @P_Occupation_Code
							OR @P_Occupation_Code IS NULL
						)
					AND 
						(
							sched_occ.Schedule_Occupation_Id =@P_Schedule_Occupation_Id
							OR @P_Schedule_Occupation_Id IS NULL
						);


			INSERT INTO #contractDetail
			(
					contractId,
					contractUnionId,
					scheduleOccupationId,
					scheduleId
			)

            SELECT  DISTINCT
                    cont.Contract_Id AS contractId,
                    sched.Union_Contract_Id AS contractUnionId,
                    sched_occ.Schedule_Occupation_Id AS scheduleOccupationId,
                    sched.Schedule_Id scheduleId
            FROM	CapsPay.Ax_Union_Local            un
                INNER JOIN
                    CapsPay.Hg_Union_Contract         un_cont
                        ON un_cont.Union_Local_Id = un.Union_Local_Id
                           AND un_cont.Is_Deleted = 0
                INNER JOIN
                    CapsPay.Hg_Contract               cont
                        ON cont.Contract_Id = un_cont.Contract_Id
                           AND cont.Is_Deleted = 0
                           AND cont.Is_Active = 1
                INNER JOIN
                    CapsPay.Hg_Contract_Type          ct
                        ON ct.Contract_Type_Id = cont.Contract_Type_Id
                           AND ct.Is_Deleted = 0
                INNER JOIN
                    CapsPay.Hg_Schedule               sched
                        ON un_cont.Union_Contract_Id = sched.Union_Contract_Id
                           AND sched.Is_Deleted = 0
                INNER JOIN
                    CapsPay.Hg_Schedule_Occupation    sched_occ
                        ON sched.Schedule_Id = sched_occ.Schedule_Id
                           AND sched_occ.Is_Active = 1
                           AND sched_occ.Is_Deleted = 0
                INNER JOIN
                    CapsPay.Hg_Contract_Work_Location cont_work_loc
                        ON cont_work_loc.Contract_Id = cont.Contract_Id
                           AND cont_work_loc.Is_Deleted = 0
                LEFT JOIN
                    CapsPay.Hg_Contract_Hire_Location cont_hloc
                        ON cont_hloc.Contract_Id = cont.Contract_Id
                           AND cont_hloc.Is_Deleted = 0
                INNER JOIN
                    CapsPay.Cl_Project_Contract       proj_cont
                        ON proj_cont.Contract_Id = cont.Contract_Id
                           AND proj_cont.Is_Deleted = 0
                           AND proj_cont.Project_Id = @P_Project_Id
            WHERE	
					un.Union_Local_Id = @P_UnionLocal_Id
                    AND cont_work_loc.Location_Id = @P_Location_Id
                    AND ct.Contract_Type = @P_Contract_Type
                    AND un.Is_Deleted = 0
					AND proj_cont.Contract_Id IS NOT NULL
                    AND
                        (
                            cont_hloc.Hire_Location_Id = @P_Hirelocation_Id
                            OR @P_Hirelocation_Id IS NULL
                        )
					AND 
						(
							sched_occ.Occ_Code = @P_Occupation_Code
							OR @P_Occupation_Code IS NULL
						)
					AND 
						(
							sched_occ.Schedule_Occupation_Id =@P_Schedule_Occupation_Id
							OR @P_Schedule_Occupation_Id IS NULL
						)
					AND NOT EXISTS
					(
						SELECT
						    1
						FROM
						    #contractDetail
					);
		SELECT * FROM #contractDetail;
END;