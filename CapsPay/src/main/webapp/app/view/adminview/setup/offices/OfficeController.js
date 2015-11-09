/**
 * view controller of setup's office detail view
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.offices.OfficeController', {
	extend : 'Ext.app.ViewController',
	/*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.setup-office-viewctrl',
	
	onCountrySelect : function(cmb, rec, eOpts) {
		var me = this;
		var countryCombo = me.lookupReference('cmbCountry');
		var stateStore = me.getStore('stateList');
		stateStore.removeAll();
		this.lookupReference('cmbState').reset();
		if (countryCombo.getValue() == 'US') {
			// To populate Union Local Combo based on contractID
			stateStore.getProxy().setExtraParams({
			});
			stateStore.load();
		}
	},
	 // Saving/Updating the form
	onSaveBtnClick : function(btn) {
		this.currentForm = this.lookupReference(this.getView().formReference);
		var formFieldValues = this.currentForm.getValues();
		if(this.currentForm.isValid() && Validation.isValidZipCode(this.lookupReference('cmbCountry'),this.lookupReference('cmbState'),this.lookupReference('txtZip'))){
			if (formFieldValues.officeId != null && formFieldValues.officeId != '') { // update the record
				this.saveFormDetails(this
						.lookupReference(this.getView().gridReference),
						this.currentForm, formFieldValues, true);
			} else { // new record saving
				this.saveFormDetails(this
						.lookupReference(this.getView().gridReference),
						this.currentForm, formFieldValues, false);
			}
		}
	}
});
