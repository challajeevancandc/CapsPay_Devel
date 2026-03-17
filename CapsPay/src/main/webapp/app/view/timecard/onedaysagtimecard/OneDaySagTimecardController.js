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
	isForeignTitle : null,
	isForeignLocation : null,
	isNegativeTimeCard : false,
	globleToggleValue : 0,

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
			'timecardType' : timecardType,
			'isInternalUser' : Helper.isInternalUser() ? 1 : 0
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

	getSagTimecardDefaultsSettingBySsn : function(selectedRecord, eorEmployeeSearchWindow) {
		var me = this;
		try {
			Helper.showProgressWin('Loading...', 'Please wait...');
			var eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
			var extraParams = {
				'eorId' : eorId.getValue(),
				'clientId' : Helper.getCurrentClientData().clientId,
				'projectId' : Helper.getCurrentProjectData().projectId,
				'batchId' : Helper.getBatchId(),
				'sscn' : selectedRecord.get('ssn'),
				'eorEmployeeId' : selectedRecord.get('eorEmployeeId'),
				'timecardHeaderId' : null,
				'timecardType' : Helper.getTimecardType(),
				'isInternalUser' : Helper.isInternalUser() ? 1 : 0
			};
			var storeObject = Helper.getStoreObject("oneDaySagTimecardController/getTimecardDefaultsSettingBySsn", 'CapsPay.model.timecard.OneDaySagTimecard', extraParams, false);
			storeObject.load(function(records, operation, success) {
				if (success) {
					if (operation._response.responseText != "") {
						if (eorEmployeeSearchWindow != null) {
							eorEmployeeSearchWindow.destroy();
						}
						me.lookupReference('oneDaySagVoucherForm').enable();
						var sagTimecardData = records[0].data;
						me.sagTimecardData = sagTimecardData;
						if(sagTimecardData.isGarnishmentExists == 1) {
							sagTimecardData.taxFrequency='W';
						}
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
		me.lookupReference('txtSSN').reset();
		me.lookupReference('oneDaySagVoucherForm').disable();
		me.lookupReference('oneDaySagVoucherForm').reset();
		me.lookupReference('textIdReference').setValue(null);
		me.lookupReference('totalsGrid').getStore().removeAll();
		me.lookupReference('txtSSN').focus();
		me.lookupReference('oneDayTimeFormatToggle').enable();
	},
	
	onRetainTimesForNextTimecardBtnClick : function() {
		var me = this;
		var toggle = this.lookupReference('oneDayTimeFormatToggle');
		var activeVal = toggle ? toggle.getValue() : null;
		if (Ext.isArray(activeVal)) activeVal = activeVal[0];
		me.lookupReference('employeeDetailPanel').show();
		me.lookupReference('txtSSN').reset();
		me.lookupReference('oneDaySagVoucherForm').disable();
		me.timecardHeaderId = null;
		me.lookupReference('employeeInformationForm').reset();
		me.lookupReference('totalsGrid').getStore().removeAll();
		me.lookupReference('txtNotes').setValue('');
		me.lookupReference('textIdReference').setValue(null);
		me.lookupReference('txtEstimatedGross').setValue(0);
		me.globleToggleValue = activeVal;
		me.requestType = "CopyTimesNewEmployee";
		me.lookupReference('txtSSN').focus();
	},
	
	onDuplicateEmployeeToFollowingdayBtnClick : function(btn) {
		var me = this;
		me.timecardHeaderId = null;
		me.lookupReference('timecardHeaderId').setValue(null);
		me.lookupReference('timecardDayId').setValue(null);
		me.lookupReference('textIdReference').setValue(null);
		me.requestType = "NewTimesSameEmployee";
		// Increment Start Date by 1 Day
		var startOfWeekField = me.lookupReference('startOfWeekField');
		var workLocationField = me.lookupReference('workLocationField');
		startOfWeekField.getRawValue();
		var startDate = Ext.Date.parse(startOfWeekField.getRawValue(), 'm/d/Y');
		startDate = Ext.Date.add(startDate, Ext.Date.DAY, 1);
		var workLocation = workLocationField.getValue();
		me.lookupReference('dayInformationForm').reset();
		me.lookupReference('totalsGrid').getStore().removeAll();
		startOfWeekField.setValue(startDate);
		workLocationField.setValue(workLocation);
		me.lookupReference('oneDayTimeFormatToggle').enable();
		me.getIsStandardTimeData(Helper.getBatchId());
	},
	
	onDuplicateEmployeeAndTimesToFollowingdayBtnClick : function(btn) {
		var me = this;
		me.timecardHeaderId = null;
		me.lookupReference('timecardHeaderId').setValue(null);
		me.lookupReference('timecardDayId').setValue(null);
		me.lookupReference('textIdReference').setValue(null);
		me.requestType = "CopyTimesSameEmployee";
		// Increment Start Date by 1 Day
		var startOfWeekField = me.lookupReference('startOfWeekField');
		startOfWeekField.getRawValue();
		var startDate = Ext.Date.parse(startOfWeekField.getRawValue(), 'm/d/Y');
		startDate = Ext.Date.add(startDate, Ext.Date.DAY, 1);
		var workLocation = me.lookupReference('workLocationField').getValue();
		me.lookupReference('totalsGrid').getStore().removeAll();
		startOfWeekField.setValue(startDate);
		me.lookupReference('txtNotes').setValue('');
		me.lookupReference('txtEstimatedGross').setValue(0);
		me.lookupReference('oneDayTimeFormatToggle').enable();

	},

	getIsStandardTimeData : function(batchId) {
		var me = this;
		var paramsObject = {
			batchId : batchId
		};

		Ext.Ajax.request({
			url : 'oneDaySagTimecardController/getIsStandardTimeData',
			timeout : 360000,
			method : 'POST',
			params : paramsObject,
			success : function(response) {
				var segBtn = Ext.ComponentQuery.query('segmentedbutton[reference=oneDayTimeFormatToggle]')[0];
				var standardFlag = parseInt(response.responseText, 10);
				if (segBtn) {
					// set the correct pressed item based on API value
					segBtn.setValue(standardFlag);

					// also update active/inactive styles
					segBtn.items.each(function(item) {
						if (item.value == standardFlag) {
							item.addCls('seg-btn-active');
							item.removeCls('seg-btn-inactive');
						} else {
							item.addCls('seg-btn-inactive');
							item.removeCls('seg-btn-active');
						}
					});
					me.lookupReference('oneDayTimeFormatToggle').enable();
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
				oneDaySagHeaderDto.roundedGross = me.lookupReference('grossRoundValue').getValue();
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
				var unionLocalCombo = me.lookupReference('unionLocalCombo');
				if (unionLocalCombo.getRawValue().trim() != "") {
					var unionRecord = unionLocalCombo.getSelectedRecord();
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
				var workStatusCombo = me.lookupReference('workStatusCombo');
				if (workStatusCombo.getSelectedRecord() != null) {
					oneDaySagHeaderDto.workStatus = workStatusCombo.getSelectedRecord().get('workStatus');
				} else {
					oneDaySagHeaderDto.workStatus = '';
				}
				oneDaySagHeaderDto.updateUser = Helper.getLoginUserId();
				oneDaySagHeaderDto.startOfWeek = Ext.Date.format(new Date(oneDaySagHeaderDto.startOfWeek), 'Y-m-d');
				oneDaySagHeaderDto.rateUnit = 'D';
				oneDaySagHeaderDto.isSickTimeAccrual = me.sagTimecardData.isSickTimeAccrual;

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
				
				if (Ext.isEmpty(oneDaySagHeaderDto.miles)) {
					oneDaySagHeaderDto.mileage = '';
				}
				//me.genericConvertStandardTimeToMilitery();
				oneDaySagHeaderDto.isClientUser = Helper.isClientUser() == true ? 1 : 0;
				var toggle = this.lookupReference('oneDayTimeFormatToggle');
				var activeVal = toggle ? toggle.getValue() : null;
				if (Ext.isArray(activeVal)) activeVal = activeVal[0];
				if (activeVal == 1) {
					if (oneDaySagHeaderDto.meal1Start != "") {
						oneDaySagHeaderDto.meal1Start = me.convertStandardTimeToMilitery(oneDaySagHeaderDto.meal1Start);
					}
					if (oneDaySagHeaderDto.meal1Finish != "") {
						oneDaySagHeaderDto.meal1Finish = me.convertStandardTimeToMilitery(oneDaySagHeaderDto.meal1Finish);
					}
					if (oneDaySagHeaderDto.meal2Start != "") {
						oneDaySagHeaderDto.meal2Start = me.convertStandardTimeToMilitery(oneDaySagHeaderDto.meal2Start);
					}
					if (oneDaySagHeaderDto.meal2Finish != "") {
						oneDaySagHeaderDto.meal2Finish = me.convertStandardTimeToMilitery(oneDaySagHeaderDto.meal2Finish);
					}
					if (oneDaySagHeaderDto.travelStartBeforeWork != "") {
						oneDaySagHeaderDto.travelStartBeforeWork = me.convertStandardTimeToMilitery(oneDaySagHeaderDto.travelStartBeforeWork);
					}
					if (oneDaySagHeaderDto.travelFinishBeforeWork != "") {
						oneDaySagHeaderDto.travelFinishBeforeWork = me.convertStandardTimeToMilitery(oneDaySagHeaderDto.travelFinishBeforeWork);
					}
					if (oneDaySagHeaderDto.travelStartAfterWork != "") {
						oneDaySagHeaderDto.travelStartAfterWork = me.convertStandardTimeToMilitery(oneDaySagHeaderDto.travelStartAfterWork);
					}
					if (oneDaySagHeaderDto.travelFinishAfterWork != "") {
						oneDaySagHeaderDto.travelFinishAfterWork = me.convertStandardTimeToMilitery(oneDaySagHeaderDto.travelFinishAfterWork);
					}
					if (oneDaySagHeaderDto.ndbStart != "") {
						oneDaySagHeaderDto.ndbStart = me.convertStandardTimeToMilitery(oneDaySagHeaderDto.ndbStart);
					}
					if (oneDaySagHeaderDto.ndbEnd != "") {
						oneDaySagHeaderDto.ndbEnd = me.convertStandardTimeToMilitery(oneDaySagHeaderDto.ndbEnd);
					}
					if (oneDaySagHeaderDto.workStartingTime != "") {
						oneDaySagHeaderDto.workStartingTime = me.convertStandardTimeToMilitery(oneDaySagHeaderDto.workStartingTime);
					}
					if (oneDaySagHeaderDto.workEndTime != "") {
						oneDaySagHeaderDto.workEndTime = me.convertStandardTimeToMilitery(oneDaySagHeaderDto.workEndTime);
					}
				}
				oneDaySagHeaderDto.isStandardTime = activeVal;
				me.saveOneDaySagTimecard(oneDaySagHeaderDto, 'oneDaySagTimecardController/saveOrUpdateOneDaySagTimecard');
			}
		} catch (e) {
			Ext.log.error(me.$className + ': Unhandled Exception: ', e.description || e.message);
			throw e;
		}
	},

	genericConvertStandardTimeToMilitery : function () {
		var me = this;
		var toggle = this.lookupReference('oneDayTimeFormatToggle');
		var activeVal = toggle ? toggle.getValue() : null;
		if (Ext.isArray(activeVal)) activeVal = activeVal[0];
		var oneDaySagInformationForm = me.lookupReference('oneDaySagVoucherForm');
		var oneDaySagHeaderDto = oneDaySagInformationForm.getValues();
		if (activeVal == 1) {
			if (oneDaySagHeaderDto.meal1Start != "") {
				oneDaySagHeaderDto.meal1Start = me.convertStandardTimeToMilitery(oneDaySagHeaderDto.meal1Start);
			}
			if (oneDaySagHeaderDto.meal1Finish != "") {
				oneDaySagHeaderDto.meal1Finish = me.convertStandardTimeToMilitery(oneDaySagHeaderDto.meal1Finish);
			}
			if (oneDaySagHeaderDto.meal2Start != "") {
				oneDaySagHeaderDto.meal2Start = me.convertStandardTimeToMilitery(oneDaySagHeaderDto.meal2Start);
			}
			if (oneDaySagHeaderDto.meal2Finish != "") {
				oneDaySagHeaderDto.meal2Finish = me.convertStandardTimeToMilitery(oneDaySagHeaderDto.meal2Finish);
			}
			if (oneDaySagHeaderDto.travelStartBeforeWork != "") {
				oneDaySagHeaderDto.travelStartBeforeWork = me.convertStandardTimeToMilitery(oneDaySagHeaderDto.travelStartBeforeWork);
			}
			if (oneDaySagHeaderDto.travelFinishBeforeWork != "") {
				oneDaySagHeaderDto.travelFinishBeforeWork = me.convertStandardTimeToMilitery(oneDaySagHeaderDto.travelFinishBeforeWork);
			}
			if (oneDaySagHeaderDto.travelStartAfterWork != "") {
				oneDaySagHeaderDto.travelStartAfterWork = me.convertStandardTimeToMilitery(oneDaySagHeaderDto.travelStartAfterWork);
			}
			if (oneDaySagHeaderDto.travelFinishAfterWork != "") {
				oneDaySagHeaderDto.travelFinishAfterWork = me.convertStandardTimeToMilitery(oneDaySagHeaderDto.travelFinishAfterWork);
			}
			if (oneDaySagHeaderDto.ndbStart != "") {
				oneDaySagHeaderDto.ndbStart = me.convertStandardTimeToMilitery(oneDaySagHeaderDto.ndbStart);
			}
			if (oneDaySagHeaderDto.ndbEnd != "") {
				oneDaySagHeaderDto.ndbEnd = me.convertStandardTimeToMilitery(oneDaySagHeaderDto.ndbEnd);
			}
			if (oneDaySagHeaderDto.workStartingTime != "") {
				oneDaySagHeaderDto.workStartingTime = me.convertStandardTimeToMilitery(oneDaySagHeaderDto.workStartingTime);
			}
			if (oneDaySagHeaderDto.workEndTime != "") {
				oneDaySagHeaderDto.workEndTime = me.convertStandardTimeToMilitery(oneDaySagHeaderDto.workEndTime);
			}
		} else {

			if (oneDaySagHeaderDto.meal1Start != "") {
				oneDaySagHeaderDto.meal1Start = me.convertMilitaryToStandard(oneDaySagHeaderDto.meal1Start);
			}
			if (oneDaySagHeaderDto.meal1Finish != "") {
				oneDaySagHeaderDto.meal1Finish = me.convertMilitaryToStandard(oneDaySagHeaderDto.meal1Finish);
			}
			if (oneDaySagHeaderDto.meal2Start != "") {
				oneDaySagHeaderDto.meal2Start = me.convertMilitaryToStandard(oneDaySagHeaderDto.meal2Start);
			}
			if (oneDaySagHeaderDto.meal2Finish != "") {
				oneDaySagHeaderDto.meal2Finish = me.convertMilitaryToStandard(oneDaySagHeaderDto.meal2Finish);
			}
			if (oneDaySagHeaderDto.travelStartBeforeWork != "") {
				oneDaySagHeaderDto.travelStartBeforeWork = me.convertMilitaryToStandard(oneDaySagHeaderDto.travelStartBeforeWork);
			}
			if (oneDaySagHeaderDto.travelFinishBeforeWork != "") {
				oneDaySagHeaderDto.travelFinishBeforeWork = me.convertMilitaryToStandard(oneDaySagHeaderDto.travelFinishBeforeWork);
			}
			if (oneDaySagHeaderDto.travelStartAfterWork != "") {
				oneDaySagHeaderDto.travelStartAfterWork = me.convertMilitaryToStandard(oneDaySagHeaderDto.travelStartAfterWork);
			}
			if (oneDaySagHeaderDto.travelFinishAfterWork != "") {
				oneDaySagHeaderDto.travelFinishAfterWork = me.convertMilitaryToStandard(oneDaySagHeaderDto.travelFinishAfterWork);
			}
			if (oneDaySagHeaderDto.ndbStart != "") {
				oneDaySagHeaderDto.ndbStart = me.convertMilitaryToStandard(oneDaySagHeaderDto.ndbStart);
			}
			if (oneDaySagHeaderDto.ndbEnd != "") {
				oneDaySagHeaderDto.ndbEnd = me.convertMilitaryToStandard(oneDaySagHeaderDto.ndbEnd);
			}
			if (oneDaySagHeaderDto.workStartingTime != "") {
				oneDaySagHeaderDto.workStartingTime = me.convertMilitaryToStandard(oneDaySagHeaderDto.workStartingTime);
			}
			if (oneDaySagHeaderDto.workEndTime != "") {
				oneDaySagHeaderDto.workEndTime = me.convertMilitaryToStandard(oneDaySagHeaderDto.workEndTime);
			}
		}
	},

	saveOneDaySagTimecard : function(oneDaySagHeaderDto, url) {
		// write code here to save crewtimecard
		var me = this;
		var isClientUser = Helper.isClientUser() == true ? 1 : 0;
		if(oneDaySagHeaderDto.timecardHeaderId == null ||  oneDaySagHeaderDto.timecardHeaderId == undefined || oneDaySagHeaderDto.timecardHeaderId == 0){
			if(isClientUser == 1){
				oneDaySagHeaderDto.source = 'CapsPay-Ext';
			}else{
				oneDaySagHeaderDto.source = 'CapsPay-Int';
			}
		}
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
					var minWageMessage = 'MINIMUM WAGE RATES MAY NOT MEET GUIDELINES (SUCH RATES DIFFER BASED ON EMPLOYER SIZE AND SPECIFIC WORK LOCATION). IT IS THE COMMON LAW EMPLOYERS RESPONSIBILITY TO ENSURE APPROPRIATE MINIMUM WAGE RATES ARE PAID.' 
						+ '\n' + 'PLEASE CONTACT CAPS DIRECTLY SHOULD YOU NEED ANY MODIFICATIONS. PROCEEDING WITH THE DEFAULT RATE ASSUMES THE COMMON LAW EMPLOYERS ACKNOWLEDGEMENT AND LIABILITY.';
					var exemptWageMessage = 'THE PROVIDED RATE MAY NOT MEET REQUIREMENTS FOR EXEMPT POSITIONS (SUCH MINIMUMS DIFFER BASED ON EMPLOYER WORK LOCATION AND OTHER FACTORS). IT IS THE COMMON LAW EMPLOYERS RESPONSIBILITY TO ENSURE APPROPRIATE MINIMUM RATES ARE PAID FOR EXEMPT POSITIONS.'
						+ '\n' + 'PLEASE CONTACT CAPS DIRECTLY SHOULD YOU NEED ANY MODIFICATIONS. PROCEEDING WITH THE PROVIDED RATE ASSUMES THE COMMON LAW EMPLOYERS ACKNOWLEDGEMENT AND LIABILITY.';
					if (responseObj.messageList != "" && responseObj.messageList != null) {
						Ext.MessageBox.hide();
						isMsgBoxHidden = true;
						for (var i = 0; i < responseObj.messageList.length; i++ ) {
							errorList.push(responseObj.messageList[i].message);
						}
						if (responseObj.isMinWageError == 1) {
							errorList.push(minWageMessage);
						}
						if (responseObj.isExemptWageError == 1) {
							errorList.push(exemptWageMessage);
						}
						if (me.isForeignLocation != null) {
							errorList.push(me.isForeignLocation);
							me.isForeignLocation = null;
						}
						if (me.isForeignTitle != null) {
							errorList.push(me.isForeignTitle);
							me.isForeignTitle = null;
						}
						me.errorList = errorList;
						me.showErrors(errorList);
					} else if (me.isForeignLocation != null || me.isForeignTitle != null) {
						if (me.isForeignLocation != null) {
							errorList.push(me.isForeignLocation);
							me.isForeignLocation = null;
						}
						if (me.isForeignTitle != null) {
							errorList.push(me.isForeignTitle);
							me.isForeignTitle = null;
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
						fringeErrorStore.load(function(records, operation, success){
                            if (success) {
                               if (fringeErrorStore.getCount() > 0) {
                                 for (var i=0; i<fringeErrorStore.data.length; i++) {                                                                                        
                                   if (fringeErrorStore.data.items[i].get('computeMessage').indexOf('is expired. Please select another job title') > 0) {
                                        fringeErrorStore.data.splice(i,1);
                                        i--;
                                   }                                          
                                 } 
                              }
                          }
                        });
					}
					if (responseObj.isSuccess == 1) {
						// set compute flag to auto refresh timecard screen
						Helper.setComputeFlag(true);
						me.sagTimecardData = responseObj;
						me.expenseList = [];
						me.tempDeductionList = [];
						// load crew timecard
						me.loadSagOrExtraExistingTimecard(responseObj.timecardHeaderId, responseObj.timecardType, 'Read');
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
					//Ext.Msg.alert('Whoops', 'Something wrong happened!');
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
		var me = this, 
		batchInformation = Helper.getCurrentBatchData(), 
		batchType = batchInformation.batchType, 
		batchStatus = batchInformation.batchStatus, 
		batchType = batchInformation.batchType;
		if (me.sagTimecardData.isNegativeAdjustment == 0 
				&& batchType != "Reissue-Checks"
				&& (batchStatus.toLowerCase() == 'open' 
						|| (!Helper.isClientUser() 
								&& (batchStatus.toLowerCase() == 'submitted' || batchStatus.toLowerCase() == 'inreview' || batchStatus.toLowerCase() == 'completed-ing')))) {
			return true;
		}		
		return false;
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
		var employeeSearchCombo = me.lookupReference('empSearchCombo');
		var searchType = employeeSearchCombo.getValue();
		var clientId = Helper.getClientId();
		var params = {
			'eorId' : eorId,
			'searchType' : searchType,
			'searchBy' : '',
			'clientId' : clientId
		};
		if (employeeSearchCombo.getRawValue().trim().length < 0) {
			Helper.showMessage('Info', "At least one parameter must be selected.", null, Ext.MessageBox.INFO);
			return false;
		}
		if(searchType == 'clientEmployeeAlternateID') {
			var clientEmployeeAlternateID = me.lookupReference('txtEmployee').getValue();
			if(clientEmployeeAlternateID == null || clientEmployeeAlternateID.trim() == '') {
				Helper.showMessage('Info', "A valid Alternate ID is required.", null, Ext.MessageBox.INFO);
				return false;
			}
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
			if (!Helper.isClientUser()) {
				me.getEorEmployeeList(params);
			} else {
				me.getExternalEorEmployee(ssn);
			}

		} else if (searchType == "ETCEmployeeID") {
			var alternateEmployeeID = me.lookupReference('txtEmployee').getValue();
			params.searchBy = alternateEmployeeID;
			me.getEorEmployeeList(params);
		} else if (searchType == "clientEmployeeAlternateID") {
			var clientEmployeeAlternateID = me.lookupReference('txtEmployee').getValue();
			params.searchBy = clientEmployeeAlternateID;
			me.getEorEmployeeList(params);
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
			me.getEorEmployeeList(params);// ssn n lastname
		} else if (searchType == "Phone") {
			var phone = me.lookupReference('txtEmployee').getValue();
			params.searchBy = phone;
			me.getEorEmployeeList(params);
		} else if (searchType == "Corp") {
			var corporation = me.lookupReference('txtEmployee').getValue();
			params.searchBy = corporation;
			me.getEorEmployeeList(params);
		} else if (searchType == "CorpFedId") {
			var corporationFedId = me.lookupReference('txtEmployee').getValue();
			params.searchBy = corporationFedId;
			me.getEorEmployeeList(params);
		} else {
			var lastName = me.lookupReference('txtEmployee').getValue();
			var firstName = me.lookupReference('txtEmployee1').getValue();
			lastName = lastName.replace(/'/g, "''");
			firstName = firstName.replace(/'/g, "''");
			params.searchBy = lastName + '#' + firstName;
			me.getEorEmployeeList(params);
		}
	},

    getExternalEorEmployee : function(params, employeeSearchWindow) {
        var me = this;
        var ssn = me.lookupReference('txtSSN').getValue();
        var eorEmployeeExternalSearchStore = me.getStore('eorEmpolyeeExternalSearchList');
        eorEmployeeExternalSearchStore.getProxy().setExtraParams({
            'eorId' : Ext.ComponentQuery.query('#headerEorComboItemId')[0].getValue(),
            'clientId' : Helper.getClientId(),
            'SSCN' : params
        });
        eorEmployeeExternalSearchStore.load(function(records, operation, success) {
            if (success) {
                Ext.MessageBox.hide();
                if (eorEmployeeExternalSearchStore.getCount() == 0) {
                    me.isExternalUser = 1;
                    me.lookupReference('ssnField').setValue(ssn);
                    me.lookupReference('lastNameField').hide();
                    me.lookupReference('lastNameTextField').show();
                    me.lookupReference('firstNameField').hide();
                    me.lookupReference('firstNameTextField').show();
                    me.getCrewTimecardDefaultsSettingByExternalSsn(params, employeeSearchWindow);
                } else if (eorEmployeeExternalSearchStore.getCount() == 1) {
                    var selectedRecord = eorEmployeeExternalSearchStore.getAt(0);
                    me.isExternalUser = 0;
                    me.lookupReference('txtSSN').setValue(selectedRecord.get('ssn'));
                    // #1541: External Users cannot enter new employee into 2 different projects
                    me.lookupReference('ssnField').setValue(params);

                    me.lookupReference('lastNameTextField').hide();
                    me.lookupReference('lastNameField').show();
                    me.lookupReference('lastNameField').setValue(selectedRecord.get('lastName'));

                    me.lookupReference('firstNameField').show();
                    me.lookupReference('firstNameField').setValue(selectedRecord.get('firstName'));
                    me.lookupReference('firstNameTextField').hide();
                    // populate the defaults for this employee
                    me.getCrewTimecardDefaultsSettingBySsn(selectedRecord, employeeSearchWindow);
                }
            }
        });
    },

    getCrewTimecardDefaultsSettingBySsn : function(selectedRecord, eorEmployeeSearchWindow) {
        var me = this;
        var headerBatchId = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getValue();

        var timecardDetailStore = Helper.getStoreObject('timecardController/getTimecardHeaderDetails', 'CapsPay.model.batch.Timecard', {
            'batchId' : headerBatchId
        }, false);
        timecardDetailStore.load(function(records, operation, success) {
            if (success) {
                var timecardDetail = Ext.decode(operation._response.responseText);
                var payrollSource = timecardDetail.payrollSourceId;
                var eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0];

                // Call to get payroll source id
                if(payrollSource == 10){
                    me.lookupReference('eorEmployeeIdField').setValue(selectedRecord.get('eorEmployeeId'));
                    me.lookupReference('ssnField').setValue(selectedRecord.get('ssn'));
                    me.lookupReference('ssnTextField').setValue(selectedRecord.get('ssn'));
                    me.lookupReference('txtSSN').setValue(selectedRecord.get('ssn'));
                    me.lookupReference('lastNameField').setValue(selectedRecord.get('lastName'));
                    me.lookupReference('firstNameField').setValue(selectedRecord.get('firstName'));
                    me.lookupReference('lastNameTextField').setValue(selectedRecord.get('lastName'));
                    me.lookupReference('firstNameTextField').setValue(selectedRecord.get('firstName'));
                    me.lookupReference('employeeTypeField').setValue(selectedRecord.get('employeeType'));
                    me.lookupReference('addressField').setValue(selectedRecord.get('fullAddress'));
                    me.lookupReference('corporationNameField').setValue(selectedRecord.get('corporationName'));
                    if(!Helper.isClientUser()) {
                        me.lookupReference('timecardPayrollSource').setValue(selectedRecord.get('timecardPayrollSource'));
                    }
                    if(me.crewTimecardData == null || me.retainTimesForNextTimecard == 1 || me.inputNextTimecard == 1){
                        me.retainTimesForNextTimecard = 0;
                        me.inputNextTimecard = 0;
                        Helper.showProgressWin('Loading...', 'Please wait...');
                        var extraParams = {
                            'eorId' : eorId.getValue(),
                            'clientId' : Helper.getCurrentClientData().clientId,
                            'projectId' : Helper.getCurrentProjectData().projectId,
                            'batchId' : Helper.getBatchId(),
                            'sscn' : selectedRecord.get('ssn'),
                            'eorEmployeeId' : selectedRecord.get('eorEmployeeId'),
                            'timecardHeaderId' : null,
                            'timecardType' : Helper.getTimecardType(),
                            'isExternalUser' : (Helper.isClientUser() || Helper.isExternalUser()) ? 1 : 0
                        };
                        var storeObject = Helper.getStoreObject("crewTimecardController/getCrewTimecardDefaultsSettingBySsn", 'CapsPay.model.timecard.CrewTimecard', extraParams, false);
                        storeObject.load(function(records, operation, success) {
                            if (success) {
                                if (operation._response.responseText != "") {
                                    if (eorEmployeeSearchWindow != null) {
                                        eorEmployeeSearchWindow.destroy();
                                    }
                                    var crewTimecardData = Ext.decode(operation._response.responseText);
                                    me.sagTimecardData = crewTimecardData;
                                    // load crew timecard
                                    me.loadTimecard(crewTimecardData, 'Read');
                                }
                            }
                        });

                    }
                }
                else{
                    try {
                        Helper.showProgressWin('Loading...', 'Please wait...');
                        var extraParams = {
                            'eorId' : eorId.getValue(),
                            'clientId' : Helper.getCurrentClientData().clientId,
                            'projectId' : Helper.getCurrentProjectData().projectId,
                            'batchId' : Helper.getBatchId(),
                            'sscn' : selectedRecord.get('ssn'),
                            'eorEmployeeId' : selectedRecord.get('eorEmployeeId'),
                            'timecardHeaderId' : null,
                            'timecardType' : Helper.getTimecardType(),
                            'isExternalUser' : (Helper.isClientUser() || Helper.isExternalUser()) ? 1 : 0,
                            'agentName': selectedRecord.get('agentName'),
                            'agentAddress': selectedRecord.get('agentAddress')
                        };
                        var storeObject = Helper.getStoreObject("crewTimecardController/getCrewTimecardDefaultsSettingBySsn", 'CapsPay.model.timecard.CrewTimecard', extraParams, false);
                        storeObject.load(function(records, operation, success) {
                            if (success) {
                                if (operation._response.responseText != "") {
                                    if (eorEmployeeSearchWindow != null) {
                                        eorEmployeeSearchWindow.destroy();
                                    }
                                    var crewTimecardData = Ext.decode(operation._response.responseText);
                                    me.sagTimecardData = crewTimecardData;
                                    // load crew timecard
                                    me.loadTimecard(crewTimecardData, 'Read');
                                    me.isClientProdJobNumSetupExists = crewTimecardData.isClientProdJobNumSetupExists;
                                }
                            }
                        });
                    } catch (e) {
                        Ext.MessageBox.hide();
                        Ext.log.error(me.$className + ': Unhandled Exception: ', e.description || e.message);
                        throw e;
                    }
                }

            }
        });
    },
	
	getEorEmployeeList : function(params) {
		var me = this;
		var hourCardEmployeeSearchWindow = Ext.create('CapsPay.view.common.eoremployeesearch.EorEmployeeSearch');
		var hourCardEmployeeSearchViewController = hourCardEmployeeSearchWindow.getController();
		// pass parent controller to pop up window
		hourCardEmployeeSearchViewController.parentViewController = me;
		Helper.showProgressWin('Loading...', 'Please wait...');
		var employeeSearchCombo = me.lookupReference('empSearchCombo');
		var searchType = employeeSearchCombo.getValue();
		hourCardEmployeeSearchViewController.lookupReference('empSearchCombo').setValue(params.searchType);
		if (params.searchType == "SSN") {
			hourCardEmployeeSearchViewController.lookupReference('txtSSN').setValue(params.searchBy);
		}
		var eorEmployeeCheckSearchStore = hourCardEmployeeSearchViewController.getStore('eorEmpolyeeSearchList');
		eorEmployeeCheckSearchStore.getProxy().setExtraParams(params);
		eorEmployeeCheckSearchStore.load(function(records, operation, success) {
			if (success) {
				Ext.MessageBox.hide();
				for(var i=0; i<eorEmployeeCheckSearchStore.getCount(); i++) {
					if(eorEmployeeCheckSearchStore.getAt(i).get('clientEmployeeAlternateID') == null || eorEmployeeCheckSearchStore.getAt(i).get('clientEmployeeAlternateID') == 0) {
						var index = eorEmployeeCheckSearchStore.findBy(function (record, id) {
							return record.get('eorEmployeeId') == eorEmployeeCheckSearchStore.getAt(i).get('eorEmployeeId');
						});
						if (index >= 0) {
							eorEmployeeCheckSearchStore.getAt(index).data.clientEmployeeAlternateID = '';
							eorEmployeeCheckSearchStore.getAt(index).commit();
						}
					}
				}
				if (eorEmployeeCheckSearchStore.getCount() == 0) {
					hourCardEmployeeSearchWindow.destroy();
					// Helper.showMessage('Error','No Employee found for me criteria.',null,Ext.MessageBox.ERROR);
					if (searchType == "SSN") {
						Helper.showMessage('No Employee', 'No Employee with this SSN ' + me.lookupReference('txtSSN').getValue() + '.', null, Ext.MessageBox.ERROR);
					} else if (searchType == "ETCEmployeeID") {
						Helper.showMessage('No Employee', 'No Employee with this Alternate Employee ID ' + me.lookupReference('txtEmployee').getValue() + '.', null, Ext.MessageBox.ERROR);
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
					}else if (searchType == "clientEmployeeAlternateID") {
						Helper.showMessage('No Employee', 'No Employee with this Client Employee Alternate ID ' + me.lookupReference('txtEmployee').getValue() + '.', null, Ext.MessageBox.ERROR);
					}
				} else if (eorEmployeeCheckSearchStore.getCount() == 1) {
					var selectedRecord = eorEmployeeCheckSearchStore.getAt(0);
					var ssn = me.lookupReference('txtSSN').getValue();
					ssn = ssn.replace(/-/g, "");
					if (searchType == 'SSN' && selectedRecord.get('ssn') != ssn) {
						hourCardEmployeeSearchViewController.lookupReference('eorEmployeeSearchGrid').setTitle('No exact match on the SSN. The results below match on 7 or 8 digits');
						hourCardEmployeeSearchViewController.lookupReference('txtSSN').setValue(ssn);
					} else {
						me.lookupReference('txtSSN').setValue(selectedRecord.get('ssn'));
						// populate the defaults for this employee
						me.getCrewTimecardDefaultsSettingBySsn(selectedRecord, hourCardEmployeeSearchWindow);
						me.lookupReference('oneDaySagVoucherForm').enable();
					}
				} else {
					if (params.searchType == "SSN4LastName") {
						hourCardEmployeeSearchViewController.lookupReference('txtEmployee').setValue(me.lookupReference('txtEmployee').getValue());
						hourCardEmployeeSearchViewController.lookupReference('txtEmployee1').setValue(me.lookupReference('txtEmployee1').getValue());
					} else if (params.searchType == "Phone" || params.searchType == "Corp" || params.searchType == "CorpFedId" ||params.searchType == "ETCEmployeeID" || params.searchType == "clientEmployeeAlternateID") {
						hourCardEmployeeSearchViewController.lookupReference('txtEmployee').setValue(params.searchBy);
					} else {
						hourCardEmployeeSearchViewController.lookupReference('txtEmployee').setValue(me.lookupReference('txtEmployee').getValue());
						hourCardEmployeeSearchViewController.lookupReference('txtEmployee1').setValue(me.lookupReference('txtEmployee1').getValue());
					}
				}
			}
		});
		me.lookupReference('empSearchCombo').setValue('SSN');
	},

	loadTimecard : function(sagTimecardData, request) {
		var me = this;
		// load header detail
		me.loadDependentCombo(sagTimecardData, request);
		me.showTotals();
	},

	loadDetail : function(sagTimecardData, request) {
		var me = this;
		Ext.MessageBox.hide();
		// to clear expense list
		me.expenseList = [];
		// to clear deduction list
		me.tempDeductionList = [];
		var trackingKeyInfo = Helper.getCurrentTrackingKeyData();
		var hasTrackingKeys = trackingKeyInfo && trackingKeyInfo.setName
				&& trackingKeyInfo.setName.toUpperCase() !== 'NONE';
		if (me.isOpen()) {
			me.lookupReference('saveOnlyButton').enable();
			me.lookupReference('computeAndSaveButton').enable();
			if (hasTrackingKeys) {
				me.lookupReference('updateCoAButton').show();
				me.lookupReference('updateCoAButton').enable();
			} else {
				me.lookupReference('updateCoAButton').hide();
			}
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
			me.lookupReference('updateCoAButton').disable();
			me.lookupReference('duplicateEmployeeToFollowingdayButton').disable();
			me.lookupReference('duplicateEmployeeAndTimesToFollowingday').disable();
			me.lookupReference('inputNextTimecardButton').disable();
			me.lookupReference('retainTimesForNextTimecardButton').disable();
		}

		if (sagTimecardData.totalEmployeeGross < 0 || sagTimecardData.isPensionAdjustment == 1) {
			me.isNegativeTimeCard = true;
			me.lookupReference('saveOnlyButton').disable();
			me.lookupReference('computeAndSaveButton').disable();
			me.lookupReference('updateCoAButton').disable();
			me.lookupReference('duplicateEmployeeToFollowingdayButton').disable();
			me.lookupReference('duplicateEmployeeAndTimesToFollowingday').disable();
			me.lookupReference('inputNextTimecardButton').disable();
			me.lookupReference('retainTimesForNextTimecardButton').disable();
		}
		if (sagTimecardData.isStandardTime != null) {
			var segBtn = Ext.ComponentQuery.query('segmentedbutton[reference=oneDayTimeFormatToggle]')[0];
			if (segBtn) {
				// set the correct pressed item based on API value
				segBtn.setValue(sagTimecardData.isStandardTime);

				// also update active/inactive styles
				segBtn.items.each(function(item) {
					if (item.value == sagTimecardData.isStandardTime) {
						item.addCls('seg-btn-active');
						item.removeCls('seg-btn-inactive');
					} else {
						item.addCls('seg-btn-inactive');
						item.removeCls('seg-btn-active');
					}
				});
			}

		}
		if (sagTimecardData.timecardHeaderId > 0) {
			me.lookupReference('reimbersementButton').enable();
			me.lookupReference('fringesButton').enable()
			me.lookupReference('oneDayTimeFormatToggle').disable();
		}
		if (Helper.getCurrentClientData().isForceNoFringeCalc == 1) {
			me.lookupReference('fringesButton').disable();
		}
		if(!Helper.isClientUser()){
			me.lookupReference('w4InfoButton').show();
		}
		// setting timecard type
		me.timecardType = sagTimecardData.timecardType;
		me.prevTimecardType = sagTimecardData.prevTimecardType;
		// end of timecard type
		// load form
		var oneDaySagRecord = Ext.create('Ext.data.Model');
		Ext.apply(oneDaySagRecord.data, sagTimecardData);
		if (me.requestType == 'CopyTimesNewEmployee') {
			me.lookupReference('employeeInformationForm').loadRecord(oneDaySagRecord);
			var toggleActiveValue = me.globleToggleValue;
			var segBtn = Ext.ComponentQuery.query('segmentedbutton[reference=oneDayTimeFormatToggle]')[0];
			var standardFlag = toggleActiveValue;
			if (segBtn) {
				// set the correct pressed item based on API value
				segBtn.setValue(standardFlag);

				// also update active/inactive styles
				segBtn.items.each(function(item) {
					if (item.value == standardFlag) {
						item.addCls('seg-btn-active');
						item.removeCls('seg-btn-inactive');
					} else {
						item.addCls('seg-btn-inactive');
						item.removeCls('seg-btn-active');
					}
				});
				me.lookupReference('oneDayTimeFormatToggle').enable();
			}
			me.genericConvertStandardTimeToMilitery();
		} else {
			me.lookupReference('oneDaySagVoucherForm').loadRecord(oneDaySagRecord);
		}
		// load detail
		if(!Helper.isClientUser()){
			me.lookupReference('grossAddButton').show();
			me.lookupReference('grossSubButton').show();
			me.lookupReference('grossRoundValue').show();
			me.lookupReference('grossRoundValue').setValue(oneDaySagRecord.data.roundedGross != 0 ? oneDaySagRecord.data.roundedGross : '0.00');
			if(oneDaySagRecord.data.timecardHeaderId != 0){
				me.lookupReference('grossAddButton').enable();
				me.lookupReference('grossSubButton').enable();
				if(oneDaySagRecord.data.roundedGross == 0.25){
					me.lookupReference('grossAddButton').disable();
				}else if(oneDaySagRecord.data.roundedGross == -0.25){
					me.lookupReference('grossSubButton').disable();
				}
			}else{
				me.lookupReference('grossAddButton').disable();
				me.lookupReference('grossSubButton').disable();
			}
		}		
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

		if(Helper.isInternalUser()){
			me.lookupReference('eorEmpButton').show();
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
								'sortOrder' : sagTimecardTotal[i].sortOrder,
								'sourceIds' : sagTimecardTotal[i].sourceIds,
								'sourceType' : sagTimecardTotal[i].sourceType,
								'tk1Val' : sagTimecardTotal[i].tk1Val,
								'tk2Val' : sagTimecardTotal[i].tk2Val,
								'tk3Val' : sagTimecardTotal[i].tk3Val,
								'tk4Val' : sagTimecardTotal[i].tk4Val,
								'tk5Val' : sagTimecardTotal[i].tk5Val,
								'tk6Val' : sagTimecardTotal[i].tk6Val,
								'tk7Val' : sagTimecardTotal[i].tk7Val,
								'tk8Val' : sagTimecardTotal[i].tk8Val,
								'tk9Val' : sagTimecardTotal[i].tk9Val,
								'tk10Val' : sagTimecardTotal[i].tk10Val
							});
						}
					}
				}
			}
			// Commit store so freshly-loaded rows are not phantom/dirty;
			// only subsequent CellEditing changes will mark rows as modified.
			var totalsStoreRef = me.lookupReference('totalsGrid').getStore();
			totalsStoreRef.commitChanges();
			me.setTotalsTrackingKeysColumns();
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

			var toggle = this.lookupReference('oneDayTimeFormatToggle');
			var activeVal = toggle ? toggle.getValue() : null;
			if (Ext.isArray(activeVal)) activeVal = activeVal[0];
			if (sagTimecardData.isStandardTime == 1) {
				if (sagTimecardData.meal1Start != "") {
					sagTimecardData.meal1Start = me.convertMilitaryToStandard(sagTimecardData.meal1Start);
				}
				if (sagTimecardData.meal1Finish != "") {
					sagTimecardData.meal1Finish = me.convertMilitaryToStandard(sagTimecardData.meal1Finish);
				}
				if (sagTimecardData.meal2Start != "") {
					sagTimecardData.meal2Start = me.convertMilitaryToStandard(sagTimecardData.meal2Start);
				}
				if (sagTimecardData.meal2Finish != "") {
					sagTimecardData.meal2Finish = me.convertMilitaryToStandard(sagTimecardData.meal2Finish);
				}
				if (sagTimecardData.travelStartBeforeWork != "") {
					sagTimecardData.travelStartBeforeWork = me.convertMilitaryToStandard(sagTimecardData.travelStartBeforeWork);
				}
				if (sagTimecardData.travelFinishBeforeWork != "") {
					sagTimecardData.travelFinishBeforeWork = me.convertMilitaryToStandard(sagTimecardData.travelFinishBeforeWork);
				}
				if (sagTimecardData.travelStartAfterWork != "") {
					sagTimecardData.travelStartAfterWork = me.convertMilitaryToStandard(sagTimecardData.travelStartAfterWork);
				}
				if (sagTimecardData.travelFinishAfterWork != "") {
					sagTimecardData.travelFinishAfterWork = me.convertMilitaryToStandard(sagTimecardData.travelFinishAfterWork);
				}
				if (sagTimecardData.ndbStart != "") {
					sagTimecardData.ndbStart = me.convertMilitaryToStandard(sagTimecardData.ndbStart);
				}
				if (sagTimecardData.ndbEnd != "") {
					sagTimecardData.ndbEnd = me.convertMilitaryToStandard(sagTimecardData.ndbEnd);
				}
				if (sagTimecardData.workStartingTime != "") {
					sagTimecardData.workStartingTime = me.convertMilitaryToStandard(sagTimecardData.workStartingTime);
				}
				if (sagTimecardData.workEndTime != "") {
					sagTimecardData.workEndTime = me.convertMilitaryToStandard(sagTimecardData.workEndTime);
				}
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
		me.loadWorkStatus(unionId);
	},

	loadWorkStatus : function(unionId) {
		var me = this;
		var workStatusStore = me.getStore('workStatusComboList');
		workStatusStore.getProxy().setExtraParams({
			'contractType' : Helper.getCurrentProjectData().contractType,
			'unionId' : unionId,
			'isInternalUser' : Helper.isInternalUser() ? 1 : 0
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
			// load 1DSAG from timecard List screen
			var timecardsView = Ext.ComponentQuery.query('batch-timecard')[0];
			var timecardController = timecardsView.getController();
			var timecardsGrid = timecardController.lookupReference('timecardGrid');
			var timecardListStore = timecardsGrid.getStore();
			var selectedTimecard = me.sagTimecardData.timecardHeaderId != null ? timecardListStore.findRecord('timecardHeaderId', me.sagTimecardData.timecardHeaderId) : timecardsGrid.getSelection()[0];
			// create store for filters hourcard list
			var storeDataOfCurrentPage = timecardListStore;//Ext.create('Ext.data.Store');
			/*Ext.apply(storeDataOfCurrentPage.data, timecardListStore.data);
			storeDataOfCurrentPage.filterBy(function(record) {
				if (type == 'prevFlagged' || type == 'nextFlagged') {
					return record.get('timecardType') == '1DSAG' && record.get('isFlagged') == 1;
				} else {
					return record.get('timecardType') == '1DSAG';
				}

			});*/
			for (var i = 0; i < storeDataOfCurrentPage.data.length; i++ ) {
				var record = storeDataOfCurrentPage.data.items[i];
				if (type == 'prevFlagged' || type == 'nextFlagged') {
					if (record.get('timecardType') != '1DSAG' && record.get('isFlagged') != 1) {
						storeDataOfCurrentPage.data.splice(i,1);
						i--;
					} else if (record.get('timecardType') == '1DSAG' && record.get('isFlagged') != 1) {
						storeDataOfCurrentPage.data.splice(i,1);
						i--;
					}
				} else {
					if (record.get('timecardType') != '1DSAG') {
						storeDataOfCurrentPage.data.splice(i,1);
						i--;
					}
				}
			}
//			timecardListStore.reload();
			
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
		deductionController.isNegativeTimeCard = me.isNegativeTimeCard;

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
		if (me.isNegativeTimeCard == true) {
			deductionController.lookupReference('deleteButton').disable();
			deductionController.lookupReference('saveButton').disable();
		}
		if(Helper.isInternalUser() && (Permission.getIsMasterAdmin() || Permission.isUserAuthorized('CcEditSaveCostCodes_RW', null))){
			deductionController.lookupReference('saveCCButton').show(); 
		}
	},

	onReimbursementsBtnClick : function(btn) {
		var me = this;
		try {
			var expenseView = null;
			expenseView = Ext.create('CapsPay.view.timecard.expense.Expense');
			expenseView.show();
			var expenseViewController = expenseView.getController();
			expenseViewController.crewTimecardController = me;
			expenseViewController.timecardHeaderId = me.sagTimecardData.timecardHeaderId;
			expenseViewController.contractId = me.sagTimecardData.contractId;
			expenseViewController.batchStatus = me.sagTimecardData.batchStatus;
			expenseViewController.defaultExpenseDate = me.lookupReference('startOfWeekField').getValue();
			expenseViewController.isOneDaySag = 1;
			expenseViewController.isNegativeTimeCard = me.isNegativeTimeCard;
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
			if (me.isNegativeTimeCard == true) {
				expenseViewController.lookupReference('deleteButton').disable();
				expenseViewController.lookupReference('saveButton').disable();
			}
			if(Helper.isInternalUser() && (Permission.getIsMasterAdmin() || Permission.isUserAuthorized('CcEditSaveCostCodes_RW', null))){
				expenseViewController.lookupReference('saveCCButton').show();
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
						if (record.sohRuleName != null && !Ext.isEmpty(record.sohRuleName) && record.sohRuleName.toUpperCase() != 'NONE') {
							rulesStore.add({
								'ruleName' : Ext.util.Format.date(record.gridDate + ' ', 'm-d') + ' - SOH Rule - ' + record.sohRuleName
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
		var startOfWeekField = me.lookupReference('startOfWeekField');
		var unionLocalCombo = me.lookupReference('unionLocalCombo');
		var jobTitleCombo = me.lookupReference('jobTitleCombo');
		var dailyPayField = me.lookupReference('dailyPayField');
		var guaranteeHoursField = me.lookupReference('guaranteeHoursField');
		var workStartingTimeField = me.lookupReference('workStartingTimeField');
		var workEndTimeField = me.lookupReference('workEndTimeField');
		var meal1StartField = me.lookupReference('meal1StartField');
		var meal1FinishField = me.lookupReference('meal1FinishField');
		var meal2StartField = me.lookupReference('meal2StartField');
		var meal2FinishField = me.lookupReference('meal2FinishField');
		var ndbStartField = me.lookupReference('ndbStartField');
		var ndbEndField = me.lookupReference('ndbEndField');
		var travelStartBeforeWorkField = me.lookupReference('travelStartBeforeWorkField');
		var travelFinishBeforeWorkField = me.lookupReference('travelFinishBeforeWorkField');
		var travelStartAfterWorkField = me.lookupReference('travelStartAfterWorkField');
		var travelFinishAfterWorkField = me.lookupReference('travelFinishAfterWorkField');
		
		if (startOfWeekField.getRawValue().length < 1) {
			Helper.showMessage('Error', "You must enter a work date", null, Ext.MessageBox.ERROR);
			startOfWeekField.focus();
			return false;
		}
		if (unionLocalCombo.getRawValue().length < 1) {
			Helper.showMessage('Error', "You must select a Local Union", null, Ext.MessageBox.ERROR);
			unionLocalCombo.focus();
			return false;
		}
		if (Ext.isEmpty(jobTitleCombo.getRawValue()) || jobTitleCombo.getRawValue().length < 2) {
			Helper.showMessage('Error', "You must select a Job Title", null, Ext.MessageBox.ERROR);
			jobTitleCombo.focus();
			return false;
		}
		if (dailyPayField.getRawValue().length < 1) {
			Helper.showMessage('Error', "You must enter the daily pay rate", null, Ext.MessageBox.ERROR);
			dailyPayField.focus();
			return false;
		}
		if (me.isNonUnion == 0 && me.getFloatValue(guaranteeHoursField.getValue()) <= 0) {
			Helper.showMessage('Error', "You must enter the guaranteed hours", null, Ext.MessageBox.ERROR);
			guaranteeHoursField.focus();
			return false;
		}

		var workStatusRecord = me.lookupReference('workStatusCombo').getSelectedRecord();
		if (workStatusRecord != null) {
			if (workStartingTimeField.getRawValue().length < 1) {
				Helper.showMessage("Error", "You must enter a starting time", null, Ext.MessageBox.ERROR);
				workStartingTimeField.focus();
				return false;
			}
			if (workEndTimeField.getRawValue().length < 1) {
				Helper.showMessage("Error", "You must enter a dismissal time", null, Ext.MessageBox.ERROR);
				workEndTimeField.focus();
				return false;
			}
			if (me.getFloatValue(workEndTimeField.getValue()) == 0 && me.getFloatValue(workStartingTimeField.getValue()) == 0) {

			} else if (me.getFloatValue(workEndTimeField.getValue()) <= me.getFloatValue(workStartingTimeField.getValue())) {
				Helper.showMessage("Error", "The dismissal time must be after the starting time", null, Ext.MessageBox.ERROR);
				workStartingTimeField.focus();
				return false;
			}
		}
		if (workStatusRecord != null) {
			if ("Work" == workStatusRecord.get('workStatus') || "HOA" == workStatusRecord.get('workStatus')) {
				if (workStartingTimeField.getRawValue().length < 1) {
					Helper.showMessage("Error", "You must enter a starting time", null, Ext.MessageBox.ERROR);
					workStartingTimeField.focus();
					return false;
				}
				if (workEndTimeField.getRawValue().length < 1) {
					Helper.showMessage("Error", "You must enter a dismissal time", null, Ext.MessageBox.ERROR);
					workEndTimeField.focus();
					return false;
				}
				if (me.getFloatValue(workEndTimeField.getValue()) <= me.getFloatValue(workStartingTimeField.getValue())) {
					Helper.showMessage("Error", "The dismissal time must be after the starting time", null, Ext.MessageBox.ERROR);
					workStartingTimeField.focus();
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
				if (me.getFloatValue(workStartingTimeField.getValue()) > 0 || me.getFloatValue(travelStartBeforeWorkField.getValue()) > 0 || me.getFloatValue(travelFinishBeforeWorkField.getValue()) > 0
						|| me.getFloatValue(travelStartAfterWorkField.getValue()) > 0 || me.getFloatValue(travelFinishAfterWorkField.getValue()) > 0 || me.getFloatValue(ndbStartField.getValue()) > 0
						|| me.getFloatValue(ndbEndField.getValue()) > 0 || me.getFloatValue(meal1StartField.getValue()) > 0 || me.getFloatValue(meal1FinishField.getValue()) > 0
						|| me.getFloatValue(meal2StartField.getValue()) > 0 || me.getFloatValue(meal2FinishField.getValue()) > 0 || me.getFloatValue(workEndTimeField.getValue()) > 0) {
					Helper.showMessage("Error", "You must not enter any times for unworked holidays", null, Ext.MessageBox.ERROR);
					workStartingTimeField.focus();
					return false;
				}
			}

		}

		if (meal1StartField.getRawValue().length > 0 || meal1FinishField.getRawValue().length > 0) {
			if (meal1StartField.getRawValue().length < 1) {
				Helper.showMessage("Error", "You must enter a meal 1 start time", null, Ext.MessageBox.ERROR);
				meal1StartField.focus();
				return false;
			}
			if (meal1FinishField.getRawValue().length < 1) {
				Helper.showMessage("Error", "You must enter a meal 1 end time", null, Ext.MessageBox.ERROR);
				meal1FinishField.focus();
				return false;
			}
			if (me.getFloatValue(meal1FinishField.getValue()) <= me.getFloatValue(meal1StartField.getValue())) {
				Helper.showMessage("Error", "The meal 1 end time must be after the meal 1 start time", null, Ext.MessageBox.ERROR);
				meal1FinishField.focus();
				return false;
			}
			if (me.getFloatValue(meal1StartField.getValue()) > 0 && me.getFloatValue(meal1StartField.getValue()) < me.getFloatValue(workStartingTimeField.getValue())) {
				Helper.showMessage("Error", "The meal 1 start time must be after the work start time", null, Ext.MessageBox.ERROR);
				meal1StartField.focus();
				return false;
			}
			if (me.getFloatValue(meal1FinishField.getValue()) > me.getFloatValue(workEndTimeField.getValue())) {
				Helper.showMessage("Error", "The meal 1 end time must be before the work end time", null, Ext.MessageBox.ERROR);
				meal1FinishField.focus();
				return false;
			}
		}

		if (meal2StartField.getRawValue().length > 0 || meal2FinishField.getRawValue().length > 0) {
			if (me.getFloatValue(meal1StartField.getValue()) == 0 || me.getFloatValue(meal1FinishField.getValue()) == 0) {
				Helper.showMessage("Error", "You must enter a meal 1 if a meal 2 is present", null, Ext.MessageBox.ERROR);
				meal1StartField.focus();
				return false;
			}
			if (meal2StartField.getRawValue().length < 1) {
				Helper.showMessage("Error", "You must enter a meal 2 start time", null, Ext.MessageBox.ERROR);
				meal2StartField.focus();
				return false;
			}
			if (meal2FinishField.getRawValue().length < 1) {
				Helper.showMessage("Error", "You must enter a meal 2 end time", null, Ext.MessageBox.ERROR);
				meal2FinishField.focus();
				return false;
			}
			if (me.getFloatValue(meal2FinishField.getValue()) <= me.getFloatValue(meal2StartField.getValue())) {
				Helper.showMessage("Error", "The meal 2 end time must be after the meal 2 start time", null, Ext.MessageBox.ERROR);
				meal2FinishField.focus();
				return false;
			}
			if (me.getFloatValue(meal2StartField.getValue()) > 0 && me.getFloatValue(meal2StartField.getValue()) <= me.getFloatValue(meal1FinishField.getValue())) {
				Helper.showMessage("Error", "The meal 2 start time must be after the Meal 1 end time", null, Ext.MessageBox.ERROR);
				meal2StartField.focus();
				return false;
			}
			if (me.getFloatValue(meal2StartField.getValue()) > 0 && me.getFloatValue(meal2StartField.getValue()) < me.getFloatValue(workStartingTimeField.getValue())) {
				Helper.showMessage("Error", "The meal 2 start time must be after the work start time", null, Ext.MessageBox.ERROR);
				meal2StartField.focus();
				return false;
			}
			if (me.getFloatValue(meal2FinishField.getValue()) > me.getFloatValue(workEndTimeField.getValue())) {
				Helper.showMessage("Error", "The meal 2 end time must be before the work end time", null, Ext.MessageBox.ERROR);
				meal2FinishField.focus();
				return false;
			}
		}

		if (ndbStartField.getRawValue().length > 0 || ndbEndField.getRawValue().length > 0) {
			if (ndbStartField.getRawValue().length < 1) {
				Helper.showMessage("Error", "You must enter an NDB start time", null, Ext.MessageBox.ERROR);
				ndbStartField.focus();
				return false;
			}
			if (ndbEndField.getRawValue().length < 1) {
				Helper.showMessage("Error", "You must enter an NDB end time", null, Ext.MessageBox.ERROR);
				ndbEndField.focus();
				return false;
			}
			if (me.getFloatValue(ndbEndField.getValue()) <= me.getFloatValue(ndbStartField.getValue())) {
				Helper.showMessage("Error", "The NDB end time must be after the NDB start time", null, Ext.MessageBox.ERROR);
				ndbEndField.focus();
				return false;
			}
		}
		var startOfWeek = Ext.Date.format(new Date(startOfWeekField.getRawValue()), 'm/d');

		if (travelStartBeforeWorkField.getRawValue().length > 0 || travelFinishBeforeWorkField.getRawValue().length > 0) {
			if (travelStartBeforeWorkField.getRawValue().length < 1) {
				Helper.showMessage("Error", "You must enter a 'travel before work' start time", null, Ext.MessageBox.ERROR);
				travelStartBeforeWorkField.focus();
				return false;
			}
			if (travelFinishBeforeWorkField.getRawValue().length < 1) {
				Helper.showMessage("Error", "You must enter a 'travel before work' end time", null, Ext.MessageBox.ERROR);
				travelFinishBeforeWorkField.focus();
				return false;
			}
			if (me.getFloatValue(travelFinishBeforeWorkField.getValue()) > 0 && me.getFloatValue(travelFinishBeforeWorkField.getValue()) <= me.getFloatValue(travelStartBeforeWorkField.getValue())) {
				Helper.showMessage("Error", "The 'travel before work' end time must be after the 'travel before work' start time", null, Ext.MessageBox.ERROR);
				travelFinishBeforeWorkField.focus();
				return false;
			}
			if (me.getFloatValue(travelStartBeforeWorkField.getValue()) > 0 && me.getFloatValue(workStartingTimeField.getValue()) <= me.getFloatValue(travelStartBeforeWorkField.getValue())) {
				Helper.showMessage("Error", "The 'travel before work' start time must be before the work start time", null, Ext.MessageBox.ERROR);
				travelStartBeforeWorkField.focus();
				return false;
			}
			if (me.getFloatValue(travelFinishBeforeWorkField.getValue()) > 0 && me.getFloatValue(workStartingTimeField.getValue()) < me.getFloatValue(travelFinishBeforeWorkField.getValue())) {
				Helper.showMessage("Error", "The 'travel before work' end time must be before or equal to the work start time", null, Ext.MessageBox.ERROR);
				travelFinishBeforeWorkField.focus();
				return false;
			}
			if (me.getFloatValue(travelFinishBeforeWorkField.getValue()) > 0 && me.getFloatValue(workStartingTimeField.getValue()) > me.getFloatValue(travelFinishBeforeWorkField.getValue())) {
				if (me.getFloatValue(travelFinishBeforeWorkField.getValue()) > 0 && me.getFloatValue(workStartingTimeField.getValue()) != me.getFloatValue(travelFinishBeforeWorkField.getValue())) {
					Helper.showMessage("Warning", "THERE ARE GAPS IN TIME PUNCHES ON " + startOfWeek + ". PLEASE CORRECT TIME PUNCHES, OTHERWISE GAP(S) WILL BE PAID AS TIME WORKED", null, Ext.MessageBox.ALERT);
				}
			}
		}

		if (travelStartAfterWorkField.getRawValue().length > 0 || travelFinishAfterWorkField.getRawValue().length > 0) {
			if (travelStartAfterWorkField.getRawValue().length < 1) {
				Helper.showMessage("Error", "You must enter a 'travel after work' start time", null, Ext.MessageBox.ERROR);
				travelStartAfterWorkField.focus();
				return false;
			}
			if (travelFinishAfterWorkField.getRawValue().length < 1) {
				Helper.showMessage("Error", "You must enter a 'travel after work' end time", null, Ext.MessageBox.ERROR);
				travelFinishAfterWorkField.focus();
				return false;
			}
			if (me.getFloatValue(travelStartAfterWorkField.getValue()) > 0 && me.getFloatValue(travelFinishAfterWorkField.getValue()) <= me.getFloatValue(travelStartAfterWorkField.getValue())) {
				Helper.showMessage("Error", "The 'travel after work' start time must be before the 'travel after work' end time", null, Ext.MessageBox.ERROR);
				travelStartAfterWorkField.focus();
				return false;
			}
			if (me.getFloatValue(travelStartAfterWorkField.getValue()) > 0 && me.getFloatValue(travelStartAfterWorkField.getValue()) < me.getFloatValue(workEndTimeField.getValue())) {
				Helper.showMessage("Error", "The 'travel after work' start time must be after or equal to the work dismissal time", null, Ext.MessageBox.ERROR);
				travelStartAfterWorkField.focus();
				return false;
			}
			if (me.getFloatValue(travelFinishAfterWorkField.getValue()) > 0 && me.getFloatValue(travelFinishAfterWorkField.getValue()) <= me.getFloatValue(workEndTimeField.getValue())) {
				Helper.showMessage("Error", "The 'travel after work' end time must be after the work dismissal time", null, Ext.MessageBox.ERROR);
				travelStartAfterWorkField.focus();
				return false;
			}
			if (me.getFloatValue(travelStartAfterWorkField.getValue()) > 0 && me.getFloatValue(travelStartAfterWorkField.getValue()) > me.getFloatValue(workEndTimeField.getValue())) {
				if (me.getFloatValue(travelFinishAfterWorkField.getValue()) > 0 && me.getFloatValue(travelFinishAfterWorkField.getValue()) != me.getFloatValue(workEndTimeField.getValue())) {
					Helper.showMessage("Warning", "THERE ARE GAPS IN TIME PUNCHES ON " + startOfWeek + ". PLEASE CORRECT TIME PUNCHES, OTHERWISE GAP(S) WILL BE PAID AS TIME WORKED", null, Ext.MessageBox.ALERT);
				}
			}
		}
		
		if (me.sagTimecardData.employeeTypeName != 'W2' && me.sagTimecardData.employeeTypeName != 'CORP' && Helper.getEorId() == 1) {
			var jobDescription = me.lookupReference('jobTitleCombo').getRawValue();
			if (me.sagTimecardData.workCountry != 'US') {
				me.isForeignLocation = 'NRA Employees with Foreign Location is not allowed';
			}
			if ((jobDescription != null && jobDescription.indexOf("FOREIGN") != -1)) {
				me.isForeignTitle = 'NRA Employees with Foreign Title is not allowed';
			}
		}

		return true;
	},

	getFloatValue : function(value) {
		var me = this;
		var toggle = this.lookupReference('oneDayTimeFormatToggle');
		var activeVal = toggle ? toggle.getValue() : null;
		if (Ext.isArray(activeVal)) activeVal = activeVal[0];

		if (Ext.isEmpty(value)) {
			return 0;
		}
		value = String(value).trim();
		if (activeVal == 0) {
			if (/^\d+\.\d+$/.test(value)) {
				return parseFloat(value);
			}
		} else {
			if (/^\d{1,2}:\d{2}$/.test(value)) {
				var parts = value.split(':');
				var hours = parseInt(parts[0], 10);
				var minutes = parseInt(parts[1], 10);
				return hours + (minutes / 60);
			}
		}
		return parseFloat(value) || 0;
	},
	
	onW4InfoBtnClick :function(btn) {
		var me = this;
		var eorEmployeeId = me.sagTimecardData.eorEmployeeId;
		var currentEmployee = me.sagTimecardData.lastName + ', ' + me.sagTimecardData.firstName;
		var w4InfoWindow = Ext.create('CapsPay.view.timecard.w4info.W4Info');
		if (me.sagTimecardData != null && eorEmployeeId != null) {
			var timecardW4InfoController = w4InfoWindow.getController();
			timecardW4InfoController.eorEmployeeId = eorEmployeeId;
			timecardW4InfoController.currentEmployee = currentEmployee;
			timecardW4InfoController.getW4InfoDetails(eorEmployeeId, currentEmployee);
		}
	},
	
	onAddClicked : function(btn){
		var me = this;
		var grossRoundValue=parseFloat(me.lookupReference('grossRoundValue').getValue());
		if(grossRoundValue < 0.25){
			var countValue =(grossRoundValue + 0.01).toFixed(2);
			me.lookupReference('grossRoundValue').setValue(countValue);
			me.lookupReference('grossSubButton').enable();
			if(countValue == 0.25)me.lookupReference('grossAddButton').disable();
		}		
	},
	
	onSubClicked : function(btn){
		var me = this;
		var grossRoundValue=parseFloat(me.lookupReference('grossRoundValue').getValue());
		if(grossRoundValue > -0.25){
			var countValue =(grossRoundValue - 0.01).toFixed(2);
			me.lookupReference('grossRoundValue').setValue(countValue);
			me.lookupReference('grossAddButton').enable();
			if(countValue == -0.25)me.lookupReference('grossSubButton').disable();
		}	
	},

	onEOREmpBtnClick : function(btn) {
		var me = this;
		var eorEmployeeId = me.lookupReference('eorEmployeeIdField').getValue();
		var ssn = me.lookupReference('ssnField').getValue();
		var tabPanel = Ext.ComponentQuery.query('#centerTabPanelItemId')[0];
		if (eorEmployeeId && eorEmployeeId != 0) {
			// get the tabitem and remove it from tabpanel after eor change
			var employeeTab = Ext.ComponentQuery.query('eor-eoremployee', tabPanel)[0];
			if (employeeTab != undefined) {
				tabPanel.remove(employeeTab);
			}
			// To opens Eor Employee screen
			Helper.showScreen("EOR Employee", "EOR Employee", "table-icon", 'eor-eoremployee', me, false, eorEmployeeId);
			var employeeInquiryView = Ext.ComponentQuery.query('eor-eoremployee')[0];
			var employeeInquiryViewController = employeeInquiryView.getController();
			employeeInquiryViewController.lookupReference('txtEorEmployeeId').setValue(eorEmployeeId);
			employeeInquiryViewController.lookupReference('txtSSN').setValue(ssn);
			employeeInquiryViewController.loadEorEmployeeData();
			employeeInquiryViewController.loadEorEmployeeDataNoteTabList();
			employeeInquiryViewController.lookupReference('empSearchCombo').setValue('SSN');
			employeeInquiryViewController.lookupReference('txtSSN').focus();
		} else {
			Helper.showMessage('No Employee', 'No EOR Employee found with this SSN ' + me.lookupReference('ssnField').getValue() + '.', null, Ext.MessageBox.ERROR);
		}
	},

	onEmpSearchComboSelect : function(cmb, record, eOpts) {
		var me = this;
		var empSearch = cmb.getValue();
		var txtSSN = me.lookupReference('txtSSN');
		var txtEmployee = me.lookupReference('txtEmployee');
		var txtEmployee1 = me.lookupReference('txtEmployee1');
		if (empSearch == 'SSN') {
			txtSSN.show();
			txtEmployee.hide();
			txtEmployee1.hide();
			txtSSN.reset();
			me.onFocusAfterEmpSearch(txtSSN);
		} else if (empSearch == 'SSN4LastName' || empSearch == 'Names') {
			txtSSN.hide();
			txtEmployee.show();
			txtEmployee1.show();
			txtEmployee.reset();
			txtEmployee1.reset();
			me.onFocusAfterEmpSearch(txtEmployee);
		} else if (empSearch == 'Phone' || empSearch == 'Corp' || empSearch == 'CorpFedId' || empSearch == 'ETCEmployeeID'||empSearch == 'clientEmployeeAlternateID') {
			txtSSN.hide();
			txtEmployee.show();
			txtEmployee1.hide();
			txtEmployee.reset();
			me.onFocusAfterEmpSearch(txtEmployee);
		}
	},

	onFocusAfterEmpSearch : function(txtfield) {
		Ext.Function.defer(function(){
			txtfield.focus();
		}, 100);
	},

	onTimeFormatChanged: function() {
		var me = this;
		var meal1StartField = me.lookupReference('meal1StartField').getValue();
		var mealConvertedValue = me.convertTimeEntry(meal1StartField);
		if (mealConvertedValue != undefined) {
			me.lookupReference('meal1StartField').setValue(mealConvertedValue);
		}

		var meal1FinishField = me.lookupReference('meal1FinishField').getValue();
		var mealFConvertedValue = me.convertTimeEntry(meal1FinishField);
		if (mealFConvertedValue != undefined) {
			me.lookupReference('meal1FinishField').setValue(mealFConvertedValue);
		}

		var meal2StartField = me.lookupReference('meal2StartField').getValue();
		var meal2ConValue = me.convertTimeEntry(meal2StartField);
		if (meal2ConValue != undefined) {
			me.lookupReference('meal2StartField').setValue(meal2ConValue);
		}

		var meal2FinishField = me.lookupReference('meal2FinishField').getValue();
		var meal2FConValue = me.convertTimeEntry(meal2FinishField);
		if (meal2FConValue != undefined) {
			me.lookupReference('meal2FinishField').setValue(meal2FConValue);
		}

		var travelStartBeforeWorkField = me.lookupReference('travelStartBeforeWorkField').getValue();
		var travelStartConValue = me.convertTimeEntry(travelStartBeforeWorkField);
		if (travelStartConValue != undefined) {
			me.lookupReference('travelStartBeforeWorkField').setValue(travelStartConValue);
		}

		var travelFinishBeforeWorkField = me.lookupReference('travelFinishBeforeWorkField').getValue();
		var travelFinishConValue = me.convertTimeEntry(travelFinishBeforeWorkField);
		if (travelFinishConValue != undefined) {
			me.lookupReference('travelFinishBeforeWorkField').setValue(travelFinishConValue);
		}

		var travelStartAfterWorkField = me.lookupReference('travelStartAfterWorkField').getValue();
		var travelStartAfterConValue = me.convertTimeEntry(travelStartAfterWorkField);
		if (travelStartAfterConValue != undefined) {
			me.lookupReference('travelStartAfterWorkField').setValue(travelStartAfterConValue);
		}

		var travelFinishAfterWorkField = me.lookupReference('travelFinishAfterWorkField').getValue();
		var travelFinishAfterConValue = me.convertTimeEntry(travelFinishAfterWorkField);
		if (travelFinishAfterConValue != undefined) {
			me.lookupReference('travelFinishAfterWorkField').setValue(travelFinishAfterConValue);
		}

		var ndbStartField = me.lookupReference('ndbStartField').getValue();
		var ndbStartConValue = me.convertTimeEntry(ndbStartField);
		if (ndbStartConValue != undefined) {
			me.lookupReference('ndbStartField').setValue(ndbStartConValue);
		}

		var ndbEndField = me.lookupReference('ndbEndField').getValue();
		var ndbEndConValue = me.convertTimeEntry(ndbEndField);
		if (ndbEndConValue != undefined) {
			me.lookupReference('ndbEndField').setValue(ndbEndConValue);
		}

		var workStartingTimeField = me.lookupReference('workStartingTimeField').getValue();
		var workStartingConValue = me.convertTimeEntry(workStartingTimeField);
		if(workStartingConValue != undefined) {
			me.lookupReference('workStartingTimeField').setValue(workStartingConValue);
		}

		var workEndTimeField = me.lookupReference('workEndTimeField').getValue();
		var workEndConValue = me.convertTimeEntry(workEndTimeField);
		if (workEndConValue != undefined) {
			me.lookupReference('workEndTimeField').setValue(workEndConValue);
		}
	},

	convertTimeEntry : function(val) {
		var toggle = this.lookupReference('oneDayTimeFormatToggle');
		var activeVal = toggle ? toggle.getValue() : null;
		if (Ext.isArray(activeVal)) activeVal = activeVal[0];
		if (val != '') {
			if (activeVal == 1) {
				// Standard (Clock)
				if (val != 0) {
					var convertedValue;
					if (/^\d+(\.\d+)?$/.test(val)) {
						// If user entered decimal → convert to HH:mm
						var num = parseFloat(val);
						var hours = Math.floor(num);
						var minutes = Math.round((num - hours) * 60);
						convertedValue =
							Ext.String.leftPad(hours, 2, '0') + ':' +
							Ext.String.leftPad(minutes, 2, '0');
					} else if (val.indexOf(':') === -1 && val.indexOf('.') === -1) {
						// If user just typed e.g. 730 → convert to 07:30
						if (/^\d{3,4}$/.test(val)) {
							var h = val.length === 3 ? val.substr(0, 1) : val.substr(0, 2);
							var m = val.length === 3 ? val.substr(1, 2) : val.substr(2, 2);
							convertedValue =
								Ext.String.leftPad(h, 2, '0') + ':' +
								Ext.String.leftPad(m, 2, '0');
						} else {
							convertedValue = val + ':'; // fallback
						}
					}
					return convertedValue;
				} else {
					return 0;
				}
				// else already looks like HH:mm → leave it alone
			} else {
				// Military (Decimal)
				var convertedMiltValue;
				if (val.indexOf(':') !== -1) {
					// Convert HH:mm to decimal
					var parts = val.split(':');
					var h = parseInt(parts[0], 10) || 0;
					var m = parseInt(parts[1], 10) || 0;
					var decimal = h + m / 60;
					convertedMiltValue = decimal.toFixed(2); // strip .00
				} else {
					// Normalize decimals
					var num = parseFloat(val);
					if (!isNaN(num)) {
						convertedMiltValue = num.toFixed(2).replace(/\.00$/, '');
					}
				}
				return convertedMiltValue;
			}
		}
	},
	
	validateAndFormatTime: function(value, field, applyFormatting) {
		var me = this;
		if (!field || value == null || value === '') {
			field.clearInvalid();
			return true;
		}

		value = String(value).trim();

		var toggle = this.lookupReference('oneDayTimeFormatToggle');
		var activeVal = toggle ? toggle.getValue() : 0; // 1 = Standard, 0 = Military
		if (Ext.isArray(activeVal)) activeVal = activeVal[0];

		var maxValue = field.maxValue != null ? parseFloat(field.maxValue) : null;
		var minValue = field.minValue != null ? parseFloat(field.minValue) : null;

		// normalize 4-digit numeric to time
		if (/^\d{4}$/.test(value)) {
			var h = value.slice(0, value.length - 2);
			var m = value.slice(-2);
			if (activeVal == 1) {
				value = Ext.String.leftPad(h, 2, '0') + ':' + Ext.String.leftPad(m, 2, '0');
			} else {
				value = parseInt(h, 10) + '.' + m;
			}
			if (applyFormatting) field.setValue(value);
		}

		// convert pure digits like "9" or "930"
		if (/^\d+$/.test(value)) {
			value = String(parseInt(value, 10));
			if (activeVal == 1) {
				if (value.length > 2) value = value.slice(0, -2) + ':' + value.slice(-2);
				else value = value + ':00';
			} else {
				if (value.length > 2) value = value.slice(0, -2) + '.' + value.slice(-2);
				else value = value + '.00';
			}
			if (applyFormatting) field.setValue(value);
		}

		// ===============================
		// ===== STANDARD TIME (HH:mm) ===
		// ===============================
		if (activeVal == 1) {
			if (value.indexOf('.') !== -1) {
				field.markInvalid("Invalid Time Format.");
				return "Invalid Time Format.";
			}

			var regex = /^\d{1,2}:\d{2}$/;
			if (!regex.test(value)) {
				field.markInvalid("Invalid Time Format.");
				return "Invalid Time Format.";
			}

			var parts = value.split(':');
			var hour = parseInt(parts[0], 10);
			var minute = parseInt(parts[1], 10);

			if (isNaN(hour) || isNaN(minute) || minute > 59) {
				field.markInvalid("Invalid Time Format.");
				return "Invalid Time Format.";
			}

			// apply max/min validations if defined
			if (maxValue != null) {
				if (hour > maxValue || (hour === maxValue && minute > 0)) {
					field.markInvalid("Invalid Time Format.");
					return "Invalid Time Format.";
				}
			}
			if (minValue != null) {
				if (hour < minValue) {
					field.markInvalid("Invalid Time Format.");
					return "Invalid Time Format.";
				}
			}

			// reformat cleanly
			if (applyFormatting) {
				var formatted = Ext.String.leftPad(hour, 2, '0') + ':' + Ext.String.leftPad(minute, 2, '0');
				field.setValue(formatted);
			}

			field.clearInvalid();
			return true;
		}

			// ===============================
			// ===== MILITARY DECIMAL ========
		// ===============================
		else {
			if (value.indexOf(':') !== -1) {
				field.markInvalid("Invalid Time Format.");
				return "Invalid Time Format.";
			}

			var decimalRegex = /^\d+(\.\d{0,2})?$/;
			if (!decimalRegex.test(value)) {
				field.markInvalid("Invalid Time Format.");
				return "Invalid Time Format.";
			}

			if (value.indexOf('.') === -1) {
				if (value.length === 1) value = value + '.00';
				else if (value.length === 2) value = parseInt(value, 10) + '.00';
				else value = parseInt(value, 10) + '.00';
				if (applyFormatting) field.setValue(value);
			}

			var parts = value.split('.');
			var hourPart = parseInt(parts[0], 10);
			var decimalPart = parts.length > 1 ? parts[1] : "00";

			if (decimalPart.length === 1) decimalPart += '0';

			var allowedMinuteDecimals = [
				"00", "02", "03", "05", "07", "08", "10", "12", "13", "15", "17", "18", "20", "22", "23",
				"25", "27", "28", "30", "32", "33", "35", "37", "38", "40", "42", "43", "45", "47", "48",
				"50", "52", "53", "55", "57", "58", "60", "62", "63", "65", "67", "68", "70", "72", "73",
				"75", "77", "78", "80", "82", "83", "85", "87", "88", "90", "92", "93", "95", "97", "98"
			];

			if (allowedMinuteDecimals.indexOf(decimalPart) === -1) {
				field.markInvalid("Invalid Time Format.");
				return "Invalid Time Format.";
			}

			if (maxValue != null) {
				var numericValue = parseFloat(hourPart + '.' + decimalPart);
				if (numericValue > maxValue) {
					field.markInvalid("Invalid Time Format.");
					return "Invalid Time Format.";
				}
			}

			if (minValue != null && hourPart < minValue) {
				field.markInvalid("Invalid Time Format.");
				return "Invalid Time Format.";
			}

			if (applyFormatting) field.setValue(hourPart + '.' + decimalPart);
			field.clearInvalid();
			return true;
		}
	},

	markInvalid : function(field, message) {
		if (!field) return;

		if (field.setValue) {
			field.setValue(''); // clear input
		}
		// mark the field visually invalid
		if (field.markInvalid) {
			field.markInvalid(message);
		} else if (field.setActiveError) {
			field.setActiveError(message);
		}
	},

	clearInvalid : function(field) {
		if (field.clearInvalid) field.clearInvalid();
		else if (field.unsetActiveError) field.unsetActiveError();
	},

	convertStandardTimeToMilitery : function(value) {
		var me = this;
		if (!value) return '';

		// Expect input like "07:30" or "7:05"
		var parts = value.split(':');
		if (parts.length !== 2) {
			return value; // not a valid clock format, just return it
		}

		var h = parseInt(parts[0], 10) || 0;
		var m = parseInt(parts[1], 10) || 0;

		// Decimal hours = hours + minutes/60
		var decimal = h + (m / 60);

		// Format to 2 decimal places, strip trailing .00
		return decimal.toFixed(2).replace(/\.00$/, '');
	},

	convertMilitaryToStandard : function(decimalTime) {
		if (decimalTime == null || decimalTime === '') return '';

		var num = parseFloat(decimalTime);
		if (isNaN(num)) return decimalTime;

		var hours = Math.floor(num);
		var minutes = Math.round((num - hours) * 60);

		return Ext.String.leftPad(hours, 2, '0') + ':' +
			Ext.String.leftPad(minutes, 2, '0');
	},

	showTimeConversionPopup: function(message, options) {
		var me = this;
		options = options || {};
		var showChartInitially = !!options.showChartImmediately;

		// Only show warning message when not opened from tooltip
		if (!showChartInitially) {
			message = message || 'Invalid time entry, Please refer to the Time conversion chart';
		} else {
			message = ''; // no message for tooltip click
		}

		var win = Ext.getCmp('timeConversionPopup');

		if (!win) {
			// --- CHART PANEL (scrollable) ---
			var chartPanel = Ext.create('Ext.panel.Panel', {
				itemId: 'chartPanel',
				html: me.buildTimeConversionHtml(),
				bodyPadding: 10,
				border: false,
				autoScroll: true,     // (Ext 4/5)
				flex: 1,              // IMPORTANT so it grows & scrolls
				hidden: !showChartInitially
			});

			// --- MESSAGE PANEL ---
			var htmlMsg = '';
			if (message) htmlMsg += Ext.String.htmlEncode(message);
			if (!showChartInitially) htmlMsg += '<br/><br/><a href="#" class="open-time-chart">Time Conversion Chart</a>';

			var msgPanel = Ext.create('Ext.panel.Panel', {
				itemId: 'msgPanel',
				html: htmlMsg,
				bodyPadding: '6 8 4 8',
				border: false,
				height: htmlMsg ? 50 : 0,
				hidden: !htmlMsg
			});

			// --- WINDOW ---
			win = Ext.create('Ext.window.Window', {
				id: 'timeConversionPopup',
				title: 'Time Conversion Chart',
				width: 600,
				height: 520,             // Fix height for scroll
				modal: true,
				resizable: true,
				layout: 'fit',
				items: [{
					xtype: 'container',
					layout: {type: 'vbox', align: 'stretch'},
					items: [msgPanel, chartPanel]
				}],
				listeners: {
					afterrender: function (w) {
						// delegate hyperlink click → reveal chart
						w.getEl().on('click', function (e, t) {
							var el = Ext.get(t);
							if (el.hasCls('open-time-chart') || el.up('.open-time-chart')) {
								var cp = w.down('#chartPanel');
								if (cp) {
									cp.show();
									w.doLayout();   // ✅ recalc layout so scroll works
								}
								e.stopEvent();
							}
						}, null, {delegate: 'a.open-time-chart'});
					}
				},
				buttons: [{
					text: 'Close',
					handler: function () {
						win.close();
					}
				}]
			});

		} else {
			// --- UPDATE EXISTING WINDOW ---
			var chartPanel = win.down('#chartPanel');
			var msgPanel = win.down('#msgPanel');

			if (chartPanel) {
				chartPanel.update(me.buildTimeConversionHtml());
				chartPanel.setVisible(showChartInitially);
			}
			if (msgPanel) {
				var htmlMsg = '';
				if (message) htmlMsg += Ext.String.htmlEncode(message);
				if (!showChartInitially) {
					htmlMsg += '<br/><br/><a href="#" class="open-time-chart">Time Conversion Chart</a>';
				}
				msgPanel.update(htmlMsg);
				msgPanel.setVisible(!!htmlMsg);
			}
			win.doLayout();
		}

		win.show();
		win.center();
	},



// Helper: build HTML for Time Conversion Chart
	buildTimeConversionHtml: function() {
		var allowedMinuteDecimals = [
			"02","03","05","07","08","10","12","13","15","17","18","20","22","23",
			"25","27","28","30","32","33","35","37","38","40","42","43","45","47","48",
			"50","52","53","55","57","58","60","62","63","65","67","68","70","72","73",
			"75","77","78","80","82","83","85","87","88","90","92","93","95","97","98"
		];

		var rows = [];

		// Main title
		rows.push('<div style="padding-bottom:8px; text-align:center; font-weight:bold;font-size:20px;">Time Conversion Chart – Minutes to Decimal Hours</div>');
		rows.push('<div style="padding-bottom:8px; text-align:center; font-weight:bold;font-size:16px;">How to enter in & out times by the minute in CAPS Pay:</div>');
		// CSS for sticky headers and styling
		rows.push(
			'<style>' +
			'.time-chart-table { width:100%; border-collapse:collapse; }' +
			'.time-chart-table thead tr th { position: sticky; top: 0; background: #fff; z-index: 5; }' +
			'.time-chart-table thead tr.header2 th { top: 28px; background: #fff; z-index: 4; }' +

			// center everything
			'.time-chart-table th, .time-chart-table td { text-align: center; }' +

			// styling for the red labels row (header1)
			'.time-chart-table thead tr.header1 th { color: #b30000; font-size:15px; font-weight:700; padding:8px; border-bottom:1px solid #ddd; }' +

			// styling for the column headers (header2)
			'.time-chart-table thead tr.header2 th { padding:8px; border-bottom:2px solid #ddd; }' +

			// tbody rows
			'.time-chart-table tbody td { padding:6px; border-bottom:1px solid #f2f2f2; }' +
			'</style>'
		);

		// table start
		rows.push('<table class="time-chart-table">');

		// Thead: header1 has two ths (one per column) so red labels align above each column.
		rows.push(
			'<thead>' +

			// Red labels aligned per column
			'<tr class="header1">' +
			'<th>Standard Time (Clock)</th>' +
			'<th>Military Time (Decimal)</th>' +
			'</tr>' +

			// Column headers (Minutes / Decimal)
			'<tr class="header2">' +
			'<th>Minutes</th>' +
			'<th>Decimal</th>' +
			'</tr>' +

			'</thead>'
		);

		rows.push('<tbody>');

		for (var i = 0; i < allowedMinuteDecimals.length; i++) {
			var dp = parseInt(allowedMinuteDecimals[i], 10);
			// convert hundredths to minutes roughly (for display)
			var mins = Math.round((dp / 100) * 60);
			var mm = Ext.String.leftPad(String(mins), 2, '0');

			rows.push(
				'<tr>' +
				'<td>' + mm + ' min</td>' +
				'<td>.' + Ext.String.leftPad(allowedMinuteDecimals[i], 2, '0') + '</td>' +
				'</tr>'
			);
		}

		rows.push('</tbody></table>');
		return rows.join('');
	},

	/**
	 * Shows/hides tracking key columns in the totals grid based on project configuration.
	 * Modeled after CrewTimecardController.setTrackingKeysColumn.
	 */
	setTotalsTrackingKeysColumns : function() {
		var me = this;
		try {
			var trackingKeyInfo = Helper.getCurrentTrackingKeyData();
			for (var i = 1; i <= 10; i++) {
				var col = me.lookupReference('totalsTk' + i + 'Column');
				if (col) {
					if (trackingKeyInfo && trackingKeyInfo['tk' + i + 'Allow'] == 1
							&& !(trackingKeyInfo.setName && trackingKeyInfo.setName.toUpperCase() === 'NONE')) {
						var headerText = trackingKeyInfo['tk' + i + 'Name'];
						if (trackingKeyInfo['tk' + i + 'Req'] != null && trackingKeyInfo['tk' + i + 'Req'] == 1) {
							headerText = headerText + ' *';
						}
						col.setText(headerText);
						col.show();
					} else {
						col.hide();
					}
				}
			}
		} catch (e) {
			Ext.log.error(me.$className + ': Unhandled Exception: ', e.description || e.message);
			throw e;
		}
	},

	/**
	 * Handler for Save COA button click.
	 * Collects modified totals grid rows and sends a bulk update to the backend.
	 */
	onUpdateCoAClick : function() {
		var me = this;
		var totalsStore = me.lookupReference('totalsGrid').getStore();
		var trackingKeyInfo = Helper.getCurrentTrackingKeyData();

		// Collect only modified non-TOTAL rows
		var modifiedRecords = totalsStore.getModifiedRecords();
		var updateList = [];
		for (var i = 0; i < modifiedRecords.length; i++) {
			var rec = modifiedRecords[i];
			if (rec.get('sourceType') === 'TOTAL') {
				continue;
			}

			// Parse sourceIds from comma-separated string to array of numbers
			var sourceIdsList = [];
			if (rec.get('sourceIds')) {
				sourceIdsList = rec.get('sourceIds').split(',').map(function(id) {
					return parseInt(id.trim(), 10);
				});
			}

			updateList.push({
				timecardHeaderId : me.sagTimecardData.timecardHeaderId,
				sourceType : rec.get('sourceType'),
				sourceIds : sourceIdsList,
				tk1Val : rec.get('tk1Val') || null,
				tk2Val : rec.get('tk2Val') || null,
				tk3Val : rec.get('tk3Val') || null,
				tk4Val : rec.get('tk4Val') || null,
				tk5Val : rec.get('tk5Val') || null,
				tk6Val : rec.get('tk6Val') || null,
				tk7Val : rec.get('tk7Val') || null,
				tk8Val : rec.get('tk8Val') || null,
				tk9Val : rec.get('tk9Val') || null,
				tk10Val : rec.get('tk10Val') || null,
				updatedBy : Helper.getLoginUserId()
			});
		}

		if (updateList.length === 0) {
			Helper.showMessage('Info', 'No tracking key changes to update.', null, Ext.MessageBox.INFO);
			return;
		}

		// Validate required tracking keys and character format on modified rows only
		var errorList = [];
		if (trackingKeyInfo && !(trackingKeyInfo.setName && trackingKeyInfo.setName.toUpperCase() === 'NONE')) {
			// Determine allowed character pattern
			if (Helper.getCurrentClientData().isAllowSpecialCharacterTKValues == null) {
				Helper.getCurrentClientData().isAllowSpecialCharacterTKValues = 0;
			}
			var charRegExp;
			if (Helper.getCurrentProjectData().isAllowSpecialCharacterTKValues == 0
					&& Helper.getCurrentClientData().isAllowSpecialCharacterTKValues == 0) {
				charRegExp = /^[a-zA-Z0-9]*$/;
			} else {
				charRegExp = /^[-a-zA-Z0-9._]*$/;
			}

			for (var r = 0; r < modifiedRecords.length; r++) {
				var valRec = modifiedRecords[r];
				if (valRec.get('sourceType') === 'TOTAL') {
					continue;
				}
				var rowLabel = valRec.get('keyField');
				for (var j = 1; j <= 10; j++) {
					if (trackingKeyInfo['tk' + j + 'Allow'] == 1) {
						var tkName = trackingKeyInfo['tk' + j + 'Name'];
						var tkVal = valRec.get('tk' + j + 'Val');
						if (trackingKeyInfo['tk' + j + 'Req'] == 1
								&& (tkVal == null || tkVal.trim().length <= 0)) {
							errorList.push(tkName + ' is required on ' + rowLabel);
						} else if (tkVal != null && tkVal.trim().length > 0 && !charRegExp.test(tkVal)) {
							errorList.push('Please enter valid ' + tkName + ' on ' + rowLabel);
						}
					}
				}
			}
		}

		if (errorList.length > 0) {
			Helper.showMessage('Validation Error', errorList.join('<br>'), null, Ext.MessageBox.ERROR);
			return;
		}

		Helper.showProgressWin('Saving...', 'Please wait...');

		Ext.Ajax.request({
			url : 'oneDaySagTimecardController/updateBulkTotalTrackingKeys',
			method : 'POST',
			jsonData : updateList,
			success : function(response) {
				var result = Ext.decode(response.responseText);
				if (result && result.success) {
					Helper.showProgressWin('Loading...', 'Please wait...');
					me.loadSagOrExtraExistingTimecard(me.timecardHeaderId, me.timecardType, 'Read');
				} else {
					Ext.MessageBox.hide();
					Helper.showMessage('Error', result.message || 'Failed to update tracking keys.', null, Ext.MessageBox.ERROR);
				}
			},
			failure : function(response) {
				Ext.MessageBox.hide();
				Helper.showMessage('Error', 'Failed to update tracking keys. Please try again.', null, Ext.MessageBox.ERROR);
			}
		});
	}
});
