/*test*/

/*
--Report comparison queries
IF OBJECT_ID('tempdb..#tmp') IS NOT NULL
DROP TABLE #tmp;
SELECT ISNULL(empmsp.SSN,empmspd.SSN) AS fullSSN,'xxx-xx-'+RIGHT(ISNULL(empmsp.SSN,empmspd.SSN),4) AS ssn,ISNULL(empmsp.First_Name,empmspd.First_Name) AS First_Name,ISNULL(empmsp.Last_Name,empmspd.Last_Name) AS Last_Name,cl.Client_Id,cl.Am_Customer_Num,cl.Client_Name,ISNULL(empsp.Employee_Type_Id,empspd.Employee_Type_Id) AS Employee_Type_Id,cl.Eor_Id,ISNULL(sp.Eor_Employee_Id,spd.Eor_Employee_Id) AS Eor_Employee_Id,
sp.Total_Worked_Hours AS Current_Total_Worked_Hours,sp.Total_Sick_Time_Availble AS Current_Total_Sick_Time_Availble,sp.Total_Sick_Time_Taken AS Current_Total_Sick_Time_Taken,sp.prev_year_sick_time_available AS Current_prev_year_sick_time_available,sp.Is_Eligible AS Current_Is_Eligible,
spd.Total_Worked_Hours,spd.Total_Sick_Time_Availble,spd.Total_Sick_Time_Taken,spd.prev_year_sick_time_available,spd.Is_Eligible
INTO #tmp
FROM CapsPay.Sick_Time_Accrual_Processed_Data sp
FULL OUTER JOIN CapsPay.Sick_Time_Accrual_Processed_Data_Repair spd ON spd.Eor_Employee_Id = sp.Eor_Employee_Id
LEFT JOIN CapsPay.Eo_Eor_Employee empsp ON empsp.Eor_Employee_Id = sp.Eor_Employee_Id AND empsp.Is_Deleted=0
LEFT JOIN CapsPay.Eo_Eor_Employee_Master empmsp ON empmsp.Eor_Employee_Master_Id = empsp.Eor_Employee_Master_Id
LEFT JOIN CapsPay.Eo_Eor_Employee empspd ON empspd.Eor_Employee_Id = spd.Eor_Employee_Id AND empspd.Is_Deleted=0
LEFT JOIN CapsPay.Eo_Eor_Employee_Master empmspd ON empmspd.Eor_Employee_Master_Id = empspd.Eor_Employee_Master_Id
INNER JOIN CapsPay.Cl_Client cl ON cl.Client_Id = ISNULL(sp.Client_Id,spd.Client_Id)
AND spd.Client_Id = sp.Client_Id AND spd.Rule_Id = sp.rule_id
WHERE spd.rule_id=5
AND (ISNULL(sp.Total_Worked_Hours,0)!=ISNULL(spd.Total_Worked_Hours,0)
OR ISNULL(sp.Total_Sick_Time_Availble,0)!=ISNULL(spd.Total_Sick_Time_Availble,0)
OR ISNULL(sp.Total_Sick_Time_Taken,0)!=ISNULL(spd.Total_Sick_Time_Taken,0)
OR ISNULL(sp.prev_year_sick_time_available,0)!=ISNULL(spd.Prev_Year_Sick_Time_Available,0)
OR ISNULL(sp.Is_Eligible,0)!=ISNULL(spd.Is_Eligible,0))

SELECT * FROM CapsPay.Sick_Time_City_Zip_Code_Mapping WHERE '10004' BETWEEN zip_from AND zip_to
IF OBJECT_ID('tempdb..#tmppaydates') IS NOT NULL
DROP TABLE #tmppaydates;
SELECT cl.Client_Id,ps.Eor_Employee_Id,MAX(ps.Pay_Date) AS Pay_Date
INTO #tmppaydates
FROM #tmp t
JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Eor_Employee_Id = t.Eor_Employee_Id
JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted=0
JOIN CapsPay.Pa_Batch pb ON pb.Batch_Id = tch.Batch_Id AND pb.Is_Deleted=0
JOIN CapsPay.Cl_Project proj ON proj.Project_Id = pb.Project_Id AND proj.Is_Deleted=0
JOIN CapsPay.Cl_Client cl ON cl.Client_Id = proj.Client_Id AND cl.Is_Deleted=0
AND cl.client_id=t.client_id
WHERE ps.Is_Deleted=0
GROUP BY cl.Client_Id,ps.Eor_Employee_Id

SELECT t.*,tmpd.Pay_Date,emptype.Employee_Type,eor.Corp_Code
FROM #tmp t
JOIN #tmppaydates tmpd ON tmpd.Client_Id = t.Client_Id AND tmpd.Eor_Employee_Id = t.Eor_Employee_Id
JOIN CapsPay.Aa_Employee_Type emptype ON emptype.Employee_Type_Id = t.Employee_Type_Id
JOIN CapsPay.Aa_Eor eor ON eor.Eor_Id = t.Eor_Id

--Deleted Records Info
SELECT empm.SSN AS fullSSN,'xxx-xx-'+RIGHT(empm.SSN,4) AS ssn,empm.First_Name,empm.Last_Name,cl.Client_Id,cl.Am_Customer_Num,cl.Client_Name,emptype.Employee_Type,eor.Corp_Code,sp.Eor_Employee_Id,sp.Total_Worked_Hours,
sp.Total_Sick_Time_Availble,sp.Total_Sick_Time_Taken,sp.prev_year_sick_time_available,sp.Is_Eligible
FROM #tmp_impcated_gross_ids tp
LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data_Repair spd ON spd.Eor_Employee_Id = tp.Eor_Employee_Id AND spd.Client_Id = tp.Client_Id
AND spd.Rule_Id = tp.rule_id
JOIN CapsPay.Sick_Time_Accrual_Processed_Data sp ON sp.Client_Id = tp.Client_Id AND sp.Eor_Employee_Id = tp.Eor_Employee_Id AND sp.rule_id = tp.rule_id
JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Id = tp.Eor_Employee_Id
JOIN CapsPay.Eo_Eor_Employee_Master empm ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
JOIN CapsPay.Cl_Client cl ON cl.Client_Id = tp.Client_Id
JOIN CapsPay.Aa_Employee_Type emptype ON emptype.Employee_Type_Id = emp.Employee_Type_Id
JOIN CapsPay.Aa_Eor eor ON eor.Eor_Id = emp.Eor_Id
WHERE tp.rule_id=5 AND spd.Eor_Employee_Id IS NULL
*/
DELETE FROM CapsPay.Sick_Time_Accrual_Caps_Weekly_Data_Repair;
DELETE FROM CapsPay.Sick_Time_Accrual_Processed_Data_Repair;
DELETE FROM CapsPay.Sick_Time_Accrual_Processed_History_Data_Repair;

