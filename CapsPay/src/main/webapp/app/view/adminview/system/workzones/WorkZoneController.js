/**
 * view controller of system's Work Zone view
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.workzones.WorkZoneController', {
    extend: 'Ext.app.ViewController',
    mixins:['CapsPay.util.CommonToolbarFunction'],
    alias: 'controller.system-workzone-viewctrl',
  
    onWorkZoneContractTypeUnionSelect : function(cmb, rec, eOpts) {
		var contractTypeCmb = this.lookupReference('contractTypeCombo');
		var unionLocalCmb = this.lookupReference('unionLocalCombo');
		var unionLocalStore = this.getStore('unionComboListByContractType');
		if (contractTypeCmb.getValue()) {
			unionLocalCmb.clearValue();
			unionLocalCmb.setValue('');
			//To populate Union Local Combo based on contract type
			unionLocalStore.getProxy().setExtraParams({
				'contractType' : contractTypeCmb.getValue()
			});
			unionLocalStore.load();
			this.loadWorkZoneList();
			// Searching the save button
			// Searching the save button
			var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', cmb.up('tabpanel').getActiveTab())[0];
			var refreshBtn = Ext.ComponentQuery.query('button[text="Refresh"]', cmb.up('tabpanel').getActiveTab())[0];
			if (saveBtn) {
				// enabling save button
				saveBtn.setDisabled(false);
			}
			if (refreshBtn) {
				// enabling save button
				refreshBtn.setDisabled(false);
			}
		}
	},
	
	loadWorkZoneList : function() {
		var contractTypeCmb = this.lookupReference('contractTypeCombo');
		var unionLocalCmb = this.lookupReference('unionLocalCombo');
		var workZoneStore = this.getStore('systemWorkZone');
		workZoneStore.removeAll();
		if(contractTypeCmb.getValue() != null && contractTypeCmb.getRawValue().trim() != "") {
			workZoneStore.getProxy().setExtraParams({
				'contractType' : contractTypeCmb.getValue(),
				'unionLocalId' : unionLocalCmb.getValue()
			});
		}
		workZoneStore.load();
	},
	
	checkEnteredValue : function(component){
		 if (component.store.getCount() == 0) {
			 component.clearValue();
			 component.setValue('');
        }
        else {
            var rv = component.getRawValue(); 
            var idx = component.store.find("unionId", rv); 
            if (idx == -1) 
            { 
           	 component.clearValue(); 
           	 component.setValue(''); 
            }
        }
		 component.collapse();
	},
	
	onWorkZoneUnionSelect : function(){
		var contractTypeCmb = this.lookupReference('contractTypeCombo');
		var unionLocalStore = this.getStore('unionComboListByContractType');
		if (contractTypeCmb.getValue()) {
			this.loadWorkZoneList();
		}
	},
	
	// Refreshing the grid data
	onRefreshBtnClick : function(btn) {
		this.loadWorkZoneList();
		this.lookupReference('workZoneForm').reset();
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
		var refreshBtn = Ext.ComponentQuery.query('button[text="Refresh"]', this.getView())[0];
		if (saveBtn != undefined) {
			saveBtn.setDisabled(true);
		}
		if (refreshBtn != undefined) {
			refreshBtn.setDisabled(true);
		}
	}
	
});
