/**
 * view controller of Batch view
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.inquiry.batch.BatchController', {
	extend : 'Ext.app.ViewController',
	/*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.inquiry-batch-viewctrl',
	onInvoiceChange : function(field, newVal, oldVal, eOpts) {
		this.enableDateField(field, 'fromInvoiceDate', 'toInvoiceDate');
	},
	onBatchCreatedChange : function(field, newVal, oldVal, eOpts) {
		this.enableDateField(field, 'fromBatchCreatedDate',
				'toBatchCreatedDate');
	},
	onDueChange : function(field, newVal, oldVal, eOpts) {
		this.enableDateField(field, 'fromDueDate', 'toDueDate');
	},
	enableDateField : function(field, fromRef, toRef) {
		if (!field.getValue()) {
			this.lookupReference(fromRef).setValue(new Date());
			this.lookupReference(toRef).setValue(new Date());
		} else {
			this.lookupReference(fromRef).setValue('');
			this.lookupReference(toRef).setValue('');
		}
	},
	onClearBtnClick : function(btn) {
		this.lookupReference('batchForm').reset();
	},
	onSearchBtnClick : function(btn) {

	},
	onCSVBtnClick : function(btn) {

	}
});
