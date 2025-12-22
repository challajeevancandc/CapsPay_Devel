-- CPY-2824: Add 401K Catch-up and Highly Compensated flags to Employee Deduction table
-- Date: 2025-12-19
-- Description: Adds two columns to track 401K catch-up eligibility and highly compensated employee status

-- Add Is_Allow_401K_CatchUp column
ALTER TABLE CapsPay.Eo_Eor_Employee_Deduction
ADD Is_Allow_401K_CatchUp BIT NULL DEFAULT 0
GO

-- Add Is_Highly_Compensated column
ALTER TABLE CapsPay.Eo_Eor_Employee_Deduction
ADD Is_Highly_Compensated BIT NULL DEFAULT 0
GO

-- Verify both columns were added
SELECT TOP 1
    Is_Allow_401K_CatchUp,
    Is_Highly_Compensated
FROM CapsPay.Eo_Eor_Employee_Deduction
GO
