//Store to comuunicate the service method based upon api
// perform  the read and update operation
Ext.define('CapsPay.store.ServiceCommunication', {
	extend : 'Ext.data.Store',
	fields : [],
	autoDestroy : true,
	proxy : {
		type : 'ajax',
		api : {
			read : '',
			update : '',
			create : '',
			destroy : ''
		},
		actionMethods : {
			read : 'POST'
		},
		extraParams : {
			request : ''
		},
		reader : {
			type : 'json'
		},
		jsonData : true
	}
});