DELETE FROM CapsPay.Pool_Sick_Time_Accrual_Processed_Data_Repair;
DELETE FROM CapsPay.Pool_Sick_Time_Accrual_Processed_History_Data_Repair;

IF OBJECT_ID('tempdb..#tmp_impcated_gross_ids') IS NOT NULL
DROP TABLE #tmp_impcated_gross_ids;

SELECT *
INTO #tmp_impcated_gross_ids
FROM (
SELECT DISTINCT cl.Client_Sick_Time_Pool_Id AS Client_Sick_Time_Pool_Id, cl.Client_Id,ps.Eor_Employee_Id,5 AS rule_id
FROM CapsPay.Ps_Pay_Sheet ps
JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted=0
JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted=0
JOIN CapsPay.Pa_Batch pb ON pb.Batch_Id = tch.Batch_Id AND pb.Is_Deleted=0
JOIN CapsPay.Cl_Project proj ON proj.Project_Id = pb.Project_Id AND proj.Is_Deleted=0
JOIN CapsPay.Cl_Client cl ON cl.Client_Id = proj.Client_Id AND cl.Is_Deleted=0
JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id AND tcg.Is_Deleted=0
JOIN CapsPay.Cl_Project_Location projloc ON projloc.Project_Location_Id = tcg.Project_Location_Id
WHERE ps.Is_Deleted=0 AND ig.Is_Sent_To_Accounting=1
AND ISNULL(cl.Client_Sick_Time_Pool_Id,0)!=7
AND ISNULL(cl.Client_Parent_Id,0)!=8447
AND tcg.Work_State='NY'
AND projloc.Zip IN (
'10008','10042','10043','10046','10047','10049','10050','10051','10052','10053','10054','10056','10057','10058','10059','10061','10062','10063','10064',
'10065','10066','10067','10068','10070','10071','10072','10073','10074','10075','10076','10077','10078','10079','10080','10081','10082','10083','10084',
'10085','10086','10087','10088','10089','10091','10092','10093','10094','10096','10097','10100','10101','10102','10108','10109','10113','10114','10116',
'10117','10124','10125','10126','10127','10129','10130','10131','10132','10133','10134','10135','10136','10137','10138','10139','10140','10141','10142',
'10143','10144','10145','10146','10147','10148','10149','10150','10156','10157','10159','10160','10163','10164','10179','10180','10181','10182','10183',
'10184','10185','10186','10187','10188','10189','10190','10191','10192','10193','10194','10195','10196','10197','10198','10200','10201','10202','10203',
'10204','10205','10206','10207','10208','10209','10210','10211','10212','10213','10214','10215','10216','10217','10218','10219','10220','10221','10222',
'10223','10224','10225','10226','10227','10228','10229','10230','10231','10232','10233','10234','10235','10236','10237','10238','10239','10240','10241',
'10242','10243','10244','10245','10246','10247','10248','10249','10250','10251','10252','10253','10254','10255','10256','10257','10258','10259','10260',
'10261','10262','10263','10264','10265','10266','10267','10268','10269','10272','10273','10274','10275','10276','10277','10283','10284','10285','10286',
'10287','10288','10289','10290','10291','10292','10293','10294','10295','10296','10297','10298','10299','10300','10313','10315','10316','10317','10318',
'10319','10320','10321','10322','10323','10324','10325','10326','10327','10328','10329','10330','10331','10332','10333','10334','10335','10336','10337',
'10338','10339','10340','10341','10342','10343','10344','10345','10346','10347','10348','10349','10350','10351','10352','10353','10354','10355','10356',
'10357','10358','10359','10360','10361','10362','10363','10364','10365','10366','10367','10368','10369','10370','10371','10372','10373','10374','10375',
'10376','10377','10378','10379','10380','10381','10382','10383','10384','10385','10386','10387','10388','10389','10390','10391','10392','10393','10394',
'10395','10396','10397','10398','10399','10400','10401','10402','10403','10404','10405','10406','10407','10408','10409','10410','10411','10412','10413',
'10414','10415','10416','10417','10418','10419','10420','10421','10422','10423','10424','10425','10426','10427','10428','10429','10430','10431','10432',
'10433','10434','10435','10436','10437','10438','10439','10440','10441','10442','10443','10444','10445','10446','10447','10448','10449','10450','10476',
'10477','10478','10479','10480','10481','10482','10483','10484','10485','10486','10487','10488','10489','10490','10491','10492','10493','10494','10495',
'10496','10497','10498','10499','10500','10501','10502','10503','10504','10505','10506','10507','10508','10509','10510','10511','10512','10513','10514',
'10515','10516','10517','10518','10519','10520','10521','10522','10523','10524','10525','10526','10527','10528','10529','10530','10531','10532','10533',
'10534','10535','10536','10537','10538','10539','10540','10541','10542','10543','10544','10545','10546','10547','10548','10549','10550','10551','10552',
'10553','10554','10555','10556','10557','10558','10559','10560','10561','10562','10563','10564','10565','10566','10567','10568','10569','10570','10571',
'10572','10573','10574','10575','10576','10577','10578','10579','10580','10581','10582','10583','10584','10585','10586','10587','10588','10589','10590',
'10591','10592','10593','10594','10595','10596','10597','10598','10599','10600','10601','10602','10603','10604','10605','10606','10607','10608','10609',
'10610','10611','10612','10613','10614','10615','10616','10617','10618','10619','10620','10621','10622','10623','10624','10625','10626','10627','10628',
'10629','10630','10631','10632','10633','10634','10635','10636','10637','10638','10639','10640','10641','10642','10643','10644','10645','10646','10647',
'10648','10649','10650','10651','10652','10653','10654','10655','10656','10657','10658','10659','10660','10661','10662','10663','10664','10665','10666',
'10667','10668','10669','10670','10671','10672','10673','10674','10675','10676','10677','10678','10679','10680','10681','10682','10683','10684','10685',
'10686','10687','10688','10689','10690','10691','10692','10693','10694','10695','10696','10697','10698','10699','10700','10701','10702','10703','10704',
'10705','10706','10707','10708','10709','10710','10711','10712','10713','10714','10715','10716','10717','10718','10719','10720','10721','10722','10723',
'10724','10725','10726','10727','10728','10729','10730','10731','10732','10733','10734','10735','10736','10737','10738','10739','10740','10741','10742',
'10743','10744','10745','10746','10747','10748','10749','10750','10751','10752','10753','10754','10755','10756','10757','10758','10759','10760','10761',
'10762','10763','10764','10765','10766','10767','10768','10769','10770','10771','10772','10773','10774','10775','10776','10777','10778','10779','10780',
'10781','10782','10783','10784','10785','10786','10787','10788','10789','10790','10791','10792','10793','10794','10795','10796','10797','10798','10799',
'10800','10801','10802','10803','10804','10805','10806','10807','10808','10809','10810','10811','10812','10813','10814','10815','10816','10817','10818',
'10819','10820','10821','10822','10823','10824','10825','10826','10827','10828','10829','10830','10831','10832','10833','10834','10835','10836','10837',
'10838','10839','10840','10841','10842','10843','10844','10845','10846','10847','10848','10849','10850','10851','10852','10853','10854','10855','10856',
'10857','10858','10859','10860','10861','10862','10863','10864','10865','10866','10867','10868','10869','10870','10871','10872','10873','10874','10875',
'10876','10877','10878','10879','10880','10881','10882','10883','10884','10885','10886','10887','10888','10889','10890','10891','10892','10893','10894',
'10895','10896','10897','10898','10899','10900','10901','10902','10903','10904','10905','10906','10907','10908','10909','10910','10911','10912','10913',
'10914','10915','10916','10917','10918','10919','10920','10921','10922','10923','10924','10925','10926','10927','10928','10929','10930','10931','10932',
'10933','10934','10935','10936','10937','10938','10939','10940','10941','10942','10943','10944','10945','10946','10947','10948','10949','10950','10951',
'10952','10953','10954','10955','10956','10957','10958','10959','10960','10961','10962','10963','10964','10965','10966','10967','10968','10969','10970',
'10971','10972','10973','10974','10975','10976','10977','10978','10979','10980','10981','10982','10983','10984','10985','10986','10987','10988','10989',
'10990','10991','10992','10993','10994','10995','10996','10997','10998','10999','11000','11001','11002','11003','11005','11006','11007','11008','11009',
'11010','11011','11012','11013','11014','11015','11016','11017','11018','11019','11020','11021','11022','11023','11024','11025','11026','11027','11028',
'11029','11030','11031','11032','11033','11034','11035','11036','11037','11038','11039','11040','11041','11042','11043','11044','11045','11046','11047',
'11048','11049','11050','11051','11052','11053','11054','11055','11056','11057','11058','11059','11060','11061','11062','11063','11064','11065','11066',
'11067','11068','11069','11070','11071','11072','11073','11074','11075','11076','11077','11078','11079','11080','11081','11082','11083','11084','11085',
'11086','11087','11088','11089','11090','11091','11092','11093','11094','11095','11096','11097','11098','11099','11100','11695','11696','11109','11202',
'11241','11242','11243','11249','11252','11256','11351','11371','11430')
) AS a

