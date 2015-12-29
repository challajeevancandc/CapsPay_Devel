/**
 * ConsecDayRuleAssignment model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.rules.ConsecDayRuleAssignment', {
	extend : 'Ext.data.Model',
	idProperty : 'consecutiveDayRuleAssignmentId',
	fields : [
			{
				name : 'consecutiveDayRuleAssignmentId',
				type : 'int'
			},
			{
				name : 'contractId',
				type : 'int'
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
				name : 'dayNumber',
				type : 'string'
			},
			{
				name : 'dayOfWeek',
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
				name : 'projectSpecialRuleId',
				type : 'int'
			},
			{
				name : 'consecutiveDayRuleId',
				type : 'int'
			},
			{
				name : 'consecutiveDayRuleName',
				type : 'string'
			},
			{
				name : 'consecutiveDayRuleDescription',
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
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			},
			{
				name : 'updateUser',
				type : 'int'
			},
			{
				name : 'userId',
				type : 'string'
			} ]
});