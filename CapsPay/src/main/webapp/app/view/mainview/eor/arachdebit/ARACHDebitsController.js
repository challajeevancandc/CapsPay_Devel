/**
 * view controller of ARACHDebits view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.arachdebit.ARACHDebitsController', {
	extend : 'Ext.app.ViewController',
	/* this mixin provides the save/delete/update/clear/refresh functionality on respective button click */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	alias : 'controller.eor-arachdebit-viewctrl',
	
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
	},
	
	onARACHDebitInvoiceSearchBtnClick : function() {
		var me = this;
		var currentForm = me.lookupReference('panelARACHDebitSearch').getValues();		
		var arACHDebitsInvoiceListStore = me.getStore('arACHDebitsInvoiceList');		
		arACHDebitsInvoiceListStore.getProxy().setExtraParams({
			'invoiceDateFrom' : currentForm.invoiceDateFrom,
			'invoiceDateTo' : currentForm.invoiceDateTo,
			'paymentDueDateFrom' : currentForm.paymentDueDateFrom,
			'paymentDueDateTo' : currentForm.paymentDueDateTo,
			'isPaymentOnHold' : currentForm.isPaymentOnHold,
			'isACHDebitSpecialRequirements' : currentForm.isACHDebitSpecialRequirements,
			'eorId' : Helper.getEorId(),
			'userId' : Helper.getLoginUserId()
		});
		arACHDebitsInvoiceListStore.load();
	}
});
