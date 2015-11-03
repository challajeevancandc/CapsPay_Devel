/**
* view controller of system's NonSymTaxLocation view
* @author svangara
*/

Ext.define('CapsPay.view.adminview.system.nonsymmetrytaxlocation.NonSymmetryTaxLocationController', {
    extend: 'Ext.app.ViewController',
    /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
    mixins:['CapsPay.util.CommonToolbarFunction'],
    alias: 'controller.system-nonsymmetrytaxlocation-viewctrl',
    
	// Saving/Updating the form
	onSaveBtnClick : function(btn) {
		this.currentForm = this.lookupReference('nonSymmetryTaxLocationForm');
		this.currentGrid = this.lookupReference('nonSymmetryTaxLocationGrid');
		var formFieldValues = this.currentForm.getValues();
		debugger;
		formFieldValues.taxTypeDescription = this.lookupReference('nonSymmetryTaxCmb').getRawValue();
		formFieldValues.locationName = this.lookupReference('locationCmb').getSelectedRecord().get('locationName');
		if(this.currentForm.isValid()){
			if (formFieldValues.nonSymmetryTaxLocationId != null && formFieldValues.nonSymmetryTaxLocationId != '') { // update the record
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
			} else { // new record saving
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
			}
		}
	}
});
