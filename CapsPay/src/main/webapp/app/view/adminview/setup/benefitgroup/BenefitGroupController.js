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
		if(this.currentForm.isValid() && this.isValidZipCode(this.lookupReference('cmbCountry'),this.lookupReference('cmbState'),this.lookupReference('txtZip'))){
		if (formFieldValues.benefitGroupId != null && formFieldValues.benefitGroupId != '') { // update the record
			this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
		} else { // new record saving
			this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
		}
		}
	},
	
	isValidZipCode : function(countryField, stateField, zipField){
		var regExp1 = /^\d{5}$/;
		var regExp2 = /^\d{5}-\d{4}$/;
		var countryValue = countryField.getValue() == null ? '' : countryField.getValue().toString(); 
		var stateValue = stateField.getValue() == null ? '': stateField.getValue().toString();
		var zipValue = zipField.getValue() == null ? '': zipField.getValue().toString();
		var addressField = this.lookupReference('address1Field');
		var cityField = this.lookupReference('cityField');
		
		if(!Ext.isEmpty(addressField.getValue()) || !Ext.isEmpty(cityField.getValue()) ||!Ext.isEmpty(countryValue)){
			if(Ext.isEmpty(addressField.getValue())){
				Helper.showMessage('Error','You must enter Address1.',null,Ext.MessageBox.ERROR);
				addressField.focus();
				return false;
			}
			
			if(Ext.isEmpty(cityField.getValue())){
				Helper.showMessage('Error','You must enter a city.',null,Ext.MessageBox.ERROR);
				cityField.focus();
				return false;
			}
			
			//Require a valid State if the country is either US or CA.
			if((countryValue == 'US' || countryValue == 'CA') && stateValue.trim().length == 0){
				Helper.showMessage('State Error','State must not be blank if the country is either USA or Canada.',null,Ext.MessageBox.ERROR);
				stateField.focus();
				return false;
			}
			if((countryValue == 'US' || countryValue == 'USA') && zipValue.trim().length < 5){
				Helper.showMessage('Zip Error','Zip code should be atleast of 5 digits.',null,Ext.MessageBox.ERROR);
				zipField.focus();
				return false;
			}
			//Require a valid ZIP if the country is US
			if(countryValue == 'US' && !(regExp1.test(zipValue.trim()) || regExp2.test(zipValue.trim()))){
				Helper.showMessage('Zip Error','Zip is not valid for a '+countryField.getRawValue()+' address.',null,Ext.MessageBox.ERROR);
				zipField.focus();
				return false;
			}
			else if((countryValue == 'CA'|| countryValue == 'GB') && zipValue.trim().length == 0){
				Helper.showMessage('Zip Error','Zip must not be blank.',null,Ext.MessageBox.ERROR);
				zipField.focus();
				return false;
			}
			
		}
		
		return true;
		
	}

});
