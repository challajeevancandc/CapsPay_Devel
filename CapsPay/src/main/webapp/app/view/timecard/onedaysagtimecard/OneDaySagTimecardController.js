/*
 * Crew Timecard  viewController
 * @author kshahu
 * */

Ext.define('CapsPay.view.timecard.onedaysagtimecard.OneDaySagTimecardController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.onedaysagtimecard-viewctrl',
	requires : ['Ext.data.Store', 'CapsPay.view.timecard.expense.Expense', 'CapsPay.view.timecard.RulesWindow', 'CapsPay.view.timecard.deduction.Deduction', 'CapsPay.view.timecard.fringe.Fringe', 'CapsPay.model.timecard.OneDaySagTimecard', 'CapsPay.view.timecard.ClientValidationWindow'],

	timecardController : null,
	sagTimecardData : null,
	isNonUnion : 0,
	timecardHeaderId : null,
	timecardType : null,
	prevTimecardType : null,
	expenseList : [],
	tempDeductionList : [],
	requestType : null,

	initViewModel : function(viewModel) {
		var me = this;
		me.lookupReference('oneDaySagVoucherForm').disable();
	},

	loadSagOrExtraExistingTimecard : function(timecardHeaderId, timecardType, request) {
		var me = this;
		/* hide the emplyee search panel if it is existing timecard */
		me.lookupReference('employeeDetailPanel').hide();
		me.lookupReference('oneDaySagVoucherForm').enable();
		me.timecardHeaderId = timecardHeaderId;
		var storeObject = Helper.getStoreObject('oneDaySagTimecardController/getTimecardHeaderDetail', 'CapsPay.model.timecard.OneDaySagTimecard', {
			'timecardHeaderId' : timecardHeaderId,
			'timecardType' : timecardType
		}, false);
		storeObject.load(function(records, operation, success) {
			if (success) {
				// Ext.MessageBox.hide();
				// var sagTimecardDetail = Ext.decode(operation._response.responseText);
				var sagTimecardDetail = records[0].data;
				if (sagTimecardDetail != undefined) {
					me.sagTimecardData = sagTimecardDetail;
					// load sag/extra timecard
					me.loadTimecard(sagTimecardDetail, request);
				}
			}
		});
	},

	getSagTimecardDefaultsSettingBySsn : function(selectedRecord) {
		var me = this;
		try {
			Helper.showProgressWin('Loading...', 'Please wait...');
			var eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
			var extraParams = {
				'eorId' : eorId.getValue(),
				'clientId' : Helper.getCurrentClientData().clientId,
				'projectId' : Helper.getCurrentProjectData().projectId,
				'batchId' : Helper.getBatchId(),
				'ssn' : selectedRecord.get('ssn'),
				'eorEmployeeId' : selectedRecord.get('eorEmployeeId'),
				'timecardHeaderId' : null,
				'timecardType' : Helper.getTimecardType()
			};
			var storeObject = Helper.getStoreObject("oneDaySagTimecardController/getTimecardDefaultsSettingBySsn", 'CapsPay.model.timecard.OneDaySagTimecard', extraParams, false);
			storeObject.load(function(records, operation, success) {
				if (success) {
					// Ext.MessageBox.hide();
					if (operation._response.responseText != "") {
						me.lookupReference('oneDaySagVoucherForm').enable();
						/* var sagTimecardData = Ext.decode(operation._response.responseText); */
						var sagTimecardData = records[0].data;
						me.sagTimecardData = sagTimecardData;
						// load crew timecard
						me.loadTimecard(sagTimecardData, 'Read');
					}

				}
			});
		} catch (e) {
			Ext.MessageBox.hide();
			Ext.log.error(me.$className + ': Unhandled Exception: ', e.description || e.message);
			throw e;
		}
	},

	onInputNextTimecardBtnClick : function() {
		var me = this;
		me.lookupReference('employeeDetailPanel').show();
		me.lookupReference('oneDaySagVoucherForm').disable();
		me.lookupReference('oneDaySagVoucherForm').reset();
		me.lookupReference('textIdReference').setValue(null);
		me.lookupReference('totalsGrid').getStore().removeAll();
	},
	
	onRetainTimesForNextTimecardBtnClick : function() {
		var me = this;
		me.lookupReference('employeeDetailPanel').show();
		me.lookupReference('oneDaySagVoucherForm').disable();
		me.timecardHeaderId = null;
		me.lookupReference('employeeInformationForm').reset();
		me.lookupReference('totalsGrid').getStore().removeAll();
		me.lookupReference('txtNotes').setValue('');
		me.lookupReference('textIdReference').setValue(null);
		me.lookupReference('txtEstimatedGross').setValue(0);
		me.requestType = "CopyTimesNewEmployee";
	},
	
	onDuplicateEmployeeToFollowingdayBtnClick : function(btn) {
		var me = this;
		me.timecardHeaderId = null;
		me.lookupReference('timecardHeaderId').setValue(null);
		me.lookupReference('textIdReference').setValue(null);
		me.requestType = "NewTimesSameEmployee";
		// Increment Start Date by 1 Day
		me.lookupReference('startOfWeekField').getRawValue();
		var startDate = Ext.Date.parse(me.lookupReference('startOfWeekField').getRawValue(), 'm/d/Y');
		startDate = Ext.Date.add(startDate, Ext.Date.DAY, 1);
		var workLocation = me.lookupReference('workLocationField').getValue();
		me.lookupReference('dayInformationForm').reset();
		me.lookupReference('totalsGrid').getStore().removeAll();
		me.lookupReference('startOfWeekField').setValue(startDate);
		me.lookupReference('workLocationField').setValue(workLocation);
	},
	
	onDuplicateEmployeeAndTimesToFollowingdayBtnClick : function(btn) {
		var me = this;
		me.timecardHeaderId = null;
		me.lookupReference('timecardHeaderId').setValue(null);
		me.lookupReference('textIdReference').setValue(null);
		me.requestType = "CopyTimesSameEmployee";
		// Increment Start Date by 1 Day
		me.lookupReference('startOfWeekField').getRawValue();
		var startDate = Ext.Date.parse(me.lookupReference('startOfWeekField').getRawValue(), 'm/d/Y');
		startDate = Ext.Date.add(startDate, Ext.Date.DAY, 1);
		var workLocation = me.lookupReference('workLocationField').getValue();
		me.lookupReference('totalsGrid').getStore().removeAll();
		me.lookupReference('startOfWeekField').setValue(startDate);
//		me.lookupReference('workLocationField').setValue(workLocation);
		me.lookupReference('txtNotes').setValue('');
		me.lookupReference('txtEstimatedGross').setValue(0);
	},
	
	onSaveOnlyBtnClick : function() {

	},

	onComputeAndSaveClick : function(btn) {
		// write code here to save the crew timecard
		var me = this;
		try {
			var headerBatchCombo = Ext.ComponentQuery.query('#headerBatchComboItemId')[0];
			if (me.isValidContent()) {
				var oneDaySagInformationForm = me.lookupReference('oneDaySagVoucherForm');
				var oneDaySagHeaderDto = oneDaySagInformationForm.getValues();

				oneDaySagHeaderDto.ssn = me.lookupReference('ssnField').getValue();
				oneDaySagHeaderDto.lastName = me.lookupReference('lastNameField').getValue();
				oneDaySagHeaderDto.firstName = me.lookupReference('firstNameField').getValue();
				oneDaySagHeaderDto.projectName = me.lookupReference('projectNameField').getValue();
				oneDaySagHeaderDto.basicWageRate = me.lookupReference('basicWageRateField').getValue();

				// Client info
				oneDaySagHeaderDto.clientId = Helper.getClientId();
				oneDaySagHeaderDto.clientType = Helper.getClientType();
				// Project Info
				oneDaySagHeaderDto.projectId = Helper.getProjectId();
				// Batch information
				if (headerBatchCombo.getRawValue().trim() != '') {
					var batchRecord = headerBatchCombo.getSelectedRecord();
					oneDaySagHeaderDto.batchId = batchRecord.get('batchId');
					oneDaySagHeaderDto.batchStatus = batchRecord.get('batchStatus');
					oneDaySagHeaderDto.batchType = Helper.getBatchType();
				}

				// projectLocation Info
				if (me.lookupReference('workLocationField').getValue().trim() != "") {
					oneDaySagHeaderDto.projectLocationId = me.sagTimecardData.projectLocationId;
					oneDaySagHeaderDto.locationId = me.sagTimecardData.locationId;
					oneDaySagHeaderDto.workLocation = me.sagTimecardData.workLocation;
					oneDaySagHeaderDto.workState = me.sagTimecardData.workState;
					// oneDaySagHeaderDto.geocode = locationRecord.get('geocode');
				}

				// Union Local info
				if (me.lookupReference('unionLocalCombo').getRawValue().trim() != "") {
					var unionRecord = me.lookupReference('unionLocalCombo').getSelectedRecord();
					if (unionRecord != null) {
						oneDaySagHeaderDto.unionLocalId = unionRecord.get('unionLocalId');
						oneDaySagHeaderDto.unionId = unionRecord.get('unionId');
					}
				}

				// timecard type
				if (me.timecardType != null) {
					oneDaySagHeaderDto.timecardType = me.timecardType;
					oneDaySagHeaderDto.timecardTypeId = me.getTimecardTypeId(me.timecardType);
					oneDaySagHeaderDto.prevTimecardType = me.prevTimecardType;
					oneDaySagHeaderDto.prevTimecardTypeId = me.getTimecardTypeId(me.prevTimecardType);
				} else {
					oneDaySagHeaderDto.timecardTypeId = 1;
					oneDaySagHeaderDto.timecardType = '1DSAG';
				}
				if (me.lookupReference('workStatusCombo').getSelectedRecord() != null) {
					oneDaySagHeaderDto.workStatus = me.lookupReference('workStatusCombo').getSelectedRecord().get('workStatus');
				} else {
					oneDaySagHeaderDto.workStatus = '';
				}
				oneDaySagHeaderDto.updateUser = Helper.getLoginUserId();
				oneDaySagHeaderDto.startOfWeek = Ext.Date.format(new Date(oneDaySagHeaderDto.startOfWeek), 'Y-m-d');
				oneDaySagHeaderDto.rateUnit = 'D';

				// send Expense list if TC computing first time
				if (me.expenseList.length > 0) {
					for (var i = 0; i < me.expenseList.length; i++ ) {
						me.expenseList[i].timecardExpenseId = 0;
						delete me.expenseList[i].id;
					}
					oneDaySagHeaderDto.expenseList = me.expenseList;
				}

				// send Deduction list if TC computing first time
				if (me.tempDeductionList.length > 0) {
					for (var i = 0; i < me.tempDeductionList.length; i++ ) {
						me.tempDeductionList[i].timecardDeductionId = 0;
						me.tempDeductionList[i].timecardHeaderId = 0;
						me.tempDeductionList[i].updateDatetime = null;
						delete me.tempDeductionList[i].id;
					}
					oneDaySagHeaderDto.deductions = me.tempDeductionList;
				}

				me.saveOneDaySagTimecard(oneDaySagHeaderDto, 'oneDaySagTimecardController/saveOrUpdateOneDaySagTimecard');
			}

		} catch (e) {
			Ext.log.error(me.$className + ': Unhandled Exception: ', e.description || e.message);
			throw e;
		}
	},

	saveOneDaySagTimecard : function(oneDaySagHeaderDto, url) {
		// write code here to save crewtimecard
		var me = this;
		Helper.showProgressWin('Computing...', 'Please wait...');
		Ext.Ajax.request({
			url : url,
			timeout : 460000, // 120 seconds
			method : 'POST',
			jsonData : oneDaySagHeaderDto,
			success : function(response) {
				try {
					var responseObj = Ext.decode(response.responseText);
					var errorList = [];
					me.requestType = null;
					me.errorList = null;
					var isMsgBoxHidden = false;
					if (responseObj.messageList != "" && responseObj.messageList != null) {
						Ext.MessageBox.hide();
						isMsgBoxHidden = true;
						for (var i = 0; i < responseObj.messageList.length; i++ ) {
							errorList.push(responseObj.messageList[i].message);
						}
						me.errorList = errorList;
						me.showErrors(errorList);
					}
					if (responseObj.fringeStatus != undefined && responseObj.fringeStatus == 'fringeError') {
						Ext.MessageBox.hide();
						var fringeErrorWindow = Ext.create('CapsPay.view.timecard.fringe.FringeErrorWindow');
						var fringeErrorViewController = fringeErrorWindow.getController();

						var fringeErrorStore = fringeErrorViewController.getStore('fringeErrorList');
						fringeErrorStore.getProxy().setExtraParams({
							'timecardHeaderId' : responseObj.timecardHeaderId
						});
						fringeErrorStore.load();
					}
					if (responseObj.isSuccess == 1) {
						// set compute flag to auto refresh timecard screen
						Helper.setComputeFlag(true);
						me.sagTimecardData = responseObj;
						me.expenseList = [];
						me.tempDeductionList = [];
						// load crew timecard
						// me.loadTimecard(responseObj, "Read");
						me.loadSagOrExtraExistingTimecard(responseObj.timecardHeaderId, responseObj.timecardType, 'Read');
					} else {
						if (isMsgBoxHidden == false) {
							Ext.MessageBox.hide();
							Ext.Msg.alert('Error', 'Error in saving timecards. Please contact capspay support!');
						}
					}
				} catch (ex) {
					// set compute flag to auto refresh timecard screen
					Helper.setComputeFlag(false);
					// Hide the progress bar upon success of operation
					Ext.MessageBox.hide();
					Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
				}
			},
			failure : function(response) {
				// set compute flag to auto refresh timecard screen
				Helper.setComputeFlag(false);
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				} else {
					Ext.Msg.alert('Whoops', 'Something wrong happened!');
				}
			}
		});

	},

	showErrors : function(errorList) {
		var errorWindow = Ext.create('CapsPay.view.timecard.ClientValidationWindow');
		var errorTextAreaField = Ext.ComponentQuery.query('#clientValidationWindowId', errorWindow)[0];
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

	/*
	 * returns true if the passed status is 'Open'
	 */

	isOpen : function() {
		var me = this;
		var headerBatchCombo = Ext.ComponentQuery.query('#headerBatchComboItemId')[0];
		var batchInformation = null;
		if (headerBatchCombo != undefined) {
			batchInformation = headerBatchCombo.getSelectedRecord();
		}
		if ((Permission.isUserAuthorized("PcWorkBatch", null) ? "1" : "0") == "0") {
			return false;
		}

		var isOpen = false;
		var status = "";
		var isNegativeAdjustment = false;
		var isEtcBatch = false;
		if (me.sagTimecardData != null) {
			status = batchInformation.get('batchStatus');
			isNegativeAdjustment = me.sagTimecardData.isNegativeAdjustment;
			isEtcBatch = batchInformation.get('isEtcBatch') == 1 ? true : false;
		} else {
			status = me.sagTimecardData.batchStatus;
			// If the pay amount for the hourcard gross is negative
			isNegativeAdjustment = me.sagTimecardData.isNegativeAdjustment == 1 ? true : false;
		}

		if ((status != '') && status.length > 0 && (("open".startsWith(status.toLowerCase())) || (!Helper.isClientUser() && ((isEtcBatch == false && status.toLowerCase() == 'submitted') || status.toLowerCase() == 'inreview'))) && (!isNegativeAdjustment)) {
			isOpen = true;
		}
		return isOpen;
	},

	onLookUpBtnClick : function(btn) {
		var me = this;
		me.loadEorEmployeeList();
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
		var searchType = "SSN";
		var params = {
			'eorId' : eorId,
			'searchType' : searchType,
			'searchBy' : ''
		};
		if (searchType == "SSN") {
			var ssn = me.lookupReference('txtSSN').getValue();
			ssn = ssn.replace(/-/g, "");
			var regExp = /^\d{9}$/;
			if (!regExp.test(ssn)) {
				Helper.showMessage('Invalid Search', "Search must be a valid SSN with 9 digits.", null, Ext.MessageBox.INFO);
				me.lookupReference('txtSSN').focus();
				return;
			}
			params.searchBy = ssn;
			me.getEorEmployeeList(params, ssn);
		}
	},
	getEorEmployeeList : function(params, ssn) {
		var me = this;
		var eorEmployeeSearchList = me.getStore('eorEmpolyeeSearchList');
		eorEmployeeSearchList.getProxy().setExtraParams(params);
		eorEmployeeSearchList.load(function(records, operation, success) {
			if (success) {
				Ext.MessageBox.hide();
				if (eorEmployeeSearchList.getCount() == 0) {
					Helper.showMessage('No Employee', 'No Employee with this SSN ' + ssn + '.', null, Ext.MessageBox.ERROR);
					me.lookupReference('txtSSN').focus();
				} else if (eorEmployeeSearchList.getCount() == 1) {
					var selectedRecord = eorEmployeeSearchList.getAt(0);
					// populate the defaults for this employee
					me.getSagTimecardDefaultsSettingBySsn(selectedRecord);
				}
			}

		});
	},

	loadTimecard : function(sagTimecardData, request) {
		var me = this;/*
						 * //enable fields and button me.enableDisableFields(false);
						 */
		// load header detail
		me.loadDependentCombo(sagTimecardData, request);
		me.showTotals();
		// me.loadDetail(sagTimecardData, request);

	},

	loadDetail : function(sagTimecardData, request) {
		var me = this;
		Ext.MessageBox.hide();
		// to clear expense list
		me.expenseList = [];
		// to clear deduction list
		me.tempDeductionList = [];
		if (me.isOpen()) {
			me.lookupReference('saveOnlyButton').enable();
			me.lookupReference('computeAndSaveButton').enable();
			me.lookupReference('inputNextTimecardButton').enable();
			me.lookupReference('retainTimesForNextTimecardButton').enable();
			if (sagTimecardData.timecardHeaderId != null && sagTimecardData.timecardHeaderId > 0) {
				me.lookupReference('duplicateEmployeeToFollowingdayButton').enable();
				me.lookupReference('duplicateEmployeeAndTimesToFollowingday').enable();
			} else {
				me.lookupReference('duplicateEmployeeToFollowingdayButton').disable();
				me.lookupReference('duplicateEmployeeAndTimesToFollowingday').disable();
			}
		} else {
			// Don't allow any changes if Batch not in "Open" Status
			me.lookupReference('saveOnlyButton').disable();
			me.lookupReference('computeAndSaveButton').disable();
			me.lookupReference('duplicateEmployeeToFollowingdayButton').disable();
			me.lookupReference('duplicateEmployeeAndTimesToFollowingday').disable();
			me.lookupReference('inputNextTimecardButton').disable();
			me.lookupReference('retainTimesForNextTimecardButton').disable();
		}

		if (sagTimecardData.timecardHeaderId > 0) {
			me.lookupReference('reimbersementButton').enable();
			me.lookupReference('fringesButton').enable();
		}
		if (Helper.getCurrentClientData().isForceNoFringeCalc == 1) {
			me.lookupReference('fringesButton').disable();
		}
		// setting timecard type
		me.timecardType = sagTimecardData.timecardType;
		me.prevTimecardType = sagTimecardData.prevTimecardType;
		// end of timecard type
		// load combos
		/* me.loadCombos(sagTimecardData); */
		// load form
		var oneDaySagRecord = Ext.create('Ext.data.Model');
		Ext.apply(oneDaySagRecord.data, sagTimecardData);
		if (me.requestType == 'CopyTimesNewEmployee') {
			me.lookupReference('employeeInformationForm').loadRecord(oneDaySagRecord);
		} else {
			me.lookupReference('oneDaySagVoucherForm').loadRecord(oneDaySagRecord);
		}
		// load detail
		me.lookupReference('workLocationField').setValue(Ext.util.Format.ellipsis(oneDaySagRecord.get('workLocation'), 30));
		var unionLocalStore = me.getStore('unionLocalComboList');
		var unionLocalRecord = unionLocalStore.findRecord('unionId', oneDaySagRecord.get('unionId'));
		if (unionLocalRecord != null) {
			if (unionLocalRecord.get('isNonUnion') == 1) {
				me.isNonUnion = 1;
				me.lookupReference('dailyPayField').setFieldLabel('Hourly Pay');
				me.lookupReference('guaranteeHoursField').hide();
				me.lookupReference('holidayField').hide();
			}
		} else {
			me.isNonUnion = 0;
			me.lookupReference('unionLocalCombo').setValue('');
			me.lookupReference('dailyPayField').setFieldLabel('Daily Pay');
			me.lookupReference('guaranteeHoursField').show();
		}
		if (oneDaySagRecord.get('clientType').toUpperCase() == "COMMERCIAL") {
			me.lookupReference('photoDoubleField').show();
			me.lookupReference('foreignUseField').show();
			me.lookupReference('additionalSpotField').show();
			me.lookupReference('integrationFeeField').show();
		} else {
			me.lookupReference('photoDoubleField').hide();
			me.lookupReference('foreignUseField').hide();
			me.lookupReference('additionalSpotField').hide();
			me.lookupReference('integrationFeeField').hide();
		}

	},

	showTotals : function() {
		var me = this;
		try {
			if (me.sagTimecardData.totalList != undefined) {
				if (me.sagTimecardData.totalList.length > 0) {
					var sagTimecardTotal = me.sagTimecardData.totalList;
					var totalsStore = me.lookupReference('totalsGrid').getStore();
					totalsStore.removeAll();
					for (var i = 0; i < sagTimecardTotal.length; i++ ) {
						if (sagTimecardTotal[i].valueField != null) {
							totalsStore.add({
								'keyField' : sagTimecardTotal[i].keyField,
								'valueField' : sagTimecardTotal[i].valueField,
								'account' : sagTimecardTotal[i].account
							});
						}
					}
				}
			}
		} catch (e) {
			Ext.log.error(me.$className + ': Unhandled Exception: ', e.description || e.message);
			throw e;
		}
	},

	getTimecardTypeId : function(timecardType) {
		var timecardTypeId = null;
		if (timecardType == "CREW" || timecardType == "C") {
			timecardTypeId = 3;
		} else if (timecardType == "VENUE") {
			timecardTypeId = 6;
		} else if (timecardType == "CREW2" || timecardType == "C2") {
			timecardTypeId = 4;
		} else if (timecardType == "7DSAG" || timecardType == "7S") {
			timecardTypeId = 2;
		} else if (timecardType == "1DSAG" || timecardType == "1S") {
			timecardTypeId = 1;
		} else if (timecardType == "HRC") {
			timecardTypeId = 5;
		}
		return timecardTypeId;
	},

	loadCombos : function(sagTimecardData) {
		var me = this;
		// load union local Combos
		if (sagTimecardData.unionLocalList.length > 0) {
			me.lookupReference('unionLocalCombo').getStore().loadData(sagTimecardData.unionLocalList);
		}
		// load occupation Combos
		if (sagTimecardData.workStatusList.length > 0) {
			me.lookupReference('workStatusCombo').getStore().loadData(sagTimecardData.workStatusList);
		}
		// load work status Combos
		if (sagTimecardData.occupationList.length > 0) {
			me.lookupReference('jobTitleCombo').getStore().loadData(sagTimecardData.occupationList);
		}
	},

	onUnionLocalSelect : function(combo, record) {
		var me = this;
		if (record.get('isNonUnion') == 1) {
			me.isNonUnion = 1;
			me.lookupReference('dailyPayField').setFieldLabel('Hourly Pay');
			me.lookupReference('guaranteeHoursField').hide();
		} else {
			me.isNonUnion = 0;
			me.lookupReference('dailyPayField').setFieldLabel('Daily Pay');
			me.lookupReference('guaranteeHoursField').show();
		}

		// load job Titles
		me.loadJobTitles(me.sagTimecardData.locationId, record.get('unionId'));

	},

	loadDependentCombo : function(sagTimecardData, request) {
		var me = this;
		try {
			if (sagTimecardData.locationId != null) {
				var unionLocalStore = me.getStore('unionLocalComboList');
				unionLocalStore.getProxy().setExtraParams({
					'clientId' : Helper.getClientId(),
					'projectId' : Helper.getProjectId(),
					'locationId' : sagTimecardData.locationId != null ? sagTimecardData.locationId : 0, // batch location id,
					'contractType' : Helper.getCurrentProjectData().contractType, // based upon batch,
					'isHRCSchedules' : 0
				});
				unionLocalStore.load(function(records, operation, success) {
					if (success) {
						if (sagTimecardData.unionId != null) {
							// load work status
							me.loadWorkStatus(sagTimecardData.unionId);

							var jobTitleStore = me.getStore('jobTitleComboList');
							jobTitleStore.getProxy().setExtraParams({
								'clientId' : Helper.getClientId(),
								'projectId' : Helper.getProjectId(),
								'locationId' : sagTimecardData.locationId, // batch location id,
								'contractType' : Helper.getCurrentProjectData().contractType, // based upon batch,
								'unionId' : sagTimecardData.unionId,// get union id based upon
								'isHRCSchedules' : 0
							});
							jobTitleStore.load(function(records, operation, success) {
								if (success) {
									// this line is used to set the Job title if schedule occupation is does not match
									var jobTitleExists = jobTitleStore.findRecord('occupationCode', sagTimecardData.occupationCode);
									if (jobTitleExists == null) {
										var jobTitleExists = jobTitleStore.findRecord('description', sagTimecardData.jobTitle);
										if (jobTitleExists != null) {
											sagTimecardData.occupationCode = jobTitleExists.get('occupationCode');
										} else {
											var jobTitleExists = jobTitleStore.findRecord('occupationCode', sagTimecardData.occupationCode);
											if (jobTitleExists != null) {
												sagTimecardData.occupationCode = jobTitleExists.get('occupationCode');
											}
										}
									}

									me.loadDetail(sagTimecardData, request);

								}
							});

						} else {
							// load work status
							me.loadWorkStatus(sagTimecardData.unionId);
							me.loadDetail(sagTimecardData, request);
						}
					}
				});
			} else {
				// load work status
				me.loadWorkStatus(sagTimecardData.unionId);
				me.loadDetail(sagTimecardData, request);
			}
		} catch (e) {
			Ext.log.error(me.$className + ': Unhandled Exception: ', e.description || e.message);
			throw e;
		}
	},

	loadUnionLocals : function(locationId) {
		var me = this;
		if (me.lookupReference('unionLocalCombo')) {
			me.lookupReference('unionLocalCombo').reset();
		}
		if (me.lookupReference('jobTitleCombo')) {
			me.lookupReference('jobTitleCombo').reset();
		}
		var unionLocalStore = me.getStore('unionLocalComboList');
		unionLocalStore.getProxy().setExtraParams({
			'clientId' : Helper.getClientId(),
			'projectId' : Helper.getProjectId(),
			'locationId' : locationId, // batch location id,
			'contractType' : Helper.getCurrentProjectData().contractType, // based upon batch,
			'isHRCSchedules' : 0
		});
		unionLocalStore.load(function(records, operation, success) {
			if (success) {
				if (unionLocalStore.getCount() == 1) {
					var selectedRecord = unionLocalStore.getAt(0);
					var unionLocalCombo = me.lookupReference('unionLocalCombo');
					unionLocalCombo.select(selectedRecord);
					unionLocalCombo.fireEvent('select', unionLocalCombo, selectedRecord);
				}
			}
		});
	},

	loadJobTitles : function(locationId, unionId) {
		var me = this;
		if (me.lookupReference('jobTitleCombo')) {
			me.lookupReference('jobTitleCombo').reset();
		}
		var jobTitleStore = me.getStore('jobTitleComboList');
		jobTitleStore.getProxy().setExtraParams({
			'clientId' : Helper.getClientId(),
			'projectId' : Helper.getProjectId(),
			'locationId' : locationId, // batch location id,
			'contractType' : Helper.getCurrentProjectData().contractType, // based upon batch,
			'unionId' : unionId,// get union id based upon
			'isHRCSchedules' : 0
		});
		jobTitleStore.load();
	},

	loadWorkStatus : function(unionId) {
		var me = this;
		var workStatusStore = me.getStore('workStatusComboList');
		workStatusStore.getProxy().setExtraParams({
			'contractType' : Helper.getCurrentProjectData().contractType,
			'unionId' : unionId
		});
		workStatusStore.load();
	},

	onRefreshBtnClick : function(btn) {
		var me = this;
		Ext.Msg.show({
			title : 'Confirm',
			msg : 'Are you sure you want to refresh the header data? You will lose any header overrides e.g. negotiated rate.  You will not lose any data in the timesheet grid (other than Occ. related).',
			buttons : Ext.Msg.YESNO,
			icon : Ext.Msg.QUESTION,
			fn : function(btn) {
				if (btn === 'yes') {
					// Showing the progress bar
					Helper.showProgressWin('Loading...', 'Please wait...');
					if (me.timecardHeaderId != null && me.timecardType != undefined) {
						me.loadSagOrExtraExistingTimecard(me.timecardHeaderId, me.timecardType, "Refresh");
					}
				} else {
					return;
				}
			}

		});
	},

	onOverrideBtnClick : function(btn) {
		var me = this;
		var timecardHeaderId = me.sagTimecardData.timecardHeaderId;
		var timecardView = Ext.ComponentQuery.query('batch-timecard')[0];
		var timecardController = timecardView.getController();
		timecardController.closeTimecardScreenIfExists();
		// open hourcard view
		timecardController.openTimecard(timecardHeaderId, timecardHeaderId, Helper.getBatchId(), "HRC", "", 0);
		var hourcardView = Ext.ComponentQuery.query('batch-hourtimecard')[0];
		var hourcardController = hourcardView.getController();
		Helper.showProgressWin('Loading...', 'Please wait...');
		hourcardController.loadHourcardOverrideDetails(timecardHeaderId, "Open", hourcardController);
	},

	// Navigation buttons handler
	onFirstBtnClick : function(btn) {
		var me = this;
		me.getTimecardFromBatch("first");
	},
	onPrevBtnClick : function(btn) {
		var me = this;
		me.getTimecardFromBatch("prev");
	},
	onPrevFlaggedBtnClick : function(btn) {
		var me = this;
		me.getTimecardFromBatch("prevFlagged");
	},
	onNextFlaggedBtnClick : function(btn) {
		var me = this;
		me.getTimecardFromBatch("nextFlagged");
	},
	onNextBtnClick : function(btn) {
		var me = this;
		me.getTimecardFromBatch("next");
	},
	onLastBtnClick : function(btn) {
		var me = this;
		me.getTimecardFromBatch("last");
	},

	getTimecardFromBatch : function(type) {
		var me = this;
		try {
			// load crewtimecard from timecard List screen
			var timecardsView = Ext.ComponentQuery.query('batch-timecard')[0];
			var timecardController = timecardsView.getController();
			var timecardsGrid = timecardController.lookupReference('timecardGrid');
			var timecardListStore = timecardsGrid.getStore();
			var selectedTimecard = me.sagTimecardData.timecardHeaderId != null ? timecardListStore.findRecord('timecardHeaderId', me.sagTimecardData.timecardHeaderId) : timecardsGrid.getSelection()[0];
			// create store for filters hourcard list
			var storeDataOfCurrentPage = Ext.create('Ext.data.Store');
			Ext.apply(storeDataOfCurrentPage.data, timecardListStore.data);
			storeDataOfCurrentPage.filterBy(function(record) {
				if (type == 'prevFlagged' || type == 'nextFlagged') {
					return record.get('timecardType') == '1DSAG' && record.get('isFlagged') == 1;
				} else {
					return record.get('timecardType') == '1DSAG';
				}

			});
			if (selectedTimecard != undefined) {
				var isTimecardInCurrentPage = false;
				var recordIndex = storeDataOfCurrentPage.findExact('timecardHeaderId', selectedTimecard.get('timecardHeaderId'));
				var currentTimecard = null;
				if (type == 'next') {
					if (storeDataOfCurrentPage.getAt(recordIndex + 1) != undefined) {
						currentTimecard = storeDataOfCurrentPage.getAt(recordIndex + 1);
						me.timecardHeaderId = currentTimecard.get('timecardHeaderId');
						isTimecardInCurrentPage = true;
					}
				} else if (type == 'prev') {
					if (storeDataOfCurrentPage.getAt(recordIndex - 1) != undefined) {
						currentTimecard = storeDataOfCurrentPage.getAt(recordIndex - 1);
						me.timecardHeaderId = currentTimecard.get('timecardHeaderId');
						isTimecardInCurrentPage = true;
					}
				} else if (type == 'first') {
					isTimecardInCurrentPage = true;
					currentTimecard = storeDataOfCurrentPage.first();
					me.timecardHeaderId = currentTimecard.get('timecardHeaderId');
				} else if (type == 'last') {
					isTimecardInCurrentPage = true;
					currentTimecard = storeDataOfCurrentPage.last();
					me.timecardHeaderId = currentTimecard.get('timecardHeaderId');
				} else if (type == 'prevFlagged') {
					var flaggedRecord = storeDataOfCurrentPage.findRecord('timecardHeaderId', (currentTimecard != null ? currentTimecard.get('timecardHeaderId') : null));
					if (flaggedRecord != null) {
						if (storeDataOfCurrentPage.getAt(recordIndex - 1) != undefined) {
							currentTimecard = storeDataOfCurrentPage.getAt(recordIndex - 1);
							me.timecardHeaderId = currentTimecard.get('timecardHeaderId');
							isTimecardInCurrentPage = true;
						}
					} else {
						if (storeDataOfCurrentPage.getAt((recordIndex == -1 ? 0 : (recordIndex - 1))) != undefined) {
							currentTimecard = storeDataOfCurrentPage.getAt((recordIndex == -1 ? 0 : (recordIndex - 1)));
							me.timecardHeaderId = currentTimecard.get('timecardHeaderId');
							isTimecardInCurrentPage = true;
						}
					}
				} else if (type == 'nextFlagged') {
					var flaggedRecord = storeDataOfCurrentPage.findRecord('timecardHeaderId', (currentTimecard != null ? currentTimecard.get('timecardHeaderId') : null));
					if (flaggedRecord != null) {
						if (storeDataOfCurrentPage.getAt(recordIndex + 1) != undefined) {
							currentTimecard = storeDataOfCurrentPage.getAt(recordIndex + 1);
							me.timecardHeaderId = currentTimecard.get('timecardHeaderId');
							isTimecardInCurrentPage = true;
						}
					} else {
						if (storeDataOfCurrentPage.getAt((recordIndex == -1 ? 0 : (recordIndex + 1))) != undefined) {
							currentTimecard = storeDataOfCurrentPage.getAt((recordIndex == -1 ? 0 : (recordIndex + 1)));
							me.timecardHeaderId = currentTimecard.get('timecardHeaderId');
							isTimecardInCurrentPage = true;
						}
					}
				}
				if (!isTimecardInCurrentPage) {
					Helper.showMessage('Error', 'No more Time Cards for your request, goto next page by clicking next button in timecards screen if available.', null, Ext.MessageBox.ERROR);
					return;
				}
			} else {
				Helper.showMessage('Error', 'Please select any timecard from timecard screen.', null, Ext.MessageBox.ERROR);
				me.timecardHeaderId = null;
				return;
			}
			// load 1DSAG detail
			if (me.timecardHeaderId != null) {
				Helper.showProgressWin('Loading...', 'Please wait...');
				me.loadSagOrExtraExistingTimecard(currentTimecard.get('timecardHeaderId'), currentTimecard.get('timecardType'), 'Read');
			}
		} catch (e) {
			Ext.log.error(me.$className + ': Unhandled Exception: ', e.description || e.message);
			throw e;
		}

	},

	onFringesBtnClick : function(btn) {
		var me = this;
		if (me.sagTimecardData != null && me.sagTimecardData.timecardHeaderId != null && me.sagTimecardData.timecardHeaderId >= 0) {
			var fringeView = Ext.create('CapsPay.view.timecard.fringe.Fringe');
			fringeView.getController().timecardHeaderId = me.sagTimecardData.timecardHeaderId;
			fringeView.getController().isShowEmployeeFringes = 1;
			fringeView.getController().getFringeList(1);
		}
	},

	onDeductionsBtnClick : function(btn) {
		var me = this;
		var deductionView = null;
		deductionView = Ext.create('CapsPay.view.timecard.deduction.Deduction');
		var deductionController = deductionView.getController();
		deductionController.timecardController = me;
		deductionController.timecardHeaderId = me.sagTimecardData.timecardHeaderId;
		deductionController.batchStatus = me.sagTimecardData.batchStatus;
		deductionController.defaultDeductionDate = me.lookupReference('startOfWeekField').getValue();

		if (me.sagTimecardData.timecardHeaderId == null || me.sagTimecardData.timecardHeaderId == 0) {
			if (me.tempDeductionList.length > 0) {
				deductionController.getStore('timecardDeductionList').loadData(me.tempDeductionList);
			}
		} else if (me.sagTimecardData != null && me.sagTimecardData.timecardHeaderId != null && me.sagTimecardData.timecardHeaderId > 0) {
			deductionController.getDeductionList(me.sagTimecardData.timecardHeaderId);
			if (me.isOpen(me.sagTimecardData.batchStatus)) {
				deductionController.lookupReference('clearButton').enable();
				deductionController.lookupReference('saveButton').enable();
			} else {
				deductionController.lookupReference('clearButton').disable();
				deductionController.lookupReference('saveButton').disable();
			}
		} else {
			deductionController.lookupReference('clearButton').enable();
			deductionController.lookupReference('saveButton').enable();
		}
	},

	onReimbursementsBtnClick : function(btn) {
		var me = this;
		try {
			var expenseView = null;
			expenseView = Ext.create('CapsPay.view.timecard.expense.Expense');
			var expenseViewController = expenseView.getController();
			expenseViewController.crewTimecardController = me;
			expenseViewController.timecardHeaderId = me.sagTimecardData.timecardHeaderId;
			expenseViewController.contractId = me.sagTimecardData.contractId;
			expenseViewController.batchStatus = me.sagTimecardData.batchStatus;
			expenseViewController.defaultExpenseDate = me.lookupReference('startOfWeekField').getValue();
			expenseViewController.isOneDaySag = 1;
			// set default expense date
			expenseViewController.lookupReference('expenseDateField').setValue(expenseViewController.defaultExpenseDate);
			expenseViewController.lookupReference('locationCombo').setValue(me.sagTimecardData.projectLocationId);

			if (me.sagTimecardData.timecardHeaderId == null || me.sagTimecardData.timecardHeaderId == 0) {
				if (me.expenseList.length > 0) {
					expenseViewController.getStore('timecardExpenseList').loadData(me.expenseList);
				}
			} else if (me.sagTimecardData.timecardHeaderId > 0) {
				expenseViewController.getExpenseList(me.sagTimecardData.timecardHeaderId);
				if (me.isOpen(me.sagTimecardData.batchStatus)) {
					expenseViewController.lookupReference('clearButton').enable();
					expenseViewController.lookupReference('saveButton').enable();
				} else {
					expenseViewController.lookupReference('clearButton').disable();
					expenseViewController.lookupReference('saveButton').disable();
				}
			} else {
				expenseViewController.lookupReference('clearButton').enable();
				expenseViewController.lookupReference('saveButton').enable();
			}

		} catch (e) {
			Ext.log.error(me.$className + ': Unhandled Exception: ', e.description || e.message);
			throw e;
		}

	},

	/*
	 * getLastWorkedDate : function() { var me = this; try { var gridDate = ''; var timecardDayList = me.lookupReference('crewTimecardGrid').getStore(); for(var i = 0 ; i < timecardDayList.getCount(); i++) { var timecardDayRecord = timecardDayList.getAt(i);
	 * if((timecardDayRecord.get('workStatusDescription') != null && timecardDayRecord.get('workStatusDescription').length > 0) ||( timecardDayRecord.get('timeOut') != null && timecardDayRecord.get('timeOut') != "" && me.getFloatValue(timecardDayRecord.get('timeOut')) != 0)) { gridDate =
	 * timecardDayRecord.get('gridDate'); } } return gridDate; } catch (e) { Ext.log.error(me.$className + ': Unhandled Exception: ', e.description || e.message); throw e; }
	 *  },
	 */

	onRulesBtnClick : function(btn) {
		var me = this;
		me.showRules();
	},
	
	showRules : function() {
		var me = this;
		try {
			var rulesWindow = Ext.create('CapsPay.view.timecard.RulesWindow');
			if (me.sagTimecardData != null && me.sagTimecardData.timecardHeaderId != null && me.sagTimecardData.timecardHeaderId > 0) {
				var rulesGrid = Ext.ComponentQuery.query('#rulesGrid', rulesWindow)[0];
				var rulesStore = rulesGrid.getStore();
				rulesStore.removeAll();

				if (me.sagTimecardData.contractName != null && !Ext.isEmpty(me.sagTimecardData.contractName)) {
					rulesStore.add({
						'ruleName' : 'Contract - ' + me.sagTimecardData.contractName + ", Schedule - " + me.sagTimecardData.scheduleCode
					});
				} else {
					rulesStore.add({
						'ruleName' : 'Contract - None'
					});
				}

				var timecardDayList = me.sagTimecardData.timecardDayList;
				if (timecardDayList != null && timecardDayList.length > 0) {
					timecardDayList.forEach(function(record) {
						if (record.cdRuleName != null && !Ext.isEmpty(record.cdRuleName) && record.cdRuleName.toUpperCase() != 'NONE') {
							rulesStore.add({
								'ruleName' : Ext.util.Format.date(record.gridDate, 'm-d') + ' - CD Rule - ' + record.cdRuleName
							});
						}
						if (record.otRuleName != null && !Ext.isEmpty(record.otRuleName) && record.otRuleName.toUpperCase() != 'NONE') {
							var dayCode = record.gridDayNumber;
							if (record.isHoliday) {
								dayCode = 'H';
							}
							rulesStore.add({
								'ruleName' : Ext.util.Format.date(record.gridDate, 'm-d') + '(' + dayCode + ') - OT Rule - ' + record.otRuleName
							});
						}
						if (record.mpRuleName != null && !Ext.isEmpty(record.mpRuleName)) {
							rulesStore.add({
								'ruleName' : Ext.util.Format.date(record.gridDate, 'm-d') + ' - MP Rule - ' + record.mpRuleName
							});
						}
						if (record.npRuleName != null && !Ext.isEmpty(record.npRuleName)) {
							rulesStore.add({
								'ruleName' : Ext.util.Format.date(record.gridDate, 'm-d') + ' - NP Rule - ' + record.npRuleName
							});
						}
						if (record.rvRuleName != null && !Ext.isEmpty(record.rvRuleName) && record.rvRuleName.toUpperCase() != 'NONE' && record.rvRuleName.toUpperCase() != 'N/A') {
							rulesStore.add({
								'ruleName' : Ext.util.Format.date(record.gridDate, 'm-d') + ' - RV Rule - ' + record.rvRuleName
							});
						}
						if (record.codRuleName != null && !Ext.isEmpty(record.codRuleName) && record.codRuleName.toUpperCase() != 'NONE' && record.codRuleName.toUpperCase() != 'N/A') {
							rulesStore.add({
								'ruleName' : Ext.util.Format.date(record.gridDate, 'm-d') + ' - COD Rule - ' + record.codRuleName
							});
						}

					});
				}
			}
		} catch (e) {
			Ext.log.error(me.$className + ': Unhandled Exception: ', e.description || e.message);
			throw e;
		}
	},

	isValidContent : function() {
		var me = this;
		if (me.lookupReference('startOfWeekField').getRawValue().length < 1) {
			Helper.showMessage('Error', "You must enter a work date", null, Ext.MessageBox.ERROR);
			me.lookupReference('startOfWeekField').focus();
			return false;
		}
		if (me.lookupReference('unionLocalCombo').getRawValue().length < 1) {
			Helper.showMessage('Error', "You must select a Local Union", null, Ext.MessageBox.ERROR);
			me.lookupReference('unionLocalCombo').focus();
			return false;
		}
		if (Ext.isEmpty(me.lookupReference('jobTitleCombo').getRawValue()) || me.lookupReference('jobTitleCombo').getRawValue().length < 2) {
			Helper.showMessage('Error', "You must select a Job Title", null, Ext.MessageBox.ERROR);
			me.lookupReference('jobTitleCombo').focus();
			return false;
		}
		if (me.lookupReference('dailyPayField').getRawValue().length < 1) {
			Helper.showMessage('Error', "You must enter the daily pay rate", null, Ext.MessageBox.ERROR);
			me.lookupReference('dailyPayField').focus();
			return false;
		}
		if (me.isNonUnion == 0 && me.getFloatValue(me.lookupReference('guaranteeHoursField').getValue()) <= 0) {
			Helper.showMessage('Error', "You must enter the guaranteed hours", null, Ext.MessageBox.ERROR);
			me.lookupReference('guaranteeHoursField').focus();
			return false;
		}

		var workStatusRecord = me.lookupReference('workStatusCombo').getSelectedRecord();
		if (workStatusRecord != null) {
			if (me.lookupReference('workStartingTimeField').getRawValue().length < 1) {
				Helper.showMessage("Error", "You must enter a starting time", null, Ext.MessageBox.ERROR);
				me.lookupReference('workStartingTimeField').focus();
				return false;
			}
			if (me.lookupReference('workEndTimeField').getRawValue().length < 1) {
				Helper.showMessage("Error", "You must enter a dismissal time", null, Ext.MessageBox.ERROR);
				me.lookupReference('workEndTimeField').focus();
				return false;
			}
			if (me.getFloatValue(me.lookupReference('workEndTimeField').getValue()) == 0 && me.getFloatValue(me.lookupReference('workStartingTimeField').getValue()) == 0) {

			} else if (me.getFloatValue(me.lookupReference('workEndTimeField').getValue()) <= me.getFloatValue(me.lookupReference('workStartingTimeField').getValue())) {
				Helper.showMessage("Error", "The dismissal time must be after the starting time", null, Ext.MessageBox.ERROR);
				me.lookupReference('workStartingTimeField').focus();
				return false;
			}
		}
		if (workStatusRecord != null) {
			if ("Work" == workStatusRecord.get('workStatus') || "HOA" == workStatusRecord.get('workStatus')) {
				if (me.lookupReference('workStartingTimeField').getRawValue().length < 1) {
					Helper.showMessage("Error", "You must enter a starting time", null, Ext.MessageBox.ERROR);
					me.lookupReference('workStartingTimeField').focus();
					return false;
				}
				if (me.lookupReference('workEndTimeField').getRawValue().length < 1) {
					Helper.showMessage("Error", "You must enter a dismissal time", null, Ext.MessageBox.ERROR);
					me.lookupReference('workEndTimeField').focus();
					return false;
				}
				if (me.getFloatValue(me.lookupReference('workEndTimeField').getValue()) <= me.getFloatValue(me.lookupReference('workStartingTimeField').getValue())) {
					Helper.showMessage("Error", "The dismissal time must be after the starting time", null, Ext.MessageBox.ERROR);
					me.lookupReference('workStartingTimeField').focus();
					return false;
				}
			}

			if ("HOL" == workStatusRecord.get('workStatus') || "HOLNOPAY" == workStatusRecord.get('workStatus') || "HOLPAY" == workStatusRecord.get('workStatus')) {
				if (!me.lookupReference('holidayField').getValue()) {
					Helper.showMessage("Error", "You can only use Work Status " + workStatusRecord.get('workStatusDescription') + " on Holidays", null, Ext.MessageBox.ERROR);
					me.lookupReference('workStatusCombo').focus();
					return false;
				}
			}

			if ("HOL" == workStatusRecord.get('workStatus') || "HOLNOPAY" == workStatusRecord.get('workStatus') || "HOLPAY" == workStatusRecord.get('workStatus')) {
				if (me.getFloatValue(me.lookupReference('workStartingTimeField').getValue()) > 0 || me.getFloatValue(me.lookupReference('travelStartBeforeWorkField').getValue()) > 0 || me.getFloatValue(me.lookupReference('travelFinishBeforeWorkField').getValue()) > 0
						|| me.getFloatValue(me.lookupReference('travelStartAfterWorkField').getValue()) > 0 || me.getFloatValue(me.lookupReference('travelFinishAfterWorkField').getValue()) > 0 || me.getFloatValue(me.lookupReference('ndbStartField').getValue()) > 0
						|| me.getFloatValue(me.lookupReference('ndbEndField').getValue()) > 0 || me.getFloatValue(me.lookupReference('meal1StartField').getValue()) > 0 || me.getFloatValue(me.lookupReference('meal1FinishField').getValue()) > 0
						|| me.getFloatValue(me.lookupReference('meal2StartField').getValue()) > 0 || me.getFloatValue(me.lookupReference('meal2FinishField').getValue()) > 0 || me.getFloatValue(me.lookupReference('workEndTimeField').getValue()) > 0) {
					Helper.showMessage("Error", "You must not enter any times for unworked holidays", null, Ext.MessageBox.ERROR);
					me.lookupReference('workStartingTimeField').focus();
					return false;
				}
			}

		}

		if (me.lookupReference('meal1StartField').getRawValue().length > 0 || me.lookupReference('meal1FinishField').getRawValue().length > 0) {
			if (me.lookupReference('meal1StartField').getRawValue().length < 1) {
				Helper.showMessage("Error", "You must enter a meal 1 start time", null, Ext.MessageBox.ERROR);
				me.lookupReference('meal1StartField').focus();
				return false;
			}
			if (me.lookupReference('meal1FinishField').getRawValue().length < 1) {
				Helper.showMessage("Error", "You must enter a meal 1 end time", null, Ext.MessageBox.ERROR);
				me.lookupReference('meal1FinishField').focus();
				return false;
			}
			if (me.getFloatValue(me.lookupReference('meal1FinishField').getValue()) <= me.getFloatValue(me.lookupReference('meal1StartField').getValue())) {
				Helper.showMessage("Error", "The meal 1 end time must be after the meal 1 start time", null, Ext.MessageBox.ERROR);
				me.lookupReference('meal1FinishField').focus();
				return false;
			}
			if (me.getFloatValue(me.lookupReference('meal1StartField').getValue()) > 0 && me.getFloatValue(me.lookupReference('meal1StartField').getValue()) < me.getFloatValue(me.lookupReference('workStartingTimeField').getValue())) {
				Helper.showMessage("Error", "The meal 1 start time must be after the work start time", null, Ext.MessageBox.ERROR);
				me.lookupReference('meal1StartField').focus();
				return false;
			}
			if (me.getFloatValue(me.lookupReference('meal1FinishField').getValue()) > me.getFloatValue(me.lookupReference('workEndTimeField').getValue())) {
				Helper.showMessage("Error", "The meal 1 end time must be before the work end time", null, Ext.MessageBox.ERROR);
				me.lookupReference('meal1FinishField').focus();
				return false;
			}
		}

		if (me.lookupReference('meal2StartField').getRawValue().length > 0 || me.lookupReference('meal2FinishField').getRawValue().length > 0) {
			if (me.getFloatValue(me.lookupReference('meal1StartField').getValue()) == 0 || me.getFloatValue(me.lookupReference('meal1FinishField').getValue()) == 0) {
				Helper.showMessage("Error", "You must enter a meal 1 if a meal 2 is present", null, Ext.MessageBox.ERROR);
				me.lookupReference('meal1StartField').focus();
				return false;
			}
			if (me.lookupReference('meal2StartField').getRawValue().length < 1) {
				Helper.showMessage("Error", "You must enter a meal 2 start time", null, Ext.MessageBox.ERROR);
				me.lookupReference('meal2StartField').focus();
				return false;
			}
			if (me.lookupReference('meal2FinishField').getRawValue().length < 1) {
				Helper.showMessage("Error", "You must enter a meal 2 end time", null, Ext.MessageBox.ERROR);
				me.lookupReference('meal2FinishField').focus();
				return false;
			}
			if (me.getFloatValue(me.lookupReference('meal2FinishField').getValue()) <= me.getFloatValue(me.lookupReference('meal2StartField').getValue())) {
				Helper.showMessage("Error", "The meal 2 end time must be after the meal 2 start time", null, Ext.MessageBox.ERROR);
				me.lookupReference('meal2FinishField').focus();
				return false;
			}
			if (me.getFloatValue(me.lookupReference('meal2StartField').getValue()) > 0 && me.getFloatValue(me.lookupReference('meal2StartField').getValue()) <= me.getFloatValue(me.lookupReference('meal1FinishField').getValue())) {
				Helper.showMessage("Error", "The meal 2 start time must be after the Meal 1 end time", null, Ext.MessageBox.ERROR);
				me.lookupReference('meal2StartField').focus();
				return false;
			}
			if (me.getFloatValue(me.lookupReference('meal2StartField').getValue()) > 0 && me.getFloatValue(me.lookupReference('meal2StartField').getValue()) < me.getFloatValue(me.lookupReference('workStartingTimeField').getValue())) {
				Helper.showMessage("Error", "The meal 2 start time must be after the work start time", null, Ext.MessageBox.ERROR);
				me.lookupReference('meal2StartField').focus();
				return false;
			}
			if (me.getFloatValue(me.lookupReference('meal2FinishField').getValue()) > me.getFloatValue(me.lookupReference('workEndTimeField').getValue())) {
				Helper.showMessage("Error", "The meal 2 end time must be before the work end time", null, Ext.MessageBox.ERROR);
				me.lookupReference('meal2FinishField').focus();
				return false;
			}
		}

		if (me.lookupReference('ndbStartField').getRawValue().length > 0 || me.lookupReference('ndbEndField').getRawValue().length > 0) {
			if (me.lookupReference('ndbStartField').getRawValue().length < 1) {
				Helper.showMessage("Error", "You must enter an NDB start time", null, Ext.MessageBox.ERROR);
				me.lookupReference('ndbStartField').focus();
				return false;
			}
			if (me.lookupReference('ndbEndField').getRawValue().length < 1) {
				Helper.showMessage("Error", "You must enter an NDB end time", null, Ext.MessageBox.ERROR);
				me.lookupReference('ndbEndField').focus();
				return false;
			}
			if (me.getFloatValue(me.lookupReference('ndbEndField').getValue()) <= me.getFloatValue(me.lookupReference('ndbStartField').getValue())) {
				Helper.showMessage("Error", "The NDB end time must be after the NDB start time", null, Ext.MessageBox.ERROR);
				me.lookupReference('ndbEndField').focus();
				return false;
			}
		}
		var startOfWeek = Ext.Date.format(new Date(me.lookupReference('startOfWeekField').getRawValue()), 'm/d');

		if (me.lookupReference('travelStartBeforeWorkField').getRawValue().length > 0 || me.lookupReference('travelFinishBeforeWorkField').getRawValue().length > 0) {
			if (me.lookupReference('travelStartBeforeWorkField').getRawValue().length < 1) {
				Helper.showMessage("Error", "You must enter a 'travel before work' start time", null, Ext.MessageBox.ERROR);
				me.lookupReference('travelStartBeforeWorkField').focus();
				return false;
			}
			if (me.lookupReference('travelFinishBeforeWorkField').getRawValue().length < 1) {
				Helper.showMessage("Error", "You must enter a 'travel before work' end time", null, Ext.MessageBox.ERROR);
				me.lookupReference('travelFinishBeforeWorkField').focus();
				return false;
			}
			if (me.getFloatValue(me.lookupReference('travelFinishBeforeWorkField').getValue()) > 0 && me.getFloatValue(me.lookupReference('travelFinishBeforeWorkField').getValue()) <= me.getFloatValue(me.lookupReference('travelStartBeforeWorkField').getValue())) {
				Helper.showMessage("Error", "The 'travel before work' end time must be after the 'travel before work' start time", null, Ext.MessageBox.ERROR);
				me.lookupReference('travelFinishBeforeWorkField').focus();
				return false;
			}
			if (me.getFloatValue(me.lookupReference('travelStartBeforeWorkField').getValue()) > 0 && me.getFloatValue(me.lookupReference('workStartingTimeField').getValue()) <= me.getFloatValue(me.lookupReference('travelStartBeforeWorkField').getValue())) {
				Helper.showMessage("Error", "The 'travel before work' start time must be before the work start time", null, Ext.MessageBox.ERROR);
				me.lookupReference('travelStartBeforeWorkField').focus();
				return false;
			}
			if (me.getFloatValue(me.lookupReference('travelFinishBeforeWorkField').getValue()) > 0 && me.getFloatValue(me.lookupReference('workStartingTimeField').getValue()) < me.getFloatValue(me.lookupReference('travelFinishBeforeWorkField').getValue())) {
				Helper.showMessage("Error", "The 'travel before work' end time must be before or equal to the work start time", null, Ext.MessageBox.ERROR);
				me.lookupReference('travelFinishBeforeWorkField').focus();
				return false;
			}
			if (me.getFloatValue(me.lookupReference('travelFinishBeforeWorkField').getValue()) > 0 && me.getFloatValue(me.lookupReference('workStartingTimeField').getValue()) > me.getFloatValue(me.lookupReference('travelFinishBeforeWorkField').getValue())) {
				if (me.getFloatValue(me.lookupReference('travelFinishBeforeWorkField').getValue()) > 0 && me.getFloatValue(me.lookupReference('workStartingTimeField').getValue()) != me.getFloatValue(me.lookupReference('travelFinishBeforeWorkField').getValue())) {
					Helper.showMessage("Warning", "THERE ARE GAPS IN TIME PUNCHES ON " + startOfWeek + ". PLEASE CORRECT TIME PUNCHES, OTHERWISE GAP(S) WILL BE PAID AS TIME WORKED", null, Ext.MessageBox.ALERT);
				}
			}
		}

		if (me.lookupReference('travelStartAfterWorkField').getRawValue().length > 0 || me.lookupReference('travelFinishAfterWorkField').getRawValue().length > 0) {
			if (me.lookupReference('travelStartAfterWorkField').getRawValue().length < 1) {
				Helper.showMessage("Error", "You must enter a 'travel after work' start time", null, Ext.MessageBox.ERROR);
				me.lookupReference('travelStartAfterWorkField').focus();
				return false;
			}
			if (me.lookupReference('travelFinishAfterWorkField').getRawValue().length < 1) {
				Helper.showMessage("Error", "You must enter a 'travel after work' end time", null, Ext.MessageBox.ERROR);
				me.lookupReference('travelFinishAfterWorkField').focus();
				return false;
			}
			if (me.getFloatValue(me.lookupReference('travelStartAfterWorkField').getValue()) > 0 && me.getFloatValue(me.lookupReference('travelFinishAfterWorkField').getValue()) <= me.getFloatValue(me.lookupReference('travelStartAfterWorkField').getValue())) {
				Helper.showMessage("Error", "The 'travel after work' start time must be before the 'travel after work' end time", null, Ext.MessageBox.ERROR);
				me.lookupReference('travelStartAfterWorkField').focus();
				return false;
			}
			if (me.getFloatValue(me.lookupReference('travelStartAfterWorkField').getValue()) > 0 && me.getFloatValue(me.lookupReference('travelStartAfterWorkField').getValue()) < me.getFloatValue(me.lookupReference('workEndTimeField').getValue())) {
				Helper.showMessage("Error", "The 'travel after work' start time must be after or equal to the work dismissal time", null, Ext.MessageBox.ERROR);
				me.lookupReference('travelStartAfterWorkField').focus();
				return false;
			}
			if (me.getFloatValue(me.lookupReference('travelFinishAfterWorkField').getValue()) > 0 && me.getFloatValue(me.lookupReference('travelFinishAfterWorkField').getValue()) <= me.getFloatValue(me.lookupReference('workEndTimeField').getValue())) {
				Helper.showMessage("Error", "The 'travel after work' end time must be after the work dismissal time", null, Ext.MessageBox.ERROR);
				me.lookupReference('travelStartAfterWorkField').focus();
				return false;
			}
			if (me.getFloatValue(me.lookupReference('travelStartAfterWorkField').getValue()) > 0 && me.getFloatValue(me.lookupReference('travelStartAfterWorkField').getValue()) > me.getFloatValue(me.lookupReference('workEndTimeField').getValue())) {
				if (me.getFloatValue(me.lookupReference('travelFinishAfterWorkField').getValue()) > 0 && me.getFloatValue(me.lookupReference('travelFinishAfterWorkField').getValue()) != me.getFloatValue(me.lookupReference('workEndTimeField').getValue())) {
					Helper.showMessage("Warning", "THERE ARE GAPS IN TIME PUNCHES ON " + startOfWeek + ". PLEASE CORRECT TIME PUNCHES, OTHERWISE GAP(S) WILL BE PAID AS TIME WORKED", null, Ext.MessageBox.ALERT);
				}
			}
		}

		return true;
	},

	getFloatValue : function(value) {
		if (Ext.isEmpty(value)) {
			return 0;
		} else {
			return parseFloat(value);
		}

	}

});
