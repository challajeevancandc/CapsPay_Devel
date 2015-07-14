/**
 * ProdFeeAssignment model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.rules.ProdFeeAssignment', {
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
				name : 'workStatus'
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
				name : 'payProdFee'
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