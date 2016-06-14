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
	
	// Refreshing the grid data
	onRefreshBtnClick : function(btn) {
		var me = this;
		me.lookupReference('wcGroupCmb').getStore().load();
		me.reloadGrid(me.lookupReference(me.getView().gridReference),	me.lookupReference(me.getView().formReference));
	},
	
	onWcCodeSelect : function(cmb, rec, eOpts) {
		if (cmb.getSelectedRecord()) {
			this.lookupReference('wcCodeDescription').setValue(cmb.getSelectedRecord().get('description'));
		}
	},

	onWcGroupStateSelect : function(cmb, rec, eOpts) {
		var me = this;
		me.lookupReference('wcGroupDetailsForm').reset();
		var wcGroupCmb = me.lookupReference('wcGroupCmb');
		var stateCmb = me.lookupReference('wcGroupStateCmb');
		var store = me.getStore('setupWcGroupDetailsList');
		// load w/c group details based upon state
//		Helper.getStoreRecordsBasedUponId(store, cmb);
		
		if (wcGroupCmb.getValue() && stateCmb.getValue()) {
			store.getProxy().setExtraParams({
				'wcGroupId' : wcGroupCmb.getValue(),
				'state' : stateCmb.getValue()
			});
			store.load();
		
		// Searching the save button
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', cmb.up('tabpanel').getActiveTab())[0];
		if (saveBtn) {
			// enabling save button
			saveBtn.setDisabled(false);
		}
		}
	},

	//saving/updating the form
	onSaveBtnClick : function(btn) {
		this.currentForm = this.lookupReference('wcGroupDetailsForm');
		this.currentGrid = this.lookupReference('wcGroupDetailsGrid');
		var wcGroupCmb = this.lookupReference('wcGroupCmb');
		var stateCmb = this.lookupReference('wcGroupStateCmb');
		var formFieldValues = this.currentForm.getValues();
		formFieldValues.wcGroupId = wcGroupCmb.getValue();
		formFieldValues.state = stateCmb.getValue();
		// update the record
		if (formFieldValues.wcGroupDetailId != null && formFieldValues.wcGroupDetailId != '') { 
			this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
		} else { // new record saving
			this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
		}
	
	},

	// used this viewmodel initialization function to disable the save
	// button when viewmodel is initializing
	initViewModel : function(viewModel) {
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', this.getView())[0];
		if (saveBtn != undefined)
			saveBtn.setDisabled(true);
	}
});
