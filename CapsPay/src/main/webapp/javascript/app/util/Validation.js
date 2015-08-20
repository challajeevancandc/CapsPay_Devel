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
	}
});