/**
 * This class is the view model for the Client Protocols view of client section in main app.
 * 
 */

Ext.define('CapsPay.view.mainview.client.clientprotocols.ClientProtocolsModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.client-clientprotocols-viewmodel',
	requires : ['CapsPay.model.client.ClientProtocols'],
	stores : {
		clientProtocolsList : {
			model : 'CapsPay.model.client.ClientProtocols',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'clientProtocolController/getClientProtocolList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	}
});