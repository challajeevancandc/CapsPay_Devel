/**
 * Main's EOR - InvoiceBalance viewmodel
 * 
 * @author svangara
 * 
 */
Ext.define('CapsPay.view.mainview.eor.invoicebalance.InvoiceBalanceModel', {
	extend : 'Ext.app.ViewModel',
//	requires : ['CapsPay.model.client.ClientSickTimeAccrualRules'],
	alias : 'viewmodel.eor-invoicebalance-viewmodel',
	stores : {
		clientProjectCreditTermList : {
			fields : ['creditTerms'],
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'invoiceBalanceController/getClientOrProjectCreditTermComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	}
});