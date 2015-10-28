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
		this.currentForm = this.lookupReference('benefitGroupform');
		this.currentGrid = this.lookupReference('benefitGroupGrid');
		var formFieldValues = this.currentForm.getValues();
		//Mixin - function to save the form
		if(this.currentForm.isValid() && Validation.isValidZipCode(this.lookupReference('cmbCountry'),this.lookupReference('cmbState'),this.lookupReference('txtZip'))){
		if (formFieldValues.benefitGroupId != null && formFieldValues.benefitGroupId != '') { // update the record
			this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
		} else { // new record saving
			this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
		}
		}
	}

});
