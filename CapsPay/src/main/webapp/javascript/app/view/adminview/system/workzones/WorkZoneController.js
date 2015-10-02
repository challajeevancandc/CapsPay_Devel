/**
 * view controller of system's Work Zone view
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.workzones.WorkZoneController', {
    extend: 'Ext.app.ViewController',
    mixins:['CapsPay.util.CommonToolbarFunction'],
    alias: 'controller.system-workzone-viewctrl',
  
    onWorkZoneContractTypeUnionSelect : function(cmb, rec, eOpts) {
		debugger;
		var contractTypeCmb = this.lookupReference('contractTypeCombo');
		var unionLocalCmb = this.lookupReference('unionLocalCombo');
		var workZoneStore = this.getStore('systemWorkZone');
		var unionLocalStore = this.getStore('unionComboListByContractType');
		// load w/c group details based upon state
//		Helper.getStoreRecordsBasedUponId(store, cmb);
		
		if (contractTypeCmb.getValue()) {
			//To populate Union Local Combo based on contract type
			unionLocalStore.getProxy().setExtraParams({
				'contractType' : contractTypeCmb.getValue()
			});
			unionLocalStore.load();
			//To get work zone list based on contract type and union local
			workZoneStore.getProxy().setExtraParams({
				'contractType' : contractTypeCmb.getValue(),
				'unionLocalId' : unionLocalCmb.getValue()
			});
			workZoneStore.load();
		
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
		this.currentForm = this.lookupReference('workZoneForm');
		this.currentGrid = this.lookupReference('workZoneGrid');
		var contractTypeCmb = this.lookupReference('contractTypeCombo');
		var unionLocalCmb = this.lookupReference('unionLocalCombo');
		var formFieldValues = this.currentForm.getValues();
		formFieldValues.contractType = contractTypeCmb.getValue();
		formFieldValues.unionLocalId = unionLocalCmb.getValue();
		// update the record
		if (formFieldValues.workZoneId != null && formFieldValues.workZoneId != '') { 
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
