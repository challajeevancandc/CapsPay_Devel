/**
 * This class is the view model for the ARACHDebits view of EOR section in main app.
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.arachdebit.ARACHDebitsModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.eor-arachdebit-viewmodel',
	requires : ['CapsPay.model.eor.ARACHDebits'],
	stores : {
		arACHDebitsInvoiceList : {
			model : 'CapsPay.model.eor.ARACHDebits',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'adjustTaxesController/getARACHDebitInvoiceList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	}

});