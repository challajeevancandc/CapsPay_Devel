/**
 * Admin's setup - disk format model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.DiskFormat', {
	extend : 'Ext.data.Model',
	idProperty : 'diskFormatId',
	fields : [
			{
				name : 'diskFormatId',
				defaultValue : 0,
				type : 'int'
			},
			{
				name : 'diskFormat',
				type : 'string'
			},
			{
				name : 'amCustomerNumber',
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