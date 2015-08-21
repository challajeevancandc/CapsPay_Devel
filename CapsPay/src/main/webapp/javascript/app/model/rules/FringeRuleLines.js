/**
 * Fringe Rule Lines model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.rules.FringeRuleLines', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id',
				type : 'int'
			},
			{
				name : 'idfrFringeLine',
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
				name : 'expiryDate',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(
							new Date(record.data.expiryDate), Helper
									.getDefaultDateFormat());
				}
			},
			{
				name : 'idPrVendor',
				type : 'int'
			},
			{
				name : 'amount',
				type : 'float'
			},
			{
				name : 'multiplierCode',
				type : 'string'
			},
			{
				name : 'roundingCode',
				type : 'string'
			},
			{
				name : 'minUnits',
				type : 'float'
			},
			{
				name : 'maxUnits',
				type : 'float'
			},
			{
				name : 'maxUnitsDaily',
				type : 'float'
			},
			{
				name : 'capDaily',
				type : 'float'
			},
			{
				name : 'capEpisode',
				type : 'float'
			},
			{
				name : 'capProject',
				type : 'float'
			},
			{
				name : 'capAnnual',
				type : 'float'
			},
			{
				name : 'capAnnualPerClient',
				type : 'float'
			},
			{
				name : 'tk1Val',
				type : 'string'
			},
			{
				name : 'tk2Val',
				type : 'string'
			},
			{
				name : 'tk3Val',
				type : 'string'
			},
			{
				name : 'tk4Val',
				type : 'string'
			},
			{
				name : 'tk5Val',
				type : 'string'
			},
			{
				name : 'tk6Val',
				type : 'string'
			},
			{
				name : 'tk7Val',
				type : 'string'
			},
			{
				name : 'tk8Val',
				type : 'string'
			},
			{
				name : 'tk9Val',
				type : 'string'
			},
			{
				name : 'tk10Val',
				type : 'string'
			},
			{
				name : 'deleted',
				type : 'string'
			},
			{
				name : 'updateCount',
				type : 'string'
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
				type : 'string'
			} ]
});