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
					
					getAdjustmentBatchList : function() {
						var me = this;
						var adjustmentBatchComboStore = me.getStore('adjustmentBatchList');
						var projectCmb = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
						if (me.lookupReference('voidAdjustmentGrid').getSelectionModel().getSelection()[0] != undefined) {
							var selectedRecord  = me.lookupReference('voidAdjustmentGrid').getSelectionModel().getSelection()[0].data;
							adjustmentBatchComboStore.getProxy().setExtraParams({
								'projectId' : projectCmb.getValue() != null ? projectCmb.getValue() : selectedRecord.projectId
							});
							adjustmentBatchComboStore.load();
						} 
					},
					
					onClearSearchBtnClick : function(btn) {
						var me = this;
						me.lookupReference('northVoidAdjustmentForm').reset();
						me.lookupReference('southVoidAdjustmentForm').reset();
						me.lookupReference('voidAdjustmentGrid').getStore().removeAll();
					},

					onsSearchBtnClick : function(btn) {
						var me = this;
//						var currentForm = me.lookupReference('northVoidAdjustmentForm').getValues();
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
					
					onCheckCashedCorrectChange : function(field, newVal, oldVal) {
						var me = this;
						if(field.getValue()) {
							me.lookupReference('cbNetReturned').setStyle('visibility', 'visible');
						} else {
							me.lookupReference('cbNetReturned').setStyle('visibility', 'hidden');
						}
					},
					
					onGridRecordSelect : function () {
						var me = this;
						var projectCmb = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
						var adjustmentBatchComboStore = me.getStore('adjustmentBatchList');
						
						if (me.lookupReference('voidAdjustmentGrid').getSelectionModel().getSelection()[0] != undefined) {
							var selectedRecord  = me.lookupReference('voidAdjustmentGrid').getSelectionModel().getSelection()[0].data;
							if (projectCmb.getValue() != selectedRecord.projectId) {
								Ext.Msg.alert('Warn', 'Only payments from the same project can be selected for processing.');
							} else {
								me.getAdjustmentBatchList();
							}
						} else {
							adjustmentBatchComboStore.removeAll();
						}
					},
					onRefreshBtnClick : function(btn) {
	            		var me = this;
	            		me.lookupReference('voidAdjustmentGrid').getStore().load();// Page(1);
	            	},
					onPerformVoidAdjustmentBtnClick : function () {
						var me = this;
						if(me.lookupReference('voidAdjustmentGrid').getSelectionModel().getSelection()[0] != undefined) {
							var selectedRecord  = me.lookupReference('voidAdjustmentGrid').getSelectionModel().getSelection()[0].data;
							var adjustmentType = me.lookupReference('adjustmentCmb').getValue();
							var targetssn = me.lookupReference('dspTargetEmployee').getValue();
							var rdVoidCheck = me.lookupReference('rdVoidCheck');
							var rdCheckCashedCorrect = me.lookupReference('rdCheckCashedCorrect');
							var newBatchId = me.lookupReference('cmbAdjustmentBatch').getValue();
							if (selectedRecord != undefined) {
								if (adjustmentType == 'WAGE_MOVE') {
									/*if (selectedRecord == undefined) {
										Ext.Msg.alert("Error","You must select one row in order to perform a wage move - all pay for that employee will be moved!");
									} 
									else*/ 
									if (selectedRecord.ssn == targetssn) {
										Ext.Msg.alert("Error","For a Wage Move, the SSNs must be different!");
									} else if (selectedRecord.paymentStatus != 'C') {
										Ext.Msg.alert("Error","Cannot use 'Check already cashed' with checks that are not cleared.");
									} else {
										Helper.showConfirmation('A Wage Move will move ALL pay (not just the selected pay-sheets) from the selected eor-employee record to the target eor-employee.  Are you sure?', 'Confirm', me.performVoidAdjustment);
										Ext.Msg.show({
											title :'Confirm',
											msg : 'A Wage Move will move ALL pay (not just the selected pay-sheets) from the selected eor-employee record to the target eor-employee.  Are you sure?',
											buttons : Ext.Msg.YESNO,
											icon : Ext.Msg.QUESTION,
											fn :  function(btn) {
												if (btn === 'yes') {
													me.performVoidAdjustment(me);
												} else {
													return;
												}
											}
										});
									}
								} 
								if (adjustmentType == null || !adjustmentType == 'WAGE_MOVE') {
									if (selectedRecord.paymentStatus != null) {
										if (selectedRecord.paymentStatus != 'C' && rdCheckCashedCorrect) {
											Ext.Msg.alert("Error","Cannot use 'Check already cashed' with checks that are not cleared.");
										} 
										if (selectedRecord.paymentType != 'D' && rdVoidCheck) {
											Ext.Msg.alert("Error","Cannot void checks that are cleared or voided.");
										} 
										if (adjustmentType != 'REISSUE_CHECK' && selectedRecord.eorStatus == 'Closed') {
											Ext.Msg.alert("Error","Cannot perform void/adjustment on closed period.");
										}
									}
									if (newBatchId == null) {
										Ext.Msg.alert("Error","Please select a valid Adjustment Batch.");
									}
								}
						}
					}
					 else  {
						Ext.Msg.alert("Error","No rows are selected!");
					}
					},
					performVoidAdjustment : function() {
						var selectedRecord  = me.lookupReference('voidAdjustmentGrid').getSelectionModel().getSelection()[0].data;
						var adjustmentType = me.lookupReference('adjustmentCmb').getValue();
						var newBatchId = me.lookupReference('cmbAdjustmentBatch').getValue();
						var targetEmployeeId = me.lookupReference('dspTargetEmployee').getValue();
						var voidCheckRd = me.lookupReference('rdVoidCheck').getValue();
						var rdCheckCashedCorrect = me.lookupReference('rdCheckCashedCorrect').getValue();
						var isAdjustBilling = me.lookupReference('cbBilling').getValue();
						var isAdjustEor = me.lookupReference('cbEOR').getValue();
						var isUseOriginalResidentGeoCode = me.lookupReference('cbOrigResidentAddress').getValue();
						var isUseOriginalFederalStateW4 = me.lookupReference('cbOrigFedStateW4').getValue();
						var isRefundOriginalFees = me.lookupReference('cbRefundOrigFees').getValue();
						var isForceMtfRefund = me.lookupReference('cbForceMTFRefund').getValue();
						var isReduceFwtToAvoidRecoup = me.lookupReference('cbReduceFwtToAvoidRecoup').getValue();
						var isReduceSwtToAvoidRecoup = me.lookupReference('cbReduceSwtToAvoidRecoup').getValue();
						var isNetReturned = me.lookupReference('cbNetReturned').getValue();
						
						if (adjustmentType == 'WAGE_MOVE') {
							var paramsObject = {
									paySheetId : selectedRecord.paySheetId,
									newBatchId : newBatchId,
									userId : Helper.getLoginUserId(),
								    adjustmentType : adjustmentType,
								    targetEmployeeId : targetEmployeeId
							};
							me.sendAjaxRequest('voidAdjustmentController/saveOrUpdateVoidAdjustment', paramsObject, me.lookupReference('northVoidAdjustmentForm'), me.lookupReference('voidAdjustmentGrid'),true);
						} else {
							var paramsObject = {
									paySheetId : selectedRecord.paySheetId,
									batchId : newBatchId,
									userId : Helper.getLoginUserId(),
									isNegativeOnly : adjustmentType == 'CUSTOMER_VOID' ? 1 : 0,
									negativeType : voidCheckRd == 1 ? voidCheckRd : rdCheckCashedCorrect,// negativeType,
									isAdjustBilling : isAdjustBilling,
									adjustEor : isAdjustEor,
									isUseOriginalResidentGeoCode : isUseOriginalResidentGeoCode,
									isUseOriginalFederalStateW4 : isUseOriginalFederalStateW4,
									isRefundOriginalFees : isRefundOriginalFees,
									isForceMtfRefund : isForceMtfRefund,
									isReduceFwtToAvoidRecoup : isReduceFwtToAvoidRecoup,
									isReduceSwtToAvoidRecoup : isReduceSwtToAvoidRecoup,
									isCheckReissue : null, //isCheckReissue,
									isNetReturned : isNetReturned,
									targetEmployeeId : null,// targetEmployeeId,
									targetSsn : '' // targetSsn
								    
							};
							me.sendAjaxRequest('voidAdjustmentController/performVoidAdjustment', paramsObject, me.lookupReference('northVoidAdjustmentForm'), me.lookupReference('voidAdjustmentGrid'),true);
						}
					},
					reloadGrid : function(grid, form) {
						grid.getStore().loadPage(1);
						form.reset();
					},
					sendAjaxRequest : function( serviceUrl, paramsObject, currentForm , currentGrid , isReloadGrid){
						var me = this;
						///Ext.Ajax.setTimeout(120000);
						Ext.Ajax.request({
							url : serviceUrl,
							timeout: 120000, //120 seconds
							method : 'POST',
							params : paramsObject,
							//jsonData : formValues,
							success : function(response) {
								var result = Ext.decode(response);
								try {
									if(isReloadGrid)
										me.reloadGrid(currentGrid,	currentForm);
									if(result.message != '' && result.message != null) {
										Helper.showMessage('Error', message, null, Ext.MessageBox.ERROR);
									}
								} catch (ex) {
									//Hide the progress bar upon success of operation
									Ext.MessageBox.hide();
									Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
								}
							},
							failure : function(response) {
								if (response.responseText) {
									Ext.Msg.alert('Error', response.responseText);
								} else {
									Ext.Msg.alert('Whoops', 'Something wrong happened!');
								}
							}
						});
					},
					onAdjustmentTypeComboSelect : function(cmb, record, eOpts) {
						var me = this;
						var adjustmentType = cmb.getValue();
						var cbBilling = me.lookupReference('cbBilling');
						var cbOrigFedStateW4 = me.lookupReference('cbOrigFedStateW4');
						var cbEOR = me.lookupReference('cbEOR');
						var cbRefundOrigFees = me.lookupReference('cbRefundOrigFees');
						var cbOrigResidentAddress = me.lookupReference('cbOrigResidentAddress');
						var cbForceMTFRefund = me.lookupReference('cbForceMTFRefund');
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
							cbForceMTFRefund.enable();
							cbForceMTFRefund.setValue(false);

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
							cbForceMTFRefund.enable();
							cbForceMTFRefund.setValue(false);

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
							cbForceMTFRefund.disable();
							cbForceMTFRefund.setValue(false);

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
							cbForceMTFRefund.enable();
							cbForceMTFRefund.setValue(false);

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
							cbForceMTFRefund.disable();
							cbForceMTFRefund.setValue(false);

							cmbAdjustmentBatch.hide();
							dspAdjustmentBatch.show();
						}

					},
					
					onEnterKeyPressed : function(field, e) {
						var me = this;
						if (e.getKey() == e.ENTER) {
							me.loadEorEmployeeList();
						}
					},
						
					loadEorEmployeeList : function() {
						var me = this;
						var eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0].getValue();
