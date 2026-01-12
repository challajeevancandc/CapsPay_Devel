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
		if (this.currentForm.isValid()
            && this.isDeductionLimitValid(this.lookupReference('cmbDeductionClass'),
                this.lookupReference('nfMinAgeForCatchUp'), this.lookupReference('nfCatchUpLimit'),
                this.lookupReference('nfMinAgeForSuperCatchUp'), this.lookupReference('nfMaxAgeForSuperCatchUp'))) {
            // update the record
			if (formFieldValues.deductionLimitId != null && formFieldValues.deductionLimitId != '') {
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
			} else { // new record saving
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
			}
		}
	},

	isDeductionLimitValid : function(cmbDeductionClass, nfMinAgeForCatchUp, nfCatchUpLimit, nfMinAgeForSuperCatchUp, nfMaxAgeForSuperCatchUp) {
        var deductionClass = cmbDeductionClass.getRawValue(),
            minCatchUp = Number(nfMinAgeForCatchUp.getValue() || 0),
            minSuperCatchUp = Number(nfMinAgeForSuperCatchUp.getValue() || 0),
            maxSuperCatchUp = Number(nfMaxAgeForSuperCatchUp.getValue() || 0),
            is401K = (deductionClass === '401K');

        if (!is401K) {
            return true; // allow all zeros
        }

        if (minCatchUp < 50) { //Min Catch-Up ≥ 50
            Helper.showMessage(
                'Error',
                'Minimum Age For Catch-Up must be at least 50 for 401K deductions.',
                null,
                Ext.MessageBox.ERROR
            );
            nfMinAgeForCatchUp.focus();
            return false;
        }

        if (minSuperCatchUp < minCatchUp) { //Min Super ≥ Min Catch-Up
            Helper.showMessage(
                'Error',
                'Minimum Age For Super Catch-Up must be greater than or equal to Minimum Age For Catch-Up.',
                null,
                Ext.MessageBox.ERROR
            );
            nfMinAgeForSuperCatchUp.focus();
            return false;
        }

        if (maxSuperCatchUp > 0 && minSuperCatchUp > maxSuperCatchUp) { //Min Super ≤ Max Super
            Helper.showMessage(
                'Error',
                'Minimum Age For Super Catch-Up cannot exceed Maximum Age.',
                null,
                Ext.MessageBox.ERROR
            );
            nfMaxAgeForSuperCatchUp.focus();
            return false;
        }
        return true;
	}
});