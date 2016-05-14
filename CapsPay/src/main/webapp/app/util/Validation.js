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
				var re = /^\s*[a-zA-Z.-\s]+\s*$/;
				return function(v) {
					return re.test(v);
				};
			}(),
			'txtlastName' : 'Last Name may only have characters A-Z , \"-\" , \" ` \" and \",\"',
			 
			'spaceNotAllowed' : function() {
				var re = /^[-_a-zA-Z0-9.,!@#$%&()_{}]+(\s+[-_a-zA-Z0-9!@#$%&+//,()_{}]+)*$/;
				return function(v) {
					return re.test(v);
				};
			}(),
			'spaceNotAllowedText' : 'First letter could not be space',
			
			'password' : function() {
				var re = /((?=.*\d)(?=.*[A-Z])(?=.*[a-z])(?=.*\W).{8,16})/; 
				return function(v) {
					return re.test(v);
				};
			}(),
			'passwordText' : 'New Password must contain atleast 1 Lowercase/Uppercase letter, 1 number and 1 special character',
			
			'number' : function() {
				var re = /^[0-9]*$/;
				return function(v) {
					return re.test(v);
				};
			}(),
			'numberAllowedText' : 'Allow only number',
			
			matchPassword: function(val, field) {
	            if (field.initialPassField) {
	                var pwd = field.up('form').down('#' + field.initialPassField);
	                return (val == pwd.getValue());
	            }
	            return true;
	        },

	        matchPasswordText: 'Passwords do not match',
	        
	        'jobNumber' : function() {
				var re = /^[a-z\\sA-Z0-9_&;.:'\\\\-]*$/;
				return function(v) {
					return re.test(v);
				};
			}(),
			'jobNumberText' : 'Job number can have alpha numeric and symbols - _ & / \\; .: only ',
			
			// number Only vtype validation function
		    numberOnly : function(val, field) {
		    	var regExp = /^\.?\d+$/;
		        return regExp.test(val);
		    },
		    numberText : 'Numbers Only',
		    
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

	        daterangeText: 'Start date must be less than end date'
		});
		
		// End
		
		/*// Function to format a SSN
		Ext.apply(Ext.util.Format, {
		    ssn: function (value) {
		        var ssn = value.replace(/\./g, '').replace(/-/g, '').replace(/[^0-9]/g, '');

		       if (ssn != '' ) {          
		            if (ssn.length== 3) {
		             return ssn.substr(0, 3) + '-' ;
		            } else if(ssn.length == 5) {
		             return ssn.substr(0, 3) + '-' + ssn.substr(3, 2) + '-' ;
		            } else if(ssn.length== 9) {
		                  return ssn.substr(0, 3) + '-' + ssn.substr(3, 2) + '-'+ ssn.substr(5, 4) ;
		            } else {
		                  return value;
		            }
		        } else {
		            return value;
		        }  
		    }
		});

		Ext.namespace('Ext.ux.plugin');

		// Plugin to format a SSN on keypress change
		Ext.ux.plugin.FormatSSN = Ext.extend(Ext.form.TextField, {
		    init: function (c) {
		       c.on('keypress', this.onKeyPress, this);
		    },
		    onKeyPress: function (c) {
		        c.setValue(Ext.util.Format.ssn(c.getValue()));
		    }
		});*/
	},
	
	isValidZipCode : function(countryField,stateField,zipField){
		var regExp1 = /^\d{5}$/;
		var regExp2 = /^\d{5}-\d{4}$/;
		var countryValue = countryField.getValue() == null ? '' : countryField.getValue().toString(); 
		var stateValue = stateField.getValue() == null ? '': stateField.getValue().toString();
		var zipValue = zipField.getValue() == null ? '': zipField.getValue().toString();
		
		//Require a valid State if the country is either US or CA.
		if((countryValue == 'US' || countryValue == 'USA' || countryValue == 'CA') && stateValue.trim().length == 0){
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
		if((countryValue == 'US' || countryValue == 'USA') && !(regExp1.test(zipValue.trim()) || regExp2.test(zipValue.trim()))){
			Helper.showMessage('Zip Error','Zip is not valid for a '+countryField.getRawValue()+' address.',null,Ext.MessageBox.ERROR);
			zipField.focus();
			return false;
		}
		else if((countryValue == 'CA'|| countryValue == 'GB') && zipValue.trim().length == 0){
			Helper.showMessage('Zip Error','Zip must not be blank.',null,Ext.MessageBox.ERROR);
			zipField.focus();
			return false;
		}
		return true;
		
	}
	
	/*isValidZipCode : function(countryField,stateField,zipField){
		var regExp1 = /^\d{5}$/;
		var regExp2 = /^\d{5}-\d{4}$/;
		var countryValue = countryField.getValue() == null ? '' : countryField.getValue().toString(); 
		var stateValue = stateField.getValue() == null ? '': stateField.getValue().toString();
		var zipValue = zipField.getValue() == null ? '': zipField.getValue().toString();
		
		//Require a valid State if the country is either US or CA.
		if((countryValue.indexOf('US') != -1 || countryValue.indexOf('CA') != -1) && stateValue.trim().length == 0){
			Helper.showMessage('State Error','State must not be blank if the country is either USA or Canada.',null,Ext.MessageBox.ERROR);
			stateField.focus();
			return false;
		}
		if((countryValue.indexOf('US') != -1 || countryValue.indexOf('USA') != -1) && zipValue.trim().length < 5){
			Helper.showMessage('Zip Error','Zip code should be atleast of 5 digits.',null,Ext.MessageBox.ERROR);
			zipField.focus();
			return false;
		}
		//Require a valid ZIP if the country is US
		if(countryValue.indexOf('US') != -1 && !(regExp1.test(zipValue.trim()) || regExp2.test(zipValue.trim()))){
			Helper.showMessage('Zip Error','Zip is not valid for a '+countryField.getRawValue()+' address.',null,Ext.MessageBox.ERROR);
			zipField.focus();
			return false;
		}
		else if((countryValue.indexOf('CA') != -1 || countryValue.indexOf('GB') != -1) && zipValue.trim().length == 0){
			Helper.showMessage('Zip Error','Zip must not be blank.',null,Ext.MessageBox.ERROR);
			zipField.focus();
			return false;
		}
		return true;
		
	}*/
	
});