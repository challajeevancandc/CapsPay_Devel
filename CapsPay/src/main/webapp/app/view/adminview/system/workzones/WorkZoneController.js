/**
 * view controller of system's Work Zone view
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.workzones.WorkZoneController', {
    extend: 'Ext.app.ViewController',
    mixins:['CapsPay.util.CommonToolbarFunction'],
    alias: 'controller.system-workzone-viewctrl',
  
    onWorkZoneContractTypeUnionSelect : function(cmb, rec, eOpts) {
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
			me.loadWorkZoneList();
			// Searching the save button
			var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', me.getView())[0];
			var refreshBtn = Ext.ComponentQuery.query('button[text="Refresh"]', me.getView())[0];
			if (saveBtn) {
				// enabling save button
				saveBtn.setDisabled(false);
			}
			if (refreshBtn) {
				// enabling refresh button
				refreshBtn.setDisabled(false);
			}
		}
	},
	
	loadWorkZoneList : function() {
		var me = this;
		me.lookupReference('workZoneForm').reset();
		var contractTypeCmb = me.lookupReference('contractTypeCombo');
		var unionLocalCmb = me.lookupReference('unionLocalCombo');
		var workZoneStore = me.getStore('systemWorkZone');
		workZoneStore.removeAll();
		if(contractTypeCmb.getValue() != null && contractTypeCmb.getRawValue().trim() != "") {
			workZoneStore.getProxy().setExtraParams({
				'contractType' : contractTypeCmb.getRawValue(),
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
		var me = this;
		var contractTypeCmb = me.lookupReference('contractTypeCombo');
//		var unionLocalStore = me.getStore('unionComboListByContractType');
		if (contractTypeCmb.getValue()) {
			me.loadWorkZoneList();
		}
	},
	
	// Refreshing the grid data
	onRefreshBtnClick : function(btn) {
		var me = this;
		me.refreshCombosInView();
		me.loadWorkZoneList();
		me.lookupReference('workZoneForm').reset();
	},

	//saving/updating the form
	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('workZoneForm');
		me.currentGrid = me.lookupReference('workZoneGrid');
		var contractTypeCmb = me.lookupReference('contractTypeCombo');
		var unionLocalCmb = me.lookupReference('unionLocalCombo');
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.contractType = contractTypeCmb.getRawValue();
		formFieldValues.contractTypeId = contractTypeCmb.getValue();
		formFieldValues.unionLocalId = unionLocalCmb.getValue();
//		formFieldValues.unionId = unionLocalCmb.getRawValue();
		// update the record
		if (formFieldValues.workZoneId != null && formFieldValues.workZoneId != '') { 
			me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
		} else { // new record saving
			me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
		}
	
	},

	// used me viewmodel initialization function to disable the save
	// button when viewmodel is initializing
	initViewModel : function(viewModel) {
		var me = this;
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', me.getView())[0];
		var refreshBtn = Ext.ComponentQuery.query('button[text="Refresh"]', me.getView())[0];
		if (saveBtn != undefined) {
			saveBtn.setDisabled(true);
		}
		
		/*if (refreshBtn != undefined) {					
			refreshBtn.setDisabled(true);
		}*/
	}
	
});