IF OBJECT_ID('tempdb..#tmp_impacted_employee_list') IS NOT NULL
DROP TABLE #tmp_impacted_employee_list;

CREATE TABLE #tmp_impacted_employee_list(eor_employee_id BIGINT,client_id INT,rule_id INT, Client_Sick_Time_Pool_Id INT);

INSERT INTO #tmp_impacted_employee_list
SELECT Eor_Employee_Id,Client_Id,rule_id,Client_Sick_Time_Pool_Id FROM #tmp_impcated_gross_ids;

If OBJECT_ID('tempdb..#yeprocess') is not null
drop table #yeprocess;

SELECT 1 AS yeprocess
INTO #yeprocess

EXEC CapsPay.usp_sick_time_process_data_repair @P_Invoice_Group_Ids = NULL , 
                                               @P_Rerun_Start_Date = '01/01/2014' ,  
                                               @P_Rerun_End_Date = '12/31/2014' ,          
                                               @P_Is_Delete_Data = 1
GO
EXEC CapsPay.usp_sick_time_process_data_repair @P_Invoice_Group_Ids = NULL , 
                                               @P_Rerun_Start_Date = '01/01/2015' ,  
                                               @P_Rerun_End_Date = '12/31/2015' ,             
                                               @P_Is_Delete_Data = 0
