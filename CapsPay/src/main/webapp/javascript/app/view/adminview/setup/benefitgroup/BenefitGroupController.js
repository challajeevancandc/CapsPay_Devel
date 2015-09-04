/**
 * Admin's setup - Benefit Group detail view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.benefitgroup.BenefitGroupController',
{
	extend : 'Ext.app.ViewController',
	alias : 'controller.setup-benefitgroup-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh
	 * functionality on respective button click in current view
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	//overriding save functionality
	onSaveBtnClick : function(btn) {
		this.currentForm = this.lookupReference(this.getView().formReference);
		var formFieldValues = this.currentForm.getValues();
		//Mixin - function to save the form
		if(this.currentForm.isValid() && Validation.isValidZipCode(this.lookupReference('cmbCountry'),this.lookupReference('cmbState'),this.lookupReference('txtZip'))){
		if (formFieldValues.id != null && formFieldValues.id != '') { // update the record
			this.saveFormDetails(this.lookupReference(this.getView().gridReference),
					this.currentForm, formFieldValues, true);
		} else { // new record saving
			this.saveFormDetails(this.lookupReference(this.getView().gridReference),
					this.currentForm, formFieldValues, false);
		}
		}
	}

});
