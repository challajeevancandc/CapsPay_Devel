/**
 * This class is the view model for the Client Billing Pool detail view of the
 * application.
 * 
 * @author kshahu
 * 
 */
Ext.define('CapsPay.view.adminview.setup.clientbillingpool.ClientBillingPoolModel',
{
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.setup.ClientBillingPool' ],
	alias : 'viewmodel.setup-clientbillingpool-viewmodel',
	stores : {
		/* Client billing pool store declaration */
		setupClientBillingPoolList : {
			model : 'CapsPay.model.setup.ClientBillingPool',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'clientBillingPoolController/getClientBillingPoolList',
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
				url : 'clientBillingPoolController/getSubscribedClientList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		/*subscribedClientList : {
			fields : [{name : 'clientId',type : 'string'},{name : 'clientName',type : 'string'},{name : 'amCustomerNum',type : 'string'}],
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'clientBillingPoolController/getSubscribedAndUnsubscribedClientList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		unsubscribedClientList : {
			fields : [{name : 'clientId',type : 'string'},{name : 'clientName',type : 'string'},{name : 'amCustomerNum',type : 'string'}],
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'clientBillingPoolController/getSubscribedAndUnsubscribedClientList',
				reader : {
					type : 'json'
				}
			}
		}*/
	/*declaration end*/
	}
});