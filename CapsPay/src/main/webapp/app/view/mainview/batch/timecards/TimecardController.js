/*
 * Batch - Timecards detail viewcontroller
 * @author kshahu
 * */
Ext.define('CapsPay.view.mainview.batch.timecards.TimecardController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.batch-timecard-viewctrl',
	requires : ['CapsPay.view.mainview.batch.timecards.eoremployeematch.EorEmployeeMatchWindow', 'CapsPay.view.common.note.NoteWindow', 'CapsPay.view.mainview.batch.timecards.movetimecards.MoveTimecardWindow', 'CapsPay.view.mainview.batch.timecards.changelocation.ChangeLocationWindow',
			'CapsPay.view.mainview.batch.timecards.TimecardForm', 'CapsPay.view.mainview.batch.timecards.lookupemployee.LookupEmployeeWindow', 'CapsPay.view.mainview.batch.timecards.ErrorWin', 'CapsPay.view.mainview.batch.timecards.batcherror.BatchErrorWindow', 'CapsPay.model.eor.GtnMessage',
			'CapsPay.view.mainview.batch.timecards.ApproveBatchErrorsWindow', 'CapsPay.view.mainview.batch.timecards.clonetimecard.CloneTimecard', 'CapsPay.view.common.uploadsearch.UploadSearch','CapsPay.view.common.tcreviewbatchfileselection.TcReviewBatchFileSelection','CapsPay.view.common.batchwarning.BatchWarningWindow'],
	processStatus : null,
	batchStatus : null,
	myMask : null,
	tempSSNCloneList : [],
	cloneSSNTimecardList : [],
	isPensionAdjustment : 0,
	timecardData : null,
	triggerStatus : false,
	authSplitScreenPct : 0,
	authSplitScreenUnits : 0,
	isEnabledForAutomation :0,
	isClientOnboardedToStudioPlus :0,
	isTimecardReview : 0,
	isEtcBatch : 0,
	isDirectlyUploadToCaps : true,
	isWhiteListedForVerification : 0,
	batchStatusText:'',
	sourceText: '',
	clientOutStandingValue: '',

	// Function open respective timecard based upon timecard type on double click
	openTimeCardDetail : function(view, record, item, index, e, eOpts) {
		// To Open timecard Detail window
		var me = this;

		me.openExistingTimecard(record);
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
				if (record.get('payrollSourceId') == 10 ||record.get('occupationId') == null || record.get('isScaleRateExists') == 1) {
					me.openTimecard(record.get('timecardHeaderId'), record.get('timecardHeaderId'), Helper.getBatchId(), record.get('timecardType'), record.get('previousTimecardType'), 0);
					// Get crewtimecard controller
					var crewTimecardView = Ext.ComponentQuery.query('#Timecard')[0];
					var crewTimecardController = crewTimecardView.getController();
					// Load crewtimecard detail
					Helper.showProgressWin('Loading...', 'Please wait...');
					crewTimecardController.timecardType = record.get('timecardType').toUpperCase();
					crewTimecardController.loadExistingTimecard(record.get('timecardHeaderId'), record.get('timecardType').toUpperCase(), 'Read');
				} else {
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
				oneDaySagTimecardController.loadSagOrExtraExistingTimecard(record.get('timecardHeaderId'), record.get('timecardType').toUpperCase());
			}
		}
	},

	getCurrentBatchDetail : function(batchId) {
		var me = this;
		var record = Helper.getCurrentBatchDetailByBatchId(batchId);
		if (record) {
			// setting current client data
			me.isClientOnboardedToStudioPlus = record[0].isClientOnboardedToStudioPlus;
			me.isTimecardReview = record[0].isTimecardReview;
			me.isEnabledForAutomation = record[0].isEnabledForAutomation;
			me.isEtcBatch = record[0].isEtcBatch;
			me.isWhiteListedForVerification = record[0].isWhiteListedForVerification;
			var tcReviewBtn = me.lookupReference('onTCReviewLogBtn');
			var uploadBtn = me.lookupReference('uploadTimecardBtn');
			if(!Helper.isClientUser() && record[0].enableTCReviewLog == 1){
				tcReviewBtn.show();
				if(record[0].enableUploadButton == 0){
					uploadBtn.disable();
				}
			}else if(record[0].enableUploadButton == 0 && record[0].enableTCReviewLog == 1) {
					uploadBtn.disable();
				}
			if (Helper.isClientUser()) {
				var grid = me.lookupReference('timecardGrid');
				var eorStatus = grid.getColumnManager().getHeaderByDataIndex('eorStatus');
				if (eorStatus != null) {
					eorStatus.setVisible(false); // Hide the column
				}
			}
			Helper.setCurrentBatchData(record[0]);
			Helper.setBatchId(record[0].batchId);
		}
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
		var occupatationCodeListStore = me.getStore('occupationCodeList');
		var occupationId = me.lookupReference('occupationCodeCmb').getValue();
		var contractUnionScheduleOccupationId = null;

		for (var i = 0; i < occupatationCodeListStore.getCount(); i++) {
			var record = occupatationCodeListStore.getAt(i);
			if (record.get('occupationId') == occupationId) {
				contractUnionScheduleOccupationId = record.get('contractUnionScheduleOccupationId');
				break; // stop loop once found
			}
		}
		var batchId = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getValue();
		var projectEmployeeId = null;
		var timecardHeaderId = null;
		var employeeName = null;
		var ssnn = null;
		if (me.lookupReference('timecardGrid').getSelectionModel() != undefined) {
			var selectedRecord = me.lookupReference('timecardGrid').getSelectionModel().getSelection()[0].data;
			projectEmployeeId = selectedRecord.projectEmployeeId;
			timecardHeaderId = selectedRecord.timecardHeaderId;
			employeeName = selectedRecord.firstName + ' ' + selectedRecord.lastName;
			ssnn = selectedRecord.ssn;
		}

		var checkMemo = me.lookupReference('checkMemoTxt').getValue();
		var paramsObject = {
			batchId : batchId,
			projectEmployeeId : projectEmployeeId,
			occupationId : occupationId,
			timecardHeaderId : timecardHeaderId,
			checkMemo : checkMemo,
			updateUser : Helper.getLoginUserId(),
			contractUnionScheduleOccupationId : contractUnionScheduleOccupationId,
			employeeName : employeeName,
			ssnn : ssnn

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
				me.selectedRecordId = [];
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
			var batchStatus = Helper.getBatchStatusByBatchId(batchInformation.data.batchId);
			var batchType = batchInformation.get('batchType');
			if (!Helper.isOpen(batchStatus) || Helper.isAccrualPayoutBatch(batchType)) {
				isOpen = false;
				if (Helper.isAccrualPayoutBatch(batchType)) {
					Helper.showMessage("Error", "This action is not valid for an accrual payout batch", null, Ext.MessageBox.ERROR);
				} else {
					Ext.Msg.show({
						title : 'Error',
						msg : "This action is not valid - the batch status is not 'open'",
						buttons : Ext.Msg.OK,
						icon : Ext.MessageBox.ERROR,
						closable: false,
						fn : function(btn) {
							if (btn === 'ok') {
								me.onRefreshBtnClick();
							}
						}
					});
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
			var batchStatus = me.batchStatus;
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
			var batchStatus = Helper.getBatchStatusByBatchId(batchInformation.data.batchId);
			if (Helper.isClientUser() && batchStatus.toLowerCase() != "completed") {
				status = false;
				Ext.Msg.show({
					title : 'Error',
					msg : "This action is not valid - the batch status is already 'Submitted'",
					buttons : Ext.Msg.OK,
					icon : Ext.MessageBox.ERROR,
					closable: false,
					fn : function(btn) {
						if (btn === 'ok') {
							me.onRefreshBtnClick();
						}
					}
				});
			} else if (!Helper.isClientUser() && batchStatus.toLowerCase() != "open") {
				status = false;
				Ext.Msg.show({
					title : 'Error',
					msg : "This action is not valid - the batch status is already 'Submitted'",
					buttons : Ext.Msg.OK,
					icon : Ext.MessageBox.ERROR,
					closable: false,
					fn : function(btn) {
						if (btn === 'ok') {
							me.onRefreshBtnClick();
						}
					}
				});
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
			var batchStatus = me.batchStatus;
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
			var batchStatus = me.batchStatus;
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
				Helper.showScreen("Project Employees ", "Project Employees ", "table-icon", 'project-projectemployee', me, true, ssn);
				var projectEmployeeInquiryView = Ext.ComponentQuery.query('project-projectemployee')[0];
				var projectEmployeeInquiryViewController = projectEmployeeInquiryView.getController();
				projectEmployeeInquiryViewController.lookupReference('txtSSN').setValue(ssn);
				projectEmployeeInquiryViewController.onLookupEmployeeBtnClick();
			}
		}
	},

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
				Helper.showScreen("EOR Employee", "EOR Employee", "table-icon", 'eor-eoremployee', me, false, eorEmployeeId);
				var employeeInquiryView = Ext.ComponentQuery.query('eor-eoremployee')[0];
				var employeeInquiryViewController = employeeInquiryView.getController();
				employeeInquiryViewController.lookupReference('txtSSN').setValue(ssn);
				employeeInquiryViewController.lookupReference('txtEorEmployeeId').setValue(eorEmployeeId);
				employeeInquiryViewController.loadEorEmployeeData();
				employeeInquiryViewController.loadEorEmployeeDataNoteTabList();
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
			var batchIdVal = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getValue();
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
			matchViewController.lookupReference('tfBatchId').setValue(batchIdVal);
			matchViewController.lookupReference('tfOldEorEmployeeId').setValue(selectedTimecard.get('eorEmployeeId'));
			matchViewController.lookupReference('tfAlternateEmployeeId').setValue(selectedTimecard.get('clientEmployeeAlternateID'));
			matchViewController.lookupReference('tfClientId').setValue(Helper.getClientId());

			matchViewController.parentViewController = me;
			matchView.show();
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
					me.batchStatusText = batchType + " Batch " + headerBatchId + " Computing";
					var srcTxt = !Ext.isEmpty(me.sourceText)?me.sourceText:'';
					var clntOutstndVal = !Ext.isEmpty(me.clientOutStandingValue)?me.clientOutStandingValue:'';
					var batErr = this.showBatchErrors();					
					me.lookupReference('batchStatusInfo').setText(me.batchStatusText+' '+srcTxt+' '+clntOutstndVal+batErr);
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
						//Refreshing worklist data
						var workListView = Ext.ComponentQuery.query('eor-worklist')[0];
						if (workListView != undefined) {
							var workListController = workListView.getController();
							if (workListController.getStore('workListDetails').getCount() > 0) {
								var wlIndex = workListController.getStore('workListDetails').findExact('batchId', Helper.getBatchId());
								if (wlIndex >= 0) {
									workListController.onRefreshBtnClick();
								}
							}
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
						var batchId = headerBatchId;
						me.getBatchWarningMessage(batchId);
						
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
									//Refreshing worklist data
									var workListView = Ext.ComponentQuery.query('eor-worklist')[0];
									if (workListView != undefined) {
										var workListController = workListView.getController();
										if (workListController.getStore('workListDetails').getCount() > 0) {
											var wlIndex = workListController.getStore('workListDetails').findExact('batchId', Helper.getBatchId());
											if (wlIndex >= 0) {
												workListController.onRefreshBtnClick();
											}
										}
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
	
	getBatchWarningMessage : function(batchId) {
		var paramsObject = {
			batchId : batchId
		};	
		Ext.Ajax.setTimeout(360000);
		Ext.Ajax.request({
		url : 'timecardController/getWarningListForBatch', 
		timeout : 360000,
		method : 'GET',
		params : paramsObject,
		success : function(response) {
				try {
					var record = Ext.util.JSON.decode(response.responseText);
					
					var listToDisplay = [];
					 for (var i = 0; i < record.length; i++ ){
						if(record[i].computeMessage.includes(' This contract has conditions for employees being paid at scale.')
							|| (!Helper.isClientUser() && record[i].computeMessage.includes('Client COI is expired and an email was sent to client services'))){
							listToDisplay.push(record[i]);
						}
						
					}
					if(listToDisplay.length >0){
						var batchErrorWindow = Ext.create('CapsPay.view.common.batchwarning.BatchWarningWindow');
						var tcReviewFileNameField = Ext.ComponentQuery.query('#batchWarningWindow')[0];
						var fileReviewStore = tcReviewFileNameField.getStore();
						fileReviewStore.loadData(listToDisplay);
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

	runConsolidateProcess : function(batchRecord, isBillingOnly) {
		var me = this;
		var batchId = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getSelectedRecord().get('batchId');
		var paramsObject = {
			batchId : batchId,
			updateUser : Helper.getLoginUserId()
		};
		me.sendAjaxRequest(me, 'gtnController/performPreInvoice', paramsObject, me.lookupReference('timecardForm'), me.lookupReference('timecardGrid'), false, '');
		
	},
	
	sendAjaxRequest : function(viewController, serviceUrl, paramsObject, currentForm, currentGrid, isReloadGrid, message) {
		Ext.Ajax.setTimeout(6000000);
		Ext.Ajax.request({
			url : serviceUrl,
			timeout : 6000000, // 120 seconds
			method : 'POST',
			params : paramsObject,
			// jsonData : formValues,
			success : function(response) {
				try {
					if (isReloadGrid)
						viewController.reloadGrid(currentGrid, currentForm);
					if (message != '' && message != null) {
						Helper.showMessage('Information', message, null, Ext.MessageBox.INFO);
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
			//console.log(err);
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
				if(Helper.getLoginData() && Helper.getLoginData().queueEnabled == false){
					Helper.showMessage(" ", "Pre-invoice run submitted - when processing is completed the batch will appear in the Pre-Invoice screen.", btn, Ext.MessageBox.ALERT);
				}
				var batcStus = me.batchStatusText.replace('< / RUNNING','');
				me.batchStatusText = batcStus + "<span class='required-cls'>< / RUNNING</span>";
				var srcTxt = !Ext.isEmpty(me.sourceText)?me.sourceText:'';
				var clntOutstndVal = !Ext.isEmpty(me.clientOutStandingValue)?me.clientOutStandingValue:'';
				var batErr = this.showBatchErrors();
				me.lookupReference('batchStatusInfo').setText(me.batchStatusText+' '+srcTxt+' '+clntOutstndVal+batErr);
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
			success : function(response) {
				try {
					var result = Ext.decode(response.responseText);
					me.lookupReference('bottomToolbar').setDisabled(false);
					var preInvoiceView = Ext.ComponentQuery.query('main-eor-preinvoiceaudit')[0];
					if (preInvoiceView != undefined) {
						var preInvoiceViewController = preInvoiceView.getController();
						preInvoiceViewController.onRefreshBtnClick();
					}
					var batchesView = Ext.ComponentQuery.query('project-batches')[0];
					if (batchesView != undefined) {
						var batchesViewController = batchesView.getController();
						batchesViewController.onRefreshBtnClick();
					}
					if (result.isFinalized == 1) {
						var invoiceView = Ext.ComponentQuery.query('main-eor-invoice')[0];
						if (invoiceView != undefined) {
							var invoiceViewController = invoiceView.getController();
							invoiceViewController.onRefreshBtnClick();
						} 
					}
					
					var batchId = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getSelectedRecord().get('batchId');
					var msg = '';
					if (result.status == "Errored") {
						msg = "Batch(es) " + batchId + " are now Invoice Group " + result.invoiceGroupId + '.<br/>' + '<br/>' + " GTN has failed for Invoice Group " + result.invoiceGroupId + ". Click Show Errors to display failures.";
					} else if (result.status == "Invoiced") {
						msg = "Batch(es) " + batchId + " is already Pre-Invoiced";
					} else if (result.status == "Running") {
						if(Helper.getLoginData() && Helper.getLoginData().queueEnabled == true){
							msg = "Batch(es) " + batchId + " - Preinvoice process with invoice group " + result.invoiceGroupId + " is in progress";
						} else {
							msg = "Batch(es) " + batchId + " is already in Pre-Invoice process";
						}
					} else if (result.status == "Open") {
						msg = "Batch(es) " + batchId + " is not Approved";
					} else {
						if(Helper.getLoginData() && Helper.getLoginData().queueEnabled == true){
							msg = "Batch(es) " + batchId + " - Preinvoice process with invoice group " + result.invoiceGroupId + " is in progress";
						} else {
							msg = "Batch(es) " + batchId + " are now Invoice Group " + result.invoiceGroupId;
						}
						
					}
					
					Ext.Msg.show({
						title : 'Info',
						msg : msg,
						buttons : Ext.Msg.OK,
						icon : null,
						fn : function(btn) {
							if (btn === 'ok') {
								me.updatePreInvoiceBatchDetail();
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
					if(Helper.getLoginData() && Helper.getLoginData().queueEnabled == true){
							me.checkBatchProcessed(result.invoiceGroupId,result.batchId);
						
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
						me.lookupReference('timecardForm').reset();
						me.selectedRecordId = [];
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
			me.lookupReference('cloneTimecardBtn').setDisabled(isFlag);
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
			me.lookupReference('cloneTimecardBtn').setDisabled(isFlag);
			me.lookupReference('editTimecardBtn').setDisabled(isFlag);
			me.lookupReference('deleteTimecardBtn').setDisabled(isFlag);
			me.lookupReference('notesBtn').setDisabled(isFlag);
			me.lookupReference('refreshBtn').setDisabled(isFlag);
			me.lookupReference('moveCardsBtn').setDisabled(isFlag);
			me.lookupReference('changeLocationBtn').setDisabled(isFlag);
			me.lookupReference('bottomToolbar').setDisabled(isFlag);
		}
	},
    /*#14519 - Add Additional Batch Arrival Date & Time Validations - Ticket Changes*/
    monthDiff : function(){
	        var batchId = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getValue();
		    var record = Helper.getCurrentBatchDetailByBatchId(batchId);
		    var date1 = new Date(record[0].arrivalDate);
		    var date2 = new Date();
		    var startDate=date1;
		    var endDate=date2;
		    var inverse=false;
		    if(date1>date2)
		    {
		           startDate=date2;
			       endDate=date1;
			       inverse=true;
		    }
		    var yearsDifference=endDate.getFullYear()-startDate.getFullYear();
		    var monthsDifference=endDate.getMonth()-startDate.getMonth();
		    var daysDifference=endDate.getDate()-startDate.getDate();
		    var roundUpFractionalMonths = true;
		    var monthCorrection=0;		    
		    if(roundUpFractionalMonths===true && daysDifference>0)
		    {
		        monthCorrection=1;
		    }
		    else if(roundUpFractionalMonths!==true && daysDifference<0)
		    {
		        monthCorrection=-1;
		    }		
		    var monthsdiff =  (inverse?-1:1)*(yearsDifference*12+monthsDifference+monthCorrection);		
		    return monthsdiff;
    },    
	onApproveBatchBtnClick : function(btn) {
	   var me = this;
	   /* var selectedRecord = me.lookupReference('timecardGrid').getSelectionModel().getSelection()[0].data;
		 if (selectedRecord.paidGross <= 0 && selectedRecord.isBatchDefault == 1) {
		 	Helper.showMessage('Error', 'Batch can not be approved because the PaidGross is not Added.', Ext.MessageBox.OK, Ext.MessageBox.ERROR);
		 	return;
		} */
	   var monthsdiff = me.monthDiff();
		   if(monthsdiff > 3){			
			  Ext.Msg.show({
						title : 'Warning',
						msg : 'Batch Arrival Date is at least 3 months prior of current date. Please update if necessary.',
						buttons : Ext.Msg.OK,
						icon : Ext.MessageBox.WARNING,
						fn : function(btn) {
							if (btn == 'ok' || btn === 'cancel') {								
								me.onApproveBatchBtnClick1(btn);						
						    } 
						}
					});
			}
			else{
				me.onApproveBatchBtnClick1(btn);
			}
		
	},
	onApproveBatchBtnClick1 : function(btn) {
		var me = this;
		if (me.checkBatchSelectedOrNot()) {
			if (me.checkStatusToApprove()) {
				var timecardGrid = me.lookupReference('timecardGrid').store.data.items;
				var batchId = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getValue();
				var record = Helper.getCurrentBatchDetailByBatchId(batchId);
				if (record[0].arrivalMethodId == 0 || record[0].arrivalMethodId == null || record[0].arrivalMethodId == undefined) {
					Helper.showMessage('Error', 'Please select the Batch Arrival Method.', Ext.MessageBox.OK, Ext.MessageBox.ERROR);
					return;
				}
				if(Helper.getCurrentBatchData().batchStatus == 'Completed-ING'){
					for(var i=0; i<timecardGrid.length; i++){
						if(timecardGrid[i].data.isErrored == 1){
							Helper.showMessage('Error', 'There are timecards with discrepancies, please compute and try again.', Ext.MessageBox.OK, Ext.MessageBox.ERROR);
							return;
						}
					}
				}
				if(Helper.getCurrentBatchData().batchStatus == 'Submitted' && me.isTimecardReview == 1){
				   Ext.Msg.show({
						title : 'Warning',
						msg : 'This batch is under verification, Re-opening the batch will cancel the on-going verification process. Are you sure want to continue?,',
						buttons : Ext.Msg.YESNO,
						icon : Ext.MessageBox.WARNING,
						fn : function(btn) {
							if (btn === 'yes') {
								var process = "ApproveC";
								var timecardscount = me.lookupReference('timecardGrid').getStore().getCount();
									if (timecardscount == 0) {
										Helper.showMessage("Error", "There are no timecards in this Batch and the Batch Type is not Fee Only.", btn, Ext.MessageBox.ERROR);
									} else {
										me.enableOrDisableAllButtons(true);
										me.approveBatch(process);
									}								
							} else {
								return;
							}
						}
					});
				}else {
					var process = "Approve";
					var timecardscount = me.lookupReference('timecardGrid').getStore().getCount();
					var batchType = Helper.getCurrentBatchData().batchType;
					var msg = "";
					if (batchType == 'FeeOnly') {
						if (timecardscount > 0) {
							Helper.showMessage("Error", "Timecards are not allowed in Batch Type - Fee Only.", btn, Ext.MessageBox.ERROR);
						} else {
							me.enableOrDisableAllButtons(true);
							me.batchStatusUpdateFeeOnly(process,true);
						}
					} else if (batchType == 'Reissue-Checks' && parseFloat(me.lookupReference('batchTotalEstimatedGross').getValue()) != parseFloat(me.lookupReference('batchTotalGross').getValue())) {
						// Reissue checks batch cannot have total time card gross greater than 0.
						Helper.showMessage("Error", "Cannot approve Batch because Total Gross is not equal to 0 (zero).", btn, Ext.MessageBox.ERROR);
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
										me.approveBatch(process);
									} else {
										return;
									}
								}
							});
						}
					}
				}
				
			}
		}
	},

	approveBatch : function(process) {
		var me = this;
		var batchId = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getValue();
		var selectedTimecard = me.lookupReference('timecardGrid').getSelection()[0];
		var paramsObject = {
			batchId : batchId,
			action : process,
			userId : Helper.getLoginUserId()
		};

		Ext.Ajax.setTimeout(360000);
		Ext.Ajax.request({
			url : 'timecardController/approveBatch',
			timeout : 360000,
			method : 'GET',
			params : paramsObject,
			success : function(response) {
				try {
					var errorList = [];
					me.errorList = null;
					var result = Ext.decode(response.responseText);
					if (result != null && result.length == 1 && result[0].isWarning == 1) {
						var msg = result[0].error_message;
						/*if (result[0].startsWith("isNegativeSickTime")) {
							msg = result[0].replace("isNegativeSickTime - ", "");
						} else if (result[0].startsWith("isApproved")) {
							msg = result[0].replace("isApproved - ", "");
						}*/
						Ext.Msg.show({
							title : 'Warning',
							msg : msg,
							buttons : Ext.Msg.OK,
							icon : Ext.MessageBox.WARNING,
							fn : function(btn) {
								if (btn === 'ok' || btn === 'cancel') {
									me.enableOrDisableAllButtons(false);
									me.updateBatchHeader();
									me.setButtonsDisabled();
								}
							}
						});
					} else if (result != null && result.length > 0) {
						Ext.MessageBox.hide();
						for (var i = 0; i < result.length; i++ ) {
							/*if (result[i].startsWith("isNegativeSickTime")) {
								result[i] = result[i].replace("isNegativeSickTime - ", "[W] ");
							}*/
							errorList.push(result[i].error_message);
						}
						me.errorList = errorList;
						me.showErrors(errorList);
						me.enableOrDisableAllButtons(false);
					} else {
						me.enableOrDisableAllButtons(false);
						me.updateBatchHeader();
						me.setButtonsDisabled();
					}
				} catch (ex) {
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
				}
			}
		});
	},

	showErrors : function(errorList) {
		var errorWindow = Ext.create('CapsPay.view.mainview.batch.timecards.ApproveBatchErrorsWindow');
		var errorTextAreaField = Ext.ComponentQuery.query('#batchErrorWindowId', errorWindow)[0];
		var errorText = "";
		for (var i = 0; i < errorList.length; i++ ) {
			if (i == 0) {
				errorText = errorList[i];
			} else {
				errorText += "\n" + errorList[i];
			}
		}
		errorTextAreaField.setValue(errorText);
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
		var batchInformation = Helper.getCurrentBatchData();
		var batchStatus = batchInformation.batchStatus;
		if (me.checkBatchSelectedOrNot()) {
			var process = "ReOpen";
		if (me.checkStatusToReopen()) {
			if(batchStatus == "Submitted-ING" || batchStatus == "In Progress-ING"){
				Ext.Msg.show({
				title : 'Warning',
				msg : 'This batch is under verification, Re-opening the batch will cancel the on-going verification process. Are you sure you want to continue?,',
				buttons : Ext.Msg.YESNO,
				icon : Ext.MessageBox.WARNING,
				fn : function(btn) {
					if (btn === 'yes') {
						process = "Cancelled";
						var uploadBtn = me.lookupReference('uploadTimecardBtn');
						uploadBtn.enable();
						me.enableOrDisableAllButtons(true);
						me.batchStatusUpdate(process, null);
					} else {
						return;
					}
				}
			});
			}else if(batchStatus == "Completed-ING") {
				Ext.Msg.show({
				title : 'Warning',
				msg : 'This batch has already completed verification/onboarding. Are you sure you want to continue?',
				buttons : Ext.Msg.YESNO,
				icon : Ext.MessageBox.WARNING,
				fn : function(btn) {
					if (btn === 'yes') {
						process = "ReOpen";
						var uploadBtn = me.lookupReference('uploadTimecardBtn');
						uploadBtn.enable();
						me.enableOrDisableAllButtons(true);
						me.batchStatusUpdate(process, null);
					} else {
						return;
					}
				}
			});
			}else {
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
					 }else {
						return;
					 }
				   }
				});
			 }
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
						// me.getTimecardList();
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

	batchStatusUpdateFeeOnly : function(process, showErrorMsg) {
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
					if (result.errorMessage == "Approved") {
						Ext.Msg.show({
							title : 'Warning',
							msg : 'Batch is already Approved',
							buttons : Ext.Msg.OK,
							icon : Ext.MessageBox.WARNING,
							fn : function(btn) {
								if (btn === 'ok' || btn === 'cancel') {
									me.enableOrDisableAllButtons(false);
									me.updateBatchHeader();
									me.setButtonsDisabled();
								}
							}
						});
					} else if (result.errorMessage != null && showErrorMsg) {
						me.enableOrDisableAllButtons(false);
						var errorList = [];
						errorList.push(result.errorMessage);
						me.showErrors(errorList)
					} else {
						me.enableOrDisableAllButtons(false);
						me.updateBatchHeader();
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
						me.lookupReference('timecardForm').reset();
						me.selectedRecordId = [];
						me.getTimecardList();
						var payrollSource = record.payrollSourceId == null ? 0 : record.payrollSourceId;
						if(payrollSource != 10 && record.batchStatus == "Submitted" && record.isEnabledForAutomation == 1 && me.isWhiteListedForVerification == 1 && me.isEtcBatch == 0){
							var buttonUpload =me.lookupReference('uploadTimecardBtn');
							buttonUpload.enable();
							if( me.isDirectlyUploadToCaps){
								me.onUploadTimecardBtnClick(buttonUpload);
							}
						}
						var batchesView = Ext.ComponentQuery.query('project-batches')[0];
						if (batchesView != undefined) {
							var batchesViewController = batchesView.getController();
							batchesViewController.onRefreshBtnClick();
						}
						//Refreshing worklist data
						var workListView = Ext.ComponentQuery.query('eor-worklist')[0];
						if (workListView != undefined) {
							var workListController = workListView.getController();
							if (workListController.getStore('workListDetails').getCount() > 0) {
								workListController.onRefreshBtnClick();
							}
						}
					}
				}
			}
		});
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
		var timecardGrid = me.lookupReference('timecardGrid').store.data.items;
		for(var i=0; i<timecardGrid.length; i++){
			if(timecardGrid[i].data.totalGross == 0){
				Helper.showMessage('Info', 'There are timecards with zero gross, please compute before submit batch to CAPS.', Ext.MessageBox.OK, Ext.MessageBox.INFO);
				return;
			}
		}
		//Ext.Msg.alert('Info', 'File upload is initiated');
		if (me.checkBatchSelectedOrNot()) {
			var msg = "";
			var process = "submit";
			if (me.checkStatusToSubmit()) {
				if (Helper.isClientUser()) {
					Ext.create('Ext.window.Window', {
						title: 'Submit batch to CAPS',
						width: 400,
						height: 160,
						layout: 'vbox',
						modal : true,
						bodyPadding: 15,
						items: [{
							xtype: 'component',
							html: 'Are you sure you want to mark the batch as submitted to CAPS?',
							margin: '0 0 20 0'
						}, {
							xtype: 'container',
							layout: 'hbox',
							items: [{
								xtype: 'checkbox',
								boxLabel: 'Check the box to directly upload supporting documents in CAPS',
								name: 'isDirectlyUploadToCaps',
								uncheckedValue: 0,
								checked: true,
								flex: 1,
								listeners: {
									change: function (newValue) {
										me.isDirectlyUploadToCaps = newValue.lastValue ? true : false;
									},
									afterRender: function (checkbox) {
										if(Ext.ComponentQuery.query('#headerProjectComboItemId')[0].valueCollection.items[0].data.isWhiteListedForVerification == 0){
											checkbox.hide();
										}
									}
								}
							}]
						}],
						buttons: [{
							text: 'Yes',
							handler: function () {
								this.up('window').close();
								me.batchStatusUpdate(process, null);
							}
						}, {
							text: 'No',
							handler: function () {
								this.up('window').close();
								return;
							}
						}]
					}).show();
				} else {
					msg = "Are you sure you want to mark the batch as submitted to CAPS?";
					process = "submitF";
					Ext.Msg.show({
						title : 'Submit batch to CAPS',
						msg : msg,
						buttons : Ext.Msg.YESNO,
						icon : Ext.Msg.QUESTION,
						fn : function(btn) {
							if (btn === 'yes') {
								Ext.MessageBox.hide();
								me.batchStatusUpdate(process, null);
							} else {
								return;
							}
						}
					});
				}

			}
		}
	},

	onBatchEntryAuditBtnClick : function(btn) {
		var me = this;
		if (me.checkBatchSelectedOrNot()) {
			var batchId = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getValue();
			var projectId = Ext.ComponentQuery.query('#headerProjectComboItemId')[0].getValue();
			var paramsObject = {
				batchId : batchId,
				updateUser : Helper.getLoginUserId(),
				eorId : Helper.getEorId(),
				projectId : projectId
			};
			// check TCs have Employee Id as null or Zero
			Ext.Ajax.request({
				url : 'timecardController/checkTimecardsHasNullEmployeeId',
				timeout : 360000,
				method : 'GET',
				params : paramsObject,
				success : function(response) {
					try {
						var result = Ext.decode(response.responseText);
						if (result > 0) {
							Helper.showMessage("", "There are cards with null Eor Employee. Please Match and try again.", btn, Ext.MessageBox.ERROR);
						} else {
							Ext.Ajax.setTimeout(360000);
							Ext.Ajax.request({
								url : 'timecardController/batchEntryAuditReport',
								timeout : 360000,
								method : 'POST',
								params : paramsObject,
								success : function(response) {
									try {
										var result = Ext.decode(response.responseText);
										if (result.reportName) {
											var param = {
												reportName : result.reportName,
												userId : Helper.getLoginUserId()
											};
											me.sendAjaxRequestforBatchEntryAuditDisplayReport('timecardController/displayReport', param);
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
									}
								}
							});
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

		}
	},

	sendAjaxRequestforBatchEntryAuditDisplayReport : function(serviceUrl, paramsObject) {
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
	onTimeSheetReportBtnClick : function(btn) {
		var me = this;
		if (me.checkBatchSelectedOrNot()) {
			var batchId = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getValue();
			var projectId = Ext.ComponentQuery.query('#headerProjectComboItemId')[0].getValue();
			var paramsObject = {
				batchId : batchId,
				updateUser : Helper.getLoginUserId(),
				eorId : Helper.getEorId(),
				projectId : projectId
			};
			// check TCs have Employee Id as null or Zero
			Ext.Ajax.request({
				url : 'timecardController/checkTimecardsHasNullEmployeeId',
				timeout : 360000,
				method : 'GET',
				params : paramsObject,
				success : function(response) {
					try {
						var result = Ext.decode(response.responseText);
						if (result > 0) {
							Helper.showMessage("", "There are cards with null Eor Employee. Please Match and try again.", btn, Ext.MessageBox.ERROR);
						} else {
							Ext.Ajax.setTimeout(360000);
							Ext.Ajax.request({
								url : 'submitReportController/timeSheetReport',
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
											me.sendAjaxRequestforDisplaySubmitReport('submitReportController/displaySubmitReport', param);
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
									}
								}
							});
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

		}
	},
	onNotesReportBtnClick : function(btn) {
		var me = this;
		if (me.checkBatchSelectedOrNot()) {
			var batchId = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getValue();
			var paramsObject = {
				batchId : batchId,
				updateUser : Helper.getLoginUserId()
			};
			Ext.Ajax.setTimeout(360000);
			Ext.Ajax.request({
				url : 'submitReportController/notesReport',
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
							me.sendAjaxRequestforDisplaySubmitReport('submitReportController/displaySubmitReport', param);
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
					} 
				}
			});

		}},
			
		sendAjaxRequestforDisplaySubmitReport : function(serviceUrl, paramsObject) {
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
			// To Open the Employee search window
			var me = this;
			var lookupEmployeeSearchWindow = Ext.create('CapsPay.view.mainview.batch.timecards.lookupemployee.LookupEmployeeWindow');
			var lookupEmployeeSearchViewController = lookupEmployeeSearchWindow.getController();
			var projectCmb = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];

			lookupEmployeeSearchViewController.lookupReference('txtLastName').setValue(lastName.getValue());
			lookupEmployeeSearchViewController.lookupReference('txtFirstName').setValue(firstName.getValue());
			lookupEmployeeSearchViewController.lookupReference('txtSSN').setValue(ssn.getValue());
			var lookupEmployeeSearchStore = lookupEmployeeSearchViewController.getStore('lookupEmployeeList');
			lookupEmployeeSearchStore.getProxy().setExtraParams({
				'projectId' : projectCmb.getValue(),
				'lastName' : lastName.getValue(),
				'firstName' : firstName.getValue(),
				'sscn' : ssn.getValue(),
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
								isSickTimeAccrual : selectedRecord.get('isSickTimeAccrual'),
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

							Helper.showScreen("Project Employees ", "Project Employees ", "table-icon", 'project-projectemployee', me, true);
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
			// pass parent controller to pop up window
			lookupEmployeeSearchViewController.parentViewController = me;

		}
	},

	onShowErrorsBtnClick : function(btn) {
		var me = this;
		var errorGrid = Ext.create('CapsPay.view.mainview.batch.timecards.ErrorWin');
		if (me.lookupReference('timecardGrid').getStore().getCount() > 0) {
			if (me.lookupReference('timecardGrid').getSelectionModel().getSelection().length > 0) {
				var selectedRecord = me.lookupReference('timecardGrid').getSelectionModel().getSelection()[0].data;
				var errorStore = Helper.getStoreObject('timecardController/getMessagesOrWarnings', 'CapsPay.model.eor.GtnMessage', {
					invoiceGroupId : selectedRecord.invoiceGroupId,
					batchId : Helper.getBatchId()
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
			var batchInformation = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getSelectedRecord();
			var batchStatus = Helper.getBatchStatusByBatchId(batchInformation.data.batchId);
			if (Helper.isOpen(batchStatus)) {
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
			} else {
				Ext.Msg.show({
					title : 'Error',
					msg : "Timecards are not allowed in Batch Status - " + batchStatus,
					buttons : Ext.Msg.OK,
					icon : Ext.MessageBox.ERROR,
					closable: false,
					fn : function(btn) {
						if (btn === 'ok') {
							me.onRefreshBtnClick();
						}
					}
				});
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
				var batchStatus = Helper.getCurrentBatchData().batchStatus; // to get Batch Status
				var batchType = Helper.getCurrentBatchData().batchType;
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

				if ((batchStatus == "Open" || batchStatus == "Submitted" || batchStatus == "InReview") && batchType != 'Adjustment') {
					matchBtn.show();
				} else {
					matchBtn.hide();
				}

				if ((me.lookupReference('timecardGrid').getSelection().length == 1 && batchStatus == "Open"  ||batchStatus == "Submitted-ING" || batchStatus == "In Progress-ING" || batchStatus =="Completed-ING")
						&& (selectedRecord.get('timecardType') == '1DSAG' || selectedRecord.get('timecardType') == 'HRC' || selectedRecord.get('timecardType') == '7DSAG' || selectedRecord.get('timecardType') == 'VENUE' || selectedRecord.get('timecardType') == 'CREW' || selectedRecord.get('timecardType') == 'CREW2')) {
					me.lookupReference('cloneTimecardBtn').enable();
				} else {
					me.lookupReference('cloneTimecardBtn').disable();
				}
			}
		        if(Helper.isClientUser() && (batchStatus == "Open" )){
			        me.lookupReference('moveCardsBtn').show();
			}	
		} catch (e) {
			//console.log(e);
		}
	},
	
	onGridRecordSelectKeyboard : function(view, selectedRecord, item, index, event, eOpts) {
		var me = this;
		me.onGridRecordSelect(view, selectedRecord, item, index, event, eOpts);
	},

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
								if (me.lookupReference('occupationCodeCmb').getStore() != undefined) {
									me.lookupReference('occupationCodeCmb').setValue(jobTitle.get('occupationId'));
								}
							}
						}
					}
				}
			});
		} catch (e) {
			//console.log(e);
		}
	},
   
	openTimecard : function(payCardId, timecardId, batchId, timecardType, previousTimecardType, onlyFlagged) {
		var me = this;
		Helper.setExternalUse(false);
		if ((timecardType.toUpperCase() == "HRC") && !(Helper.getExternalUse())) {
			timecardType = "HRC";
		} else if ((timecardType.toUpperCase() == "1DSAG") || (previousTimecardType.toUpperCase() == "1DSAG")) {
			timecardType = "1DSAG";
		} else {
			if ((timecardType.toUpperCase() == "7DSAG") || (previousTimecardType.toUpperCase() == "7DSAG")) {
				timecardType = "7DSAG";
			} else {
				if ((timecardType.toUpperCase() == "CREW") || (previousTimecardType.toUpperCase() == "CREW")) {
					timecardType = "CREW";
				} else {
					if ((timecardType.toUpperCase() == "VENUE") || (previousTimecardType.toUpperCase() == "VENUE")) {
						timecardType = "VENUE";
					} else {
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

		me.authSplitScreenPct = Permission.isUserPermitable("TcSplitScreenPct") ? "1" : "0";
		me.authSplitScreenUnits = Permission.isUserPermitable("TcSplitScreenUnits") ? "1" : "0";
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
		sessionStorage.setItem("tc_authSplitScreenPct", me.authSplitScreenPct);
		sessionStorage.setItem("tc_authSplitScreenUnits", me.authSplitScreenUnits);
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
		timecardOpenedTime = new Date().getTime();

		if ("bx" == payCardId) {
			windowName = "batchcalc";
		}

		// new code to open hourcard as tabitem instead of browser tab
		if (timecardType == 'HRC') {
			Helper.showScreen("Timecard", "HourTimecard", '', 'batch-hourtimecard', me, false, '');
		} else if (timecardType == 'C' || timecardType == 'CREW') {
			Helper.showScreen("Timecard", "CrewTimecard", '', 'crewtimecard', me, true,'');
		} else if (timecardType == "VENUE") {
			Helper.showScreen("Timecard", "Venue", '', 'crewtimecard', me, true,'');
		} else if (timecardType == "CREW2" || timecardType == 'C2') {
			Helper.showScreen("Timecard", "CREW2", '', 'crewtimecard', me, true, '');
		} else if (timecardType == "7DSAG" || timecardType == "7S") {
			Helper.showScreen("Timecard", "7DSAG", '', 'crewtimecard', me, true, '');
		} else if (timecardType == "1DSAG") {
			Helper.showScreen("Timecard", "1DSAG", '', 'onedaysagtimecard', me, true, '');
		}

	},

	computeOnFocus : function() {
		var me = this;
		if (Helper.getComputeFlag() && Helper.getBatchId() != null && Helper.getBatchId() != "") {
			if (!me.lookupReference('dspTotalGross')) {
				return;
			}
			me.selectedRecordId = [];
			me.getTimecardList();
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

	onNewHourcardBtnClick : function(btn) {
		// write code for new hour card
		var me = this;
		if (me.checkBatchSelectedOrNot()) {
			var batchInformation = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getSelectedRecord();
			var batchStatus = Helper.getBatchStatusByBatchId(batchInformation.data.batchId);
			if (Helper.isOpen(batchStatus)) {
				if (Helper.getBatchType().toUpperCase() == "FeeOnly".toUpperCase()) {
					Helper.showMessage("Error", "Hourcards are not allowed in Batch Type - Fee Only.", btn, Ext.MessageBox.ERROR);
				} else {
					// Close timecard window if exists
					me.closeTimecardScreenIfExists();
					// open hourcard view
					me.openTimecard("-1", "-1", Helper.getBatchId(), "HRC", "", 0);
				}
			} else {
				Ext.Msg.show({
					title : 'Error',
					msg : "Timecards are not allowed in Batch Status - " + batchStatus,
					buttons : Ext.Msg.OK,
					icon : Ext.MessageBox.ERROR,
					closable: false,
					fn : function(btn) {
						if (btn === 'ok') {
							me.onRefreshBtnClick();
						}
					}
				});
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
				'isClientUser' : Helper.isClientUser()?1:0,
				'projectId' : Helper.getProjectId(),
				'batchId' : batchId,
				'batchType' : batchType,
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
						'projectId' : Helper.getProjectId(),
						'isExternalUser' : Helper.isClientUser() ? 1 : 0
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
	
	onCloneTimecardBtnClick : function(btn) {
		var me = this;
		var cloneTimecardView = Ext.create('CapsPay.view.mainview.batch.timecards.clonetimecard.CloneTimecard');
		var cloneTimecardViewController = cloneTimecardView.getController();
		cloneTimecardViewController.parentViewController = me;
		cloneTimecardViewController.lookupReference('txtSSN').focus();
	},
	
	onCloneTimecardToMatchSSN : function() {
		var me = this;
		var selectSSNList = [];
		me.cloneSSNTimecardList = [];
		
		var eorEmployeeRecord = Ext.create('Ext.data.Store', {});
		
		for (var i = 0; i < me.tempSSNCloneList.length; i++) {
			if (me.tempSSNCloneList[i].isMatch == 1 && me.tempSSNCloneList[i].eorEmployeeSearchDto.length == 1) {
				Ext.apply(eorEmployeeRecord.data, me.tempSSNCloneList[i].eorEmployeeSearchDto);
				me.cloneSSNTimecardList.push(eorEmployeeRecord.data[0]);
			} else if (me.tempSSNCloneList[i].isMatch == 1 && me.tempSSNCloneList[i].eorEmployeeSearchDto.length > 1) {
				selectSSNList.push(me.tempSSNCloneList[i]);
			} else {
				selectSSNList.push(me.tempSSNCloneList[i]);
			}
		}
		
		if (selectSSNList.length > 0) {
			var eorEmployeeCloneSSN = Ext.create('CapsPay.view.mainview.batch.timecards.clonetimecard.EorEmployeeCloneSSNSearch');
			var eorEmployeeCloneSSNController = eorEmployeeCloneSSN.getController();
			eorEmployeeCloneSSNController.timecardHeaderId = me.lookupReference('timecardGrid').getSelection()[0].get('timecardHeaderId');
			eorEmployeeCloneSSNController.timecardType = me.lookupReference('timecardGrid').getSelection()[0].get('timecardType');
			eorEmployeeCloneSSNController.parentViewController = me;
			if (selectSSNList[0].eorEmployeeSearchDto.length > 0) {
				eorEmployeeCloneSSN.down('#eorEmployeeCloneGridItemId').getStore().loadData(selectSSNList[0].eorEmployeeSearchDto);
				eorEmployeeCloneSSN.down('#eorEmployeeCloneGridItemId').setTitle('No exact match on the SSN ' + selectSSNList[0].ssn + '. The results below match on 7 or 8 digits');
			} else {
				eorEmployeeCloneSSN.down('#eorEmployeeCloneGridItemId').setTitle('No Employee found with this SSN ' + selectSSNList[0].ssn);
			}
			selectSSNList.splice(0,1);
			eorEmployeeCloneSSNController.tempList = selectSSNList;
		} else {
			me.sendAjaxRequestForCloneTimecard('timecardController/cloneTimecards', me.cloneSSNTimecardList, me.lookupReference('timecardGrid').getSelection()[0].get('timecardHeaderId'), me.lookupReference('timecardGrid').getSelection()[0].get('timecardType'));
		}
	},
	
	sendAjaxRequestForCloneTimecard : function(serviceUrl, cloneSSNTimecardList, timecardHeaderId, timecardType) {
		var me = this;
		Helper.showProgressWin("Cloning Timecards for given SSNs, please wait...", "Loading..");
    	var eorEmployeeIds = "";
    	for (var i = 0; i < cloneSSNTimecardList.length; i++) {
    		if (eorEmployeeIds.length > 0)
    			eorEmployeeIds += ', ';
    		eorEmployeeIds += cloneSSNTimecardList[i].eorEmployeeId;
    	}
		var paramsObject = {
				timecardHeaderId : timecardHeaderId,
				eorEmployeeIds : eorEmployeeIds,    			
    			updateUser : Helper.getLoginUserId()
		};
		Ext.Ajax.setTimeout(360000);
		Ext.Ajax.request({
			url : serviceUrl,
			timeout : 360000, // 120 seconds
			method : 'POST',
			params : paramsObject,
			success : function(response) {
				try {
//					var result = Ext.decode(response.responseText);
					me.onRefreshBtnClick();
					Ext.MessageBox.hide();
					//Refreshing worklist data
					var workListView = Ext.ComponentQuery.query('eor-worklist')[0];
					if (workListView != undefined) {
						var workListController = workListView.getController();
						if (workListController.getStore('workListDetails').getCount() > 0) {
							workListController.onRefreshBtnClick();
						}
					}
				} catch (ex) {
					Ext.MessageBox.hide();
					if (ex.Message) {
						Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
					}
				}
			},
			failure : function(response) {
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				}
			}
		});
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
				updateUser : Helper.getLoginUserId(),
				isOverriden : 0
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
					//Refreshing worklist data
					var workListView = Ext.ComponentQuery.query('eor-worklist')[0];
					if (workListView != undefined) {
						var workListController = workListView.getController();
						if (workListController.getStore('workListDetails').getCount() > 0) {
							var wlIndex = workListController.getStore('workListDetails').findExact('batchId', Helper.getBatchId());
							if (wlIndex >= 0) {
								workListController.onRefreshBtnClick();
							}
						}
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

	onRefreshBtnClick : function(btn) {
		var me = this;
		if (me.checkBatchSelectedOrNot()) {
			if (me.lookupReference('timecardForm') && me.lookupReference('timecardForm').getForm()) {
				if (me.lookupReference('occupationCodeCmb') != undefined && me.lookupReference('occupationCodeCmb').getStore() != undefined) {
					me.lookupReference('timecardForm').reset();
				}
			}
			var currentGrid = me.lookupReference('timecardGrid');
			currentGrid.getStore().removeAll();
			currentGrid.getStore().clearFilter();
			me.selectedRecordId = [];
			me.getTimecardList();
		}

	},
	getTimecardList : function() {

		if (Ext.ComponentQuery.query('#centerTabPanelItemId')[0].getActiveTab() != undefined && Ext.ComponentQuery.query('#centerTabPanelItemId')[0].getActiveTab().xtype == 'batch-timecard') {
			Helper.showProgressWin('Loading, please wait...', 'Loading..');
		} else if (Ext.ComponentQuery.query('#centerTabPanelItemId')[0].getActiveTab() == undefined) {
			Helper.showProgressWin('Loading, please wait...', 'Loading..');
		}
		var me = this;
		if (Helper.isClientUser()) {
			me.lookupReference('cloneTimecardBtn').hide();
		} else {
			me.lookupReference('cloneTimecardBtn').show();
		}
		var headerBatchId = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getValue();
		var isShowFlagged = me.lookupReference('cbFlagged').getValue();
		var isShowErrored = me.lookupReference('cbErrors').getValue();
		var isShowNotes = me.lookupReference('cbNotes').getValue();
		var timecardListStore = me.getStore('timecardList');
		timecardListStore.clearFilter();
		// load timecards list
		if (headerBatchId > 0) {
			timecardListStore.getProxy().setExtraParams({
				'batchId' : headerBatchId,
				'isShowFlagged' : isShowFlagged == false ? null : 1,
				'isShowErrored' : isShowErrored == false ? null : 1,
				'isShowNotes' : isShowNotes == false ? null : 1,
				'isClientUser' : Helper.isClientUser() == false ? 0 : 1
			});
			timecardListStore.load(function(records, operation, success) {
				if (success) {
					if (timecardListStore.currentPage > 1 && records.length < 1) {
						var pageNumber = timecardListStore.currentPage - 1;
						timecardListStore.loadPage(pageNumber);
					}
				}
			});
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
			me.getCurrentBatchDetail(headerBatchId);
			timecardDetailStore.load(function(records, operation, success) {
				if (success) {
					var timecardDetail = Ext.decode(operation._response.responseText);
					if (me.lookupReference('dspTimecards') != undefined) {
						me.lookupReference('dspTimecards').setValue(timecardDetail.timecardCount);
					}
                    if (!Helper.isClientUser() && me.lookupReference('dspExpectedTimecards') != undefined) {
                        me.lookupReference('dspExpectedTimecards').setValue(timecardDetail.expectedTimecardCount);
                    } else {
						var expectedCmp = me.lookupReference('dspExpectedTimecards');
						if (expectedCmp) {
							expectedCmp.hide();
						}
                    }
                    if (!Helper.isClientUser() && me.lookupReference('dspExpectedGross') != undefined) {
                        me.lookupReference('dspExpectedGross').setValue(Ext.util.Format.number((timecardDetail.expectedTimecardGross == null ? 0 : timecardDetail.expectedTimecardGross), '0,000.00'));
                    } else {
						var expectedGrossCmp = me.lookupReference('dspExpectedGross');
						if (expectedGrossCmp) {
							expectedGrossCmp.hide();
						}
                    }
					var totalGross = "";
					me.isPensionAdjustment = timecardDetail.isPensionAdjustment;
					if(me.lookupReference('batchTotalGross')!=undefined && me.lookupReference('batchTotalGross')!=null && me.lookupReference('batchTotalEstimatedGross')!=undefined && me.lookupReference('batchTotalEstimatedGross')!=null) {
						me.lookupReference('batchTotalGross').setValue(0);
						me.lookupReference('batchTotalEstimatedGross').setValue(0);
					}
					if (timecardDetail.batchTotalGross != null && timecardDetail.batchTotalEstimatedGross != null) {
						if(me.lookupReference('batchTotalGross')!=undefined && me.lookupReference('batchTotalGross')!=null && me.lookupReference('batchTotalEstimatedGross')!=undefined && me.lookupReference('batchTotalEstimatedGross')!=null) {
							me.lookupReference('batchTotalGross').setValue(parseFloat(timecardDetail.batchTotalGross));
							me.lookupReference('batchTotalEstimatedGross').setValue(parseFloat(timecardDetail.batchTotalEstimatedGross));
						}
						if (parseFloat(timecardDetail.batchTotalGross) == parseFloat(timecardDetail.batchTotalEstimatedGross)) {
							totalGross = Ext.util.Format.number(timecardDetail.batchTotalGross, '0,000.00') + "     " + "=";
						} else {
							totalGross = Ext.util.Format.number(timecardDetail.batchTotalGross, '0,000.00') + "     " + "X";
						}
					} else {
						totalGross = Ext.util.Format.number((timecardDetail.batchTotalGross == null ? 0 : timecardDetail.batchTotalGross), '0,000.00') + "     ";
					}
					if (timecardListStore.data.items != undefined && timecardListStore.data.items.length > 0) {
						var checkIfBatchDefault = 0;
						var timecardList = "";
						var pendingTimecards = 0;
						for (var i = 0; i < timecardListStore.data.items.length; i++) {
							if (timecardListStore.data.items[i].data.isBatchDefault == 1 && timecardListStore.data.items[i].data.timecardType == 'HRC') {
								checkIfBatchDefault = checkIfBatchDefault + 1;
								if (timecardListStore.data.items[i].data.timecardStatus == 'QUEUE' || timecardListStore.data.items[i].data.timecardStatus == 'ERRORED') {
									pendingTimecards = 1;
								}
							}
							if(timecardListStore.data.items[i].data.clientEmployeeAlternateID == null||timecardListStore.data.items[i].data.clientEmployeeAlternateID == 0){
								var store = me.getStore('timecardList');
								var index = store.findBy(function(record, id) {
									return record.get('timecardHeaderId') == timecardListStore.data.items[i].data.timecardHeaderId;
								});
								if (index >= 0) {
									store.getAt(index).data.clientEmployeeAlternateID = '';
									store.getAt(index).commit();
								}
							}
						}
						if (pendingTimecards == 1) {
							// set timecardHeaderId to timecardList param
							for (var i = 0; i < timecardListStore.data.items.length; i++) {
								if (timecardListStore.data.items[i].data.timecardHeaderId != null) {
									if (timecardList.length > 0)
										timecardList += ',';
									timecardList += timecardListStore.data.items[i].data.timecardHeaderId;
								}
							}
							me.checkTimecardsProcessed(timecardList);
						}
						if (checkIfBatchDefault > 0) {
							me.lookupReference('paidGrossEditable').show();
						} else {
							me.lookupReference('paidGrossEditable').hide();
						}
					}
					var dueDate = Ext.util.Format.date(new Date(timecardDetail.dueDate), 'm/d/Y');
					if (dueDate == "01/01/1900") {
						dueDate = "";
					}
					try {
						if (me.lookupReference('dspTotalGross')) {
							me.lookupReference('dspTotalGross').setValue(totalGross);
							me.lookupReference('dspTotalEstimated').setValue(Ext.util.Format.number((timecardDetail.batchTotalEstimatedGross == null ? 0 : timecardDetail.batchTotalEstimatedGross), '0,000.00'));
							me.lookupReference('dspFlagged').setValue((timecardDetail.batchFlaggedCount == null ? 0 : timecardDetail.batchFlaggedCount));
							me.lookupReference('dspErrors').setValue((timecardDetail.batchErrorCount == null ? 0 : timecardDetail.batchErrorCount));
							me.lookupReference('dspWarnings').setValue((timecardDetail.batchWarningCount == null ? 0 : timecardDetail.batchWarningCount));
							me.lookupReference('dspDueDate').setValue(dueDate);
							me.lookupReference('dspCreatedDate').setValue(Ext.util.Format.date(new Date(timecardDetail.createdDate), 'm/d/Y'));
						//	me.lookupReference('dsppayrollSource').setValue(timecardDetail.payrollSourceId);
							
						} else {
							Ext.MessageBox.hide();
							return;
						}

					} catch (e) {
						Ext.log.error(me.$className + ': Unhandled Exception: ', e.description || e.message);
						throw e;
					}
					var payrollSource = timecardDetail.payrollSourceId;
					if(payrollSource == 10){
						me.lookupReference('btnAutomation').show();
						me.lookupReference('btnPayrollBatch').show();
					 }else{
						me.lookupReference('btnAutomation').hide();
						me.lookupReference('btnPayrollBatch').hide();
					}
					if(me.isTimecardReview == 1 && Ext.isEmpty(timecardDetail.importFileReference)){
						me.lookupReference('btnTcReviewBatch').show();
					}else{
						me.lookupReference('btnTcReviewBatch').hide();
					}
					var batchStatus = timecardDetail.batchStatus;
					var uploadBtn = me.lookupReference('uploadTimecardBtn');
					if(payrollSource != 10 && batchStatus == "Submitted" && me.isEnabledForAutomation == 1 && me.isWhiteListedForVerification == 1 &&  me.isEtcBatch == 0){
						uploadBtn.show();
					}else{
						uploadBtn.hide();
					}
					var imprtBtn = me.lookupReference('importFileBtn');
					if(!Ext.isEmpty(timecardDetail.importFileReference) && me.isTimecardReview !=1){
						imprtBtn.show();
					}
					else{
						imprtBtn.hide();
					}
					me.batchStatus = timecardDetail.batchStatus;
					me.processStatus = timecardDetail.processStatus;
					if(timecardDetail.processStatus == "QUEUE"){
						me.getTimecardList();
					}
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
					me.lookupReference('cloneTimecardBtn').disable();
					me.timecardData = timecardDetail;
				}
				me.setButtonsDisabled();
			});
		}
		// looping through timecardListStore list and get timecardHeaderId into one variable
		var timecardListStore = me.getStore('timecardList');
		var timecardHeaderIds = "";
		for (var i = 0; i < timecardListStore.data.items.length; i++) {
			if (timecardHeaderIds.length > 0)
				timecardHeaderIds += ',';
			timecardHeaderIds += timecardListStore.data.items[i].data.timecardHeaderId;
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
			if(Helper.isClientUser()){
				batchStatus = (batchStatus.endsWith("-ING")) ? "Submitted" : batchStatus;
				me.batchStatusText = timecardDetail.batchType + " Batch " + headerBatchId + " " + me.showStatus(batchStatus) + invoiceGroup + titleStatus + "</span><span style='color:#000000;' class=\"bw-grid-adjustment-cp\">&nbsp;&nbsp;&nbsp;";
				me.clientOutStandingValue = (isHasOutstandingBalance ? "CLIENT HAS OUTSTANDING BALANCE, PLEASE CONTACT SUPERVISOR." : "") + "</b>"
				var srcTxt = !Ext.isEmpty(me.sourceText)?me.sourceText:'';
				var clntOutstndVal = !Ext.isEmpty(me.clientOutStandingValue)?me.clientOutStandingValue:'';
				var batErr = this.showBatchErrors();
				me.lookupReference('batchStatusInfo').setText(me.batchStatusText+' '+srcTxt+' '+clntOutstndVal+batErr);
			}else{
				var source = timecardDetail.timecardPayrollSource;
				if (source == null && timecardDetail.isEtcBatch) {
					source = 'ETC';
				}
				var style = (source && source !== 'CAPS') ? "color:#A52A2A;" : "color:#000000;"; // Brown if not 'Caps', Black if 'Caps'
				me.sourceText = source != null
					? 'Payroll Source: </span><span style="' + style + '" class="bw-grid-adjustment-cp">&nbsp;' + source + '</span>'
					: '';
				me.batchStatusText = timecardDetail.batchType + " Batch " + headerBatchId + " " + me.showStatus(batchStatus) + invoiceGroup + titleStatus + "</span><span style='color:#000000;' class=\"bw-grid-adjustment-cp\">&nbsp;&nbsp;&nbsp;";
				me.clientOutStandingValue = isHasOutstandingBalance ? "CLIENT HAS OUTSTANDING BALANCE, PLEASE CONTACT SUPERVISOR." : "" + "</b>";
				var srcTxt = !Ext.isEmpty(me.sourceText)?me.sourceText:'';
				var clntOutstndVal = !Ext.isEmpty(me.clientOutStandingValue)?me.clientOutStandingValue:'';
				var batErr = this.showBatchErrors();
				me.lookupReference('batchStatusInfo').setText(me.batchStatusText+' '+srcTxt+' '+clntOutstndVal+batErr);
			}
		}
		if(!Ext.isEmpty(Helper._currentBatchData.batchErrors) ){
			batchErrors = '</br>'+'<span style="' + style + '" class="bw-grid-adjustment-cp">Batch Errors: </span>&nbsp;' +
				 Helper._currentBatchData.batchErrors;
			var srcTxt = !Ext.isEmpty(me.sourceText)?me.sourceText:'';
			var clntOutstndVal = !Ext.isEmpty(me.clientOutStandingValue)?me.clientOutStandingValue:'';
			var batErr = this.showBatchErrors();
			me.lookupReference('batchStatusInfo').setText(me.batchStatusText+' '+srcTxt+' '+clntOutstndVal+batErr);
		}
		var batchCompleteBtn = Ext.ComponentQuery.query('#tbBatchCompleteBtnItemId')[0];
		var receivedByCapsBtn = Ext.ComponentQuery.query('#tbReceivedByCapsBtnItemId')[0];
		var reOpenBatchBtn = Ext.ComponentQuery.query('button[text="ReOpen Batch"]')[0];
		var displayReportBtn = Ext.ComponentQuery.query('button[text="Display Reports"]')[0];
		var preInvoiceBtn = Ext.ComponentQuery.query('button[text="Pre-Invoice"]')[0];

		var auditRptBtn = Ext.ComponentQuery.query('button[text="Audit Rpt"]')[0];
		var rejectBatchBtn = Ext.ComponentQuery.query('button[text="Reject Batch"]')[0];
		var reviewBatchBtn = Ext.ComponentQuery.query('button[text="Review Batch"]')[0];
		var newHourCardBtn = Ext.ComponentQuery.query('button[text="New Hour Card"]')[0];
		var newTimeCardBtn = Ext.ComponentQuery.query('button[text="New Timecard"]')[0];
		var cloneTimeCardBtn = Ext.ComponentQuery.query('button[text="Clone Timecard"]')[0];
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
		var approveOrPreInvoiceBtn = Ext.ComponentQuery.query('button[text="Approve/Pre-Invoice Batch"]')[0];
		approveBatchBtn.hide();
		batchCompleteBtn.hide();
		receivedByCapsBtn.hide();
		reOpenBatchBtn.hide();
		rejectBatchBtn.hide();
		if (preInvoiceBtn) {
			preInvoiceBtn.hide();
		}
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
			if ((batchStatus == 'Approved' && isEtcBatch == 1) || (batchStatus == 'InReview' && isEtcBatch == 1) || (batchStatus == 'Open' && isEtcBatch == 1 && timecardDetail.isReviewed == 1)) {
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
				cloneTimeCardBtn.disable();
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
				if(me.triggerStatus == false) {
					if (Ext.ComponentQuery.query('#centerTabPanelItemId')[0].getActiveTab() != undefined && Ext.ComponentQuery.query('#centerTabPanelItemId')[0].getActiveTab().xtype == 'batch-timecard') {
						Ext.MessageBox.hide();
					} else if (Ext.ComponentQuery.query('#centerTabPanelItemId')[0].getActiveTab() == undefined) {
						Ext.MessageBox.hide();
					}
				} else {
					me.triggerStatus = false;
				}
				return;
			}

			reviewBatchBtn.hide();
			if (Helper.isOpen(batchStatus)) {
				if (!Helper.isClientUser()) {
					clearBtn.enable();
					saveBtn.enable();
					moveCardsBtn.enable();
					changeLocationBtn.enable();
					if (timecardDetail.reportAuditId != null) {
						displayReportBtn.show();
					}
					if (me.lookupReference('checkMemoTxt')) {
						me.lookupReference('checkMemoTxt').show();
					}

					if (me.lookupReference('tbMatchBtn')) {
						me.lookupReference('tbMatchBtn').enable();
					}
				}
				newTimeCardBtn.enable();
				newHourCardBtn.enable();
//				cloneTimeCardBtn.enable();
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
					if(me.lookupReference('dspTimecards').getValue() >= 1){
						batchCompleteBtn.show();
					}
				} else {
					batchCompleteBtn.hide();
					if ( batchStatus == "Completed" || batchStatus == "Open") {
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
				cloneTimeCardBtn.disable();
				computeBatchBtn.disable();
				if (me.lookupReference('tbMatchBtn')) {
					me.lookupReference('tbMatchBtn').hide();
				}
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
					if (!Helper.isProjectUser()) {
						receivedByCapsBtn.show();	
						reOpenBatchBtn.show();
					}
					batchCompleteBtn.hide();
				}

				if (batchStatus == "Approved" && !Helper.isClientUser() && preInvoiceBtn) {
					preInvoiceBtn.show();
					if (batchType.toUpperCase() == "Reissue-Checks".toUpperCase() || batchType.toUpperCase() == "PensionOnly".toUpperCase() || me.isPensionAdjustment == 1) {
						preInvoiceBtn.setText('Invoice');
						approveOrPreInvoiceBtn.setText('Approve/Invoice Batch');
						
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
		if(me.triggerStatus == false) {
			if (Ext.ComponentQuery.query('#centerTabPanelItemId')[0].getActiveTab() != undefined && Ext.ComponentQuery.query('#centerTabPanelItemId')[0].getActiveTab().xtype == 'batch-timecard') {
				Ext.MessageBox.hide();
			} else if (Ext.ComponentQuery.query('#centerTabPanelItemId')[0].getActiveTab() == undefined) {
				Ext.MessageBox.hide();
			}
		} else {
			me.triggerStatus = false
		}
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

	afterTimecardsWindowRender : function() {
		// set Compute flag
		Helper.setComputeFlag(false);
		var me = this;
		var batchInformation = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getSelectedRecord();
		if (batchInformation != null) {
			me.batchStatus = batchInformation.get('batchStatus');
		}

		if (Helper.isClientUser()) {
			me.lookupReference('timecardGrid').columnManager.headerCt.enableColumnHide = false;
		}
		if (!Helper.isClientUser()) {
			me.lookupReference('tbReceivedByCapsBtn').setText('Received by CAPS');
		}
		if (!Helper.isClientUser()) {
			me.lookupReference('cbNotes').show();
			me.lookupReference('cbFlagged').show();
			me.lookupReference('cbErrors').show();
			me.lookupReference('dspFlagged').show();
			me.lookupReference('dspWarnings').show();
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
			me.lookupReference('dspWarnings').show();
			me.lookupReference('dspDueDate').hide();
			me.lookupReference('dspTotalEstimated').hide();

			me.lookupReference('saerchField').hide();
			me.lookupReference('onTimeSheetReportBtn').hide();
			me.lookupReference('onNotesReportBtn').hide();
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
				me.lookupReference('newHourcardBtn').show();
				me.lookupReference('editTimecardBtn').show();
				me.lookupReference('tbClearBtn').show();
				me.lookupReference('tbSaveBtn').show();
				me.lookupReference('deleteTimecardBtn').show();
				me.lookupReference('notesBtn').show();
				me.lookupReference('moveCardsBtn').show();
				me.lookupReference('changeLocationBtn').show();
				me.lookupReference('tbComputeBatchBtn').show();
				me.lookupReference('tbComputeAllBtn').hide();
				me.lookupReference('tbTCReportBtn').show();
				me.lookupReference('tbBatchCompleteBtn').show();
				me.lookupReference('tbReceivedByCapsBtn').show();
				me.lookupReference('tbReOpenBatchBtn').show();
			}
			me.lookupReference('refreshBtn').show();
			me.lookupReference('tbAuditReportBtn').show();
			me.lookupReference('tbPointZeroBtn').show();
			if (showEmployeeButton) {
				me.lookupReference('tbEmployeeBtn').show();
			}
		} else {
			if (hasRWPriv) {
				me.lookupReference('newTimecardBtn').show();
				me.lookupReference('newHourcardBtn').show();
				me.lookupReference('editTimecardBtn').show();
				me.lookupReference('deleteTimecardBtn').show();
				me.lookupReference('notesBtn').show();
				me.lookupReference('moveCardsBtn').show();
				me.lookupReference('changeLocationBtn').show();
				me.lookupReference('tbClearBtn').show();
				me.lookupReference('tbSaveBtn').show();
				me.lookupReference('tbMatchBtn').show();
				me.lookupReference('tbComputeBatchBtn').show();
				me.lookupReference('tbComputeAllBtn').hide();
				me.lookupReference('tbRejectBatchBtn').show();
				me.lookupReference('tbTCReportBtn').show();
				me.lookupReference('tbApproveBatchBtn').show();
				me.lookupReference('tbApproveOrPreInvoiceBatchBtn').show();
				me.lookupReference('tbReceivedByCapsBtn').show();
				me.lookupReference('tbReOpenBatchBtn').show();
				me.lookupReference('reviewBatchBtn').show();
				if (batchInformation.batchType 
						&& (batchInformation.batchType.toUpperCase() == "Reissue-Checks".toUpperCase() || batchType.toUpperCase() == "PensionOnly".toUpperCase()
						|| me.isPensionAdjustment == 1)) {
					me.lookupReference('tbApproveOrPreInvoiceBatchBtn').setText('Approve/Invoice Batch');
				}
			}
			me.lookupReference('refreshBtn').show();
			if (hasPreInvPriv) {
				me.lookupReference('tbPreInvoiceBtn').show();
				me.lookupReference('tbApproveOrPreInvoiceBatchBtn').show();
				if (batchInformation.batchType 
						&& (batchInformation.batchType.toUpperCase() == "Reissue-Checks".toUpperCase() || batchType.toUpperCase() == "PensionOnly".toUpperCase()
						|| me.isPensionAdjustment == 1)) {
					me.lookupReference('tbApproveOrPreInvoiceBatchBtn').setText('Approve/Invoice Batch');
				}
			}
			if (showEmployeeButton) {
				me.lookupReference('tbEmployeeBtn').show();
				me.lookupReference('tbEorEmployeeBtn').show();
			}
		}
		me.lookupReference('cloneTimecardBtn').disable();
		me.lookupReference('tbEmployeeBtn').hide();
		me.lookupReference('tbEorEmployeeBtn').hide();
		me.lookupReference('tbMatchBtn').hide();
		me.lookupReference('editTimecardBtn').disable();
		me.lookupReference('notesBtn').disable();
		if ((Helper.getLoginData().userId.toUpperCase() == "CAPSADMIN1" || Helper.getLoginData().userId.toUpperCase() == "PETERB" || Helper.getLoginData().userId.toUpperCase() == "PETERS")) {
			me.lookupReference('tbComputeAllBtn').show();
		}

		if (Helper.isClientUser()) {
			if (!Helper.isVenueClient()) {
				me.lookupReference('timecardForm').hide();
			} else {
				me.lookupReference('timecardForm').show();
			}
			me.lookupReference('tbClearBtn').hide();
			me.lookupReference('tbEmployeeBtn').hide();
			me.lookupReference('tbEorEmployeeBtn').hide();
			me.lookupReference('tbMatchBtn').hide();
			me.lookupReference('tbSaveBtn').hide();
		}

		// setbuttonsEnable/disable
		if (!Helper.isClientUser()) {
			me.lookupReference('estimatedGrossColumn').setHidden(false);
		} else {
			me.lookupReference('estimatedGrossColumn').setHidden(true);
		}
		if (Helper.isClientUser()) {
			me.lookupReference('notesColumn').setHidden(true);
			me.lookupReference('clientEmpAlternateIDColumn').setHidden(true);
		} else {
			me.lookupReference('notesColumn').setHidden(false);
			me.lookupReference('clientEmpAlternateIDColumn').setHidden(false);
		}
		me.setButtonsDisabled();
		me.getTimecardList();
		if(Helper.isInternalUser()){
			me.lookupReference('btnUploadNotesReport').setHidden(false);
			me.lookupReference('btnUploadSelectTcr').setHidden(false);
			me.lookupReference('corpNameColumn').setHidden(false);
		}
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
		/* var batchInformation = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getSelectedRecord(); */
		var batchInformation = Helper.getCurrentBatchData();
		if (batchInformation != null) {
			var showEmployeeButton = Permission.isUserAuthorized("EmProjectEmployee");
			if (batchInformation.isEtcBatch == 1 && batchInformation.batchStatus == "Submitted") {
				return;
			}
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
			if (batchInformation.batchType == "Adjustment") {
				matchBtn.hide();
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
		me.lookupReference('editTimecardBtn').hide();
		me.lookupReference('tbEmployeeBtn').hide();
		me.lookupReference('tbEorEmployeeBtn').hide();
		me.lookupReference('tbMatchBtn').hide();
		me.lookupReference('deleteTimecardBtn').hide();
		me.lookupReference('moveCardsBtn').hide();
		me.lookupReference('changeLocationBtn').hide();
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
	
	checkIsUserAuthorized : function() {
		var batchStatus = Helper.getCurrentBatchData().batchStatus;
		var me = this;
		var batchType = Helper.getCurrentBatchData().batchType;
		if (!Permission.isUserAuthorized("PcWorkBatch", null)) {
			me.lookupReference('newTimecardBtn').hide();
			me.lookupReference('newHourcardBtn').hide();
			me.lookupReference('cloneTimecardBtn').disable();
			me.lookupReference('editTimecardBtn').hide();
			me.lookupReference('deleteTimecardBtn').hide();
			me.lookupReference('notesBtn').hide();
			me.lookupReference('moveCardsBtn').hide();
			me.lookupReference('changeLocationBtn').hide();

			me.lookupReference('tbSaveBtn').hide();
			me.lookupReference('tbEmployeeBtn').hide();
			me.lookupReference('tbEorEmployeeBtn').hide();
			me.lookupReference('tbMatchBtn').hide();
			me.lookupReference('tbComputeBatchBtn').hide();
			me.lookupReference('tbComputeAllBtn').hide();
			me.lookupReference('tbRejectBatchBtn').hide();
			me.lookupReference('tbTCReportBtn').hide();
			me.lookupReference('tbAuditReportBtn').hide();
			me.lookupReference('tbPreInvoiceBtn').hide();
			me.lookupReference('tbDisplayReportBtn').hide();
			me.lookupReference('tbApproveBatchBtn').hide();
			me.lookupReference('tbApproveOrPreInvoiceBatchBtn').hide();
			me.lookupReference('tbReOpenBatchBtn').hide();
			me.lookupReference('tbBatchCompleteBtn').hide();
			me.lookupReference('tbReceivedByCapsBtn').hide();
			me.lookupReference('reviewBatchBtn').hide();
			me.lookupReference('batchEntryAuditBtn').hide();
		}
		if (Permission.isUserAuthorized("PcWorkBatch", null) && Permission.isUserAuthorized("PcWorkBatchCalc", null) && Helper.isOpen(batchStatus)) {
			me.lookupReference('tbComputeBatchBtn').show();
		}
		
		if ((batchStatus.toUpperCase() == "PRE-INVOICED" || me.batchStatus.toUpperCase() == "PRE-INVOICED")
			&& (Permission.isUserAuthorized("PreInvAudit",null) || Permission.getIsMasterAdmin())
				&& !Helper.isClientUser()) {
			if (batchType
					&& (batchType.toUpperCase() == "Reissue-Checks".toUpperCase() 
					|| me.isPensionAdjustment == 1)) {
				me.lookupReference('btnUnConsolidate').hide();
			} else {
				me.lookupReference('btnUnConsolidate').show();
			}
			
		} else {
			me.lookupReference('btnUnConsolidate').hide();
		}
		if (batchStatus == "Approved" && Permission.isUserAuthorized("PcWorkBatch", null) && Permission.isUserAuthorized("PcWorkBatchPreInv", null) && !Helper.isClientUser()) {
			me.lookupReference('tbPreInvoiceBtn').show();
			me.lookupReference('tbApproveOrPreInvoiceBatchBtn').show();
			if (batchType
					&& (batchType.toUpperCase() == "Reissue-Checks".toUpperCase() || batchType.toUpperCase() == "PensionOnly".toUpperCase()
					|| me.isPensionAdjustment == 1)) {
				me.lookupReference('tbApproveOrPreInvoiceBatchBtn').setText('Approve/Invoice Batch');
			} else {
				me.lookupReference('tbApproveOrPreInvoiceBatchBtn').setText('Approve/Pre-Invoice Batch');
			}
		} else {
			me.lookupReference('tbPreInvoiceBtn').hide();
			if((batchStatus == 'Open' || batchStatus == 'InReview' ||  batchStatus == 'Submitted' || batchStatus == 'Completed-ING') 
					&& !Helper.isClientUser() 
					&& Permission.isUserAuthorized("PcWorkBatch", null) 
					&& (Permission.isUserAuthorized("PcWorkBatchPreInv", null) || Permission.getIsMasterAdmin()) ) {
				me.lookupReference('tbApproveBatchBtn').show();
				me.lookupReference('tbApproveOrPreInvoiceBatchBtn').show();
				if (batchType
						&& (batchType.toUpperCase() == "Reissue-Checks".toUpperCase() || batchType.toUpperCase() == "PensionOnly".toUpperCase()
						|| me.isPensionAdjustment == 1)) {
					me.lookupReference('tbApproveOrPreInvoiceBatchBtn').setText('Approve/Invoice Batch');
				} else {
					me.lookupReference('tbApproveOrPreInvoiceBatchBtn').setText('Approve/Pre-Invoice Batch');
				}
			} else {
				me.lookupReference('tbApproveOrPreInvoiceBatchBtn').hide();
			}
		}
	},
	setButtonsForBatchType : function() {
		var me = this;
		var batchInformation = Helper.getCurrentBatchData();
		if (batchInformation != null) {
			var batchType = batchInformation.batchType;
			var batchStatus = batchInformation.batchStatus;
			if (batchInformation.isEtcBatch == 1 && batchInformation.batchStatus.toUpperCase == "SUBMITTED") {
				me.lookupReference('reviewBatchBtn').show();
				return;
			}
			if (Helper.isAccrualPayoutBatch(batchType)) {
				me.lookupReference('newTimecardBtn').hide();
				me.lookupReference('newHourcardBtn').hide();
				me.lookupReference('cloneTimecardBtn').disable();
				me.lookupReference('moveCardsBtn').hide();
				me.lookupReference('changeLocationBtn').hide();
				me.lookupReference('tbSaveBtn').hide();
				me.lookupReference('tbTCReportBtn').hide();
				me.lookupReference('tbPointZeroBtn').hide();
			} else {
				me.lookupReference('tbTCReportBtn').show();
				me.setClientTypeButtons();
			}

			if (batchType == 'Reissue-Checks') {
				me.lookupReference('newTimecardBtn').disable();
				me.lookupReference('newHourcardBtn').disable();
				me.lookupReference('cloneTimecardBtn').disable();
				me.lookupReference('tbComputeBatchBtn').disable();
				me.lookupReference('tbMatchBtn').disable();
				me.lookupReference('changeLocationBtn').disable();
				me.lookupReference('formSaveBtn').disable();
				me.lookupReference('tbSaveBtn').disable();
			}
			if (me.isPensionAdjustment == 1) {
				me.lookupReference('tbComputeBatchBtn').disable();
			}
			
			if(Helper.isClientUser() && (batchStatus == "Submitted" || batchStatus == "Submitted-ING" || batchStatus == "In Progress-ING" || batchStatus == "Error-ING")){
				me.lookupReference('tbReOpenBatchBtn').hide();
			}else if(!Helper.isClientUser() && (batchStatus == "Submitted-ING" || batchStatus == "In Progress-ING" || batchStatus == "Error-ING" || batchStatus =="Completed-ING")){
				me.lookupReference('tbReOpenBatchBtn').show();
			} 
	  }
	},

	setClientTypeButtons : function() {
		var me = this;
		var batchInformation = Helper.getCurrentBatchData();
		var eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0].getValue();
		if (batchInformation != null) {
			var batchType = batchInformation.batchType;
			var batchStatus = batchInformation.batchStatus;
			if (Helper.isCommercialClient() || batchType.toUpperCase() == "EXTRAS" || Helper.isVenueClient()) {
				if (Helper.isOpen(batchStatus) && "Adjustment" != batchType) {
					me.lookupReference('newTimecardBtn').show();
					// if (batchType.toUpperCase() == "EXTRAS") {
					// 	me.lookupReference('cloneTimecardBtn').show();
					// } else {
					// 	me.lookupReference('cloneTimecardBtn').hide();
					// }
					if (me.lookupReference('newHourCardBtn')) {
						me.lookupReference('newHourCardBtn').show();
					}
				} else {
					me.lookupReference('cloneTimecardBtn').hide();
				}
				/*if (eorId != 1) {
					me.lookupReference('newTimecardBtn').hide();
				}*/
				if (!Helper.isVenueClient()) {
					me.lookupReference('tbPointZeroBtn').show();
				}
			} else {
				me.lookupReference('newTimecardBtn').hide();
				//me.lookupReference('cloneTimecardBtn').hide();
				me.lookupReference('tbPointZeroBtn').hide();
			}

			if (Helper.isClientUser()) {
				me.lookupReference('newHourcardBtn').hide();
		//		me.lookupReference('moveCardsBtn').hide();
				me.lookupReference('changeLocationBtn').hide();
			} else {
				me.lookupReference('newHourcardBtn').show();
				if (Helper.isOpen(batchStatus)) {
					me.lookupReference('newHourcardBtn').show();
					var timecardsGrid = me.lookupReference('timecardGrid');
					if (timecardsGrid.getSelection() != null && timecardsGrid.getSelection().length > 0) {
						me.lookupReference('moveCardsBtn').show();
						me.lookupReference('changeLocationBtn').show();
					}
				} else {
					me.lookupReference('newHourcardBtn').disable();
				}
			}

			if (Helper.isOpen(batchStatus) && (Permission.getIsMasterAdmin() || Permission.isUserAuthorized("PcWorkBatchCalc"))) {
				me.lookupReference('tbComputeBatchBtn').show();
			} else {
				me.lookupReference('tbComputeBatchBtn').hide();
			}
			me.setButtonsForExternalUser();
			me.checkIsUserAuthorized();
		}

	},
	/*#14519 - Add Additional Batch Arrival Date & Time Validations - Ticket Changes*/
	onApproveOrPreInvoiceBatchClick : function(process) {
	var me = this;
	var monthsdiff = me.monthDiff();
		   if(monthsdiff > 3){			
			  Ext.Msg.show({
						title : 'Warning',
						msg : 'Batch Arrival Date is at least 3 months prior of current date. Please update if necessary.',
						buttons : Ext.Msg.OK,
						icon : Ext.MessageBox.WARNING,
						fn : function(btn) {
							if (btn == 'ok' || btn === 'cancel') {								
								me.onApproveOrPreInvoiceBatchClick1(process);						
						    } 
						}
					});
			}
			else{
				me.onApproveOrPreInvoiceBatchClick1(process);	
			}
		
	},
	onApproveOrPreInvoiceBatchClick1 : function(process) {
		var me = this;
		var batchId = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getValue();
		var record = Helper.getCurrentBatchDetailByBatchId(batchId);
		var timecardGrid = me.lookupReference('timecardGrid').store.data.items;
		if (record[0].arrivalMethodId == 0 || record[0].arrivalMethodId == null || record[0].arrivalMethodId == undefined) {
			Helper.showMessage('Error', 'Please select the Batch Arrival Method.', Ext.MessageBox.OK, Ext.MessageBox.ERROR);
			return;
		}
		if(record[0].batchStatus == 'Completed-ING'){
			for(var i=0; i<timecardGrid.length; i++){
				if(timecardGrid[i].data.isErrored == 1){
					Helper.showMessage('Error', 'There are timecards with discrepancies, please compute and try again.', Ext.MessageBox.OK, Ext.MessageBox.ERROR);
					return;
				}
			}
		}
		var paramsObject = {
			batchId : batchId,
			action : process,
			userId : Helper.getLoginUserId()
		};
		
		var batchType = Helper.getCurrentBatchData().batchType;
		var process = "Approve";
		var timecardscount = me.lookupReference('timecardGrid').getStore().getCount();
	
		if (batchType == 'FeeOnly') {
			if (timecardscount > 0) {
				Helper.showMessage("Error", "Timecards are not allowed in Batch Type - Fee Only.", null, Ext.MessageBox.ERROR);
				return;
			} else {
				me.enableOrDisableAllButtons(true);
				me.batchStatusUpdateFeeOnly(process,false);
			}
		} else if (batchType == 'Reissue-Checks' && parseFloat(me.lookupReference('batchTotalEstimatedGross').getValue()) != parseFloat(me.lookupReference('batchTotalGross').getValue())) {
			// Reissue checks batch cannot have total time card gross greater than 0.
			Helper.showMessage("Error", "Cannot approve Batch because Total Gross is not equal to 0 (zero).", null, Ext.MessageBox.ERROR);
			return;
		}  else {
			if (me.getStore('timecardList').getCount() <= 0) {
			Helper.showMessage('Error', "There are no timecards in this batch and the Batch Type is not Fee Only.", null, Ext.MessageBox.ERROR);
			return;
			} 	
		}
		
		if (Ext.isEmpty(me.lookupReference('dspDueDate').getValue())) {
			Helper.showMessage("Error", "This batch has no Due Date.  You must update this before running billing.", null, Ext.MessageBox.ERROR);
			return;
		}
		var batStus = me.batchStatusText.replace('< / RUNNING','');
		me.batchStatusText = batStus + "<span class='required-cls'>< / RUNNING</span>";
		var srcTxt = !Ext.isEmpty(me.sourceText)?me.sourceText:'';
		var clntOutstndVal = !Ext.isEmpty(me.clientOutStandingValue)?me.clientOutStandingValue:'';
		var batErr = this.showBatchErrors();
		me.lookupReference('batchStatusInfo').setText(me.batchStatusText+' '+srcTxt+' '+clntOutstndVal+batErr);
		me.lookupReference('bottomToolbar').setDisabled(true);

		Ext.Ajax.setTimeout(600000);
		Ext.Ajax.request({
			url : 'gtnController/approveOrPreinvoice',
			timeout : 600000,
			method : 'GET',
			params : paramsObject,
			success : function(response) {
				try {
					var errorList = [];
					me.errorList = null;
					var result = Ext.decode(response.responseText);
					if(result != null && result.errorList != null && result.errorList.length > 0) {
						var batStatus = me.batchStatusText.replace('< / RUNNING','');
						me.lookupReference('batchStatusInfo').setText(batStatus);
						result = result.errorList;
						/*if (result != null) {
							for (var i = 0; i < result.length; i++ ) {
								errorList.push(result[i]);
							}*/
							//me.errorList = errorList;
							
							if (result != null && result.length == 1 && (result[0].match("LOI form") || result[0].startsWith("isNegativeSickTime") || result[0].startsWith("isApproved"))) {
							var msg = '';
							if (result[0].startsWith("isNegativeSickTime")) {
								msg = result[0].replace("isNegativeSickTime - ", "");
							} else if (result[0].startsWith("isApproved")) {
								msg = result[0].replace("isApproved - ", "");
							}
							
							var msg = result[0];
							Ext.Msg.show({
								title : 'Warning',
								msg : msg,
								buttons : Ext.Msg.OK,
								icon : Ext.MessageBox.WARNING,
								fn : function(btn) {
									if (btn === 'ok' || btn === 'cancel') {
										me.enableOrDisableAllButtons(false);
										me.updateBatchHeader();
										me.setButtonsDisabled();
									}
								}
							});
						} else if (result != null && result.length > 0) {
							Ext.MessageBox.hide();
							for (var i = 0; i < result.length; i++ ) {
								/*if (result[i].startsWith("isNegativeSickTime")) {
									result[i] = result[i].replace("isNegativeSickTime - ", "[W] ");
								}*/
								errorList.push(result[i]);
							}
							me.errorList = errorList;
							me.showErrors(errorList);
							me.onRefreshBtnClick();
							me.enableOrDisableAllButtons(false);
						} else {
							Ext.MessageBox.hide();
							me.enableOrDisableAllButtons(false);
							me.updateBatchHeader();
							me.setButtonsDisabled();
						}
					} else {
						try {
							var result = Ext.decode(response.responseText);
							me.lookupReference('bottomToolbar').setDisabled(false);
							var preInvoiceView = Ext.ComponentQuery.query('main-eor-preinvoiceaudit')[0];
							if (preInvoiceView != undefined) {
								var preInvoiceViewController = preInvoiceView.getController();
								preInvoiceViewController.onRefreshBtnClick();
							}
							var batchesView = Ext.ComponentQuery.query('project-batches')[0];
							if (batchesView != undefined) {
								var batchesViewController = batchesView.getController();
								batchesViewController.onRefreshBtnClick();
							}
							if (result.isFinalized == 1) {
								var invoiceView = Ext.ComponentQuery.query('main-eor-invoice')[0];
								if (invoiceView != undefined) {
									var invoiceViewController = invoiceView.getController();
									invoiceViewController.onRefreshBtnClick();
								} 
							}
							
							var batchId = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getSelectedRecord().get('batchId');
							var msg = '';
							if (result.status == "Errored") {
								msg = "Batch(es) " + batchId + " are now Invoice Group " + result.invoiceGroupId + '.<br/>' + '<br/>' + " GTN has failed for Invoice Group " + result.invoiceGroupId + ". Click Show Errors to display failures.";
							} else if (result.status == "Invoiced") {
								msg = "Batch(es) " + batchId + " is already Pre-Invoiced";
							} else if (result.status == "Running") {
								if(Helper.getLoginData() && Helper.getLoginData().queueEnabled == true){
									msg = "Batch(es) " + batchId + " - Preinvoice process with invoice group " + result.invoiceGroupId + " is in progress";
								} else {
									msg = "Batch(es) " + batchId + " is already in Pre-Invoice process";
								}
							} else if (result.status == "Open") {
								msg = "Batch(es) " + batchId + " is not Approved";
							} else {
								if(Helper.getLoginData() && Helper.getLoginData().queueEnabled == true){
									msg = "Batch(es) " + batchId + " - Preinvoice process with invoice group " + result.invoiceGroupId + " is in progress";
								} else {
									msg = "Batch(es) " + batchId + " are now Invoice Group " + result.invoiceGroupId;
								}
							}
							
							Ext.Msg.show({
								title : 'Info',
								msg : msg,
								buttons : Ext.Msg.OK,
								icon : null,
								fn : function(btn) {
									if (btn === 'ok') {
										me.updatePreInvoiceBatchDetail();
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
							if(Helper.getLoginData() && Helper.getLoginData().queueEnabled == true){
								if(result.pensionAdjustment && result.pensionAdjustment == 1) {
									if (Ext.ComponentQuery.query('#centerTabPanelItemId')[0].getActiveTab() != undefined 
											&& Ext.ComponentQuery.query('#centerTabPanelItemId')[0].getActiveTab().xtype != 'main-eor-invoice') {
										me.checkBatchProcessed(result.invoiceGroupId,result.batchId);
									}
								} else {
									me.checkBatchProcessed(result.invoiceGroupId,result.batchId);
								}
							}
						} catch (ex) {
							// Hide the progress bar upon success of operation
							Ext.MessageBox.hide();
							if (ex.Message) {
								Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
							}

						}
					}
					
				} catch (ex) {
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
				}
			}
		});
	},
	onUnConsolidateBtnClick : function(btn) {
		var me = this;
		
		var batchInformation = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getSelectedRecord();
		if (batchInformation != null) {
			var batchStatus = me.batchStatus;
			if (batchStatus.toUpperCase() == "RUNNING") {
				Helper.showMessage('', "Status is Running and unable to unconsolidate.", btn, Ext.Msg.ALERT);
				return;
			} else {
				// Helper.showConfirmation('Are you sure you want to unconsolidate this row?', 'Confirm', me.consolidateInvoice);
				Ext.Msg.show({
					title : 'Confirm',
					msg : 'Are you sure you want to unconsolidate this batch?',
					buttons : Ext.Msg.YESNO,
					icon : Ext.Msg.QUESTION,
					fn : function(btn) {
						if (btn === 'yes') {
							// progress code
							// consolidate invoice
							me.unConsolidateInvoiceGroup(me);
							me.enableOrDisableAllButtons(null);
						} else {
							return;
						}
					}

				});
			}
		}
		

	},
	unConsolidateInvoiceGroup : function(me) {
		var headerBatchId = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getValue();
		var isClientUser = Helper.isClientUser() == false ? 0 : 1;
		if (!me.lookupReference('dspTotalGross')) {
			return;
		}
		// Set header details
		me.getCurrentBatchDetail(headerBatchId);

		var timecardDetail = me.timecardData;
		if(timecardDetail && timecardDetail.invoiceGroupId != null && !Ext.isEmpty(timecardDetail.invoiceGroupId) && timecardDetail.invoiceGroupId != 0){
				var paramsObject = {
					invoiceGroupId : timecardDetail.invoiceGroupId,
					updateUser : Helper.getLoginUserId(),
					procedureReturnCode : 0,
					process : 'unConsolidate',
					isAdmin : Permission.getIsMasterAdmin()
				};

				Ext.Ajax.setTimeout(6000000);
				Ext.Ajax.request({
					url : 'preInvoiceAuditController/unconsolidateInvoiceGroup',
					timeout : 6000000,
					method : 'POST',
					params : paramsObject,
					success : function(response) {
						try {
							var result = Ext.decode(response.responseText);
							var batchId = Helper.getBatchId();
							if (result.isFinalized == -2) {
								msg = "Batch " + batchId + " is already Finalized, Cannot be Unconsolidated";
								Ext.Msg.show({
									title : 'Warning',
									msg : msg,
									buttons : Ext.Msg.OK,
									icon : null,
									fn : function(btn) {
										if (btn === 'ok') {
											me.onRefreshBtnClick();
										} else {
											return;
										}
									}
								});
							} else if (result.errorMessage != null) {
								Ext.Msg.show({
									title : 'Error',
									msg : result.errorMessage,
									buttons : Ext.Msg.OK,
									icon : null,
									fn : function(btn) {
										if (btn === 'ok') {
											me.onRefreshBtnClick();
										} else {
											return;
										}
									}
								});
							} else {
								var invoiceGroupId =timecardDetail.invoiceGroupId;
								var msg = "Invoice Group " + invoiceGroupId + " has been unconsolidated";
								Ext.Msg.show({
									title : 'Info',
									msg : msg,
									buttons : Ext.Msg.OK,
									icon : null,
									fn : function(btn) {
										if (btn === 'ok') {
											me.onRefreshBtnClick();
											var preInvoiceView = Ext.ComponentQuery.query('main-eor-preinvoiceaudit')[0];
											if (preInvoiceView != undefined) {
												var preInvoiceViewController = preInvoiceView.getController();
												preInvoiceViewController.onRefreshBtnClick();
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
	
	checkBatchProcessed : function(invoiceGroupId,batchId){
		var me = this;
		try {
			var data =Helper.getInvoicesStatus(invoiceGroupId);
			if(invoiceGroupId){
				for(var j=0; j < data.length; j++) {
					var invoiceStatus = data[j].status;
					var invoiceGrpId = data[j].invoiceGroupId;
					var processState = data[j].processState;
					if(invoiceStatus.toUpperCase().indexOf('PROCESSED') != -1 || 
							invoiceStatus.toUpperCase().indexOf('ERRORED') != -1){
						var timecardView = Ext.ComponentQuery.query('batch-timecard')[0];
						if (timecardView != undefined) {
							var timecardController = timecardView.getController();
							timecardController.getTimecardList();
							// Ext.MessageBox.hide();
							timecardController.setButtonsDisabled();
						}
						//Refreshing worklist data
						var workListView = Ext.ComponentQuery.query('eor-worklist')[0];
						if (workListView != undefined) {
							var workListController = workListView.getController();
							if (workListController.getStore('workListDetails').getCount() > 0) {
								var wlIndex = workListController.getStore('workListDetails').findExact('batchId', Helper.getBatchId());
								if (wlIndex >= 0) {
									workListController.onRefreshBtnClick();
								}
							}
						}
						me.triggerStatus = false;
						if (processState && processState==1) {
							var timecardMsg = "Batch(es) " + batchId + " are now Invoice Group " + invoiceGrpId;
							if(invoiceStatus.toUpperCase().indexOf('ERRORED') != -1){
								 timecardMsg = "Batch(es) " + batchId + " are now Invoice Group " + invoiceGrpId + '.<br/>' + '<br/>' + " GTN has failed for Invoice Group " + invoiceGrpId + ". Click Show Errors to display failures.";
							}
								Ext.Msg.show({
									title : 'Info',
									msg : timecardMsg,
									icon : null,
									buttons : Ext.Msg.OK
								});		
								me.triggerStatus = true;
						}
						return;
						
						
					}
				}
			}
		} catch (e) {
			//console.log("Error occurred while running tc trigger");
		}
		
		
		setTimeout(function() {
			me.checkBatchProcessed(invoiceGroupId,batchId);
		}, 10000);

	},

	
	reloadGrid : function(grid, form) {
		grid.getStore().load();
	},
	
	onAutomationTimecardReport : function(btn) {
		var me = this;
		if (me.checkBatchSelectedOrNot()) {
			var batchId = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getValue();
			var paramsObject = {
				batchId : batchId,
				reportCode : btn.text == "TC Review Log" ? "TJ_Timecard_Review" : "Automation_Ingestion_Report"
			};
			Ext.Ajax.setTimeout(360000);
			Ext.Ajax.request({
				url : 'timecardController/automationIngestionReport',
				timeout : 360000,
				method : 'POST',
				params : paramsObject,
				success : function(response) {
					try {
						var result = Ext.decode(response.responseText);
						if (result.reportName) {
							var param = {
								reportName : result.reportAuditId,
								userId : Helper.getLoginUserId()
							};
							me.sendAjaxRequestforAutomationTimecardReport('timecardController/displayReport', param);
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
					} 
				}
			});
		}
	  },

sendAjaxRequestforAutomationTimecardReport : function(serviceUrl, paramsObject) {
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
	
	onPayrollBatchBtnClick : function() {
		var me = this;
		var batchId = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getValue();
		var paramsObject = {
			batchId : batchId
		};	
		Ext.Ajax.setTimeout(360000);
			Ext.Ajax.request({
				url : 'timecardController/getPayrollBatchUrl', 
				timeout : 360000,
				method : 'POST',
				params : paramsObject,
			success : function(response) {
				try {
					
					if(response.responseText == '' || response.responseText == null){
						Ext.Msg.alert('Error','There is no payroll file linked to batch '+ paramsObject.batchId);	
					}else{
						var json = Ext.decode(response.responseText)
						var ipcpResult = json.url;
						if(ipcpResult){
							Helper.openURLInNewWindow(ipcpResult);
						}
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
				}
			}
		});
	},
	onTcReviewBatchBtnClick : function() {
		var me = this;
		var batchId = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getValue();
		var paramsObject = {
			batchId : batchId
		};	
		Ext.Ajax.setTimeout(360000);
			Ext.Ajax.request({
				url : 'timecardController/getTcReviewBatchUrlByBatchId', 
				timeout : 360000,
				method : 'POST',
				params : paramsObject,
			success : function(response) {
				try {
					var record = Ext.util.JSON.decode(response.responseText);
					if(record.length == 1){
						if(record[0].url == '' || record[0].url == null){
							Ext.Msg.alert('Error','File not avaliable in IPCP for batch '+ paramsObject.batchId);	
						}else{
							var tcUrlResult = record[0].url;
								Helper.openURLInNewWindow(tcUrlResult);
						}
					}else if(record.length > 1){
						var payrollBatchFileSelectionWindow = Ext.create('CapsPay.view.common.tcreviewbatchfileselection.TcReviewBatchFileSelection');
						var tcReviewFileNameField = Ext.ComponentQuery.query('#tcReviewBatchFileGrid')[0];
						var fileReviewStore = tcReviewFileNameField.getStore();
						fileReviewStore.loadData(record);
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
				}
			}
		});
	},

	onUploadTimecardBtnClick: function(btn){
		var me = this;
		var batchId= Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getSelectedRecord().data.batchId;
		var paramsObject = {
			batchId : batchId
		};
		Ext.Ajax.setTimeout(6000);
		Ext.Ajax.request({
			url: 'timecardController/isFileUploaded',
			method: 'POST',
			params: paramsObject,
			success: function(response) {
				try {
					var uploadSearchWindow = Ext.create('CapsPay.view.common.uploadsearch.UploadSearch');
					var ctlr = uploadSearchWindow.getController();
					ctlr.uploadTimecardBtn = btn;
				} catch (ex) {
					if (ex.Message) {
						Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
					}
				}
			},
			failure: function(response) {
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText, function() {
						me.onRefreshBtnClick();
					});
				}
			}
		});

	},
	
	onUploadSelectTcrBtnClick: function(){
		var me = this;
		if(me.isClientOnboardedToStudioPlus == 1){
			if (me.checkBatchSelectedOrNot()) {
			var paramsObject = {
				reportName : "caps_tc_batch",
				clientName : Ext.ComponentQuery.query('#headerClientComboItemId')[0].getRawValue().split('-')[0].trim(),
				projectName : Ext.ComponentQuery.query('#headerProjectComboItemId')[0].getRawValue(),
				batch_key : Helper.getBatchId(),
				header_key : null,
				only_flagged : me.lookupReference('cbFlagged').getValue() ? 1 : 0,
				only_having_notes : me.lookupReference('cbNotes').getValue() ? 1 : 0,
				clientId : Ext.ComponentQuery.query('#headerClientComboItemId')[0].getValue(),
				projectId : Ext.ComponentQuery.query('#headerProjectComboItemId')[0].getValue()
			};
			var params = {
				params : Ext.encode(paramsObject)
			};
		
			Ext.Msg.alert('Info', 'File upload to Studio+ initiated and scheduled to upload in sometime');
			Ext.Ajax.request({
				url : "timecardController/generateSelectTcrReport",
				timeout : 360000,
				method : 'POST',
				headers : {
				"Accept" : "application/json"
				},
				params : params,
				success : function(response) {
					try {
						var obj = Ext.decode(response.responseText);
						if(obj.msg!=null){
							Ext.Msg.alert(obj.status, obj.msg);
							if(obj.status=='Success'){
								function hide_message() {
						    		Ext.defer(function() {
						        		Ext.MessageBox.hide();
						    		}, 10000);
							}
							hide_message();
							}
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
					}
				}			
			});	
			}
		}else if(me.isClientOnboardedToStudioPlus == 0){
			Ext.Msg.alert('Info', 'Client not onboarded on Studio Plus. Reports upload did not initiate');
			return;
		}
    },	
	
	onUploadNotesReportBtnClick: function(){
		var me = this;
		if(me.isClientOnboardedToStudioPlus == 1){
			if(me.checkBatchSelectedOrNot()){
				var paramsObjects = {
					clientName : Ext.ComponentQuery.query('#headerClientComboItemId')[0].getRawValue().split('-')[0].trim(),
					projectName : Ext.ComponentQuery.query('#headerProjectComboItemId')[0].getRawValue(),
					batchId : Helper.getBatchId(),
					clientId : Ext.ComponentQuery.query('#headerClientComboItemId')[0].getValue(),
					projectId : Ext.ComponentQuery.query('#headerProjectComboItemId')[0].getValue(),
					updateUser : Helper.getLoginUserId(),
					clientId : Ext.ComponentQuery.query('#headerClientComboItemId')[0].getValue(),
					projectId : Ext.ComponentQuery.query('#headerProjectComboItemId')[0].getValue()
				};
				var params = {
					params : Ext.encode(paramsObjects)
				};
				Ext.Msg.alert('Info', 'File upload to Studio+ initiated and scheduled to upload');
				Ext.Ajax.request({
				url : "timecardController/uploadNotesReport",
				timeout : 360000,
				method : 'POST',
				headers : {
				"Accept" : "application/json"
				},
				params : params,
				success : function(response) {
					try {
						var obj = Ext.decode(response.responseText);
						if(obj.msg!=null){
							Ext.Msg.alert(obj.status, obj.msg);
							if(obj.status=='Success'){
								function hide_message() {
						    		Ext.defer(function() {
						        		Ext.MessageBox.hide();
						    		}, 10000);
							}
							hide_message();
							}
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
					}
				}			
			});
			}
		}else if(me.isClientOnboardedToStudioPlus == 0){
			Ext.Msg.alert('Info', 'Client not onboarded on Studio Plus. Reports upload did not initiate');
			return;
		}
	},
	removeHourtimecardTab: function(){
		var tabPanel = Ext.ComponentQuery.query('#centerTabPanelItemId')[0];
		var hourtimecard = Ext.ComponentQuery.query('batch-hourtimecard',tabPanel)[0];
		if(hourtimecard != undefined) {
			tabPanel.remove(hourtimecard);
		}
	},

	onSavePaidGrossBtnClick: function(btn) {
		var me = this;
		var modifiedTimeCardHeaders = [];
		var selectedRecord = me.lookupReference('timecardGrid').getSelectionModel().getSelection()[0].data;
		var timecardHeader = {};
		timecardHeader.timecardHeaderId = selectedRecord.timecardHeaderId;
		timecardHeader.paidGross = selectedRecord.paidGross;
		timecardHeader.batchId = selectedRecord.batchId;
		timecardHeader.updateCount = selectedRecord.updateCount;
		timecardHeader.isPaidGrossFlow = true;
		timecardHeader.eorId = Helper.getEorId();
		timecardHeader.updateUser = Helper.getLoginUserId();
		me.sendAjaxRequestForUpdatePaidGrosses('hourTimecardController/updateTimeCardPaidGrosses', timecardHeader);
	},

	sendAjaxRequestForUpdatePaidGrosses: function (serviceUrl, timcardList) {
		var me = this;
		var timecardHeader = [];
		var store = me.getStore('timecardList');
		Ext.Ajax.setTimeout(360000);
		Ext.Ajax.request({
			url : serviceUrl,
			timeout : 360000, // 120 seconds
			method : 'POST',
			jsonData : timcardList,
			success : function(response) {
				try {
					var result = Ext.decode(response.responseText);
					me.checkTimecardsProcessed(timcardList.timecardHeaderId);
				} catch (ex) {
					Ext.MessageBox.hide();
					if (ex.Message) {
						Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
					}
				}
			},
			failure : function(response) {
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				}
			}
		});
	},

	checkTimecardsProcessed : function(timecardHeaderList) {
		var me = this;
		var isProcessed = 0;
		var batchErrors = 0;
		var timecardHeaderId = timecardHeaderList;
		var store = me.getStore('timecardList');
		var data = Helper.getTimeCardHeaderStatus(timecardHeaderId);
		var intheProcess = 0;
		for(var j = 0; j < data.length; j++) {
			var timecardStatus = data[j].timecardStatus;
			var timecardHeader = data[j].timecardHeaderId;
			var paidgross = data[j].paidGross;
			var totalGross = data[j].totalGross;
			if (data[j].batchErrorCount != null)
				batchErrors = batchErrors + data[j].batchErrorCount;
			var index = store.findExact('timecardHeaderId', timecardHeader);
			if(index >= 0) {
				store.getAt(index).set('paidGross', paidgross);
				store.getAt(index).set('timecardStatus', timecardStatus);
				store.getAt(index).set('totalGross', totalGross);
				store.getAt(index).set('isErrored', 0);

				if (timecardStatus == 1) {
					store.getAt(index).set('timecardStatus', 'QUEUE');
					store.getAt(index).set('isErrored', 5);
					intheProcess = 1;
				} else if (timecardStatus == 3) {
					store.getAt(index).set('timecardStatus', 'PROCESSED');
				} else if(timecardStatus == 2) {
					store.getAt(index).set('timecardStatus', 'RUNNING');
					intheProcess = 1;
					store.getAt(index).set('isErrored', 5);
				}
				if (data[j].batchErrorCount == 1 || timecardStatus == 4) {
					store.getAt(index).set('timecardStatus', 'ERRORED');
					store.getAt(index).set('isErrored',1);
					store.getAt(index).set('paidGross', paidgross);
				}
				store.getAt(index).commit();
				me.lookupReference('timecardGrid').getView().addCls(0, 'green-row');
				if(timecardStatus == 3 || timecardStatus == 4) {
					if (data.length == 1)// Processed or Errored
						isProcessed = 1;
				}
			}
		}
		if (intheProcess == 0) {
			isProcessed = 1;
		}
		me.lookupReference('dspErrors').setValue(batchErrors);
		if (isProcessed == 1) {
			return;
		}
		setTimeout(function() {
			me.checkTimecardsProcessed(timecardHeaderId);
		}, 10000);
	},
	onimportFileBtnClick: function()
	{
		var me=this;
		var paramsObject = {
			importFileReference : me.timecardData.importFileReference
		};
		Ext.Ajax.request({
			url : "timecardController/getImportFileByBatchId",
			timeout : 360000,
			method : 'POST',
			headers : {
				"Accept" : "application/json"
			},
			jsonData : paramsObject,
			success : function(response) {
				try {
					window.open(response.responseText, '_blank');
				} catch (ex) {
					if (ex.Message) {
						Ext.Msg.alert('Error', 'Exception: ' + ex.Message);
					}
				}
			},failure: function(response) {
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				}
			}
		});
	},
	showBatchErrors: function(){
		var batchErrs='';
		if (!Ext.isEmpty(Helper._currentBatchData.batchErrors)) {
			batchErrs = '</br>' + '<span style="color:#A52A2A;" class="bw-grid-adjustment-cp">Batch Errors: </span>&nbsp;' + Helper._currentBatchData.batchErrors;
		}
	return batchErrs;
	},

	onHotBudgettBtnClick: function(btn){
		var me = this;
		if (me.checkBatchSelectedOrNot()) {
			var batchId = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getSelectedRecord().get('batchId');
			var paramsObject = {
				batchId : batchId,
				invoiceGroupId :  '',
				invoiceNumber : '',
				isTcRequest : 1

			};
			me.sendAjaxRequestForHotBudget('preInvoiceAuditController/hotBudgetReport', paramsObject);
		}
	},

	sendAjaxRequestForHotBudget : function(serviceUrl, paramsObject) {
		var params = "?batchId=" + paramsObject.batchId
			+ "&invoiceGroupId=" + paramsObject.invoiceGroupId
			+ "&invoiceNumber=" + paramsObject.invoiceNumber
			+ "&isTcRequest=" + paramsObject.isTcRequest;
		window.open(serviceUrl +params , "_blank");
		return;
	}

});
