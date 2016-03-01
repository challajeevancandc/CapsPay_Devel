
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

					onTargetEorEmployeeBtnClick : function(btn) {
						var me = this;
						
						me.loadEorEmployeeList(true);
						/*var empSearchComboStore = me.getStore('empSearchComboList');
						// open Eor Employee search window
						Ext.create('CapsPay.view.mainview.eor.voidadjustment.EorEmployeeSearchWin',
										{
											staticStoreData : empSearchComboStore
										});*/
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
								if (adjustmentType != null && adjustmentType != 'WAGE_MOVE') {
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
						var isNetReturned = me.lookupReference('cbNetReturned');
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
							isNetReturned.hide();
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
					
					onTargetEnterKeyPressed : function(field, e) {
						var me = this;
						if (e.getKey() == e.ENTER) {
							me.loadEorEmployeeList(true);
						}
					},
					
					/*getEorEmployeeList : function(params) {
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
										ssn = selectedRecord.get('ssn');
										eorEmployeeId = selectedRecord.get('eorEmployeeId');
										me.getVoidAdjustmentList(ssn, eorEmployeeId);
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
										me.getVoidAdjustmentList();
										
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
					},*/
					
					getVoidAdjustmentList : function(selectedRecord) {
						var me = this;
						var currentForm = me.lookupReference('northVoidAdjustmentForm').getValues();
						var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
						var adjustmentType = me.lookupReference('adjustmentCmb').getValue();
						var voidAdjustmentListStore = me.getStore('voidAdjustmentList');
						if (me.lookupReference('txtEorEmployeeId').getValue() > 0) {
							if (clientCmb) {
								voidAdjustmentListStore.getProxy().setExtraParams({
													//'ssn' : me.lookupReference('txtSSN').getValue(), // '569858015',
													'eorEmployeeId' : me.lookupReference('txtEorEmployeeId').getValue(),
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
											 Ext.Msg.alert("Void/Adjustments", "No qualifying records were found! Recheck your search criteria, changes can only be made on Payments in the current calendar year.");
										 }
										}
									});
							} else {
								voidAdjustmentListStore.removeAll();
							}
						} else {
							Helper.showMessage('Error', "You must select an SSN", null, Ext.MessageBox.ERROR);
						}
					},
					onEmpSearchComboSelect : function(cmb, record, eOpts) {
						var me = this;
						var empSerch = cmb.getValue();
						if (empSerch == 'SSN') {
							me.lookupReference('txtSSN').show();
							me.lookupReference('txtEmployee').hide();
							me.lookupReference('txtEmployee1').hide();
							me.lookupReference('txtSSN').reset();
						} else if (empSerch == 'SSN4LastName') {
							me.lookupReference('txtSSN').hide();
							me.lookupReference('txtEmployee').show();
							me.lookupReference('txtEmployee1').show();
							me.lookupReference('txtEmployee').reset();
							me.lookupReference('txtEmployee1').reset();
						} else if (empSerch == 'Names') {
							me.lookupReference('txtSSN').hide();
							me.lookupReference('txtEmployee').show();
							me.lookupReference('txtEmployee1').show();
							me.lookupReference('txtEmployee').reset();
							me.lookupReference('txtEmployee1').reset();
						} else if (empSerch == 'EmployeeId' || empSerch == 'Phone' || empSerch == 'Corp' || empSerch == 'CorpFedId') {
							me.lookupReference('txtSSN').hide();
							me.lookupReference('txtEmployee').show();
							me.lookupReference('txtEmployee1').hide();
							me.lookupReference('txtEmployee').reset();
						}
					},
					
					onEnterKeyPressed : function(field, e) {
						var me = this;
						if (e.getKey() == e.ENTER) {
							me.loadEorEmployeeList();
						}
					},
					
					loadEorEmployeeList : function(isTargetssn) {
						var me = this;
						var eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0].getValue();
						var employeeSearchCombo = me.lookupReference('empSearchCombo');
						var searchType = employeeSearchCombo.getValue();
						var params = {'eorId' : eorId, 'searchType' : searchType, 'searchBy' : ''};
						if (isTargetssn) {
							var ssn = me.lookupReference('txtTargetssn').getValue();
							ssn = ssn.replace(/-/g, "");
							params.searchBy = ssn;
							me.getEorEmployeeList(params, isTargetssn);
						} else { 
						if(employeeSearchCombo.getRawValue().trim().length < 0) {
							Helper.showMessage('Info', "At least one parameter must be selected.", null, Ext.MessageBox.INFO);
							return false;
						}
						if(searchType == "SSN") {
							var ssn = me.lookupReference('txtSSN').getValue();
							ssn = ssn.replace(/-/g, "");
							var regExp = /^\d{9}$/;
							if(!regExp.test(ssn)) {
								Helper.showMessage('Invalid Search', "Search must be a valid SSN with 9 digits.", null, Ext.MessageBox.INFO);
								return ;
							}
							params.searchBy = ssn;
							me.getEorEmployeeList(params, false);
							
						} else if(searchType == "SSN4LastName") {
							var ssn = me.lookupReference('txtEmployee').getValue();
							var lastName = me.lookupReference('txtEmployee1').getValue();
							ssn = ssn.replace(/-/g, "");
							var regExp = /^\d{4}$/;
							if(!regExp.test(ssn)) {
								Helper.showMessage('Invalid Search', "Search must be the last 4 digits of the SSN with or without a partial or whole Last name.", null, Ext.MessageBox.INFO);
								return ;
							}
							params.searchBy = ssn +''+ lastName;
							me.getEorEmployeeList(params, false);//ssn n lastname
						} else if(searchType == "EmployeeId") {
							var employeeId = me.lookupReference('txtEmployee').getValue();
							params.searchBy = employeeId;
							me.getEorEmployeeList(params, false);//emp id
						} else if(searchType == "Phone") {
							var phone = me.lookupReference('txtEmployee').getValue();
							params.searchBy = phone;
							me.getEorEmployeeList(params, false);
						} else if(searchType == "Corp") {
							var corporation = me.lookupReference('txtEmployee').getValue();
							params.searchBy = corporation;
							me.getEorEmployeeList(params, false);
						} else if(searchType == "CorpFedId") {
							var corporationFedId = me.lookupReference('txtEmployee').getValue();
							params.searchBy = corporationFedId;
							me.getEorEmployeeList(params, false);
						} else {
							var lastName = me.lookupReference('txtEmployee').getValue();
							var firstName = me.lookupReference('txtEmployee1').getValue();
							params.searchBy = lastName + '#' + firstName;
							me.getEorEmployeeList(params, false);
						}
						}
					},
					validateEmployee : function() {
						var me = this;
						var checkNum = me.lookupReference('checkNum').getValue();
						var employeeSearchCombo = me.lookupReference('empSearchCombo');
						var searchType = employeeSearchCombo.getValue();
						
						
						if(searchType == "SSN" && checkNum == "") {
							var ssn = me.lookupReference('txtSSN').getValue();
							ssn = ssn.replace(/-/g, "").replace(/_/g, "");
							if((ssn == null || ssn == "")) {
								Helper.showMessage('Error', "You must provide an SSN", null, Ext.MessageBox.ERROR);
								return false;
							}
							var regExp = /^\d{9}$/;
							if(!regExp.test(ssn)) {
								Helper.showMessage('Invalid Search', "Search must be a valid SSN with 9 digits.", null, Ext.MessageBox.INFO);
								return false;
							}
							
						} else if(searchType == "SSN4LastName" && checkNum == "") {
							var ssn = me.lookupReference('txtEmployee').getValue();
							//var lastName = me.lookupReference('txtEmployee1').getValue();
							if((ssn == null || ssn == "")) {
								Helper.showMessage('Error', "You must provide an SSN", null, Ext.MessageBox.ERROR);
								return false;
							}
							ssn = ssn.replace(/-/g, "");
							var regExp = /^\d{4}$/;
							if(!regExp.test(ssn)) {
								Helper.showMessage('Invalid Search', "Search must be the last 4 digits of the SSN with or without a partial or whole Last name.", null, Ext.MessageBox.INFO);
								return false;
							}
						} else if((searchType == "EmployeeId" || searchType == "Phone" || searchType == "Corp" || searchType == "CorpFedId") && checkNum == "") {
							var param1Value = me.lookupReference('txtEmployee').getValue();
							if((param1Value == null || param1Value == "")) {
								Helper.showMessage('Error', "You must provide an SSN or a check number.", null, Ext.MessageBox.ERROR);
								return false;
							}
						} else if(searchType == "Names" && checkNum == "") {
							var param1Value = me.lookupReference('txtEmployee').getValue();
							//var param2Value = me.lookupReference('txtEmployee1').getValue();
							if((param1Value.trim() == "")) {
								Helper.showMessage('Error', "You must provide an SSN..", null, Ext.MessageBox.ERROR);
								return false;
							}
						}
						
						/*if(me.eorEmployeeId == null && checkNum == "") {
							Helper.showMessage('Error', "You must provide an SSN or a check number.", null, Ext.MessageBox.ERROR);
							return false;
						}*/
						return true;
					},
					getEorEmployeeList : function(params, isTargetssn) {
						var me = this;
						var eorEmployeeCheckSearchWindow = Ext.create('CapsPay.view.common.eoremployeesearch.EorEmployeeSearch');
						var eorEmployeeCheckSearchViewController = eorEmployeeCheckSearchWindow.getController();
						Helper.showProgressWin('Loading...','Please wait...');
						var employeeSearchCombo = me.lookupReference('empSearchCombo');
						var searchType = employeeSearchCombo.getValue();
						eorEmployeeCheckSearchViewController.lookupReference('empSearchCombo').setValue(params.searchType);
						if (params.searchType == "SSN") {
							eorEmployeeCheckSearchViewController.lookupReference('txtSSN').setValue(params.searchBy);
						} 
//						ssn = ssn.replace(/-/g, "");
						var regExp = /^\d{9}$/;
						if(regExp.test(params.searchBy)) {
							
						var eorEmployeeCheckSearchStore = eorEmployeeCheckSearchViewController.getStore('eorEmpolyeeSearchList');
						eorEmployeeCheckSearchStore.getProxy().setExtraParams(params);
						eorEmployeeCheckSearchStore.load(function(records,operation,success) {
							if (success) {
								var selectedRecord = eorEmployeeCheckSearchStore.getAt(0);
								Ext.MessageBox.hide();
								if (eorEmployeeCheckSearchStore.getCount() == 0) {
									if (!isTargetssn) {
										eorEmployeeCheckSearchWindow.destroy();
	//									Helper.showMessage('Error','No Employee found for me criteria.',null,Ext.MessageBox.ERROR);
										if (searchType == "EmployeeId") {
											Helper.showMessage('No Employee','No Employee with EmployeeId like ' + me.lookupReference('txtEmployee').getValue() + '.',null,Ext.MessageBox.ERROR);
										}else if (searchType == "SSN") {
											Helper.showMessage('No Employee','No Employee with this SSN ' + me.lookupReference('txtSSN').getValue() + '.',null,Ext.MessageBox.ERROR);
										}  else if (searchType == "SSN4LastName") {
											Helper.showMessage('No Employee','No Employee with this SSN ' + me.lookupReference('txtEmployee').getValue() + ' and Last Name with ' + me.lookupReference('txtEmployee1').getValue() + '.',null,Ext.MessageBox.ERROR);
										} else if (searchType == "Names") {
											Helper.showMessage('No Employee','No Employee with this Last Name ' + me.lookupReference('txtEmployee').getValue() + ', First Name with ' + me.lookupReference('txtEmployee1').getValue() + '.',null,Ext.MessageBox.ERROR);
										} else if (searchType == "Phone") {
											Helper.showMessage('No Employee','No Employee with phone1 like ' + me.lookupReference('txtEmployee').getValue() + '.',null,Ext.MessageBox.ERROR);
										} else if (searchType == "Corp") {
											Helper.showMessage('No Employee','No Employee with Corp Name like ' + me.lookupReference('txtEmployee').getValue() + '.',null,Ext.MessageBox.ERROR);
										} else if (searchType == "CorpFedId") {
											Helper.showMessage('No Employee','No Employee with Fed Id like ' + me.lookupReference('txtEmployee').getValue() + '.',null,Ext.MessageBox.ERROR);
										}
									}
								} else if(eorEmployeeCheckSearchStore.getCount() == 1) {
									var ssn = me.lookupReference('txtSSN').getValue();
									ssn = ssn.replace(/-/g, "");
									if (searchType == 'SSN' && selectedRecord.get('ssn') != ssn) {
										eorEmployeeCheckSearchViewController.lookupReference('eorEmployeeSearchGrid').setTitle('No exact match on the SSN. The results below match on 7 or 8 digits');
										eorEmployeeCheckSearchViewController.lookupReference('txtSSN').setValue(ssn);
									} else {
										if (isTargetssn) {
											var currentEmployee = selectedRecord.get('lastName') +', ' +selectedRecord.get('firstName');
											me.lookupReference('targetssn').setValue(selectedRecord.get('ssn'));
											me.lookupReference('txtTargetEorEmployeeId').setValue(selectedRecord.get('eorEmployeeId'));
											me.lookupReference('dspTargetEmployee').setValue(currentEmployee);
											me.lookupReference('dspTargetCorporation').setValue(selectedRecord.get('corporationName'));
											// close the window
											eorEmployeeCheckSearchWindow.destroy();
										} else {
											var currentEmployee = selectedRecord.get('lastName') +', ' +selectedRecord.get('firstName');
											me.lookupReference('txtSSN').setValue(selectedRecord.get('ssn'));
											me.lookupReference('txtEorEmployeeId').setValue(selectedRecord.get('eorEmployeeId'));
											me.lookupReference('dspCurrentEmployee').setValue(currentEmployee);
											me.lookupReference('dspCurrentCorporation').setValue(selectedRecord.get('corporationName'));
											// close the window
											eorEmployeeCheckSearchWindow.destroy();
											me.getVoidAdjustmentList();
										}
									}
								} else {
									var ssn = me.lookupReference('txtSSN').getValue();
									ssn = ssn.replace(/-/g, "");
									if (searchType == 'SSN' && selectedRecord.get('ssn') != ssn) {
										eorEmployeeCheckSearchViewController.lookupReference('eorEmployeeSearchGrid').setTitle('No exact match on the SSN. The results below match on 7 or 8 digits');
										eorEmployeeCheckSearchViewController.lookupReference('txtSSN').setValue(ssn);
									} else {
										if(params.searchType == "SSN4LastName") {
											eorEmployeeCheckSearchViewController.lookupReference('txtEmployee').setValue(me.lookupReference('txtEmployee').getValue());
											eorEmployeeCheckSearchViewController.lookupReference('txtEmployee1').setValue(me.lookupReference('txtEmployee1').getValue());
										} else if(params.searchType == "EmployeeId" || params.searchType == "Phone" || params.searchType == "Corp" || params.searchType == "CorpFedId") {
											eorEmployeeCheckSearchViewController.lookupReference('txtEmployee').setValue(params.searchBy);
										} else {
											eorEmployeeCheckSearchViewController.lookupReference('txtEmployee').setValue(me.lookupReference('txtEmployee').getValue());
											eorEmployeeCheckSearchViewController.lookupReference('txtEmployee1').setValue(me.lookupReference('txtEmployee1').getValue());
										}
									}
								}
							}
							
						});
						}
						me.lookupReference('empSearchCombo').setValue('SSN');
				    	// pass parent controller to pop up window
						eorEmployeeCheckSearchViewController.parentViewController = me;
					}
				});
