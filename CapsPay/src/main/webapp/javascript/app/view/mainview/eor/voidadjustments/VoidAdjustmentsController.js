/**
 * Eor - Void / Adjustments ViewController.
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.voidadjustments.VoidAdjustmentsController',
{
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh
	 * functionality on respective button click
	 */
//	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.eor-voidadjustments-viewctrl',

	requires : [ 'CapsPay.view.mainview.eor.voidadjustments.EorEmployeeSearchWin' ],

	onClearSearchBtnClick : function(btn) {
		debugger;
		//reset the North region form
		this.lookupReference('northVoidAdjustmentForm').reset();
		//reset the South region form
		this.lookupReference('southVoidAdjustmentsForm').reset();
	},
	
	onsSearchBtnClick : function(btn) {
		Ext.Msg.alert('Void/Adjustment Search Error',
						'At least one search parameter must be submitted.');
	},
	
	onEorEmployeeBtnClick : function(btn) {
		var empSearchComboStore = this
				.getStore('empSearchComboList');
		debugger;
		// open Eor Employee search window
		Ext.create('CapsPay.view.mainview.eor.voidadjustments.EorEmployeeSearchWin',
						{
							staticStoreData : empSearchComboStore
						});
	},

	onAdjustmentTypeComboSelect : function(cmb, record, eOpts) {

		var adjustmentType = cmb.getValue();
		var cbBilling = this.lookupReference('cbBilling');
		var cbOrigFedStateW4 = this
				.lookupReference('cbOrigFedStateW4');
		var cbEOR = this.lookupReference('cbEOR');
		var cbRefundOrigFees = this
				.lookupReference('cbRefundOrigFees');
		var cbOrigResidentAddress = this
				.lookupReference('cbOrigResidentAddress');
		var rdVoidCheck = this.lookupReference('rdVoidCheck');
		var rdCheckCashedCorrect = this
				.lookupReference('rdCheckCashedCorrect');
		var rdCheckCashedWrong = this
				.lookupReference('rdCheckCashedWrong');
		var targetSSNAllowed = this
				.lookupReference('targetSSNAllowed');
		var cbReduceSwtToAvoidRecoup = this
				.lookupReference('cbReduceSwtToAvoidRecoup');
		var cbReduceFwtToAvoidRecoup = this
				.lookupReference('cbReduceFwtToAvoidRecoup');
		var cbNetRequired = this
				.lookupReference('cbNetRequired');
		var dspBlank = this.lookupReference('dspBlank');
		var cmbAdjustmentBatch = this
				.lookupReference('cmbAdjustmentBatch');
		var dspAdjustmentBatch = this
				.lookupReference('dspAdjustmentBatch');

		if (adjustmentType == 'CUSTOMER_VOID'
				|| adjustmentType == 'CREDIT_DEBIT'
				|| adjustmentType == 'REISSUE_CHECK'
				|| adjustmentType == 'WRONG_EMPLOYEE') {
			cmbAdjustmentBatch.show();
			dspAdjustmentBatch.hide();
			targetSSNAllowed.hide();
		}

		if (adjustmentType == 'CUSTOMER_VOID') {
			cbBilling.disable();
			cbBilling.setValue(true);

			cbOrigFedStateW4.enable();
			cbOrigFedStateW4.setValue(true);

			cbEOR.disable();
			cbEOR.setValue(true);

			cbRefundOrigFees.disable();
			cbRefundOrigFees.setValue(true);

			cbOrigResidentAddress.enable();
			cbOrigResidentAddress.setValue(true);

			rdVoidCheck.enable();
			rdVoidCheck.setValue(true);
			rdCheckCashedCorrect.enable();
			rdCheckCashedCorrect.setValue(false);
			rdCheckCashedWrong.setValue(false);
			rdCheckCashedWrong.hide();
			
			cbReduceFwtToAvoidRecoup.enable();
			cbReduceFwtToAvoidRecoup.setValue(true);
			cbReduceSwtToAvoidRecoup.enable();
			cbReduceSwtToAvoidRecoup.setValue(true);

		} else if (adjustmentType == 'CREDIT_DEBIT') {
			cbBilling.enable();
			cbBilling.setValue(true);

			cbOrigFedStateW4.enable();
			cbOrigFedStateW4.setValue(true);

			cbEOR.enable();
			cbEOR.setValue(true);

			cbRefundOrigFees.enable();
			cbRefundOrigFees.setValue(true);

			cbOrigResidentAddress.enable();
			cbOrigResidentAddress.setValue(true);

			rdVoidCheck.enable();
			rdVoidCheck.setValue(false);
			rdCheckCashedCorrect.enable();
			rdCheckCashedCorrect.setValue(true);
			rdCheckCashedWrong.setValue(false);
			rdCheckCashedWrong.hide();
			
			cbReduceFwtToAvoidRecoup.enable();
			cbReduceFwtToAvoidRecoup.setValue(true);
			cbReduceSwtToAvoidRecoup.enable();
			cbReduceSwtToAvoidRecoup.setValue(true);

		} else if (adjustmentType == 'REISSUE_CHECK') {
			cbBilling.disable();
			cbBilling.setValue(false);

			cbOrigFedStateW4.enable();
			cbOrigFedStateW4.setValue(false);

			cbEOR.disable();
			cbEOR.setValue(false);

			cbRefundOrigFees.disable();
			cbRefundOrigFees.setValue(false);

			cbOrigResidentAddress.enable();
			cbOrigResidentAddress.setValue(false);

			rdVoidCheck.disable();
			rdVoidCheck.setValue(true);
			rdCheckCashedCorrect.disable();
			rdCheckCashedCorrect.setValue(false);
			rdCheckCashedWrong.setValue(false);
			rdCheckCashedWrong.hide();
			
			cbReduceFwtToAvoidRecoup.enable();
			cbReduceFwtToAvoidRecoup.setValue(true);
			cbReduceSwtToAvoidRecoup.enable();
			cbReduceSwtToAvoidRecoup.setValue(true);

		} else if (adjustmentType == 'WRONG_EMPLOYEE') {
			cbBilling.enable();
			cbBilling.setValue(true);

			cbOrigFedStateW4.enable();
			cbOrigFedStateW4.setValue(true);

			cbEOR.enable();
			cbEOR.setValue(true);

			cbRefundOrigFees.enable();
			cbRefundOrigFees.setValue(true);

			cbOrigResidentAddress.enable();
			cbOrigResidentAddress.setValue(true);

			rdVoidCheck.enable();
			rdVoidCheck.setValue(false);
			rdCheckCashedCorrect.enable();
			rdCheckCashedCorrect.setValue(true);
			rdCheckCashedWrong.setValue(false);
			rdCheckCashedWrong.show();
			targetSSNAllowed.show();

			cbReduceFwtToAvoidRecoup.disable();
			cbReduceFwtToAvoidRecoup.setValue(false);
			cbReduceSwtToAvoidRecoup.disable();
			cbReduceSwtToAvoidRecoup.setValue(false);
			
		} else if (adjustmentType == 'WAGE_MOVE') {
			cbBilling.disable();
			cbBilling.setValue(false);

			cbOrigFedStateW4.disable();
			cbOrigFedStateW4.setValue(false);

			cbEOR.disable();
			cbEOR.setValue(true);

			cbRefundOrigFees.disable();
			cbRefundOrigFees.setValue(false);

			cbOrigResidentAddress.disable();
			cbOrigResidentAddress.setValue(false);

			rdVoidCheck.disable();
			rdVoidCheck.setValue(false);
			rdCheckCashedCorrect.disable();
			rdCheckCashedCorrect.setValue(true);
			rdCheckCashedWrong.setValue(false);
			rdCheckCashedWrong.hide();
			cbNetRequired.hide();
			dspBlank.show();
			targetSSNAllowed.show();

			cbReduceFwtToAvoidRecoup.enable();
			cbReduceFwtToAvoidRecoup.setValue(true);
			cbReduceSwtToAvoidRecoup.enable();
			cbReduceSwtToAvoidRecoup.setValue(true);

			cmbAdjustmentBatch.hide();
			dspAdjustmentBatch.show();
		}

	}

});
