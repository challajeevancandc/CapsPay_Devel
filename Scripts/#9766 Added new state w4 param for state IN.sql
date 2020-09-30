IF NOT EXISTS ( SELECT  1
                FROM    CapsPay.Symmetry_Taxes_State_Parms
                WHERE   stateabbrev = 'IN'
                        AND internalparmname = 'PRINCIPALEMPLOYMENT' )
    BEGIN
INSERT [CapsPay].[Symmetry_Taxes_State_Parms]
(
  [stateAbbrev],
  [stateNo],
  [description],
  [internalParmName],
  [regex],
  [regexType],
  [internalUseOnly],
  [regexDescription],
  [certificateLineNo],
  [taxactivationdate],
  [taxTerminationDate],
  [listValues],
  [defaultValue],
  [sortOrder],
  [helpText],
  [Is_Current_State_W4]
)
VALUES
(N'IN',
 N'18',
 N'Principal Employment',
 N'PRINCIPALEMPLOYMENT',
 N'^(0|001|003|005|007|009|011|013|015|017|019|021|023|025|027|029|031|033|035|037|039|041|043|045|047|049|051|053|055|057|059|061|063|065|067|069|071|073|075|077|079|081|083|085|087|091|093|095|097|099|101|103|105|107|109|111|113|115|117|119|121|123|125|127|131|133|135|137|139|141|143|145|147|149|151|155|157|159|161|163|165|167|169|171|173|175|177|179|181|183|129|153|089)$',
 2,
 0,
 N'The principal place of employment on form WH-4',
 N'Form WH-4, Principal Employment',
 '1900-01-01',
 '9999-12-31',
 N'0=None,001=Adams County,003=Allen County,005=Bartholomew County,007=Benton County,009=Blackford County,011=Boone County,013=Brown County,015=Carroll County,017=Cass County,019=Clark County,021=Clay County,023=Clinton County,025=Crawford County,027=Daviess County,029=Dearborn County,031=Decatur County,033=DeKalb County,035=Delaware County,037=Dubois County,039=Elkhart County,041=Fayette County,043=Floyd County,045=Fountain County,047=Franklin County,049=Fulton County,051=Gibson County,053=Grant County,055=Greene County,057=Hamilton County,059=Hancock County,061=Harrison County,063=Hendricks County,065=Henry County,067=Howard County,069=Huntington County,071=Jackson County,073=Jasper County,075=Jay County,077=Jefferson County,079=Jennings County,081=Johnson County,083=Knox County,085=Kosciusko County,087=LaGrange County,089=Lake County,091=LaPorte County,093=Lawrence County,095=Madison County,097=Marion County,099=Marshall County,101=Martin County,103=Miami County,105=Monroe County,107=Montgomery County,109=Morgan County,111=Newton County,113=Noble County,115=Ohio County,117=Orange County,119=Owen County,121=Parke County,123=Perry County,125=Pike County,127=Porter County,129=Posey County,131=Pulaski County,133=Putnam County,135=Randolph County,137=Ripley County,139=Rush County,141=Saint Joseph County,143=Scott County,145=Shelby County,147=Spencer County,149=Starke County,151=Steuben County,153=Sullivan County,155=Switzerland County,157=Tippecanoe County,159=Tipton County,161=Union County,163=Vanderburgh County,165=Vermillion County,167=Vigo County,169=Wabash County,171=Warren County,173=Warrick County,175=Washington County,177=Wayne County,179=Wells County,181=White County,183=Whitley County',
 N'001',
 3,
 N'The principal place of employment on form WH-4',
 0)
END;