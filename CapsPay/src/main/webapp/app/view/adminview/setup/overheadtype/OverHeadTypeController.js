/**
 * Admin's setup - Over Head Type detail view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.overheadtype.OverHeadTypeController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.setup-overheadtype-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh
	 * functionality on respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],

	initViewModel : function(viewModel) {
		var store = viewModel.getStore('setupOverheadTypeList');
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		if (eorCmb) {
			store.getProxy().setExtraParams({
				'eorId' : eorCmb.getValue()
			});
			store.load();
		}

	},
	
	onSaveBtnClick : function(btn) {
		this.currentForm = this.lookupReference('overheadTypeForm');
		this.currentGrid = this.lookupReference('overheadTypeGrid');
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		var formFieldValues = this.currentForm.getValues();
		formFieldValues.eorId = eorCmb.getValue();
		//Mixin - function to save the form
		if (formFieldValues.overheadTypeId != null && formFieldValues.overheadTypeId != '') { // update the record
			this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
		} else { // new record saving
			this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
		}
	}
});
