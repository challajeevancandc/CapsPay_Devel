Ext.define('CapsPay.model.rules.OtRuleAssignment', {
	extend : 'Ext.data.Model',
	idProperty : 'otRuleAssignmentId',
	fields : [
			/* OTRuleAssignment model for grid store */
			{
				name : 'otRuleAssignmentId',
				type : 'int'
			},
			{
				name : 'otRuleId',
				type : 'int'
			},
			{
				name : 'otRuleName',
				type : 'string'
			},
			{
				name : 'contractId',
				type : 'int'
			},
			{
				name : 'contractUnionId',
				type : 'int'
			},
			{
				name : 'contractUnionScheduleId',
				type : 'int'
			},
			{
				name : 'scheduleName',
				type : 'string'
			},
			{
				name : 'contractUnionScheduleOccupationId',
				type : 'int'
			},
			{
				name : 'occupationCode',
				type : 'string'
			},
			{
				name : 'unionId',
				type : 'string'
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
				name : 'budgetTypeId',
				type : 'int'
			},
			{
				name : 'projectCategoryId',
				type : 'int'
			},
			{
				name : 'projectCategory',
				type : 'string'
			},
			{
				name : 'projectSpecialRuleId',
				type : 'int'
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
				name : 'workStatusDescription',
				type : 'string'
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
				name : 'userId',
				type : 'string'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			}

	]

});