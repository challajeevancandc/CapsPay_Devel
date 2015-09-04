/**
 * view controller of setup's SignatoryMaintenance detail view
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.setup.signatorymaintenance.SignatoryMaintenanceController', {
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh
	 * functionality on respective button click in current view
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.setup-signatorymaintenance-viewctrl',
	
	initViewModel:function(viewModel){
		var store=viewModel.getStore('setupSignatoryMaintenance');
		var eorCmb=Ext.ComponentQuery.query('#cmbHeaderEorListId')[0];
		if(eorCmb){
			store.getProxy().setExtraParams({'ideor' : eorCmb.getValue()});
			store.load();
		}
		
	},
	//overriding save functionality
	onSaveBtnClick : function(btn) {
		this.currentForm = this.lookupReference(this.getView().formReference);
		var eorCmb = Ext.ComponentQuery.query('#cmbHeaderEorListId')[0];
		var formFieldValues = this.currentForm.getValues();
		formFieldValues.ideor = eorCmb.getValue();
		//Mixin - function to save the form
		if(this.currentForm.isValid() && Validation.isValidZipCode(this.lookupReference('txtCountry'),this.lookupReference('txtState'),this.lookupReference('txtZip'))){
//		if(this.currentForm.isValid() && this.isValidZipCode(this.lookupReference('txtCountry'),this.lookupReference('txtZip'))){
		if (formFieldValues.id != null && formFieldValues.id != '') { // update the record
			this.saveFormDetails(this.lookupReference(this.getView().gridReference),
					this.currentForm, formFieldValues, true);
		} else { // new record saving
			this.saveFormDetails(this.lookupReference(this.getView().gridReference),
					this.currentForm, formFieldValues, false);
		}
		}
	}
	
//	isValidZipCode : function(txtCountry, txtZip) {
//		if(countryField.getValue() === "USA" && zipField.getValue().length < 5){
//			Helper.showMsg('Zip Error','Zip code should be atleast of 5 digits.',null,Ext.MessageBox.ERROR);
//			zipField.focus();
//			return false;
//		}
//		return true;
//	}
});
