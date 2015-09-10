/**
* view controller of system's HolidayDefinition view
* @author svangara
*/

Ext.define('CapsPay.view.adminview.system.holidaydefinitions.HolidayDefinitionController', {
    extend: 'Ext.app.ViewController',
    /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
    mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
    alias: 'controller.system-holidaydefinition-viewctrl',
	// Saving/Updating the form
	onSaveBtnClick : function(btn) {
		this.currentForm = this.lookupReference('holidayDefinitionForm');
		this.currentGrid = this.lookupReference('holidayDefinitionGrid');
		var formFieldValues = this.currentForm.getValues();
		if (formFieldValues.holidayDefinitionId != null && formFieldValues.holidayDefinitionId != '') { // update the record
			this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
		} else { // new record saving
			this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
		}
	}
});
