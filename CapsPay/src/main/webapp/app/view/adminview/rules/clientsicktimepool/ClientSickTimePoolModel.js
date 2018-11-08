/**
 * This class is the view model for the Client Sick Time Pool detail view of the application.
 * 
 * @author svangara
 * 
 */
Ext.define('CapsPay.view.adminview.rules.clientsicktimepool.ClientSickTimePoolModel', {
	extend : 'Ext.app.ViewModel',
	requires : ['CapsPay.model.rules.ClientSickTimePool'],
	alias : 'viewmodel.rules-clientsicktimepool-viewmodel',
	stores : {
		/* Client billing pool store declaration */
		setupClientSickTimePoolList : {
			model : 'CapsPay.model.rules.ClientSickTimePool',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'clientSickTimePoolController/getClientSickTimePoolList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},

		subscribedClientList : {
			model : 'CapsPay.model.client.Clients',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'clientSickTimePoolController/getSubscribedClientList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	/* declaration end */
	}
});