/**
 * Eor - Tax Payment detail ViewController.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.eor.taxpayments.TaxPaymentController', {
	extend : 'Ext.app.ViewController',
	/* this mixin provides the save/delete/update/clear/refresh functionality on respective button click */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	alias : 'controller.eor-taxpayment-viewctrl',
	
	taxPaymentAfterRender : function() {
		var me = this;
		// load ot premium multipliers list based upon ot based on (hours)
		var store = me.getStore('taxPaymentList');
		var taxPaymentGrid = me.lookupReference('taxPaymentGrid');
		var bankAccountStore = me.getStore('bankAccountComboList');
		var taxQuarter = null;
		var cmbUSState = me.lookupReference('cmbUSState');
		var taxYearCmb = me.lookupReference('taxYearCmb');
		var taxCalPeriodGroup = me.lookupReference('taxCalPeriodGroup');
		var ytdCalculation = me.lookupReference('ytdCalculation');
		
		cmbUSState.disable();
		taxYearCmb.disable();
		taxCalPeriodGroup.disable();

		if (ytdCalculation.getValue() == true) {
			taxQuarter = 5;
//			me.lookupReference('dspPaymentYearMonth').setValue(taxYearCmb.getValue() + '12');
			me.lookupReference('dtSettlementDate').disable();
			me.lookupReference('dtLiabilityDate').disable();
			me.lookupReference('cmbCheckType').disable();
			// me.lookupReference('cbIsSendToGl').disable();
			me.lookupReference('txtCheckNumber').disable();
			me.lookupReference('cmbBank').disable();
			me.lookupReference('nfAmount').disable();
			me.lookupReference('txtPaymentComment').disable();
			me.resetFormFields(me.lookupReference('taxPaymentForm'));
			me.lookupReference('dspPaymentYearMonth').setValue(taxYearCmb.getValue() + '12');
		}

		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];

		if (eorCmb.getValue()) {
			bankAccountStore.getProxy().setExtraParams({
				'eorId' : eorCmb.getValue()
			});
			bankAccountStore.load();
		}		
		if (cmbUSState) {
			taxPaymentGrid.setLoading(true); // <-- show default load mask to grid
			store.getProxy().setExtraParams({
				'eorId' : eorCmb.getValue(),
				'state' : cmbUSState.getValue(),
				'taxYear' : taxYearCmb.getValue(),
				'taxQuarter' : taxQuarter
			});
			store.load(function(records, operation, success) {
				if (success) {
					cmbUSState.enable();
					taxYearCmb.enable();
					taxCalPeriodGroup.enable();
				}
				taxPaymentGrid.setLoading(false);
			});
		}

	},
	populateTaxPayment : function(cmb, rec, eOpts) {
		var me = this;
		// load ot premium multipliers list based upon ot based on (hours)
		var store = me.getStore('taxPaymentList');
		var taxPaymentGrid = me.lookupReference('taxPaymentGrid');
		store.removeAll();
		var bankAccountStore = me.getStore('bankAccountComboList');
		var taxQuarter = null;
		var cmbUSState = me.lookupReference('cmbUSState');
		var taxYearCmb = me.lookupReference('taxYearCmb');
		var taxCalPeriodGroup = me.lookupReference('taxCalPeriodGroup');
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];

		var ytdCalculation = me.lookupReference('ytdCalculation');
		var firstQtr = me.lookupReference('firstQtr');
		var secondQtr = me.lookupReference('secondQtr');
		var thirdQtr = me.lookupReference('thirdQtr');
		var fourthQtr = me.lookupReference('fourthQtr');
		var dspPaymentYearMonth = me.lookupReference('dspPaymentYearMonth');
		
		if (ytdCalculation.getValue() == true) {
			taxQuarter = 5;
			dspPaymentYearMonth.setValue(taxYearCmb.getValue() + '12');
		} else if (firstQtr.getValue() != false) {
			taxQuarter = 1;
			dspPaymentYearMonth.setValue(taxYearCmb.getValue() + '03');
		} else if (secondQtr.getValue() != false) {
			taxQuarter = 2;
			dspPaymentYearMonth.setValue(taxYearCmb.getValue() + '06');
		} else if (thirdQtr.getValue() != false) {
			taxQuarter = 3;
			dspPaymentYearMonth.setValue(taxYearCmb.getValue() + '09');
		} else if (fourthQtr.getValue() != false) {
			taxQuarter = 4;
			dspPaymentYearMonth.setValue(taxYearCmb.getValue() + '12');
		}
		cmbUSState.disable();
		taxYearCmb.disable();
		taxCalPeriodGroup.disable();
		if (cmbUSState) {
			store.getProxy().setExtraParams({
				'eorId' : eorCmb.getValue(),
				'state' : cmbUSState.getValue(),
				'taxYear' : taxYearCmb.getValue(),
				'taxQuarter' : taxQuarter
			});
			taxPaymentGrid.setLoading(true); // <-- show default load mask to grid
			store.load(function(records, operation, success) {
				if (success) {
					cmbUSState.enable();
					taxYearCmb.enable();
					taxCalPeriodGroup.enable();
				}
			});
			taxPaymentGrid.setLoading(false);
		}

		var dtSettlementDate = me.lookupReference('dtSettlementDate');
		var dtLiabilityDate = me.lookupReference('dtLiabilityDate');
		var cmbCheckType = me.lookupReference('cmbCheckType');
		var txtCheckNumber = me.lookupReference('txtCheckNumber');
		var cmbBank = me.lookupReference('cmbBank');
		var nfAmount = me.lookupReference('nfAmount');
		var txtPaymentComment = me.lookupReference('txtPaymentComment');
		
		if (ytdCalculation.getValue() != false) {
			dtSettlementDate.disable();
			dtLiabilityDate.disable();
			cmbCheckType.disable();
			// me.lookupReference('cbIsSendToGl').disable();
			txtCheckNumber.disable();
			cmbBank.disable();
			nfAmount.disable();
			txtPaymentComment.disable();
			me.resetFormFields(me.lookupReference('taxPaymentForm'));
			dspPaymentYearMonth.setValue(taxYearCmb.getValue() + '12');
		} else {
			dtSettlementDate.enable();
			dtLiabilityDate.enable();
			cmbCheckType.enable();
			// me.lookupReference('cbIsSendToGl').enable();
			txtCheckNumber.enable();
			cmbBank.enable();
			nfAmount.enable();
			txtPaymentComment.enable();
		}
	},
	//Reseting the form
	onClearBtnClick : function(btn) {
		var me = this;
		var dspPaymentYearMonth = me.lookupReference('dspPaymentYearMonth');
		var pmt = dspPaymentYearMonth.getValue();
		me.resetFormFields(me.lookupReference('taxPaymentForm'));
		dspPaymentYearMonth.setValue(pmt);
		me.lookupReference('taxPaymentGrid').getSelectionModel().deselectAll();
	},
	// Refreshing the grid data
	onRefreshBtnClick : function(btn) {
		var me = this;
		var dspPaymentYearMonth = me.lookupReference('dspPaymentYearMonth');
		var pmt = dspPaymentYearMonth.getValue();
		me.reloadGrid(me.lookupReference('taxPaymentGrid'), me.lookupReference('taxPaymentForm'));
		dspPaymentYearMonth.setValue(pmt);		
	},
	// Saving/Updating the form
	onSaveBtnClick : function(btn) {
		var me = this;
		
		var cmbUSState = me.lookupReference('cmbUSState').getValue();
		var taxYearCmb = me.lookupReference('taxYearCmb');

		var ytdCalculation = me.lookupReference('ytdCalculation');
		var firstQtr = me.lookupReference('firstQtr');
		var secondQtr = me.lookupReference('secondQtr');
		var thirdQtr = me.lookupReference('thirdQtr');
		var fourthQtr = me.lookupReference('fourthQtr');

		if (ytdCalculation.getValue() == true) {
			taxQuarter = 5;
			me.lookupReference('dspPaymentYearMonth').setValue(taxYearCmb.getValue() + '12');
		} else if (firstQtr.getValue() != false) {
			taxQuarter = 1;
			me.lookupReference('dspPaymentYearMonth').setValue(taxYearCmb.getValue() + '03');
		} else if (secondQtr.getValue() != false) {
			taxQuarter = 2;
			me.lookupReference('dspPaymentYearMonth').setValue(taxYearCmb.getValue() + '06');
		} else if (thirdQtr.getValue() != false) {
			taxQuarter = 3;
			me.lookupReference('dspPaymentYearMonth').setValue(taxYearCmb.getValue() + '09');
		} else if (fourthQtr.getValue() != false) {
			taxQuarter = 4;
			me.lookupReference('dspPaymentYearMonth').setValue(taxYearCmb.getValue() + '12');
		}
		
		me.currentForm = me.lookupReference('taxPaymentForm');
		me.currentGrid = me.lookupReference('taxPaymentGrid');
		
		var taxPaymentDto = [];
		var selectedRecord = me.lookupReference('taxPaymentGrid').getSelectionModel().getSelection();
		var count = selectedRecord.length;

		for (var i = 0; i < selectedRecord.length; i++ ) {
			var formFieldValues = me.lookupReference('taxPaymentForm').getValues();
			formFieldValues.eorId = Helper.getEorId();
			formFieldValues.sendToGl = me.lookupReference('cbIsSendToGl').getValue() ? 1 : 0;
			formFieldValues.checkNumber = me.lookupReference('txtCheckNumber').getValue();
			formFieldValues.bankId = me.lookupReference('cmbBank').getValue();
			formFieldValues.fromPayYearMonth = me.lookupReference('dspPaymentYearMonth').getValue();
			formFieldValues.toPayYearMonth = me.lookupReference('dspTaxYearMonth').getValue();
			formFieldValues.updateUser = Helper.getLoginUserId();
			formFieldValues.taxTypeId = selectedRecord[i].get('taxTypeId');
			formFieldValues.taxDue = selectedRecord[i].get('taxDue');
			taxPaymentDto.push(formFieldValues);
			
		}
		
		if (me.currentForm.isValid() && me.isTaxPaymentValid()) {
			if (formFieldValues.taxPaymentId != null && formFieldValues.taxPaymentId != '') { // update the record
				me.submitFormDetails(me.currentForm, taxPaymentDto);
			} else { // new record saving
				me.submitFormDetails(me.currentForm, taxPaymentDto);
			}
		}
	},
	
	submitFormDetails : function(currentForm, taxPaymentDto) {
		var me = this;
		me.showProgressWindow('Saving, please wait...', 'Saving...');
		Ext.Ajax.setTimeout(6000000);
		Ext.Ajax.request({
			url : currentForm.url,
			timeout : 6000000, // 120 seconds
			method : 'POST',
			headers : {
				"Accept" : "application/json"
			},
			jsonData : taxPaymentDto,
			success : function(response) {
				try {
					var record = Ext.decode(response.responseText);
					if (record != undefined) {
						Ext.MessageBox.hide();
						me.reloadGrid(me.lookupReference('taxPaymentGrid'), me.lookupReference('taxPaymentForm'));
					}
				} catch (ex) {
					// Hide the progress bar upon success of operation
					Ext.MessageBox.hide();
					if (ex.Message) {
						Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
					}

				}
			},
			failure : function(response) {
				Ext.MessageBox.hide();
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				} else {
					// Ext.Msg.alert('Whoops', 'Something wrong happened!');
				}
			}
		});
	},

	isTaxPaymentValid : function() {
		var me = this;
		var cmbCheckType = me.lookupReference('cmbCheckType');
		var txtCheckNumber = me.lookupReference('txtCheckNumber');
		var nfAmount = me.lookupReference('nfAmount');
		var dtSettlementDate = me.lookupReference('dtSettlementDate');
		var selectedRecord = me.lookupReference('taxPaymentGrid').getSelectionModel().getSelection();
		var count = selectedRecord.length;
		
		if (me.lookupReference('ytdCalculation').getValue() == true) {
			Helper.showMessage('Error', 'You must select at single Quarter in the header to make a payment', null, Ext.MessageBox.ERROR);
			return false;
		}
		if (me.lookupReference('dspTaxType').getRawValue().length < 1) {
			Helper.showMessage('Error', 'You must select at least one tax-row to make a payment', null, Ext.MessageBox.ERROR);
			return false;
		}
		if (txtCheckNumber.getValue().length < 1 && cmbCheckType.getRawValue() != "EFT") {
			Helper.showMessage('Error', 'You must enter a Check Number before saving', null, Ext.MessageBox.ERROR);
			txtCheckNumber.focus();
			return false;
		}
		if (nfAmount.getValue() == 0) {
			Helper.showMessage('Error', 'You must enter a Check Amount before saving', null, Ext.MessageBox.ERROR);
			nfAmount.focus();
			return false;
		}
		if (count > 1) {
			var currentAmount = parseFloat(me.lookupReference('nfAmount').getValue());
			var totalAmount = me.calcTotalPayment();
			if ((currentAmount > (totalAmount + 0.01)) || (currentAmount < (totalAmount - 0.01))) {
				Helper.showMessage('Error', 'When paying multiple taxes, you must pay the full total Amount', null, Ext.MessageBox.ERROR);
				me.lookupReference('nfAmount').focus();
				return false;
			}
		}
		return true;
	},

	setDefualtValue : function() {
		if (me.lookupReference('ytdCalculation').getValue() == true) {
			me.lookupReference('dspPaymentYearMonth').setValue(me.lookupReference('taxYearCmb').getValue() + '12');
		} else if (me.lookupReference('firstQtr').getValue() != false) {
			me.lookupReference('dspPaymentYearMonth').setValue(me.lookupReference('taxYearCmb').getValue() + '03');
		} else if (me.lookupReference('secondQtr').getValue() != false) {
			me.lookupReference('dspPaymentYearMonth').setValue(me.lookupReference('taxYearCmb').getValue() + '06');
		} else if (me.lookupReference('thirdQtr').getValue() != false) {
			me.lookupReference('dspPaymentYearMonth').setValue(me.lookupReference('taxYearCmb').getValue() + '09');
		} else if (me.lookupReference('fourthQtr').getValue() != false) {
			me.lookupReference('dspPaymentYearMonth').setValue(me.lookupReference('taxYearCmb').getValue() + '12');
		}
	},
	
	calcTotalPayment : function() {
		var me = this;
		var selectedRecords = me.lookupReference('taxPaymentGrid').getSelection();
		var totalTaxDue = 0;
		for (var i = 0; i < selectedRecords.length; i++) {
			var taxDue = selectedRecords[i].get('taxDue');
			totalTaxDue = totalTaxDue + taxDue;
		}
		return totalTaxDue;
	},
	
	changeTaxDue : function() {
		var me = this;
		var selectedRecords = me.lookupReference('taxPaymentGrid').getSelection();
		var totalTaxDue = null;
		for (var i = 0; i < selectedRecords.length; i++) {
			var taxDue = selectedRecords[i].get('taxDue');
			totalTaxDue = totalTaxDue + taxDue;
		}		
		me.lookupReference('nfAmount').setValue(totalTaxDue);
	},

	onGridEditorBeforeEdit : function(editor, ctx, eOpts) {
		var me = this;
		me.currentRowIndex = ctx.rowIdx;
		me.currentColIndex = ctx.colIdx;
		if (ctx.record.getData().isOkToUpdate == 0) {
			return false;
		}
	},
	
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		var me = this;
		if (selectedRecord != undefined) {
			// Getting the current form object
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
					for (var i = 0; i < taxPaymentGrid.getSelection().length; i++ ) {
						if (taxPaymentGrid.getSelection()[i].get('taxDue')) {
							totalAmount += taxPaymentGrid.getSelection()[i].get('taxDue');
						}
					}
					me.lookupReference('nfAmount').setValue(totalAmount);

				} else {
					me.currentForm.reset();
					if (me.lookupReference('firstQtr').getValue() != false) {
						me.lookupReference('dspPaymentYearMonth').setValue(me.lookupReference('taxYearCmb').getValue() + '03');
					} else if (me.lookupReference('secondQtr').getValue() != false) {
						me.lookupReference('dspPaymentYearMonth').setValue(me.lookupReference('taxYearCmb').getValue() + '06');
					} else if (me.lookupReference('thirdQtr').getValue() != false) {
						me.lookupReference('dspPaymentYearMonth').setValue(me.lookupReference('taxYearCmb').getValue() + '09');
					} else if (me.lookupReference('fourthQtr').getValue() != false) {
						me.lookupReference('dspPaymentYearMonth').setValue(me.lookupReference('taxYearCmb').getValue() + '12');
					}
				}
				// me.currentForm.loadRecord(selectedRecord);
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
			me.lookupReference('cbIsSendToGl').setValue(true);
			me.lookupReference('txtCheckNumber').disable();
			me.lookupReference('txtCheckNumber').setValue('AUTO');
		} else {
			me.lookupReference('cbIsSendToGl').setValue(false);
			me.lookupReference('txtCheckNumber').enable();
			me.lookupReference('txtCheckNumber').setValue('');
		}

	},
	calcTaxPaymentAmount : function() {
		var me = this;
		// Getting the current form object
		me.currentForm = me.lookupReference('taxPaymentForm');
		var taxPaymentGrid = me.lookupReference('taxPaymentGrid');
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
				for (var i = 0; i < taxPaymentGrid.getSelection().length; i++ ) {
					if (taxPaymentGrid.getSelection()[i].get('taxDue')) {
						totalAmount += taxPaymentGrid.getSelection()[i].get('taxDue');
					}
				}
				me.lookupReference('nfAmount').setValue(totalAmount);

			} else {
				me.currentForm.reset();
				if (me.lookupReference('firstQtr').getValue() != false) {
					me.lookupReference('dspPaymentYearMonth').setValue(me.lookupReference('taxYearCmb').getValue() + '03');
				} else if (me.lookupReference('secondQtr').getValue() != false) {
					me.lookupReference('dspPaymentYearMonth').setValue(me.lookupReference('taxYearCmb').getValue() + '06');
				} else if (me.lookupReference('thirdQtr').getValue() != false) {
					me.lookupReference('dspPaymentYearMonth').setValue(me.lookupReference('taxYearCmb').getValue() + '09');
				} else if (me.lookupReference('fourthQtr').getValue() != false) {
					me.lookupReference('dspPaymentYearMonth').setValue(me.lookupReference('taxYearCmb').getValue() + '12');
				}
			}
		}
		// load record in form
		
		me.enableButtonsOnRecordSelection(me.currentForm);
	},
	
	onSelectTaxPaymentGridRow : function(ct, column, e, t, eOpts) {
		var me = this;
		me.calcTaxPaymentAmount();
	},
	
	onDeSelectTaxPaymentGridRow : function(ct, column, e, t, eOpts) {
		var me = this;
		me.calcTaxPaymentAmount();
	}

});
