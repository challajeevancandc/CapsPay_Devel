/**
 * This is ExpDefinition model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.system.SystemPrinter', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'idPrinter',
				type : 'int'
			},
			{
				name : 'printerName',
				type : 'string'
			},
			{
				name : 'idOffice',
				type : 'int'
			},
			{
				name : 'officeName',
				type : 'string'
			},
			{
				name : 'reportPrinter',
				type : 'int'
			},
			{
				name : 'checkPrinter',
				type : 'int'
			},
			{
				name : 'deleted',
				type : 'int'
			},
			{
				name : 'createDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(
							record.data.createDatetime), Helper
							.getDefaultDateTimeFormat());
				}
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
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(
							record.data.updateDatetime), Helper
							.getDefaultDateTimeFormat());
				}
			} ]
});