/**
 * Admin's setup - W/C Group detail view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.wcgroup.WcGroupController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.setup-wcgroup-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	
	// Saving/Updating the form
	onSaveBtnClick : function(btn) {
		this.currentForm = this.lookupReference('wcGroupForm');
		this.currentGrid = this.lookupReference('wcGroupGrid');
		var formFieldValues = this.currentForm.getValues();
		if(this.currentForm.isValid()){
			// update the record
			if (formFieldValues.wcGroupId != null && formFieldValues.wcGroupId != '') { 
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
			} else { // new record saving
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
			}
		}
	}
});
