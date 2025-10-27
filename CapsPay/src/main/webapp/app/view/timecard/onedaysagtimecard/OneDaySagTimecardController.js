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
	},
	
	onRetainTimesForNextTimecardBtnClick : function() {
		var me = this;
		me.lookupReference('employeeDetailPanel').show();
		me.lookupReference('txtSSN').reset();
		me.lookupReference('oneDaySagVoucherForm').disable();
		me.timecardHeaderId = null;
		me.lookupReference('employeeInformationForm').reset();
		me.lookupReference('totalsGrid').getStore().removeAll();
		me.lookupReference('txtNotes').setValue('');
		me.lookupReference('textIdReference').setValue(null);
		me.lookupReference('txtEstimatedGross').setValue(0);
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
				oneDaySagHeaderDto.isClientUser = Helper.isClientUser() == true ? 1 : 0;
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

		if (sagTimecardData.totalEmployeeGross < 0 || sagTimecardData.isPensionAdjustment == 1) {
			me.isNegativeTimeCard = true;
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
		if (Ext.isEmpty(value)) {
			return 0;
		} else {
			return parseFloat(value);
		}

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
	}

});
