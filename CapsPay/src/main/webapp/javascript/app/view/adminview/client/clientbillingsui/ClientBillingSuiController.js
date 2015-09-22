/**
 * Client - Client Billing SUI detail ViewController.
 * 
 * @author kshahu 
 */

Ext.define('CapsPay.view.adminview.client.clientbillingsui.ClientBillingSuiController', {
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.client-clientbillingsui-viewctrl',
	
	// For year combo store
	populateClientBillingSuiYearCombo : function() {
		debugger;
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		var store = this.getStore('clientBillingSuiYearComboList');
		// load cost group combo based on eor selection header combo
		Helper.getStoreRecordsBasedUponId(store, eorCmb);
	},

	onYearSelect : function(yearCmb, rec, eOpts) {
		// reload eor sui list based upon year
		debugger;
		var store = this.getStore('clientBillingSuiList');
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		if (eorCmb) {
			store.getProxy().setExtraParams({
				'eorId' : eorCmb.getValue(),
				'year' : yearCmb.getValue(),
				'clientId' : clientCmb.getValue()
			});
			store.load();
		}
		// reload eor sui list based upon year
		// Helper.getStoreRecordsBasedUponId(store, cmb);
		// Searching the save button
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]',this.getView())[0];
		if (saveBtn) {
			// enabling save button
			saveBtn.setDisabled(false);
		}
	},
	
	//overriding save functionality
	onSaveBtnClick : function(btn) {
		this.currentForm = this.lookupReference('clientBillingSuiForm');
		this.currentGrid = this.lookupReference('clientBillingSuiGrid');
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var formFieldValues = this.currentForm.getValues();
		formFieldValues.year = this.lookupReference('gridClientBillingSuiYearCmb').getValue();
		formFieldValues.ideor = eorCmb.getValue();
		formFieldValues.clientId = clientCmb.getValue();
		//Mixin - function to save the form
		if (formFieldValues.clientBillingSuiId != null && formFieldValues.clientBillingSuiId != '') { // update the record
			this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
		} else { // new record saving
			this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
		}
	},
	
	/* used this viewmodel initialization function to disable the save button when viewmodel is initializing */
	initViewModel : function(viewModel) { 
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', this.getView())[0];
		if (saveBtn != undefined)
			saveBtn.setDisabled(true);
	},
	// Reseting the form
	onClearBtnClick : function(btn) {
		this.resetFormFields(this.lookupReference('clientBillingSuiForm'));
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
