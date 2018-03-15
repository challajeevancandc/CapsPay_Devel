/**
 * Client Rebates model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.client.ClientRebates', {
	extend : 'Ext.data.Model',
	idProperty : 'clientRebatesId',
	fields : [{
		name : 'clientRebatesId',
		defaultValue : 0,
		type : 'int'
	}, {
		name : 'clientId',
		type : 'int'
	}, {
		name : 'rate',
		type : 'float'
	}, {
		name : 'effectiveDate',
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