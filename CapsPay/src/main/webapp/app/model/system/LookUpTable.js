/**
 * This is look up table model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.system.LookUpTable', {
	extend : 'Ext.data.Model',
	//idProperty : 'lookupId',
	fields : [
			{
				name : 'lookupId',
				defaultValue : 0,
				type : 'int'
			},
			{
				name : 'lookupName',
				type : 'string'
			},
			{
				name : 'value',
				type : 'string',
				convert : function(v, record) {
					if(record.data.value != undefined && record.data.value != null)
					return Ext.util.Format.uppercase(record.data.value);
				}
			},
			{
				name : 'valueNumber',
				type : 'float'
			},
			{
				name : 'description',
				type : 'string'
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