GO
EXEC CapsPay.usp_sick_time_process_data_repair @P_Invoice_Group_Ids = NULL , 
                                               @P_Rerun_Start_Date = '01/01/2016' ,  
                                               @P_Rerun_End_Date = '12/31/2016' ,             
                                               @P_Is_Delete_Data = 0
GO
EXEC CapsPay.usp_sick_time_process_data_repair @P_Invoice_Group_Ids = NULL , 
                                               @P_Rerun_Start_Date = '01/01/2017' ,  
                                               @P_Rerun_End_Date = '12/31/2017' ,             
                                               @P_Is_Delete_Data = 0
GO
EXEC CapsPay.usp_sick_time_process_data_repair @P_Invoice_Group_Ids = NULL , 
                                               @P_Rerun_Start_Date = '01/01/2018' ,  
                                               @P_Rerun_End_Date = '12/31/2018' ,         
                                               @P_Is_Delete_Data = 0
GO
EXEC CapsPay.usp_sick_time_process_data_repair @P_Invoice_Group_Ids = NULL , 
                                               @P_Rerun_Start_Date = '01/01/2019' ,  
                                               @P_Rerun_End_Date = '12/31/2019' ,
                                               @P_Is_Delete_Data = 0
GO
EXEC CapsPay.usp_sick_time_process_data_repair @P_Invoice_Group_Ids = NULL , 
                                               @P_Rerun_Start_Date = '01/01/2020' ,  
                                               @P_Rerun_End_Date = '05/16/2020' ,
                                               @P_Is_Delete_Data = 0
