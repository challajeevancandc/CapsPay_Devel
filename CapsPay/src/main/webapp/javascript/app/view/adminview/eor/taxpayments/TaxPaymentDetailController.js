/**
 *Eor - Tax Payment detail ViewController.
 *@author kshahu
 */

Ext.define('CapsPay.view.adminview.eor.taxpayments.TaxPaymentDetailController', {
	extend : 'Ext.app.ViewController',
	/*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.eor-taxpaymentdetail-viewctrl',
	
	// Saving/Updating the form
	onSaveBtnClick : function(btn) {
		this.currentForm = this.lookupReference('taxPaymentForm');
		var formFieldValues = this.currentForm.getValues();
		if(this.currentForm.isValid() && this.isTaxPaymentValid(this.lookupReference('cmbCheckType'),this.lookupReference('txtCheckNumber'))){
			if (formFieldValues.id != null && formFieldValues.id != '') { // update the record
				this.saveFormDetails(this
						.lookupReference('taxPaymentGrid'),
						this.currentForm, formFieldValues, true);
			} else { // new record saving
				this.saveFormDetails(this
						.lookupReference('taxPaymentGrid'),
						this.currentForm, formFieldValues, false);
			}
		}
	},
	
	isTaxPaymentValid : function(cmbCheckType, txtCheckNumber) {
		debugger;
		if(txtCheckNumber.getValue().length < 1 && cmbCheckType.getRawValue() != "EFT") {
			Helper.showMsg('Error','You must enter a Check Number before saving',null,Ext.MessageBox.ERROR);
			txtCheckNumber.focus();
			return false;
		}
		return true;
	},
	
	rdbtnYtd : function(checkbox, newValue, oldValue, eOpts) {
		if (newValue) {
			this.lookupReference('dtSettlementDate').disable();
			this.lookupReference('dtLiabilityDate').disable();
			this.lookupReference('cmbCheckType').disable();
//			this.lookupReference('cbIsSentToGl').disable();
			this.lookupReference('txtCheckNumber').disable();
			this.lookupReference('cmbBank').disable();
			this.lookupReference('nfAmount').disable();
			this.lookupReference('txtPaymentComment').disable();
			this.resetFormFields(this.lookupReference(this.getView().formReference));
		}
		else {
			this.lookupReference('dtSettlementDate').enable();
			this.lookupReference('dtLiabilityDate').enable();
			this.lookupReference('cmbCheckType').enable();
//			this.lookupReference('cbIsSentToGl').enable();
			this.lookupReference('txtCheckNumber').enable();
			this.lookupReference('cmbBank').enable();
			this.lookupReference('nfAmount').enable();
			this.lookupReference('txtPaymentComment').enable();
		}
	},
	
	cmbCheckTypeSelect : function(cmb, record, eOpts) {

		var cmbCheckType = cmb.getRawValue();
		
		if (cmbCheckType == 'EFT') {
			this.lookupReference('cbIsSentToGl').setValue(true);
		}
		else {
			this.lookupReference('cbIsSentToGl').setValue(false);
		}
		
	}
});
