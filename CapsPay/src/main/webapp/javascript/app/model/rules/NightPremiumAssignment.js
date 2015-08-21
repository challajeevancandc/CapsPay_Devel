/**
 * NightPremiumAssignment model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.rules.NightPremiumAssignment', {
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
				name : 'effectiveDate',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(
							record.data.effectiveDate), Helper
							.getDefaultDateFormat());
				}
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