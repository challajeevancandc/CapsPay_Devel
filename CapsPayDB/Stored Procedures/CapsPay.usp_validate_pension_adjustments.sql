CREATE PROCEDURE [CapsPay].[usp_validate_pension_adjustments] @P_Batch_Id              BIGINT,
                                                              @P_Is_Pension_Adjustment BIT = 0
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      IF ISNULL(@P_Is_Pension_Adjustment, 0) = 0
        BEGIN
            IF EXISTS (SELECT DISTINCT
                              1
                       FROM   CapsPay.Tc_Timecard_Header tch
                       JOIN   CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                            AND tcha.is_deleted = 0
                                                                            AND tcha.is_pension_adjustment = 1
                       WHERE  tch.batch_id = @P_Batch_Id
                              AND tch.is_deleted = 0)
              SELECT 'Non Pension Adjustments cannot be processed with Pension adjustments - Please change the adjustment batch and try again.' AS error
        END
      ELSE
        BEGIN
            IF NOT EXISTS (SELECT DISTINCT
                                  1
                           FROM   CapsPay.Tc_Timecard_Header tch
                           JOIN   CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                                AND tcha.is_deleted = 0
                                                                                AND tcha.is_pension_adjustment = 1
                           WHERE  tch.batch_id = @P_Batch_Id
                                  AND tch.is_deleted = 0)
               AND EXISTS (SELECT DISTINCT
                                  1
                           FROM   CapsPay.Tc_Timecard_Header tch
                           JOIN   CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                                AND tcha.is_deleted = 0
                                                                                AND tcha.is_pension_adjustment = 0
                           WHERE  tch.batch_id = @P_Batch_Id
                                  AND tch.is_deleted = 0)
              SELECT 'Pension Adjustments cannot be processed with Non Pension adjustments - Please change the adjustment batch and try again.' AS error
        END
  END 
