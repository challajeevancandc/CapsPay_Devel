/**
 * NightPremiumAssignment model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.rules.NightPremiumAssignment', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id'
			},
			{
				name : 'idcontract'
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