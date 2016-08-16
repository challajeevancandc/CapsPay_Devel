/**
 * view controller of setup's SignatoryMaintenance detail view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.setup.signatorymaintenance.SignatoryMaintenanceController', {
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on respective button click in current view
	 */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	alias : 'controller.setup-signatorymaintenance-viewctrl',

	initViewModel : function(viewModel) {
		var store = viewModel.getStore('setupSignatoryMaintenanceList');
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
		this.currentForm = this.lookupReference('signatoryMaintenanceForm');
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		var formFieldValues = this.currentForm.getValues();
		formFieldValues.eorId = eorCmb.getValue();
		// Mixin - function to save the form
		if (this.currentForm.isValid() && Validation.isValidZipCode(this.lookupReference('txtCountry'), this.lookupReference('txtState'), this.lookupReference('txtZip'))) {
			if (formFieldValues.signatoryId != null && formFieldValues.signatoryId != '') { // update the record
				this.saveFormDetails(this.lookupReference('signatoryMaintenanceGrid'), this.currentForm, formFieldValues, true);
			} else { // new record saving
				this.saveFormDetails(this.lookupReference('signatoryMaintenanceGrid'), this.currentForm, formFieldValues, false);
			}
		}
	}

});
