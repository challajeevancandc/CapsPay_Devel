UPDATE im
SET im.Is_Enabled = 1
FROM CapsPay.Schedule_Jobs job
    JOIN CapsPay.Schedule_Interval_Mapping im
        ON im.Schedule_Job_Id = job.Schedule_Job_Id
           AND im.Is_Deleted = 0
    JOIN CapsPay.Schedule_Intervals interv
        ON interv.Schedule_Interval_Id = im.Schedule_Interval_Id
           AND interv.Is_Deleted = 0
WHERE job.Schedule_Job = 'FMS_Invoice_Upload'
      AND im.Is_Enabled = 0
      AND
      (
          RIGHT(interv.Schedule_Interval, 2) = '15'
          OR RIGHT(interv.Schedule_Interval, 2) = '45'
      );