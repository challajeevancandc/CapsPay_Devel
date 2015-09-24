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
	
	onHireLocationNameSelect : function(field, newValue, oldValue) {
		debugger;
		this.lookupReference('txtHireLocationCode').setValue(field.getSelectedRecord().get('hireLocationCode'));
	},
	onContractSelect : function(cmb, rec, eOpts){
		var store = this.getStore('setupContractHireLocationsList');
		// reload records based upon id selection
		Helper.getStoreRecordsBasedUponId(store, cmb);
		// Searching the save button
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', this.getView())[0];
		if (saveBtn) {
			// enabling save button
			saveBtn.setDisabled(false);
		}
	},
	
	// Saving/Updating the form
	onSaveBtnClick : function(btn) {
		debugger;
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
		if (saveBtn != undefined){
			saveBtn.setDisabled(true);
		}
	}

});
