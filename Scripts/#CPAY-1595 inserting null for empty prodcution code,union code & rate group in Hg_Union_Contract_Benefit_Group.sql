update ucbg
set ucbg.Production_Code=null
from capspay.Hg_Union_Contract_Benefit_Group ucbg
where isNull(ucbg.Production_Code,'')='';
update ucbg
set ucbg.Union_Code=null
from capspay.Hg_Union_Contract_Benefit_Group ucbg
where isNull(ucbg.Union_Code,'')='';
update ucbg
set ucbg.Rate_Group=null
from capspay.Hg_Union_Contract_Benefit_Group ucbg
where isNull(ucbg.Rate_Group,'')='';
