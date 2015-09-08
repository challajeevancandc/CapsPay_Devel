/**
 * Admin's eor - GL Account detail view controller
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.eor.glaccount.GLAccountController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.eor-glaccount-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	
	//overriding save functionality
	onSaveBtnClick : function(btn) {
		this.currentForm = this.lookupReference(this.getView().formReference);
		var eorCmb = Ext.ComponentQuery.query('#cmbHeaderEorListId')[0];
		var formFieldValues = this.currentForm.getValues();
		formFieldValues.eorId = eorCmb.getValue();
		//Mixin - function to save the form
		if (formFieldValues.glAccountId != null && formFieldValues.glAccountId != '') { // update the record
			this.saveFormDetails(this.lookupReference(this.getView().gridReference),
					this.currentForm, formFieldValues, true);
		} else { // new record saving
			this.saveFormDetails(this.lookupReference(this.getView().gridReference),
					this.currentForm, formFieldValues, false);
		}
	}

});
