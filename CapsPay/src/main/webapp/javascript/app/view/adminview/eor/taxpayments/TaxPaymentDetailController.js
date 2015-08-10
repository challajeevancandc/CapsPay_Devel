/**
 *Eor - Tax Payment detail ViewController.
 *@author kshahu
 */

Ext.define('CapsPay.view.adminview.eor.taxpayments.TaxPaymentDetailController', {
	extend : 'Ext.app.ViewController',
	/*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.eor-taxpaymentdetail-viewctrl',
	
	rdbtnYtd : function(checkbox, newValue, oldValue, eOpts) {
		if (newValue) {
			this.lookupReference('rfSettlementDate').disable();
			this.lookupReference('rfLiabilityDate').disable();
			this.lookupReference('rfCheckType').disable();
//			this.lookupReference('rfIsSentToGl').disable();
			this.lookupReference('rfCheckNumber').disable();
			this.lookupReference('rfBank').disable();
			this.lookupReference('rfAmount').disable();
			this.lookupReference('rfPaymentComment').disable();
			this.resetFormFields(this.lookupReference(this.getView().formReference));
		}
		else {
			this.lookupReference('rfSettlementDate').enable();
			this.lookupReference('rfLiabilityDate').enable();
			this.lookupReference('rfCheckType').enable();
//			this.lookupReference('rfIsSentToGl').enable();
			this.lookupReference('rfCheckNumber').enable();
			this.lookupReference('rfBank').enable();
			this.lookupReference('rfAmount').enable();
			this.lookupReference('rfPaymentComment').enable();
		}
	},
	
	cmbCheckTypeSelect : function(cmb, record, eOpts) {

		var cmbCheckType = cmb.getValue();
		
		if (cmbCheckType == 'EFT') {
			this.lookupReference('rfIsSentToGl').setValue(true);
		}
		else {
			this.lookupReference('rfIsSentToGl').setValue(false);
		}
		
	}
});
