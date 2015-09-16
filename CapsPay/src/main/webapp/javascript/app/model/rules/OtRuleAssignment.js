Ext.define('CapsPay.model.rules.OtRuleAssignment', {
	extend : 'Ext.data.Model',
	fields : [
			/* OTRuleAssignment model for grid store */
			{
				name : 'id',
				type : 'int'
			},
			{
				name : 'idcontract',
				type : 'int'
			},
			{
				name : 'idunioncontract',
				type : 'int'
			},
			{
				name : 'idschedule',
				type : 'int'
			},
			{
				name : 'idscheduleoccupation',
				type : 'int'
			},
			{
				name : 'idUnionjurisdiction',
				type : 'int'
			},
			{
				name : 'contractType',
				type : 'string'
			},
			{
				name : 'holidayCode',
				type : 'string'
			},
			{
				name : 'workZone',
				type : 'string'
			},
			{
				name : 'workState',
				type : 'string'
			},
			{
				name : 'prod',
				type : 'string'
			},
			{
				name : 'budget',
				type : 'string'
			},
			{
				name : 'projectCategory',
				type : 'string'
			},
			{
				name : 'projectSpecialRule',
				type : 'string'
			},
			{
				name : 'numberOfDaysWorked',
				type : 'int'
			},
			{
				name : 'dayNumber',
				type : 'string'
			},
			{
				name : 'dayOfWeek',
				type : 'string'
			},
			{
				name : 'dayType',
				type : 'string'
			},
			{
				name : 'workStatusDesc',
				type : 'string'
			},
			{
				name : 'idhgRule',
				type : 'int'
			},
			{
				name : 'deleted',
				type : 'int'
			},
			{
				name : 'updateCount',
				type : 'int'
			},
			{
				name : 'updateUser',
				type : 'int'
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