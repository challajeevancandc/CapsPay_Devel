/**
 * Admin's setup - w/c group details view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.wcgroupdetails.WcGroupDetailsController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.setup-wcgroupdetails-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],

	//saving/updating the form
	onSaveBtnClick : function(btn) {
		this.currentForm = this.lookupReference('wcGroupDetailsForm');
		this.currentGrid = this.lookupReference('wcGroupDetailsGrid');
		var formFieldValues = this.currentForm.getValues();
		// update the record
		if (formFieldValues.wcGroupDetailId != null && formFieldValues.wcGroupDetailId != '') { 
			this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
		} else { // new record saving
			this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
		}
	
	},
	
	onWcGroupSelect : function(cmb, rec, eOpts) {
		var store = this.getStore('wcGroupStateList');
		// load state based upon w/c group selection
		Helper.getStoreRecordsBasedUponId(store, cmb);
	},

	onWcGroupStateSelect : function(cmb, rec, eOpts) {
		var store = this.getStore('setupWcGroupDetailsList');
		// load w/c group details based upon state
		Helper.getStoreRecordsBasedUponId(store, cmb);
		// Searching the save button
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', cmb.up('tabpanel').getActiveTab())[0];
		if (saveBtn) {
			// enabling save button
			saveBtn.setDisabled(false);
		}
	},

	onWcCodeSelect : function(cmb, rec, eOpts) {
		this.lookupReference('wcCodeDescription').setValue(cmb.getSelectedRecord().get('description'));
	},

	// used this viewmodel initialization function to disable the save
	// button when viewmodel is initializing
	initViewModel : function(viewModel) {
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', this.getView())[0];
		if (saveBtn != undefined)
			saveBtn.setDisabled(true);
	}
});
