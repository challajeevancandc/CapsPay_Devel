/**
 * setup - cost group model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.CostGroup', {
	extend : 'Ext.data.Model',
	idProperty : 'costGroupId',
	fields : [
			{
				name : 'costGroupId',
				type : 'int'
			},
			{
				name : 'costGroup',
				type : 'string'
			},
			{
				name : 'description',
				type : 'string'
			},
			{
				name : 'accountType',
				type : 'string'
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