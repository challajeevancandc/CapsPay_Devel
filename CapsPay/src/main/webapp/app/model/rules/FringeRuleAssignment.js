/**
 * FringeRuleAssignment model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.rules.FringeRuleAssignment', {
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
				name : 'dayType',
				type : 'string'
			},
			{
				name : 'workStatusDesc',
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
				name : 'subcontractType',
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
				name : 'projectCategory',
				type : 'string'
			},
			{
				name : 'projectSpecialRule',
				type : 'string'
			},
			{
				name : 'idfrFringeRule',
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