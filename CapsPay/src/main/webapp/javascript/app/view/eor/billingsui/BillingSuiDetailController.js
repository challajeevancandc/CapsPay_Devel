/**
 * Eor - Billing SUI detail ViewController.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.eor.billingsui.BillingSuiDetailController', {
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.eor-billingsuidetail-viewctrl',
	onYearSelect : function(cmb, rec, eOpts) {
		var store = this.getStore('billingSuiList');
		// reload eor sui list based upon year
		Helper.getStoreRecordsBasedUponId(store, cmb);
		// Searching the save button
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', cmb.up(
				'tabpanel').getActiveTab())[0];
		if (saveBtn) {
			// enabling save button
			saveBtn.setDisabled(false);
		}
	},
	/* used this viewmodel initialization function to disable the save button when viewmodel is initializing */
	initViewModel : function(viewModel) { 
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', this
				.getView())[0];
		if (saveBtn != undefined)
			saveBtn.setDisabled(true);
	},
	// Reseting the form
	onClearBtnClick : function(btn) {
		this
				.resetFormFields(this
						.lookupReference(this.getView().formReference));
		this.lookupReference('fileUpload').hide();
	},
	onExportBtnClick : function(btn) {
		// export code will go here
	},
	onImportBtnClick : function(btn) {
		// import code will go here
		this.lookupReference('fileUpload').show();
	},
	onUploadBtnClick : function(btn) {
		alert('btn click');
	}
});
