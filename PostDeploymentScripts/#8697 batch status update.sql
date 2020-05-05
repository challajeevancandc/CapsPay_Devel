UPDATE pb SET pb.Updated_By=10347
FROM CapsPay.Pa_Batch pb
WHERE Is_Deleted =1
AND Batch_Id IN (5,12,14)