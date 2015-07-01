/**
 * Admin's setup - PaymentType detail view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.paymenttype.PaymentTypeDetailController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.setuppaymenttypedetailctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh
	 * functionality on respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	// Saving/Updating the form
	onSaveBtnClick : function(btn) {
		var formFieldValues = this.currentForm.getValues();
		if (formFieldValues.id != null && formFieldValues.id != '') { // update the
			// record
			this.saveFormDetails(this.currentGrid, this.currentForm,
					formFieldValues, true);
		} else { // new record saving
			this.saveFormDetails(this.currentGrid, this.currentForm,
					formFieldValues, false);
		}

	}
});
