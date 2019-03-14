/**
 * Client Rebates model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.client.ClientProtocols', {
	extend : 'Ext.data.Model',
	idProperty : 'clientProtocolId',
	fields : [{
		name : 'clientProtocolId',
		defaultValue : 0,
		type : 'int'
	}, {
		name : 'clientId',
		type : 'int'
	}, {
		name : 'clientProtocolDescription',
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