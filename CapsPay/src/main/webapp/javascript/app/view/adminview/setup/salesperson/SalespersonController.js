/**
 * view controller of setup's salesperson detail view
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.setup.salesperson.SalespersonController', {
	extend : 'Ext.app.ViewController',
	/*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.setup-salesperson-viewctrl',
	// Saving/Updating the form
	onSaveBtnClick : function(btn) {
		this.currentForm = this.lookupReference('salesPersonForm');
		var formFieldValues = this.currentForm.getValues();
		if (formFieldValues.salesPersonId != null && formFieldValues.salesPersonId != '') { // update the record
			this.saveFormDetails(this.lookupReference('salesPersonGrid'),this.currentForm, formFieldValues, true);
		} else { // new record saving
			this.saveFormDetails(this.lookupReference('salesPersonGrid'), this.currentForm, formFieldValues, false);
		}
	}
});
