/**
 * This is State Min Wage view controller
 * @author svangara
 */
Ext.define('CapsPay.view.adminview.system.stateminimumwages.StateMinimumWageController', {
    extend: 'Ext.app.ViewController',
    /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
    mixins:['CapsPay.util.CommonToolbarFunction'],
    alias: 'controller.system-stateminimumwage-viewctrl',
    
 // Saving/Updating the form
	onSaveBtnClick : function(btn) {
		this.currentForm = this.lookupReference('stateMinimumWageForm');
		this.currentGrid = this.lookupReference('stateMinimumWageGrid');
		var formFieldValues = this.currentForm.getValues();
		formFieldValues.locationCode = this.lookupReference('locationCmb').getRawValue();
		if (this.currentForm.isValid()) {
			if (formFieldValues.stateMinimumWageId != null && formFieldValues.stateMinimumWageId != '') { // update the record
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
			} else { // new record saving
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
			}
		}
	}
});
