Ext.define('CapsPay.model.rules.MPRules', {
	extend : 'Ext.data.Model',
	fields : [
			/* ot rules model for grid store */
			{
				name : 'id'
			},
			{
				name : 'mpRuleNum'
			},
			{
				name : 'mpName'
			},
			{
				name : 'description'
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

	/* ot long day rules model for grid store */
	// {name:'IdRuleLongDay'},
	// {name:'LongDayName'},
	// {name:'IsActive'},
	// {name:'NoOfHours'},
	// {name:'PenaltyStartHrs'},
	// {name:'ElapsedHrs'},
	// {name:'IncludeTravel'},
	// {name:'ReplaceHoursAfterPenalty'},
	// {name:'DetailIndex'},
	/* eo ot long day rules model */

	// /*ot rule assigment model for grid store*/
	// {name:'IdMealPenaltyAssignment'},
	// {name:'IdMealPenalty'},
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
	// {name:'MpName'}
	/* eo ot rule assignment model */
	]
/*
 * , proxy: { type: 'memory', reader: { type: 'json', rootProperty: 'employees' } }
 */

});