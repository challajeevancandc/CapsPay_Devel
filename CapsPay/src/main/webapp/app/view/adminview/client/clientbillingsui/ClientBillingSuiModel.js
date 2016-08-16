/**
 * Client - Client Billing SUI detail viewmodel.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientbillingsui.ClientBillingSuiModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.client-clientbillingsui-viewmodel',
	requires : ['CapsPay.model.client.ClientBillingSui'],
	stores : {
		clientBillingSuiList : {
			model : 'CapsPay.model.client.ClientBillingSui',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'clientBillingSuiController/getClientBillingSuiList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		clientBillingSuiYearComboList : {
			// model : 'CapsPay.model.client.ClientBillingSui',
			fields : [{
				name : 'year',
				type : 'int'
			}, {
				name : 'deleted',
				type : 'int'
			}],
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'clientBillingSuiController/getClientBillingSuiYearComboList',
				reader : {
					type : 'array',
					rootProperty : ''
				}
			}
		}
	}

});