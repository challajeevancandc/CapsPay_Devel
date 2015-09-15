/**
 * Admin's rules - Night Premium detail view controller
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.nightpremiumdetail.NightPremiumDetailController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.rules-nightpremiumdetail-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	
	// On Selecting Night Premium
	onNightPremiumSelect : function(cmb, rec, eOpts) {
		var store = this.getStore('nightPremiumDetailList');
		// reload records based upon id selection
		Helper.getStoreRecordsBasedUponId(store, cmb);
		// Searching the save button
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', this.getView())[0];
		if (saveBtn) {
			// enabling save button
			saveBtn.setDisabled(false);
		}
	},

	// overriding save functionality
	onSaveBtnClick : function(btn) {
		this.currentForm = this.lookupReference('nightPremiumDetailForm');
		this.currentGrid = this.lookupReference('nightPremiumDetailGrid');
		var formFieldValues = this.currentForm.getValues();
		formFieldValues.nightPremiumId = this.lookupReference('cmbNightPremiumGrid').getValue();
		// Mixin - function to save the form
		if (formFieldValues.nightPremiumDetailId != null && formFieldValues.nightPremiumDetailId != '') { // update the record
			this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
		} else { // new record saving
			this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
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
	},

});
