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
		var me = this;
		// load ot premium multipliers  list based upon ot based on (hours)
		var store = me.getStore('taxPaymentList');
		var bankAccountStore = me.getStore('bankAccountComboList');
		var taxQuarter = null;
		var cmbUSState = me.lookupReference('cmbUSState').getValue();
		var taxYearCmb = me.lookupReference('taxYearCmb');
		
		var ytdCalculation = me.lookupReference('ytdCalculation');
		var firstQtr = me.lookupReference('firstQtr');
		var secondQtr = me.lookupReference('secondQtr');
		var thirdQtr = me.lookupReference('thirdQtr');
		var fourthQtr = me.lookupReference('fourthQtr');
		
		if (ytdCalculation.getValue() == true) {
			taxQuarter = 5;
			me.lookupReference('dspPaymentYearMonth').setValue(taxYearCmb.getValue()+'12');
		} 
		else if (firstQtr.getValue() != false) {
			taxQuarter = 1;
			me.lookupReference('dspPaymentYearMonth').setValue(taxYearCmb.getValue()+'03');
		}
		else if (secondQtr.getValue() != false) {
			taxQuarter = 2;
			me.lookupReference('dspPaymentYearMonth').setValue(taxYearCmb.getValue()+'06');
		}
		else if (thirdQtr.getValue() != false) {
			taxQuarter = 3;
			me.lookupReference('dspPaymentYearMonth').setValue(taxYearCmb.getValue()+'09');
		}
		else if (fourthQtr.getValue() != false) {
			taxQuarter = 4;
			me.lookupReference('dspPaymentYearMonth').setValue(taxYearCmb.getValue()+'12');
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
			me.lookupReference('dtSettlementDate').disable();
			me.lookupReference('dtLiabilityDate').disable();
			me.lookupReference('cmbCheckType').disable();
//			me.lookupReference('cbIsSentToGl').disable();
			me.lookupReference('txtCheckNumber').disable();
			me.lookupReference('cmbBank').disable();
			me.lookupReference('nfAmount').disable();
			me.lookupReference('txtPaymentComment').disable();
			me.resetFormFields(me.lookupReference('taxPaymentForm'));
			me.lookupReference('dspPaymentYearMonth').setValue(taxYearCmb.getValue()+'12');
		}
		else {
			me.lookupReference('dtSettlementDate').enable();
			me.lookupReference('dtLiabilityDate').enable();
			me.lookupReference('cmbCheckType').enable();
//			me.lookupReference('cbIsSentToGl').enable();
			me.lookupReference('txtCheckNumber').enable();
			me.lookupReference('cmbBank').enable();
			me.lookupReference('nfAmount').enable();
			me.lookupReference('txtPaymentComment').enable();
		}
	},
	// Saving/Updating the form
	onSaveBtnClick : function(btn) {
		var me = this;
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		me.currentForm = me.lookupReference('taxPaymentForm');
		me.currentGrid = me.lookupReference('taxPaymentGrid');
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.eorId = eorCmb.getValue();
		if(me.currentForm.isValid() && me.isTaxPaymentValid(me.lookupReference('cmbCheckType'),me.lookupReference('txtCheckNumber'))){
			if (formFieldValues.taxPaymentId != null && formFieldValues.taxPaymentId != '') { // update the record
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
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
	
	setDefualtValue : function() {
		if (me.lookupReference('ytdCalculation').getValue() == true) {
			me.lookupReference('dspPaymentYearMonth').setValue(me.lookupReference('taxYearCmb').getValue()+'12');
		} else if (me.lookupReference('firstQtr').getValue() != false) {
			me.lookupReference('dspPaymentYearMonth').setValue(me.lookupReference('taxYearCmb').getValue()+'03');
		} else if (me.lookupReference('secondQtr').getValue() != false) {
			me.lookupReference('dspPaymentYearMonth').setValue(me.lookupReference('taxYearCmb').getValue()+'06');
		} else if (me.lookupReference('thirdQtr').getValue() != false) {
			me.lookupReference('dspPaymentYearMonth').setValue(me.lookupReference('taxYearCmb').getValue()+'09');
		} else if (me.lookupReference('fourthQtr').getValue() != false) {
			me.lookupReference('dspPaymentYearMonth').setValue(me.lookupReference('taxYearCmb').getValue()+'12');
		}
	},
	
	onHeaderClick: function (view, selectedRecord, item, index, event) {
		var me = this;
		if (selectedRecord != undefined) {
			//Getting the current form object
			me.currentForm = me.lookupReference('taxPaymentForm');
			var taxPaymentGrid = me.lookupReference('taxPaymentGrid');
			// load record in form
			if (me.lookupReference('ytdCalculation').getValue() == false) {
				if (taxPaymentGrid.getSelection().length > 1) {
					me.lookupReference('dspTaxType').setValue('Multiple taxes');
					me.lookupReference('dspTaxTypeDescription').setValue('Multiple taxes');
					me.lookupReference('dspMasterTaxCode').setValue('Multiple taxes');
					me.lookupReference('dspTaxYearMonth').setValue(taxPaymentGrid.getSelection()[0].data.toPayYearMonth);
					
					var totalAmount = 0;
					for(var i =0 ; i < taxPaymentGrid.getSelection().length ; i++) {
		                if (taxPaymentGrid.getSelection()[i].get('taxDue')) {
//		                    if (selectedId.length > 0) selectedId += ',';
		                	totalAmount += taxPaymentGrid.getSelection()[i].get('taxDue');
//		                    json[i] = timecards.getSelection()[i].get('timecardHeaderId'); 
		                }
		            }
					me.lookupReference('nfAmount').setValue(totalAmount);
					
				} else {
					me.lookupReference('taxPaymentForm').reset();
					if (me.lookupReference('firstQtr').getValue() != false) {
						me.lookupReference('dspPaymentYearMonth').setValue(me.lookupReference('taxYearCmb').getValue()+'03');
					}
					else if (me.lookupReference('secondQtr').getValue() != false) {
						me.lookupReference('dspPaymentYearMonth').setValue(me.lookupReference('taxYearCmb').getValue()+'06');
					}
					else if (me.lookupReference('thirdQtr').getValue() != false) {
						me.lookupReference('dspPaymentYearMonth').setValue(me.lookupReference('taxYearCmb').getValue()+'09');
					}
					else if (me.lookupReference('fourthQtr').getValue() != false) {
						me.lookupReference('dspPaymentYearMonth').setValue(me.lookupReference('taxYearCmb').getValue()+'12');
					}
				}
//				me.currentForm.loadRecord(selectedRecord);
			}
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			me.enableButtonsOnRecordSelection(me.currentForm);
		}
	},
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		var me = this;
		if (selectedRecord != undefined) {
			//Getting the current form object
			me.currentForm = me.lookupReference('taxPaymentForm');
			var taxPaymentGrid = me.lookupReference('taxPaymentGrid');
			// load record in form
			if (me.lookupReference('ytdCalculation').getValue() == false) {
				if (taxPaymentGrid.getSelection().length == 1) {
					me.lookupReference('dspTaxType').setValue(taxPaymentGrid.getSelection()[0].data.taxType);
					me.lookupReference('dspTaxTypeDescription').setValue(taxPaymentGrid.getSelection()[0].data.description);
					me.lookupReference('dspMasterTaxCode').setValue(taxPaymentGrid.getSelection()[0].data.masterTaxCode);
					me.lookupReference('dspTaxYearMonth').setValue(taxPaymentGrid.getSelection()[0].data.toPayYearMonth);
					me.lookupReference('nfAmount').setValue(taxPaymentGrid.getSelection()[0].data.taxDue);
					
				} else if (taxPaymentGrid.getSelection().length > 1) {
					me.lookupReference('dspTaxType').setValue('Multiple taxes');
					me.lookupReference('dspTaxTypeDescription').setValue('Multiple taxes');
					me.lookupReference('dspMasterTaxCode').setValue('Multiple taxes');
					me.lookupReference('dspTaxYearMonth').setValue(taxPaymentGrid.getSelection()[0].data.toPayYearMonth);
					
					var totalAmount = 0;
					for(var i =0 ; i < taxPaymentGrid.getSelection().length ; i++) {
		                if (taxPaymentGrid.getSelection()[i].get('taxDue')) {
//		                    if (selectedId.length > 0) selectedId += ',';
		                	totalAmount += taxPaymentGrid.getSelection()[i].get('taxDue');
//		                    json[i] = timecards.getSelection()[i].get('timecardHeaderId'); 
		                }
		            }
					me.lookupReference('nfAmount').setValue(totalAmount);
					
				} else {
					me.lookupReference('taxPaymentForm').reset();
					if (me.lookupReference('firstQtr').getValue() != false) {
						me.lookupReference('dspPaymentYearMonth').setValue(me.lookupReference('taxYearCmb').getValue()+'03');
					}
					else if (me.lookupReference('secondQtr').getValue() != false) {
						me.lookupReference('dspPaymentYearMonth').setValue(me.lookupReference('taxYearCmb').getValue()+'06');
					}
					else if (me.lookupReference('thirdQtr').getValue() != false) {
						me.lookupReference('dspPaymentYearMonth').setValue(me.lookupReference('taxYearCmb').getValue()+'09');
					}
					else if (me.lookupReference('fourthQtr').getValue() != false) {
						me.lookupReference('dspPaymentYearMonth').setValue(me.lookupReference('taxYearCmb').getValue()+'12');
					}
				}
//				me.currentForm.loadRecord(selectedRecord);
			}
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			me.enableButtonsOnRecordSelection(me.currentForm);
		}
	},
	
	cmbCheckTypeSelect : function(cmb, record, eOpts) {
		var me = this;
		var cmbCheckType = cmb.getRawValue();
		
		if (cmbCheckType == 'EFT') {
			me.lookupReference('cbIsSentToGl').setValue(true);
			me.lookupReference('txtCheckNumber').disable();
			me.lookupReference('txtCheckNumber').setValue('AUTO');
		} else {
			me.lookupReference('cbIsSentToGl').setValue(false);
			me.lookupReference('txtCheckNumber').enable();
			me.lookupReference('txtCheckNumber').setValue('');
		}
		
	}
	
});
