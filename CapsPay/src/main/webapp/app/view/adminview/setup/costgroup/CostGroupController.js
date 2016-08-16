/**
 * Admin's setup - cost group detail view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.costgroup.CostGroupController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.setup-costgroup-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on respective button click
	 */
	mixins : ['CapsPay.util.CommonToolbarFunction'],

	initViewModel : function(viewModel) {
		var store = viewModel.getStore('setupCostGroupList');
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
		this.currentForm = this.lookupReference('costGroupForm');
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		var formFieldValues = this.currentForm.getValues();
		formFieldValues.eorId = eorCmb.getValue();
		// Mixin - function to save the form
		if (formFieldValues.costGroupId != null && formFieldValues.costGroupId != '') { // update the record
			this.saveFormDetails(this.lookupReference('costGroupGrid'), this.currentForm, formFieldValues, true);
		} else { // new record saving
			this.saveFormDetails(this.lookupReference('costGroupGrid'), this.currentForm, formFieldValues, false);
		}
	},

	onCopyBtnClick : function() {
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		var copyCostGroupName = this.lookupReference('costGroupField').getValue() + " - Copy";
		var copyCostGroupDescription = this.lookupReference('descriptionField').getValue() + " - Copy";
		// Getting the form Object
		var costGroupForm = this.lookupReference('costGroupForm').getForm();
		var formValues = costGroupForm.getValues();
		formValues.costGroup = copyCostGroupName;
		formValues.description = copyCostGroupDescription;
		formValues.eorId = eorCmb.getValue();
		formValues.oldCostGroupId = this.lookupReference('txtCostGroupId').getValue();
		// setting id field null to insert newformValues.eorId = eorCmb.getValue(); record in table
		formValues.costGroupId = null;
		formValues.isCopyCostGroup = 1;
		// code to copy record
		this.showConfirmation('Do you want to copy Cost code group to  "' + copyCostGroupName + '"?', 'Confirm?', Helper.COPY_OPERATION, this.lookupReference('costGroupGrid'), costGroupForm, formValues);
	}
});
