/**
 * Client - Client Billing SUI detail viewmodel.
 * 
 * @author kshahu 
 */

Ext.define('CapsPay.view.adminview.client.clientbillingsui.ClientBillingSuiDetailModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.client-clientbillingsuidetail-viewmodel',
	requires : [ 'CapsPay.model.eor.BillingSui' ],
	stores : {
		clientBillingSuiList : {
			model : 'CapsPay.model.eor.BillingSui',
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
		yearList : {
			model : 'CapsPay.model.eor.BillingSui',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'billingSuiController/getYearBillingSuiComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	}

});