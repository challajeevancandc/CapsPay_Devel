/**
* view controller of system's location view
* @author kshahu
*/

Ext.define('CapsPay.view.adminview.system.location.LocationController', {
    extend: 'Ext.app.ViewController',
    /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
    mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
    alias: 'controller.system-location-viewctrl',
   
	//saving/updating the form
	onSaveBtnClick : function(btn) {
		this.currentForm = this.lookupReference('locationForm');
		this.currentGrid = this.lookupReference('locationGrid');
		var formFieldValues = this.currentForm.getValues();
		if(this.currentForm.isValid() && Validation.isValidZipCode(this.lookupReference('cmbCountry'), this.lookupReference('cmbState'), this.lookupReference('txtZip'))){
			// update the record
			if (formFieldValues.locationId != null && formFieldValues.locationId != '') { 
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
			} else { // new record saving
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
			}
		}
	}
});
