/**
 * Admin's setup - W/C Code model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.WcCode', {
	extend : 'Ext.data.Model',
	idProperty : 'wcCodeId',
	fields : [
			{
				name : 'wcCodeId',
				defaultValue : 0,
				type : 'int'
			},
			{
				name : 'wcCode',
				type : 'string'
			},
			{
				name : 'description',
				type : 'string'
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
				name : 'deleted',
				type : 'int'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			} ]

});