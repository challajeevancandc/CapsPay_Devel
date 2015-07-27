/**
 * Clients model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.client.Clients', {
	extend : 'Ext.data.Model',
	fields : [ {
		name : 'id'
	}, {
		name : 'clientName'
	}, {
		name : 'amCustomerNum'
	}, {
		name : 'idTrackingKeySet'
	} ]

});