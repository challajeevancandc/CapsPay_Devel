SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[Vi_Interface_Transfer_Deduction] (@Pidinterface_Batch BIGINT)
AS
  BEGIN
      /*
      	call vi_interface_transfer_deduction(8602);
      */
      INSERT INTO Capspay.Vi_Interface_Timecard_Deduction
                  (interface_batch_id,
                   work_address_1,
                   work_city,
                   work_state,
                   work_zip,
                   work_country,
                   work_start_date,
                   work_end_date,
                   week_start_date,
                   ssn,
                   work_department,
                   work_division,
                   project_gl,
                   job_gl,
                   client_prod_job_num,
                   union_code,
                   earnings_code,
                   performance_type,
                   contract_name,
                   contract_id,
                   worker_comp_type,
                   paid_rate,
                   scale_rate,
                   cost_code,
                   pay_period,
                   work_units,
                   time_in,
                   meal1_out,
                   meal1_in,
                   meal2_out,
                   meal2_in,
                   time_out,
                   num_100_hrs,
                   num_150_hrs,
                   num_200_hrs,
                   num_oth_hrs,
                   oth_multiplier,
                   per_diem_amount,
                   misc_amount,
                   status,
                   msg,
                   is_deleted,
                   update_count,
                   created_on,
                   updated_on,
                   updated_by,
                   timecard_header_id,
                   is_deduction)
      SELECT interface_batch_id,
             work_address_1,
             work_city,
             work_state,
             work_zip,
             work_country,
             work_start_date,
             work_end_date,
             week_start_date,
             ssn,
             work_department,
             work_division,
             project_gl,
             job_gl,
             client_prod_job_num,
             union_code,
             earnings_code,
             performance_type,
             contract_name,
             contract_id,
             worker_comp_type,
             paid_rate,
             scale_rate,
             cost_code,
             pay_period,
             work_units,
             time_in,
             meal1_out,
             meal1_in,
             meal2_out,
             meal2_in,
             time_out,
             num_100_hrs,
             num_150_hrs,
             num_200_hrs,
             num_oth_hrs,
             oth_multiplier,
             per_diem_amount,
             misc_amount,
             status,
             msg,
             is_deleted,
             update_count,
             created_on,
             updated_on,
             updated_by,
             timecard_header_id,
             is_deduction
      FROM   Capspay.Vi_Interface_Timecard s
      WHERE  s.interface_batch_id = @Pidinterface_Batch
             AND s.is_deduction = 1
             AND s.is_deleted = 0;

      UPDATE Capspay.Vi_Interface_Timecard
      SET    Vi_interface_timecard.is_deleted = 1
      WHERE  Vi_Interface_Timecard.interface_batch_id = @Pidinterface_Batch
             AND Vi_Interface_Timecard.is_deleted = 0
             AND Vi_Interface_Timecard.is_deduction = 1;
  END 




GO
