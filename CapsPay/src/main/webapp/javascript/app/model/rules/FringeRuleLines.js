/**
 * Fringe Rule Lines model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.rules.FringeRuleLines', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id'
			},
			{
				name : 'idfrFringeLine'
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
				name : 'expiryDate',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(
							record.data.expiryDate), Helper
							.getDefaultDateFormat());
				}
			},
			{
				name : 'idPrVendor'
			},
			{
				name : 'amount'
			},
			{
				name : 'multiplierCode'
			},
			{
				name : 'roundingCode'
			},
			{
				name : 'minUnits'
			},
			{
				name : 'maxUnits'
			},
			{
				name : 'maxUnitsDaily'
			},
			{
				name : 'capDaily'
			},
			{
				name : 'capEpisode'
			},
			{
				name : 'capProject'
			},
			{
				name : 'capAnnual'
			},
			{
				name : 'capAnnualPerClient'
			},
			{
				name : 'tk1Val'
			},
			{
				name : 'tk2Val'
			},
			{
				name : 'tk3Val'
			},
			{
				name : 'tk4Val'
			},
			{
				name : 'tk5Val'
			},
			{
				name : 'tk6Val'
			},
			{
				name : 'tk7Val'
			},
			{
				name : 'tk8Val'
			},
			{
				name : 'tk9Val'
			},
			{
				name : 'tk10Val'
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