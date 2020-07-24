
                   SELECT tch.timecard_header_id,tcd.g_date,SUM(tcg.G_Hours) AS totalHours ,
                          SUM(   CASE WHEN tcg.G_Mult = 100 THEN tcg.G_Hours
                                      ELSE 0
                                 END
                             ) AS total1xHours ,
                          SUM(   CASE WHEN tcg.G_Mult = 100
                                           AND tcd.Work_Status IN ( 'WORK' ,
                                                                    'HOA' ,
                                                                    'PREP' ,
                                                                    'SHOOT'
                                                                  ) THEN
                                          tcg.G_Hours
                                      ELSE 0
                                 END
                             ) AS totalWorked1xHours ,
                          SUM(   CASE WHEN tcd.Work_Status IN ( 'WORK', 'HOA' ,
                                                                'PREP' ,'SHOOT'
                                                              ) THEN
                                          tcg.G_Hours
                                      ELSE 0
                                 END
                             ) AS totalWorkedHours
                   FROM   CapsPay.Tc_Timecard_Gross tcg WITH ( NOLOCK )
                          INNER JOIN CapsPay.Tc_Timecard_Day tcd WITH ( NOLOCK ) ON tcd.Timecard_Header_Id = tcg.Timecard_Header_Id
                                                                                    AND tcd.Timecard_Day_Id = tcg.Timecard_Day_Id
                          INNER JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON tch.Timecard_Header_Id = tcd.Timecard_Header_Id
                   WHERE  tcg.Is_Deleted = 0
                          AND tcd.Is_Deleted = 0
                          AND tch.Is_Deleted = 0
                          AND tch.Project_Employee_Id = 3106300
                          AND tch.Timecard_Header_Id != COALESCE(7377451, 0)
                          AND NOT EXISTS (   SELECT 1
                                             FROM   CapsPay.Tc_Timecard_Header itch
                                             WHERE  itch.Start_Of_Week = '06/28/2020'
                                                    AND itch.Timecard_Header_Id != COALESCE(7377451, 0)
                                                    AND itch.Is_Deleted = 0
                                                    AND itch.Project_Employee_Id = 3106300
                                         )
                          AND DATEDIFF(DAY, G_Date, '06/28/2020')
                          BETWEEN 0 AND 7
                          AND tch.Timecard_Type_Id != 5
                          AND (   tcg.Pay_Type_Code IN ( 'REG', 'OREG', 'DAY' ,
                                                         'PWEEK'
                                                       )
                                  OR (   tcd.Is_Wk_Tot_Include_Travel = 1
                                         OR tcg.Pay_Type_Code IN ( 'TRVD' ,
                                                                   'TRVT'
                                                                 )
                                     )
                              )
							  group by tch.Timecard_Header_Id,tcd.g_date