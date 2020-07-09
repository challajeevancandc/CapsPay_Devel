 -- Partition Function
 
 CREATE PARTITION FUNCTION [Partition_By_Year_PF] ([datetime])
 AS RANGE RIGHT
 FOR VALUES (N'2019-01-01 00:00:00.000')
 GO