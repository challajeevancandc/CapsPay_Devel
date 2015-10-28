/**
 * This class is the view model for the DuplicatePayments view of inquiry section in main app.
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.inquiry.duplicatepayments.DuplicatePaymentsModel', {
    extend: 'Ext.app.ViewModel',
    alias: 'viewmodel.inquiry-duplicatepayments-viewmodel',
    requires:['CapsPay.model.inquiry.DuplicatePayments'],
	stores:{
		duplicatePaymentsList:{
			 model:'CapsPay.model.inquiry.DuplicatePayments',
			 autoLoad: false,
			 proxy: {
		            type: 'ajax',
		            url:'',
		            reader: {
		                type: 'json',
		                rootProperty: 'd'
		            }
		        }
		}
	}
   
});