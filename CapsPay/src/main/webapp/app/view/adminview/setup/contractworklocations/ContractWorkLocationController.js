/**
 * set up contract work locations detail view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.contractworklocations.ContractWorkLocationController',
{
	extend : 'Ext.app.ViewController',
	alias : 'controller.setup-contractworklocations-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh
	 * functionality on respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	
	onWorkLocationNameSelect : function(cmb, record, eOpts) {
		var me = this;
		me.lookupReference('txtLocationCode').setValue(record.get('locationCode'));
	},
	
	onContractNameSelect : function(cmb, rec, eOpts){
		var me = this;
		me.resetFormFields(me.lookupReference('contractWorkLocationForm'));
		var store = me.getStore('setupContractWorkLocationList');
		// load contract hire location list based upon contract id
		Helper.getStoreRecordsBasedUponId(store, cmb);
		// Searching the save button
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', me.getView())[0];
		var refreshBtn = Ext.ComponentQuery.query('button[text="Refresh"]', this.getView())[0];
		if (saveBtn) {
			// enabling save button
			saveBtn.setDisabled(false);
		}		
		if (refreshBtn != undefined) {
			refreshBtn.setDisabled(false);
		}
	},
	onRefreshBtnClick : function(btn) {
		var me = this;
		me.lookupReference('gridContractWorkLocationCmb').getStore().load();
		me.reloadGrid(me.lookupReference('contractWorkLocationGrid'), me.lookupReference('contractWorkLocationForm'));
	},
	// Saving/Updating the form
	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('contractWorkLocationForm');
		me.currentGrid = me.lookupReference('contractWorkLocationGrid');
		var contractCmb = me.lookupReference('gridContractWorkLocationCmb');
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.contractId = contractCmb.getValue();
		if(me.currentForm.isValid()){
			if (formFieldValues.contractWorkLocationId != null && formFieldValues.contractWorkLocationId != '') { // update the record
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
			}
		}
	},
	
	// used this viewmodel initialization function to disable the save button when viewmodel is initializing
	initViewModel : function(viewModel) {
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', this.getView())[0];
		var refreshBtn = Ext.ComponentQuery.query('button[text="Refresh"]', this.getView())[0];
		if (saveBtn != undefined){
			saveBtn.setDisabled(true);
		}
		if (refreshBtn != undefined){
			refreshBtn.setDisabled(true);
		}
	}

});
