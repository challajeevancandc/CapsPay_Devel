/**
 * GLAccount model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.eor.GLAccount', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id',
				type : 'int'
			},
			{
				name : 'ideor',
				type : 'int'
			},
			{
				name : 'glAcct',
				type : 'string'
			},
			{
				name : 'description',
				type : 'string'
			},
			{
				name : 'idoverheadType',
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
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(
							record.data.updateDatetime), Helper
							.getDefaultDateTimeFormat());
				}
			},
			{
				name : 'glAcctName',
				type : 'string',
				convert : function(v, record) {
					return record.get('glAcct') + ' : '
							+ record.get('description');
				}
			} ]
});