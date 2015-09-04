/**
 *Eor - Bank Account detail ViewController.
 *@author kshahu
 */

Ext.define('CapsPay.view.adminview.eor.bankaccount.BankAccountDetailController', {
	extend : 'Ext.app.ViewController',
	/*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.eor-bankaccountdetail-viewctrl',
	
	  // Saving/Updating the form
	onSaveBtnClick : function(btn) {
		debugger;
		this.currentForm = this.lookupReference(this.getView().formReference);
		var formFieldValues = this.currentForm.getValues();
		if(this.currentForm.isValid() && Validation.isValidZipCode(this.lookupReference('txtCountry'),this.lookupReference('cmbState'),this.lookupReference('txtZip'))){
			if (formFieldValues.id != null && formFieldValues.id != '') { // update the record
				this.saveFormDetails(this
						.lookupReference(this.getView().gridReference),
						this.currentForm, formFieldValues, true);
			} else { // new record saving
				this.saveFormDetails(this
						.lookupReference(this.getView().gridReference),
						this.currentForm, formFieldValues, false);
			}
		}
	}
});
