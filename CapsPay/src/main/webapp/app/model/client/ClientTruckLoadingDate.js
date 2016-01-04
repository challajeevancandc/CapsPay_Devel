/**
 * Client - Client Truck load date model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.client.ClientTruckLoadingDate', {
	extend : 'Ext.data.Model',
	idProperty : 'clientTruckLoadingDateId',
	fields : [
			{
				name : 'clientTruckLoadingDateId',
				defaultValue : 0,
				type : 'int'
			},
			{
				name : 'clientId',
				type : 'int'
			},
			{
				name : 'loadDate',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.loadDate), Helper.getDefaultDateFormat());
				}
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
			},
			{
				name : 'userId',
				type : 'string'
			}]
});