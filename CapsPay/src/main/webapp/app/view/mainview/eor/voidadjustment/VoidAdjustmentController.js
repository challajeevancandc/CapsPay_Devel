/**
 * Eor - Void / Adjustments ViewController.
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.voidadjustment.VoidAdjustmentController',
				{
					extend : 'Ext.app.ViewController',
					alias : 'controller.eor-voidadjustment-viewctrl',
					requires : [ 'CapsPay.view.mainview.eor.voidadjustment.EorEmployeeSearchWin' ],
					
					initViewModel : function(viewModel) {
						var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
						var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
						var bankAccountComboStore = this.getStore('bankAccountList');
						var projectComboStore = this.getStore('projectList');
						
						bankAccountComboStore.getProxy().setExtraParams({
							'eorId' : eorCmb.getValue()
						});
						projectComboStore.getProxy().setExtraParams({
							'clientId' : clientCmb.getValue(),
							'projectId' : 0
						});
					},
					
					onClearSearchBtnClick : function(btn) {
						var me = this;
						// reset the North region form
						me.lookupReference('northVoidAdjustmentForm').reset();
						// reset the South region form
						me.lookupReference('southVoidAdjustmentForm').reset();
					},

					onsSearchBtnClick : function(btn) {
						var me = this;
						me.getVoidAdjustmentList();
//						Ext.Msg.alert('Void/Adjustment Search Error', 'At least one search parameter must be submitted.');
					},

					onEorEmployeeBtnClick : function(btn) {
						var me = this;
						var empSearchComboStore = me.getStore('empSearchComboList');
						// open Eor Employee search window
						Ext.create('CapsPay.view.mainview.eor.voidadjustment.EorEmployeeSearchWin',
										{
											staticStoreData : empSearchComboStore
										});
					},
					onGridRecordSelect : function () {
						Ext.Msg.alert('Warn', 'Only payments from the same project can be selected for processing.');
					},
					onAdjustmentTypeComboSelect : function(cmb, record, eOpts) {
						var me = this;
						var adjustmentType = cmb.getValue();
						var cbBilling = me.lookupReference('cbBilling');
						var cbOrigFedStateW4 = me.lookupReference('cbOrigFedStateW4');
						var cbEOR = me.lookupReference('cbEOR');
						var cbRefundOrigFees = me.lookupReference('cbRefundOrigFees');
						var cbOrigResidentAddress = me.lookupReference('cbOrigResidentAddress');
						var rdVoidCheck = me.lookupReference('rdVoidCheck');
						var rdCheckCashedCorrect = me.lookupReference('rdCheckCashedCorrect');
						var rdCheckCashedWrong = me.lookupReference('rdCheckCashedWrong');
						var targetSSNAllowed = me.lookupReference('targetSSNAllowed');
						var cbReduceSwtToAvoidRecoup = me.lookupReference('cbReduceSwtToAvoidRecoup');
						var cbReduceFwtToAvoidRecoup = me.lookupReference('cbReduceFwtToAvoidRecoup');
						var cbNetRequired = me.lookupReference('cbNetRequired');
						var dspBlank = me.lookupReference('dspBlank');
						var cmbAdjustmentBatch = me.lookupReference('cmbAdjustmentBatch');
						var dspAdjustmentBatch = me.lookupReference('dspAdjustmentBatch');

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

					},
					getVoidAdjustmentList : function() {
						var me = this;
						var currentForm = me.lookupReference('northVoidAdjustmentForm').getValues();
						var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
						var adjustmentType = me.lookupReference('adjustmentCmb').getValue();
						var voidAdjustmentListStore = me.getStore('voidAdjustmentList');
						if (clientCmb) {
							voidAdjustmentListStore.getProxy().setExtraParams({
												'ssn' : '561537513',
												'eorEmployeeId' : null,
												'clientId' : null, // clientCmb.getValue(),
												'projectId' : currentForm.projectId,
												'officeId' : currentForm.officeId,
												'bankId' : currentForm.bankId, 
												'invoiceGroupIdFrom' : currentForm.invoiceGroupIdFrom,
												'invoiceGroupIdTo' : currentForm.invoiceGroupIdTo,
												'batchIdFrom' : currentForm.batchIdFrom,
												'batchIdTo' : currentForm.batchIdTo,
												'checkNumberFrom' : currentForm.checkNumberFrom,
												'checkNumberTo' : currentForm.checkNumberTo,
												'payDateFrom' : currentForm.payDateFrom,
												'payDateTo' : currentForm.payDateTo,
												'isReIssuechecks' : adjustmentType == "REISSUE_CHECK" ? 1 : 0
											});
							voidAdjustmentListStore.load();
						} else {
							voidAdjustmentListStore.removeAll();
						}
					}

				});
