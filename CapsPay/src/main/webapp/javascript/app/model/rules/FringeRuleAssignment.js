/**
 * FringeRuleAssignment model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.rules.FringeRuleAssignment', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id'
			},
			{
				name : 'idcontract'
			},
			{
				name : 'dayType'
			},
			{
				name : 'workStatusDesc'
			},
			{
				name : 'dayNumber'
			},
			{
				name : 'dayOfWeek'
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
				name : 'subcontractType'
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
				name : 'projectCategory'
			},
			{
				name : 'projectSpecialRule'
			},
			{
				name : 'idfrFringeRule'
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