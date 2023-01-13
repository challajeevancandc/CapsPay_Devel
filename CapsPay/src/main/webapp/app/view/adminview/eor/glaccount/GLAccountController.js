/**
 * Admin's eor - GL Account detail view controller
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.eor.glaccount.GLAccountController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.eor-glaccount-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on respective button click
	 */
	mixins : ['CapsPay.util.CommonToolbarFunction'],

	// overriding save functionality
	onSaveBtnClick : function(btn) {
		this.currentForm = this.lookupReference('glAccountForm');
		this.currentGrid = this.lookupReference('glAccountGrid');
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		var formFieldValues = this.currentForm.getValues();
		formFieldValues.eorId = eorCmb.getValue();
		formFieldValues.userId = Helper.getLoginData().userId;
		// Mixin - function to save the form
		// update the record
		if (formFieldValues.glAccountId != null && formFieldValues.glAccountId != '') {
			this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
		} else { // new record saving
			this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
		}
	}

});
