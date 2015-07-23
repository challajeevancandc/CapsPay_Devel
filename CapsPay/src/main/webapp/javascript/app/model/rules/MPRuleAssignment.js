Ext.define('CapsPay.model.rules.MPRuleAssignment', {
	extend : 'Ext.data.Model',
	fields : [
			/* MPRuleAssignment model for grid store */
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
				name : 'idmealPenalty'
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