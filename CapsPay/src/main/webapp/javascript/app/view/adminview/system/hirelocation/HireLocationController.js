/**
* view controller of system's hire location view
*/

Ext.define('CapsPay.view.adminview.system.hirelocation.HireLocationController', {
    extend: 'Ext.app.ViewController',
  /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
    mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
    alias: 'controller.system-hirelocation-viewctrl',
	// Saving/Updating the form
	onSaveBtnClick : function(btn) {
		this.currentForm = this.lookupReference('hireLocationForm');
		var formFieldValues = this.currentForm.getValues();
		if (formFieldValues.hireLocationId != null && formFieldValues.hireLocationId != '') { // update the record
			this.saveFormDetails(this.lookupReference('hireLocationGrid'),this.currentForm, formFieldValues, true);
		} else { // new record saving
			this.saveFormDetails(this.lookupReference('hireLocationGrid'), this.currentForm, formFieldValues, false);
		}
	}

});
