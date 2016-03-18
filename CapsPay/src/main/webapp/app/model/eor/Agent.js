/**
 * Eor-Agent model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.eor.Agent', {
	extend : 'Ext.data.Model',
	idProperty : 'agentId',
	fields : [
			{
				name : 'agentId',
				type : 'int'
			},
			{
				name : 'agentNumber',
				type : 'string'
			},
			{
				name : 'agentName',
				type : 'string'
			},
			{
				name : 'address1',
				type : 'string'
			},
			{
				name : 'address2',
				type : 'string'
			},
			{
				name : 'city',
				type : 'string'
			},
			{
				name : 'state',
				type : 'string'
			},
			{
				name : 'country',
				type : 'string'
			},
			{
				name : 'zip',
				type : 'string'
			},
			{
				name : 'email',
				type : 'string'
			},
			{
				name : 'phone1',
				type : 'string'
			},
			{
				name : 'phone2',
				type : 'string'
			},
			{
				name : 'fax',
				type : 'string'
			},
			{
				name : 'isActive',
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
			},{
				name : 'createDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.createDatetime), Helper.getDefaultDateTimeFormat());
				}
			}, {
				name : 'updateCount',
				type : 'int'
			}, {
				name : 'updateUser',
				type : 'int'
			} ]
});