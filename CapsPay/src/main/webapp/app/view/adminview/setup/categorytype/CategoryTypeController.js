/**
 * Admin's setup - Category Type detail view controller
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.setup.categorytype.CategoryTypeController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.setup-categorytype-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	initViewModel : function(viewModel) {
		var store = viewModel.getStore('setupCategoryTypeList');
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		if (eorCmb) {
			store.getProxy().setExtraParams({
				'eorId' : eorCmb.getValue()
			});
			store.load();
		}

	},

	// overriding save functionality
	onSaveBtnClick : function(btn) {
		this.currentForm = this.lookupReference('categoryTypeForm');
		this.currentGrid = this.lookupReference('categoryTypeGrid');
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		var formFieldValues = this.currentForm.getValues();
		formFieldValues.eorId = eorCmb.getValue();
		// Mixin - function to save the form
		// update the record
		if (formFieldValues.categoryTypeId != null && formFieldValues.categoryTypeId != '') { 
			this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
		} else { // new record saving
			this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
		}
	}

});
