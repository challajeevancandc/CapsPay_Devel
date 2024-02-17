
--use Caps_Pay_Payroll_DEV_Redesign
--use caps_pay_payroll_prod
DECLARE @batch_id BIGINT = 1617880                       
DECLARE @project_id BIGINT
DECLARE @loc_state VARCHAR(20), @zip VARCHAR(15) = '78666' 

SELECT @project_id = project_id FROM capspay.pa_batch WHERE is_deleted = 0 AND batch_id = @batch_id;
--SELECT @project_id 

SELECT @loc_state = state from capspay.cl_project_location where is_deleted = 0 AND project_id = @project_id AND zip = @zip
--SELECT @loc_state 
SELECT * from capspay.cl_project_location where is_deleted = 0 AND project_id = @project_id AND zip = @zip
SELECT * FROM capspay.su_location where loc_state = @loc_state; 

-- copy values from query and update below
DECLARE @user INT = 46606, @updated_on DATETIME = GETDATE()
DECLARE @location_id BIGINT = 59, @project_location_id BIGINT = 1007843;
DECLARE @geoCode varchar(100)=''

UPDATE capspay.cl_project_location 
SET location_id = @location_id, -- original value = 12
Geocode = @geoCode, 
updated_by = @user, 
updated_on = @updated_on 
WHERE project_location_id = @project_location_id

GO



