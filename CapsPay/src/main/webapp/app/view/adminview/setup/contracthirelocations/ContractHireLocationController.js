/**
 * set up contract hire locations detail view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.contracthirelocations.ContractHireLocationController',
{
	extend : 'Ext.app.ViewController',
	alias : 'controller.setup-contracthirelocations-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh
	 * functionality on respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	
	onHireLocationNameSelect : function(cmb, record, eOpts) {
		this.lookupReference('txtHireLocationCode').setValue(record.get('hireLocationCode'));
	},
	
	onContractSelect : function(cmb, rec, eOpts){
		var me = this;
		me.resetFormFields(me.lookupReference('contractHireLocationForm'));
		var store = this.getStore('setupContractHireLocationsList');
		// load contract hire location list based upon contract id
		Helper.getStoreRecordsBasedUponId(store, cmb);
		// Searching the save button
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', me.getView())[0];
		var refreshBtn = Ext.ComponentQuery.query('button[text="Refresh"]', this.getView())[0];
		if (saveBtn) {
			// enabling save button
			saveBtn.setDisabled(false);
		}		
		if (refreshBtn != undefined){
			refreshBtn.setDisabled(false);
		}
	},
	
	onRefreshBtnClick : function(btn) {
		var me = this;
		me.lookupReference('contractNameCombo').getStore().load();
		me.reloadGrid(me.lookupReference('contractHireLocationGrid'), me.lookupReference('contractHireLocationForm'));
	},
	
	// Saving/Updating the form
	onSaveBtnClick : function(btn) {
		this.currentForm = this.lookupReference('contractHireLocationForm');
		this.currentGrid = this.lookupReference('contractHireLocationGrid');
		var contractCmb = this.lookupReference('contractNameCombo');
		var formFieldValues = this.currentForm.getValues();
		formFieldValues.contractId = contractCmb.getValue();
		if(this.currentForm.isValid()){
			if (formFieldValues.contractHireLocationId != null && formFieldValues.contractHireLocationId != '') { // update the record
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
			} else { // new record saving
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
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