GO

DELETE FROM CapsPay.Sick_Time_Accrual_Processed_Data
WHERE Employee_Accrual_Id IN (SELECT DISTINCT sp.Employee_Accrual_Id
FROM #tmp_impcated_gross_ids t
LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data_Repair spd ON t.client_id=spd.Client_Id
AND t.eor_employee_id=spd.Eor_Employee_Id AND t.rule_id=spd.Rule_Id
JOIN CapsPay.Sick_Time_Accrual_Processed_Data sp ON t.client_id=sp.Client_Id AND t.eor_employee_id=sp.Eor_Employee_Id
AND t.rule_id=sp.rule_id
WHERE spd.client_id IS NULL)

DELETE FROM CapsPay.Pool_Sick_Time_Accrual_Processed_Data
WHERE Pool_Accrual_Id IN (
SELECT DISTINCT sp.Pool_Accrual_Id
FROM #tmp_impcated_gross_ids t
LEFT JOIN CapsPay.Pool_Sick_Time_Accrual_Processed_Data_Repair spd ON t.Client_Sick_Time_Pool_Id=spd.Client_Sick_Time_Pool_Id
AND t.eor_employee_id=spd.Eor_Employee_Id AND t.rule_id=spd.Rule_Id
JOIN CapsPay.Pool_Sick_Time_Accrual_Processed_Data sp ON t.Client_Sick_Time_Pool_Id=sp.Client_Sick_Time_Pool_Id AND t.eor_employee_id=sp.Eor_Employee_Id
AND t.rule_id=sp.rule_id
WHERE spd.Client_Sick_Time_Pool_Id IS NULL)

