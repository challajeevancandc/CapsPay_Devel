/**
 * Eor-Agent model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.eor.AgentMaintenance', {
	extend : 'Ext.data.Model',
	idProperty : 'agentId',
	fields : [
			{
				name : 'agentId',
				type : 'int'
			},
			{
				name : 'isActive',
				type : 'int'
			},
			{
				name : 'createDatetime',
				type : 'string'/*,
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.createDatetime), Helper.getDefaultDateTimeFormat());
				}
*/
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
				name : 'city',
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
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			}, {
				name : 'updateCount',
				type : 'int'
			}, {
				name : 'updateUser',
				type : 'string'
			},
			 {
				name : 'userId',
				type : 'string'
			}]
});