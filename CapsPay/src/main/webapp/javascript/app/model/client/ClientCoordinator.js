/**
 * Client - Client Coordinator model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.client.ClientCoordinator', {
	extend : 'Ext.data.Model',
	idProperty : 'clientCoordinatorId',
	fields : [
			{
				name : 'clientCoordinatorId',
				type : 'int'
			},
			{
				name : 'coordinatorId',
				type : 'string'
			},
			{
				name : 'coordinatorName',
				type : 'string'
			},
			{
				name : 'userId',
				type : 'int'
			},
			{
				name : 'clientId',
				type : 'int'
			},
			{
				name : 'clientName',
				type : 'string'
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
			}, {
				name : 'updateCount',
				type : 'int'
			}, {
				name : 'updateUser',
				type : 'int'
			} ]
});