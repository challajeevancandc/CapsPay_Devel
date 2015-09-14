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
			autoLoad : false,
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
			fields : [{name : 'subscribedClient',type : 'string'}],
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
		unsubscribedClientList : {
			fields : [{name : 'unsubscribedClient',type : 'string'}],
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'clientBillingPoolController/getUnsubscribedClientList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	/*declaration end*/
	}
});