/**
* view controller of system's location view
* @author kshahu
*/

Ext.define('CapsPay.view.adminview.system.location.LocationController', {
    extend: 'Ext.app.ViewController',
    /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
    mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
    alias: 'controller.system-location-viewctrl',
    // Saving/Updating the form
	onSaveBtnClick : function(btn) {
		this.currentForm = this.lookupReference(this.getView().formReference);
		var formFieldValues = this.currentForm.getValues();
		if(this.currentForm.isValid() && Validation.isValidZipCode(this.lookupReference('cmbCountry'),this.lookupReference('cmbState'),this.lookupReference('txtZip'))){
			if (formFieldValues.locationId != null && formFieldValues.locationId != '') { // update the record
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
