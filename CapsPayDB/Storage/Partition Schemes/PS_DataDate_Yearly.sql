-- Partition Scheme
 
CREATE PARTITION SCHEME [PS_DataDate_Yearly]
AS PARTITION [PF_DataDate_Yearly]
TO ([Caps_Payroll_2009_fg], [Caps_Payroll_2010_fg], [Caps_Payroll_2011_fg], [Caps_Payroll_2012_fg], [Caps_Payroll_2013_fg], [Caps_Payroll_2014_fg], [Caps_Payroll_2015_fg], [Caps_Payroll_2016_fg], [Caps_Payroll_2017_fg], [Caps_Payroll_2018_fg], [Caps_Payroll_2019_fg], [Caps_Payroll_2020_fg], [Caps_Payroll_2021_fg], [Caps_Payroll_2022_fg], [Caps_Payroll_2023_fg], [Caps_Payroll_2024_fg], [Caps_Payroll_2025_fg], [Caps_Payroll_2026_fg])
GO