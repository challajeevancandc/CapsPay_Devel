/**
 * GLAccount model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.eor.GLAccount', {
	extend : 'Ext.data.Model',
	idProperty : 'glAccountId',
	fields : [
			{
				name : 'glAccountId',
				defaultValue : 0,
				type : 'int'
			},
			{
				name : 'eorId',
				type : 'int'
			},
			{
				name : 'glAccount',
				type : 'string'
			},
			{
				name : 'description',
				type : 'string'
			},
			{
				name : 'overheadTypeId',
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
			},{
				name : 'userId',
				type : 'string'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			},
			{
				name : 'glAccountName',
				type : 'string',
				convert : function(v, record) {
					return record.get('glAccount') + ' : ' + record.get('description');
				}
			} ]
});