DELETE FROM CapsPay.Sick_Time_Accrual_Processed_Data
WHERE Employee_Accrual_Id IN (SELECT DISTINCT sp.Employee_Accrual_Id
FROM #tmp_impcated_gross_ids t
JOIN CapsPay.Sick_Time_Accrual_Processed_Data_Repair spd ON t.client_id=spd.Client_Id
AND t.eor_employee_id=spd.Eor_Employee_Id AND t.rule_id=spd.Rule_Id
JOIN CapsPay.Sick_Time_Accrual_Processed_Data sp ON t.client_id=sp.Client_Id AND t.eor_employee_id=sp.Eor_Employee_Id
AND t.rule_id=sp.rule_id)

DELETE FROM CapsPay.Pool_Sick_Time_Accrual_Processed_Data
WHERE Pool_Accrual_Id IN (
SELECT DISTINCT sp.Pool_Accrual_Id
FROM #tmp_impcated_gross_ids t
JOIN CapsPay.Pool_Sick_Time_Accrual_Processed_Data_Repair spd ON t.Client_Sick_Time_Pool_Id=spd.Client_Sick_Time_Pool_Id
AND t.eor_employee_id=spd.Eor_Employee_Id AND t.rule_id=spd.Rule_Id
JOIN CapsPay.Pool_Sick_Time_Accrual_Processed_Data sp ON t.Client_Sick_Time_Pool_Id=sp.Client_Sick_Time_Pool_Id AND t.eor_employee_id=sp.Eor_Employee_Id
AND t.rule_id=sp.rule_id)

INSERT INTO CapsPay.Sick_Time_Accrual_Processed_History_Data
(
    Client_Id,
    Eor_Employee_Id,
    Work_State,
    City,
    Total_Worked_Hours,
    Total_Sick_Time_Availble,
    Total_Sick_Time_Taken,
    Last_Worked_Date,
    Last_Paid_Date,
    Rehire_Date,
    Last_Run_Date,
    Num_Worked_Days,
    Is_Eligible,
    prev_year_sick_time_available,
    partial_hours,
    rule_id,
    is_deleted,
    processed_week_number,
    All_Years_Worked_Hours,
    First_Worked_Date
)
SELECT     spd.Client_Id,
    spd.Eor_Employee_Id,
    spd.Work_State,
    spd.City,
    spd.Total_Worked_Hours,
    spd.Total_Sick_Time_Availble,
    spd.Total_Sick_Time_Taken,
    spd.Last_Worked_Date,
    spd.Last_Paid_Date,
    spd.Rehire_Date,
    spd.Last_Run_Date,
    spd.Num_Worked_Days,
    spd.Is_Eligible,
    spd.prev_year_sick_time_available,
    spd.partial_hours,
    spd.rule_id,
    spd.is_deleted,
    spd.processed_week_number,
    spd.All_Years_Worked_Hours,
    spd.First_Worked_Date
FROM CapsPay.Sick_Time_Accrual_Processed_Data_Repair spd
WHERE spd.rule_id=5

