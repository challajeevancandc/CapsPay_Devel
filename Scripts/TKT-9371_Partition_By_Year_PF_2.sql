-- Partition Function
CREATE PARTITION FUNCTION [Partition_By_Year_PF] ([datetime]) AS RANGE LEFT 
FOR VALUES (N'2013-12-31',N'2018-12-31')
GO
