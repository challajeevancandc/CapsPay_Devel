/**
 * Rest Violation Rule Assignment model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.rules.RestViolationRuleAssignment', {
	extend : 'Ext.data.Model',
	fields : [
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
				name : 'idhgNightPremium'
			},
			{
				name : 'contractType'
			},
			{
				name : 'workZone'
			},
			{
				name : 'prod'
			},
			{
				name : 'budget'
			},
			{
				name : 'priorDayElapsedHrs'
			},
			{
				name : 'projectCategory'
			},
			{
				name : 'projectSpecialRule'
			},
			{
				name : 'dayNumber'
			},
			{
				name : 'dayOfWeek'
			},
			{
				name : 'idhgRestViolationRule'
			},
			{
				name : 'deleted'
			},
			{
				name : 'updateCount'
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
				name : 'updateUser'
			} ]
});