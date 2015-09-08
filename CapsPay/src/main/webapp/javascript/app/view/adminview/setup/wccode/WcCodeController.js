/**
 * Admin's setup - W/C Code detail view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.wccode.WcCodeController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.setup-wccode-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	
	//Saving/Updating the form
	onSaveBtnClick : function(btn) {
		this.currentForm = this.lookupReference('wcCodeForm');
		this.currentGrid = this.lookupReference('wcCodeGrid');
		var formFieldValues = this.currentForm.getValues();
		// update the record
		if (formFieldValues.wcCodeId != null && formFieldValues.wcCodeId != '') { 
			this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
		} else { // new record saving
			this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
		}
	
	}

});
