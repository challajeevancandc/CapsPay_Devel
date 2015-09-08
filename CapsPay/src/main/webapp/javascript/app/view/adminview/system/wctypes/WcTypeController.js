/**
 * view controller of system's W/c Type view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.wctypes.WcTypeController', {
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.system-wctype-viewctrl',

	// On Selecting contract type
	onWcTypeContractTypeSelect : function(cmb, rec, eOpts) {
		var store = this.getStore('systemWcTypeList');
		// reload records based upon id selection
		Helper.getStoreRecordsBasedUponId(store, cmb);
		// Searching the save button
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]',
				this.getView())[0];
		if (saveBtn) {
			// enabling save button
			saveBtn.setDisabled(false);
		}
	},

	// overriding save functionality
	onSaveBtnClick : function(btn) {
		this.currentForm = this.lookupReference(this.getView().formReference);
		var formFieldValues = this.currentForm.getValues();
		formFieldValues.contractType = this.lookupReference(
				'wcTypeContractType').getValue();
		// Mixin - function to save the form
		if (formFieldValues.workersCompensationId != null && formFieldValues.workersCompensationId != '') { // update the record
			this.saveFormDetails(this
					.lookupReference(this.getView().gridReference),
					this.currentForm, formFieldValues, true);
		} else { // new record saving
			this.saveFormDetails(this
					.lookupReference(this.getView().gridReference),
					this.currentForm, formFieldValues, false);
		}
	},
	
	/*
	 * used this viewmodel initialization function to disable the save
	 * button when viewmodel is initializing
	 */
	initViewModel : function(viewModel) {
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]',
				this.getView())[0];
		if (saveBtn != undefined)
			saveBtn.setDisabled(true);
	}

});
