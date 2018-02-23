/**
 * Client COI model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.client.ClientCOI', {
	extend : 'Ext.data.Model',
	idProperty : 'clientCoiId',
	fields : [{
		name : 'clientCoiId',
		defaultValue : 0,
		type : 'int'
	}, {
		name : 'clientId',
		type : 'int'
	}, {
		name : 'policyHolderBroker',
		type : 'string'
	}, {
		name : 'glExpirationDate',
		type : 'string'
	}, {
		name : 'autoExpirationDate',
		type : 'string'
	}, {
		name : 'umbrellaExpirationDate',
		type : 'string'
	}, {
		name : 'deleted',
		type : 'int'
	}, {
		name : 'updateCount',
		type : 'int'
	}, {
		name : 'updateDatetime',
		type : 'date',
		convert : function(v, record) {
			return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
		}
	}, {
		name : 'updateUser',
		type : 'int'
	}, {
		name : 'userId',
		type : 'string'
	}]
});