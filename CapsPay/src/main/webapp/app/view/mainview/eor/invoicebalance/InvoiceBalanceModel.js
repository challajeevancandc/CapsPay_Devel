/**
 * Main's EOR - InvoiceBalance viewmodel
 * 
 * @author svangara
 * 
 */
Ext.define('CapsPay.view.mainview.eor.invoicebalance.InvoiceBalanceModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.eor-invoicebalance-viewmodel',
	stores : {
		creditTermsComboList : {
			model : 'CapsPay.model.system.LookUpTable',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'lookupController/getContractTypeList',
				extraParams : {
					lookupName : 'CLIENT_PAYMENT_TERMS'
				},
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	}
});