//						var employeeSearchCombo = me.lookupReference('empSearchCombo');
						var searchType = 'SSN';
						var params = {'eorId' : eorId, 'searchType' : searchType, 'searchBy' : ''};
//						if(employeeSearchCombo.getRawValue().trim().length < 0) {
//							Helper.showMessage('Info', "At least one parameter must be selected.", null, Ext.MessageBox.INFO);
//							return false;
//						}
						if(searchType == "SSN") {
							var ssn = me.lookupReference('txtSSN').getValue();
							ssn = ssn.replace(/-/g, "");
							/*var regExp = /^\d{9}$/;
							if(!regExp.test(ssn)) {
								Helper.showMessage('Invalid Search', "Search must be a valid SSN with 9 digits.", null, Ext.MessageBox.INFO);
								return ;
							}*/
							params.searchBy = ssn;
							me.getEorEmployeeList(params);
							
						} 
					},
					
					getEorEmployeeList : function(params) {
						var me = this;
						var eorEmployeeSearchWindow = Ext.create('CapsPay.view.common.eoremployeesearch.EorEmployeeSearch');
						var eorEmployeeSearchViewController = eorEmployeeSearchWindow.getController();
						Helper.showProgressWin('Loading...','Please wait...');
//						var employeeSearchCombo = 'SSN';
						var searchType = 'SSN';
						eorEmployeeSearchViewController.lookupReference('empSearchCombo').setValue(params.searchType);
						if (params.searchType == "SSN") {
							eorEmployeeSearchViewController.lookupReference('txtSSN').setValue(params.searchBy);
						}
						var eorEmployeeSearchStore = eorEmployeeSearchViewController.getStore('eorEmpolyeeSearchList');
						eorEmployeeSearchStore.getProxy().setExtraParams(params);
						eorEmployeeSearchStore.load(function(records,operation,success) {
							if (success) {
								Ext.MessageBox.hide();
								var selectedRecord = eorEmployeeSearchStore.getAt(0);
								if (eorEmployeeSearchStore.getCount() == 0) {
									eorEmployeeSearchWindow.destroy();
//													Helper.showMessage('Error','No Employee found for me criteria.',null,Ext.MessageBox.ERROR);
									if (searchType == "SSN") {
										Helper.showMessage('No Employee','No Employee with SSN like ' + me.lookupReference('txtSSN').getValue() + '.',null,Ext.MessageBox.ERROR);
									} 
								} else if(eorEmployeeSearchStore.getCount() == 1) {
									var ssn = me.lookupReference('txtSSN').getValue();
									ssn = ssn.replace(/-/g, "");
									if (searchType == 'SSN' && selectedRecord.get('ssn') != ssn) {
										eorEmployeeSearchViewController.lookupReference('eorEmployeeSearchGrid').setTitle('No exact match on the SSN. The results below match on 7 or 8 digits');
										eorEmployeeSearchViewController.lookupReference('txtSSN').setValue(ssn);
										/*ssn = selectedRecord.get('ssn');
										eorEmployeeId = selectedRecord.get('eorEmployeeId');
										me.getVoidAdjustmentList(ssn, eorEmployeeId);*/
									} else {
										var currentEmployee = selectedRecord.get('lastName') +', ' +selectedRecord.get('firstName');
										me.lookupReference('txtSSN').setValue(selectedRecord.get('ssn'));
										me.lookupReference('txtEorEmployeeId').setValue(selectedRecord.get('eorEmployeeId'));
										me.lookupReference('dspCurrentEmployee').setValue(currentEmployee);
										me.lookupReference('dspCurrentCorporation').setValue(selectedRecord.get('corporationName'));
										ssn = selectedRecord.get('ssn');
										eorEmployeeId = selectedRecord.get('eorEmployeeId');
										// close the window
										eorEmployeeSearchWindow.destroy();
										me.getVoidAdjustmentList(selectedRecord);
										
									}
								} else {
									var ssn = me.lookupReference('txtSSN').getValue();
									ssn = ssn.replace(/-/g, "");
									if (searchType == 'SSN' && selectedRecord.get('ssn') != ssn) {
										eorEmployeeSearchViewController.lookupReference('eorEmployeeSearchGrid').setTitle('No exact match on the SSN. The results below match on 7 or 8 digits');
										eorEmployeeSearchViewController.lookupReference('txtSSN').setValue(ssn);
									}
								}
								
							}
							
						});
				    	// pass parent controller to pop up window
						eorEmployeeSearchViewController.parentViewController = me;
					},
					
					getVoidAdjustmentList : function(selectedRecord) {
						var me = this;
						var currentForm = me.lookupReference('northVoidAdjustmentForm').getValues();
						var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
						var adjustmentType = me.lookupReference('adjustmentCmb').getValue();
						var voidAdjustmentListStore = me.getStore('voidAdjustmentList');
						if (clientCmb) {
							voidAdjustmentListStore.getProxy().setExtraParams({
												'ssn' : selectedRecord.get('ssn'), // '569858015',
												'eorEmployeeId' : selectedRecord.get('eorEmployeeId'),
												'clientId' : clientCmb.getValue(),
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
							voidAdjustmentListStore.load(function(records, operation,success) {
								if (success) {
									 me.lookupReference('southVoidAdjustmentForm').reset();
									 if(voidAdjustmentListStore.getCount() < 1) {
										 Ext.Msg.alert("Void/Adjustments","No qualifying records were found! Recheck your search criteria, changes can only be made on Payments in the current calendar year.");
									 }
									}
								});
						} else {
							voidAdjustmentListStore.removeAll();
						}
					}
				});
