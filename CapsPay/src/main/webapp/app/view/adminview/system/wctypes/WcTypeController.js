/**
 * view controller of system's W/c Type view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.wctypes.WcTypeController', {
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.system-wctype-viewctrl',

	// On Selecting contract type
	onWcTypeContractTypeSelect : function(cmb, rec, eOpts) {
		var me = this;
		me.lookupReference('wcTypeForm').reset();
		var store = me.getStore('systemWcTypeList');
		// reload records based upon contractType selection
		store.getProxy().setExtraParams({
			'contractType' : cmb.getRawValue()
		});
		store.load();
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
		me.currentForm = me.lookupReference('wcTypeForm');
		me.currentGrid = me.lookupReference('wcTypeGrid');
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.contractTypeId = me.lookupReference('contractTypeCombo').getValue();
		formFieldValues.contractType = me.lookupReference('contractTypeCombo').getRawValue();
		// Mixin - function to save the form
		if (formFieldValues.workersCompensationId != null && formFieldValues.workersCompensationId != '') { // update the record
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
		var me = this;
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', me.getView())[0];
		if (saveBtn != undefined)
			saveBtn.setDisabled(true);
	}

});
