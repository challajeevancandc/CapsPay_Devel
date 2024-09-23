SET ANSI_NULLS ON;
GO

SET QUOTED_IDENTIFIER ON;
GO



CREATE PROCEDURE [CapsPay].[usp_get_batch_defaults_list] (@P_Batch_Id BIGINT)
AS
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

BEGIN

        SELECT      pb.Batch_Id AS batchId,
                    FORMAT(pb.Work_Start_Date,'MM/dd/yyyy') AS batchWorkStartDate,
                    FORMAT(pb.Work_End_Date,'MM/dd/yyyy') AS batchWorkEndDate,
                    ISNULL(pb.Is_Exclude_Weekends,0) AS isExcludeWeekends,
                    ISNULL(pb.Is_Combine_To_One_Line,0) AS isCombineToOneLine,
                    pbd.Batch_Gross_Defaults_Id AS batchGrossDefaultsId,
                    FORMAT(pbd.Work_Start_Date,'MM/dd/yyyy') AS workStartDate,
                    FORMAT(pbd.Work_End_Date,'MM/dd/yyyy') AS workEndDate,
                    IIF(pbd.Project_Location_Id IS NOT NULL,proj_loc.Project_Location_Id,0) AS projectLocationId,
                    pbd.Payment_Type_Id AS paymentTypeId,
                    pt.Scale AS paySacle,
                    pt.Description AS payDescription,
                    pbd.Units AS units,
                    pbd.Amount AS amount,
                    pbd.Is_Deleted AS isDeleted,
                    pbd.Updated_By AS updatedBy,
					pt.Scale AS scale,
					pt.Pay_Type AS payType,
					usr.User_Id AS updatedUserName,
					pbd.Updated_On AS updatedOn,
					IIF(ISNULL(pbd.Project_Location_Id,0)=0 AND ISNULL(pbd.Is_Home_State,0)=1,'HOME STATE',CONCAT(loc.loc_code, ' - ', COALESCE(proj_loc.zip, loc.zip))) AS locationCode,
					pbd.is_Home_State As isHomeState,
					pbd.Row_Identifier AS identifier,
					pbd.Column_Identifier AS columnIdentifier,
					ISNULL(proj_loc.State,'') AS workstate,
					ISNULL(proj_loc.Country,'') AS workCountry,
					ISNULL(proj_loc.Geocode,'') AS Geocode
          FROM      CapsPay.Pa_Batch pb
         INNER JOIN CapsPay.Pa_Batch_Gross_Defaults pbd
            ON pbd.Batch_Id        = pb.Batch_Id
           AND pb.Is_Deleted       = 0
         INNER JOIN CapsPay.Pr_Pay_Type pt
            ON pbd.Payment_Type_Id = pt.Pay_Type_Id
           AND pt.Is_Deleted       = 0
		LEFT JOIN CapsPay.Sys_Security_User usr 
			ON usr.Security_User_Id = pbd.Updated_By
			AND usr.Is_Deleted=0
		LEFT JOIN Capspay.Cl_Project_Location proj_loc
			ON proj_loc.project_location_id = pbd.Project_Location_Id 
			AND proj_loc.Is_Deleted = 0
		LEFT JOIN Capspay.Su_Location loc
			ON loc.location_id = proj_loc.location_id
			AND loc.Is_Deleted = 0
         WHERE      pb.Batch_Id = @P_Batch_Id
           AND      pb.Is_Deleted    = 0
		   and pbd.is_deleted = 0
		   order by pbd.Work_Start_Date;
END;

GO
