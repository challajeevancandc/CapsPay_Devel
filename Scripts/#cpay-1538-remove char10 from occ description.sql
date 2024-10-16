
UPDATE occ
 SET occ.Description= REPLACE(occ.Description,char(10),'')
 FROM CapsPay.Hg_Schedule_Occupation occ
 WHERE CHARINDEX(CHAR(10),occ.Description,1)>0;