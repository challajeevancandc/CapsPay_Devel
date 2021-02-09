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
		name : 'glExpirationStartDate',
		type : 'string'
	}, {
		name : 'glExpirationEndDate',
		type : 'string'
	}, {
		name : 'autoExpirationStartDate',
		type : 'string'
	}, {
		name : 'autoExpirationEndDate',
		type : 'string'
	}, {
		name : 'umbrellaExpirationStartDate',
		type : 'string'
	}, {
		name : 'umbrellaExpirationEndDate',
		type : 'string'
	}, {
		name : 'isGlExpiration',
		type : 'int'
	}, {
		name : 'isAutoExpiration',
		type : 'int'
	}, {
		name : 'isUmbrellaExpiration',
		type : 'int'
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
	}, {
		name : 'wCompExpirationStartDate',
		type : 'string'
	}, {
		name : 'wCompExpirationEndDate',
		type : 'string'
	}, {
		name : 'isWCompExpiration',
		type : 'int'
	}]
});