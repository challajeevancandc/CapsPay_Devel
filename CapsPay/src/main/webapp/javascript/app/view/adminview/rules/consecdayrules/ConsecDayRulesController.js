/**
 * ConsecDayRules view controller
 * 
 * @author svangara
 */
Ext.define('CapsPay.view.adminview.rules.consecdayrules.ConsecDayRulesController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.rules-consecdayrules-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	
	isWorkChecked : function(checkbox, newValue, oldValue, eOpts) {
		if (newValue) {
//			this.resetFormFields(this.lookupReference('refdayof1stwk'));
//			this.lookupReference('refdayof1stwk').removeAll();
			
			this.lookupReference('cbCountsToConsec1').setValue(true);
			this.lookupReference('cbCountsToConsec2').setValue(false);
			this.lookupReference('cbCountsToConsec3').setValue(false);
			this.lookupReference('cbCountsToConsec4').setValue(false);
			
			this.lookupReference('cbCountsToWorkweek1').setValue(true);
			this.lookupReference('cbCountsToWorkweek2').setValue(false);
			this.lookupReference('cbCountsToWorkweek3').setValue(false);
			this.lookupReference('cbCountsToWorkweek4').setValue(false);
			
			this.lookupReference('cbCountsTo2ConsecIdle1').setValue(false);
			this.lookupReference('cbCountsTo2ConsecIdle2').setValue(false);
			this.lookupReference('cbCountsTo2ConsecIdle3').setValue(false);
			this.lookupReference('cbCountsTo2ConsecIdle4').setValue(false);
			
			this.lookupReference('cbIncludeInWklyOtTotal1').setValue(true);
			this.lookupReference('cbIncludeInWklyOtTotal2').setValue(false);
			this.lookupReference('cbIncludeInWklyOtTotal3').setValue(false);
			this.lookupReference('cbIncludeInWklyOtTotal4').setValue(false);
			
			this.lookupReference('cbincludeDayInWklyGuar1').setValue(true);
			this.lookupReference('cbincludeDayInWklyGuar2').setValue(false);
			this.lookupReference('cbincludeDayInWklyGuar3').setValue(false);
			this.lookupReference('cbincludeDayInWklyGuar4').setValue(false);
			
			this.lookupReference('cbPayBandName1').setValue("");
			this.lookupReference('cbPayBandName2').setValue("");
			this.lookupReference('cbPayBandName3').setValue("");
			this.lookupReference('cbPayBandName4').setValue("");
			
			this.lookupReference('cbPayCode1').setValue("");
			this.lookupReference('cbPayCode2').setValue("");
			this.lookupReference('cbPayCode3').setValue("");
			this.lookupReference('cbPayCode4').setValue("");
			
			this.lookupReference('cbPayRateSrc1').setValue("");
			this.lookupReference('cbPayRateSrc2').setValue("");
			this.lookupReference('cbPayRateSrc3').setValue("");
			this.lookupReference('cbPayRateSrc4').setValue("");
			
			this.lookupReference('cbPayHours1').setValue("");
			this.lookupReference('cbPayHours2').setValue("");
			this.lookupReference('cbPayHours3').setValue("");
			this.lookupReference('cbPayHours4').setValue("");
			
			this.lookupReference('cbOTPremium1').setValue("");
			this.lookupReference('cbOTPremium2').setValue("");
			this.lookupReference('cbOTPremium3').setValue("");
			this.lookupReference('cbOTPremium4').setValue("");
		} 
		else {
			this.lookupReference('cbCountsToConsec1').setValue(false);
			this.lookupReference('cbCountsToWorkweek1').setValue(false);
			this.lookupReference('cbIncludeInWklyOtTotal1').setValue(false);
			this.lookupReference('cbincludeDayInWklyGuar1').setValue(false);
		}

	},
});
