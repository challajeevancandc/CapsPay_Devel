Ext.define('CapsPay.model.rules.OTRuleAssignment', {
	extend : 'Ext.data.Model',
	fields : [
			/* OTRuleAssignment model for grid store */
			{
				name : 'id'
			},
			{
				name : 'idcontract'
			},
			{
				name : 'idunioncontract'
			},
			{
				name : 'idschedule'
			},
			{
				name : 'idscheduleoccupation'
			},
			{
				name : 'idUnionjurisdiction'
			},
			{
				name : 'contractType'
			},
			{
				name : 'holidayCode'
			},
			{
				name : 'workZone'
			},
			{
				name : 'workState'
			},
			{
				name : 'prod'
			},
			{
				name : 'budget'
			},
			{
				name : 'projectCategory'
			},
			{
				name : 'projectSpecialRule'
			},
			{
				name : 'numberOfDaysWorked'
			},
			{
				name : 'dayNumber'
			},
			{
				name : 'dayOfWeek'
			},
			{
				name : 'dayType'
			},
			{
				name : 'workStatusDesc'
			},
			{
				name : 'idhgRule'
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

	]

});