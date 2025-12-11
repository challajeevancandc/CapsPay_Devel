/*
	CPY-3843 - Batch 1904231 - Work Location
	REQUEST:   Please update work location 
				from California - Los Angeles County - 93063 
				to CALIFORNIA OUTSIDE SF/LAC/WEHO - 93063.
				
*/
DECLARE @batch_id BIGINT = 1904231; 
DECLARE @loc_state VARCHAR(20);
DECLARE @zip VARCHAR(15) = '93063'; 
DECLARE @state VARCHAR(20) = 'CA';
DECLARE @project_id BIGINT = 185228;

--  Pick up ProjectId and Location Id for the given batch_Id
SELECT project_id FROM capspay.pa_batch WHERE is_deleted = 0 AND batch_id = @batch_id;
SELECT Project_Location_Id, state from capspay.cl_project_location where is_deleted = 0 AND project_id = @project_id AND zip = @zip;
-- Pickup Project_Location's data for the given state, city and zip 
SELECT * FROM capspay.su_location where is_deleted = 0 AND loc_state = @state AND Loc_Name = 'CALIFORNIA OUTSIDE SF/LAC/WEHO';
SELECT Location_Id, City, state, zip,Geocode, Municipality_Code  from capspay.cl_project_location where is_deleted = 0 AND State = @state AND zip = @zip and Location_Id = 1;

-- Copy values from query and update below
DECLARE @user INT = 10347;
DECLARE @updated_on DATETIME = GETDATE();
DECLARE @project_location_id BIGINT = 1712186;
DECLARE @location_id BIGINT = 1;
DECLARE @City VARCHAR(50) = 'LOS ANGELES';

UPDATE 
	capspay.cl_project_location 
SET 
	Location_id = @location_id, 	
	City = @City,
	Updated_by = @user, 
	Updated_on = @updated_on 
WHERE 
	Project_Location_Id = @project_location_id

