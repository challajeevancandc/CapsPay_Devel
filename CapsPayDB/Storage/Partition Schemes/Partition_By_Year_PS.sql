
-- Partition Schema

CREATE PARTITION SCHEME [Partition_By_Year_PS] AS PARTITION [Partition_By_Year_PF] TO ([FG_2013], [FG_2018], [PRIMARY])
GO