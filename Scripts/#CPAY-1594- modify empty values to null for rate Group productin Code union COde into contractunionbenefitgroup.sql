
update ucbg
set ucbg.Production_Code=null
where isNull(ucbg.Production_Code,'')='';

update ucbg
set ucbg.Union_Code=null
where isNull(ucbg.Union_Code,'')='';

update ucbg
set ucbg.Rate_Group=null
where isNull(ucbg.Rate_Group,'')='';