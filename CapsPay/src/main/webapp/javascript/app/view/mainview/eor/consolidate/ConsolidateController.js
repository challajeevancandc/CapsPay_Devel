/**
 * Main -> EOR - consolidate detail viewcontroller.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.eor.consolidate.ConsolidateController', {
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.main-eor-consolidate-viewctrl',
	requires : [ 'CapsPay.view.mainview.batch.timecards.NoteWin' ],
	checkPreviledgeBeforeRender : function() {
		// Write code here to enable /hide any button based upon priviledge
	},
	onConsolidateBatchesSelection : function(selModel, selected, eOpts) {
		if (selected.length > 0) {
			this.lookupReference('btnGenerateInvoice').enable();
		} else {
			this.lookupReference('btnGenerateInvoice').disable();
		}
	},
	onNotesBtnClick : function(btn) {
		// Open Notes window
		Ext.create('CapsPay.view.mainview.batch.timecards.NoteWin');
	},
	onConsolidateClearFilterBtnClick : function(btn) {
		// Add clear filter button click code
		Helper.removeFilters(this.lookupReference('consolidateListGrid'));
	},
	onConsolidateSearchBtnClick : function(btn) {
		// Add search button click code
	},
	onGenerateInvoiceBtnClick : function(btn) {
		// Add code here for generating invoice
		if (this.lookupReference('consolidateForm').isValid()) {
			// Disable the generate button
			btn.disable();
			// Disbale bottom toolbar
			this.lookupReference('consolidateBottomToolbar').disable();
		}
	},
	renderBatchStatus : function(value) {
		// renderer for batch status
	}
});
