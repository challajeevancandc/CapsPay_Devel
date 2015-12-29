Ext.define('CapsPay.model.rules.MPRuleAssignment', {
	extend : 'Ext.data.Model',
	idProperty : 'mealPenaltyAssignmentId',
	fields : [
			/* MPRuleAssignment model for grid store */
			{
				name : 'mealPenaltyAssignmentId',
				type : 'int'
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
				name : 'contractUnionScheduleOccupationId',
				type : 'int'
			},
			{
				name : 'mpRuleDescription',
				type : 'string'
			},
			{
				name : 'contractType',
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
				name : 'budgetTypeId',
				type : 'int'
			},
			{
				name : 'budget',
				type : 'string'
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
				name : 'mpRuleId',
				type : 'int'
			},
			{
				name : 'mpName',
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
				name : 'effectiveDate',
				type : 'date'
				/*convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.effectiveDate), Helper.getDefaultDateFormat());
				}*/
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