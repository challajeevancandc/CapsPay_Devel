/**
 * view controller of system's W/c Mapping view
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.workstatus.WorkStatusController', {
	extend : 'Ext.app.ViewController',
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.system-workstatus-viewctrl',
	
	onWorkStatusContractTypeUnionSelect : function(cmb, rec, eOpts) {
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
			this.loadWorkStatus();
		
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
	
	onWorkStatusUnionSelect : function() {
		var contractTypeCmb = this.lookupReference('contractTypeCombo');
		var unionLocalStore = this.getStore('unionComboListByContractType');
		if (contractTypeCmb.getValue()) {
			this.loadWorkStatus();
		}
	},
	
	loadWorkStatus : function() {
		this.lookupReference('workStatusForm').reset();
		var contractTypeCmb = this.lookupReference('contractTypeCombo');
		var unionLocalCmb = this.lookupReference('unionLocalCombo');
		var workStatusStore = this.getStore('systemWorkStatus');
		workStatusStore.removeAll();
		if(contractTypeCmb.getValue() != null && contractTypeCmb.getRawValue().trim() != "") {
			workStatusStore.getProxy().setExtraParams({
				'contractType' : contractTypeCmb.getValue(),
				'unionLocalId' : unionLocalCmb.getValue()
			});
		}
		workStatusStore.load();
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
	
	// Refreshing the grid data
	onRefreshBtnClick : function(btn) {
		this.loadWorkStatus();
		this.lookupReference('workStatusForm').reset();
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
		var refreshBtn = Ext.ComponentQuery.query('button[text="Refresh"]', this.getView())[0];
		if (saveBtn != undefined) {
			saveBtn.setDisabled(true);
		}
		if (refreshBtn != undefined) {
			refreshBtn.setDisabled(true);
		}
	}
});
