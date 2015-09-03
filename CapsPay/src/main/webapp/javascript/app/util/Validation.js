/**
 * Put all Validation into this file
 * 
 * @author svangara
 */

Ext.define('CapsPay.util.Validation', {
	singleton : true,
	alternateClassName : 'Validation',
	constructor : function() {
		// override to add red asterisk symbol to indicate
		// required field
		Ext.apply(Ext.form.VTypes, {
			'name' : function() {
//				var re = /^\d{3}-\d{2}-\d{4}$/;
				var re = /^\s*[a-zA-Z._\s]+\s*$/;
				return function(v) {
					return re.test(v);
				};
			}(),
			'txtlastName' : 'Last Name may only have characters A-Z , \"-\" , \" ` \" and \",\"',
			
			daterange: function(val, field) {
	            var date = field.parseDate(val);

	            if (!date) {
	                return false;
	            }
	            if (field.startDateField && (!this.dateRangeMax || (date.getTime() != this.dateRangeMax.getTime()))) {
	                var start = field.up('form').down('#' + field.startDateField);
	                start.setMaxValue(date);
	                start.validate();
	                this.dateRangeMax = date;
	            }
	            else if (field.endDateField && (!this.dateRangeMin || (date.getTime() != this.dateRangeMin.getTime()))) {
	                var end = field.up('form').down('#' + field.endDateField);
	                end.setMinValue(date);
	                end.validate();
	                this.dateRangeMin = date;
	            }
	            /*
	             * Always return true since we're only using this vtype to set the
	             * min/max allowed values (these are tested for after the vtype test)
	             */
	            return true;
	        },

	        daterangeText: 'Start date must be less than end date',
		});
		
		// End
	},
	
	isValidZipCode : function(countryField,stateField,zipField){
		var regExp1 = /^\d{5}$/;
		var regExp2 = /^\d{5}-\d{4}$/;
		//Require a valid State if the country is either US or CA.
		if((countryField.getValue().indexOf('US') != -1 || countryField.getValue().indexOf('CA') != -1) && stateField.getValue().trim().length == 0){
			Helper.showMsg('State Error','State must not be blank if the country is either USA or Canada.',null,Ext.MessageBox.ERROR);
			stateField.focus();
			return false;
		}
		if(countryField.getValue().indexOf('US') != -1 && zipField.getValue().length < 5){
			Helper.showMsg('Zip Error','Zip code should be atleast of 5 digits.',null,Ext.MessageBox.ERROR);
			zipField.focus();
			return false;
		}
		//Require a valid ZIP if the country is US
		if(countryField.getValue().indexOf('US') != -1 && !(regExp1.test(zipField.getValue().trim()) || regExp2.test(zipField.getValue().trim()))){
			Helper.showMsg('Zip Error','Zip is not valid for a '+countryField.getRawValue()+' address.',null,Ext.MessageBox.ERROR);
			zipField.focus();
			return false;
		}
		else if((countryField.getValue().indexOf('CA') != -1 || countryField.getValue().indexOf('GB') != -1) && zipField.getValue().trim().length == 0){
			Helper.showMsg('Zip Error','Zip must not be blank.',null,Ext.MessageBox.ERROR);
			zipField.focus();
			return false;
		}
		return true;
		
	}
	
});