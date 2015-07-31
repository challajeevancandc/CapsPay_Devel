/**
 * Put all Validation into this file
 * 
 * @author svangara
 */

Ext.define('CapsPay.util.Validation', {
	singleton : true,
	constructor : function() {
		// override to add red asterisk symbol to indicate
		// required field
		Ext.apply(Ext.form.VTypes, {
			'ssn' : function() {
				var re = /^\d{3}-\d{2}-\d{4}$/;
				return function(v) {
					return re.test(v);
				};
			}(),
			'ssnText' : 'The SSN format is wrong, e.g., 123-45-6789'
		});
		// Function to format a SSN
		Ext.apply(Ext.util.Format, {
		    ssn: function (value) {
		        var ssn = value.replace(/\./g, '').replace(/-/g, '').replace(/[^0-9]/g, '');


		        if (ssn != '' && ssn.length == 9) {
		            return ssn.substr(0, 3) + '-' + ssn.substr(3, 2) + '-' + ssn.substr(5, 4);
		        } else {
		            return value;
		        }
		    }
		});


		Ext.namespace('Ext.ux.plugin');


		// Plugin to format a SSN on value change
		Ext.ux.plugin.FormatSSN = Ext.extend(Ext.form.TextField, {
		    init: function (c) {
		        c.on('change', this.onChange, this);
		    },
		    onChange: function (c) {
		        c.setValue(Ext.util.Format.ssn(c.getValue()));
		    }
		});
		// End
	}
});