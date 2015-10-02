/**
 * view controller of system's W/c Mapping view
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.workstatus.WorkStatusController', {
	extend : 'Ext.app.ViewController',
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.system-workstatus-viewctrl',
	
	onWorkStatusContractTypeUnionSelect : function(cmb, rec, eOpts) {
		debugger;
		var contractTypeCmb = this.lookupReference('contractTypeCombo');
		var unionLocalCmb = this.lookupReference('unionLocalCombo');
		var workStatusStore = this.getStore('systemWorkStatus');
		var unionLocalStore = this.getStore('unionComboListByContractType');
		// load work Status based upon state
		
		if (contractTypeCmb.getValue()) {
			//To populate Union Local Combo based on contract type
			unionLocalStore.getProxy().setExtraParams({
				'contractType' : contractTypeCmb.getValue()
			});
			unionLocalStore.load();
			//To get work zone list based on contract type and union local
			workStatusStore.getProxy().setExtraParams({
				'contractType' : contractTypeCmb.getValue(),
				'unionLocalId' : unionLocalCmb.getValue()
			});
			workStatusStore.load();
		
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
		this.currentForm = this.lookupReference('workStatusForm');
		this.currentGrid = this.lookupReference('workStatusGrid');
		var contractTypeCmb = this.lookupReference('contractTypeCombo');
		var unionLocalCmb = this.lookupReference('unionLocalCombo');
		var formFieldValues = this.currentForm.getValues();
		formFieldValues.contractType = contractTypeCmb.getValue();
		formFieldValues.unionLocalId = unionLocalCmb.getValue();
		// update the record
		if (formFieldValues.workStatusId != null && formFieldValues.workStatusId != '') { 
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
