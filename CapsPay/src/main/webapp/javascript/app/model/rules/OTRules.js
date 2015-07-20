Ext.define('CapsPay.model.rules.OTRules', {
	extend : 'Ext.data.Model',
	fields : [
			/* ot rules model for grid store */
			{
				name : 'id'
			},
			{
				name : 'ruleName'
			},
			{
				name : 'description'
			},
			{
				name : 'isStandardRule'
			},
			{
				name : 'isActive'
			},
			{
				name : 'deleted'
			},
			{
				name : 'updateCount'
			},
			{
				name : 'updateUser'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(
							record.data.updateDatetime), Helper
							.getDefaultDateTimeFormat());
				}
			}
	/* eo ot rules model */

	// /*ot rule assigment model for grid store*/
	// {name:'IdhgRuleAssignment'},
	// {name:'IdContract'},
	// {name:'IdUnionContract'},
	// {name:'IdSchedule'},
	// {name:'IdScheduleOccupation'},
	// {name:'Schedule'},
	// {name:'UnionId'},
	// {name:'OccCode'},
	// {name:'Budget'},
	// {name:'SpecialRule'},
	// {name:'WorkState'},
	// {name:'Category'},
	// {name:'WorkZone'},
	// {name:'Prod'},
	// {name:'HolidayCode'},
	// {name:'NoOfDaysWorked'},
	// {name:'DayNumber'},
	// {name:'DayOfWeek'},
	// {name:'DayType'},
	// {name:'WorkStatus'},
	// {name:'RuleName'}
	/* eo ot rule assignment model */
	]
/*
 * , proxy: { type: 'memory', reader: { type: 'json', rootProperty: 'employees' } }
 */

});