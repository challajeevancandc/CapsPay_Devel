/**
 * Admin's setup - Category Type model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.setup.CategoryType', {
	extend : 'Ext.data.Model',
	idProperty : 'categoryTypeId',
	fields : [
			{
				name : 'categoryTypeId',
				defaultValue : 0,
				type : 'int'
			},
			{
				name : 'eorId',
				type : 'int'
			},
			{
				name : 'categoryType',
				type : 'string'
			},
			{
				name : 'description',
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
				name : 'updateUser',
				type : 'int'
			},
			{
				name : 'updateDateTime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.updateDateTime), Helper.getDefaultDateTimeFormat());
				}
			},
			{
				name : 'categoryTypeDescription',
				type : 'string',
				convert : function(v, record) {
					return record.get('categoryType') + ' - ' + record.get('description');
				}
			} ]

});