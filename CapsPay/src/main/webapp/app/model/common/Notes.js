/**
 * Admin's common - Note model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.common.Notes', {
	extend : 'Ext.data.Model',
	idProperty : 'textId',
	fields : [
			{
				name : 'textId',
				type : 'int'
			},
			{
				name : 'parentTable',
				type : 'string'
			},
			{
				name : 'parentKey',
				type : 'int'
			},
			{
				name : 'note',
				type : 'string'
			},
			{
				name : 'isShowOnInvoice',
				type : 'int'
			},
			{
				name : 'deleted',
				type : 'int'
			},
			{
				name : 'updateUser',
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
			},
			{
				name : 'userId',
				type : 'string'
			}]

});