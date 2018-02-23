/**
 * This class is the view model for the ClientCOI view of client section in main app.
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.client.clientcoi.ClientCOIModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.client-clientcoi-viewmodel',
	requires : ['CapsPay.model.client.ClientCOI'],
	stores : {
		clientCoiList : {
			model : 'CapsPay.model.client.ClientCOI',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'clientCoiController/getClientCOIList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	}
});