/**
 * Rest Violation Rule Assignment model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.rules.RestViolationRuleAssignment', {
	extend : 'Ext.data.Model',
	fields : [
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
				name : 'idhgNightPremium',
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
				name : 'priorDayElapsedHrs',
				type : 'float'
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
				name : 'dayNumber',
				type : 'string'
			},
			{
				name : 'dayOfWeek',
				type : 'string'
			},
			{
				name : 'idhgRestViolationRule',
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
					return Ext.util.Format.date(new Date(
							record.data.updateDatetime), Helper
							.getDefaultDateTimeFormat());
				}
			}, {
				name : 'updateUser',
				type : 'int'
			} ]
});