INSERT INTO CapsPay.Sick_Time_Accrual_Processed_Data
(
    Client_Id,
    Eor_Employee_Id,
    Work_State,
    City,
    Total_Worked_Hours,
    Total_Sick_Time_Availble,
    Total_Sick_Time_Taken,
    Last_Worked_Date,
    Last_Paid_Date,
    Rehire_Date,
    Last_Run_Date,
    Num_Worked_Days,
    Is_Eligible,
    prev_year_sick_time_available,
    partial_hours,
    rule_id,
    is_deleted,
    processed_week_number,
    tmp_id,
    All_Years_Worked_Hours,
    First_Worked_Date
)
SELECT     spd.Client_Id,
    spd.Eor_Employee_Id,
    spd.Work_State,
    spd.City,
    spd.Total_Worked_Hours,
    spd.Total_Sick_Time_Availble,
    spd.Total_Sick_Time_Taken,
    spd.Last_Worked_Date,
    spd.Last_Paid_Date,
    spd.Rehire_Date,
    spd.Last_Run_Date,
    spd.Num_Worked_Days,
    spd.Is_Eligible,
    spd.prev_year_sick_time_available,
    spd.partial_hours,
    spd.rule_id,
    spd.is_deleted,
    spd.processed_week_number,
    spd.tmp_id,
    spd.All_Years_Worked_Hours,
    spd.First_Worked_Date
FROM CapsPay.Sick_Time_Accrual_Processed_Data_Repair spd
WHERE spd.rule_id=5


INSERT INTO CapsPay.Pool_Sick_Time_Accrual_Processed_History_Data
(
    Client_Sick_Time_Pool_Id,
    Eor_Employee_Id,
    Work_State,
    City,
    Total_Worked_Hours,
    Total_Sick_Time_Availble,
    Total_Sick_Time_Taken,
    Last_Worked_Date,
    Last_Paid_Date,
    Rehire_Date,
    Last_Run_Date,
    Num_Worked_Days,
    Is_Eligible,
    prev_year_sick_time_available,
    partial_hours,
    rule_id,
    is_deleted,
    processed_week_number,
    All_Years_Worked_Hours,
    First_Worked_Date
)
SELECT Client_Sick_Time_Pool_Id,
    Eor_Employee_Id,
    Work_State,
    City,
    Total_Worked_Hours,
    Total_Sick_Time_Availble,
    Total_Sick_Time_Taken,
    Last_Worked_Date,
    Last_Paid_Date,
    Rehire_Date,
    Last_Run_Date,
    Num_Worked_Days,
    Is_Eligible,
    prev_year_sick_time_available,
    partial_hours,
    rule_id,
    is_deleted,
    processed_week_number,
    All_Years_Worked_Hours,
    First_Worked_Date
FROM CapsPay.Pool_Sick_Time_Accrual_Processed_Data_Repair
WHERE rule_id=5

INSERT INTO CapsPay.Pool_Sick_Time_Accrual_Processed_Data
(
    Client_Sick_Time_Pool_Id,
    Eor_Employee_Id,
    Work_State,
    City,
    Total_Worked_Hours,
    Total_Sick_Time_Availble,
    Total_Sick_Time_Taken,
    Last_Worked_Date,
    Last_Paid_Date,
    Rehire_Date,
    Last_Run_Date,
    Num_Worked_Days,
    Is_Eligible,
    prev_year_sick_time_available,
    partial_hours,
    rule_id,
    is_deleted,
    processed_week_number,
    tmp_id,
    All_Years_Worked_Hours,
    First_Worked_Date
)
SELECT Client_Sick_Time_Pool_Id,
    Eor_Employee_Id,
    Work_State,
    City,
    Total_Worked_Hours,
    Total_Sick_Time_Availble,
    Total_Sick_Time_Taken,
    Last_Worked_Date,
    Last_Paid_Date,
    Rehire_Date,
    Last_Run_Date,
    Num_Worked_Days,
    Is_Eligible,
    prev_year_sick_time_available,
    partial_hours,
    rule_id,
    is_deleted,
    processed_week_number,
    tmp_id,
    All_Years_Worked_Hours,
    First_Worked_Date
FROM CapsPay.Pool_Sick_Time_Accrual_Processed_Data_Repair
WHERE rule_id=5