/**
 * Admin's setup - Deduction Limit detail view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.deductionlimits.DeductionLimitController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.setup-deductionlimit-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on respective button click
	 */
	mixins : ['CapsPay.util.CommonToolbarFunction'],

	// Saving/Updating the form
	onSaveBtnClick : function(btn) {
		this.currentForm = this.lookupReference('deductionLimitForm');
		this.currentGrid = this.lookupReference('deductionLimitGrid');
		var formFieldValues = this.currentForm.getValues();
		formFieldValues.description = this.lookupReference('cmbDeductionClass').getRawValue();
		if (this.currentForm.isValid() && this.isDeductionLimitValid(this.lookupReference('cmbDeductionClass'), this.lookupReference('nfMinAgeForCatchUp'), this.lookupReference('nfCatchUpLimit'))) {
            // Custom validation for Super Catch Up Ages
            var minAgeField = this.lookupReference('nfMinAgeForSuperCatchUp');
            var maxAgeField = this.lookupReference('nfMaxAgeForSuperCatchUp');
            if (minAgeField.getValue() === 0 && maxAgeField.getValue() > 0) {
                Helper.showMessage('Age Catch Up Error', 'Min Age For Super Catch Up must be entered when Max Age For Super Catch Up is provided', null, Ext.MessageBox.ERROR);
                return;
            }
            if (maxAgeField.getValue() > 0 && (minAgeField.getValue() > maxAgeField.getValue())) {
                Helper.showMessage('Age Catch Up Error', 'Min Age For Super Catch Up must be less than or equal to Max Age For Super Catch Up', null, Ext.MessageBox.ERROR);
                return;
            }
            // update the record
			if (formFieldValues.deductionLimitId != null && formFieldValues.deductionLimitId != '') {
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
			} else { // new record saving
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
			}
		}
	},

	isDeductionLimitValid : function(cmbDeductionClass, nfMinAgeForCatchUp, nfCatchUpLimit) {
		if (cmbDeductionClass.getRawValue() === '401K') {
			if (nfMinAgeForCatchUp.getValue() == null || nfMinAgeForCatchUp.getValue() == 0) {
				Helper.showMessage('Error', 'You must enter a non-zero Min Age For Catch Up before saving a 401K deduction class', null, Ext.MessageBox.ERROR);
				nfMinAgeForCatchUp.focus();
				return false;
			}
			/*we won't be using Catch Up Limit field for 401k deduction class starting 1/1/24
			if (nfCatchUpLimit.getValue() == null || nfCatchUpLimit.getValue() == 0) {
				Helper.showMessage('Error', 'You must enter a non-zero Catch Up Limit before saving a 401K deduction class', null, Ext.MessageBox.ERROR);
				nfCatchUpLimit.focus();
				return false;
			}*/
		}
		return true;
	}
});
