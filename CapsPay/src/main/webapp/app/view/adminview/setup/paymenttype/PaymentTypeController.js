/**
 * Admin's setup - PaymentType detail view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.paymenttype.PaymentTypeController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.setup-paymenttype-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on respective button click
	 */
	mixins : ['CapsPay.util.CommonToolbarFunction'],

	// Saving/Updating the form
	onSaveBtnClick : function(btn) {
		this.currentForm = this.lookupReference('paymentTypeForm');
		this.currentGrid = this.lookupReference('paymentTypeGrid');
		var formFieldValues = this.currentForm.getValues();
		// update the record
		if (formFieldValues.paymentTypeId != null && formFieldValues.paymentTypeId != '') {
			this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
		} else { // new record saving
			this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
		}
	},
	isPtNonWorkedHoursChange : function(field, newValue, oldValue) {
		var me = this;
		if (newValue) {
			me.lookupReference('isPtWorkedHours').setValue(false);
		}
	},
	
	isPtWorkedHoursChange : function(field, newValue, oldValue) {
		var me = this;
		if (newValue) {
			me.lookupReference('isPtNonWorkedHours').setValue(false);
		}
	},
});
