/**
 * Eor - Void / Adjustments ViewController.
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.voidadjustment.VoidAdjustmentController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.eor-voidadjustment-viewctrl',
	// requires : [ 'CapsPay.view.mainview.eor.voidadjustment.EorEmployeeSearchWin' ],

	initViewModel : function(viewModel) {
		var me = this;
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var bankAccountComboStore = this.getStore('bankAccountList');
		var projectComboStore = this.getStore('projectList');

		bankAccountComboStore.getProxy().setExtraParams({
			'eorId' : eorCmb.getValue()
		});
		projectComboStore.getProxy().setExtraParams({
			'clientId' : clientCmb.getValue(),
			'projectId' : 0,
			'isClientUser' : 0
		});
	},

	voidAdjustAfterRender : function() {
		var me = this;
		me.lookupReference('cbNetReturned').setStyle('visibility', 'hidden');
		if (!Permission.isUserAuthorized("VoidAdjustments", null)) {
			me.lookupReference('performVoidAdjustmentBtn').hide();
		}

		if (!Permission.isUserAuthorized("VoidAdjustmentsWageMove", null)) {
			me.getStore('adjustmentTypeComboList').remove(me.getStore('adjustmentTypeComboList').getAt(4));
		}
	},

	getAdjustmentBatchList : function() {
		var me = this;
		var adjustmentBatchComboStore = me.getStore('adjustmentBatchList');
		var projectCmb = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
		if (me.lookupReference('voidAdjustmentGrid').getSelectionModel().getSelection()[0] != undefined) {
			var selectedRecord = me.lookupReference('voidAdjustmentGrid').getSelectionModel().getSelection()[0].data;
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
		var performVoidAdjustmentBtn = me.lookupReference('performVoidAdjustmentBtn');
		if (performVoidAdjustmentBtn) {
			performVoidAdjustmentBtn.enable();
		}
	},

	onsSearchBtnClick : function(btn) {
		var me = this;
		// var currentForm = me.lookupReference('northVoidAdjustmentForm').getValues();
		me.getVoidAdjustmentList();
		// Ext.Msg.alert('Void/Adjustment Search Error', 'At least one search parameter must be submitted.');
	},

	onTargetEorEmployeeBtnClick : function(btn) {
		var me = this;
		me.loadEorEmployeeList(true);
		/*
		 * var empSearchComboStore = me.getStore('empSearchComboList'); // open Eor Employee search window Ext.create('CapsPay.view.mainview.eor.voidadjustment.EorEmployeeSearchWin', { staticStoreData : empSearchComboStore });
		 */
	},

	onCheckCashedCorrectChange : function(field, newVal, oldVal) {
		var me = this;
		if (field.getValue()) {
			me.lookupReference('cbNetReturned').setStyle('visibility', 'hidden');
		} else {
			me.lookupReference('cbNetReturned').setStyle('visibility', 'visible');
		}
	},

	onBeforeGridRecordSelect : function() {
	},

	onGridRecordSelect : function() {
		var me = this;
		var projectCmb = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
		var adjustmentBatchComboStore = me.getStore('adjustmentBatchList');

		if (me.lookupReference('voidAdjustmentGrid').getSelectionModel().getSelection()[0] != undefined) {
			var selectedRecord = me.lookupReference('voidAdjustmentGrid').getSelectionModel().getSelection()[0].data;
			if (projectCmb.getValue() != selectedRecord.projectId) {
				Ext.Msg.alert('Warn', 'Only payments from the same project can be selected for processing.');
			} else {
				me.getAdjustmentBatchList();
			}
		} else {
			adjustmentBatchComboStore.removeAll();
		}
	},

	onSelectedCheckBox : function(ct, column, e, t, eOpts) {
		var me = this;
		var isChecked = column.el.hasCls(Ext.baseCSSPrefix + 'grid-hd-checker-on');
		var adjustmentBatchComboStore = me.getStore('adjustmentBatchList');
		var projectCmb = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
		if (!isChecked) {
			var selectedRecord = me.lookupReference('voidAdjustmentGrid').getStore();
			if (selectedRecord.getCount() > 0) {
				var projectId = selectedRecord.getAt(0).get('projectId');
				adjustmentBatchComboStore.getProxy().setExtraParams({
					'projectId' : projectCmb.getValue() != null ? projectCmb.getValue() : projectId
				});
				adjustmentBatchComboStore.load();
			}
		} else {
			adjustmentBatchComboStore.removeAll();
		}
	},

	onRefreshBtnClick : function(btn) {
		var me = this;
		me.lookupReference('voidAdjustmentGrid').getStore().load();// Page(1);
		var performVoidAdjustmentBtn = me.lookupReference('performVoidAdjustmentBtn');
		if (performVoidAdjustmentBtn) {
			performVoidAdjustmentBtn.enable();
		}
	},

	onPerformVoidAdjustmentBtnClick : function() {
		var me = this;
		var date = new Date();
		var previousYear = date.getFullYear() - 1;
		if (me.lookupReference('voidAdjustmentGrid').getSelectionModel().getSelection()[0] != undefined) {
			var selectedRecord = me.lookupReference('voidAdjustmentGrid').getSelectionModel().getSelection()[0].data;

			var adjustmentType = me.lookupReference('adjustmentCmb').getValue();
			var targetssn = me.lookupReference('txtTargetssn').getValue();
			var targetEorEmployeeId = me.lookupReference('txtTargetEorEmployeeId').getValue();
			var rdVoidCheck = me.lookupReference('rdVoidCheck');
			var rdCheckCashedCorrect = me.lookupReference('rdCheckCashedCorrect');
			var newBatchId = me.lookupReference('cmbAdjustmentBatch').getValue();
			var processingYear = selectedRecord.payDate.substring(0, 4);
			var adjustmentReason = me.lookupReference('adjustmentReasonCmb').getValue();

			if (selectedRecord != undefined) {
				if (adjustmentType == 'WAGE_MOVE') {
					var recordsSelected = me.lookupReference('voidAdjustmentGrid').getSelectionModel().getSelection();
					if (recordsSelected == undefined || recordsSelected.length > 1) {
						Ext.Msg.alert("Error", "You must select one row in order to perform a wage move - all pay for that employee will be moved!");
					} else if (selectedRecord.eorEmployeeId == targetEorEmployeeId) {
						Ext.Msg.alert("Error", "For a Wage Move, the SSNs must be different!");
					} else {
						Ext.Msg.show({
							title : 'Confirm',
							msg : 'A Wage Move will move ALL pay (not just the selected pay-sheets) from the selected eor-employee record to the target eor-employee.  Are you sure?',
							buttons : Ext.Msg.YESNO,
							icon : Ext.Msg.QUESTION,
							fn : function(btn) {
								if (btn === 'yes') {
									me.performVoidAdjustment(me);
								} else {
									return;
								}
							}
						});
					}
				} else if (adjustmentType == 'WRONG_EMPLOYEE') {
					var recordsSelected = me.lookupReference('voidAdjustmentGrid').getSelectionModel().getSelection();
					var eorEmployeeIdArr = [];
					for (var i = 0; i < recordsSelected.length; i++ ) {
						if (recordsSelected[i].get('eorEmployeeId')) {
							eorEmployeeIdArr.push(recordsSelected[i].get('eorEmployeeId'));
						}
					}
					var sortArr = eorEmployeeIdArr.slice().sort();

					for (var i = 0; i < eorEmployeeIdArr.length - 1; i++ ) {
						if (sortArr[i + 1] != sortArr[i]) {
							Helper.showMessage('Error', "We cant do wrong eor employee adjustment with different SSN", null, Ext.MessageBox.INFO);
							return;
						}
					}
					if (targetssn == '') {
						Ext.Msg.alert("Error", "Please search for the wage-move SSN, or blank out the SSN field.");
					} else if (newBatchId == null) {
						Ext.Msg.alert("Error", "Please select a valid Adjustment Batch.");
					} else if (selectedRecord.eorEmployeeId == targetEorEmployeeId) {
						Ext.Msg.alert("Error", "For a wrong eor employee, the SSNs must be different!");
					} else if (me.lookupReference('adjustmentCmb').getValue() == "") {
						Helper.showMessage('Error', "Please select an adjustment type.", null, Ext.MessageBox.INFO);
					} else if (me.lookupReference('txtBatchNotes').getValue() == "") {
						Helper.showMessage('Error', "Please enter a note for the Batch.", null, Ext.MessageBox.INFO);
					} else if (me.lookupReference('adjustmentReasonCmb').getValue() == "" || me.lookupReference('adjustmentReasonCmb').getValue() == null) {
						Helper.showMessage('Error', "Please select an Adjustment Reason.", null, Ext.MessageBox.INFO);
					} else {
						me.performVoidAdjustment(me);
					}
				} else if (adjustmentType == null || (adjustmentType != 'WAGE_MOVE' || adjustmentType != 'WRONG_EMPLOYEE')) {
					var selectedRecord = me.lookupReference('voidAdjustmentGrid').getSelectionModel().getSelection();// [0].data;
					/*var isValidVoid = false;
					var paymentTypeArr = [];*/
					for (var i = 0; i < selectedRecord.length; i++ ) {
						if (selectedRecord[i].get('paymentStatus') != null) {
							var payDateYear = selectedRecord[i].get('payDate').substring(0, 4);

							if (selectedRecord[i].get('paymentStatus') != 'C' && rdCheckCashedCorrect.getValue() == true) {
								Ext.Msg.alert("Error", "Cannot use 'Check already cashed' with checks that are not cleared.");
								return;
							}
							
							if (rdVoidCheck.getValue() == true && (selectedRecord[i].get('paymentType') != 'D') && (selectedRecord[i].get('paymentStatus') != null) && (selectedRecord[i].get('paymentStatus') != "")) {
								Ext.Msg.alert("Error", "Cannot void checks that are cleared or voided.");
								return;
							}
							
							if ((adjustmentType != 'REISSUE_CHECK' || adjustmentType != 'REISSUE_CHECK_PRIOR_YEAR') && selectedRecord[i].get('eorStatus') == 'Closed') {
								Ext.Msg.alert("Error", "Cannot perform void/adjustment on closed period.");
								return;
							}

							if (processingYear != payDateYear) {
								Ext.Msg.alert("Error", "Cannot perform void/adjustment for multiple years.");
								return;
							}
							
							if (adjustmentReason == "" || adjustmentReason == null) {
								Helper.showMessage('Error', "Please select an Adjustment Reason.", null, Ext.MessageBox.INFO);
								return;
							}
						}
						isValidVoid = true;
					}
					if (newBatchId == null) {
						Ext.Msg.alert("Error", "Please select a valid Adjustment Batch.");
						return;
					} else {
						if (me.isValidVoidAdjust()) {
							me.performVoidAdjustment(me);
						}
					}
				}
			}
		} else {
			Ext.Msg.alert("Error", "No rows are selected!");
		}
	},

	performVoidAdjustment : function(me) {
		var selectedRecords = me.lookupReference('voidAdjustmentGrid').getSelectionModel().getSelection();// [0].data;
		var paySheetIds = "";
		for (var i = 0; i < selectedRecords.length; i++ ) {
			if (selectedRecords[i].get('paySheetId')) {
				if (paySheetIds.length > 0) {
					paySheetIds = paySheetIds + ",";
				}
				paySheetIds = paySheetIds + selectedRecords[i].get('paySheetId');
			}
		}
		var adjustmentType = me.lookupReference('adjustmentCmb').getValue();
		var newBatchId = me.lookupReference('cmbAdjustmentBatch').getValue();
		var targetEmployeeId = me.lookupReference('dspTargetEmployee').getValue();
		var voidCheckRd = me.lookupReference('rdVoidCheck').getValue() == true ? 1 : 0;
		var rdCheckCashedCorrect = me.lookupReference('rdCheckCashedCorrect').getValue() == true ? 1 : 0;
		var rdCheckCashedWrong = me.lookupReference('rdCheckCashedWrong').getValue() == true ? 1 : 0;
		var isUseOriginalResidentGeoCode = me.lookupReference('cbOrigResidentAddress').getValue() == true ? 1 : 0;
		var isUseOriginalFederalStateW4 = me.lookupReference('cbOrigFedStateW4').getValue() == true ? 1 : 0;
		var isRefundOriginalFees = me.lookupReference('cbRefundOrigFees').getValue() == true ? 1 : 0;
		var isForceMtfRefund = me.lookupReference('cbForceMTFRefund').getValue() == true ? 1 : 0;
		var isForceGarnishmentsRefund = me.lookupReference('cbForceGarnishmentsRefund').getValue() == true ? 1 : 0;
		var isReduceFwtToAvoidRecoup = me.lookupReference('cbReduceFwtToAvoidRecoup').getValue() == true ? 1 : 0;
		var isReduceSwtToAvoidRecoup = me.lookupReference('cbReduceSwtToAvoidRecoup').getValue() == true ? 1 : 0;
		var isNetReturned = me.lookupReference('cbNetReturned').getValue() == true ? 1 : 0;
		var batchNotes = me.lookupReference('txtBatchNotes').getValue();
		var customerNotes = me.lookupReference('txtCustomerNotes').getValue();
		var isPensionAdjustment = me.lookupReference('cbIsPensionAdjustment').getValue() == true ? 1 : 0;
		var isDoNotReCalculateEmployerTaxes = me.lookupReference('cbDoNotReCalculateEmployerTaxes').getValue() == true ? 1 : 0;
		var isDoNotReCalculateEmployeeTaxes = me.lookupReference('cbDoNotReCalculateEmployeeTaxes').getValue() == true ? 1 : 0;
		var isDoNotReCalculateWorkersComp = me.lookupReference('cbDoNotReCalculateWorkersComp').getValue() == true ? 1 : 0;
		var isDoNotReCalculateHandlingFees = me.lookupReference('cbDoNotReCalculateHandlingFees').getValue() == true ? 1 : 0;
		var isCheckReissue = 0;
		var voidType = null;
		var adjustmentReason = me.lookupReference('adjustmentReasonCmb').getValue();
		if (voidCheckRd == 1) {
			voidType = 'Void';
		} else if (rdCheckCashedCorrect == 1) {
			voidType = 'ChkCashed';
		} else if (rdCheckCashedWrong == 1) {
			voidType = 'ChkCashedW';
		}
		if (adjustmentType == 'REISSUE_CHECK' || adjustmentType == 'REISSUE_CHECK_PRIOR_YEAR') {
			isCheckReissue = 1;
		}
		if (adjustmentType == 'WAGE_MOVE') {
			var paramsObject = {
				paySheetId : selectedRecords[0].getData().paySheetId,
				userId : Helper.getLoginUserId(),
				adjustmentType : adjustmentType,
				batchNotes : batchNotes,
				customerNotes : customerNotes,
				targetEorEmployeeId : me.lookupReference('txtTargetEorEmployeeId').getValue(),
				targetSsn : me.lookupReference('txtTargetssn').getValue(),
				isPensionAdjustment : isPensionAdjustment
			};
			me.sendAjaxRequest('voidAdjustmentController/performWageMove', paramsObject, me.lookupReference('northVoidAdjustmentForm'), me.lookupReference('voidAdjustmentGrid'), true);

		} else if (adjustmentType == 'WRONG_EMPLOYEE') {
			var paramsObject = {
				batchId : newBatchId,
				paySheetId : paySheetIds,
				userId : Helper.getLoginUserId(),
				isNegativeOnly : 0,
				negativeType : voidCheckRd == 1 ? voidCheckRd : rdCheckCashedCorrect,
				adjustmentType : adjustmentType,
				isUseOriginalResidentGeoCode : isUseOriginalResidentGeoCode,
				isUseOriginalFederalStateW4 : isUseOriginalFederalStateW4,
				isRefundOriginalFees : isRefundOriginalFees,
				isForceMtfRefund : isForceMtfRefund,
				isForceGarnishmentsRefund : isForceGarnishmentsRefund,
				isReduceFwtToAvoidRecoup : isReduceFwtToAvoidRecoup,
				isReduceSwtToAvoidRecoup : isReduceSwtToAvoidRecoup,
				isNetReturned : isNetReturned,
				voidType : voidType,
				batchNotes : batchNotes,
				customerNotes : customerNotes,
				targetEorEmployeeId : me.lookupReference('txtTargetEorEmployeeId').getValue(),
				targetSsn : me.lookupReference('txtTargetssn').getValue(),
				isPensionAdjustment : isPensionAdjustment,
				adjustmentReason : adjustmentReason
			};
			me.sendAjaxRequestforWrongEmployee('voidAdjustmentController/performWrongEmployee', paramsObject, me.lookupReference('northVoidAdjustmentForm'), me.lookupReference('voidAdjustmentGrid'), true, newBatchId);

		} else {
			var paramsObject = {
				paySheetIds : paySheetIds,
				batchId : newBatchId,
				userId : Helper.getLoginUserId(),
				isNegativeOnly : adjustmentType == 'CUSTOMER_VOID' ? 1 : 0,
				negativeType : voidCheckRd == 1 ? voidCheckRd : rdCheckCashedCorrect,// negativeType,
				adjustmentType : adjustmentType,
				isForceGarnishmentsRefund : isForceGarnishmentsRefund,
				isUseOriginalResidentGeoCode : isUseOriginalResidentGeoCode,
				isUseOriginalFederalStateW4 : isUseOriginalFederalStateW4,
				isRefundOriginalFees : isRefundOriginalFees,
				isForceMtfRefund : isForceMtfRefund,
				isReduceFwtToAvoidRecoup : isReduceFwtToAvoidRecoup,
				isReduceSwtToAvoidRecoup : isReduceSwtToAvoidRecoup,
				isCheckReissue : isCheckReissue, // isCheckReissue,
				isNetReturned : isNetReturned,
				targetEmployeeId : null,// targetEmployeeId,
				targetSsn : '', // targetSsn
				voidType : voidType,
				batchNotes : batchNotes,
				customerNotes : customerNotes,
				isPensionAdjustment : isPensionAdjustment,
				isDoNotReCalculateEmployerTaxes : isDoNotReCalculateEmployerTaxes,
				isDoNotReCalculateEmployeeTaxes : isDoNotReCalculateEmployeeTaxes,
				isDoNotReCalculateWorkersComp : isDoNotReCalculateWorkersComp,
				isDoNotReCalculateHandlingFees : isDoNotReCalculateHandlingFees,
				adjustmentReason : adjustmentReason
			};
			me.sendPerformVoidAdjustAjaxRequest('voidAdjustmentController/performVoidAdjustment', paramsObject, me.lookupReference('northVoidAdjustmentForm'), me.lookupReference('voidAdjustmentGrid'), newBatchId);
		}
		me.lookupReference('performVoidAdjustmentBtn').disable();
	},

	isValidVoidAdjust : function() {
		var me = this;
		var hasWageMovePriv = Permission.isUserAuthorized("VoidAdjustmentsWageMove");
		if (me.lookupReference('adjustmentCmb').getValue() == "") {
			Helper.showMessage('Error', "Please select an adjustment type.", null, Ext.MessageBox.INFO);
			return false;
		}
		if (me.lookupReference('adjustmentCmb').getValue() == "WAGE_MOVE" && !hasWageMovePriv) {
			Helper.showMessage('Error', "You are not authorized to perform a Wage Move.", null, Ext.MessageBox.INFO);
			return false;
		}
		if (me.lookupReference('cmbAdjustmentBatch').getValue() == '' && me.lookupReference('adjustmentCmb').getValue() != "WAGE_MOVE") {
			Helper.showMessage('Error', "Please select a valid Adjustment Batch.", null, Ext.MessageBox.INFO);
			return false;
		}
		if (me.lookupReference('txtBatchNotes').getValue() == "") {
			Helper.showMessage('Error', "Please enter a note for the Batch.", null, Ext.MessageBox.INFO);
			return false;
		}
		if (me.lookupReference('adjustmentReasonCmb').getValue() == "" || me.lookupReference('adjustmentReasonCmb').getValue() == null) {
			Helper.showMessage('Error', "Please select an Adjustment Reason.", null, Ext.MessageBox.INFO);
			return false;
		}
		return true;
	},

	sendPerformVoidAdjustAjaxRequest : function(serviceUrl, paramsObject, currentForm, currentGrid, newBatchId) {
		var me = this;
		// /Ext.Ajax.setTimeout(360000);
		Ext.Ajax.request({
			url : serviceUrl,
			timeout : 360000, // 120 seconds
			method : 'POST',
			params : paramsObject,
			// jsonData : formValues,
			success : function(response) {
				var result = null;
				if (response.responseText != "") {
					result = response.responseText;
				} else {
					result = 'Adjustment(s) created in batch ' + newBatchId;
				}
				try {
					Ext.Msg.show({
						title : 'Void/Adjustments',
						msg : result,
						buttons : Ext.Msg.OK,
						fn : function(btn) {
							if (btn === 'ok') {
								me.reloadGrid(currentGrid, currentForm);
								me.lookupReference('southVoidAdjustmentForm').reset();
								me.lookupReference('cbIsPensionAdjustment').disable();
								var timecardView = Ext.ComponentQuery.query('batch-timecard')[0];
								if (timecardView != undefined) {
									var timecardController = timecardView.getController();
									timecardController.getTimecardList();
									Ext.MessageBox.hide();
									timecardController.setButtonsDisabled();
								}
							} else {
								return;
							}
						}
					});
				} catch (ex) {
					// Hide the progress bar upon success of operation
					Ext.MessageBox.hide();
					Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
				}
			},
			failure : function(response) {
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				} else {
					//Ext.Msg.alert('Whoops', 'Something wrong happened!');
				}
			}
		});
	},

	sendAjaxRequestforWrongEmployee : function(serviceUrl, paramsObject, currentForm, currentGrid, isReloadGrid, newBatchId) {
		var me = this;
		// /Ext.Ajax.setTimeout(360000);
		Ext.Ajax.request({
			url : serviceUrl,
			timeout : 360000, // 120 seconds
			method : 'POST',
			params : paramsObject,
			// jsonData : formValues,
			success : function(response) {
				if (response.responseText != "") {
					result = response.responseText;
				} else {
					result = 'Adjustment(s) created in batch ' + newBatchId;
				}
				try {
					Ext.Msg.show({
						title : 'Void/Adjustments',
						msg : result,
						buttons : Ext.Msg.OK,
						fn : function(btn) {
							if (btn === 'ok') {
								me.reloadGrid(currentGrid, currentForm);
								me.lookupReference('southVoidAdjustmentForm').reset();
							} else {
								return;
							}
						}
					});
				} catch (ex) {
					// Hide the progress bar upon success of operation
					Ext.MessageBox.hide();
					Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
				}
			},
			failure : function(response) {
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				} else {
					//Ext.Msg.alert('Whoops', 'Something wrong happened!');
				}
			}
		});
	},

	reloadGrid : function(grid, form) {
		var me = this;
		grid.getStore().loadPage(1);
		// me.lookupReference('voidAdjustmentGrid').getStore().load();
		me.lookupReference('performVoidAdjustmentBtn').enable();
		form.reset();
	},

	sendAjaxRequest : function(serviceUrl, paramsObject, currentForm, currentGrid, isReloadGrid) {
		var me = this;
		// /Ext.Ajax.setTimeout(360000);
		Ext.Ajax.request({
			url : serviceUrl,
			timeout : 360000, // 120 seconds
			method : 'POST',
			params : paramsObject,
			// jsonData : formValues,
			success : function(response) {
				if (response.responseText != "") {
					result = Ext.decode(response.responseText);
				}
				try {
					Ext.Msg.show({
						title : 'Void/Adjustments',
						msg : 'Wage Move completed in original batches ',
						buttons : Ext.Msg.OK,
						fn : function(btn) {
							if (btn === 'ok') {
								me.reloadGrid(currentGrid, currentForm);
								me.lookupReference('southVoidAdjustmentForm').reset();
							} else {
								return;
							}
						}
					});
				} catch (ex) {
					// Hide the progress bar upon success of operation
					Ext.MessageBox.hide();
					Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
				}
			},
			failure : function(response) {
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				} else {
					//Ext.Msg.alert('Whoops', 'Something wrong happened!');
				}
			}
		});
	},
	
	onAdjustmentTypeComboSelect : function(cmb, record, eOpts) {
		var me = this;
		var adjustmentType = cmb.getValue();
		/*
		 * var cbBilling = me.lookupReference('cbBilling'); var cbEOR = me.lookupReference('cbEOR');
		 */
		var cbForceGarnishmentsRefund = me.lookupReference('cbForceGarnishmentsRefund');
		var cbOrigFedStateW4 = me.lookupReference('cbOrigFedStateW4');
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
		var cbIsPensionAdjustment = me.lookupReference('cbIsPensionAdjustment');
		var cbDoNotReCalculateEmployerTaxes = me.lookupReference('cbDoNotReCalculateEmployerTaxes');
		var cbDoNotReCalculateEmployeeTaxes = me.lookupReference('cbDoNotReCalculateEmployeeTaxes');
		var cbDoNotReCalculateWorkersComp = me.lookupReference('cbDoNotReCalculateWorkersComp');
		var cbDoNotReCalculateHandlingFees = me.lookupReference('cbDoNotReCalculateHandlingFees');

		if (adjustmentType == 'CUSTOMER_VOID' || adjustmentType == 'CREDIT_DEBIT' || adjustmentType == 'REISSUE_CHECK' || adjustmentType == 'REISSUE_CHECK_PRIOR_YEAR' || adjustmentType == 'WRONG_EMPLOYEE' || adjustmentType == 'CUSTOM_CREDIT_DEBIT') {
			cmbAdjustmentBatch.show();
			dspAdjustmentBatch.hide();
			targetSSNAllowed.hide();
		}

		if (adjustmentType == 'CUSTOMER_VOID') {
			/*
			 * cbBilling.disable(); cbBilling.setValue(true); cbEOR.disable(); cbEOR.setValue(true);
			 */

			cbOrigFedStateW4.enable();
			cbOrigFedStateW4.setValue(true);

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
			cbForceGarnishmentsRefund.enable();
			cbForceGarnishmentsRefund.setValue(false);
			me.lookupReference('cbNetReturned').setStyle('visibility', 'hidden');
			cbIsPensionAdjustment.disable();
			cbDoNotReCalculateEmployerTaxes.disable();
			cbDoNotReCalculateEmployerTaxes.setValue(false);
			cbDoNotReCalculateEmployeeTaxes.disable();
			cbDoNotReCalculateEmployeeTaxes.setValue(false);
			cbDoNotReCalculateWorkersComp.disable();
			cbDoNotReCalculateWorkersComp.setValue(false);
			cbDoNotReCalculateHandlingFees.disable();
			cbDoNotReCalculateHandlingFees.setValue(false);

		} else if (adjustmentType == 'CREDIT_DEBIT') {
			/*
			 * cbBilling.enable(); cbBilling.setValue(true); cbEOR.enable(); cbEOR.setValue(true);
			 */

			cbOrigFedStateW4.enable();
			cbOrigFedStateW4.setValue(true);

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
			cbForceGarnishmentsRefund.enable();
			cbForceGarnishmentsRefund.setValue(false);
			me.lookupReference('cbNetReturned').setStyle('visibility', 'visible');
			cbIsPensionAdjustment.enable();
			cbDoNotReCalculateEmployerTaxes.disable();
			cbDoNotReCalculateEmployerTaxes.setValue(false);
			cbDoNotReCalculateEmployeeTaxes.disable();
			cbDoNotReCalculateEmployeeTaxes.setValue(false);
			cbDoNotReCalculateWorkersComp.disable();
			cbDoNotReCalculateWorkersComp.setValue(false);
			cbDoNotReCalculateHandlingFees.disable();
			cbDoNotReCalculateHandlingFees.setValue(false);

		} else if (adjustmentType == 'CUSTOM_CREDIT_DEBIT') {
			/*
			 * cbBilling.enable(); cbBilling.setValue(true); cbEOR.enable(); cbEOR.setValue(true);
			 */

			cbOrigFedStateW4.enable();
			cbOrigFedStateW4.setValue(true);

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
			cbForceGarnishmentsRefund.enable();
			cbForceGarnishmentsRefund.setValue(false);
			me.lookupReference('cbNetReturned').setStyle('visibility', 'visible');
			cbIsPensionAdjustment.disable();
			cbIsPensionAdjustment.setValue(false);
			cbDoNotReCalculateEmployerTaxes.enable();
			cbDoNotReCalculateEmployeeTaxes.enable();
			cbDoNotReCalculateWorkersComp.enable();
			cbDoNotReCalculateHandlingFees.enable();

		} else if (adjustmentType == 'REISSUE_CHECK' || adjustmentType == 'REISSUE_CHECK_PRIOR_YEAR') {
			/*
			 * cbBilling.disable(); cbBilling.setValue(false); cbEOR.disable(); cbEOR.setValue(false);
			 */

			cbOrigFedStateW4.disable();
			cbOrigFedStateW4.setValue(false);

			cbRefundOrigFees.disable();
			cbRefundOrigFees.setValue(false);

			cbOrigResidentAddress.disable();
			cbOrigResidentAddress.setValue(false);

			rdVoidCheck.disable();
			rdVoidCheck.setValue(true);
			rdCheckCashedCorrect.disable();
			rdCheckCashedCorrect.setValue(false);
			rdCheckCashedWrong.setValue(false);
			rdCheckCashedWrong.hide();

			cbReduceFwtToAvoidRecoup.disable();
			cbReduceFwtToAvoidRecoup.setValue(false);
			cbReduceSwtToAvoidRecoup.disable();
			cbReduceSwtToAvoidRecoup.setValue(false);
			cbForceMTFRefund.disable();
			cbForceMTFRefund.setValue(false);
			cbForceGarnishmentsRefund.disable();
			cbForceGarnishmentsRefund.setValue(false);
			me.lookupReference('cbNetReturned').setStyle('visibility', 'hidden');
			cbIsPensionAdjustment.disable();
			cbDoNotReCalculateEmployerTaxes.disable();
			cbDoNotReCalculateEmployerTaxes.setValue(false);
			cbDoNotReCalculateEmployeeTaxes.disable();
			cbDoNotReCalculateEmployeeTaxes.setValue(false);
			cbDoNotReCalculateWorkersComp.disable();
			cbDoNotReCalculateWorkersComp.setValue(false);
			cbDoNotReCalculateHandlingFees.disable();
			cbDoNotReCalculateHandlingFees.setValue(false);
		} else if (adjustmentType == 'WRONG_EMPLOYEE') {
			/*
			 * cbBilling.enable(); cbBilling.setValue(true); cbEOR.enable(); cbEOR.setValue(true);
			 */
			var selectedRecord = null;

			try {
				selectedRecord = me.lookupReference('voidAdjustmentGrid').getSelectionModel().getSelection()[0].data;
			} catch (e) {
			}
			cbOrigFedStateW4.enable();
			cbOrigFedStateW4.setValue(true);

			cbRefundOrigFees.enable();
			cbRefundOrigFees.setValue(true);

			cbOrigResidentAddress.enable();
			cbOrigResidentAddress.setValue(true);

			rdVoidCheck.enable();

			if (selectedRecord != null && (selectedRecord.paymentStatus == null || selectedRecord.paymentStatus == undefined || selectedRecord.paymentStatus.trim() == '')) {
				rdCheckCashedCorrect.disable();
				rdCheckCashedWrong.disable();
				rdVoidCheck.setValue(true);
				rdCheckCashedCorrect.setValue(false);
				rdCheckCashedWrong.setValue(false);
			} else {
				rdCheckCashedCorrect.enable();
				rdCheckCashedWrong.enable();
				rdVoidCheck.setValue(false);
				rdCheckCashedCorrect.setValue(true);
				rdCheckCashedWrong.setValue(false);
			}
			rdCheckCashedWrong.show();
			targetSSNAllowed.show();
			cbReduceFwtToAvoidRecoup.disable();
			cbReduceFwtToAvoidRecoup.setValue(false);
			cbReduceSwtToAvoidRecoup.disable();
			cbReduceSwtToAvoidRecoup.setValue(false);
			cbForceMTFRefund.enable();
			cbForceMTFRefund.setValue(false);
			cbForceGarnishmentsRefund.enable();
			cbForceGarnishmentsRefund.setValue(false);
			me.lookupReference('cbNetReturned').setStyle('visibility', 'visible');
			cbIsPensionAdjustment.disable();
			cbDoNotReCalculateEmployerTaxes.disable();
			cbDoNotReCalculateEmployerTaxes.setValue(false);
			cbDoNotReCalculateEmployeeTaxes.disable();
			cbDoNotReCalculateEmployeeTaxes.setValue(false);
			cbDoNotReCalculateWorkersComp.disable();
			cbDoNotReCalculateWorkersComp.setValue(false);
			cbDoNotReCalculateHandlingFees.disable();
			cbDoNotReCalculateHandlingFees.setValue(false);
		} else if (adjustmentType == 'WAGE_MOVE') {
			/*
			 * cbBilling.disable(); cbBilling.setValue(false); cbEOR.disable(); cbEOR.setValue(true);
			 */

			cbOrigFedStateW4.disable();
			cbOrigFedStateW4.setValue(false);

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
			//			isNetReturned.hide();
			//			dspBlank.show();
			targetSSNAllowed.show();

			cbReduceFwtToAvoidRecoup.enable();
			cbReduceFwtToAvoidRecoup.setValue(true);
			cbReduceSwtToAvoidRecoup.enable();
			cbReduceSwtToAvoidRecoup.setValue(true);
			cbForceMTFRefund.disable();
			cbForceMTFRefund.setValue(false);
			cbForceGarnishmentsRefund.disable();
			cbForceGarnishmentsRefund.setValue(false);

			cmbAdjustmentBatch.hide();
			dspAdjustmentBatch.show();
			me.lookupReference('cbNetReturned').setStyle('visibility', 'hidden');
			cbIsPensionAdjustment.disable();
			cbDoNotReCalculateEmployerTaxes.disable();
			cbDoNotReCalculateEmployerTaxes.setValue(false);
			cbDoNotReCalculateEmployeeTaxes.disable();
			cbDoNotReCalculateEmployeeTaxes.setValue(false);
			cbDoNotReCalculateWorkersComp.disable();
			cbDoNotReCalculateWorkersComp.setValue(false);
			cbDoNotReCalculateHandlingFees.disable();
			cbDoNotReCalculateHandlingFees.setValue(false);
		}
	},

	onTargetEnterKeyPressed : function(field, e) {
		var me = this;
		if (e.getKey() == e.ENTER) {
			me.loadEorEmployeeList(true);
		}
	},

	onEnterKeyPressedVoidAdjust : function(field, e) {
		var me = this;
		if (e.getKey() == e.ENTER) {
			me.getVoidAdjustmentList();
		}
	},

	getVoidAdjustmentList : function(selectedRecord) {
		var me = this;
		var currentForm = me.lookupReference('northVoidAdjustmentForm').getValues();
		var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var adjustmentType = me.lookupReference('adjustmentCmb').getValue();
		var voidAdjustmentListStore = me.getStore('voidAdjustmentList');
		if (!Ext.isEmpty(currentForm.batchIdFrom) && Ext.isEmpty(currentForm.batchIdTo)) {
			currentForm.batchIdTo = currentForm.batchIdFrom;
		}
		if (!Ext.isEmpty(currentForm.invoiceGroupIdFrom) && Ext.isEmpty(currentForm.invoiceGroupIdTo)) {
			currentForm.invoiceGroupIdTo = currentForm.invoiceGroupIdFrom;
		}
		if (!Ext.isEmpty(currentForm.checkNumberFrom) && Ext.isEmpty(currentForm.checkNumberTo)) {
			currentForm.checkNumberTo = currentForm.checkNumberFrom;
		}
		if (!Ext.isEmpty(currentForm.payDateFrom) && Ext.isEmpty(currentForm.payDateTo)) {
			currentForm.payDateTo = currentForm.payDateFrom;
		}

		if (Ext.isEmpty(currentForm.eorEmployeeId) && Ext.isEmpty(currentForm.projectId) && Ext.isEmpty(currentForm.officeId) && Ext.isEmpty(currentForm.bankId) && Ext.isEmpty(currentForm.invoiceGroupIdFrom) && Ext.isEmpty(currentForm.invoiceGroupIdTo) && Ext.isEmpty(currentForm.batchIdFrom)
				&& Ext.isEmpty(currentForm.batchIdTo) && Ext.isEmpty(currentForm.checkNumberFrom) && Ext.isEmpty(currentForm.checkNumberTo) && Ext.isEmpty(currentForm.payDateFrom) && Ext.isEmpty(currentForm.payDateTo)) {
			Ext.Msg.alert("Void/Adjustment Search Error", "At least one search parameter must be submitted.");
			return;
		}
		if (clientCmb) {
			voidAdjustmentListStore.getProxy().setExtraParams({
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
				'isReIssuechecks' : (adjustmentType == "REISSUE_CHECK" || adjustmentType == "REISSUE_CHECK_PRIOR_YEAR") ? 1 : 0
			});
			voidAdjustmentListStore.load(function(records, operation, success) {
				if (success) {
					Ext.MessageBox.hide();
					var employeeSearchView = Ext.ComponentQuery.query('eorEmployeeSearchWindow')[0];
					if (employeeSearchView != undefined) {
						employeeSearchView.destroy();
					}
					me.lookupReference('southVoidAdjustmentForm').reset();
					if (voidAdjustmentListStore.getCount() < 1) {
						Ext.Msg.alert("Void/Adjustments", "No qualifying records were found! Recheck your search criteria, changes can only be made on Payments in the current calendar year.");
					}
				}
			});
		} else {
			Ext.MessageBox.hide();
			var employeeSearchView = Ext.ComponentQuery.query('eorEmployeeSearchWindow')[0];
			if (employeeSearchView != undefined) {
				employeeSearchView.destroy();
			}
			voidAdjustmentListStore.removeAll();
		}
		/*
		 * } else { Helper.showMessage('Error', "You must select an SSN", null, Ext.MessageBox.ERROR); }
		 */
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
		} else if (empSerch == 'Phone' || empSerch == 'Corp' || empSerch == 'CorpFedId') {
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
		var params = {
			'eorId' : eorId,
			'searchType' : searchType,
			'searchBy' : ''
		};
		if (isTargetssn) {
			var ssn = me.lookupReference('txtTargetssn').getValue();
			ssn = ssn.replace(/-/g, "");
			params.searchBy = ssn;
			me.getEorEmployeeList(params, isTargetssn);
		} else {
			if (employeeSearchCombo.getRawValue().trim().length < 0) {
				Helper.showMessage('Info', "At least one parameter must be selected.", null, Ext.MessageBox.INFO);
				return false;
			}
			if (searchType == "SSN") {
				var ssn = me.lookupReference('txtSSN').getValue();
				ssn = ssn.replace(/-/g, "");
				var regExp = /^\d{9}$/;
				if (!regExp.test(ssn)) {
					Helper.showMessage('Invalid Search', "Search must be a valid SSN with 9 digits.", null, Ext.MessageBox.INFO);
					return;
				}
				params.searchBy = ssn;
				me.getEorEmployeeList(params, false);
			} else if (searchType == "SSN4LastName") {
				var ssn = me.lookupReference('txtEmployee').getValue();
				var lastName = me.lookupReference('txtEmployee1').getValue();
				lastName = lastName.replace(/'/g, "''");
				ssn = ssn.replace(/-/g, "");
				var regExp = /^\d{4}$/;
				if (!regExp.test(ssn)) {
					Helper.showMessage('Invalid Search', "Search must be the last 4 digits of the SSN with or without a partial or whole Last name.", null, Ext.MessageBox.INFO);
					return;
				}
				params.searchBy = ssn + '' + lastName;
				me.getEorEmployeeList(params, false);// ssn n lastname
			} else if (searchType == "Phone") {
				var phone = me.lookupReference('txtEmployee').getValue();
				params.searchBy = phone;
				me.getEorEmployeeList(params, false);
			} else if (searchType == "Corp") {
				var corporation = me.lookupReference('txtEmployee').getValue();
				params.searchBy = corporation;
				me.getEorEmployeeList(params, false);
			} else if (searchType == "CorpFedId") {
				var corporationFedId = me.lookupReference('txtEmployee').getValue();
				params.searchBy = corporationFedId;
				me.getEorEmployeeList(params, false);
			} else {
				var lastName = me.lookupReference('txtEmployee').getValue();
				var firstName = me.lookupReference('txtEmployee1').getValue();
				lastName = lastName.replace(/'/g, "''");
				firstName = firstName.replace(/'/g, "''");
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

		if (searchType == "SSN" && checkNum == "") {
			var ssn = me.lookupReference('txtSSN').getValue();
			ssn = ssn.replace(/-/g, "").replace(/_/g, "");
			if ((ssn == null || ssn == "")) {
				Helper.showMessage('Error', "You must provide an SSN", null, Ext.MessageBox.ERROR);
				return false;
			}
			var regExp = /^\d{9}$/;
			if (!regExp.test(ssn)) {
				Helper.showMessage('Invalid Search', "Search must be a valid SSN with 9 digits.", null, Ext.MessageBox.INFO);
				return false;
			}
		} else if (searchType == "SSN4LastName" && checkNum == "") {
			var ssn = me.lookupReference('txtEmployee').getValue();
			// var lastName = me.lookupReference('txtEmployee1').getValue();
			if ((ssn == null || ssn == "")) {
				Helper.showMessage('Error', "You must provide an SSN", null, Ext.MessageBox.ERROR);
				return false;
			}
			ssn = ssn.replace(/-/g, "");
			var regExp = /^\d{4}$/;
			if (!regExp.test(ssn)) {
				Helper.showMessage('Invalid Search', "Search must be the last 4 digits of the SSN with or without a partial or whole Last name.", null, Ext.MessageBox.INFO);
				return false;
			}
		} else if ((searchType == "Phone" || searchType == "Corp" || searchType == "CorpFedId") && checkNum == "") {
			var param1Value = me.lookupReference('txtEmployee').getValue();
			if ((param1Value == null || param1Value == "")) {
				Helper.showMessage('Error', "You must provide an SSN or a check number.", null, Ext.MessageBox.ERROR);
				return false;
			}
		} else if (searchType == "Names" && checkNum == "") {
			var param1Value = me.lookupReference('txtEmployee').getValue();
			// var param2Value = me.lookupReference('txtEmployee1').getValue();
			if ((param1Value.trim() == "")) {
				Helper.showMessage('Error', "You must provide an SSN..", null, Ext.MessageBox.ERROR);
				return false;
			}
		}
		/*
		 * if(me.eorEmployeeId == null && checkNum == "") { Helper.showMessage('Error', "You must provide an SSN or a check number.", null, Ext.MessageBox.ERROR); return false; }
		 */
		return true;
	},
	getEorEmployeeList : function(params, isTargetssn) {
		var me = this;
		var eorEmployeeCheckSearchWindow = Ext.create('CapsPay.view.common.eoremployeesearch.EorEmployeeSearch');
		var eorEmployeeCheckSearchViewController = eorEmployeeCheckSearchWindow.getController();
		var employeeSearchCombo = me.lookupReference('empSearchCombo');
		var searchType = employeeSearchCombo.getValue();
		eorEmployeeCheckSearchViewController.lookupReference('empSearchCombo').setValue(params.searchType);
		eorEmployeeCheckSearchViewController.isTargetSsn = isTargetssn;
		if (params.searchType == "SSN") {
			eorEmployeeCheckSearchViewController.lookupReference('txtSSN').setValue(params.searchBy);
		}
		// ssn = ssn.replace(/-/g, "");
		Helper.showProgressWin('Loading...', 'Please wait...');
		var eorEmployeeCheckSearchStore = eorEmployeeCheckSearchViewController.getStore('eorEmpolyeeSearchList');
		eorEmployeeCheckSearchStore.getProxy().setExtraParams(params);
		eorEmployeeCheckSearchStore.load(function(records, operation, success) {
			if (success) {
				var selectedRecord = eorEmployeeCheckSearchStore.getAt(0);

				if (eorEmployeeCheckSearchStore.getCount() == 0) {
					Ext.MessageBox.hide();
					eorEmployeeCheckSearchWindow.destroy();
					if (!isTargetssn) {
						// Helper.showMessage('Error','No Employee found for me criteria.',null,Ext.MessageBox.ERROR);
						if (searchType == "SSN") {
							Helper.showMessage('No Employee', 'No Employee with this SSN ' + me.lookupReference('txtSSN').getValue() + '.', null, Ext.MessageBox.ERROR);
						} else if (searchType == "SSN4LastName") {
							Helper.showMessage('No Employee', 'No Employee with this SSN ' + me.lookupReference('txtEmployee').getValue() + ' and Last Name with ' + me.lookupReference('txtEmployee1').getValue() + '.', null, Ext.MessageBox.ERROR);
						} else if (searchType == "Names") {
							Helper.showMessage('No Employee', 'No Employee with this Last Name ' + me.lookupReference('txtEmployee').getValue() + ', First Name with ' + me.lookupReference('txtEmployee1').getValue() + '.', null, Ext.MessageBox.ERROR);
						} else if (searchType == "Phone") {
							Helper.showMessage('No Employee', 'No Employee with phone1 like ' + me.lookupReference('txtEmployee').getValue() + '.', null, Ext.MessageBox.ERROR);
						} else if (searchType == "Corp") {
							Helper.showMessage('No Employee', 'No Employee with Corp Name like ' + me.lookupReference('txtEmployee').getValue() + '.', null, Ext.MessageBox.ERROR);
						} else if (searchType == "CorpFedId") {
							Helper.showMessage('No Employee', 'No Employee with Fed Id like ' + me.lookupReference('txtEmployee').getValue() + '.', null, Ext.MessageBox.ERROR);
						}
					} else {
						Helper.showMessage('No Employee', 'No Employee with this SSN ' + me.lookupReference('txtTargetssn').getValue() + '.', null, Ext.MessageBox.ERROR);
					}
				} else if (eorEmployeeCheckSearchStore.getCount() == 1) {
					if (isTargetssn) {
						var ssn = me.lookupReference('txtTargetssn').getValue();
						ssn = ssn.replace(/-/g, "");
						if (searchType == 'SSN' && selectedRecord.get('ssn') != ssn) {
							Ext.MessageBox.hide();
							eorEmployeeCheckSearchViewController.lookupReference('eorEmployeeSearchGrid').setTitle('No exact match on the SSN. The results below match on 7 or 8 digits');
							eorEmployeeCheckSearchViewController.lookupReference('txtSSN').setValue(ssn);
						} else {
							Ext.MessageBox.hide();
							var currentEmployee = selectedRecord.get('lastName') + ', ' + selectedRecord.get('firstName');
							me.lookupReference('txtTargetssn').setValue(selectedRecord.get('ssn'));
							me.lookupReference('txtTargetEorEmployeeId').setValue(selectedRecord.get('eorEmployeeId'));
							me.lookupReference('dspTargetEmployee').setValue(currentEmployee);
							me.lookupReference('dspTargetCorporation').setValue(selectedRecord.get('corporationName'));
							// close the window
							eorEmployeeCheckSearchWindow.destroy();
						}
					} else {
						var ssn = me.lookupReference('txtSSN').getValue();
						ssn = ssn.replace(/-/g, "");
						if (searchType == 'SSN' && selectedRecord.get('ssn') != ssn) {
							Ext.MessageBox.hide();
							eorEmployeeCheckSearchViewController.lookupReference('eorEmployeeSearchGrid').setTitle('No exact match on the SSN. The results below match on 7 or 8 digits');
							eorEmployeeCheckSearchViewController.lookupReference('txtSSN').setValue(ssn);
						} else {
							var currentEmployee = selectedRecord.get('lastName') + ', ' + selectedRecord.get('firstName');
							me.lookupReference('txtSSN').setValue(selectedRecord.get('ssn'));
							me.lookupReference('txtEorEmployeeId').setValue(selectedRecord.get('eorEmployeeId'));
							me.lookupReference('dspCurrentEmployee').setValue(currentEmployee);
							me.lookupReference('dspCurrentCorporation').setValue(selectedRecord.get('corporationName'));
							// close the window
							// eorEmployeeCheckSearchWindow.destroy();
							me.getVoidAdjustmentList();
						}
					}
				} else {
					Ext.MessageBox.hide();
					var ssn = me.lookupReference('txtSSN').getValue();
					ssn = ssn.replace(/-/g, "");
					if (searchType == 'SSN' && selectedRecord.get('ssn') != ssn) {
						eorEmployeeCheckSearchViewController.lookupReference('eorEmployeeSearchGrid').setTitle('No exact match on the SSN. The results below match on 7 or 8 digits');
						eorEmployeeCheckSearchViewController.lookupReference('txtSSN').setValue(ssn);
					} else {
						if (params.searchType == "SSN4LastName") {
							eorEmployeeCheckSearchViewController.lookupReference('txtEmployee').setValue(me.lookupReference('txtEmployee').getValue());
							eorEmployeeCheckSearchViewController.lookupReference('txtEmployee1').setValue(me.lookupReference('txtEmployee1').getValue());
						} else if (params.searchType == "Phone" || params.searchType == "Corp" || params.searchType == "CorpFedId") {
							eorEmployeeCheckSearchViewController.lookupReference('txtEmployee').setValue(params.searchBy);
						} else {
							eorEmployeeCheckSearchViewController.lookupReference('txtEmployee').setValue(me.lookupReference('txtEmployee').getValue());
							eorEmployeeCheckSearchViewController.lookupReference('txtEmployee1').setValue(me.lookupReference('txtEmployee1').getValue());
						}
					}
				}
			}
		});
		me.lookupReference('empSearchCombo').setValue('SSN');
		if (isTargetssn) {
			eorEmployeeCheckSearchViewController.lookupReference('targetSSN').setValue(isTargetssn);
		} else {
			eorEmployeeCheckSearchViewController.lookupReference('txtSSN').setValue(params.searchBy);
		}
		// pass parent controller to pop up window
		eorEmployeeCheckSearchViewController.parentViewController = me;
	}
});
