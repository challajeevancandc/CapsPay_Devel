/**
 * Client - Client Coordinator model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.client.ClientCoordinator', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id'
			},
			{
				name : 'coordinatorName'
			},
			{
				name : 'userId'
			},
			{
				name : 'clientId'
			},
			{
				name : 'clientName'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(
							record.data.updateDatetime), Helper
							.getDefaultDateTimeFormat());
				}
			}, {
				name : 'updateCount'
			}, {
				name : 'updateUser'
			} ]
});