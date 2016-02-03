/**
 *Eor - Tax Payment detail ViewController.
 *@author kshahu
 */

Ext.define('CapsPay.view.adminview.eor.taxpayments.TaxPaymentController', {
	extend : 'Ext.app.ViewController',
	/*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.eor-taxpayment-viewctrl',
	
	populateTaxPayment : function(cmb, rec, eOpts) {
		// load ot premium multipliers  list based upon ot based on (hours)
		var store = this.getStore('taxPaymentList');
		var bankAccountStore = this.getStore('bankAccountComboList');
		var taxQuarter = null;
		var cmbUSState = this.lookupReference('cmbUSState').getValue();
		var taxYearCmb = this.lookupReference('taxYearCmb');
		
		var ytdCalculation = this.lookupReference('ytdCalculation');
		var firstQtr = this.lookupReference('firstQtr');
		var secondQtr = this.lookupReference('secondQtr');
		var thirdQtr = this.lookupReference('thirdQtr');
		var fourthQtr = this.lookupReference('fourthQtr');
		
		if (ytdCalculation.getValue() == true) {
			taxQuarter = 5;
			this.lookupReference('dspPaymentYearMonth').setValue(taxYearCmb.getValue()+'12');
		} 
		else if (firstQtr.getValue() != false) {
			taxQuarter = 1;
			this.lookupReference('dspPaymentYearMonth').setValue(taxYearCmb.getValue()+'03');
		}
		else if (secondQtr.getValue() != false) {
			taxQuarter = 2;
			this.lookupReference('dspPaymentYearMonth').setValue(taxYearCmb.getValue()+'06');
		}
		else if (thirdQtr.getValue() != false) {
			taxQuarter = 3;
			this.lookupReference('dspPaymentYearMonth').setValue(taxYearCmb.getValue()+'09');
		}
		else if (fourthQtr.getValue() != false) {
			taxQuarter = 4;
			this.lookupReference('dspPaymentYearMonth').setValue(taxYearCmb.getValue()+'12');
		}
		
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		
		if (eorCmb.getValue()) {
			bankAccountStore.getProxy().setExtraParams({
				'eorId' : eorCmb.getValue()
			});
			bankAccountStore.load();
		}
		
		if (cmbUSState) {
			store.getProxy().setExtraParams({
				'eorId' : eorCmb.getValue(),
				'state' : cmbUSState,
				'taxYear' : taxYearCmb.getValue(),
				'taxQuarter' : taxQuarter
			});
			store.load();
		}
		
		if (ytdCalculation.getValue() != false) {
			this.lookupReference('dtSettlementDate').disable();
			this.lookupReference('dtLiabilityDate').disable();
			this.lookupReference('cmbCheckType').disable();
//			this.lookupReference('cbIsSentToGl').disable();
			this.lookupReference('txtCheckNumber').disable();
			this.lookupReference('cmbBank').disable();
			this.lookupReference('nfAmount').disable();
			this.lookupReference('txtPaymentComment').disable();
			this.resetFormFields(this.lookupReference(this.getView().formReference));
			this.lookupReference('dspPaymentYearMonth').setValue(taxYearCmb.getValue()+'12');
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
	// Saving/Updating the form
	onSaveBtnClick : function(btn) {
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		this.currentForm = this.lookupReference('taxPaymentForm');
		this.currentGrid = this.lookupReference('taxPaymentGrid');
		var formFieldValues = this.currentForm.getValues();
		formFieldValues.eorId = eorCmb.getValue();
		if(this.currentForm.isValid() && this.isTaxPaymentValid(this.lookupReference('cmbCheckType'),this.lookupReference('txtCheckNumber'))){
			if (formFieldValues.taxPaymentId != null && formFieldValues.taxPaymentId != '') { // update the record
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
			} else { // new record saving
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
			}
		}
	},
	
	isTaxPaymentValid : function(cmbCheckType, txtCheckNumber) {
		if(txtCheckNumber.getValue().length < 1 && cmbCheckType.getRawValue() != "EFT") {
			Helper.showMessage('Error','You must enter a Check Number before saving',null,Ext.MessageBox.ERROR);
			txtCheckNumber.focus();
			return false;
		}
		return true;
	},
	
//	populateTaxPayment : function(checkbox, newValue, oldValue, eOpts) {
//		if (newValue) {
//			this.lookupReference('dtSettlementDate').disable();
//			this.lookupReference('dtLiabilityDate').disable();
//			this.lookupReference('cmbCheckType').disable();
////			this.lookupReference('cbIsSentToGl').disable();
//			this.lookupReference('txtCheckNumber').disable();
//			this.lookupReference('cmbBank').disable();
//			this.lookupReference('nfAmount').disable();
//			this.lookupReference('txtPaymentComment').disable();
//			this.resetFormFields(this.lookupReference(this.getView().formReference));
//		}
//		else {
//			this.lookupReference('dtSettlementDate').enable();
//			this.lookupReference('dtLiabilityDate').enable();
//			this.lookupReference('cmbCheckType').enable();
////			this.lookupReference('cbIsSentToGl').enable();
//			this.lookupReference('txtCheckNumber').enable();
//			this.lookupReference('cmbBank').enable();
//			this.lookupReference('nfAmount').enable();
//			this.lookupReference('txtPaymentComment').enable();
//		}
//	},
	
	cmbCheckTypeSelect : function(cmb, record, eOpts) {

		var cmbCheckType = cmb.getRawValue();
		
		if (cmbCheckType == 'EFT') {
			this.lookupReference('cbIsSentToGl').setValue(true);
			this.lookupReference('txtCheckNumber').disable();
			this.lookupReference('txtCheckNumber').setValue('AUTO');
		} else {
			this.lookupReference('cbIsSentToGl').setValue(false);
			this.lookupReference('txtCheckNumber').enable();
			this.lookupReference('txtCheckNumber').setValue('');
		}
		
	}
	
});
