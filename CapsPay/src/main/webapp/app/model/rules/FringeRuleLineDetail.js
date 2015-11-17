/**
 * Fringe Rule Lines model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.rules.FringeRuleLineDetail', {
	extend : 'Ext.data.Model',
	idProperty : 'fringeLineDetailId',
	fields : [
			{
				name : 'fringeLineDetailId',
				type : 'int'
			},
			{
				name : 'fringeLineId',
				type : 'int'
			},
			{
				name : 'effectiveDate',
				type : 'string'/*,
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.effectiveDate), Helper.getDefaultDateFormat());
				}*/
			},
			{
				name : 'expiryDate',
				type : 'string'/*,
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.expiryDate), Helper.getDefaultDateFormat());
				}*/
			},
			{
				name : 'vendorId',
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
				name : 'minimumUnits',
				type : 'float'
			},
			{
				name : 'maximumUnits',
				type : 'float'
			},
			{
				name : 'maximumUnitsDaily',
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
				name : 'tk1Value',
				type : 'string'
			},
			{
				name : 'tk2Value',
				type : 'string'
			},
			{
				name : 'tk3Value',
				type : 'string'
			},
			{
				name : 'tk4Value',
				type : 'string'
			},
			{
				name : 'tk5Value',
				type : 'string'
			},
			{
				name : 'tk6Value',
				type : 'string'
			},
			{
				name : 'tk7Value',
				type : 'string'
			},
			{
				name : 'tk8Value',
				type : 'string'
			},
			{
				name : 'tk9Value',
				type : 'string'
			},
			{
				name : 'tk10Value',
				type : 'string'
			},
			{
				name : 'vendorName',
				type : 'string'
			},
			{
				name : 'vendorNumber',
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
			}, {
				name : 'updateUser',
				type : 'int'
			} ]
});