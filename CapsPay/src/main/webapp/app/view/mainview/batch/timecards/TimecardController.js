/*
 * Batch - Timecards detail viewcontroller
 * @author kshahu
 * */
Ext.define('CapsPay.view.mainview.batch.timecards.TimecardController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.batch-timecard-viewctrl',
	requires : ['CapsPay.view.mainview.batch.timecards.eoremployeematch.EorEmployeeMatchWindow', 'CapsPay.view.common.note.NoteWindow', 'CapsPay.view.mainview.batch.timecards.movetimecards.MoveTimecardWindow', 'CapsPay.view.mainview.batch.timecards.changelocation.ChangeLocationWindow',
			'CapsPay.view.mainview.batch.timecards.TimecardForm', 'CapsPay.view.mainview.batch.timecards.lookupemployee.LookupEmployeeWindow', 'CapsPay.view.mainview.batch.timecards.ErrorWin', 'CapsPay.view.mainview.batch.timecards.batcherror.BatchErrorWindow', 'CapsPay.model.eor.GtnMessage'],
	processStatus : null,
	batchStatus : null,
	myMask : null,

	// Function open respective timecard based upon timecard type on double click
	openTimeCardDetail : function(view, record, item, index, e, eOpts) {
		// To Open timecard Detail window
		var me = this;
		// var task = new Ext.util.DelayedTask(function(){
		me.openExistingTimecard(record);
		// });
		// task.delay(1000);
	},

	openExistingTimecard : function(record) {
		var me = this;
		if (Helper.getBatchType().toUpperCase() == "FeeOnly".toUpperCase()) {
			Helper.showMessage("Error", "Hourcards are not allowed in Batch Type - Fee Only.", null, Ext.MessageBox.ERROR);
		} else {
			Helper.setTimecardType(record.get('timecardType'));
			if (record.get('timecardType') == 'HRC') {
				// Close timecard window if exists
				me.closeTimecardScreenIfExists();
				// Open hourcard view
				me.openTimecard(record.get('timecardHeaderId'), record.get('timecardHeaderId'), Helper.getBatchId(), "HRC", record.get('previousTimecardType'), 0);
				// Get hourcard controller
				var hourcardView = Ext.ComponentQuery.query('#Timecard')[0];
				var hourcardController = hourcardView.getController();
				// Load hourcard detail
				Helper.showProgressWin('Loading...', 'Please wait...');
				hourcardController.loadHourcard(record.get('timecardHeaderId'), record.get('batchStatus'), hourcardController);
			}

			if (record.get('timecardType') == 'CREW' || record.get('timecardType') == 'CREW2' || record.get('timecardType') == 'VENUE' || record.get('timecardType') == '7DSAG' || record.get('timecardType') == '7S') {
				// Close timecard window if exists
				me.closeTimecardScreenIfExists();
				// Open crewtimecard view
				if (record.get('isScaleRateExists') == 1) {
					/*me.openTimecard(record.get('timecardHeaderId'), record.get('timecardHeaderId'), Helper.getBatchId(), "CREW", record.get('previousTimecardType'), 0);*/
					me.openTimecard(record.get('timecardHeaderId'), record.get('timecardHeaderId'), Helper.getBatchId(), record.get('timecardType'), record.get('previousTimecardType'), 0);
					// Get crewtimecard controller
					var crewTimecardView = Ext.ComponentQuery.query('#Timecard')[0];
					var crewTimecardController = crewTimecardView.getController();
					// Load crewtimecard detail
					Helper.showProgressWin('Loading...', 'Please wait...');
					crewTimecardController.timecardType = record.get('timecardType').toUpperCase();
					crewTimecardController.loadExistingTimecard(record.get('timecardHeaderId'), record.get('timecardType').toUpperCase(), 'Read');
				} else {
					/* var msg = 'EFFECTIVE SCALE RATE NOT FOUND FOR CONTRACT - CPA - AICP COMMERCIAL PROD AGREEMENT, UNION - 44, CONTRACT TYPE - COMMERCIAL, SCHEDULE - DEFAULT, OCC - TEST'; */
					var msg = record.get('effectiveScaleRateMessage');
					Helper.showMessage("Error", msg, null, Ext.MessageBox.ERROR);
					return;
				}
			}

			if (record.get('timecardType') == '1DSAG') {
				// for sag and extra card
				// Close timecard window if exists
				me.closeTimecardScreenIfExists();
				// Open crewtimecard view
				me.openTimecard(record.get('timecardHeaderId'), record.get('timecardHeaderId'), Helper.getBatchId(), "1DSAG", record.get('previousTimecardType'), 0);
				// Get 1DSAG controller
				var oneDaySagTimecardView = Ext.ComponentQuery.query('#Timecard')[0];
				var oneDaySagTimecardController = oneDaySagTimecardView.getController();
				// Load 1DSAG detail
				Helper.showProgressWin('Loading...', 'Please wait...');
				// crewTimecardController.timecardType = record.get('timecardType').toUpperCase();
				oneDaySagTimecardController.loadSagOrExtraExistingTimecard(record.get('timecardHeaderId'), record.get('timecardType').toUpperCase());
			}
		}
	},
	
	getCurrentBatchDetail : function(batchId) {
		var currentBatchDataStore = Helper.getStoreObject('batchController/getCurrentBatchDetailByBatchId', 'CapsPay.model.project.Batches', {
			'batchId' : batchId
		}, false);
		currentBatchDataStore.load(function(records, operation, success) {
			if (success) {
				if (operation._response.responseText != "" && operation._response.responseText != undefined) {
					var record = Ext.decode(operation._response.responseText)[0];
					if (record) {
						// setting current client data
						Helper.setCurrentBatchData(record);
						Helper.setBatchId(record.batchId);
					}
				}
			}
		});
	},
	
	onSaveBtnClick : function(btn) {
		var me = this;
		me.saveDetails();
	},

	onTimecardSaveBtnClick : function(btn) {
		var me = this;
		me.saveDetails();
	},

	saveDetails : function() {
		var me = this;
		if (me.checkBatchSelectedOrNot()) {
			if (me.checkStatusOpen()) {
				if (me.isValidContent()) {
					if (me.lookupReference('timecardGrid').getSelectionModel().getSelection().length > 0) {
						var selectedRecord = me.lookupReference('timecardGrid').getSelectionModel().getSelection()[0].data;
						var occupationCode = me.lookupReference('occupationCodeCmb').getSelectedRecord();
						if (selectedRecord.projectEmployeeId == null || selectedRecord.projectEmployeeId == "" || occupationCode == null) {
							Helper.showMessage("Error", "You must lookup a project-employee and select an occ-code before saving", null, Ext.MessageBox.ERROR);
						} else if (selectedRecord.timecardHeaderId != null) {
							me.saveTimecardDetails();
							me.setButtonsDisabled();
						}
					} else {
						Helper.showMessage("Error", "You must lookup a project-employee and select an occ-code before saving", null, Ext.MessageBox.ERROR);
					}
				}
			}
		}
	},

	onReviewBatchBtnClick : function(btn) {
		var me = this;
		if (me.checkBatchSelectedOrNot()) {
			if (me.isValidContent()) {
				// var selectedRecord = me.lookupReference('timecardGrid').getSelectionModel().getSelection()[0];
				// me.updateBatch(me, "reviewBatch");
				me.batchStatusUpdate("reviewBatch", null);
			}
		}

	},
	isValidContent : function() {
		var me = this;
		return me.lookupReference('timecardForm').isValid();
	},
	saveTimecardDetails : function() {
		var me = this;
		var batchId = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getValue();
		var projectEmployeeId = null;
		var timecardHeaderId = null;
		if (me.lookupReference('timecardGrid').getSelectionModel() != undefined) {
			var selectedRecord = me.lookupReference('timecardGrid').getSelectionModel().getSelection()[0].data;
			projectEmployeeId = selectedRecord.projectEmployeeId;
			timecardHeaderId = selectedRecord.timecardHeaderId;
		}
		var occupationId = me.lookupReference('occupationCodeCmb').getValue();
		var checkMemo = me.lookupReference('checkMemoTxt').getValue();
		var paramsObject = {
			batchId : batchId,
			projectEmployeeId : projectEmployeeId,
			occupationId : occupationId,
			timecardHeaderId : timecardHeaderId,
			checkMemo : checkMemo,
			updateUser : Helper.getLoginUserId()
		};
		Helper.sendAjaxRequest(me, 'timecardController/saveOrUpdateProjectEmployeeDetails', paramsObject, me.lookupReference('timecardForm'), me.lookupReference('timecardGrid'), true, '');
	},
	onClearBtnClick : function(btn) {
		var me = this;
		if (me.checkBatchSelectedOrNot()) {
			if (me.checkStatusOpen()) {
				if (me.lookupReference('timecardForm')) {
					me.lookupReference('timecardForm').reset();
				}
				me.setButtonsDisabled();
				me.lookupReference('lastName').setReadOnly(false);
				me.lookupReference('firstName').setReadOnly(false);
				me.lookupReference('ssn').setReadOnly(false);
				if (me.lookupReference('lookupEmployeeBtn')) {
					me.lookupReference('lookupEmployeeBtn').enable();
				}
			}
		}
	},
	checkBatchSelectedOrNot : function() {
		var batchInformation = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getSelectedRecord();
		if (batchInformation == null) {
			Helper.showMessage("Error", "You must select a batch in the header in order to work with batch screens.", null, Ext.MessageBox.ERROR);
			return false;
		}
		return true;
	},
	checkStatusOpen : function() {
		var me = this;
		var isOpen = true;
		var batchInformation = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getSelectedRecord();
		if (batchInformation != null) {
			var batchStatus = me.batchStatus;// batchInformation.get('batchStatus');
			var batchType = batchInformation.get('batchType');
			if (!Helper.isOpen(batchStatus) || Helper.isAccrualPayoutBatch(batchType)) {
				isOpen = false;
				if (Helper.isAccrualPayoutBatch(batchType)) {
					Helper.showMessage("Error", "This action is not valid for an accrual payout batch", null, Ext.MessageBox.ERROR);
				} else {
					Helper.showMessage("Error", "This action is not valid - the batch status is not 'open'", null, Ext.MessageBox.ERROR);
				}
			}
			return isOpen;
		}

	},
	checkStatusOpenOnly : function() {
		var me = this;
		var isOpen = true;
		var batchInformation = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getSelectedRecord();
		if (batchInformation != null) {
			var batchStatus = me.batchStatus;// batchInformation.get('batchStatus');
			if (!Helper.isOpen(batchStatus)) {
				isOpen = false;
				Helper.showMessage("Error", "This action is not valid - the batch status is not 'open'", null, Ext.MessageBox.ERROR);
			}
			return isOpen;
		}
	},
	// Check status to submit.
	checkStatusToSubmit : function() {
		var me = this;
		var status = true;
		var batchInformation = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getSelectedRecord();
		if (batchInformation != null) {
			var batchStatus = me.batchStatus;// batchInformation.get('batchStatus');
			if (Helper.isClientUser() && batchStatus != "Completed") {
				status = false;
				Helper.showMessage("Error", "This action is not valid - the batch status is not 'completed'", null, Ext.MessageBox.ERROR);
			}
			return status;
		}

	},
	// Check status to approve.
	checkStatusToApprove : function() {
		var me = this;
		var status = true;
		var batchInformation = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getSelectedRecord();
		if (batchInformation != null) {
			var batchStatus = me.batchStatus;// batchInformation.get('batchStatus');
			if (batchStatus == "Sent" || batchStatus == "Approved") {
				status = false;
				Helper.showMessage("Error", "This action is not valid - the batch status is " + batchStatus, null, Ext.MessageBox.ERROR);
			}
			return status;
		}

	},
	// Check status to reopen.
	checkStatusToReopen : function() {
		var me = this;
		var status = true;
		var batchInformation = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getSelectedRecord();
		if (batchInformation != null) {
			var batchStatus = me.batchStatus;// batchInformation.get('batchStatus');
			if (batchInformation.get('isEtcBatch') != 1 && batchStatus == "Open") {
				status = false;
				Helper.showMessage("Error", "This action is not valid - the batch status is already 'open'", null, Ext.MessageBox.ERROR);
			}
			if (batchStatus.toLowerCase().startsWith("invoiced")) {
				status = false;
				Helper.showMessage("Error", "This action is not valid - the batch has been invoiced.\nYou may be able to unconsolidate from the pre-invoice screen.", null, Ext.MessageBox.ERROR);
			}
			return status;
		}

	},

	onEmployeeBtnClick : function(btn) {
		var me = this;
		var selectedTimecard = me.lookupReference('timecardGrid').getSelection()[0];

		if (me.checkBatchSelectedOrNot()) {
			var ssn = selectedTimecard.get('ssn');
			var tabPanel = Ext.ComponentQuery.query('#centerTabPanelItemId')[0];
			if (ssn) {
				// get the tabitem and remove it from tabpanel after eor change
				var projectEmployeeTab = Ext.ComponentQuery.query('project-projectemployee', tabPanel)[0];
				if (projectEmployeeTab != undefined) {
					tabPanel.remove(projectEmployeeTab);
				}
				Helper.showScreen("Project Employees ", "Project Employees ", "table-icon", 'project-projectemployee', me, ssn);
				var projectEmployeeInquiryView = Ext.ComponentQuery.query('project-projectemployee')[0];
				var projectEmployeeInquiryViewController = projectEmployeeInquiryView.getController();
				projectEmployeeInquiryViewController.lookupReference('txtSSN').setValue(ssn);
				projectEmployeeInquiryViewController.onLookupEmployeeBtnClick();
			}
		}
	},

	/*
	 * lookupEmployeeSearchStore.getProxy().setExtraParams({ 'clientId' : clientCmb.getValue(), 'projectId' : projectCmb.getValue(), 'lastName' : txtLastName, 'firstName' : txtFirstName, 'ssn' : txtSSN });
	 */

	onEorEmployeeBtnClick : function(btn) {
		var me = this;
		if (me.checkBatchSelectedOrNot()) {
			var ssn = me.lookupReference('ssn').getValue();
			var eorEmployeeId = me.lookupReference('txtEorEmployeeId').getValue();
			var tabPanel = Ext.ComponentQuery.query('#centerTabPanelItemId')[0];
			if (eorEmployeeId > 0) {
				// get the tabitem and remove it from tabpanel after eor change
				var employeeTab = Ext.ComponentQuery.query('eor-eoremployee', tabPanel)[0];
				if (employeeTab != undefined) {
					tabPanel.remove(employeeTab);
				}
				// To opens Eor Employee screen
				Helper.showScreen("EOR Employee", "EOR Employee", "table-icon", 'eor-eoremployee', me, eorEmployeeId);
				var employeeInquiryView = Ext.ComponentQuery.query('eor-eoremployee')[0];
				var employeeInquiryViewController = employeeInquiryView.getController();
				employeeInquiryViewController.lookupReference('txtSSN').setValue(ssn);
				employeeInquiryViewController.lookupReference('txtEorEmployeeId').setValue(eorEmployeeId);
				employeeInquiryViewController.loadEorEmployeeData();
				employeeInquiryViewController.lookupReference('empSearchCombo').setValue('SSN');
				employeeInquiryViewController.lookupReference('txtSSN').focus();
			}
		}
	},
	onMatchBtnClick : function(btn) {
		var me = this;
		if (me.checkBatchSelectedOrNot()) {
			var matchView = Ext.create('CapsPay.view.mainview.batch.timecards.eoremployeematch.EorEmployeeMatchWindow');
			var matchViewController = matchView.getController();
			var firstName = me.lookupReference('firstName').getValue();
			var lastName = me.lookupReference('lastName').getValue();
			var ssn = me.lookupReference('ssn').getValue();
			var selectedTimecard = me.lookupReference('timecardGrid').getSelection()[0];
			var timecardHeaderId = null;
			if (selectedTimecard != undefined && selectedTimecard.get('timecardHeaderId') != undefined) {
				timecardHeaderId = selectedTimecard.get('timecardHeaderId');
			}
			matchViewController.lookupReference('tfTimecardHeaderId').setValue(timecardHeaderId);
			matchViewController.lookupReference('tfFirstName').setValue(firstName);
			matchViewController.lookupReference('tfLastName').setValue(lastName);
			matchViewController.lookupReference('tfSsn').setValue(ssn);
			matchViewController.lookupReference('tfProjectEmployeeId').setValue(selectedTimecard.get('projectEmployeeId'));
			matchViewController.lookupReference('tfClientEmployeeId').setValue(selectedTimecard.get('clientEmployeeId'));
			matchViewController.lookupReference('tfBatchId').setValue(Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getValue());
			matchViewController.lookupReference('tfOldEorEmployeeId').setValue(selectedTimecard.get('eorEmployeeId'));
			var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];

			// write ajax request to get eor employee details
			var eorEmployeeSearchStore = matchViewController.getStore('possibleEorEmployeeMatchList');
			eorEmployeeSearchStore.getProxy().setExtraParams({
				'firstName' : firstName,
				'lastName' : lastName,
				'ssn' : ssn,
				'eorId' : eorCmb.getValue()
			});
			eorEmployeeSearchStore.load(function(records, operation, success) {
				if (success) {
					if (eorEmployeeSearchStore.getCount() == 0) {
						Helper.showMessage('Error', 'No Employee found for this criteria.', me, Ext.MessageBox.ERROR);
					}
				}
			});
			matchViewController.parentViewController = me;
		}
	},
	onComputeBatchBtnClick : function(btn) {
		// write code for compute batch
		var me = this;
		if (me.checkBatchSelectedOrNot()) {
			if (me.checkStatusOpen()) {
				var headerBatchId = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getValue();
				var batchType = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getSelectedRecord().get('batchType');
				var isShowFlagged = me.lookupReference('cbFlagged').getValue();
				var isShowErrored = me.lookupReference('cbErrors').getValue();
				var isShowNotes = me.lookupReference('cbNotes').getValue();

				var paramsObject = {
					'batchId' : headerBatchId,
					'isShowFlagged' : isShowFlagged == false ? null : 1,
					'isShowErrored' : isShowErrored == false ? null : 1,
					'isShowNotes' : isShowNotes == false ? null : 1,
					'isClientUser' : Helper.isClientUser() == false ? 0 : 1,
					'userId' : Helper.getLoginUserId(),
					'onlyFlaggedTc' : me.lookupReference('cbFlagged').getValue() ? 1 : 0,
					'startIndex' : 0,
					'pageSize' : 100
				};
				if (me.getStore('timecardList').getCount() > 0) {
					me.lookupReference('titleInfo').setText(batchType + " Batch " + headerBatchId + " Computing");
					me.sendAjaxRequestForComputeBatch('timecardController/computeBatch', paramsObject);
				} else {
					Helper.showMessage('Error', "There are no timecards in this batch - cannot compute.", null, Ext.MessageBox.ERROR);
				}
			}
		}
	},

	sendAjaxRequestForComputeBatch : function(serviceUrl, paramsObject) {
		var me = this;
		var loadMsg = 'calculating batch ' + paramsObject.batchId + ', please wait...';
		me.myMask = new Ext.LoadMask({
			msg : loadMsg,
			target : Ext.ComponentQuery.query('batch-timecard')[0]
		});
		me.myMask.show();
		var headerBatchId = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getValue();
		Ext.Ajax.setTimeout(1500000);
		Ext.Ajax.request({
			url : serviceUrl,
			timeout : 1500000,
			method : 'POST',
			params : paramsObject,
			success : function(response) {
				try {
					var result = Ext.decode(response.responseText);
					if (me.myMask != null) {
						me.myMask.hide();
						me.myMask = null;
					}
					if (result.batchErrorStatus != undefined && result.batchErrorStatus == 'Errored') {
						// refresh TC screen
						var timecardView = Ext.ComponentQuery.query('batch-timecard')[0];
						var currentBatchId = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getValue();
						me.getCurrentBatchDetail(headerBatchId);
						if (headerBatchId == currentBatchId) {
							if (timecardView != undefined) {
								var timecardController = timecardView.getController();
								timecardController.getTimecardList();
								Ext.MessageBox.hide();
								timecardController.setButtonsDisabled();
							}
						}
						var batchesView = Ext.ComponentQuery.query('project-batches')[0];
						if (batchesView != undefined) {
							var batchesController = batchesView.getController();
							Ext.MessageBox.hide();
							batchesController.refreshGrid();
						}
						// load Error message Window
						var batchErrorWindow = Ext.create('CapsPay.view.mainview.batch.timecards.batcherror.BatchErrorWindow');
						var batchErrorViewController = batchErrorWindow.getController();

						var batchErrorStore = batchErrorViewController.getStore('batchErrorList');
						batchErrorStore.getProxy().setExtraParams({
							'batchId' : headerBatchId
						});
						batchErrorStore.load();
					} else {
						Ext.Msg.show({
							title : 'Success',
							msg : 'The batch compute completed successfully.',
							buttons : Ext.Msg.OK,
							icon : null,
							fn : function(btn) {
								if (btn === 'ok') {
									var timecardView = Ext.ComponentQuery.query('batch-timecard')[0];
									var currentBatchId = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getValue();
									me.getCurrentBatchDetail(headerBatchId);
									if (headerBatchId == currentBatchId) {
										if (timecardView != undefined) {
											var timecardController = timecardView.getController();
											timecardController.getTimecardList();
											Ext.MessageBox.hide();
											timecardController.setButtonsDisabled();
										}
									}
									var batchesView = Ext.ComponentQuery.query('project-batches')[0];
									if (batchesView != undefined) {
										var batchesController = batchesView.getController();
										Ext.MessageBox.hide();
										batchesController.refreshGrid();
									}
								} else {
									return;
								}
							}
						});
					}
				} catch (ex) {
					// Hide the progress bar upon
					// success of operation
					Ext.MessageBox.hide();
					if (ex.Message) {
						Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
					}
				}
			},
			failure : function(response) {
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				} else {
					// Ext.Msg.alert('Whoops', 'Something wrong happened!');
				}
			}
		});
	},

	onComputeAllBtnClick : function() {
		var me = this;
		if (me.checkBatchSelectedOrNot()) {
			Ext.Msg.show({
				title : 'Confirm',
				msg : "Do you really want to compute all open batches?",
				buttons : Ext.Msg.YESNO,
				icon : Ext.Msg.QUESTION,
				fn : function(btn) {
					if (btn == 'yes') {
						me.computeBatch("-" + Helper.getBatchId(), 0);
					}
				}

			});
		}
	},

	computeBatch : function(batchId, onlyFlagged) {

	},

	/*
	 * onCalcBillingBtnClick : function(btn) { // write code for calculate billing var me = this; if(me.checkBatchSelectedOrNot()) { if (me.checkStatusOpen()) { if(Ext.isEmpty(me.lookupReference('dspDueDate').getValue())) { Helper.showMessage("Error", "This batch has no Due Date. You must update
	 * this before running billing.", btn, Ext.MessageBox.ERROR); return ; } if("Running" == me.processStatus) { Helper.showMessage("Warning", "Timecard status is currently 'Running' and must complete before it can be re-run", btn, Ext.MessageBox.WARNING); return ; } var batchRecord =
	 * me.lookupReference('timecardGrid').getSelection()[0]; me.runConsolidateProcess(batchRecord, true); me.setButtonsDisabled(); } } },
	 */

	runConsolidateProcess : function(batchRecord, isBillingOnly) {
		var me = this;
		var batchId = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getSelectedRecord().get('batchId');
		var paramsObject = {
			batchId : batchId,
			updateUser : Helper.getLoginUserId()
		};
		Helper.sendAjaxRequest(me, 'gtnController/performPreInvoice', paramsObject, me.lookupReference('timecardForm'), me.lookupReference('timecardGrid'), false, '');
	},

	onDisplayReportBtnClick : function() {
		var me = this;
		if (me.checkBatchSelectedOrNot()) {
			if (me.checkStatusOpen()) {
				var batchRecord = me.lookupReference('timecardGrid').getSelection()[0];
				me.displayReport(batchRecord);
			}
		}
	},

	displayReport : function(batchRecord) {

	},

	onTCReportBtnClick : function(btn) {
		// write code for tc report
		var me = this;
		if (me.checkBatchSelectedOrNot()) {
			var batchInformation = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getSelectedRecord();
			if (batchInformation != null) {
				var selectedTimecard = me.lookupReference('timecardGrid').getSelection()[0];
				var batchType = batchInformation.get('batchType');
				var reportName = "caps_tc_batch";
				// var timecardHeaderId = null;

				/*
				 * if (selectedTimecard != undefined && selectedTimecard.get('timecardHeaderId') != undefined) { timecardHeaderId = selectedTimecard.get('timecardHeaderId'); }
				 */

				if (batchType.toUpperCase() == "Extras".toUpperCase()) {
					reportName = "caps_tc_1day";
				} else {
					if (!Helper.isCommercialClient()) {
						if (selectedTimecard != null && selectedTimecard.get('timecardType').toUpperCase() == "7DSAG") {
							reportName = "caps_tc_batch_sag";
						} else {
							if (Helper.isVenueClient()) {
								reportName = "caps_tc_batch_venue";
							} else {
								reportName = "caps_tc_batch_crew";
							}
						}
					}
				}
				me.showBatchReport(reportName, Helper.getBatchId(), (me.lookupReference('cbFlagged').getValue() ? 1 : 0), (me.lookupReference('cbNotes').getValue() ? 1 : 0), null);
			}
		}
	},

	// Audit Report
	onAuditReportBtnClick : function(btn) {
		// write code for audit report
		var me = this;
		if (me.checkBatchSelectedOrNot()) {
			var batchId = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getSelectedRecord().get('batchId');
			var paramsObject = {
				batchId : batchId,
				isOnlyFlagged : me.lookupReference('cbFlagged').getValue() ? 1 : 0,
				userId : Helper.getLoginUserId()
			};
			me.sendAjaxRequestforAuditReport('timecardController/auditReport', paramsObject);
		}
	},

	sendAjaxRequestforAuditReport : function(serviceUrl, paramsObject) {
		// var me = this;
		window.open(serviceUrl + "?batchId=" + paramsObject.batchId + "&isOnlyFlagged=" + paramsObject.isOnlyFlagged + "&userId=" + paramsObject.userId, "_blank");
		return;
		var win = Ext.create('Ext.window.Window', {
			title : 'Reports',
			items : [{
				xtype : 'panel',
				layout : 'fit',
				id : 'reportPanel',
				height : '100%',
				width : '100%',
				html : '<iframe id="pdfiframe" name="pdfiframe" height="100%" width="100%" frameborder="0"/></iframe>'
			}]
		});
		win.show();
		me.PostToTarget(paramsObject, "pdfiframe", serviceUrl);
		return;
	},
	// Audit Report ends

	onPointZeroBtnClick : function(btn) {
		// write code for point zero
		var me = this;
		if (me.checkBatchSelectedOrNot()) {
			var batchId = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getSelectedRecord().get('batchId');
			var paramsObject = {
				batchId : batchId
			};
			me.sendAjaxRequestforPointZero('timecardController/pointZeroReport', paramsObject);
		}
	},

	sendAjaxRequestforPointZero : function(serviceUrl, paramsObject) {
		// var me = this;
		window.open(serviceUrl + "?batchId=" + paramsObject.batchId, "_blank");
		return;
		/*
		 * var win = Ext.create('Ext.window.Window', { title: 'Reports', items: [{ xtype: 'panel', layout: 'fit', id: 'reportPanel', height: '100%', width: '100%', html: '<iframe id="pdfiframe" name="pdfiframe" height="100%" width="100%" frameborder="0"/></iframe>' }] }); win.show();
		 * me.PostToTarget(paramsObject, "pdfiframe", serviceUrl); return;
		 */
	},

	showBatchReport : function(reportName, batchId, isFlagged, isNotes, timecardHeaderId) {
		var me = this;
		var paramsObject = {
			reportName : reportName,
			batch_key : batchId,
			header_key : timecardHeaderId,
			only_flagged : isFlagged,
			only_having_notes : isNotes
		};
		var params = {
			params : Ext.encode(paramsObject)
		};
		me.sendAjaxRequestForReport('timecardController/generateTcReport', params);
	},

	sendAjaxRequestForReport : function(serviceUrl, paramsObject) {
		var me = this;
		Helper.showProgressWin('Working, Please Wait...', 'Please wait...');
		Ext.Ajax.request({
			url : serviceUrl,
			timeout : 360000,
			method : 'POST',
			headers : {
				"Accept" : "application/json"
			},
			// jsonData:paramsObject,
			params : paramsObject,
			success : function(response) {
				try {
					// Ext.Msg.alert('Status', 'Success');
					var result = Ext.decode(response.responseText);
					if (result.reportName) {
						var param = {
							reportName : result.reportName,
							userId : Helper.getLoginUserId()
						};
						me.sendAjaxRequestforDisplayReport('timecardController/displayReport', param);
					}
					Ext.MessageBox.hide();
				} catch (ex) {
					// Hide the progress bar upon success of operation
					Ext.MessageBox.hide();
					if (ex.Message) {
						Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
					}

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

	sendAjaxRequestforDisplayReport : function(serviceUrl, paramsObject) {
		// var me = this;
		window.open(serviceUrl + "?reportName=" + paramsObject.reportName + "&userId=" + paramsObject.userId, "_blank");
		return;
		var win = Ext.create('Ext.window.Window', {
			title : 'Reports',
			items : [{
				xtype : 'panel',
				layout : 'fit',
				id : 'reportPanel',
				height : '100%',
				width : '100%',
				html : '<iframe id="pdfiframe" name="pdfiframe" height="100%" width="100%" frameborder="0"/></iframe>'
			}]
		});
		win.show();
		me.PostToTarget(paramsObject, "pdfiframe", serviceUrl);
		return;
	},

	PostToTarget : function(data, target, url) {
		// / <summary>Posts the data to the url and the response in displayed in the Iframe with id or specified target.</summary>
		// / <param name="data" type="JSON Object">The data to post to the server. Should be in key value pairs</param>
		// / <param name="target" type="String">Can be any of the following: _parent, _top, _child, _self, _blank or the frameID</param>
		// Reuse the Form also
		try {
			var pForm = $j('#formPost');
			pForm.remove();
			pForm = $j('<Form />').attr('id', 'formPost');
			$j('body').append(pForm);

			pForm.attr('action', url).attr('method', 'GET').attr('target', target);
			if (data.batches)
				pForm.batches = JSON.stringify(data.batches);
			for ( var key in data ) {
				var hdnVar = $j('<input />').attr('name', key).attr('value', data[key]).attr('type', 'hidden');
				pForm.append(hdnVar);
			}
			setTimeout(function() {
				pForm[0].submit();
			}, 100);
		} catch (err) {
			console.log(err);
		}
	},

	onPreInvoiceBtnClick : function(btn) {
		// write code for preinvoice
		var me = this;
		if (me.checkBatchSelectedOrNot()) {
			if (me.checkStatusToReopen()) {
				if (Ext.isEmpty(me.lookupReference('dspDueDate').getValue())) {
					Helper.showMessage("Error", "This batch has no Due Date.  You must update this before running billing.", btn, Ext.MessageBox.ERROR);
					return;
				}
				Helper.showMessage(" ", "Pre-invoice run submitted - when processing is completed the batch will appear in the Pre-Invoice screen.", btn, Ext.MessageBox.ALERT);

				// var batchRecord = me.lookupReference('timecardGrid').getSelection()[0];
				// me.runConsolidateProcess(batchRecord, false);
				var textTitle = me.lookupReference('titleInfo').html;
				me.lookupReference('titleInfo').setText(textTitle + "<span class='required-cls'>< / RUNNING</span>");
				var batchId = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getSelectedRecord().get('batchId');
				var paramsObject = {
					batchId : batchId,
					updateUser : Helper.getLoginUserId()
				};
				me.lookupReference('bottomToolbar').setDisabled(true);
				me.preInvoiceAjaxRequest(paramsObject, "gtnController/performPreInvoice");
			}
		}
	},

	preInvoiceAjaxRequest : function(paramsObject, serviceUrl) {
		var me = this;
		Ext.Ajax.request({
			url : serviceUrl,
			timeout : 600000,
			method : 'POST',
			params : paramsObject,
			// jsonData : formValues,
			success : function(response) {
				try {
					var result = Ext.decode(response.responseText);
					me.lookupReference('bottomToolbar').setDisabled(false);
					var preInvoiceView = Ext.ComponentQuery.query('main-eor-preinvoiceaudit')[0];
					if (preInvoiceView != undefined) {
						var preInvoiceViewController = preInvoiceView.getController();
						preInvoiceViewController.onRefreshBtnClick();
					}
					var batchId = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getSelectedRecord().get('batchId');
					var msg = '';
					if (result.status == "Errored") {
						msg = "Batch(es) " + batchId + " are now Invoice Group " + result.invoiceGroupId + '.<br/>' + '<br/>' + " GTN has failed for Invoice Group " + result.invoiceGroupId + ". Click Show Errors to display failures.";
					} else {
						msg = "Batch(es) " + batchId + " are now Invoice Group " + result.invoiceGroupId;
					}
					Ext.Msg.show({
						title : 'Info',
						msg : msg,
						buttons : Ext.Msg.OK,
						icon : null,
						fn : function(btn) {
							if (btn === 'ok') {
								me.updatePreInvoiceBatchDetail();
								/*me.getTimecardList();*/
//								me.updateBatchHeader();
								// Ext.MessageBox.hide();
								me.setButtonsDisabled();
								var batchesView = Ext.ComponentQuery.query('project-batches')[0];
								if (batchesView != undefined) {
									var batchesController = batchesView.getController();
									Ext.MessageBox.hide();
									batchesController.refreshGrid();
								}
							} else {
								return;
							}
						}
					});
				} catch (ex) {
					// Hide the progress bar upon success of operation
					Ext.MessageBox.hide();
					if (ex.Message) {
						Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
					}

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
	
	updatePreInvoiceBatchDetail : function() {
		var me = this;
		var batchId = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getValue();
		var currentBatchDataStore = Helper.getStoreObject('batchController/getCurrentBatchDetailByBatchId', 'CapsPay.model.project.Batches', {
			'batchId' : batchId
		}, false);
		currentBatchDataStore.load(function(records, operation, success) {
			if (success) {
				if (operation._response.responseText != "" && operation._response.responseText != undefined) {
					var record = Ext.decode(operation._response.responseText)[0];
					if (record) {
						// setting current client data
						Helper.setCurrentBatchData(record);
						Helper.setBatchId(record.batchId);
						me.getTimecardList();
					}
				}
			}
		});
	},

	enableOrDisableAllButtons : function(isFlag) {
		var me = this;
		if (isFlag) {
			me.lookupReference('newTimecardBtn').setDisabled(isFlag);
			me.lookupReference('newHourcardBtn').setDisabled(isFlag);
			me.lookupReference('editTimecardBtn').setDisabled(isFlag);
			me.lookupReference('deleteTimecardBtn').setDisabled(isFlag);
			me.lookupReference('notesBtn').setDisabled(isFlag);
			me.lookupReference('refreshBtn').setDisabled(isFlag);
			me.lookupReference('moveCardsBtn').setDisabled(isFlag);
			me.lookupReference('changeLocationBtn').setDisabled(isFlag);
			me.lookupReference('bottomToolbar').setDisabled(isFlag);
		} else {
			me.lookupReference('newTimecardBtn').setDisabled(isFlag);
			me.lookupReference('newHourcardBtn').setDisabled(isFlag);
			me.lookupReference('editTimecardBtn').setDisabled(isFlag);
			me.lookupReference('deleteTimecardBtn').setDisabled(isFlag);
			me.lookupReference('notesBtn').setDisabled(isFlag);
			me.lookupReference('refreshBtn').setDisabled(isFlag);
			me.lookupReference('moveCardsBtn').setDisabled(isFlag);
			me.lookupReference('changeLocationBtn').setDisabled(isFlag);
			me.lookupReference('bottomToolbar').setDisabled(isFlag);
		}
	},

	onApproveBatchBtnClick : function(btn) {
		var me = this;
		if (me.checkBatchSelectedOrNot()) {
			if (me.checkStatusToApprove()) {
				var process = "Approve";
				var timecardscount = me.lookupReference('timecardGrid').getStore().getCount();
				var batchType = Helper.getCurrentBatchData().batchType;
				var msg = "";
				if (batchType == 'FeeOnly') {
					if (timecardscount > 0) {
						Helper.showMessage("Error", "Timecards are not allowed in Batch Type - Fee Only.", btn, Ext.MessageBox.ERROR);
					} else {
						me.enableOrDisableAllButtons(true);
						me.batchStatusUpdateFeeOnly(process);
					}
				} else {
					if (timecardscount == 0) {
						Helper.showMessage("Error", "There are no timecards in this Batch and the Batch Type is not Fee Only.", btn, Ext.MessageBox.ERROR);
					} else {
						if (Ext.isEmpty(me.lookupReference('dspDueDate').getValue())) {
							msg += "This batch has no Due Date.  ";
						}
						msg += "Are you sure you want to approve this batch?";
						if (!Ext.isEmpty(me.lookupReference('dspFlagged').getValue()) && parseInt(me.lookupReference('dspFlagged').getValue()) != 0) {
							msg = "There are flagged timecards. " + msg;
							process = "approveF";
						}
						Ext.Msg.show({
							title : 'Confirm',
							msg : msg,
							buttons : Ext.Msg.YESNO,
							icon : Ext.Msg.QUESTION,
							fn : function(btn) {
								if (btn === 'yes') {
									me.enableOrDisableAllButtons(true);
									me.batchStatusUpdate(process, null);
								} else {
									return;
								}
							}
						});
					}
				}

				/*
				 * if (timecardscount < 1 && batchType != 'FeeOnly') { Helper.showMessage("Error", "There are no timecards in this Batch and the Batch Type is not Fee Only.", btn, Ext.MessageBox.ERROR); } else { Ext.Msg.show({ title :'Confirm', msg : 'Are you sure you want to approve this batch?',
				 * buttons : Ext.Msg.YESNO, icon : Ext.Msg.QUESTION, fn : function(btn) { if (btn === 'yes') { me.updateBatch(me, process); me.getTimecardList(); me.setButtonsDisabled(); } else { return; } } }); }
				 */
			}
		}
	},

	onBatchCompleteBtnClick : function(btn) {
		var me = this;
		if (me.checkBatchSelectedOrNot()) {
			if (me.checkStatusOpen()) {
				var msg = "Do you want to mark this batch as Complete?";
				var process = "complete";
				if (!Ext.isEmpty(me.lookupReference('dspFlagged').getValue()) && parseInt(me.lookupReference('dspFlagged').getValue()) != 0) {
					msg = "There are flagged timecards. " + msg;
					process = "completeF";
				}
				Ext.Msg.show({
					title : 'Confirm',
					msg : msg,
					buttons : Ext.Msg.YESNO,
					icon : Ext.Msg.QUESTION,
					fn : function(btn) {
						if (btn === 'yes') {
							me.enableOrDisableAllButtons(true);
							me.batchStatusUpdate(process, null);
						} else {
							return;
						}
					}
				});
			}
		}

	},
	onReOpenBatchBtnClick : function(btn) {
		var me = this;
		if (me.checkBatchSelectedOrNot()) {
			var process = "ReOpen";
			if (me.checkStatusToReopen()) {
				Ext.Msg.show({
					title : 'Confirm',
					msg : 'Are you sure you want to re-open this batch?',
					buttons : Ext.Msg.YESNO,
					icon : Ext.Msg.QUESTION,
					fn : function(btn) {
						if (btn === 'yes') {
							if (Permission.getIsMasterAdmin() || Permission.isUserAuthorized("PaBatchOpenSent")) {
								process = "ReOpen";
							} else {
								process = "reopenApp";
							}
							me.enableOrDisableAllButtons(true);
							me.batchStatusUpdate(process, null);
						} else {
							return;
						}
					}
				});
			}
		}

	},

	batchStatusUpdate : function(process, text) {
		var me = this;
		var batchId = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getValue();
		var paramsObject = {
			batchId : batchId,
			updateUser : Helper.getLoginUserId(),
			batchStatus : me.lookupReference('hiddenBatchStatus').getValue(),
			isFlagged : me.lookupReference('dspFlagged').getValue() <= 0 ? 0 : 1,
			isErrored : me.lookupReference('dspErrors').getValue() <= 0 ? 0 : 1,
			isContainTimecards : me.lookupReference('dspTimecards').getValue() <= 0 ? 0 : 1,
			isZeroGross : me.lookupReference('dspTotalGross').getValue() <= 0 ? 1 : 0,
			action : process,
			text : text
		};
		Ext.Ajax.setTimeout(360000);
		Ext.Ajax.request({
			url : 'timecardController/updateBatch',
			timeout : 360000,
			method : 'POST',
			params : paramsObject,
			success : function(response) {
				try {
					var result = Ext.decode(response.responseText);
					if (result.errorMessage != null) {
						me.enableOrDisableAllButtons(false);
						Helper.showMessage('Error', result.errorMessage, null, Ext.MessageBox.ALERT);
					} else {
						me.enableOrDisableAllButtons(false);
						me.updateBatchHeader();
//						me.getTimecardList();
						me.setButtonsDisabled();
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
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				} else {
					// Ext.Msg.alert('Whoops', 'Something wrong happened!');
				}
			}
		});
	},

	batchStatusUpdateFeeOnly : function(process) {
		var me = this;
		var batchId = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getValue();
		var paramsObject = {
			batchId : batchId,
			updateUser : Helper.getLoginUserId(),
			batchStatus : me.lookupReference('hiddenBatchStatus').getValue(),
			isFlagged : me.lookupReference('dspFlagged').getValue() <= 0 ? 0 : 1,
			isErrored : me.lookupReference('dspErrors').getValue() <= 0 ? 0 : 1,
			isContainTimecards : me.lookupReference('dspTimecards').getValue() <= 0 ? 0 : 1,
			isZeroGross : 0,
			action : process
		};

		Ext.Ajax.setTimeout(360000);
		Ext.Ajax.request({
			url : 'timecardController/updateBatch',
			timeout : 360000,
			method : 'POST',
			params : paramsObject,
			success : function(response) {
				try {
					var result = Ext.decode(response.responseText);
					if (result.errorMessage != null) {
						me.enableOrDisableAllButtons(false);
						Helper.showMessage('Error', result.errorMessage, null, Ext.MessageBox.ALERT);
					} else {
						me.enableOrDisableAllButtons(false);
						me.updateBatchHeader();
//						me.getTimecardList();
						me.setButtonsDisabled();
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
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				} else {
					// Ext.Msg.alert('Whoops', 'Something wrong happened!');
				}
			}
		});
	},

	updateBatchHeader : function() {
		var me = this;
		var batchId = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getValue();

		var currentBatchDataStore = Helper.getStoreObject('batchController/getCurrentBatchDetailByBatchId', 'CapsPay.model.project.Batches', {
			'batchId' : batchId
		}, false);
		currentBatchDataStore.load(function(records, operation, success) {
			if (success) {
				if (operation._response.responseText != "" && operation._response.responseText != undefined) {
					var record = Ext.decode(operation._response.responseText)[0];
					if (record) {
						// setting current client data
						Helper.setCurrentBatchData(record);
						Helper.setBatchId(record.batchId);
						me.getTimecardList();
					}
				}
			}
		});
		/*localStorage.setItem('batchId', batchNumber);
		var headerController = Ext.ComponentQuery.query('app-header')[0].getController();
		var projectId = Ext.ComponentQuery.query('#headerProjectComboItemId')[0].getValue();
		headerController.getBatchComboList(projectId);*/
	},

	updateBatch : function(me, process) {
		var me = this;
		var batchId = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getValue();
		var paramsObject = {
			batchId : batchId,
			updateUser : Helper.getLoginUserId(),
			batchStatus : me.lookupReference('hiddenBatchStatus').getValue(),
			isFlagged : me.lookupReference('dspFlagged').getValue() <= 0 ? 0 : 1,
			isErrored : me.lookupReference('dspErrors').getValue() <= 0 ? 0 : 1,
			isContainTimecards : me.lookupReference('dspTimecards').getValue() <= 0 ? 0 : 1,
			isZeroGross : me.lookupReference('dspTotalGross').getValue() <= 0 ? 1 : 0,
			action : process
		};
		Helper.sendAjaxRequest(me, 'timecardController/updateBatch', paramsObject, me.lookupReference('timecardForm'), me.lookupReference('timecardGrid'), false, '');
	},

	reloadGrid : function(grid, form) {
		grid.getStore().reload();
	},
	onRejectBatchBtnClick : function(btn) {
		// write code for reject batch
		var me = this;
		if (me.checkBatchSelectedOrNot()) {
			if (me.checkStatusToReopen()) {
				Ext.Msg.prompt('Reject batch back to client?', 'Please enter a reason that will be saved as notes and emailed to the client:', function(btn, text) {
					if (btn == 'ok') {
						me.enableOrDisableAllButtons(true);
						me.batchStatusUpdate('reject', text);
					}
				}, this, true);
			}
		}
	},

	onReceivedByCapsBtnClick : function(btn) {
		var me = this;
		if (me.checkBatchSelectedOrNot()) {
			var msg = "";
			var process = "submit";
			if (me.checkStatusToSubmit()) {

				if (Helper.isClientUser()) {
					msg = "Are you sure you want to submit the batch to CAPS?";
					process = "submit";
				} else {
					msg = "Are you sure you want to mark the batch as submitted to CAPS?";
					process = "submitF";
				}
				Ext.Msg.show({
					title : 'Submit batch to CAPS',
					msg : msg,
					buttons : Ext.Msg.YESNO,
					icon : Ext.Msg.QUESTION,
					fn : function(btn) {
						if (btn === 'yes') {
							/*
							 * me.updateBatch(me, process); me.getTimecardList();
							 */
							me.batchStatusUpdate(process, null);
						} else {
							return;
						}
					}
				});

				/*
				 * var process = "SubmitToCaps"; Helper.showConfirmation('Are you sure you want to re-open this batch?', 'Confirm', me.reOpenBatch); Ext.Msg.show({ title :'Confirm', msg : 'Are you sure you want to re-open this batch?', buttons : Ext.Msg.YESNO, icon : Ext.Msg.QUESTION, fn :
				 * function(btn) { if (btn === 'yes') { me.updateBatch(me, process); me.getTimecardList(); } else { return; } } });
				 */
			}
		}
	},

	onBatchEntryAuditBtnClick : function(btn) {
		var me = this;
		if (me.checkBatchSelectedOrNot()) {
			var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
			var batchId = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getValue();
			var paramsObject = {
				batchId : batchId,
				updateUser : Helper.getLoginUserId()
			};
			Ext.Ajax.setTimeout(360000);
			Ext.Ajax.request({
				url : 'submitReportController/batchEntryAuditReport',
				timeout : 360000,
				method : 'POST',
				params : paramsObject,
				success : function(response) {
					try {
						var result = Ext.decode(response.responseText);
						if (result.reportAuditId) {
							var param = {
								auditReportId : result.reportAuditId,
								userId : Helper.getLoginUserId()
							};
							me.sendAjaxRequestforBatchEntryAuditDisplayReport('submitReportController/displaySubmitReport', param);
							Ext.MessageBox.hide();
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
					if (response.responseText) {
						Ext.Msg.alert('Error', response.responseText);
					} else {
						//Ext.Msg.alert('Whoops', 'Something wrong happened!');
					}
				}
			});

		}
	},

	sendAjaxRequestforBatchEntryAuditDisplayReport : function(serviceUrl, paramsObject) {
		var me = this;
		window.open(serviceUrl + "?auditReportId=" + paramsObject.auditReportId + "&userId=" + paramsObject.userId, "_blank");
		return;
		var win = Ext.create('Ext.window.Window', {
			title : 'Reports',
			items : [{
				xtype : 'panel',
				layout : 'fit',
				id : 'reportPanel',
				height : '100%',
				width : '100%',
				html : '<iframe id="pdfiframe" name="pdfiframe" height="100%" width="100%" frameborder="0"/></iframe>'
			}]
		});
		win.show();
		me.PostToTarget(paramsObject, "pdfiframe", serviceUrl);
		return;
	},

	onLookupEmployeeEnterClick : function(button, e, options) {
		if (e.getKey() == e.ENTER) {
			this.onLookupEmployeeBtnClick(button, e, options);
		}
	},

	onLookupEmployeeBtnClick : function(btn) {
		var me = this;
		var firstName = me.lookupReference('firstName');
		var lastName = me.lookupReference('lastName');
		var ssn = me.lookupReference('ssn');
		if (firstName == undefined && lastName == undefined && ssn == undefined) {
			Helper.showMessage("", "To search for an employee, you must enter a partial name or SSN", btn, Ext.MessageBox.ERROR);
		} else {
			// Helper.showScreen("Project Employees ","Project Employees ", "table-icon",'project-projectemployee', me);

			// To Open the Employee search window
			var me = this;
			var lookupEmployeeSearchWindow = Ext.create('CapsPay.view.mainview.batch.timecards.lookupemployee.LookupEmployeeWindow');
			var lookupEmployeeSearchViewController = lookupEmployeeSearchWindow.getController();
			// var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
			var projectCmb = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];

			lookupEmployeeSearchViewController.lookupReference('txtLastName').setValue(lastName.getValue());
			lookupEmployeeSearchViewController.lookupReference('txtFirstName').setValue(firstName.getValue());
			lookupEmployeeSearchViewController.lookupReference('txtSSN').setValue(ssn.getValue());
			var lookupEmployeeSearchStore = lookupEmployeeSearchViewController.getStore('lookupEmployeeList');
			lookupEmployeeSearchStore.getProxy().setExtraParams({
				'projectId' : projectCmb.getValue(),
				'lastName' : lastName.getValue(),
				'firstName' : firstName.getValue(),
				'ssn' : ssn.getValue(),
				'isVenue' : Helper.isVenue(Helper.getClientType(), 'CREW') ? 1 : 0
			});
			lookupEmployeeSearchStore.load(function(records, operation, success) {
				if (success) {
					if (lookupEmployeeSearchStore.getCount() == 1) {
						var selectedRecord = lookupEmployeeSearchStore.getAt(0);
						if (selectedRecord.get('isDifferentProject') == 0) {
							var batchId = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getValue();
							var paramsObject = {
								batchId : batchId,
								updateUser : Helper.getLoginUserId(),
								contractId : selectedRecord.get('contractId'),
								projectEmployeeId : selectedRecord.get('projectEmployeeId'),
								occupationId : selectedRecord.get('occupationId'),
								unionLocalId : selectedRecord.get('unionLocalId'),
								eorEmployeeId : selectedRecord.get('eorEmployeeId'),
								timecardTypeId : selectedRecord.get('timecardTypeId'),
								timecardHeaderId : null,
								checkMemo : ''
							};

							// close the window
							lookupEmployeeSearchWindow.destroy();
							lookupEmployeeSearchViewController.saveTCLookupEmployeeAjaxRequest(paramsObject);
						} else {
							var tabPanel = Ext.ComponentQuery.query('#centerTabPanelItemId')[0];
							var projectEmployeeTab = Ext.ComponentQuery.query('project-projectemployee', tabPanel)[0];
							if (projectEmployeeTab != undefined) {
								tabPanel.remove(projectEmployeeTab);
							}

							Helper.showScreen("Project Employees ", "Project Employees ", "table-icon", 'project-projectemployee', me);
							var projectEmployeeView = Ext.ComponentQuery.query('project-projectemployee')[0];
							if (projectEmployeeView != undefined) {
								var projectEmployeeViewController = projectEmployeeView.getController();
								projectEmployeeViewController.lookupReference('projectEmployeeForm').loadRecord(selectedRecord);
								projectEmployeeViewController.loadAllDependentComboStore(selectedRecord, lookupEmployeeSearchWindow);
							}
						}
					} else if (lookupEmployeeSearchStore.getCount() == 0) {
						lookupEmployeeSearchWindow.destroy();
						Helper.showMessage('', 'No matches found - please try again.', null, Ext.MessageBox.ALERT);
					}
				}
			});
			// }
			// }
			// pass parent controller to pop up window
			lookupEmployeeSearchViewController.parentViewController = me;

		}
	},

	onShowErrorsBtnClick : function(btn) {
		// write code for show errors
		// Ext.create('Ext.window.Window', {
		// width : 400,
		// height : 400,
		// autoShow : true,
		// scrollable : true,
		// modal : true,
		// title : 'Calc Billing Messages',
		// items : [ {
		// xtype : 'label',
		// reference : 'lblErrors'
		// } ]
		// });

		var me = this;
		var errorGrid = Ext.create('CapsPay.view.mainview.batch.timecards.ErrorWin');
		if (me.lookupReference('timecardGrid').getStore().getCount() > 0) {
			if (me.lookupReference('timecardGrid').getSelectionModel().getSelection().length > 0) {
				var selectedRecord = me.lookupReference('timecardGrid').getSelectionModel().getSelection()[0].data;
				var errorStore = Helper.getStoreObject('timecardController/getMessagesOrWarnings', 'CapsPay.model.eor.GtnMessage', {
					invoiceGroupId : selectedRecord.invoiceGroupId
				}, false);
				errorStore.load(function(records, operation, success) {
					if (success) {
						var data = Ext.decode(operation._response.responseText);
						errorGrid.down('grid').getStore().loadData(data);
					}
				});
			}
		}

	},

	closeTimecardScreenIfExists : function() {
		// Get Tabpanel Object
		var tabPanel = Ext.ComponentQuery.query('#centerTabPanelItemId')[0];
		// Get timecard view
		var timecardView = Ext.ComponentQuery.query('#Timecard', tabPanel)[0];
		if (timecardView != undefined) {
			timecardView.destroy();
		}
	},

	onNewTimecardBtnClick : function(btn) {
		// Write code for new timecard
		var me = this;
		if (me.checkBatchSelectedOrNot()) {
			// Close timecard window if exists
			me.closeTimecardScreenIfExists();
			if (Helper.getBatchType().toUpperCase() == "FeeOnly".toUpperCase()) {
				Helper.showMessage("Error", "Timecards are not allowed in Batch Type - Fee Only.", btn, Ext.MessageBox.ERROR);
			} else {
				if (Helper.getBatchType().toUpperCase() == "EXTRAS") {
					me.openTimecard("-1", "-1", Helper.getBatchId(), "1DSAG", "", 0);
				} else {
					if (Helper.isVenueClient()) {
						me.openTimecard("-1", "-1", Helper.getBatchId(), "VENUE", "", 0);
					} else {
						me.openTimecard("-1", "-1", Helper.getBatchId(), "CREW", "", 0);
					}
				}
			}
		}
	},

	// This is added to stop the double firing of single click event on the grid item, when doing the dblClick.
	// In this instance onGridRecordSelect fires twice causing a null pointer on the load of the Occupation codes.
	onBeforeGridRecordSelect : function(view, selectedRecord, item, index, event) {
		var me = this;

		if (!me.selectedRecordId)
			me.selectedRecordId = [];
		if (me.selectedRecordId.indexOf(selectedRecord.get('timecardHeaderId')) != -1)
			return false;

		me.selectedRecordId = [];
		me.selectedRecordId.push(selectedRecord.get('timecardHeaderId'));
	},

	onGridRecordSelect : function(view, selectedRecord, item, index, event, eOpts) {
		try {
			var me = this;
			me.currentForm = me.lookupReference('timecardForm');
			var matchBtn = Ext.ComponentQuery.query('button[text="Match"]', me.getView())[0];
			if (Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getSelectedRecord() != null) {
				/*var batchStatus = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getSelectedRecord().get('batchStatus');*/
				var batchStatus = Helper.getCurrentBatchData().batchStatus; // to get Batch Status
				me.lookupReference('lastName').setReadOnly(true);
				me.lookupReference('firstName').setReadOnly(true);
				me.lookupReference('ssn').setReadOnly(true);
				if (selectedRecord != undefined) {
					if (me.lookupReference('lookupEmployeeBtn')) {
						me.lookupReference('lookupEmployeeBtn').disable();
					}
					var task = new Ext.util.DelayedTask(function() {
						me.loadOccupationcodeList(selectedRecord.get('projectEmployeeId'), selectedRecord);

						if (me.lookupReference('occupationCodeCmb') != undefined && me.lookupReference('occupationCodeCmb').getStore() != undefined) {
							me.lookupReference('timecardForm').loadRecord(selectedRecord);
							me.setButtonsEnabled();
						}
					});
					task.delay(100);
				} else {
					me.setButtonsDisabled();
					if (me.lookupReference('lookupEmployeeBtn')) {
						me.lookupReference('lookupEmployeeBtn').enable();
					}
				}

				if (batchStatus == "Open" || batchStatus == "Approved" || batchStatus == "Submitted" || batchStatus == "InReview") {
					if (batchStatus != "Adjustment") {
						matchBtn.show();
					} else {
						matchBtn.hide();
					}
				} else {
					matchBtn.hide();
				}
			}
		} catch (e) {
			console.log(e);
		}
	},

	/*
	 * onGridRecordSelect1 : function (view, selectedRecord, item, index, event, eOpts ) { var me = this; me.currentForm = me.lookupReference('timecardForm'); var computeBatchBtn = Ext.ComponentQuery.query('button[text="Compute Batch"]', me.getView())[0]; var matchBtn =
	 * Ext.ComponentQuery.query('button[text="Match"]', me.getView())[0]; var notesBtn = Ext.ComponentQuery.query('button[text="Notes"]', me.getView())[0]; var editTimecardBtn = Ext.ComponentQuery.query('button[text="Edit Timecard"]', me.getView())[0]; var deleteTimecardBtn =
	 * Ext.ComponentQuery.query('button[text="Delete Timecard"]', me.getView())[0]; var moveCardsBtn = Ext.ComponentQuery.query('button[text="Move Cards"]', me.getView())[0]; var changeLocationBtn = Ext.ComponentQuery.query('button[text="Change Location"]', me.getView())[0]; var employeeBtn =
	 * Ext.ComponentQuery.query('button[text="Employee"]', me.getView())[0]; var eorEmpBtn = Ext.ComponentQuery.query('button[text="Eor-Emp"]', me.getView())[0]; var displayReportBtn = Ext.ComponentQuery.query('button[text="Display Reports"]', me.getView())[0]; var lookupEmployeeBtn =
	 * me.lookupReference('lookupEmployeeBtn');
	 * 
	 * var batchStatus = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getSelectedRecord().get('batchStatus'); var isEtcBatch = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getSelectedRecord().get('isEtcBatch'); if(selectedRecord != undefined) {
	 * //me.currentForm.loadRecord(selectedRecord); me.loadOccupationcodeList(selectedRecord.get('projectEmployeeId'), selectedRecord);
	 * 
	 * notesBtn.setHidden(false); employeeBtn.setHidden(false); eorEmpBtn.setHidden(false);
	 * 
	 * if (batchStatus == "Open" || (batchStatus == "Submitted" && isEtcBatch == 0) || ( batchStatus == "InReview" && isEtcBatch == 1)) { editTimecardBtn.setHidden(false); deleteTimecardBtn.setHidden(false); matchBtn.setHidden(false); lookupEmployeeBtn.setDisabled(true);
	 * moveCardsBtn.setHidden(false); changeLocationBtn.setHidden(false); if(batchStatus == "Submitted" && isEtcBatch == 0) { displayReportBtn.setHidden(true); } } else if (batchStatus == "Submitted" && isEtcBatch == 1) { matchBtn.show(); matchBtn.setDisabled(true); notesBtn.setHidden(true);
	 * employeeBtn.setHidden(true); eorEmpBtn.setHidden(true); computeBatchBtn.setHidden(true); } if (batchStatus == "Approved" && isEtcBatch == 1) { matchBtn.show(); matchBtn.setDisabled(false); } } },
	 */
	loadOccupationcodeList : function(projectEmployeeId, selectedRecord) {
		try {
			var me = this;
			var occupationCodeListStore = me.getStore('occupationCodeList');
			occupationCodeListStore.getProxy().setExtraParams({
				'projectEmployeeId' : projectEmployeeId
			});

			if (me.lookupReference('occupationCodeCmb') && !me.lookupReference('occupationCodeCmb').getStore()) {
				me.lookupReference('occupationCodeCmb').store = occupationCodeListStore;
			}

			occupationCodeListStore.load(function(records, operation, success) {
				if (success) {
					if (me.lookupReference('timecardForm')) {
						if (selectedRecord.get('occupationCode') != null && selectedRecord.get('occupationCode') != "") {
							// set job title if not found in job title combo
							var jobTitleStore = me.getStore('occupationCodeList');
							var jobTitle = jobTitleStore.findRecord('occupationCode', selectedRecord.get('occupationCode'));
							if (jobTitle != null && me.lookupReference('occupationCodeCmb') != undefined) {
								console.log(me.lookupReference('occupationCodeCmb').getStore());
								if (me.lookupReference('occupationCodeCmb').getStore() != undefined) {
									me.lookupReference('occupationCodeCmb').setValue(jobTitle.get('occupationId'));
								}
							}
						}
					}
				}
			});
		} catch (e) {
			console.log(e);
		}
	},

	openTimecard : function(payCardId, timecardId, batchId, timecardType, previousTimecardType, onlyFlagged) {
		var me = this;
		// var timecardType = "C";
		Helper.setExternalUse(false);
		if ((timecardType.toUpperCase() == "HRC") && !(Helper.getExternalUse())) {
			timecardType = "HRC";
		} else if ((timecardType.toUpperCase() == "1DSAG") || (previousTimecardType.toUpperCase() == "1DSAG")) {
			// timecardType = "1S";
			timecardType = "1DSAG";
		} else {
			if ((timecardType.toUpperCase() == "7DSAG") || (previousTimecardType.toUpperCase() == "7DSAG")) {
				// timecardType = "7S";
				timecardType = "7DSAG";
			} else {
				if ((timecardType.toUpperCase() == "CREW") || (previousTimecardType.toUpperCase() == "CREW")) {
					// timecardType = "C";
					timecardType = "CREW";
				} else {
					if ((timecardType.toUpperCase() == "VENUE") || (previousTimecardType.toUpperCase() == "VENUE")) {
						timecardType = "VENUE";
					} else {
						// timecardType = "C2";
						timecardType = "CREW2";
					}
				}
			}
		}
		// Get workers compensation
		var wComp = "";
		if ((Helper.getCurrentClientData() != null) && (Helper.getCurrentClientData().wcompTypeCode != null)) {
			wComp = Helper.getCurrentClientData().wcompTypeCode;
		}
		if ((Helper.getCurrentProjectData() != null) && (Helper.getCurrentProjectData().workersCompensationTypeCode != null) && (Helper.getCurrentProjectData().workersCompensationTypeCode.length > 0)) {
			wComp = Helper.getCurrentProjectData().workersCompensationTypeCode;
		}

		// Get clientType
		var clientType = "";
		if ((Helper.getCurrentClientData() != null) && (Helper.getCurrentClientData().clientType != null)) {
			clientType = Helper.getCurrentClientData().clientType;
		}
		// Get premiumOtType
		var premiumOtType = "1";
		if ((Helper.getCurrentClientData() != null) && (Helper.getCurrentClientData().ignorePremiumOt != null)) {
			premiumOtType = Helper.getCurrentClientData().ignorePremiumOt;
		}

		var forceNoFringeCalculation = "0";
		if ((Helper.getCurrentClientData() != null) && (Helper.getCurrentClientData().isForceNoFringeCalc != null)) {
			forceNoFringeCalculation = Helper.getCurrentClientData().isForceNoFringeCalc;
		}

		// Get HideGross
		var isHideGross = Helper.isHideGross() ? "1" : "0";

		var projectSpecialRule = "";
		var venueUseShowMaint = "";
		var allowEmployeePunches = "0";
		if (Helper.getCurrentClientData() != null) {
			if (Helper.getCurrentClientData().projectSpecialRule != null) {
				projectSpecialRule = Helper.getCurrentClientData().projectSpecialRule;
			}
			if (Helper.getCurrentClientData().isUseShowMaint != null) {
				venueUseShowMaint = Helper.getCurrentClientData().isUseShowMaint;
			}
			if (Helper.getCurrentClientData().isAllowEmployeePunch != null) {
				allowEmployeePunches = Helper.getCurrentClientData().isAllowEmployeePunch;
			}
		}

		var authSplitScreenPct = Permission.isUserPermitable("TcSplitScreenPct") ? "1" : "0";
		var authSplitScreenUnits = Permission.isUserPermitable("TcSplitScreenUnits") ? "1" : "0";
		// store timecard information
		sessionStorage.setItem("tc_userId", Helper.getLoginUserId());
		sessionStorage.setItem("tc_userType", Helper.getUserType());
		sessionStorage.setItem("tc_payCardId", payCardId);
		sessionStorage.setItem("tc_timecardId", timecardId);
		sessionStorage.setItem("tc_projectId", Helper.getProjectId());
		sessionStorage.setItem("tc_isCfwtExempt", Helper.getCurrentProjectData().isCfwtExempt);
		sessionStorage.setItem("tc_optionToWaiveMp", Helper.getCurrentProjectData().isOptionToWaiveMP);
		sessionStorage.setItem("tc_clientId", Helper.getClientId());
		sessionStorage.setItem("tc_eorId", Helper.getEorId());
		sessionStorage.setItem("tc_contractType", Helper.getContractType());
		sessionStorage.setItem("tc_batchNumber", batchId);
		sessionStorage.setItem("tc_timecardType", timecardType);
		sessionStorage.setItem("tc_wComp", wComp);
		sessionStorage.setItem("tc_clientType", clientType);
		sessionStorage.setItem("tc_projectSpecialRule", projectSpecialRule);
		sessionStorage.setItem("tc_allowEmployeePunches", allowEmployeePunches);
		sessionStorage.setItem("tc_onlyFlagged", onlyFlagged);
		sessionStorage.setItem("tc_isHideGross", isHideGross);
		sessionStorage.setItem("tc_premiumOtType", premiumOtType);
		sessionStorage.setItem("tc_authSplitScreenPct", authSplitScreenPct);
		sessionStorage.setItem("tc_authSplitScreenUnits", authSplitScreenUnits);
		sessionStorage.setItem("tc_venueUseShowMaint", venueUseShowMaint);
		sessionStorage.setItem("tc_batchType", Helper.getBatchType());
		sessionStorage.setItem("tc_forceNoFringeCalculation", forceNoFringeCalculation);
		sessionStorage.setItem("tc_timecardSearchEorEmployee", Helper.getTimecardSearchEorEmployee());
		sessionStorage.setItem("tc_isMasterAdmin", Permission.getIsMasterAdmin() ? 1 : 0);
		sessionStorage.setItem("tc_editFringe", Permission.isUserPermitable("EditFringe") ? "1" : "0");
		sessionStorage.setItem("tc_isTimecardPermission", Permission.isUserAuthorized("PcWorkBatch", null) ? "1" : "0");
		Helper.setTimecardType(timecardType);
		// set computed flag of timecard
		Helper.setComputeFlag(false);
		// refresh work batch
		// this.setOnFocus();

		timecardOpenedTime = new Date().getTime();

		// var windowName = "timecard";
		if ("bx" == payCardId) {
			windowName = "batchcalc";
		}
		/*
		 * // build queryString to open timecard screen var url = "Timecard.html?" + encodeURIComponent("windowName")+ "="+ encodeURIComponent(windowName); window.open (url,windowName);
		 */

		// new code to open hourcard as tabitem instead of browser tab
		if (timecardType == 'HRC') {
			Helper.showScreen("Timecard", "HourTimecard", '', 'batch-hourtimecard', me, '');
		} else if (timecardType == 'C' || timecardType == 'CREW') {
			Helper.showScreen("Timecard", "CrewTimecard", '', 'crewtimecard', me, '');
		} else if (timecardType == "VENUE") {
			Helper.showScreen("Timecard", "Venue", '', 'crewtimecard', me, '');
		} else if (timecardType == "CREW2" || timecardType == 'C2') {
			Helper.showScreen("Timecard", "CREW2", '', 'crewtimecard', me, '');
		} else if (timecardType == "7DSAG" || timecardType == "7S") {
			Helper.showScreen("Timecard", "7DSAG", '', 'crewtimecard', me, '');
		} else if (timecardType == "1DSAG") {
			Helper.showScreen("Timecard", "1DSAG", '', 'onedaysagtimecard', me, '');
		}

	},

	/*
	 * when the window gets focus. Before transfering to the timecard window, the compute sessionStorage is set to 'no'. The timecard sets the compute sessionStorage to 'yes' on every compute. If the window gets focus and the compute flag is 'yes', then the 'workBatch' aka 'timecards' screen is
	 * shown and the list is refreshed.
	 */
	computeOnFocus : function() {
		var me = this;
		if (Helper.getComputeFlag() && Helper.getBatchId() != null && Helper.getBatchId() != "") {
			if (!me.lookupReference('dspTotalGross')) {
				return;
			}
			me.getTimecardList();
			// Get Tabpanel Object
			/*
			 * var tabPanel = Ext.ComponentQuery.query('#centerTabPanelItemId')[0]; var timecardScreenView = Ext.ComponentQuery.query('#Timecards', tabPanel)[0]; var timecardController = timecardScreenView.getController(); // refresh the work batch(timecards screen)
			 * timecardController.lookupReference('timecardGrid').getStore().loadPage(1);
			 */
			// set Compute flag
			Helper.setComputeFlag(false);
		}
	},

	// close hourtimecard/crewtimecard if timmecards window close
	closeTimecardWindow : function() {
		var timecardView = Ext.ComponentQuery.query('#Timecard')[0];
		if (timecardView != undefined) {
			timecardView.destroy();
		}
	},

	/*
	 * isHideGross : function(currentClientData) { var isHideGross = false; if ((currentClientData != null) && (currentClientData.hideGrossFromProjectUser != null) && (currentClientData.hideGrossFromProjectUser == "1") && (Helper.isProjectUser())) { isHideGross = true; } return isHideGross; },
	 */

	onNewHourcardBtnClick : function(btn) {
		// write code for new hour card
		var me = this;
		if (me.checkBatchSelectedOrNot()) {
			if (Helper.getBatchType().toUpperCase() == "FeeOnly".toUpperCase()) {
				Helper.showMessage("Error", "Hourcards are not allowed in Batch Type - Fee Only.", btn, Ext.MessageBox.ERROR);
			} else {
				// Close timecard window if exists
				me.closeTimecardScreenIfExists();
				// open hourcard view
				me.openTimecard("-1", "-1", Helper.getBatchId(), "HRC", "", 0);
			}
		}

	},
	onEditTimecardBtnClick : function(btn) {
		// write code for edit timecard
		var me = this;
		if (me.checkBatchSelectedOrNot()) {
			var selectedTimecardRecord = me.lookupReference('timecardGrid').getSelection()[0];
			if ((selectedTimecardRecord != null) && (selectedTimecardRecord.get('timecardHeaderId') != null) && (selectedTimecardRecord.get('timecardHeaderId') > 0)) {
				me.openExistingTimecard(selectedTimecardRecord);
			}
		}

	},

	onNotesBtnClick : function(btn) {
		// write code for notes
		var me = this;
		if (me.checkBatchSelectedOrNot()) {
			var me = this;
			var timeCardNoteWindow = Ext.create('CapsPay.view.common.note.NoteWindow');
			var timeCardNoteController = timeCardNoteWindow.getController();
			var timecardSelected = me.lookupReference('timecardGrid').getSelectionModel().getSelection()[0];
			if (timecardSelected != undefined) {
				var parentKey = timecardSelected.getData().timecardHeaderId;
				var parentTable = 'TCH';
				timeCardNoteController.lookupReference('txtParentKey').setValue(parentKey);
				timeCardNoteController.lookupReference('txtParentTable').setValue(parentTable);
				timeCardNoteController.lookupReference('isShowOnInvoiceColumn').hide();
				timeCardNoteController.lookupReference('isShowOnInvoiceCb').hide();
				var noteStore = timeCardNoteController.getStore('noteWindowList');
				noteStore.getProxy().setExtraParams({
					'parentKey' : parentKey,
					'parentTable' : parentTable
				});
				noteStore.load();
			} else {
				timeCardNoteController.lookupReference('onRefreshBtn').disable();
			}
			// pass parent controller to pop up window
			timeCardNoteController.parentViewController = me;
		}
	},

	onMoveCardsBtnClick : function(btn) {
		// write code for move cards
		var me = this;
		try {
			var batchCmb = Ext.ComponentQuery.query('#headerBatchComboItemId')[0];
			var batchId = batchCmb.getValue();
			var batchType = batchCmb.getSelectedRecord().get('batchType');

			var timecardGrid = me.lookupReference('timecardGrid');
			var selectedIds = "";
			var count = 0;
			if (timecardGrid.getSelection() != undefined && timecardGrid.getSelection().length > 0) {
				for (var i = 0; i < timecardGrid.getSelection().length; i++ ) {
					if (timecardGrid.getSelection()[i].get('timecardHeaderId')) {
						if (selectedIds.length > 0)
							selectedIds += ',';
						selectedIds += "'" + timecardGrid.getSelection()[i].get('timecardHeaderId') + "'";
						count++;
					}
				}
			}
			var moveTimecardView = Ext.create('CapsPay.view.mainview.batch.timecards.movetimecards.MoveTimecardWindow');
			var moveTimecardViewController = moveTimecardView.getController();

			if (selectedIds != null && selectedIds != "") {
				moveTimecardViewController.timecardHeaderIds = selectedIds;
			}
			var selectedCardMsg = 'You Have selected ' + count + ' cards to move to another batch';
			var batchTypeMsg = 'The drop-down list shows open batches in this project with batch-type = ' + batchType;
			moveTimecardViewController.lookupReference('dspNoOfSelectedTimecard').setText(selectedCardMsg);
			moveTimecardViewController.lookupReference('dspBatchTypeOfTimecard').setText(batchTypeMsg);

			var targetBatchStore = moveTimecardViewController.getStore('targetedBatchComboList');
			targetBatchStore.getProxy().setExtraParams({
				'projectId' : Helper.getProjectId(),
				'batchId' : batchId,
				'batchType' : batchType,
				'lockedClientId' : 0
			});
			targetBatchStore.load();

			moveTimecardViewController.timecardController = me;
		} catch (e) {
			Ext.log.error(me.$className + ': Unhandled Exception: ', e.description || e.message);
			throw e;
		}
	},

	onChangeLocationBtnClick : function(btn) {
		// write code for change location
		var me = this;
		try {
			if (me.checkBatchSelectedOrNot()) {
				/*
				 * var batchCmb = Ext.ComponentQuery.query('#headerBatchComboItemId')[0]; var batchId = batchCmb.getValue(); var batchType = batchCmb.getSelectedRecord().get('batchType');
				 */

				var timecardGrid = me.lookupReference('timecardGrid');
				var selectedIds = "";
				var count = 0;
				if (timecardGrid.getSelection() != undefined && timecardGrid.getSelection().length > 0) {
					for (var i = 0; i < timecardGrid.getSelection().length; i++ ) {
						if (timecardGrid.getSelection()[i].get('timecardHeaderId')) {
							if (selectedIds.length > 0)
								selectedIds += ',';
							selectedIds += "'" + timecardGrid.getSelection()[i].get('timecardHeaderId') + "'";
							count++;
						}
					}
				}
				if (timecardGrid.getSelection() != undefined && timecardGrid.getSelection().length > 0) {

					var changeLocationView = Ext.create('CapsPay.view.mainview.batch.timecards.changelocation.ChangeLocationWindow');
					var changeLocationViewController = changeLocationView.getController();

					if (selectedIds != null && selectedIds != "") {
						changeLocationViewController.timecardHeaderIds = selectedIds;
					}
					var selectedCardMsg = 'You have selected to change the location on ' + count + ' card.';
					changeLocationViewController.lookupReference('dspNoOfSelectedTimecardToChangeLocation').setText(selectedCardMsg);

					var targetBatchStore = changeLocationViewController.getStore('targetedLocationComboList');
					targetBatchStore.getProxy().setExtraParams({
						'projectId' : Helper.getProjectId()
					});
					targetBatchStore.load();

					changeLocationViewController.timecardController = me;
				}
			}
		} catch (e) {
			Ext.log.error(me.$className + ': Unhandled Exception: ', e.description || e.message);
			throw e;
		}

	},

	onSearchBtnClick : function(btn) {
		var me = this;
		if (me.checkBatchSelectedOrNot()) {
			me.getTimecardList();
			me.setButtonsDisabled();
			if (me.lookupReference('lookupEmployeeBtn')) {
				me.lookupReference('lookupEmployeeBtn').enable();
			}
		}
	},

	onDeleteTimecardBtnClick : function(btn) {
		// write code for delete time card
		var me = this;
		if (me.checkBatchSelectedOrNot()) {
			if (me.checkStatusOpenOnly()) {
				if (me.lookupReference('timecardGrid').getSelection().length > 0) {
					var numOfTimecards = me.lookupReference('timecardGrid').getSelection().length;
					var msg = "Are you sure you want to delete";

					if (numOfTimecards > 1) {
						msg = msg + " these " + numOfTimecards + " timecards from the batch?";
					} else {
						msg = msg + " this timecard from the batch?";
					}
					Ext.Msg.show({
						title : 'Confirm',
						msg : msg,
						buttons : Ext.Msg.YESNO,
						icon : Ext.Msg.QUESTION,
						fn : function(btn) {
							if (btn === 'yes') {
								me.deleteTimecard();
								me.setButtonsDisabled();
								me.onClearBtnClick();
							} else {
								return;
							}
						}
					});
				}
			}
		}
	},

	deleteTimecard : function(btn) {
		var me = this;
		var timecards = me.lookupReference('timecardGrid');
		var json = [];
		var selectedId = "";

		for (var i = 0; i < timecards.getSelection().length; i++ ) {
			if (timecards.getSelection()[i].get('timecardHeaderId')) {
				if (selectedId.length > 0)
					selectedId += ',';
				selectedId += timecards.getSelection()[i].get('timecardHeaderId');
				json[i] = timecards.getSelection()[i].get('timecardHeaderId');
			}
		}

		if (selectedId != null && selectedId != "") {
			var paramsObject = {
				timecardHeaderIds : selectedId,
				updateUser : Helper.getLoginUserId()
			};
			me.sendAjaxRequestForDeleteTimecard('timecardController/deleteTimecards', paramsObject, me.lookupReference('timecardForm'), me.lookupReference('timecardGrid'), true, '');
		}
	},

	sendAjaxRequestForDeleteTimecard : function(serviceUrl, paramsObject, currentForm, currentGrid, isReloadGrid, message) {
		var me = this;
		Ext.Ajax.setTimeout(360000);
		Ext.Ajax.request({
			url : serviceUrl,
			timeout : 360000, // 120 seconds
			method : 'POST',
			params : paramsObject,
			// jsonData : formValues,
			success : function(response) {
				try {
					me.getTimecardList();
					Ext.MessageBox.hide();
					me.setButtonsDisabled();
				} catch (ex) {
					// Hide the progress bar upon success of operation
					Ext.MessageBox.hide();
					if (ex.Message) {
						Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
					}

				}
			},
			failure : function(response) {
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				} else {
					// Ext.Msg.alert('Whoops', 'Something wrong happened!');
				}
			}
		});
	},

	/*
	 * submitToCaps : function() { if (btn === 'yes') { Helper.showProgressWin('Updating, please wait...', 'Updating...'); Ext.MessageBox.hide(); } else { return; } },
	 */
	onRefreshBtnClick : function(btn) {
		var me = this;
		if (me.checkBatchSelectedOrNot()) {
			if (me.lookupReference('timecardForm') && me.lookupReference('timecardForm').getForm()) {
				if (me.lookupReference('occupationCodeCmb') != undefined && me.lookupReference('occupationCodeCmb').getStore() != undefined) {
					me.lookupReference('timecardForm').reset();
				}
			}
			me.lookupReference('timecardGrid').getStore().removeAll();
			me.selectedRecordId = [];
			me.getTimecardList();
			

			/*me.lookupReference('cbFlagged').setValue(false);
			me.lookupReference('cbErrors').setValue(false);
			me.lookupReference('cbNotes').setValue(false);

			if (me.lookupReference('timecardForm') && me.lookupReference('timecardForm').getForm()) {
				if (me.lookupReference('occupationCodeCmb') != undefined && me.lookupReference('occupationCodeCmb').getStore() != undefined) {
					me.lookupReference('timecardForm').reset();
				}
			}
			me.lookupReference('timecardGrid').getStore().removeAll();
			me.lookupReference('timecardGrid').getStore().loadPage(1);
			// me.manageToolbarButtons(isEtcBatch, batchType, batchStatus, headerBatchId);
			me.setButtonsDisabled();
			if (me.lookupReference('lookupEmployeeBtn')) {
				me.lookupReference('lookupEmployeeBtn').enable();
			}*/
			 
		}

	},
	getTimecardList : function() {
		Helper.showProgressWin('Loading, please wait...', 'Loading..');
		var me = this;
		var headerBatchId = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getValue();
		var isShowFlagged = me.lookupReference('cbFlagged').getValue();
		var isShowErrored = me.lookupReference('cbErrors').getValue();
		var isShowNotes = me.lookupReference('cbNotes').getValue();
		var timecardListStore = me.getStore('timecardList');
		// load timecards list
		if (headerBatchId > 0) {
			timecardListStore.getProxy().setExtraParams({
				'batchId' : headerBatchId,
				'isShowFlagged' : isShowFlagged == false ? null : 1,
				'isShowErrored' : isShowErrored == false ? null : 1,
				'isShowNotes' : isShowNotes == false ? null : 1,
				'isClientUser' : Helper.isClientUser() == false ? 0 : 1
			});
			timecardListStore.load();
			// timecard details
			var isClientUser = Helper.isClientUser() == false ? 0 : 1;
			var timecardDetailStore = Helper.getStoreObject('timecardController/getTimecardHeaderDetails', 'CapsPay.model.batch.Timecard', {
				'batchId' : headerBatchId,
				'isClientUser' : isClientUser
			}, false);

			if (!me.lookupReference('dspTotalGross')) {
				return;
			}
			// Set header details
			timecardDetailStore.load(function(records, operation, success) {
				if (success) {
					/*
					 * //hide the progress window Ext.MessageBox.hide();
					 */

					var timecardDetail = Ext.decode(operation._response.responseText);
					if (me.lookupReference('dspTimecards') != undefined) {
						me.lookupReference('dspTimecards').setValue(timecardDetail.timecardCount);
					}
					var totalGross = "";
					if (timecardDetail.batchTotalGross != null && timecardDetail.batchTotalEstimatedGross != null) {
						if (parseFloat(timecardDetail.batchTotalGross) == parseFloat(timecardDetail.batchTotalEstimatedGross)) {
							totalGross = Ext.util.Format.number(timecardDetail.batchTotalGross, '0,000.00') + "     " + "=";
						} else {
							totalGross = Ext.util.Format.number(timecardDetail.batchTotalGross, '0,000.00') + "     " + "X";
						}
					} else {
						totalGross = Ext.util.Format.number((timecardDetail.batchTotalGross == null ? 0 : timecardDetail.batchTotalGross), '0,000.00') + "     ";
					}
					var dueDate = Ext.util.Format.date(Ext.util.Format.date(new Date(timecardDetail.dueDate), Helper.getDefaultDateTimeFormat()), 'm/d/Y');
					if (dueDate == "01/01/1900") {
						dueDate = "";
					}
					try {
						if (me.lookupReference('dspTotalGross')) {
							me.lookupReference('dspTotalGross').setValue(totalGross);
							me.lookupReference('dspTotalEstimated').setValue(Ext.util.Format.number((timecardDetail.batchTotalEstimatedGross == null ? 0 : timecardDetail.batchTotalEstimatedGross), '0,000.00'));
							me.lookupReference('dspFlagged').setValue((timecardDetail.batchFlaggedCount == null ? 0 : timecardDetail.batchFlaggedCount));
							me.lookupReference('dspErrors').setValue((timecardDetail.batchErrorCount == null ? 0 : timecardDetail.batchErrorCount));
							me.lookupReference('dspDueDate').setValue(dueDate);
							me.lookupReference('dspCreatedDate').setValue(Ext.util.Format.date(Ext.util.Format.date(new Date(timecardDetail.createdDate), Helper.getDefaultDateTimeFormat()), 'm/d/Y'));
						} else {
							Ext.MessageBox.hide();
							return;
						}

					} catch (e) {
						Ext.log.error(me.$className + ': Unhandled Exception: ', e.description || e.message);
						throw e;
					}
					var batchStatus = timecardDetail.batchStatus;
					me.batchStatus = timecardDetail.batchStatus;
					me.processStatus = timecardDetail.processStatus;
					me.manageToolbarButtons1(timecardDetail.isEtcBatch, timecardDetail.batchType, batchStatus, timecardDetail.processStatus, timecardDetail.isChecksPrinted, headerBatchId, timecardDetail);
					if (Helper.isClientUser()) {
						if (me.lookupReference('batchAdjustedFromColumn')) {
							me.lookupReference('batchAdjustedFromColumn').setHidden(true);
						}
						if (me.lookupReference('batchAdjustedToColumn')) {
							me.lookupReference('batchAdjustedToColumn').setHidden(true);
						}

					} else {
						if (timecardDetail.batchAdjustedFrom != null) {
							me.lookupReference('batchAdjustedFromColumn').setHidden(false);
						} else {
							me.lookupReference('batchAdjustedFromColumn').setHidden(true);
						}
						if (timecardDetail.batchAdjustedTo != null) {
							me.lookupReference('batchAdjustedToColumn').setHidden(false);
						} else {
							me.lookupReference('batchAdjustedToColumn').setHidden(true);
						}
					}
					me.setButtonsForBatchType();

				}
				me.setButtonsDisabled();
			});
		}
	},

	showStatus : function(batchStatus) {
		if (batchStatus == "Completed") {
			batchStatus = "Input Complete";
		}
		if (batchStatus == "Submitted") {
			batchStatus = "Submitted to CAPS";
		}
		if (batchStatus == "Approved") {
			batchStatus = "Review Complete";
		}
		if (batchStatus == "Sent") {
			batchStatus = "Imported";
		}
		// If batch is internal use
		if (batchStatus == "Open") {
			if (Helper.getCurrentBatchData() != null) {
				if (Helper.getCurrentBatchData().isInternalUse == 1) {
					batchStatus = "Open / Internal-only";
				}
			}
		}

		return batchStatus;
	},

	manageToolbarButtons1 : function(isEtcBatch, batchType, batchStatus, processStatus, isChecksPrinted, headerBatchId, timecardDetail) {
		var me = this;
		var titleStatus = processStatus;
		if (titleStatus != null && titleStatus.length > 1) {
			titleStatus = " / " + titleStatus;
		} else {
			titleStatus = "";
		}
		var invoiceGroup = "";
		if (timecardDetail.invoiceGroupId != null && !Ext.isEmpty(timecardDetail.invoiceGroupId) && timecardDetail.invoiceGroupId != 0) {
			invoiceGroup = invoiceGroup + " as IG " + timecardDetail.invoiceGroupId;
		}

		if (batchStatus != null && batchStatus != "" && batchStatus.length > 0) {
			var isHasOutstandingBalance = (Helper.getCurrentClientData().isHasOutstandingBalance == 1 && Helper.getUserType() == "I");
			me.lookupReference('titleInfo').setText(
					timecardDetail.batchType + " Batch " + headerBatchId + " " + me.showStatus(batchStatus) + invoiceGroup + (timecardDetail.isEtcBatch == 1 ? " from ETC" : "") + titleStatus + "</span><span class=\"bw-grid-adjustment-cp\">&nbsp;&nbsp;&nbsp;"
							+ (isHasOutstandingBalance ? "Client Has Outstanding Balance, Please Contact Supervisor." : "") + "</b>");
		}

		// var approveBatchBtn = Ext.ComponentQuery.query('button[text="Approve Batch"]')[0];
		var batchCompleteBtn = Ext.ComponentQuery.query('#tbBatchCompleteBtnItemId')[0];
		var receivedByCapsBtn = Ext.ComponentQuery.query('#tbReceivedByCapsBtnItemId')[0];
		var reOpenBatchBtn = Ext.ComponentQuery.query('button[text="ReOpen Batch"]')[0];
		// var rejectBatchBtn = Ext.ComponentQuery.query('button[text="Reject Batch"]')[0];
		// var calcBillingBtn = Ext.ComponentQuery.query('button[text="Calc Billing"]')[0];
		var displayReportBtn = Ext.ComponentQuery.query('button[text="Display Reports"]')[0];
		var preInvoiceBtn = Ext.ComponentQuery.query('button[text="Pre-Invoice"]')[0];
		var auditRptBtn = Ext.ComponentQuery.query('button[text="Audit Rpt"]')[0];
		var rejectBatchBtn = Ext.ComponentQuery.query('button[text="Reject Batch"]')[0];
		var reviewBatchBtn = Ext.ComponentQuery.query('button[text="Review Batch"]')[0];
		var newHourCardBtn = Ext.ComponentQuery.query('button[text="New Hour Card"]')[0];
		var newTimeCardBtn = Ext.ComponentQuery.query('button[text="New Timecard"]')[0];
		var deleteTimecardBtn = Ext.ComponentQuery.query('button[text="Delete Timecard"]')[0];
		var editTimecardBtn = Ext.ComponentQuery.query('button[text="Edit Timecard"]')[0];
		var tcRptBtn = Ext.ComponentQuery.query('button[text="TC Rpt"]')[0];
		var pointZeroBtn = Ext.ComponentQuery.query('button[text="PointZero"]')[0];
		var notesBtn = Ext.ComponentQuery.query('button[text="Notes"]')[0];
		var approveBatchBtn = Ext.ComponentQuery.query('button[text="Approve Batch"]', me.getView())[0];

		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', me.getView())[0];
		var clearBtn = Ext.ComponentQuery.query('button[text="Clear"]', me.getView())[0];
		var computeBatchBtn = Ext.ComponentQuery.query('button[text="Compute Batch"]', me.getView())[0];
		var moveCardsBtn = Ext.ComponentQuery.query('button[text="Move Cards"]', me.getView())[0];
		var changeLocationBtn = Ext.ComponentQuery.query('button[text="Change Location"]', me.getView())[0];
		var completeBatchBtn = Ext.ComponentQuery.query('button[text="Batch is Complete"]', me.getView())[0];
		approveBatchBtn.hide();
		batchCompleteBtn.hide();
		receivedByCapsBtn.hide();
		reOpenBatchBtn.hide();
		rejectBatchBtn.hide();
		// calcBillingBtn.hide();
		// displayReportBtn.hide();
		preInvoiceBtn.hide();
		if (me.isAllowedAuditReport()) {
			auditRptBtn.show();
		} else {
			auditRptBtn.hide();
		}

		if (Helper.isClientUser()) {
			if (me.lookupReference('checkMemoTxt')) {
				me.lookupReference('checkMemoTxt').hide();
			}
			if (me.lookupReference('showErrorsBtn')) {
				me.lookupReference('showErrorsBtn').hide();
			}
		} else {
			if (me.lookupReference('showErrorsBtn')) {
				me.lookupReference('showErrorsBtn').show();
			}
		}

		if (batchStatus != null) {
			if ((batchStatus == 'InReview' && isEtcBatch == 1) || (batchStatus == 'Open' && isEtcBatch == 1 && timecardDetail.isReviewed == 1)) {
				rejectBatchBtn.show();
			}
			if (batchStatus == 'Submitted' && isEtcBatch == 1) {
				reviewBatchBtn.show();
				if (me.lookupReference('tbEmployeeBtn')) {
					me.lookupReference('tbEmployeeBtn').disable();
				}
				if (me.lookupReference('tbEorEmployeeBtn')) {
					me.lookupReference('tbEorEmployeeBtn').disable();
				}
				if (me.lookupReference('tbMatchBtn')) {
					me.lookupReference('tbMatchBtn').disable();
				}
				newHourCardBtn.disable();
				newTimeCardBtn.disable();
				deleteTimecardBtn.disable();
				editTimecardBtn.disable();
				tcRptBtn.enable();
				pointZeroBtn.disable();
				notesBtn.hide();
				if (me.lookupReference('checkMemoTxt')) {
					me.lookupReference('checkMemoTxt').hide();
				}
				computeBatchBtn.disable();
				clearBtn.disable();
				saveBtn.disable();
				moveCardsBtn.disable();
				changeLocationBtn.disable();
				if (me.lookupReference('formSaveBtn')) {
					me.lookupReference('formSaveBtn').disable();
				}
				if (me.lookupReference('lookupEmployeeBtn')) {
					me.lookupReference('lookupEmployeeBtn').disable();
				}
				// hide the progress window
				Ext.MessageBox.hide();
				return;
			}

			reviewBatchBtn.hide();
			// if(Helper.isOpen(batchStatus) && batchType.toUpperCase() != "Reissue-Checks".toUpperCase()) {
			if (Helper.isOpen(batchStatus)) {
				if (!Helper.isClientUser()) {
					clearBtn.enable();
					saveBtn.enable();
					moveCardsBtn.enable();
					changeLocationBtn.enable();
					// calcBillingBtn.show();
					if (timecardDetail.reportAuditId != null) {
						displayReportBtn.show();
					}
					if (me.lookupReference('checkMemoTxt')) {
						me.lookupReference('checkMemoTxt').show();
					}
				}
				newTimeCardBtn.enable();
				computeBatchBtn.enable();
				if (me.lookupReference('formSaveBtn')) {
					me.lookupReference('formSaveBtn').enable();
				}
				if (me.lookupReference('lookupEmployeeBtn')) {
					me.lookupReference('lookupEmployeeBtn').enable();
				}

				if (me.isHasPermissionForBatchApproval()) {
					approveBatchBtn.show();
				} else {
					approveBatchBtn.hide();
				}

				if (batchStatus == "Submitted") {
					if (me.isHasPermissionForBatchRejection()) {
						rejectBatchBtn.show();
					} else {
						rejectBatchBtn.hide();
					}
				}

				if (Helper.isClientUser()) {
					batchCompleteBtn.show();
				} else {
					batchCompleteBtn.hide();
					if (batchStatus == "Open" || batchStatus == "Completed") {
						receivedByCapsBtn.show();
					} else {
						receivedByCapsBtn.hide();
					}
				}

			} else {
				if (me.lookupReference('checkMemoTxt')) {
					me.lookupReference('checkMemoTxt').hide();
				}
				newHourCardBtn.disable();
				newTimeCardBtn.disable();
				computeBatchBtn.disable();
				clearBtn.disable();
				saveBtn.disable();
				moveCardsBtn.disable();
				changeLocationBtn.disable();

				if (me.lookupReference('formSaveBtn')) {
					me.lookupReference('formSaveBtn').disable();
				}
				if (me.lookupReference('lookupEmployeeBtn')) {
					me.lookupReference('lookupEmployeeBtn').disable();
				}
				deleteTimecardBtn.disable();

				if (batchStatus == "Submitted") {
					if (me.isHasPermissionForBatchApproval()) {
						approveBatchBtn.show();
					} else {
						approveBatchBtn.hide();
					}
					if (me.isHasPermissionForBatchRejection()) {
						rejectBatchBtn.show();
					} else {
						rejectBatchBtn.hide();
					}
				}
				if (batchStatus != "Sent" && Ext.isEmpty(processStatus)) {
					if (me.isHasPermissionForBatchApproval()) {
						reOpenBatchBtn.show();
					} else {
						reOpenBatchBtn.hide();
					}
				}

				if (batchStatus == "Sent" && Ext.isEmpty(processStatus)) {
					if (Permission.getIsMasterAdmin() || Permission.isUserAuthorized('PaBatchOpenSent')) {
						reOpenBatchBtn.show();
					} else {
						reOpenBatchBtn.hide();
					}
				}

				if (batchStatus == "Completed") {
					if (Helper.isClientUser() && !Helper.isProjectUser()) {
						receivedByCapsBtn.show();
						reOpenBatchBtn.show();
					}
					batchCompleteBtn.hide();
				}
				
				if (batchStatus == "Approved" && !Helper.isClientUser()) {
					preInvoiceBtn.show();
					if (batchType.toUpperCase() == "Reissue-Checks".toUpperCase()) {
						preInvoiceBtn.setText('Invoice');
					} else {
						preInvoiceBtn.setText('Pre-Invoice');
					}
				}
				if (me.lookupReference('lastName')) {
					me.lookupReference('lastName').setReadOnly(true);
				}
				if (me.lookupReference('firstName')) {
					me.lookupReference('firstName').setReadOnly(true);
				}
				if (me.lookupReference('ssn')) {
					me.lookupReference('ssn').setReadOnly(true);
				}
			}
		}

		// hide the progress window
		Ext.MessageBox.hide();
	},

	isHasPermissionForBatchApproval : function() {
		var isBatchApproval = false;
		if (Permission.getIsMasterAdmin()) {
			// if the user is a master admin
			isBatchApproval = true;
		} else {
			var userRoles = Permission.getUserRolesList();
			if (userRoles != null || userRoles != undefined) {
				for (var i = 0; i < userRoles.length; i++ ) {
					if (userRoles[i] == "BatchApproval") {
						isBatchApproval = true;
						break;
					}
				}
			}
		}
		return isBatchApproval;
	},

	isHasPermissionForBatchRejection : function() {
		var isBatchRejection = false;
		var userRoles = Permission.getUserRolesList();
		if (userRoles != null || userRoles != undefined) {
			for (var i = 0; i < userRoles.length; i++ ) {
				if (userRoles[i] == "BatchRejection") {
					isBatchRejection = true;
					break;
				}
			}
		}
		return isBatchRejection;
	},

	isAllowedAuditReport : function() {
		var isAuditReport = false;
		if (Helper.isClientUser() && !Helper.isProjectUser()) {
			// client Admin users can run the audit report
			isAuditReport = true;
		}

		var userRoles = Permission.getUserRolesList();
		if (userRoles != null || userRoles != undefined) {
			for (var i = 0; i < userRoles.length; i++ ) {
				if (userRoles[i] == "AuditReport") {
					isAuditReport = true;
					break;
				}
			}
		}

		return isAuditReport;
	},

	/*
	 * manageToolbarButtons : function(isEtcBatch, batchType, batchStatus, headerBatchId) {
	 * 
	 * var me = this; var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', me.getView())[0]; var newHourCardBtn = Ext.ComponentQuery.query('button[text="New Hour Card"]', me.getView())[0]; var newTimeCardBtn = Ext.ComponentQuery.query('button[text="New Timecard"]', me.getView())[0]; var
	 * approveBatchBtn = Ext.ComponentQuery.query('button[text="Approve Batch"]', me.getView())[0]; var computeBatchBtn = Ext.ComponentQuery.query('button[text="Compute Batch"]', me.getView())[0]; var calcBillingBtn = Ext.ComponentQuery.query('button[text="Calc Billing"]', me.getView())[0]; var
	 * receivedByCapsBtn = me.lookupReference('tbReceivedByCapsBtn');//Ext.ComponentQuery.query('button[text="Received By Caps"]', me.getView())[0]; var reOpenBatchBtn = Ext.ComponentQuery.query('button[text="ReOpen Batch"]', me.getView())[0]; var clearBtn =
	 * Ext.ComponentQuery.query('button[text="Clear"]', me.getView())[0]; var preInvoiceBtn = Ext.ComponentQuery.query('button[text="Pre-Invoice"]', me.getView())[0]; var matchBtn = Ext.ComponentQuery.query('button[text="Match"]', me.getView())[0]; var rejectBatchBtn =
	 * Ext.ComponentQuery.query('button[text="Reject Batch"]', me.getView())[0]; var notesBtn = Ext.ComponentQuery.query('button[text="Notes"]', me.getView())[0]; var editTimecardBtn = Ext.ComponentQuery.query('button[text="Edit Timecard"]', me.getView())[0]; var deleteTimecardBtn =
	 * Ext.ComponentQuery.query('button[text="Delete Timecard"]', me.getView())[0]; var moveCardsBtn = Ext.ComponentQuery.query('button[text="Move Cards"]', me.getView())[0]; var changeLocationBtn = Ext.ComponentQuery.query('button[text="Change Location"]', me.getView())[0]; var employeeBtn =
	 * Ext.ComponentQuery.query('button[text="Employee"]', me.getView())[0]; var eorEmpBtn = Ext.ComponentQuery.query('button[text="Eor-Emp"]', me.getView())[0]; var displayReportBtn = Ext.ComponentQuery.query('button[text="Display Reports"]', me.getView())[0]; var pointZeroBtn =
	 * Ext.ComponentQuery.query('button[text="PointZero"]', me.getView())[0]; var reviewBatchBtn = Ext.ComponentQuery.query('button[text="Review Batch"]', me.getView())[0]; var tcRptBtn = Ext.ComponentQuery.query('button[text="TC Rpt"]', me.getView())[0]; var lookupEmployeeBtn =
	 * me.lookupReference('lookupEmployeeBtn'); var formSaveBtn = me.lookupReference('formSaveBtn'); var batchType = Helper.getBatchType();
	 * 
	 * //Manage Buttons notesBtn.hide();// me.lookupReference('notesBtnSep').hide(); //newTimeCardBtn.hide(); me.lookupReference('newTimecardBtnSep').hide(); employeeBtn.hide(); //me.lookupReference('tbEmployeeBtnSep').hide(); eorEmpBtn.hide(); //me.lookupReference('tbEorEmployeeBtnSep').hide();
	 * matchBtn.hide(); //me.lookupReference('tbMatchBtnSep').hide(); deleteTimecardBtn.hide(); //me.lookupReference('deleteTimecardBtnSep').hide(); moveCardsBtn.hide();// me.lookupReference('moveCardsBtnSep').hide(); changeLocationBtn.hide();// me.lookupReference('changeLocationBtnSep').hide();
	 * me.lookupReference('tbComputeAllBtn').hide();// me.lookupReference('tbComputeAllBtnSep').hide(); editTimecardBtn.hide(); //me.lookupReference('editTimecardBtnSep').hide(); rejectBatchBtn.hide(); //me.lookupReference('tbRejectBatchBtnSep').hide(); reOpenBatchBtn.hide();
	 * //me.lookupReference('tbReOpenBatchBtnSep').hide(); displayReportBtn.hide(); //me.lookupReference('tbDisplayReportBtnSep').hide(); receivedByCapsBtn.hide(); //me.lookupReference('tbReceivedByCapsBtnSep').hide(); preInvoiceBtn.hide();// me.lookupReference('tbPreInvoiceBtnSep').hide();
	 * approveBatchBtn.hide(); //me.lookupReference('tbApproveBatchBtnSep').hide(); rejectBatchBtn.hide(); //me.lookupReference('tbRejectBatchBtnSep').hide(); calcBillingBtn.hide(); //me.lookupReference('tbCalcBillingSep').hide(); computeBatchBtn.hide();//
	 * me.lookupReference('tbComputeBatchBtnSep').hide(); saveBtn.setDisabled(true); clearBtn.setDisabled(true); formSaveBtn.setDisabled(true); lookupEmployeeBtn.setDisabled(true); reviewBatchBtn.hide();
	 * 
	 * //Based on batchStatus if ((batchStatus == 'Open' || batchStatus == 'Submitted' && isEtcBatch == 0) || (batchStatus == 'InReview' && isEtcBatch == 1)) { newTimeCardBtn.setDisabled(false); //me.lookupReference('newTimecardBtnSep').show(); newHourCardBtn.setDisabled(false);
	 * //me.lookupReference('newHourcardBtnSep').show(); saveBtn.setDisabled(false);// me.lookupReference('tbSaveBtnSep').show(); clearBtn.setDisabled(false); //me.lookupReference('tbMatchBtnSep').show(); computeBatchBtn.setHidden(false); //me.lookupReference('tbComputeBatchBtnSep').show();
	 * calcBillingBtn.setHidden(false); //me.lookupReference('tbCalcBillingSep').show(); approveBatchBtn.setHidden(false);// me.lookupReference('tbApproveBatchBtnSep').show(); reOpenBatchBtn.hide(); //me.lookupReference('tbReOpenBatchBtnSep').hide(); if (batchStatus == 'Open') {
	 * receivedByCapsBtn.setHidden(false); //me.lookupReference('tbReceivedByCapsBtnSep').show(); if (!Helper.isClientUser()) { moveCardsBtn.show(); //me.lookupReference('moveCardsBtnSep').show(); changeLocationBtn.show();// me.lookupReference('changeLocationBtnSep').show(); } } else if
	 * ((batchStatus == 'Submitted')) { rejectBatchBtn.setHidden(false); // me.lookupReference('tbRejectBatchBtnSep').show(); displayReportBtn.setHidden(false); //me.lookupReference('tbDisplayReportBtnSep').show(); } else if (batchStatus == 'InReview' && isEtcBatch == 1) { rejectBatchBtn.show();
	 * //me.lookupReference('tbRejectBatchBtnSep').show(); displayReportBtn.setHidden(true); //me.lookupReference('tbDisplayReportBtnSep').hide(); // reOpenBatchBtn.hide(); me.lookupReference('tbReOpenBatchBtnSep').hide(); receivedByCapsBtn.hide();
	 * //me.lookupReference('tbReceivedByCapsBtnSep').hide(); } } if ((batchStatus == 'Submitted' && isEtcBatch == 1) || (batchStatus == 'Sent to GL') || (batchStatus == 'Sent' || batchStatus =='Completed') || batchStatus == 'Approved' || batchStatus == 'Pre-Invoiced' || (batchStatus == 'Approved' &&
	 * isEtcBatch == 1) || batchStatus == 'Invoiced') { newHourCardBtn.setDisabled(true); newTimeCardBtn.show(); //me.lookupReference('newTimecardBtnSep').show(); newTimeCardBtn.setDisabled(true); saveBtn.setDisabled(true); clearBtn.setDisabled(true); matchBtn.show();
	 * //me.lookupReference('tbMatchBtnSep').show(); matchBtn.setDisabled(true); reviewBatchBtn.show(); reviewBatchBtn.setDisabled(false); formSaveBtn.setDisabled(true); lookupEmployeeBtn.setDisabled(true); if (batchStatus == 'Submitted' && isEtcBatch == 1) { computeBatchBtn.show();
	 * //me.lookupReference('tbComputeBatchBtnSep').show(); computeBatchBtn.setDisabled(true); pointZeroBtn.setDisabled(true); reOpenBatchBtn.hide();// me.lookupReference('tbReOpenBatchBtnSep').hide(); receivedByCapsBtn.hide(); // me.lookupReference('tbReceivedByCapsBtnSep').hide(); } if
	 * ((batchStatus == 'Approved' && isEtcBatch == 1)) { receivedByCapsBtn.hide(); //me.lookupReference('tbReceivedByCapsBtnSep').hide(); } if ((batchStatus == 'Sent' || batchStatus =='Completed') || batchStatus == 'Sent to GL' || batchStatus == 'Approved' || batchStatus == 'Pre-Invoiced' ||
	 * batchStatus == 'Invoiced') { computeBatchBtn.hide(); reviewBatchBtn.hide(); pointZeroBtn.setDisabled(false); reOpenBatchBtn.show(); //me.lookupReference('tbReOpenBatchBtnSep').show(); if (batchStatus == 'Approved') { preInvoiceBtn.show(); //me.lookupReference('tbPreInvoiceBtnSep').show(); }
	 * if (batchStatus == 'Pre-Invoiced' || batchStatus == 'Invoiced' || batchStatus == 'Sent to GL') { reOpenBatchBtn.hide(); //me.lookupReference('tbReOpenBatchBtnSep').hide(); receivedByCapsBtn.hide(); //me.lookupReference('tbReceivedByCapsBtnSep').hide(); } } else {
	 * computeBatchBtn.setDisabled(true); pointZeroBtn.setDisabled(true); } }
	 * 
	 * /////-----------------change/remove if (!Helper.isProduction() && (Helper.getLoginData().userId == "CAPSADMIN1" || Helper.getLoginData().userId == "PeterB" || Helper.getLoginData().userId == "PeterS")) { me.lookupReference('tbComputeAllBtn').show();
	 * //me.lookupReference('tbComputeAllBtnSep').show(); }
	 * 
	 * if (batchType == 'Accr-Payout') { newTimeCardBtn.setDisabled(true); //me.lookupReference('newTimecardBtnSep').hide(); newHourCardBtn.setDisabled(true); //me.lookupReference('newHourcardBtnSep').hide(); moveCardsBtn.hide(); //me.lookupReference('moveCardsBtnSep').hide();
	 * changeLocationBtn.hide(); //me.lookupReference('changeLocationBtnSep').hide(); saveBtn.hide(); pointZeroBtn.hide();//me.lookupReference('tbPointZeroBtnSep').hide(); tcRptBtn.hide();//me.lookupReference('tbTCReportBtnSep').hide(); } // Based On client Type if (Helper.isCommercialClient() ||
	 * batchType == 'EXTRAS' || Helper.isVenueClient()) { newTimeCardBtn.show(); //me.lookupReference('newTimecardBtnSep').show(); if (batchStatus == 'Open') { newTimeCardBtn.setDisabled(false); } if (!Helper.isVenueClient()) { pointZeroBtn.setDisabled(false);
	 * //me.lookupReference('tbPointZeroBtnSep').show(); } } else { newTimeCardBtn.setDisabled(true); //me.lookupReference('newTimecardBtnSep').hide(); deleteTimecardBtn.setDisabled(true); //me.lookupReference('deleteTimecardBtnSep').hide(); moveCardsBtn.hide();
	 * //me.lookupReference('moveCardsBtnSep').hide(); changeLocationBtn.hide(); //me.lookupReference('changeLocationBtnSep').hide(); }
	 * 
	 * if (Helper.isClientUser()) { moveCardsBtn.hide(); //me.lookupReference('moveCardsBtnSep').hide(); changeLocationBtn.hide(); //me.lookupReference('changeLocationBtnSep').hide(); newHourCardBtn.hide(); }
	 * 
	 * if ((batchStatus == 'Open') && (Permission.getIsMasterAdmin() || Permission.isUserAuthorized("PcWorkBatchCalc" , null))) { computeBatchBtn.setDisabled(false); //me.lookupReference('tbComputeBatchBtnSep').show(); } else { computeBatchBtn.setDisabled(true);
	 * //me.lookupReference('tbComputeBatchBtnSep').hide(); }
	 * 
	 * //hide the progress window Ext.MessageBox.hide(); },
	 */
	afterTimecardsWindowRender : function() {
		// set Compute flag
		Helper.setComputeFlag(false);
		var me = this;
		var batchInformation = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getSelectedRecord();
		if (batchInformation != null) {
			me.batchStatus = batchInformation.get('batchStatus');
		}

		if (!Helper.isClientUser()) {
			me.lookupReference('tbReceivedByCapsBtn').setText('Received by CAPS');
		}
		if (!Helper.isClientUser()) {
			me.lookupReference('cbNotes').show();
			me.lookupReference('cbFlagged').show();
			me.lookupReference('cbErrors').show();
			me.lookupReference('dspFlagged').show();
			me.lookupReference('dspErrors').show();
			me.lookupReference('dspTotalEstimated').show();
			me.lookupReference('dspDueDate').show();
			me.lookupReference('dspCreatedDate').show();
		} else {
			me.lookupReference('cbNotes').hide();
			me.lookupReference('cbFlagged').hide();
			me.lookupReference('cbErrors').hide();
			me.lookupReference('dspFlagged').hide();
			me.lookupReference('dspErrors').hide();
			me.lookupReference('dspDueDate').hide();
			me.lookupReference('dspTotalEstimated').hide();

			me.lookupReference('saerchField').hide();
		}

		if (Helper.isHideGross()) {
			me.lookupReference('dspTotalGross').hide();
			me.lookupReference('dspTotalEstimated').hide();
		}
		var hasRWPriv = Permission.isUserAuthorized("PcWorkBatch", null);
		var hasPreInvPriv = Permission.isUserAuthorized("PcWorkBatchPreInv", null);
		var showEmployeeButton = Permission.isUserAuthorized("EmProjectEmployee");
		if (Helper.isClientUser()) {
			if (hasRWPriv) {
				me.lookupReference('newTimecardBtn').show();
				// me.lookupReference('newTimecardBtnSep').show();
				me.lookupReference('newHourcardBtn').show();
				// me.lookupReference('newHourcardBtnSep').show();
				me.lookupReference('editTimecardBtn').show();
				// me.lookupReference('editTimecardBtnSep').show();
				me.lookupReference('tbClearBtn').show();
				// me.lookupReference('tbClearBtnSep').show();
				me.lookupReference('tbSaveBtn').show();
				// me.lookupReference('tbSaveBtnSep').show();
				me.lookupReference('deleteTimecardBtn').show();
				// me.lookupReference('deleteTimecardBtnSep').show();
				me.lookupReference('notesBtn').show();
				// me.lookupReference('notesBtnSep').show();
				me.lookupReference('moveCardsBtn').show();
				// me.lookupReference('moveCardsBtnSep').show();
				me.lookupReference('changeLocationBtn').show();
				// me.lookupReference('changeLocationBtnSep').show();
				me.lookupReference('tbComputeBatchBtn').show();
				// me.lookupReference('tbComputeBatchBtnSep').show();
				// me.lookupReference('tbComputeAllBtn').show();
				me.lookupReference('tbComputeAllBtn').hide();
				// me.lookupReference('tbComputeAllBtnSep').show();
				me.lookupReference('tbTCReportBtn').show();
				// me.lookupReference('tbTCReportBtnSep').show();
				me.lookupReference('tbBatchCompleteBtn').show();
				// me.lookupReference('tbBatchCompleteBtnSep').show();
				me.lookupReference('tbReceivedByCapsBtn').show();
				// me.lookupReference('tbReceivedByCapsBtnSep').show();
				me.lookupReference('tbReOpenBatchBtn').show();
				// me.lookupReference('tbReOpenBatchBtnSep').show();
			}

			me.lookupReference('refreshBtn').show();
			me.lookupReference('tbAuditReportBtn').show();
			// me.lookupReference('tbAuditReportBtnSep').show();
			me.lookupReference('tbPointZeroBtn').show();
			// me.lookupReference('tbPointZeroBtnSep').show();

			if (showEmployeeButton) {
				me.lookupReference('tbEmployeeBtn').show();
				// me.lookupReference('tbEmployeeBtnSep').show();
			}

		} else {
			if (hasRWPriv) {
				me.lookupReference('newTimecardBtn').show();
				// me.lookupReference('newTimecardBtnSep').show();
				me.lookupReference('newHourcardBtn').show();
				// me.lookupReference('newHourcardBtnSep').show();
				me.lookupReference('editTimecardBtn').show();
				// me.lookupReference('editTimecardBtnSep').show();
				me.lookupReference('deleteTimecardBtn').show();
				// me.lookupReference('deleteTimecardBtnSep').show();
				me.lookupReference('notesBtn').show();
				// me.lookupReference('notesBtnSep').show();
				me.lookupReference('moveCardsBtn').show();
				// me.lookupReference('moveCardsBtnSep').show();
				me.lookupReference('changeLocationBtn').show();
				// me.lookupReference('changeLocationBtnSep').show();
				me.lookupReference('tbClearBtn').show();
				// me.lookupReference('tbClearBtnSep').show();
				me.lookupReference('tbSaveBtn').show();
				// me.lookupReference('tbSaveBtnSep').show();
				me.lookupReference('tbMatchBtn').show();
				// me.lookupReference('tbMatchBtnSep').show();
				me.lookupReference('tbComputeBatchBtn').show();
				// me.lookupReference('tbComputeBatchBtnSep').show();
				me.lookupReference('tbComputeAllBtn').hide();
				// me.lookupReference('tbComputeAllBtnSep').show();
				me.lookupReference('tbRejectBatchBtn').show();
				// me.lookupReference('tbRejectBatchBtnSep').show();
				// me.lookupReference('tbCalcBillingBtn').show();
				// me.lookupReference('tbCalcBillingSep').show();
				me.lookupReference('tbTCReportBtn').show();
				// me.lookupReference('tbTCReportBtnSep').show();
				me.lookupReference('tbApproveBatchBtn').show();
				// me.lookupReference('tbApproveBatchBtnSep').show();
				me.lookupReference('tbReceivedByCapsBtn').show();
				// me.lookupReference('tbReceivedByCapsBtnSep').show();
				me.lookupReference('tbReOpenBatchBtn').show();
				// me.lookupReference('tbReOpenBatchBtnSep').show();
				me.lookupReference('reviewBatchBtn').show();
			}
			me.lookupReference('refreshBtn').show();
			if (hasPreInvPriv) {
				me.lookupReference('tbPreInvoiceBtn').show();
				// me.lookupReference('tbPreInvoiceBtnSep').show();
			}
			if (showEmployeeButton) {
				me.lookupReference('tbEmployeeBtn').show();
				// me.lookupReference('tbEmployeeBtnSep').show();
				me.lookupReference('tbEorEmployeeBtn').show();
				// me.lookupReference('tbEorEmployeeBtnSep').show();
			}

		}

		me.lookupReference('tbEmployeeBtn').hide();
		// me.lookupReference('tbEmployeeBtnSep').hide();
		me.lookupReference('tbEorEmployeeBtn').hide();
		// me.lookupReference('tbEorEmployeeBtnSep').hide();
		me.lookupReference('tbMatchBtn').hide();
		// me.lookupReference('tbMatchBtnSep').hide();
		me.lookupReference('editTimecardBtn').disable();
		me.lookupReference('notesBtn').disable();
		if (/* !Helper.isProduction() && */(Helper.getLoginData().userId.toUpperCase() == "CAPSADMIN1" || Helper.getLoginData().userId.toUpperCase() == "PETERB" || Helper.getLoginData().userId.toUpperCase() == "PETERS")) {
			// me.lookupReference('tbComputeAllBtn').show();
			me.lookupReference('tbComputeAllBtn').show();
			// me.lookupReference('tbComputeAllBtnSep').show();
		}

		if (Helper.isClientUser()) {
			// me.lookupReference('bottomToolbar').hide();
			if (!Helper.isVenueClient()) {
				me.lookupReference('timecardForm').hide();
			} else {
				me.lookupReference('timecardForm').show();
			}
			me.lookupReference('tbClearBtn').hide();
			// me.lookupReference('tbClearBtnSep').hide();
			me.lookupReference('tbEmployeeBtn').hide();
			// me.lookupReference('tbEmployeeBtnSep').hide();
			me.lookupReference('tbEorEmployeeBtn').hide();
			// me.lookupReference('tbEorEmployeeBtnSep').hide();
			me.lookupReference('tbMatchBtn').hide();
			// me.lookupReference('tbMatchBtnSep').hide();
			me.lookupReference('tbSaveBtn').hide();
			// me.lookupReference('tbSaveBtnSep').hide();
		}

		// setbuttonsEnable/disable
		if (!Helper.isClientUser()) {
			me.lookupReference('estimatedGrossColumn').setHidden(false);
		} else {
			me.lookupReference('estimatedGrossColumn').setHidden(true);
		}
		if (Helper.isClientUser()) {
			me.lookupReference('notesColumn').setHidden(true);
		} else {
			me.lookupReference('notesColumn').setHidden(false);
		}
		me.setButtonsDisabled();
		me.getTimecardList();
	},

	setButtonsEnabled : function() {
		var me = this;
		var matchBtn = Ext.ComponentQuery.query('button[text="Match"]', me.getView())[0];
		var notesBtn = Ext.ComponentQuery.query('button[text="Notes"]', me.getView())[0];
		var editTimecardBtn = Ext.ComponentQuery.query('button[text="Edit Timecard"]', me.getView())[0];
		var deleteTimecardBtn = Ext.ComponentQuery.query('button[text="Delete Timecard"]', me.getView())[0];
		var moveCardsBtn = Ext.ComponentQuery.query('button[text="Move Cards"]', me.getView())[0];
		var changeLocationBtn = Ext.ComponentQuery.query('button[text="Change Location"]', me.getView())[0];
		var employeeBtn = Ext.ComponentQuery.query('button[text="Employee"]', me.getView())[0];
		var eorEmpBtn = Ext.ComponentQuery.query('button[text="Eor-Emp"]', me.getView())[0];
		/*var batchInformation = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getSelectedRecord();*/
		var batchInformation = Helper.getCurrentBatchData();
		if (batchInformation != null) {
			var showEmployeeButton = Permission.isUserAuthorized("EmProjectEmployee");
			if (batchInformation.isEtcBatch == 1 && batchInformation.batchStatus == "Submitted") {
				return;
			}
			// if(Helper.isOpen(batchInformation.get('batchStatus')) && batchInformation.get('batchType').toUpperCase() != "Reissue-Checks".toUpperCase()) {
			if (Helper.isOpen(batchInformation.batchStatus)) {
				editTimecardBtn.enable();
				editTimecardBtn.show();
				deleteTimecardBtn.show();
				if (!Helper.isClientUser()) {
					moveCardsBtn.show();
					changeLocationBtn.show();
					matchBtn.show();
				}
			} else {
				deleteTimecardBtn.hide();
				moveCardsBtn.hide();
				changeLocationBtn.hide();
			}
			notesBtn.enable();
			notesBtn.show();
			if (showEmployeeButton && (!Helper.isClientUser() || !Helper.isCommercialClient())) {
				employeeBtn.show();
				eorEmpBtn.show();
				if (Helper.isClientUser()) {
					matchBtn.hide();
				}
			} else {
				employeeBtn.hide();
				eorEmpBtn.hide();
				matchBtn.hide();
			}
			if (Helper.isClientUser() && !Helper.isCommercialClient()) {
				eorEmpBtn.hide();
			}
			
			me.setButtonsForBatchType();
		}

	},

	setButtonsDisabled : function() {
		var me = this;
		me.lookupReference('notesBtn').hide();
		// me.lookupReference('notesBtnSep').hide();
		me.lookupReference('editTimecardBtn').hide();
		// me.lookupReference('editTimecardBtnSep').hide();
		me.lookupReference('tbEmployeeBtn').hide();
		// me.lookupReference('tbEmployeeBtnSep').hide();
		me.lookupReference('tbEorEmployeeBtn').hide();
		// me.lookupReference('tbEorEmployeeBtnSep').hide();
		me.lookupReference('tbMatchBtn').hide();
		// me.lookupReference('tbMatchBtnSep').hide();
		me.lookupReference('deleteTimecardBtn').hide();
		// me.lookupReference('deleteTimecardBtnSep').hide();
		me.lookupReference('moveCardsBtn').hide();
		// me.lookupReference('moveCardsBtnSep').hide();
		me.lookupReference('changeLocationBtn').hide();
		// me.lookupReference('changeLocationBtnSep').hide();
		me.setButtonsForBatchType();
	},

	setButtonsForExternalUser : function() {
		var me = this;
		if (Helper.isClientUser()) {
			me.lookupReference('tbComputeBatchBtn').show();
			if (Helper.isCommercialClient()) {
				me.lookupReference('tbPointZeroBtn').show();
			}
			me.lookupReference('tbTCReportBtn').show();
			me.lookupReference('batchEntryAuditBtn').hide();
		}
	},

	setButtonsForBatchType : function() {
		var me = this;
		/*var batchInformation = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getSelectedRecord();*/
		var batchInformation = Helper.getCurrentBatchData();
		if (batchInformation != null) {
			var batchType = batchInformation.batchType;
			if (batchInformation.isEtcBatch == 1 && batchInformation.batchStatus.toUpperCase == "SUBMITTED") {
				me.lookupReference('reviewBatchBtn').show();
				return;
			}
			if (Helper.isAccrualPayoutBatch(batchType)) {
				me.lookupReference('newTimecardBtn').hide();
				// me.lookupReference('newTimecardBtnSep').hide();
				me.lookupReference('newHourcardBtn').hide();
				// me.lookupReference('newHourcardBtnSep').hide();
				me.lookupReference('moveCardsBtn').hide();
				// me.lookupReference('moveCardsBtnSep').hide();
				me.lookupReference('changeLocationBtn').hide();
				// me.lookupReference('changeLocationBtnSep').hide();
				me.lookupReference('tbSaveBtn').hide();
				// me.lookupReference('tbSaveBtnSep').hide();
				me.lookupReference('tbTCReportBtn').hide();
				// me.lookupReference('tbTCReportBtnSep').hide();
				me.lookupReference('tbPointZeroBtn').hide();
				// me.lookupReference('tbPointZeroBtnSep').hide();
			} else {
				me.lookupReference('tbTCReportBtn').show();
				// me.lookupReference('tbTCReportBtnSep').show();
				me.setClientTypeButtons();
			}
		}
	},

	setClientTypeButtons : function() {
		var me = this;
		/*var batchInformation = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getSelectedRecord();*/
		var batchInformation = Helper.getCurrentBatchData();
		var eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0].getValue();
		if (batchInformation != null) {
			var batchType = batchInformation.batchType;
			var batchStatus = batchInformation.batchStatus;
			/* if((Helper.isCommercialClient() && Helper.isCommercialProject()) || batchType.toUpperCase() == "EXTRAS" || Helper.isVenueClient()) { */
			if (Helper.isCommercialClient() || batchType.toUpperCase() == "EXTRAS" || Helper.isVenueClient()) {
				me.lookupReference('newTimecardBtn').show();
				// me.lookupReference('newTimecardBtnSep').show();
				// if(Helper.isOpen(batchStatus) && batchType.toUpperCase() != "Reissue-Checks".toUpperCase()) {
				if (Helper.isOpen(batchStatus)) {
					me.lookupReference('newTimecardBtn').show();
				}
				if (eorId != 1) {
					me.lookupReference('newTimecardBtn').hide();
				}
				if (!Helper.isVenueClient()) {
					me.lookupReference('tbPointZeroBtn').show();
					// me.lookupReference('tbPointZeroBtnSep').show();
				}
			} else {
				me.lookupReference('newTimecardBtn').hide();
				// me.lookupReference('newTimecardBtnSep').hide();
				me.lookupReference('tbPointZeroBtn').hide();
				// me.lookupReference('tbPointZeroBtnSep').hide();
			}

			if (Helper.isClientUser()) {
				me.lookupReference('newHourcardBtn').hide();
				// me.lookupReference('newHourcardBtnSep').hide();
				me.lookupReference('moveCardsBtn').hide();
				// me.lookupReference('moveCardsBtnSep').hide();
				me.lookupReference('changeLocationBtn').hide();
				// me.lookupReference('changeLocationBtnSep').hide();
			} else {
				me.lookupReference('newHourcardBtn').show();
				// me.lookupReference('newHourcardBtnSep').show();
				// if(Helper.isOpen(batchStatus) && batchType.toUpperCase() != "Reissue-Checks".toUpperCase()) {
				if (Helper.isOpen(batchStatus)) {
					me.lookupReference('newHourcardBtn').show();
					var timecardsGrid = me.lookupReference('timecardGrid');
					if (timecardsGrid.getSelection() != null && timecardsGrid.getSelection().length > 0) {
						me.lookupReference('moveCardsBtn').show();
						// me.lookupReference('moveCardsBtnSep').show();
						me.lookupReference('changeLocationBtn').show();
						// me.lookupReference('changeLocationBtnSep').show();
					}
				} else {
					me.lookupReference('newHourcardBtn').disable();
					// me.lookupReference('newHourcardBtn').hide();
				}
			}

			if (Helper.isOpen(batchStatus) && (Permission.getIsMasterAdmin() || Permission.isUserAuthorized("PcWorkBatchCalc"))) {
				me.lookupReference('tbComputeBatchBtn').show();
				// me.lookupReference('tbComputeBatchBtnSep').show();
			} else {
				me.lookupReference('tbComputeBatchBtn').hide();
				// me.lookupReference('tbComputeBatchBtnSep').hide();
			}
			me.setButtonsForExternalUser();
		}

	}

});
