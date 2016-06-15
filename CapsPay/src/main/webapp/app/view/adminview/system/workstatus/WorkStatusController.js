/**
 * view controller of system's W/c Mapping view
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.workstatus.WorkStatusController', {
	extend : 'Ext.app.ViewController',
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.system-workstatus-viewctrl',
	
	onWorkStatusContractTypeUnionSelect : function(cmb, rec, eOpts) {
		var me = this;
		var contractTypeCmb = me.lookupReference('contractTypeCombo');
		var unionLocalCmb = me.lookupReference('unionLocalCombo');
		var unionLocalStore = me.getStore('unionComboListByContractType');
		if (contractTypeCmb.getValue()) {
			unionLocalCmb.clearValue();
			unionLocalCmb.setValue('');
			//To populate Union Local Combo based on contract type
			unionLocalStore.getProxy().setExtraParams({
				'contractType' : contractTypeCmb.getRawValue()
			});
			unionLocalStore.load();
			me.loadWorkStatus();
		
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
		var me = this;
		var contractTypeCmb = me.lookupReference('contractTypeCombo');
		if (contractTypeCmb.getValue()) {
			me.loadWorkStatus();
		}
	},
	
	loadWorkStatus : function() {
		var me = this;
		me.lookupReference('workStatusForm').reset();
		var contractTypeCmb = me.lookupReference('contractTypeCombo');
		var unionLocalCmb = me.lookupReference('unionLocalCombo');
		var workStatusStore = me.getStore('systemWorkStatus');
		workStatusStore.removeAll();
		if(contractTypeCmb.getValue() != null && contractTypeCmb.getRawValue().trim() != "") {
			workStatusStore.getProxy().setExtraParams({
				'contractType' : contractTypeCmb.getRawValue(),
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
		var me = this;
		me.refreshCombosInView();
		me.loadWorkStatus();
		me.lookupReference('workStatusForm').reset();
	},

	//saving/updating the form
	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('workStatusForm');
		me.currentGrid = me.lookupReference('workStatusGrid');
		var contractTypeCmb = me.lookupReference('contractTypeCombo');
		var unionLocalCmb = me.lookupReference('unionLocalCombo');
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.contractTypeId = contractTypeCmb.getValue();
		formFieldValues.unionLocalId = unionLocalCmb.getValue();
		formFieldValues.contractType = contractTypeCmb.getRawValue();
		// update the record
		if (formFieldValues.workStatusId != null && formFieldValues.workStatusId != '') { 
			me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
		} else { // new record saving
			me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
		}
	
	},

	// used this viewmodel initialization function to disable the save
	// button when viewmodel is initializing
	initViewModel : function(viewModel) {
		var me = this;
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', me.getView())[0];
		//var refreshBtn = Ext.ComponentQuery.query('button[text="Refresh"]', me.getView())[0];
		if (saveBtn != undefined) {
			saveBtn.setDisabled(true);
		}
		/*
		if (refreshBtn != undefined) {
			refreshBtn.setDisabled(true);
		}*/
	}
});
