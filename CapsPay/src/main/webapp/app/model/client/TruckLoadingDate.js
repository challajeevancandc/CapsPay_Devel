/**
 * Client - Truck load date model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.client.TruckLoadingDate', {
	extend : 'Ext.data.Model',
	idProperty : 'venueLoadDateId',
	fields : [
			{
				name : 'venueLoadDateId',
				type : 'int'
			},
			{
				name : 'loadDate',
				type : 'string'/*,
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.loadDate), Helper.getDefaultDateTimeFormat());
				}*/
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