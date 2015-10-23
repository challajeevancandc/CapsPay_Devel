/**
 * This is State Minimum Wage model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.system.StateMinimumWage', {
	extend : 'Ext.data.Model',
	idProperty : 'stateMinimumWageId',
	fields : [
			{
				name : 'stateMinimumWageId',
				defaultValue : 0,
				type : 'int'
			},
			{
				name : 'stateCode',
				type : 'string'
			},
			{
				name : 'locationId',
				type : 'int'
			},
			{
				name : 'locationCode',
				type : 'string'
			},
			{
				name : 'minimumWage',
				type : 'float'
			},
			{
				name : 'effectiveDate',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.effectiveDate), Helper.getDefaultDateFormat());
				}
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
				name : 'updateUser',
				type : 'int'
			},
			{
				name : 'userId',
				type : 'string'
			},
			
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			} ]
});