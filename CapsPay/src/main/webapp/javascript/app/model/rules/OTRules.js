Ext.define('CapsPay.model.rules.OTRules',{
	extend:'Ext.data.Model',
	fields:[
	        /*ot rules model  for grid store*/
	        {name:'IdhgRule'},
	        {name:'UpdateCount'},
	        {name:'RuleName'},
	        {name:'Description'},
	        {name:'Active'},
	        {name:'Standard'},
	        /*eo ot rules model*/
	        
	        /*ot long day rules model for grid store*/
	        {name:'IdRuleLongDay'},
	        {name:'LongDayName'},
	        {name:'IsActive'},
	        {name:'NoOfHours'},
	        {name:'PenaltyStartHrs'},
	        {name:'ElapsedHrs'},
	        {name:'IncludeTravel'},
	        {name:'ReplaceHoursAfterPenalty'},
	        {name:'DetailIndex'},
	        /*eo ot long day rules model*/
	        
	        /*ot rule assigment model for grid store*/
	        {name:'IdhgRuleAssignment'},
	        {name:'IdContract'},
	        {name:'IdUnionContract'},
	        {name:'IdSchedule'},
	        {name:'IdScheduleOccupation'},
	        {name:'Schedule'},
	        {name:'UnionId'},
	        {name:'OccCode'},
	        {name:'Budget'},
	        {name:'SpecialRule'},
	        {name:'WorkState'},
	        {name:'Category'},
	        {name:'WorkZone'},
	        {name:'Prod'},
	        {name:'HolidayCode'},
	        {name:'NoOfDaysWorked'},
	        {name:'DayNumber'},
	        {name:'DayOfWeek'},
	        {name:'DayType'},
	        {name:'WorkStatus'},
	        {name:'RuleName'}
	        /*eo ot rule assignment model*/
	        ]
/*,
	        proxy: {
	            type: 'memory',
	            reader: {
	                type: 'json',
	                rootProperty: 'employees'
	            }
	        }*/
	
});