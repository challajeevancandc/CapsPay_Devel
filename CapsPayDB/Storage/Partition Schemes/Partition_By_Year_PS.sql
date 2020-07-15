-- Partition Scheme
 
 CREATE PARTITION SCHEME [Partition_By_Year_PS]
 AS PARTITION [Partition_By_Year_PF]
 TO ([FG_2011], [FG_2018], [PRIMARY])
 GO