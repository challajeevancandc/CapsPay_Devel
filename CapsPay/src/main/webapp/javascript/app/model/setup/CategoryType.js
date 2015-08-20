/**
 * Admin's setup - Category Type model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.setup.CategoryType', {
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
				name : 'catType',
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
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(
							record.data.updateDatetime), Helper
							.getDefaultDateTimeFormat());
				}
			},
			{
				name : 'catTypeDes',
				type : 'string',
				convert : function(v, record) {
					return record.get('catType') + ' - '
							+ record.get('description')
				}
			} ]

});