/**
 * setup Salesperson model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.setup.Salesperson', {
	extend : 'Ext.data.Model',
	idProperty : 'salesPersonId',
	fields : [
			{
				name : 'salesPersonId',
				defaultValue : 0,
				type : 'int'
			},
			{
				name : 'salespersonCode',
				type : 'string'
			},
			{
				name : 'name',
				type : 'string'
			},
			{
				name : 'isActive',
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
				name : 'updateUser',
				type : 'int'
			},
			{
				name : 'createDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.createDatetime), Helper.getDefaultDateTimeFormat());
				}
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			} ]

});