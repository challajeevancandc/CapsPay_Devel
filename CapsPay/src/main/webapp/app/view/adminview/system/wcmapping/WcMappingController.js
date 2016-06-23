/**
* view controller of system's W/c Mapping view
* @author svangara
*/

Ext.define('CapsPay.view.adminview.system.wcmapping.WcMappingController', {
    extend: 'Ext.app.ViewController',
    mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
    alias: 'controller.system-wcmapping-viewctrl',
    
    onContractTypeSelect:function(cmb,rec,eOpts) {
    	var me = this;
		me.lookupReference('wcMappingForm').reset();
		me.getStore('systemWcTypeList').removeAll();
		me.getStore('systemWcMappingList').removeAll();
    	var store = me.getStore('systemWcTypeList');    	
    	//reload records based upon id selection
    	store.getProxy().setExtraParams({
			'contractType' : cmb.getValue()
		});
    	store.load();
    	var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', me.getView())[0];
		if (saveBtn) {
			// enabling save button
			saveBtn.setDisabled(true);
		}
    },
    
    onWorkCompTypeSelect:function(cmb,rec,eOpts) {
    	var me = this;
		me.lookupReference('wcMappingForm').reset();
    	var store = me.getStore('systemWcMappingList');    	
    	//reload records based upon id selection
    	Helper.getStoreRecordsBasedUponId(store,cmb);
    	// Searching the save button
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', me.getView())[0];
		if (saveBtn) {
			// enabling save button
			saveBtn.setDisabled(false);
		}
    },
	
 // overriding save functionality
	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('wcMappingForm');
		me.currentGrid = me.lookupReference('wcMappingGrid');
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.workersCompensationId = me.lookupReference('workersCompensationCombo').getValue();
		// Mixin - function to save the form
		
		for (var i = 0 ; i < me.currentGrid.getStore().getCount(); i++) {
			if ((formFieldValues.workersCompenastionMappingId == null || formFieldValues.workersCompenastionMappingId == '' || 
					formFieldValues.workersCompenastionMappingId != me.currentGrid.getStore().getAt(i).get('workersCompenastionMappingId'))
					&& me.currentGrid.getStore().getAt(i).get('state') == me.lookupReference('stateCombo').getValue()) {
				Helper.showMessage('Error','Cannot insert mapping for that state - it is already mapped to ' +me.currentGrid.getStore().getAt(i).get('workersCompensationCode'), null ,Ext.MessageBox.ERROR);
				return;
			}
		}
		// update the record
		if (formFieldValues.workersCompenastionMappingId != null && formFieldValues.workersCompenastionMappingId != '') { 
			me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
		} else { // new record saving
			me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
		}
	},
	/*
	 * used this viewmodel initialization function to disable the save
	 * button when viewmodel is initializing
	 */
	initViewModel : function(viewModel) {
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', this.getView())[0];
		if (saveBtn != undefined)
			saveBtn.setDisabled(true);
	}
});
