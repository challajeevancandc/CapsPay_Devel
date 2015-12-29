/**
 * Rest Violation Rule Assignment model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.rules.RestViolationRuleAssignment', {
	extend : 'Ext.data.Model',
	idProperty : 'restViolationRuleAssignmentId',
	fields : [
			{
				name : 'restViolationRuleAssignmentId',
				type : 'int'
			},
			{
				name : 'contractId',
				type : 'int'
			},
			{
				name : 'ruleName',
				type : 'string'
			},
			{
				name : 'restViolationRuleDescription',
				type : 'string'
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
				name : 'scheduleName',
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
				name : 'priorDayElapsedHours',
				type : 'float'
			},
			{
				name : 'projectCategory',
				type : 'string'
			},
			{
				name : 'projectCategoryId',
				type : 'int'
			},
			{
				name : 'projectSpecialRule',
				type : 'string'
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
				name : 'restViolationRuleId',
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
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			}, {
				name : 'updateUser',
				type : 'int'
			}, {
				name : 'userId',
				type : 'string'
			} ]
});