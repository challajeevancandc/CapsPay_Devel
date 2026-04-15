/*
 * Hour Timecard  viewController
 * @author kshahu
 * */

Ext.define('CapsPay.view.mainview.batch.timecards.hourtimecard.HourTimecardController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.batch-hourtimecard-viewctrl',
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	requires : ['CapsPay.view.common.eoremployeesearch.EorEmployeeSearch', 'CapsPay.view.timecard.fringe.Fringe',
				'CapsPay.view.timecard.deduction.Deduction', 'CapsPay.view.mainview.batch.timecards.hourtimecard.PayTypeSearchWindow',
				'CapsPay.model.timecard.PayType','CapsPay.view.mainview.batch.timecards.hourtimecard.TaxOverrideWindowController',
				'CapsPay.model.timecard.HourTimecard', 'CapsPay.view.mainview.batch.timecards.hourtimecard.TotalWindow',
				'CapsPay.view.mainview.batch.timecards.hourtimecard.TaxOverrideWindow' ,'CapsPay.view.timecard.fringe.FringeErrorWindow',
				'CapsPay.model.eor.Agent', 'Ext.data.Store','CapsPay.view.mainview.batch.timecards.MessagesListStore',
				'CapsPay.view.common.noteschatpanel.NotesChatPanel','CapsPay.store.NotesStore'],
	hourcardHeaderDetail : null,
	modifiedRecords : [],
	isEnableFringes : true,
	payTypeInformation : null,
	timecardHeaderId : null,
	defaultContractId : null,
	defaultPayRate : null,
	eorEmployeeId : null,
	keepHourcardGrossList : null,
	prevTypeCardTypeId : null,
	rateUnits : '',
	isNegativeTimeCard : false,
	isOverride : false,
	isForeignTitle : null,
	isForeignLocation : null,
	modifiedHourscardTk : [],
	copyEntrieRecords : [],
	updatedHourtimecard : false,
	isDailyPay : null,
	isSickTimeHours : null,
	// control: {
	// 	'noteschatpanel button[reference=sendButton]': {
	// 		click: 'onNotesSendButtonClick'
	// 	}
	// },
	renderColor : function() {
		var me = this;
		var record = me.lookupReference('hourcardGrid').getStore();
		for (var i = 0; i < record.getCount(); i++ ) {
			var isFringe = me.fringeRecord(record.getAt(i).data);
			if ((Helper.getCurrentClientData().isForceNoFringeCalc != 1) && isFringe && me.isEnableFringes) {
				me.lookupReference('hourcardGrid').getView().removeRowCls(i, 'bw-TextField bw-TextField-Disabled');
				me.lookupReference('hourcardGrid').getView().addRowCls(i, 'bw-TextField-Disabled');
			} else if ((Helper.getCurrentClientData().isForceNoFringeCalc != 1) && !isFringe && !me.isEnableFringes) {
				me.lookupReference('hourcardGrid').getView().removeRowCls(i, 'bw-TextField bw-TextField-Disabled');
				me.lookupReference('hourcardGrid').getView().addRowCls(i, 'bw-TextField-Disabled');
			} else {
				me.lookupReference('hourcardGrid').getView().addRowCls(i, 'bw-TextField');
			}
		}
	},

	fringeRecord : function(record) {
		if ((record.isHoliday == 1) || (record.isVacation == 1) || (record.payTypeCode.startsWith('FR'))) {
			return true;
		} else {
			return false;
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
		} else if (empSearch == 'Phone' || empSearch == 'Corp' || empSearch == 'CorpFedId' || empSearch == 'ETCEmployeeID'|| empSearch == 'clientEmployeeAlternateID') {
			txtSSN.hide();
			txtEmployee.show();
			txtEmployee1.hide();
			txtEmployee.reset();
			me.onFocusAfterEmpSearch(txtEmployee);
		}
	},

	onFocusAfterEmpSearch : function(txtfield) {
		Ext.Function.defer(function() {
			txtfield.focus();
		}, 100);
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
			me.getEorEmployeeList(params);

		} else if (searchType == "ETCEmployeeID") {
			var alternateEmployeeID = me.lookupReference('txtEmployee').getValue();
			params.searchBy = alternateEmployeeID;
			me.getEorEmployeeList(params);
		}else if (searchType == "clientEmployeeAlternateID") {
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
	
	getEorEmployeeList : function(params) {
		var me = this;
		var hourCardEmployeeSearchWindow = Ext.create('CapsPay.view.common.eoremployeesearch.EorEmployeeSearch');
		var hourCardEmployeeSearchViewController = hourCardEmployeeSearchWindow.getController();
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
						Helper.showMessage('No Employee', 'No Employee with client Employee Alternate ID like ' + me.lookupReference('txtEmployee').getValue() + '.', null, Ext.MessageBox.ERROR);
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
						// close the window
						try {
							me.onEmployeeSelect(selectedRecord);
							hourCardEmployeeSearchWindow.hide();
						} catch (e) {
							// do nothing
						}
					}
				} else {
					if (params.searchType == "SSN4LastName") {
						hourCardEmployeeSearchViewController.lookupReference('txtEmployee').setValue(me.lookupReference('txtEmployee').getValue());
						hourCardEmployeeSearchViewController.lookupReference('txtEmployee1').setValue(me.lookupReference('txtEmployee1').getValue());
					} else if (params.searchType == "Phone" || params.searchType == "Corp" || params.searchType == "CorpFedId" || params.searchType == 'ETCEmployeeID'|| params.searchType == 'clientEmployeeAlternateID') {
						hourCardEmployeeSearchViewController.lookupReference('txtEmployee').setValue(params.searchBy);
					} else {
						hourCardEmployeeSearchViewController.lookupReference('txtEmployee').setValue(me.lookupReference('txtEmployee').getValue());
						hourCardEmployeeSearchViewController.lookupReference('txtEmployee1').setValue(me.lookupReference('txtEmployee1').getValue());
					}
				}
			}

		});
		me.lookupReference('empSearchCombo').setValue('SSN');
		// pass parent controller to pop up window
		hourCardEmployeeSearchViewController.parentViewController = me;
	},

	loadHourcard : function(timecardHeaderId, batchStatus, hourcardController) {
		var me = hourcardController;
		// hide the emplyee search panel if it is existing timecard
		me.lookupReference('employeeDetailPanel').hide();
		// resetting the modified gross records
		me.timecardHeaderId = timecardHeaderId;
		me.batchStatus = batchStatus;
		me.modifiedRecords = [];
		while(me.copyEntrieRecords.length > 0) {
			me.copyEntrieRecords.pop();
		}
		var storeObject = Helper.getStoreObject('hourTimecardController/getHourTimecardHeaderDetail', 'CapsPay.model.timecard.HourTimecard', {
			'timecardHeaderId' : timecardHeaderId
		}, false);
		storeObject.load(function(records, operation, success) {
			if (success) {
				Ext.MessageBox.hide();
				var hourcardDetail = Ext.decode(operation._response.responseText);
                this.timecardHeaderId  = hourcardDetail.timecardHeaderId ;
				if (hourcardDetail != undefined) {
					if (hourcardDetail.hourTimecardGrossList != null) {
						/*me.lookupReference('hourcardGrid').getStore().loadData(hourcardDetail.hourTimecardGrossList);*/
						me.getStore('hourTimecardList').loadData(hourcardDetail.hourTimecardGrossList);
						me.setTotals(me.getStore('hourTimecardList'), false, false, []);
						me.renderColor();
					}
					me.loadDetail(hourcardDetail);
					if (hourcardDetail.prevTypeCardTypeId != null && me.isOpen()) {
						me.prevTypeCardTypeId = hourcardDetail.prevTypeCardTypeId;
						me.lookupReference('revertToCrewButton').show();
						if (hourcardDetail.prevTypeCardTypeId == 1) {
							me.lookupReference('revertToCrewButton').setText('Revert to 1DSAG');
						}
					}
					me.lookupReference('eorEmployeeIdField').setValue(hourcardDetail.eorEmployeeId);
					me.lookupReference('payFrequency').setValue(hourcardDetail.payFrequency);
					me.checkNegTimecard(hourcardDetail);
					// Loading import excel errors and warnigs to grid
					var gridStore = me.lookupReference('messagesListGrid').getStore();
					if (Ext.isArray(hourcardDetail.importTimecardMessageList)) {
						gridStore.loadData(hourcardDetail.importTimecardMessageList);
                        me.onMessagesLoad(gridStore, gridStore.getRange());
					} else {
						gridStore.loadData([]);
					}
					// var chatPanel = me.lookupReference('chatPanel');
                    // if (hourcardDetail.timecardHeaderId) {
                    //     chatPanel.setParentKey(hourcardDetail.timecardHeaderId);
                    // }
					var notesPanelStore = me.lookupReference('chatPanel').lookupReference('chatView').getStore();
					//var notesPanelStore1 = me.lookupReference('chatPanel').down('dataview[reference=chatView]').getStore();
					if (Ext.isArray(hourcardDetail.notesData)) {
						notesPanelStore.loadData(hourcardDetail.notesData);
						// Expand the Notes fieldset if data exists
						var notesFieldset = me.lookupReference('notesFieldset');
						if (notesFieldset) {
							notesFieldset.expand();
						}
					}
				}
			}
		});
	},

	loadHourcardOverrideDetails : function(timecardHeaderId, batchStatus, hourcardController) {
		var me = hourcardController;
		// hide the emplyee search panel if it is existing timecard
		me.lookupReference('employeeDetailPanel').hide();
		// resetting the modified gross records
		me.timecardHeaderId = timecardHeaderId;
		me.batchStatus = batchStatus;
		me.modifiedRecords = [];
		while(me.copyEntrieRecords.length > 0) {
			me.copyEntrieRecords.pop();
		}
		var storeObject = Helper.getStoreObject('hourTimecardController/getHourTimecardHeaderOverrideDetail', 'CapsPay.model.timecard.HourTimecard', {
			'timecardHeaderId' : timecardHeaderId
		}, false);
		storeObject.load(function(records, operation, success) {
			if (success) {
				Ext.MessageBox.hide();
				var hourcardDetail = Ext.decode(operation._response.responseText);
				if (hourcardDetail != undefined) {
					if (hourcardDetail.hourTimecardGrossList != null) {
						me.lookupReference('hourcardGrid').getStore().loadData(hourcardDetail.hourTimecardGrossList);
						me.setTotals(me.lookupReference('hourcardGrid').getStore(), false, false, []);
						me.renderColor();
					}
					me.isOverride = true;
					me.lookupReference('revertToCrewButton').show();
					me.loadDetail(hourcardDetail);
					me.prevTypeCardTypeId = hourcardDetail.timecardTypeId;
					if (me.prevTypeCardTypeId == 1) {
						me.lookupReference('revertToCrewButton').setText('Revert to 1DSAG');
					}
					me.rateUnits = hourcardDetail.rateUnit;
					me.lookupReference('eorEmployeeIdField').setValue(hourcardDetail.eorEmployeeId);
					me.lookupReference('payFrequency').setValue(hourcardDetail.payFrequency);
				}
			}
		});
	},

	checkNegTimecard : function(hourcardDetail) {
		var me = this;
		if (hourcardDetail.totalGross < 0 || Helper.getBatchType() == 'Reissue-Checks' || hourcardDetail.isPensionAdjustment == 1) {
			if (hourcardDetail.totalGross < 0 || hourcardDetail.isPensionAdjustment == 1) {
				me.isNegativeTimeCard = true;
			}
			me.lookupReference('saveHourcardButton').disable();
			me.lookupReference('updateButton').disable();
			me.lookupReference('deleteButton').disable();
			me.lookupReference('saveAsNewButton').disable();
			me.lookupReference('retainHourcardButton').disable();
			me.lookupReference('removeHourcardButton').disable();
			me.lookupReference('tbMatchBtn').disable();
			if (hourcardDetail.totalGross < 0) {
				me.lookupReference('recalculateFringeButton').disable();
			}
		} else {
			if (hourcardDetail.batchStatus == 'Open') {
				me.isNegativeTimeCard = false;
				me.lookupReference('saveHourcardButton').enable();
				me.lookupReference('saveAsNewButton').enable();
				me.lookupReference('recalculateFringeButton').enable();
				me.lookupReference('tbMatchBtn').enable();
			}
		}
		for(var i=0;i<hourcardDetail.hourTimecardGrossList.length;i++){
				if(hourcardDetail.hourTimecardGrossList[i].occupationCode.substring(0,2)  == 'EO'){
					me.lookupReference('taxOverrideButton').show();
					break;
			}else{
			        me.lookupReference('taxOverrideButton').hide();
		}
		}
	},

	loadDetail : function(hourcardDetail) {
		var me = this;
		me.hourcardHeaderDetail = Ext.create('CapsPay.model.timecard.HourTimecard');
		Ext.apply(me.hourcardHeaderDetail.data, hourcardDetail);
		if (hourcardDetail == null) {
			Helper.showMessage('ERROR', "There was an error loading this Timecard.\nPlease resubmit.", null, Ext.MessageBox.ERROR);
			me.getView().destroy();
			return;
		}
		var workLocationStore = me.getStore('workLocationComboList');
		var workLocationCombo = me.lookupReference('workLocationCombo');
		workLocationStore.getProxy().setExtraParams({
			'projectId' : hourcardDetail.projectId,
			'isExternalUser' : (Helper.isClientUser() || Helper.isExternalUser()) ? 1 : 0
		// that is based upon external user
		});
		workLocationStore.load({
			callback : function() {
				if (workLocationCombo) {
					workLocationCombo.setStore(workLocationStore);
				}
			}
		});
		// Everytime sick time accrual will hidden and setting value based on contract setup
		if (hourcardDetail.isSickTimeAccrual == 1 && Helper.isInternalUser()) {
			Permission.getIsMasterAdmin() ? me.lookupReference('overrideSickTimeHours').show() : me.lookupReference('overrideSickTimeHours').hide();
			hourcardDetail.isSickTimeAccrual == 1 ? me.lookupReference('sickTimeHoursField').show() : me.lookupReference('sickTimeHoursField').hide();
		} else {
			me.lookupReference('overrideSickTimeHours').hide();
			me.lookupReference('sickTimeHoursField').hide();
		}
		me.lookupReference('sickTimeAccrualCheckBox').hide();

		if (hourcardDetail.isCfwtExemptForBatch == 1) {
			me.lookupReference('isCwftExemptCheckBox').show();
			me.lookupReference('isCwftExemptCheckBox').setValue(true);
		} else {
			me.lookupReference('isCwftExemptCheckBox').hide();
			me.lookupReference('isCwftExemptCheckBox').setValue(false);
		}
		me.lookupReference('ssnField').setValue(hourcardDetail.ssn);
		me.lookupReference('lastNameField').setValue(hourcardDetail.lastName);
		me.lookupReference('firstNameField').setValue(hourcardDetail.firstName);
		me.lookupReference('clientEmployeeAlternateIDField').setValue(hourcardDetail.clientEmployeeAlternateID);
		if (hourcardDetail.fullAddress != null && hourcardDetail.fullAddress.trim().length > 0) {
			me.lookupReference('addressField').show();
			me.lookupReference('addressField').setValue(hourcardDetail.fullAddress);
		} else {
			me.lookupReference('addressField').hide();
		}

		me.lookupReference('employeeTypeField').setValue(hourcardDetail.employeeTypeName);

		if (!Ext.isEmpty(hourcardDetail.employeeTypeName) && hourcardDetail.employeeTypeName.indexOf('CORP') >= 0) {
			me.lookupReference('corporationNameField').show();
			var corporationName = hourcardDetail.corporationName;
			if (corporationName == null) {

			}
			me.lookupReference('corporationNameField').setValue(corporationName);
		} else {
			me.lookupReference('corporationNameField').setValue('');
			me.lookupReference('corporationNameField').hide();
		}
		
		if (hourcardDetail.agentAddress != null && hourcardDetail.agentName!=null){
			me.lookupReference('agentAddressField').setValue(hourcardDetail.agentAddress);
			me.lookupReference('agentNameField').setValue(hourcardDetail.agentName);
		}
		if (hourcardDetail.paidGross != null) {
			me.lookupReference('paidGrossField').setValue(hourcardDetail.paidGross);
			me.lookupReference('isBatchDefaultField').setValue(hourcardDetail.isBatchDefault);
		}
		var estGross = hourcardDetail.estimatedGross;
			me.lookupReference('estGrossTextField').setText('Est Gross: '+estGross.toFixed(2));
			me.lookupReference('estimatedGrossField').setValue(estGross.toFixed(2));
		if(Helper.isClientUser()){
			me.lookupReference('agentAddressField').hide();
			me.lookupReference('agentNameField').hide();
		}
		var imprtBtn = me.lookupReference('importFileBtn');
		if(hourcardDetail.importFileReference != null && hourcardDetail.importFileReference != undefined){
			imprtBtn.show();
		}
		else{
			imprtBtn.hide();
		}
		// initialize revert button
		me.initializeRevertButton(hourcardDetail.prevTimecardType, hourcardDetail.prevTimecardType);
		// setting the project info
		me.setProjectInfo(hourcardDetail);
		// load hourcard detail
		me.loadHourcardDetail(hourcardDetail);

	},

	onFirstBtnClick : function() {
		var me = this;
		if (me.modifiedRecords.length > 0) {
			Ext.Msg.show({
				title : 'WARN',
				msg : "You have unsaved changes. Do you wish to continue? 'No' to return and save changes or click 'Yes' to proceed.",
				buttons : Ext.Msg.YESNO,
				icon : Ext.Msg.QUESTION,
				fn : function(btn) {
					if (btn == 'yes') {
						me.getHourTimecardFromBatch("first");
					}
				}

			});
		} else {
			me.getHourTimecardFromBatch("first");
		}
	},

	getHourTimecardFromBatch : function(type) {
		var me = this;
		// load hourtimecard from timecard List screen
		var timecardsView = Ext.ComponentQuery.query('batch-timecard')[0];
		var timecardController = timecardsView.getController();
		var timecardsGrid = timecardController.lookupReference('timecardGrid');
		var timecardListStore = timecardsGrid.getStore();
		var selectedTimecard = me.timecardHeaderId != null ? timecardListStore.findRecord('timecardHeaderId', me.timecardHeaderId) : timecardsGrid.getSelection()[0];
		// create store for filters hourcard list
		var hourcardListStore = timecardListStore;//Ext.create('Ext.data.Store');
		/*Ext.apply(hourcardListStore.data, timecardListStore.data);
		hourcardListStore.filter('timecardType', 'HRC');*/
		
		for (var i = 0; i < hourcardListStore.data.length; i++ ) {
			var record = hourcardListStore.data.items[i];
			if (record.get('timecardType') != 'HRC') {
				hourcardListStore.data.splice(i,1);
				i--;
			}
		}
		timecardListStore.reload();
		
		if (selectedTimecard != undefined) {
			var isHourcardInCurrentPage = false;
			var recordIndex = hourcardListStore.findExact('timecardHeaderId', selectedTimecard.get('timecardHeaderId'));
			if (type == 'next') {
				if (hourcardListStore.getAt(recordIndex + 1) != undefined) {
					me.timecardHeaderId = hourcardListStore.getAt(recordIndex + 1).get('timecardHeaderId');
					isHourcardInCurrentPage = true;
				}
			} else if (type == 'prev') {
				if (hourcardListStore.getAt(recordIndex - 1) != undefined) {
					me.timecardHeaderId = hourcardListStore.getAt(recordIndex - 1).get('timecardHeaderId');
					isHourcardInCurrentPage = true;
				}
			} else if (type == 'first') {
				if (hourcardListStore.getAt(recordIndex - 1) != null && hourcardListStore.getAt(recordIndex - 1) != undefined) {
					isHourcardInCurrentPage = true;
					me.timecardHeaderId = hourcardListStore.first().get('timecardHeaderId');
				}
			} else if (type == 'last') {
				if (hourcardListStore.getAt(recordIndex + 1) != null && hourcardListStore.getAt(recordIndex + 1) != undefined) {
					isHourcardInCurrentPage = true;
					me.timecardHeaderId = hourcardListStore.last().get('timecardHeaderId');
				}
			}
			if (!isHourcardInCurrentPage) {
				Helper.showMessage('Information', 'No more rows in the batch.', null, Ext.MessageBox.INFO);
				return;
			}
		} else {
			Helper.showMessage('Information', 'Please select any timecard from timecard screen.', null, Ext.MessageBox.INFO);
			me.timecardHeaderId = null;
			return;
		}
		// load hourcard detail
		if (me.timecardHeaderId != null) {
			Helper.showProgressWin('Loading...', 'Please wait...');
			me.loadHourcard(me.timecardHeaderId, me.batchStatus, me);
		}
	},
	onPrevBtnClick : function() {
		var me = this;
		if (me.modifiedRecords.length > 0) {
			Ext.Msg.show({
				title : 'WARN',
				msg : "You have unsaved changes. Do you wish to continue? 'No' to return and save changes or click 'Yes' to proceed.",
				buttons : Ext.Msg.YESNO,
				icon : Ext.Msg.QUESTION,
				fn : function(btn) {
					if (btn == 'yes') {
						me.getHourTimecardFromBatch("prev");
					}
				}

			});
		} else {
			me.getHourTimecardFromBatch("prev");
		}

	},
	onNextBtnClick : function() {
		var me = this;
		if (me.modifiedRecords.length > 0) {
			Ext.Msg.show({
				title : 'WARN',
				msg : "You have unsaved changes. Do you wish to continue? 'No' to return and save changes or click 'Yes' to proceed.",
				buttons : Ext.Msg.YESNO,
				icon : Ext.Msg.QUESTION,
				fn : function(btn) {
					if (btn == 'yes') {
						me.getHourTimecardFromBatch("next");
					}
				}

			});
		} else {
			me.getHourTimecardFromBatch("next");
		}

	},
	onLastBtnClick : function() {
		var me = this;
		if (me.modifiedRecords.length > 0) {
			Ext.Msg.show({
				title : 'WARN',
				msg : "You have unsaved changes. Do you wish to continue? 'No' to return and save changes or click 'Yes' to proceed.",
				buttons : Ext.Msg.YESNO,
				icon : Ext.Msg.QUESTION,
				fn : function(btn) {
					if (btn == 'yes') {
						me.getHourTimecardFromBatch("last");
					}
				}

			});
		} else {
			me.getHourTimecardFromBatch("last");
		}

	},
	onHourCardRetainBtnClick : function() {
		// write code here to retain the hour timecard
		var me = this;
		if (me.modifiedRecords.length > 0) {
			Ext.Msg.show({
				title : 'WARN',
				msg : "You have unsaved changes. Do you wish to continue? 'No' to return and save changes or click 'Yes' to proceed.",
				buttons : Ext.Msg.YESNO,
				icon : Ext.Msg.QUESTION,
				fn : function(btn) {
					if (btn == 'yes') {
						me.showEmployeeSearchWindow(true, true);
					}
				}
			});
		} else {
			me.showEmployeeSearchWindow(true, true);
		}

	},
	onHourCardRemoveBtnClick : function() {
		// write code here to remove the hour timecard
		var me = this;
		if (me.modifiedRecords.length > 0) {
			Ext.Msg.show({
				title : 'WARN',
				msg : "You have unsaved changes. Do you wish to continue? 'No' to return and save changes or click 'Yes' to proceed.",
				buttons : Ext.Msg.YESNO,
				icon : Ext.Msg.QUESTION,
				fn : function(btn) {
					if (btn == 'yes') {
						me.showEmployeeSearchWindow(true, false);
					}
				}

			});
		} else {
			me.showEmployeeSearchWindow(true, false);
		}

	},

	onRevertToCrewBtnClick : function() {
		var me = this;
		var timecardHeaderId = null;
		if (me.hourcardHeaderDetail.get('timecardHeaderOverridenFromId')) {
			timecardHeaderId = me.hourcardHeaderDetail.get('timecardHeaderOverridenFromId');
			me.unDeleteTimecardWhenRevertToCrew(timecardHeaderId);
		} else {
			timecardHeaderId = me.hourcardHeaderDetail.get('timecardHeaderId');
			var timecardView = Ext.ComponentQuery.query('batch-timecard')[0];
			var timecardController = timecardView.getController();
			timecardController.closeTimecardScreenIfExists();
			if (me.prevTypeCardTypeId == 1) {
				/* open 1DSAG Timecard view */
				timecardController.openTimecard(timecardHeaderId, timecardHeaderId, Helper.getBatchId(), "1DSAG", "1DSAG", 0);
				// Get crewtimecard controller
				var oneDaySagTimecardView = Ext.ComponentQuery.query('#Timecard')[0];
				var oneDaySagTimecardController = oneDaySagTimecardView.getController();
				// Load crewtimecard detail
				Helper.showProgressWin('Loading...', 'Please wait...');
				oneDaySagTimecardController.loadSagOrExtraExistingTimecard(timecardHeaderId, '1DSAG');
			} else {
				// open Crew Timecard view
				timecardController.openTimecard(timecardHeaderId, timecardHeaderId, Helper.getBatchId(), "CREW", "CREW", 0);

				var crewTimecardView = Ext.ComponentQuery.query('#Timecard')[0];
				var crewTimecardController = crewTimecardView.getController();
				// Load crewtimecard detail
				Helper.showProgressWin('Loading...', 'Please wait...');
				crewTimecardController.timecardType = 'CREW';
				crewTimecardController.loadExistingTimecard(timecardHeaderId, 'CREW', 'Read');
			}
		}
	},

	unDeleteTimecardWhenRevertToCrew : function(timecardHeaderId) {
		var me = this;
		var timecardView = Ext.ComponentQuery.query('batch-timecard')[0];
		var timecardController = timecardView.getController();
		timecardController.closeTimecardScreenIfExists();
		var paramsObject = {
			timecardHeaderId : me.hourcardHeaderDetail.get('timecardHeaderId'),
			timecardHeaderOverridenFromId : me.hourcardHeaderDetail.get('timecardHeaderOverridenFromId'),
			updateUser : Helper.getLoginUserId()
		};
		Helper.showProgressWin('Loading...', 'Please wait...');
		Ext.Ajax.request({
			url : 'crewTimecardController/unDeleteTimecards',
			timeout : 360000, // 120 seconds
			method : 'POST',
			params : paramsObject,
			success : function(response) {
				try {
					if (me.prevTypeCardTypeId == 1) {
						/* open 1DSAG Timecard view */
						timecardController.openTimecard(timecardHeaderId, timecardHeaderId, Helper.getBatchId(), "1DSAG", "1DSAG", 0);
						// Get crewtimecard controller
						var oneDaySagTimecardView = Ext.ComponentQuery.query('#Timecard')[0];
						var oneDaySagTimecardController = oneDaySagTimecardView.getController();
						// Load crewtimecard detail
						oneDaySagTimecardController.loadSagOrExtraExistingTimecard(timecardHeaderId, '1DSAG');
					} else {
						// open Crew Timecard view
						timecardController.openTimecard(timecardHeaderId, timecardHeaderId, Helper.getBatchId(), "CREW", "CREW", 0);

						var crewTimecardView = Ext.ComponentQuery.query('#Timecard')[0];
						var crewTimecardController = crewTimecardView.getController();
						// Load crewtimecard detail
						crewTimecardController.timecardType = 'CREW';
						crewTimecardController.loadExistingTimecard(timecardHeaderId, 'CREW', 'Read');
					}
					// set compute flag to auto refresh timecard screen
					Helper.setComputeFlag(true);
				} catch (ex) {
					Helper.setComputeFlag(false);
					// Hide the progress bar upon success of operation
					Ext.MessageBox.hide();
					if (ex.Message) {
						Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
					}
				}
			},
			failure : function(response) {
				Helper.setComputeFlag(false);
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				} else {
					// Ext.Msg.alert('Whoops', 'Something wrong happened!');
				}
			}
		});
	},

	onContractNameSelect : function(combo, record) {
		var me = this;
		me.loadComboStore(record.get('contractId'), null, null, record.get('contractType'), "");
	},
	onUnionLocalSelect : function(combo, record) {
		var me = this;
		me.loadComboStore(null, record.get('contractUnionId'), null, me.lookupReference('contractCombo').getSelectedRecord().get('contractType'), record.get('unionId'));
	},
	onScheduleSelect : function(combo, record) {
		var me = this;
		me.loadComboStore(null, null, record.get('contractUnionScheduleId'), null, null);
	},
	onJobTitleSelect : function(combo, record) {
		var me = this;
		var selectedHourcardGross = me.lookupReference('hourcardGrid').getSelection()[0];
		if (selectedHourcardGross != undefined && selectedHourcardGross.get('payRate') != null && parseFloat(selectedHourcardGross.get('payRate')) > 0 && me.lookupReference('workStartDateField').getValue() != null) {
			me.lookupReference('calculateRateField').setValue(selectedHourcardGross.get('payRate'));
		} else {
			if (me.hourcardHeaderDetail != null) {
				if (record.get('contractUnionScheduleOccupationId') == me.hourcardHeaderDetail.get('contractUnionScheduleOccupationId')) {
					me.lookupReference('calculateRateField').setValue(me.hourcardHeaderDetail.get('payRate'));
				} else {
					me.lookupReference('calculateRateField').setValue(record.get("scaleRate"));
				}
			} else {
				me.lookupReference('calculateRateField').setValue(record.get("scaleRate"));
			}
		}
		var payAmountField = me.lookupReference('payAmountField');
		payAmountField.setValue(me.calculatePayAmount(me.lookupReference('calculateRateField'), me.lookupReference('scaleField'), me.lookupReference('payUnitsField')));
		var payTypeField = me.lookupReference('payTypeTxtField');
		var payUnitsField = me.lookupReference('payUnitsField');
		var jobDescription = me.lookupReference('jobTitleCombo').getRawValue();
		var isExemptJobCheck = (jobDescription != null && jobDescription.indexOf("EXEMPT") >= 0 && jobDescription.indexOf("NON EXEMPT") < 0);
		if (isExemptJobCheck && payTypeField != undefined
			&& payTypeField.getValue() != null && payUnitsField != undefined && payUnitsField.getValue() != null
            && (me.batchStatus == undefined || me.batchStatus == 'Open')) {
			me.calculateAmount();
		} else if(payTypeField != undefined
			&& payTypeField.getValue() != null && payUnitsField != undefined && payUnitsField.getValue() != null
			&& (me.batchStatus == undefined || me.batchStatus == 'Open')) {
			me.lookupReference('sickTimeHoursField').setValue(payUnitsField.getValue());
		}
	},
	onScaleEnter : function(field, e) {
		if (e.getKey() == e.ENTER) {
			var overrideAmountField = me.lookupReference('overrideAmountCheckBox');
			var isOverrideAmount = overrideAmountField.getValue();
			if (!isOverrideAmount) {
				var payAmountField = me.lookupReference('payAmountField');
				payAmountField.setValue(me.calculatePayAmount(me.lookupReference('calculateRateField'), me.lookupReference('scaleField'), me.lookupReference('payUnitsField')));
			} else {
				me.lookupReference('calculateRateField').setValue(me.calculateRateAmount(me.lookupReference('scaleField'), me.lookupReference('payUnitsField'), me.lookupReference('payAmountField')));
			}
		}

	},

	calculateAmount : function() {
		var me = this;
		var overrideAmountField = me.lookupReference('overrideAmountCheckBox');
		var isOverrideAmount = overrideAmountField.getValue();
		var contractComboDetail = me.lookupReference('contractCombo').getSelectedRecord();
		if (!isOverrideAmount) {
			me.lookupReference('payAmountField').setValue(me.calculatePayAmount(me.lookupReference('calculateRateField'), me.lookupReference('scaleField'), me.lookupReference('payUnitsField')));
		} else {
			me.lookupReference('calculateRateField').setValue(me.calculateRateAmount(me.lookupReference('scaleField'), me.lookupReference('payUnitsField'), me.lookupReference('payAmountField')));
		}
		var isOverrideSickTimeHours = me.lookupReference('overrideSickTimeHours').getValue();
		if (contractComboDetail && contractComboDetail.get('isSickTimeAccrual') == 1 && !isOverrideSickTimeHours) {
			me.lookupReference('sickTimeHoursField').setValue(me.calculateSickTimeHours());
		}
	},

	calculateRateAmount : function(scale, payUnits, payAmount) {
		if (scale.getValue() == null || parseFloat(scale.getValue()) == 0.00 || payUnits.getValue() == null || parseFloat(payUnits.getValue()) == 0.00 || payAmount.getValue() == null || parseFloat(payAmount.getValue()) == 0.00) {
			return "0.00";
		}
		var payUnitsVal = parseFloat(payUnits.getValue());
		var payAmountVal = parseFloat(payAmount.getValue());
		var scaleVal = parseFloat(scale.getValue());
		var calcRate = payAmountVal / (payUnitsVal * scaleVal);
		return calcRate;
	},

	onWorkStartDateBlur : function(field, e) {
		var me = this;
		var workEndDateField = me.lookupReference('workEndDateField');
		field.suspendEvents();
		if (e && e.stopEvent) {
			e.stopEvent();
		}
		workEndDateField.suspendEvents();

		try {
			if (me.workStartDateCascade || ((!Ext.isBoolean(me.workDateInRange) || me.workDateInRange == false) && (field.getValue() > workEndDateField.getValue()))) {
				workEndDateField.setValue(field.getValue());
			}

			if (field.getValue() != workEndDateField.getValue() && workEndDateField.getValue() > field.getValue()) {
				me.workDateInRange = true;
			} else {
				me.workDateInRange = false;
			}
		} catch (e) {
		}
		field.resumeEvents();
		workEndDateField.resumeEvents();
	},
	onWorkStartDateFocus : function(field) {
		var me = this;
		var workEndDateField = me.lookupReference('workEndDateField');

		me.workStartDateCascade = false;

		if (!me.ignoreWorkStartDateCascade && !Ext.isDate(workEndDateField.getValue())) {
			me.workStartDateCascade = true;
		}
	},

	clearComboStore : function(isUnion, isSchedule, isOccupation, isWorkStatus, isWorkZone) {
		var me = this;
		if (isUnion) {
			if (me.lookupReference('unionLocalCombo').getStore()) {
				me.lookupReference('unionLocalCombo').reset();
				me.lookupReference('unionLocalCombo').getStore().removeAll();
			}

		}
		if (isSchedule) {
			if (me.lookupReference('scheduleCombo').getStore()) {
				me.lookupReference('scheduleCombo').reset();
				me.lookupReference('scheduleCombo').getStore().removeAll();
			}
		}
		if (isOccupation) {
			if (me.lookupReference('jobTitleCombo').getStore()) {
				me.lookupReference('jobTitleCombo').reset();
				me.lookupReference('jobTitleCombo').getStore().removeAll();
			}

		}
		if (isWorkStatus) {
			if (me.lookupReference('workStatusCombo').getStore()) {
				me.lookupReference('workStatusCombo').reset();
				me.lookupReference('workStatusCombo').getStore().removeAll();
			}

		}
		if (isWorkZone) {
			if (me.lookupReference('workZoneCombo').getStore()) {
				me.lookupReference('workZoneCombo').reset();
				me.lookupReference('workZoneCombo').getStore().removeAll();
			}

		}
	},

	onHideRateChange : function() {
		var me = this;
		var overrideAmountField = me.lookupReference('overrideAmountCheckBox');
		var isOverrideAmount = overrideAmountField.getValue();
		var payAmountField = me.lookupReference('payAmountField');
		var calculateRateField = me.lookupReference('calculateRateField');
		if (me.lookupReference('hideRateCheckBox').getValue()) {
			overrideAmountField.setValue(true);
			calculateRateField.disable();
			if (isOverrideAmount) {
				isOverrideAmount ? payAmountField.enable() : payAmountField.disable();
				if (!isOverrideAmount) {
					// recalculate calcRate from payRate/hourlyRate
					calculateRateField.setValue(calculateRateField.getValue());
					payAmountField.setValue(me.calculatePayAmount(calculateRateField, me.lookupReference('scaleField'), me.lookupReference('payUnitsField')));
				}
			}
		} else {
			overrideAmountField.setValue(false);
			payAmountField.disable();
			calculateRateField.enable();
		}
	},

	calculatePayAmount : function(calculateRateField, scaleField, payUnitsField) {
		var me = this;
		if (calculateRateField.getValue() == null || parseFloat(calculateRateField.getValue()) == 0.00 || scaleField.getValue() == null || parseFloat(scaleField.getValue()) == 0.00 || payUnitsField.getValue() == null || parseFloat(payUnitsField.getValue()) == 0.00) {
			return "0.00";
		}
		var calcRate = parseFloat(calculateRateField.getValue());
		var scale = parseFloat(scaleField.getValue());
		var payUnits = parseFloat(payUnitsField.getValue());
		var payAmount = (calcRate * scale * payUnits);
		return payAmount.toFixed(2);

	},

	onSickTimeAccrualChange : function() {
		var me = this;
		var isSickTimeAccrual = me.lookupReference('sickTimeAccrualCheckBox').getValue();
		if (isSickTimeAccrual) {
			me.lookupReference('overrideSickTimeHours').show();
			me.lookupReference('sickTimeHoursField').show();
		} else {
			me.lookupReference('overrideSickTimeHours').hide();
			me.lookupReference('sickTimeHoursField').hide();
		}
	},
	onOverrideSickTimeHoursChange : function() {
		var me = this;
		var sickTimeHoursField = me.lookupReference('sickTimeHoursField');
		var isOverrideSickTimeHours = me.lookupReference('overrideSickTimeHours').getValue();
		isOverrideSickTimeHours ? sickTimeHoursField.enable() : sickTimeHoursField.disable();
		if (!isOverrideSickTimeHours) {
			sickTimeHoursField.setValue(me.calculateSickTimeHours());
		}
	},

	calculateSickTimeHours : function() {
		var me = this;
		var workStartDate = me.lookupReference('workStartDateField').getValue();
		var workEndDate = me.lookupReference('workEndDateField').getValue();
		var jobDescription = me.lookupReference('jobTitleCombo').getRawValue();
		var payUnitsField = me.lookupReference('payUnitsField');
		if ((me.batchStatus == undefined || me.batchStatus == 'Open') && me.isSickTimeHours === 1 && workStartDate != null && workEndDate != null
			&& parseFloat(payUnitsField.getValue()) <= 1.00) {
			var betweenDays = me.daysBetween(new Date(workStartDate), new Date(workEndDate)) + 1;
			if ((jobDescription != null && jobDescription.indexOf("EXEMPT") >= 0 && jobDescription.indexOf("NON EXEMPT") < 0) || me.isDailyPay === 1) {
				return (parseFloat(payUnitsField.getValue()) * 8) * betweenDays;
			}
		}
		return parseFloat(payUnitsField.getValue());
	},
	
	daysBetween : function(date1, date2) {
		// The number of milliseconds in one day
		var ONE_DAY = 1000 * 60 * 60 * 24;
		// Convert both dates to milliseconds
		var date1_ms = date1.getTime();
		var date2_ms = date2.getTime();
		// Calculate the difference in milliseconds
		var difference_ms = Math.abs(date1_ms - date2_ms);
		// Convert back to days and return
		return Math.round(difference_ms / ONE_DAY);
	},
	onFindPayTypeBtnClick : function() {
		var me = this;
		me.showPayTypeSearchWindow();
	},
	onOverrideAmountChange : function() {
		var me = this;
		var overrideAmountField = me.lookupReference('overrideAmountCheckBox');
		var isOverrideAmount = overrideAmountField.getValue();
		var payAmountField = me.lookupReference('payAmountField');
		var calculateRateField = me.lookupReference('calculateRateField');
		isOverrideAmount ? payAmountField.enable() : payAmountField.disable();

		if (!isOverrideAmount) {
			if (me.lookupReference('hourcardGrid').getSelectionModel().getSelection()[0] != undefined) {
				var payAmount = me.lookupReference('hourcardGrid').getSelectionModel().getSelection()[0].get('payAmount');
				var calcRate = me.lookupReference('hourcardGrid').getSelectionModel().getSelection()[0].get('payRate');
				calculateRateField.setValue(calcRate);
				payAmountField.setValue(payAmount);
			}
		} else {
			calculateRateField.setValue(calculateRateField.getValue());
			payAmountField.setValue(me.calculatePayAmount(calculateRateField, me.lookupReference('scaleField'), me.lookupReference('payUnitsField')));
		}
	},
	onSaveAsNewBtnClick : function() {
		var me = this;
		me.saveHourcardGross(false, true);
	},
	saveHourcardGross : function(isUpdateClick, isSaveAsNewClick) {
		var me = this;
		var form = me.lookupReference('hourcardForm');
		if (me.isValidContent() && form.isValid()) {
			if ((me.payTypeInformation != null && me.payTypeInformation.payType == me.lookupReference('payTypeTxtField').getValue()) || me.lookupReference('payTypeDescription').getValue() == "UNMAPPED") {

				var hourcardGross = Ext.create('CapsPay.model.timecard.HourTimecardGross');
				if (me.lookupReference('workLocationCombo').getSelectedRecord() != null) {
					hourcardGross.set('geoCode', me.lookupReference('workLocationCombo').getSelectedRecord().get('geocode'));
					hourcardGross.set('workLocation', me.lookupReference('workLocationCombo').getSelectedRecord().get('locationCode'));
					hourcardGross.set('workState', me.lookupReference('workLocationCombo').getSelectedRecord().get('locationState'));
					hourcardGross.set('workCountry', me.lookupReference('workLocationCombo').getSelectedRecord().get('country'));
					hourcardGross.set('locationId', me.lookupReference('workLocationCombo').getSelectedRecord().get('locationId'));
					hourcardGross.set('locationCode', me.lookupReference('workLocationCombo').getSelectedRecord().get('locationCode'));
				}
				if (me.lookupReference('contractCombo').getSelectedRecord() != null) {
					hourcardGross.set('contractName', me.lookupReference('contractCombo').getSelectedRecord().get('contractName'));
					hourcardGross.set('contractType', me.lookupReference('contractCombo').getSelectedRecord().get('contractType'));
					hourcardGross.set('contractId', me.lookupReference('contractCombo').getSelectedRecord().get('contractId'));
				}
				if (me.lookupReference('unionLocalCombo').getSelectedRecord() != null) {
					hourcardGross.set('unionId', me.lookupReference('unionLocalCombo').getSelectedRecord().get('unionId'));
					hourcardGross.set('contractUnionId', me.lookupReference('unionLocalCombo').getSelectedRecord().get('contractUnionId'));
				}
				if (me.lookupReference('jobTitleCombo').getSelectedRecord() != null) {
					hourcardGross.set('occupationDescription', me.lookupReference('jobTitleCombo').getSelectedRecord().get('description'));
					hourcardGross.set('occupationCode', me.lookupReference('jobTitleCombo').getSelectedRecord().get('occupationCode'));
					hourcardGross.set('isExemptIndicator', me.lookupReference('jobTitleCombo').getSelectedRecord().get('isExemptIndicator'));
				}
				if (me.lookupReference('clientProdJobNumberCombo').getSelectedRecord() != null) {
					hourcardGross.set('productionJobNumberDescription', me.lookupReference('clientProdJobNumberCombo').getSelectedRecord().get('productionJobNumberDescription'));
				}
				if (me.lookupReference('workZoneCombo').getSelectedRecord() != null) {
					hourcardGross.set('workZone', me.lookupReference('workZoneCombo').getSelectedRecord().get('workZone'));
				}
				if (!Ext.isEmpty(me.lookupReference('workStatusCombo').getRawValue()) && me.lookupReference('workStatusCombo').getRawValue() != "") {
					if (me.lookupReference('workStatusCombo').getSelectedRecord() != null) {
						hourcardGross.set('workStatus', me.lookupReference('workStatusCombo').getSelectedRecord().get('workStatusDescription'));
						hourcardGross.set('pensionGross', me.lookupReference('pensionGrossField').getValue());
						hourcardGross.set('pensionUnits', me.lookupReference('pensionUnitsField').getValue());
					}
				}
				hourcardGross.set('payRate', me.lookupReference('calculateRateField').getValue());
				hourcardGross.set('payAmount', me.lookupReference('payAmountField').getValue());
				hourcardGross.set('hourlyPayRate', me.lookupReference('calculateRateField').getValue());
				hourcardGross.set('mp1Units', me.lookupReference('mp1Units').getValue());
				hourcardGross.set('mp2Units', me.lookupReference('mp2Units').getValue());
				hourcardGross.set('multiplier', parseInt(parseFloat(me.lookupReference('scaleField').getValue()) * 100));
				if (me.lookupReference('hourcardGrid').getSelectionModel().getSelection() != undefined) {
					if (me.lookupReference('hourcardGrid').getSelectionModel().getSelection()[0] != undefined) {
						var selectedGridRecord = me.lookupReference('hourcardGrid').getSelectionModel().getSelection()[0].getData();
						hourcardGross.set('isWorkedHours', selectedGridRecord.isWorkedHours);
						if (isUpdateClick) {
							hourcardGross.set('amountBDefault', selectedGridRecord.amountBDefault);
							hourcardGross.set('unitbDefault', selectedGridRecord.unitbDefault);
						}
					}
				}
				if (me.payTypeInformation != null) {
					if (me.payTypeInformation.isHoliday == 1 || me.payTypeInformation.isVacation == 1) {
						hourcardGross.set('payTypeCode', "FR-");
						hourcardGross.set('payTypeCodeDescription', me.lookupReference('payTypeTxtField').getValue() + ' - ' + me.lookupReference('payTypeDescription').getValue());
					} else {
						hourcardGross.set('payTypeCode', me.lookupReference('payTypeDescription').getValue());// me.lookupReference('payTypeDescription').getValue());
						hourcardGross.set('payTypeCodeDescription', me.lookupReference('payTypeTxtField').getValue() + ' - ' + me.lookupReference('payTypeDescription').getValue());
					}

					hourcardGross.set('revMask', me.payTypeInformation.revMask);
					hourcardGross.set('revMaskCorp', me.payTypeInformation.revMaskCorp);
					hourcardGross.set('expMask', me.payTypeInformation.expMask);
					hourcardGross.set('expMaskCorp', me.payTypeInformation.expMaskCorp);
					hourcardGross.set('isSession', me.payTypeInformation.isSession);
					hourcardGross.set('isMultiple', me.payTypeInformation.isMultiple);
					hourcardGross.set('isUsage', me.payTypeInformation.isUsage);
					hourcardGross.set('isVacation', me.payTypeInformation.isVacation);
					hourcardGross.set('isHoliday', me.payTypeInformation.isHoliday);
					hourcardGross.set('isMisc', me.payTypeInformation.isMisc);
					hourcardGross.set('isTaxable', me.payTypeInformation.isTaxable);
					hourcardGross.set('isCompable', me.payTypeInformation.isCompable);
					hourcardGross.set('isFringeable', me.payTypeInformation.isFringeable);
					hourcardGross.set('isCommissionable', me.payTypeInformation.isCommissionable);
					hourcardGross.set('isFeesable', me.payTypeInformation.isFeesable);
					hourcardGross.set('isSupplementalPay', me.payTypeInformation.isSupplementalPay);
					hourcardGross.set('isExpense', me.payTypeInformation.isExpense);
					hourcardGross.set('sortOrder', me.payTypeInformation.sortOrder);
					hourcardGross.set('isRegularPay', me.payTypeInformation.isRegularPay);
					hourcardGross.set('isWorkedHours', me.payTypeInformation.isWorkedHours);
					// ACTUAL_WORK_HOURS - replaces sp_accept_batch
					// code l 205-210
					if (me.payTypeInformation.isExpense == 1 || me.payTypeInformation.isMisc == 1 || me.payTypeInformation.isHoliday == 1 || me.payTypeInformation.isVacation == 1) {
						hourcardGross.set('actualWorkHours', '0.00');
					} else {
						hourcardGross.set('actualWorkHours', me.lookupReference('payUnitsField').getValue());
					}
				} else {
					if (me.lookupReference('hourcardGrid').getSelectionModel().getSelection() != null && me.lookupReference('hourcardGrid').getSelectionModel().getSelection() != undefined) {
						var selectedGridRecord = me.lookupReference('hourcardGrid').getSelectionModel().getSelection()[0].getData();

						hourcardGross.set('revMask', selectedGridRecord.revMask);
						hourcardGross.set('revMaskCorp', selectedGridRecord.revMaskCorp);
						hourcardGross.set('expMask', selectedGridRecord.expMask);
						hourcardGross.set('expMaskCorp', selectedGridRecord.expMaskCorp);
						hourcardGross.set('isSession', selectedGridRecord.isSession);
						hourcardGross.set('isMultiple', selectedGridRecord.isMultiple);
						hourcardGross.set('isUsage', selectedGridRecord.isUsage);
						hourcardGross.set('isVacation', selectedGridRecord.isVacation);
						hourcardGross.set('isHoliday', selectedGridRecord.isHoliday);
						hourcardGross.set('isMisc', selectedGridRecord.isMisc);
						hourcardGross.set('isTaxable', selectedGridRecord.isTaxable);
						hourcardGross.set('isCompable', selectedGridRecord.isCompable);
						hourcardGross.set('isFringeable', selectedGridRecord.isFringeable);
						hourcardGross.set('isCommissionable', selectedGridRecord.isCommissionable);
						hourcardGross.set('isFeesable', selectedGridRecord.isFeesable);
						hourcardGross.set('isSupplementalPay', selectedGridRecord.isSupplementalPay);
						hourcardGross.set('isExpense', selectedGridRecord.isExpense);
						hourcardGross.set('sortOrder', selectedGridRecord.sortOrder);
						hourcardGross.set('isRegularPay', selectedGridRecord.isRegularPay);
						hourcardGross.set('isWorkedHours', me.payTypeInformation.isWorkedHours);
						var collectiveMeal = me.lookupReference('mp1Units').getValue() + "/" + me.lookupReference('mp2Units').getValue();
						hourcardGross.set('isMealCon', collectiveMeal);
						if(collectiveMeal=="null/null"){
							hourcardGross.set('isMealCon', " ");
						}
						if (selectedGridRecord.isExpense == 1 || selectedGridRecord.isMisc == 1 || selectedGridRecord.isHoliday == 1 || selectedGridRecord.isVacation == 1) {
							hourcardGross.set('actualWorkHours', '0.00');
						} else {
							hourcardGross.set('actualWorkHours', me.lookupReference('payUnitsField').getValue());
						}
						hourcardGross.set('sickTimeHours', me.lookupReference('payUnitsField').getValue());
					}
				}
				if (me.lookupReference('payTypeDescription').getValue()) {
					hourcardGross.set('payTypeCode', me.lookupReference('payTypeDescription').getValue());
					hourcardGross.set('payTypeCodeDescription', me.lookupReference('payTypeTxtField').getValue() + ' - ' + me.lookupReference('payTypeDescription').getValue());
				}

				Ext.apply(hourcardGross.data, form.getValues());

				var contractComboDetail = me.lookupReference('contractCombo').getSelectedRecord();
				var isOverrideSickTimeHours = me.lookupReference('overrideSickTimeHours').getValue();
				var jobDescription = me.lookupReference('jobTitleCombo').getRawValue();
				if (!isOverrideSickTimeHours) {
					if (contractComboDetail && contractComboDetail.get('isSickTimeAccrual') == 0) {
						hourcardGross.set('sickTimeHours', '0.00');
					} else {
						hourcardGross.set('isSickTimeAccrual', contractComboDetail.get('isSickTimeAccrual'));
						hourcardGross.set('sickTimeHours', me.calculateSickTimeHours());
						/*if ((jobDescription != null && jobDescription.indexOf("EXEMPT") >= 0 && jobDescription.indexOf("NON EXEMPT") < 0) || Helper.getEorId() == '3') {
							hourcardGross.set('sickTimeHours', me.lookupReference('sickTimeHoursField').getValue());
						} else {
							hourcardGross.set('sickTimeHours', me.lookupReference('payUnitsField').getValue());
						}*/
					}
				}

				if (me.timecardHeaderId != null && me.timecardHeaderId > 0) {
					hourcardGross.set('timecardHeaderId', me.timecardHeaderId);
				} else {
					hourcardGross.set('timecardHeaderId', null);
				}
				if (me.payTypeInformation != null && me.payTypeInformation.isFringeable == 1) {
					me.lookupReference('pensionHoursField').enable();
					hourcardGross.set('pensionHours', me.lookupReference('payUnitsField').getValue());
				} else {
					hourcardGross.set('pensionHours', "0.00");
				}
				if(!Ext.isEmpty(Helper.getCurrentClientData().hasPayPeriod) && Helper.getCurrentClientData().hasPayPeriod === 1
					&& !Ext.isEmpty(Helper.getCurrentClientData().payPeriodSOW) && Helper.getCurrentClientData().payPeriodSOW.toLowerCase() === 'Semi-monthly'.toLowerCase()) {
					var dateList =
						[{
							workStartDate: hourcardGross.data.workStartDate,
							workEndDate: hourcardGross.data.workEndDate
						}];

					var result = me.validateTimecardDates(dateList);
					if (!Ext.isEmpty(result) && !result.isValid) {
						me.setMessageListValues(result.message,"E");
						return;
					}
				}
				hourcardGross.commit();
				me.validateWorkStartAndEndDate(hourcardGross, isUpdateClick, isSaveAsNewClick);
				me.renderColor();
			}
		}
		me.enableDisableButtons(0);
	},
	checkDate : function(isOldDate, isFutureDate) {
		var me = this;
		var maxDate = new Date();
		var minDate = new Date();
		var workStartDate = new Date(me.lookupReference('workStartDateField').getValue());
		var workEndDate = new Date(me.lookupReference('workEndDateField').getValue());
		minDate.setDate(minDate.getDate() - 180);
		maxDate.setDate(maxDate.getDate() + 180);
		if (workStartDate > maxDate || workStartDate < minDate) {
			isOldDate = true;
		}
		if (workEndDate > maxDate) {
			isFutureDate = true;
		}
        return {
            isOldDate: isOldDate,
            isFutureDate: isFutureDate
        };
	},
	validateWorkStartAndEndDate : function(hourcardGross, isUpdateClick, isSaveAsNewClick) {
		var me = this;
		var isOldDate = false;
		var isFutureDate = false;
        var result = me.checkDate(isOldDate, isFutureDate);
        isOldDate = result.isOldDate;
        isFutureDate = result.isFutureDate;

		if (me.getStore('hourTimecardList').getCount() > 0) {
			var duplicate = false;

			var hourTimecardListStore = me.getStore('hourTimecardList');
			hourTimecardListStore.each(function(record) {
				if (isUpdateClick) {
					if (Ext.util.Format.date(new Date(record.get('workStartDate') + ' '), Helper.getDefaultDateFormat()) == Ext.util.Format.date(new Date(hourcardGross.get('workStartDate')), Helper.getDefaultDateFormat()) && (record.get('payType') == hourcardGross.get('payType'))
							&& (record.get('timecardGrossId') != hourcardGross.get('timecardGrossId'))) {
						duplicate = true;
					}
				} else {
					if (Ext.util.Format.date(new Date(record.get('workStartDate') + ' '), Helper.getDefaultDateFormat()) == Ext.util.Format.date(new Date(hourcardGross.get('workStartDate')), Helper.getDefaultDateFormat()) && (record.get('payType') == hourcardGross.get('payType'))) {
						duplicate = true;
					}
				}
			});

			if (duplicate) {
				Ext.Msg.show({
					title : "Hour-card",
					msg : "This has the same start date and pay type as a row already in the list. Please click 'Confirm' to add this row to the list otherwise 'Cancel'",
					buttons : Ext.Msg.OKCANCEL,
					buttonText : {
						ok : 'Confirm'
					},
					icon : Ext.Msg.QUESTION,
					fn : function(btn) {
						if (btn === 'ok') {
							me.validateDate(isOldDate, isFutureDate, hourcardGross, isUpdateClick, isSaveAsNewClick);
						}
					}
				});
			} else {
				me.validateDate(isOldDate, isFutureDate, hourcardGross, isUpdateClick, isSaveAsNewClick);
			}
		} else {
			me.validateDate(isOldDate, isFutureDate, hourcardGross, isUpdateClick, isSaveAsNewClick);
		}
	},

	validateDate : function(isOldDate, isFutureDate, hourcardGross, isUpdateClick, isSaveAsNewClick) {
		var me = this;
		if (isOldDate || isFutureDate) {
			if (isFutureDate) {
				me.showConfirmation("Work End Date is 6 months after the current date. Do you want to continue?", hourcardGross, isUpdateClick, isSaveAsNewClick);
			}
			if (isOldDate) {
				me.showConfirmation("Work Start Date is 6 months before/after the current date. Do you want to continue?", hourcardGross, isUpdateClick, isSaveAsNewClick);
			}
		} else {
			me.addHourcardGross(hourcardGross, isUpdateClick, isSaveAsNewClick);
		}
	},
	showConfirmation : function(message, hourcardGross, isUpdateClick, isSaveAsNewClick) {
		var me = this;
		Ext.Msg.show({
			title : 'Confirm',
			msg : message,
			buttons : Ext.Msg.YESNO,
			icon : Ext.Msg.QUESTION,
			fn : function(btn) {
				if (btn === "yes") {
					// code to add hourcard gross
					me.addHourcardGross(hourcardGross, isUpdateClick, isSaveAsNewClick);
				}
			}
		});
	},

	addHourcardGross : function(hourcardGross, isUpdateClick, isSaveAsNewClick) {
		var me = this;
		var hourcardGrossStore = me.lookupReference('hourcardGrid').getStore();
		if (!isUpdateClick) {
			hourcardGross.set('timecardGrossId', 0);
			hourcardGrossStore.add(hourcardGross);
		} else {
			var id = me.lookupReference('hourcardGrid').getSelection()[0].get('id');
			var recordIndex = hourcardGrossStore.findExact('id', id);
			hourcardGrossStore.removeAt(recordIndex);
			hourcardGross.set('id', id);
			hourcardGrossStore.insert(recordIndex, hourcardGross);
			// select record after update
			me.lookupReference('hourcardGrid').getSelectionModel().select(recordIndex);
		}

		for (var i = 0; i < me.modifiedRecords.length; i++ ) {
			if (me.modifiedRecords[i].get('id') == hourcardGross.get('id')) {
				me.modifiedRecords.splice(i, 1);
			}
		}
		// set totals
		me.setTotals(hourcardGrossStore, true, isSaveAsNewClick, []);
		var paidGross = me.lookupReference('paidGrossField').getValue();
		var totalGross = me.lookupReference('totalGrossAmount').getValue();
		var isBatchDefualt = me.lookupReference('isBatchDefaultField').getValue();
		hourcardGrossStore.each(function(record) {
			if (record.get('actualWorkHours') != null && (record.get('actualWorkHours') == 0)) {
				totalGross = totalGross - parseFloat(record.get('payAmount'));
			}
		});
		if (isSaveAsNewClick && isBatchDefualt == undefined) {
			me.modifiedRecords.push(hourcardGross);
		} else if (isUpdateClick || paidGross != totalGross) {
			me.modifiedRecords.push(hourcardGross);
		} else if (hourcardGross.get('actualWorkHours') == 0) {
			me.modifiedRecords.push(hourcardGross);
		}
		me.setDefaultValues(isUpdateClick, isSaveAsNewClick);
		me.lookupReference('workStartDateField').focus();
		me.lookupReference('workStartDateField').selectText();
	},

	setColor : function(hourcardGross, i) {
		var isFringe = me.fringeRecord(hourcardGross);
		if ((Helper.getCurrentClientData().isForceNoFringeCalc != 1) && isFringe && me.isEnableFringes) {
			me.lookupReference('hourcardGrid').getView().removeRowCls(i, 'bw-TextField bw-TextField-Disabled');
			me.lookupReference('hourcardGrid').getView().addRowCls(i, 'bw-TextField-Disabled');
		} else if ((Helper.getCurrentClientData().isForceNoFringeCalc != 1) && !isFringe && !me.isEnableFringes) {
			me.lookupReference('hourcardGrid').getView().removeRowCls(i, 'bw-TextField bw-TextField-Disabled');
			me.lookupReference('hourcardGrid').getView().addRowCls(i, 'bw-TextField-Disabled');
		} else {
			me.lookupReference('hourcardGrid').getView().addRowCls(i, 'bw-TextField');
		}
	},

	setTotals : function(hourcardGrossListStore, isDeletedFlow, iSaveNewFlow, deletedRecords) {
		var me = this;
		var total = 0.00;
		var totGross = 0.00;
		var expenseAmount = 0.00;
		if (iSaveNewFlow) {
			totGross = parseFloat(me.lookupReference('totalGrossAmount').getValue());
		}
		var hasZeroWorkedHours = false;
		var hasWorkedHours = false;

		if (deletedRecords.length > 0) {
			for (var i = 0; i < deletedRecords.length; i++) {
				var record = deletedRecords[i];
				var actualtWorkHours = record.get && record.get('actualWorkHours');

				if (actualtWorkHours == 0) {
					hasZeroWorkedHours = true;
				} else if (actualtWorkHours > 1) {
					hasWorkedHours = true;
				}

				if (hasZeroWorkedHours && hasWorkedHours) {
					break; // Exit early once both are found
				}
			}
		}

		if (hasZeroWorkedHours && hasWorkedHours) {
			for (var i = 0; i < deletedRecords.length; i++) {
				var record = deletedRecords[i];
				var actualtWorkHours = record.get && record.get('actualWorkHours');
				if (actualtWorkHours == 0) {
					totGross = totGross - parseFloat(record.get('payAmount'));
				}
			}
		}

		hourcardGrossListStore.each(function(record) {
			if (record.get('payAmount') != null) {
				total = total + parseFloat(record.get('payAmount'));
			}
			if (record.get('actualWorkHours') != null && (record.get('actualWorkHours') == 0)) {
				totGross = totGross - parseFloat(record.get('payAmount'));
			}
		});
		// code to show total
		me.lookupReference('totalGrossField').setText('Total Gross: ' + total.toFixed(2));
		me.lookupReference('totalGrossAmount').setValue(total.toFixed(2));
		var paidGross = me.lookupReference('paidGrossField').getValue();
		if (paidGross != null && parseFloat(paidGross) > 0 && isDeletedFlow == true
			&& paidGross == totGross.toFixed(2)) {
			me.calcGrossforLine(true, iSaveNewFlow);
		}
	},

	isValidContent : function() {
		var me = this;
		var trackingKeyRecord = Helper.getCurrentTrackingKeyData();
		var regExp = /^(0[1-9]|1[012])[- \/\.](0[1-9]|[12][0-9]|3[01])[- \/\.](19|20)\d\d+$/;
		var jobDescription = me.lookupReference('jobTitleCombo').getRawValue();
		if (Ext.isEmpty(me.lookupReference('workStartDateField')) || me.lookupReference('workStartDateField').getRawValue().length != 10 || !regExp.test(me.lookupReference('workStartDateField').getRawValue())) {
			Helper.showMessage("Error", "Work Start Date must be Valid!", null, Ext.MessageBox.ERROR);
			me.lookupReference('workStartDateField').focus();
			return false;
		}
		if (Ext.isEmpty(me.lookupReference('workEndDateField')) || me.lookupReference('workEndDateField').getRawValue().length != 10 || !regExp.test(me.lookupReference('workEndDateField').getRawValue())) {
			Helper.showMessage("Error", "Work End Date must be Valid!", null, Ext.MessageBox.ERROR);
			me.lookupReference('workEndDateField').focus();
			return false;
		}
		if (me.lookupReference('workStartDateField').getValue() != null && new Date(me.lookupReference('workEndDateField').getValue()) < new Date(me.lookupReference('workStartDateField').getValue())) {
			Helper.showMessage("Error", "Work End Date must be after Work Start Date!", null, Ext.MessageBox.ERROR);
			me.lookupReference('workEndDateField').focus();
			return false;
		}
		if (me.lookupReference('payTypeIdTxtField').getValue() == null || me.lookupReference('payTypeIdTxtField').getValue() < 1) {
			Helper.showMessage("Error", "Pay Type must be a valid pay type!", null, Ext.MessageBox.ERROR);
			me.lookupReference('payTypeTxtField').focus();
			return false;
		}

		if((me.payTypeInformation!=undefined && me.payTypeInformation!=null && me.payTypeInformation.isMealPenalty!=null && me.payTypeInformation.isMealPenalty!=undefined && me.payTypeInformation.isMealPenalty==1) && me.lookupReference('unionLocalCombo').store.data.items[0].data.unionId=='399' &&  me.lookupReference('unionLocalCombo').store.data.items[0].data.isDispalyMP==1){
					if (me.lookupReference('mp1Units').getValue() == null || me.lookupReference('mp1Units').getValue() < 0) {
						Helper.showMessage("Error", "Please enter values in AM and PM fields!", null, Ext.MessageBox.ERROR);
						me.lookupReference('mp1Units').focus();
						return false;
					}
					if(me.lookupReference('mp2Units').getValue() == null || me.lookupReference('mp2Units').getValue() < 0){
						Helper.showMessage("Error", "Please enter values in AM and PM fields!", null, Ext.MessageBox.ERROR);
						me.lookupReference('mp2Units').focus();
						return false;
					}
			}


		if (trackingKeyRecord.tk1Req != null && trackingKeyRecord.tk1Req == 1 && Ext.isEmpty(me.lookupReference('tk1Name').getValue())) {
			return me.checkRequiredTrackingKey(trackingKeyRecord.tk1Name, me.lookupReference('tk1Name'));
		}
		if (trackingKeyRecord.tk2Req != null && trackingKeyRecord.tk2Req == 1 && Ext.isEmpty(me.lookupReference('tk2Name').getValue())) {
			return me.checkRequiredTrackingKey(trackingKeyRecord.tk2Name, me.lookupReference('tk2Name'));
		}
		if (trackingKeyRecord.tk3Req != null && trackingKeyRecord.tk3Req == 1 && Ext.isEmpty(me.lookupReference('tk3Name').getValue())) {
			return me.checkRequiredTrackingKey(trackingKeyRecord.tk3Name, me.lookupReference('tk3Name'));
		}
		if (trackingKeyRecord.tk4Req != null && trackingKeyRecord.tk4Req == 1 && Ext.isEmpty(me.lookupReference('tk4Name').getValue())) {
			return me.checkRequiredTrackingKey(trackingKeyRecord.tk4Name, me.lookupReference('tk4Name'));
		}
		if (trackingKeyRecord.tk5Req != null && trackingKeyRecord.tk5Req == 1 && Ext.isEmpty(me.lookupReference('tk5Name').getValue())) {
			return me.checkRequiredTrackingKey(trackingKeyRecord.tk5Name, me.lookupReference('tk5Name'));
		}
		if (trackingKeyRecord.tk6Req != null && trackingKeyRecord.tk6Req == 1 && Ext.isEmpty(me.lookupReference('tk6Name').getValue())) {
			return me.checkRequiredTrackingKey(trackingKeyRecord.tk6Name, me.lookupReference('tk6Name'));
		}
		if (trackingKeyRecord.tk7Req != null && trackingKeyRecord.tk7Req == 1 && Ext.isEmpty(me.lookupReference('tk7Name').getValue())) {
			return me.checkRequiredTrackingKey(trackingKeyRecord.tk7Name, me.lookupReference('tk7Name'));
		}
		if (trackingKeyRecord.tk8Req != null && trackingKeyRecord.tk8Req == 1 && Ext.isEmpty(me.lookupReference('tk8Name').getValue())) {
			return me.checkRequiredTrackingKey(trackingKeyRecord.tk8Name, me.lookupReference('tk8Name'));
		}
		if (trackingKeyRecord.tk9Req != null && trackingKeyRecord.tk9Req == 1 && Ext.isEmpty(me.lookupReference('tk9Name').getValue())) {
			return me.checkRequiredTrackingKey(trackingKeyRecord.tk9Name, me.lookupReference('tk9Name'));
		}
		if (trackingKeyRecord.tk10Req != null && trackingKeyRecord.tk10Req == 1 && Ext.isEmpty(me.lookupReference('tk10Name').getValue())) {
			return me.checkRequiredTrackingKey(trackingKeyRecord.tk10Name, me.lookupReference('tk10Name'));
		}
		var employeeTypeField = me.lookupReference('employeeTypeField').getValue();
		var msg = '';
		if (employeeTypeField != 'W2' && employeeTypeField != 'CORP' && Helper.getEorId() == 1) {
			var jobDescription = me.lookupReference('jobTitleCombo').getRawValue();
			if (me.lookupReference('workLocationCombo').getSelectedRecord().get('country') != 'US') {
				msg = 'NRA Employees with Foreign Location is not allowed.';
				me.lookupReference('workLocationCombo').focus();
			} 
			if ((jobDescription != null && jobDescription.indexOf("FOREIGN") != -1)) {
				msg = 'NRA Employees with Foreign Title is not allowed. <br/>' + msg;
				me.lookupReference('jobTitleCombo').focus();
			}
			if (!Ext.isEmpty(msg)) {
				Helper.showMessage("Warning", msg);
			}
		}
		return true;
	},

	checkRequiredTrackingKey : function(trackingKeyName, fieldReference) {
		Helper.showMessage("Error", "Tracking key " + trackingKeyName + " must not be empty!", null, Ext.MessageBox.ERROR);
		fieldReference.focus();
		return false;
	},
	onUpdateBtnClick : function() {
		var me = this;
		me.updatedHourtimecard = true;
		me.saveHourcardGross(true);
	},
	onDeleteBtnClick : function() {
		var me = this;
		me.currentForm = me.lookupReference('hourcardForm');
		me.currentGrid = me.lookupReference('hourcardGrid');
		var hourcardGrossSelection = me.lookupReference('hourcardGrid').getSelection();
		var totalGrossCountInGrid = 0;
		var totalFringeCountInGrid = 0;
		var deleteGrossCount = 0;
		var deleteFringeCount = 0;
		var deletedRecords = [];
		if (hourcardGrossSelection != null) {
			// me.isNew = false;
			// Remove the hourcard gross
			var hourcardGrossStore = me.lookupReference('hourcardGrid').getStore();
			var totalGridLength = hourcardGrossStore.data.length;
			for(var k=0; k < totalGridLength; k++){
				var isFringe = me.fringeRecord(hourcardGrossStore.data.items[k].data);
				if(me.isEnableFringes){
					if (isFringe == true) {
						totalFringeCountInGrid ++;
					}else{
						totalGrossCountInGrid ++;
					}
				}else {
					if(isFringe == true) {
						totalGrossCountInGrid++;
					}else{
						totalFringeCountInGrid++;
					}

				}
			}
			for (var i = 0; i < hourcardGrossSelection.length; i++) {
				var hourcardGross = hourcardGrossSelection[i];
				var isFringe = me.fringeRecord(hourcardGross.data);
				if(me.isEnableFringes){
					if (isFringe == true) {
						deleteFringeCount ++;
					}else{
						deleteGrossCount ++;
					}
				}else {
					if(isFringe == true) {
						deleteGrossCount++;
					}else{
						deleteFringeCount++;
					}
				}
				var recordIndex = hourcardGrossStore.indexOf(hourcardGross);
				if (hourcardGross.get('timecardGrossId') > 0) {
					hourcardGross.set('deleted', 1);
					var modifiedRecordIndex = me.modifiedRecords.findIndex(function(record) {
						return record.get('id') === hourcardGross.get('id');
					});
					if (modifiedRecordIndex !== -1) {
						me.modifiedRecords.splice(modifiedRecordIndex, 1);
					}
					me.modifiedRecords.push(hourcardGross);
					deletedRecords.push(hourcardGross);
					hourcardGrossStore.remove(hourcardGross);
				} else {
					hourcardGrossStore.removeAt(recordIndex);
					for (var k = 0; k < me.modifiedRecords.length; k++) {
						if (me.modifiedRecords[k].get('id') === hourcardGross.get('id')) {
							me.modifiedRecords.splice(k, 1);
						}
					}
				}
			}
			for (var i = 0; i < hourcardGrossSelection.length;i++) {
				for (var j = 0; j < me.copyEntrieRecords.length; j++) {
					if (me.copyEntrieRecords[j].data.id == hourcardGrossSelection[i].data.id) {
						me.copyEntrieRecords.splice(j, 1);
					}
				}
			}
			var totalCount = totalGrossCountInGrid-deleteGrossCount;
			totalCount >0 ? me.lookupReference('saveHourcardButton').enable() : me.lookupReference('saveHourcardButton').disable();
			me.setDefaultValues(false, false);
			me.setTotals(hourcardGrossStore, true, true, deletedRecords);
			me.renderColor();

		} else {
			me.lookupReference('saveAsNewButton').enable();
			me.lookupReference('updateButton').disable();
			me.lookupReference('deleteButton').disable();
			me.renderColor();
			Helper.showMessage('Error', 'Please select a row from the Pay Card list!', null, Ext.MessageBox.ERROR);
			return;
		}
	},
	onClearBtnClick : function() {
		var me = this;
		var sickTimeAccrualCheckBoxValue;
		var batchDefaultLocation = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getSelectedRecord().get('projectLocationId');
		if (me.modifiedRecords == undefined || me.modifiedRecords == null && me.modifiedRecords.length <= 0) {
			me.modifiedRecords = [];
			while(me.copyEntrieRecords.length > 0) {
				me.copyEntrieRecords.pop();
			}
		}
		if (me.lookupReference('sickTimeAccrualCheckBox') != undefined && me.lookupReference('sickTimeAccrualCheckBox') != null) {
			sickTimeAccrualCheckBoxValue = me.lookupReference('sickTimeAccrualCheckBox').getValue();
		} else {
			sickTimeAccrualCheckBoxValue = 0;
		}
		me.lookupReference('hourcardForm').reset();
		me.lookupReference('contractCombo').show();
		me.lookupReference('contractComboDspField').hide();
		me.ignoreWorkStartDateCascade = false;
		me.setDefaultValues(false, false);
		me.lookupReference('workLocationCombo').setValue(batchDefaultLocation);
		me.lookupReference('sickTimeAccrualCheckBox').setValue(sickTimeAccrualCheckBoxValue);
		me.lookupReference('calculateRateField').setValue(me.defaultPayRate);
		me.lookupReference('expenseLocationField').hide();
		me.lookupReference('expenseLocationField').setValue('');
	},
	setDefaultValues : function(isUpdateClick, isSaveAsNewClick) {
//		Helper.showProgressWin('Loading...', 'Please wait...');
		// write code here to populate the default values
		var me = this;
		if(me.isNegativeTimeCard==false) {
			if (me.isOpen()) {
				me.lookupReference('saveAsNewButton').enable();
			}
		}
		me.lookupReference('updateButton').disable();
		me.lookupReference('deleteButton').disable();
		if (me.hourcardHeaderDetail != null) {
			var hourcardHeader = me.hourcardHeaderDetail;
			if (hourcardHeader.contractType == null) {
				hourcardHeader.contractType = Helper.getCurrentProjectData().contractType;
			}
			if (!isUpdateClick && !isSaveAsNewClick) {
				me.loadDependentComboStore(hourcardHeader.getData().unionLocalId, hourcardHeader.getData().contractId, hourcardHeader.getData().contractUnionId, hourcardHeader.getData().contractUnionScheduleId, hourcardHeader.getData().contractUnionScheduleOccupationId,
						hourcardHeader.getData().projectLocationId, hourcardHeader.getData().clientProductionJobNumberId, hourcardHeader.getData().workZoneId, hourcardHeader.getData().workStatus, hourcardHeader.contractType, null);
			}
		}
		me.createDynamicTabIndexes(true); // setDefaultValues
//		Ext.MessageBox.hide();
	},
	onSaveHourCardBtnClick : function() {
		var me = this;
		if (me.copyEntrieRecords && me.copyEntrieRecords.length > 0) {
			if (me.modifiedRecords && me.modifiedRecords.length > 0) {
				Ext.Array.each(me.copyEntrieRecords, function (record) {
					var exists = false;
					try {
						Ext.Array.each(me.modifiedRecords, function (rec) {
							if (String(rec.data.id) === String(record.data.id)) {
								exists = true;
							}
						});
					} catch (e) {
						// console.error("Error comparing timecardDayId:", e);
					}
					if (!exists) {
						me.modifiedRecords.push(record);
					}
				});
			} else {
				// modifiedRecords is empty → push all
				Ext.Array.each(me.copyEntrieRecords, function (rec) {
					me.modifiedRecords.push(rec);
				});
			}
		}

		if (me.modifiedRecords.length == 0) {
			Helper.showMessage('Warning', "No changes have been made to the HourCard.", null, Ext.MessageBox.WARNING);
			return;
		}
		var hourTimecardDto = {};
		var hourcardGrossStore = me.lookupReference('hourcardGrid').getStore();

       // Get all records as an array
		var allRecords = hourcardGrossStore.getRange();

       // Filter the array without changing the store
		var filteredRecords = allRecords.filter(function (record) {
			var contractId = record.get('contractId');
			return contractId !== null && contractId !== undefined && contractId !== '' && contractId !== 0;
		});


		if (filteredRecords.length > 1) {
			for (var i = 0; i < filteredRecords.length; i++) {
				for (var j = i + 1; j < filteredRecords.length; j++) {
					if (!filteredRecords[i].data.payTypeCode.startsWith('FR') && !filteredRecords[j].data.payTypeCode.startsWith('FR') && (filteredRecords[i].data.contractId != filteredRecords[j].data.contractId)) {
						if (!filteredRecords[i].data.timecardHeaderId || !filteredRecords[j].data.timecardHeaderId) {
							//convert msg to list
							me.setMessageListValues("There is more than one contract within this hourcard. Please key only one contract per hourcard.","W");
							return;
						} else {
							hourTimecardDto.isContractError = 1;
						}
					}
				}

			}
		}
		if (me.isOverride) {
			var hourcardGrossStore = me.lookupReference('hourcardGrid').getStore();
			me.modifiedRecords = [];
			while(me.copyEntrieRecords.length > 0) {
				me.copyEntrieRecords.pop();
			}
			if (hourcardGrossStore.getCount() > 0) {
				for (var i = 0; i < hourcardGrossStore.getCount(); i++ ) {
					me.modifiedRecords.push(hourcardGrossStore.getAt(i));
				}
			}
		}
		if (me.hourcardHeaderDetail != null) {
			me.hourcardHeaderDetail.set('firstName', me.lookupReference('firstNameField').getValue());
			me.hourcardHeaderDetail.set('lastName', me.lookupReference('lastNameField').getValue());
			if(Ext.isEmpty(me.hourcardHeaderDetail.get('timecardHeaderId')) || me.hourcardHeaderDetail.get('timecardHeaderId') <= 0) {
				if (Ext.isEmpty(me.hourcardHeaderDetail.get('firstName'))) {
					//convert msg to list
					me.setMessageListValues("First Name cannot be blank.","E");
					return;
				}
				if (Ext.isEmpty(me.hourcardHeaderDetail.get('lastName'))) {
					//convert msg to list
					me.setMessageListValues("Last Name cannot be blank.","E");
					return;
				}

			}
		}
		var wComp = "";
		if ((Helper.getCurrentClientData() != null) && (Helper.getCurrentClientData().wcompTypeCode != null)) {
			wComp = Helper.getCurrentClientData().wcompTypeCode;
		}
		if ((Helper.getCurrentProjectData() != null) && (Helper.getCurrentProjectData().workersCompensationTypeCode != null) && (Helper.getCurrentProjectData().workersCompensationTypeCode.length > 0)) {
			wComp = Helper.getCurrentProjectData().workersCompensationTypeCode;
		}
		hourTimecardDto.wcompTypeCode = wComp;

		me.hourcardHeaderDetail.set('eorId', Helper.getEorId());
		me.hourcardHeaderDetail.set('clientId', Helper.getCurrentClientData().clientId);
		me.hourcardHeaderDetail.set('projectId', Helper.getProjectId());
		me.hourcardHeaderDetail.set('batchId', Helper.getBatchId());
		me.hourcardHeaderDetail.set('batchType', Helper.getBatchType());
		me.hourcardHeaderDetail.set('contractType', Helper.getCurrentProjectData().contractType);
		me.hourcardHeaderDetail.set('wcompTypeCode', wComp);
		me.hourcardHeaderDetail.set('ssn', me.lookupReference('ssnField').getValue());
		me.hourcardHeaderDetail.set('updateUser', Helper.getLoginUserId());
		me.hourcardHeaderDetail.set('totalGross', me.lookupReference('totalGrossAmount').getValue());
		me.hourcardHeaderDetail.set('eorEmployeeId', me.lookupReference('eorEmployeeIdField').getValue());
		me.hourcardHeaderDetail.set('payFrequency', me.lookupReference('payFrequency').getValue());
		me.hourcardHeaderDetail.set('roundedGross', me.lookupReference('grossRoundValue').getValue());
		me.hourcardHeaderDetail.set('isBatchDefault', me.lookupReference('isBatchDefaultField').getValue());
		me.hourcardHeaderDetail.set('estimatedGross', me.lookupReference('estimatedGrossField').getValue());
		me.hourcardHeaderDetail.set('isContractError',hourTimecardDto.isContractError == undefined ? 0 : hourTimecardDto.isContractError);
		var hourcardGrossList = [];
		var hourDateList	= [];
		var count = me.modifiedRecords.length;
		var isHomeState = 0;
		
		
		for (var i = 0; i < count; i++ ) {
			var hourcardGross = me.modifiedRecords[i].getData();
			delete hourcardGross['id'];

			if (me.keepHourcardGrossList == true || me.isOverride) {
				hourcardGross.timecardDayId = 0;
				hourcardGross.timecardGrossId = 0;
				hourcardGross.timecardHeaderId = 0;
			}
			if (hourcardGross.locationCode == 'HS - HS' && hourcardGross.workCountry == 'HC') {
				isHomeState = 1;
			}
			if (me.keepHourcardGrossList == true) {
				var employeeTypeField = me.lookupReference('employeeTypeField').getValue();
				if (employeeTypeField != 'W2' && employeeTypeField != 'CORP' && Helper.getEorId() == 1) {
					
					if (hourcardGross.workCountry != 'US') {
						me.isForeignLocation = 'NRA Employees with Foreign Location is not allowed';
					}
					if ((hourcardGross.occupationDescription != null && hourcardGross.occupationDescription.indexOf("FOREIGN") != -1)) {
						me.isForeignTitle = 'NRA Employees with Foreign Title is not allowed';
					}
				}
			}
            hourcardGross.amountBDefault = hourcardGross.amountBDefault
			hourcardGross.workStartDate = Ext.util.Format.date(hourcardGross.workStartDate + ' ', 'Y-m-d');
			hourcardGross.workEndDate = Ext.util.Format.date(hourcardGross.workEndDate + ' ', 'Y-m-d');
			me.hourcardHeaderDetail.set('contractId', me.modifiedRecords[0].getData().contractId);
			
			hourcardGrossList.push(hourcardGross);
		}
		if(!Ext.isEmpty(Helper.getCurrentClientData().hasPayPeriod) && Helper.getCurrentClientData().hasPayPeriod === 1
			&& !Ext.isEmpty(Helper.getCurrentClientData().payPeriodSOW) && Helper.getCurrentClientData().payPeriodSOW.toLowerCase() === 'Semi-monthly'.toLowerCase()) {
			for(var i = 0; i < hourcardGrossStore.data.items.length; i++) {
				hourDateList.push(hourcardGrossStore.data.items[i].data);
			}
			if(hourDateList.length> 1){
				var result = me.validateTimecardDates(hourDateList);
				if (!Ext.isEmpty(result) && !result.isValid) {
					me.setMessageListValues(result.message,"E");
					return;
				}
			}
		}
		var hourcardGrossStoreItems = Ext.ComponentQuery.query('#hourcardGrid')[0].getStore().data.items;
		var workedHoursTotal = 0;
		//var modifiedRecords = me.modifiedRecords[i].getData();
		for (var i = 0; i < hourcardGrossStoreItems.length; i++) {
			var record = hourcardGrossStoreItems[i].data;
			if (record.isWorkedHours == 1) {
				workedHoursTotal = workedHoursTotal + parseFloat(record.payAmount);
			}
		}

		hourTimecardDto = me.hourcardHeaderDetail.getData();
		hourTimecardDto.workedHoursTotal = workedHoursTotal.toFixed(2);
		hourTimecardDto.prevTypeCardTypeId = me.prevTypeCardTypeId;
		hourTimecardDto.isHomeState = isHomeState;
		if (me.prevTypeCardTypeId != null) {
			hourTimecardDto.rateUnits = me.rateUnits;
		}
		if (me.isOverride) {
			hourTimecardDto.timecardHeaderOverridenFromId = hourTimecardDto.timecardHeaderId;
			hourTimecardDto.timecardHeaderId = 0;
			hourTimecardDto.isOverride = 1;
		} else {
			hourTimecardDto.isOverride = 0;
		}
		delete hourTimecardDto['id'];
		hourTimecardDto.isEnableFringes = me.isEnableFringes == true ? 0 : 1;
		hourTimecardDto.hourTimecardGrossList = hourcardGrossList;
		delete hourTimecardDto.createdOn;
		delete hourTimecardDto.createdId;
		// reseting the modified records on savex`
		me.modifiedRecords = [];
        while(me.copyEntrieRecords.length > 0) {
			me.copyEntrieRecords.pop();
		}


		// Handle messages grid (import errors/warnings)
		var grid = me.lookupReference('messagesListGrid');
		if (grid) {
			var store = grid.getStore();
			var messages = [];
			store.each(function (record) {
				var selected = record.get('selected');
				var isResolved = record.get('isResolved');
				var severity = record.get('severity');
				var isImportError = record.get('isImportError');
                var isCapsValidation = record.get('isCapsValidation') ? record.get('isCapsValidation') : 0;
				// Business Rule: if selected, unresolved, and error or warning => resolve it
				if (isImportError === 1 && severity === 'E' && isResolved === 0) {
					messages.push({
						message: record.get('message'),
						isResolved: 1,
						sourceId: record.get('sourceId'),
						importErrorId: record.get('importErrorId'),
						isImportError: record.get('isImportError'),
						severity: severity,
						updateUser: Helper.getLoginUserId(),
                        isCapsValidation: isCapsValidation
					});
				} else if (isImportError === 0 && selected && severity === 'E' && isResolved === 0) {
                    var sourceId = record.get('sourceId');
                    var hasMatch = hourTimecardDto.hourTimecardGrossList.some(function (grossRec) {
                        return (grossRec.timecardDayId == sourceId || grossRec.timecardGrossId == sourceId) || grossRec.timecardHeaderId == sourceId;
                    });
                    if (hasMatch) {
                        messages.push({
                            message: record.get('message'),
                            isResolved: 1,
                            sourceId: record.get('sourceId'),
                            importErrorId: record.get('importErrorId'),
                            isImportError: record.get('isImportError'),
                            severity: severity,
                            updateUser: Helper.getLoginUserId(),
                            isCapsValidation: isCapsValidation
                        });
                    }
				} else if (selected && severity === 'W' && isResolved === 0) {
					messages.push({
						message: record.get('message'),
						isResolved: 1,
						sourceId: record.get('sourceId'),
						importErrorId: record.get('importErrorId'),
						isImportError: record.get('isImportError'),
						severity: severity,
						updateUser: Helper.getLoginUserId(),
                        isCapsValidation: isCapsValidation
					});
				}
			});

			if (messages.length > 0) {
				hourTimecardDto.importTimecardMessageList = messages;
			} else {
				hourTimecardDto.importTimecardMessageList = [];
			}
		}
		me.saveHourTimecard(hourTimecardDto, false, "hourTimecardController/saveOrUpdateHourTimecard");
},
	saveHourTimecard : function(formValues, isPaidGrossFlow, url) {
		// write code here to save hour card
		var me = this;
		var isClientUser = Helper.isClientUser() == true ? 1 : 0;
		if(formValues.timecardHeaderId == null ||  formValues.timecardHeaderId == undefined || formValues.timecardHeaderId == 0){
			if(isClientUser == 1){
				formValues.source = 'CapsPay-Ext';
			}else{
				formValues.source = 'CapsPay-Int';
			}
		}
		me.showProgressWindow('Updating, please wait...', 'Updating...');
		Ext.Ajax.request({
			url : url,
			timeout : 360000,
			method : 'POST',
			jsonData : formValues,
			success : function(response) {
				try {
					if (response != null) {
						var hourcardDetail = Ext.decode(response.responseText);
						if (hourcardDetail != null && hourcardDetail.headerErrors != null && hourcardDetail.headerErrors.length > 0) {
							//reload message grid list store
							var messageGrid = me.lookupReference('messagesListGrid').getStore();
							if (messageGrid) {
								messageGrid.loadData(hourcardDetail.headerErrors);
								me.onMessagesLoad(messageGrid, messageGrid.getRange());
							}
							Helper.setComputeFlag(false);
							// Hide the progress bar upon success of operation
							Ext.MessageBox.hide();
							return;
						}
					}
					// set compute flag to auto refresh timecard screen
					Helper.setComputeFlag(true);
					// reseting the modified records on save
					me.modifiedRecords = [];
					me.keepHourcardGrossList = false;
					while(me.copyEntrieRecords.length > 0) {
						me.copyEntrieRecords.pop();
					}
					if (response != undefined) {
						var hourcardDetail = Ext.decode(response.responseText);
						if (hourcardDetail.hourTimecardGrossList != null) {
							me.lookupReference('hourcardGrid').getStore().removeAll();
							me.lookupReference('hourcardGrid').getStore().loadData(hourcardDetail.hourTimecardGrossList);
							me.lookupReference('viewDeductionButton').enable();
							me.lookupReference('viewFringeButton').enable();
							me.lookupReference('recalculateFringeButton').enable();
						}
						me.prevTypeCardTypeId = null;
						me.rateUnits = '';

						Ext.apply(me.hourcardHeaderDetail.data, me.loadHourcard(hourcardDetail.timecardHeaderId, me.batchStatus, me));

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
					}
				} catch (ex) {
					// set compute flag to auto refresh timecard screen
					Helper.setComputeFlag(false);
					// Hide the progress bar upon success of operation
					Ext.MessageBox.hide();
					if (ex.message) {
						Ext.Msg.alert('Status', 'Exception: ' + ex.message);
					}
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

	showErrors : function(errorList, isWarning) {
		var errorWindow = Ext.create('CapsPay.view.timecard.ClientValidationWindow');
		var errorTextAreaField = Ext.ComponentQuery.query('#clientValidationWindowId', errorWindow)[0];
		if (isWarning) {
			errorWindow.setTitle('Warning');
		} else {
			errorWindow.setTitle('Error/Warning');
		}		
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

	onViewFringesBtnClick : function() {
		var me = this;
		if (me.hourcardHeaderDetail != null && me.hourcardHeaderDetail.data.timecardHeaderId != null && me.hourcardHeaderDetail.data.timecardHeaderId > 0) {
			var fringeView = Ext.create('CapsPay.view.timecard.fringe.Fringe');
			fringeView.getController().timecardHeaderId = me.hourcardHeaderDetail.data.timecardHeaderId;
			fringeView.getController().isShowEmployeeFringes = 1;
			fringeView.getController().getFringeList(1);
			// if batch type is accrual payout or batch is not open then hide edit fringes button
			var fringeEditButton = Ext.ComponentQuery.query('#fringeEditBtnItemId', fringeView)[0];
			if (fringeEditButton != null) {
				if (Helper.isAccrualPayoutBatch(Helper.getBatchType()) || !me.isOpen()) {
					fringeEditButton.disable();
				} else {
					fringeEditButton.enable();
				}
			}
		}
	},
	onRecalcFringesBtnClick : function() {
		var me = this;
		if (me.modifiedRecords.length > 0) {
			Helper.showMessage('Information', "The HourCard has changes that must be Saved to recalculate fringes.", null, Ext.MessageBox.INFO);
			return;
		}
		// Recalculate fringes
		if (me.hourcardHeaderDetail != null) {
			me.recalculateFringes(me.hourcardHeaderDetail);
		}
	},
	recalculateFringes : function(hourcardDetail) {
		// write code here to recalculate fringes
		var me = this;
		var calculateAccruals = true;
		if (hourcardDetail.get('batchType') != null && hourcardDetail.get('batchType').toUpperCase() == 'ACCR-PAYOUT') {
			calculateAccruals = false;
		}
		var params = {
			'batchId' : hourcardDetail.get('batchId'),
			'timecardHeaderId' : hourcardDetail.get('timecardHeaderId'),
			'userId' : Helper.getLoginUserId(),
			'calculateAccruals' : calculateAccruals
		};

		Ext.Ajax.setTimeout(360000);
		Ext.Ajax.request({
			url : 'hourTimecardController/recalculateFringes',
			timeout : 360000,
			method : 'GET',
			params : params,
			success : function(response) {
				try {
					var hourcardList = me.getStore('hourTimecardList');
					if (hourcardList) {
						var timecardHeaderId = hourcardList.getAt(0).get('timecardHeaderId');
						var hourcardDetail = Ext.decode(response.responseText);
						if (hourcardDetail != null && hourcardDetail == -1) {
							var fringeErrorWindow = Ext.create('CapsPay.view.timecard.fringe.FringeErrorWindow');
							var fringeErrorViewController = fringeErrorWindow.getController();

							var fringeErrorStore = fringeErrorViewController.getStore('fringeErrorList');
							fringeErrorStore.getProxy().setExtraParams({
								'timecardHeaderId' : timecardHeaderId
							});
							fringeErrorStore.load();
						}
					}
				} catch (ex) {
					// Hide the progress bar upon success of operation
					Ext.MessageBox.hide();
					if (ex.message) {
						Ext.Msg.alert('Status', 'Exception: ' + ex.message);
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
	onViewDeductionsBtnClick : function() {
		var me = this;
		var deductionView = null;
		deductionView = Ext.create('CapsPay.view.timecard.deduction.Deduction');
		// deductionView.getController().setTrackingKeys();
		if (me.hourcardHeaderDetail != null && me.hourcardHeaderDetail.get('timecardHeaderId') != null && me.hourcardHeaderDetail.get('timecardHeaderId') >= 0) {
			deductionView.getController().timecardController = me;
			deductionView.getController().timecardHeaderId = me.hourcardHeaderDetail.get('timecardHeaderId');
			deductionView.getController().batchStatus = me.hourcardHeaderDetail.get('batchStatus');
			deductionView.getController().isNegativeTimeCard = me.isNegativeTimeCard;
			var expDate = me.getLastWorkedDate();
			if (expDate == null) {
				expDate = me.hourcardHeaderDetail.workStartWeek;
			}
			deductionView.getController().defaultDeductionDate = expDate;
			deductionView.getController().getDeductionList(me.hourcardHeaderDetail.get('timecardHeaderId'));
			if (me.isOpen(me.hourcardHeaderDetail.get('batchStatus'))) {
				deductionView.getController().lookupReference('clearButton').enable();
				deductionView.getController().lookupReference('saveButton').enable();
			} else {
				deductionView.getController().lookupReference('clearButton').disable();
				deductionView.getController().lookupReference('saveButton').disable();
			}
		} else {
			deductionView.getController().lookupReference('clearButton').enable();
			deductionView.getController().lookupReference('saveButton').enable();
		}
		if (me.isNegativeTimeCard == true) {
			deductionView.getController().lookupReference('deleteButton').disable();
			deductionView.getController().lookupReference('saveButton').disable();
		}
		if(Helper.isInternalUser() && (Permission.getIsMasterAdmin() || Permission.isUserAuthorized('CcEditSaveCostCodes_RW', null))){
			deductionView.getController().lookupReference('saveCCButton').show();
		}
	},
	getLastWorkedDate : function() {
		var me = this;
		if (me.lookupReference('hourcardGrid').getStore().getCount() == 0) {
			return null;
		}
		return me.lookupReference('hourcardGrid').getStore().last().data.workEndDate;
	},

	isOpen : function() {
		var me = this;
		var batchInformation = Helper.getCurrentBatchData();

		if ((Permission.isUserAuthorized("PcWorkBatch", null) ? "1" : "0") == "0") {
			return false;
		}

		var isOpen = false;
		var status = "";
		var isNegativeAdjustment = false;
		var isEtcBatch = false;
		if (me.hourcardHeaderDetail != null) {
			status = batchInformation.batchStatus;
			isNegativeAdjustment = me.hourcardHeaderDetail.isNegativeAdjustment;
			isEtcBatch = batchInformation.isEtcBatch == 1 ? true : false;
		} else {
			status = me.hourcardHeaderDetail.batchStatus;
			// If the pay amount for the hourcard gross is negative
			isNegativeAdjustment = me.hourcardHeaderDetail.isNegativeAdjustment == 1 ? true : false;
		}

		if ((status != '') && status.length > 0 && (("open".startsWith(status.toLowerCase())) || (!Helper.isClientUser() && (status.toLowerCase() == 'submitted'||status.toLowerCase() == 'completed-ing' || status.toLowerCase() == 'inreview'))) && (!isNegativeAdjustment) && Helper.getBatchType() != 'Reissue-Checks') {
			isOpen = true;
		}
		return isOpen;
	},

	enableDisableButtons : function(timecardGrossId) {
		var me = this;
		var status = me.isOpen();
		var isFringeDeductionDisable = true;
		if (me.timecardHeaderId != null && me.timecardHeaderId != 0) {
			isFringeDeductionDisable = false;
		}
		if (!status) {
			me.lookupReference('updateButton').disable();
			me.lookupReference('deleteButton').disable();
			me.lookupReference('saveAsNewButton').disable();
			me.lookupReference('saveHourcardButton').disable();
			me.lookupReference('retainHourcardButton').disable();
			me.lookupReference('removeHourcardButton').disable();
			me.lookupReference('recalculateFringeButton').disable();
			me.lookupReference('tbMatchBtn').disable();
		} else {
			me.lookupReference('saveHourcardButton').enable();
			me.lookupReference('retainHourcardButton').enable();
			me.lookupReference('removeHourcardButton').enable();
			me.lookupReference('tbMatchBtn').enable();

			if (timecardGrossId > 0 || me.timecardHeaderId > 0) {
				me.lookupReference('updateButton').enable();
				me.lookupReference('deleteButton').enable();
				me.lookupReference('saveAsNewButton').enable();
				me.lookupReference('viewDeductionButton').enable();
				me.lookupReference('viewFringeButton').enable();
				me.lookupReference('recalculateFringeButton').enable();
			} else {
				me.lookupReference('saveAsNewButton').enable();
				me.lookupReference('viewDeductionButton').disable();
				me.lookupReference('viewFringeButton').disable();
				me.lookupReference('recalculateFringeButton').disable();
			}
			if (isFringeDeductionDisable) {
				me.lookupReference('recalculateFringeButton').disable();
			} else {
				me.lookupReference('recalculateFringeButton').enable();
			}
		}
		if (isFringeDeductionDisable) {
			me.lookupReference('viewDeductionButton').disable();
			me.lookupReference('viewFringeButton').disable();
		} else {
			me.lookupReference('viewDeductionButton').enable();
			me.lookupReference('viewFringeButton').enable();
		}
	},

	onCloseBtnClick : function() {
		var me = this;
		me.closeHourcardWindow();
	},

	checkBeforeCloseHourcard : function(panel, eOpts) {
		var me = this;
		if (me.modifiedRecords.length > 0) {
			me.closeHourcardWindow();
			return false;
		} else {
			return true;
		}
	},

	closeHourcardWindow : function() {
		var me = this;
		if (me.modifiedRecords.length > 0) {
			Ext.Msg.show({
				title : 'Warning',
				msg : "You have unsaved changes. Do you wish to continue? 'No' to return and save changes or click 'Yes' to proceed.",
				buttons : Ext.Msg.YESNO,
				icon : Ext.Msg.QUESTION,
				fn : function(btn) {
					if (btn == 'yes') {
						me.getView().destroy();
						return true;
					}
				}
			});
		} else {
			me.getView().destroy();
		}
	},
	onEnableFringesBtnClick : function(button, pressed, eOpts) {
		var me = this;
		if (me.lookupReference('enablefringeBtn').getText() == 'Enable Fringes') {
			me.lookupReference('enablefringeBtn').setText('Disable Fringes');
			me.isEnableFringes = false;
			var warnMessage = "This will remove any unsaved Gross entries. Press 'Yes' to continue.";
			me.checkDirtyRows(warnMessage);
			me.renderColor();
		} else {
			me.lookupReference('enablefringeBtn').setText('Enable Fringes');
			me.isEnableFringes = true;
			var warnMessage = "This will remove any unsaved Fringes. Press 'Yes' to continue.";
			me.checkDirtyRows(warnMessage);
			me.renderColor();
		}
	},

	checkDirtyRows : function(warnMessage) {
		var me = this;
		var record = me.lookupReference('hourcardGrid').getStore();
		for (var i = 0; i < record.getCount(); i++ ) {
			if (record.getAt(i).data.timecardGrossId == 0) {
				Ext.Msg.show({
					title : 'Warn',
					msg : warnMessage,
					buttons : Ext.Msg.YESNO,
					icon : Ext.Msg.QUESTION,
					fn : function(btn) {
						if (btn === 'yes') {
							me.lookupReference('hourcardGrid').getStore().removeAt(i - 1);
							me.renderColor();
						} else {
							return;
						}
					}

				});
			}
		}
	},
	onTotalsBtnClick : function() {
		var me = this;
		me.showTotals();
	},

	showTotals : function() {
		// write code here to show totals
		var me = this;
		var hourcardGrossList = me.lookupReference('hourcardGrid').getStore();
		var totalWindow = Ext.create('CapsPay.view.mainview.batch.timecards.hourtimecard.TotalWindow');
		if (hourcardGrossList.getCount() > 0) {
			var totalGrid = Ext.ComponentQuery.query('#totalsGrid', totalWindow)[0];
			var totalsStore = totalGrid.getStore();
			totalsStore.removeAll();
			var totalRecords = [];
			hourcardGrossList.each(function(record) {
				var recordObject = {};
				var key = record.get('payTypeDescription') + record.get('scale') + record.get('payRate');
				if (totalRecords[key] != undefined) {
					var totalRecord = totalRecords[key];
					totalRecord.total = totalRecord.total + record.get('payAmount');
					totalRecord.hours = totalRecord.hours + record.get('payUnits');
					totalRecords[key] = totalRecord;
				} else {
					recordObject.type = "Hours X " + (record.get('scale')).toFixed(2) + " @ " + (record.get('payRate')).toFixed(4) + " (" + record.get('payTypeDescription') + ")";
					recordObject.total = record.get('payAmount');
					recordObject.hours = record.get('payUnits');
					totalRecords[key] = recordObject;
				}
			});

			var totalGross = 0.00;
			Ext.Array.forEach(Object.keys(totalRecords), function(item, index, allItems) {
				totalsStore.add({
					'type' : ((totalRecords[item].hours).toFixed(2) + " " + totalRecords[item].type),
					'total' : (totalRecords[item].total).toFixed(2)
				});
				totalGross = totalGross + totalRecords[item].total;
			});
			totalsStore.add({
				'type' : 'Total Gross',
				'total' : (totalGross).toFixed(2)
			});
		}
	},
	fetchHourTimecard : function() {
		// write code here to fetch the existing hour card details
		alert('fetchHourTimecard existing');
	},
	showEmployeeSearchWindow : function(isClosable, isKeepExistingRecords) {
		var me = this;
		var eorEmployeeSearchView = Ext.create('CapsPay.view.common.eoremployeesearch.EorEmployeeSearch', {
			closable : isClosable
		});
		eorEmployeeSearchView.getController().parentViewController = me;
		eorEmployeeSearchView.getController().lookupReference('empSearchCombo').setValue('SSN');
		eorEmployeeSearchView.getController().lookupReference('txtSSN').focus();
		me.keepHourcardGrossList = isKeepExistingRecords;
	},

	showPayTypeSearchWindow : function() {
		var me = this;
		var payTypeSearchView = Ext.create('CapsPay.view.mainview.batch.timecards.hourtimecard.PayTypeSearchWindow');
		payTypeSearchViewController = payTypeSearchView.getController();
		// pass parent controller to pop up window
		payTypeSearchViewController.hourcardController = me;
		payTypeSearchViewController.isEnableFringes = me.isEnableFringes;
		var payTypeSearchValue = me.lookupReference('payTypeTxtField').getValue().trim();
		if (payTypeSearchValue != "") {
			payTypeSearchViewController.lookupReference("payTypeTextField").setValue(payTypeSearchValue);
			var payTypeSearchStore = payTypeSearchViewController.getStore('payTypeSearchList');
			payTypeSearchStore.getProxy().setExtraParams({
				'searchByColumn' : payTypeSearchViewController.lookupReference('payTypeSearchCombo').getValue(),
				'searchByValue' : payTypeSearchValue,
				'isFringeable' : (sessionStorage.getItem("tc_forceNoFringeCalculation") == 1 ? null : (me.isEnableFringes ? 0 : 1))
			});
			payTypeSearchStore.load(function(records, operation, success) {
				if (success) {
					if (payTypeSearchStore.getCount() == 0) {
						Helper.showMessage('Error', 'This Pay Type cannot be found or is an Employee Fringe Type. Please enter a valid Pay Type.', null, Ext.MessageBox.ERROR);
					}
				}
			});
		}
	},

	onEnterPayTypeDetailByPayType : function(field, e) {
		var me = this;
		if (e.getKey() == e.ENTER || e.getKey() == e.TAB) {
			me.getPayTypeDetailByPayType();
		}
	},

	getPayTypeDetailByPayType : function(field, e) {
		var me = this;
		var unionLocalCombo=me.lookupReference('unionLocalCombo').getRawValue();
		var isDisplayMp=0;
		for(i=0;i<me.lookupReference("unionLocalCombo").getStore().getCount();i++){
			if(me.lookupReference('unionLocalCombo').store.data.items[i].data.unionId=='399'){
				isDisplayMp =me.lookupReference('unionLocalCombo').store.data.items[i].data.isDispalyMP;
			}
		}
		if (me.lookupReference('payTypeTxtField').getValue() != "") {
			var payTypeStore = Helper.getStoreObject("payTypeController/getPayTypeDetailByPayType", 'CapsPay.model.timecard.PayType', {
				'payType' : me.lookupReference('payTypeTxtField').getValue()
			}, false);
			payTypeStore.load(function(records, operation, success) {
				if (success && operation._response.responseText != '') {
					var payTypeRecord = Ext.decode(operation._response.responseText);
					if (payTypeRecord[0] != undefined) {
						if (sessionStorage.getItem("tc_forceNoFringeCalculation") == 0) {
							if (!(me.isEnableFringes) && (payTypeRecord[0].isHoliday + payTypeRecord[0].isVacation) == 0) {
								payTypeRecord[0] = null;
							} else if (me.isEnableFringes && (payTypeRecord[0].isHoliday + payTypeRecord[0].isVacation) > 0) {
								payTypeRecord[0] = null;
							}
						}
					}
					if (payTypeRecord[0] != undefined) {
						me.payTypeInformation = payTypeRecord[0];

						me.lookupReference('isAutoDeductionDefault').show();

						if(payTypeRecord[0].isApplyAutoDeduction == 1){
							me.lookupReference('isAutoDeductionDefault').setValue(1);
						}else {
							if (payTypeRecord[0].isAutoDeductionDefault == 1) {
								me.lookupReference('isAutoDeductionDefault').setValue(1);
							}else {
								me.lookupReference('isAutoDeductionDefault').setValue(0);
							}
						}
						var showType = me.lookupReference('isAutoDeductionDefault').getValue();

						if (showType) {
							me.lookupReference('deductionType').show();
							me.lookupReference('deductionType').setValue(payTypeRecord[0].deductionType || 'No default value selected');
						} else {
							me.lookupReference('deductionType').hide();
							me.lookupReference('deductionType').setValue('');
						}

						me.lookupReference('payTypeIdTxtField').setValue(payTypeRecord[0].payTypeId);
						me.lookupReference('payTypeTxtField').setValue(payTypeRecord[0].payType);
						me.lookupReference('scaleField').setValue(payTypeRecord[0].scale);
						me.lookupReference('payTypeDescription').setValue(payTypeRecord[0].description);
						me.lookupReference('formPayTypeCodeDescription').setValue(payTypeRecord[0].payType + ' - ' + payTypeRecord[0].description);

						var overrideAmountField = me.lookupReference('overrideAmountCheckBox');
						var isOverrideAmount = overrideAmountField.getValue();
						if (!isOverrideAmount) {
							me.lookupReference('payAmountField').setValue(me.calculatePayAmount(me.lookupReference('calculateRateField'), me.lookupReference('scaleField'), me.lookupReference('payUnitsField')));
						} else {
							me.lookupReference('calculateRateField').setValue(me.calculateRateAmount(me.lookupReference('scaleField'), me.lookupReference('payUnitsField'), me.lookupReference('payAmountField')));
						}

						if (payTypeRecord[0].isFringeable == 1) {
							me.lookupReference('pensionHoursField').enable();
						} else {
							me.lookupReference('pensionHoursField').disable();
						}
						if (payTypeRecord[0].isMealPenalty == 1 && unionLocalCombo=='399' && isDisplayMp == 1) {
							me.lookupReference('mp1Units').show();
							me.lookupReference('mp2Units').show();
							me.lookupReference('ampmLabel').show();
						} else {
							me.lookupReference('mp1Units').hide();
							me.lookupReference('mp1Units').reset();
							me.lookupReference('mp2Units').hide();
							me.lookupReference('mp2Units').reset();
							me.lookupReference('ampmLabel').hide();
						}
						if(payTypeRecord[0].isMealPenalty == 1 && unionLocalCombo=='399' && isDisplayMp == 1){
							me.lookupReference('mealPenalty').show();
						}else{
							me.lookupReference('mealPenalty').hide();
						}
						if (payTypeRecord[0].isShowLocation == 1) {
							me.lookupReference('expenseLocationField').show();
						} else {
							me.lookupReference('expenseLocationField').hide();
							me.lookupReference('expenseLocationField').setValue('');
						}
						if (payTypeRecord[0].isSickTimeAccrual == 1) {
							me.isSickTimeHours = payTypeRecord[0].isSickTimeAccrual;
							me.isDailyPay = payTypeRecord[0].isDailyPay;
							me.lookupReference('sickTimeHoursField').show();
							Permission.getIsMasterAdmin() ? me.lookupReference('overrideSickTimeHours').show() : me.lookupReference('overrideSickTimeHours').hide();
							if (me.batchStatus == undefined || me.batchStatus == 'Open') me.calculateAmount();
						} else {
							me.lookupReference('sickTimeHoursField').hide();
							me.lookupReference('overrideSickTimeHours').hide();
						}
					} else {
						var msg = "This Pay Type cannot be found or is an Employee Fringe Type. Please enter a valid Pay Type.";
						if (sessionStorage.getItem("tc_forceNoFringeCalculation") == 0 && !me.isEnableFringes) {
							msg = "This Pay Type is not a valid Employee Fringe. Please enter a valid Employee Fringe Type.";
						}
						Helper.showMessage('Information', msg, null, Ext.MessageBox.INFO);
						me.lookupReference('payTypeIdTxtField').setValue('');
						me.lookupReference('payTypeTxtField').setValue('');
						me.lookupReference('payTypeDescription').setValue("");

					}
				}
				me.lookupReference('overrideSickTimeHours').getValue() ? me.lookupReference('sickTimeHoursField').enable() : me.lookupReference('sickTimeHoursField').disable();
			});
		} else if (me.lookupReference('payTypeDescription').getValue() == "UNMAPPED") {
			me.lookupReference('payTypeTxtField').setValue('---');
		} else {
			me.lookupReference('payTypeIdTxtField').setValue('');
			me.lookupReference('payTypeTxtField').setValue('');
			me.lookupReference('payTypeDescription').setValue("");
		}
	},

	onPayTypeValueChange : function(field, newVal, oldValue) {

	},

	enableDisableFields : function(isDisabled) {
		var me = this;
		var hourTimecardForm = me.lookupReference('hourTimecardForm');
		if (hourTimecardForm != null) {
			hourTimecardForm.query('field, button').forEach(function(component) {
				component.setDisabled(isDisabled);
			});
		}
		if (me.lookupReference('overrideAmountCheckBox').getValue()) {
			me.lookupReference('payAmountField').enable();
		} else {
			me.lookupReference('payAmountField').disable();
		}
	},

	setProjectInfo : function(hourcardHeader) {
		var me = this;
		var projectHeaderCmb = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
		var projectInfo = "Project: " + projectHeaderCmb.getRawValue() + " Batch: " + Helper.getBatchId();
		me.lookupReference('projectInfoLbl').setValue(projectInfo);
		if (hourcardHeader.updateUser == undefined || hourcardHeader.updateUser == null) {
			me.lookupReference('computedByInfoLbl').setValue("");
		} else {
			projectInfo = "Last Computed" + (Helper.getLoginData().userId == null ? "" : " By: " + hourcardHeader.userId) + "  On: " + new Date(hourcardHeader.updateDatetime); // Ext.util.Format.date(new Date(hourcardHeader.updateDatetime), Helper.getDefaultDateTimeFormat());
			me.lookupReference('computedByInfoLbl').setValue(projectInfo);
		}
		if (hourcardHeader.createdId == null || hourcardHeader.createdOn == null) {
			me.lookupReference('createdByInfoLbl').setValue("");
			me.lookupReference('createdTabSeperator').hide();
		} else {
			me.lookupReference('createdByInfoLbl').setValue("Created By: " + hourcardHeader.createdId + " On  : " + hourcardHeader.createdOn);
			me.lookupReference('createdTabSeperator').show();
		}
	},

	onEmployeeSelect : function(selectedRecord) {
		var me = this;
		// initially enable all fields in timecardheader
		me.enableDisableFields(false);
		Helper.showProgressWin('Loading...', 'Please wait...');
		me.lookupReference('employeePanel').loadRecord(selectedRecord);
		me.getEmployeeDetails(selectedRecord);
	},

	getEmployeeDetails : function(selectedRecord) {
		var me = this;
		me.hourcardHeaderDetail = Ext.create('CapsPay.model.timecard.HourTimecard');
		me.hourcardHeaderDetail.set('eorId', Helper.getCurrentClientData().eorId);
		me.hourcardHeaderDetail.set('clientId', Helper.getCurrentClientData().clientId);
		me.hourcardHeaderDetail.set('clientType', Helper.getCurrentClientData().clientType);
		me.hourcardHeaderDetail.set('projectId', Helper.getCurrentProjectData().projectId);
		me.hourcardHeaderDetail.set('batchId', Helper.getBatchId());
		me.hourcardHeaderDetail.set('ssn', selectedRecord.get('ssn'));
		me.hourcardHeaderDetail.set('firstName', selectedRecord.get('firstName'));
		me.hourcardHeaderDetail.set('lastName', selectedRecord.get('lastName'));
		me.hourcardHeaderDetail.set('eorEmployeeId', selectedRecord.get('eorEmployeeId'));
		me.hourcardHeaderDetail.set('fullAddress', selectedRecord.get('fullAddress'));
		me.hourcardHeaderDetail.set('employeeTypeName', selectedRecord.get('employeeType'));
		me.hourcardHeaderDetail.set('corporationName', selectedRecord.get('corporationName'));
		me.hourcardHeaderDetail.set('agentName', selectedRecord.get('agentName'));
		me.hourcardHeaderDetail.set('agentAddress', selectedRecord.get('agentAddress'));
		me.hourcardHeaderDetail.set('clientEmployeeAlternateID', selectedRecord.get('clientEmployeeAlternateID'));
		me.eorEmployeeId = selectedRecord.get('eorEmployeeId');
		me.lookupReference('eorEmployeeIdField').setValue(selectedRecord.get('eorEmployeeId'));
		me.loadEmployeeSearchData(me.hourcardHeaderDetail);
		
	},

	loadEmployeeSearchData : function(hourcardHeader) {
		var me = this;
		me.getEmployeeDetailsBySsn(hourcardHeader.get('eorId'), hourcardHeader.get('clientId'), hourcardHeader.get('projectId'), hourcardHeader.get('batchId'), hourcardHeader.get('ssn'), hourcardHeader.get('eorEmployeeId'), hourcardHeader.get('timecardHeaderId'));
		
	},

	getEmployeeDetailsBySsn : function(eorId, clientId, projectId, batchId, ssn, eorEmployeeId, timecardHeaderId) {
		var me = this;
		var extraParams = {
			'eorId' : eorId,
			'clientId' : clientId,
			'projectId' : projectId,
			'batchId' : batchId,
			'sscn' : ssn,
			'eorEmployeeId' : eorEmployeeId,
			'timecardHeaderId' : timecardHeaderId
		};
		var storeObject = Helper.getStoreObject("hourTimecardController/getEmployeeDetailsBySSN", 'CapsPay.model.timecard.HourTimecard', extraParams, false);
		storeObject.load(function(records, operation, success) {
			if (success) {
				if (operation._response.responseText != "") {
					var hourcardHeader = Ext.decode(operation._response.responseText);
					Ext.apply(me.hourcardHeaderDetail.data, hourcardHeader);
					me.loadHourcardDetailFromSSN(hourcardHeader);
					me.lookupReference('contractCombo').show();
					me.lookupReference('contractComboDspField').hide();
				}
			}
		});
	},

	loadHourcardDetailFromSSN : function(hourcardHeader) {
		var me = this;
		if (hourcardHeader == "" && hourcardHeader == null) {
			Helper.showMessage("Error", "There was an error loading this " + hourcardHeader.ssn + ".\nPlease resubmit.", null, Ext.MessageBox.ERROR);
		}
		// code for (hourcard retain button) /hourcard remove button
		if (me.keepHourcardGrossList == true) {
			var timecardGrossList = me.getStore('hourTimecardList');
			for (var i = 0; i < timecardGrossList.getCount(); i++ ) {
				var hourcardGross = timecardGrossList.getAt(i);
				hourcardGross.set('timecardHeaderId', null);
				hourcardGross.set('timecardGrossId', null);
				hourcardGross.set('timecardDayId', null);
				hourcardGross.commit();
				me.modifiedRecords.push(hourcardGross);
			}
			me.lookupReference('hourCardForm').reset();
		} else {
			me.lookupReference('hourCardForm').reset();
			me.getStore('hourTimecardList').removeAll();
			me.keepHourcardGrossList = false;
			me.timecardHeaderId = null;
			me.modifiedRecords = [];
			while(me.copyEntrieRecords.length > 0) {
				me.copyEntrieRecords.pop();
			}
		}

		// initialize revert button
		me.initializeRevertButton(null, hourcardHeader.prevTimecardType);
		// setting project info
		me.setProjectInfo(hourcardHeader);
		// loading hour card detail
		me.loadHourcardDetail(hourcardHeader);
		me.lookupReference('isCwftExemptCheckBox').setValue(hourcardHeader.isCfwtExemptForBatch == 1 ? 1 : 0);
		if (hourcardHeader.isCfwtExemptForBatch == 1) {
			me.lookupReference('isCwftExemptCheckBox').show();
			me.lookupReference('isCwftExemptCheckBox').setValue(1);
		} else {
			me.lookupReference('isCwftExemptCheckBox').hide();
		}
		// Every time Sick time accrual flag will hidden and setting value based on contract setup
		me.lookupReference('sickTimeAccrualCheckBox').hide();
		me.lookupReference('workStartDateField').focus();

		var imprtBtn = me.lookupReference('importFileBtn');
		if(hourcardHeader.importFileReference != null && hourcardHeader.importFileReference != undefined){
			imprtBtn.show();
		}
		else{
			imprtBtn.hide();
		}
		Ext.Ajax.request({
			url: 'hourTimecardController/getTaxFrequency',
			method: 'POST',
			timeout : 360000,
			jsonData: {
				timecardHeaderId: hourcardHeader.timecardHeaderId,
				projectId : Helper.getCurrentProjectData().projectId,
				batchId : Helper.getBatchId(),
				eorEmployeeId: hourcardHeader.eorEmployeeId
			},
			success: function (response) {
				var taxFrequency = response.responseText;
				me.lookupReference('payFrequency').setValue(taxFrequency);
			}
		});
	},

	initializeRevertButton : function(timecardType, prevTimecardType) {
		var me = this;
		if (timecardType != null && timecardType != "HRC" && me.isOpen()) {
			me.lookupReference('revertButton').setText("Revert to " + prevTimecardType);
			me.lookupReference('revertButton').show();
		} else {
			me.lookupReference('revertButton').hide();
		}
	},

	revertTimecardType : function(timecardHeaderId) {

	},

	loadHourcardDetail : function(hourcardHeader) {
		var me = this;
		var isFinalized = Helper.getInvoiceGroupFinalizeStatusByBatchId(Helper.getBatchId());
		// initially enable all fields in timecardheader
		me.enableDisableFields(false);
		if (me.hourcardHeaderDetail == null) {
			return;
		}
		me.defaultPayRate = hourcardHeader.payRate;
		if (hourcardHeader.contractType == null) {
			hourcardHeader.contractType = Helper.getCurrentProjectData().contractType;
		}
		me.loadDependentComboStore(hourcardHeader.unionLocalId, hourcardHeader.contractId, hourcardHeader.contractUnionId, hourcardHeader.contractUnionScheduleId, hourcardHeader.contractUnionScheduleOccupationId, hourcardHeader.projectLocationId, hourcardHeader.clientProductionJobNumberId,
				hourcardHeader.workZoneId, hourcardHeader.workStatus, hourcardHeader.contractType, null);
		if (hourcardHeader.workStartWeek != null) {
			me.lookupReference('startOfWeekField').setValue(hourcardHeader.workStartWeek);
		}
		me.lookupReference('workLocationCombo').setValue(hourcardHeader.projectLocationId);
		if (me.lookupReference('workLocationCombo').getSelectedRecord() != undefined) {
			me.lookupReference('expenseLocationField').setValue(me.lookupReference('workLocationCombo').getSelectedRecord().get('locationName'));
		}

		if (hourcardHeader.payRate != null) {
			me.lookupReference('calculateRateField').setValue(hourcardHeader.payRate);
		}
		// setting tracking keys
		Helper.setTrackingKeys(me);
		me.lookupReference('pensionHoursField').reset();
		me.lookupReference('pensionHoursField').disable();
		me.lookupReference('dayField').setValue(1);
		me.lookupReference('payTypeIdTxtField').setValue('');
		me.lookupReference('payTypeTxtField').setValue('');
		me.lookupReference('payTypeDescription').setValue("");
		me.lookupReference('scaleField').setValue("0.00");
		me.lookupReference('expenseLocationField').setValue("");
		me.lookupReference('expenseLocationField').hide();
		me.lookupReference('pensionGrossField').reset();
		me.lookupReference('pensionGrossField').disable();
		me.lookupReference('pensionUnitsField').reset();
		me.lookupReference('pensionUnitsField').disable();

		var timecardGrossId = null;
		if (hourcardHeader.hourTimecardGrossList != undefined && hourcardHeader.hourTimecardGrossList != null) {
			if (hourcardHeader.hourTimecardGrossList.length > 0 && hourcardHeader.hourTimecardGrossList[0].timecardGrossId != undefined) {
				timecardGrossId = hourcardHeader.hourTimecardGrossList[0].timecardGrossId;
			}
		}
		if(!Helper.isClientUser()){
			me.lookupReference('w4InfoButton').show();
		}
		if(!Helper.isClientUser()){
			me.lookupReference('grossAddButton').show();
			me.lookupReference('grossSubButton').show();
			me.lookupReference('grossRoundValue').show();
			me.lookupReference('grossRoundValue').setValue(hourcardHeader.roundedGross != 0 ? hourcardHeader.roundedGross : '0.00');
			if(hourcardHeader.timecardHeaderId !=null){
				me.lookupReference('grossAddButton').enable();
				me.lookupReference('grossSubButton').enable();
				if(hourcardHeader.roundedGross == 0.25){
					me.lookupReference('grossAddButton').disable();
				}else if(hourcardHeader.roundedGross == -0.25){
					me.lookupReference('grossSubButton').disable();
				}
			}else{
				me.lookupReference('grossAddButton').disable();
				me.lookupReference('grossSubButton').disable();
			}
		}
		me.enableDisableButtons(timecardGrossId);
		me.lookupReference('updateButton').disable();
		me.lookupReference('deleteButton').disable();
		me.lookupReference('mp1Units').hide();
		me.lookupReference('mp2Units').hide();
		me.lookupReference('ampmLabel').hide();
		me.createDynamicTabIndexes(true); // loadHourcardDetail
		
		if(Helper.isInternalUser() && (Permission.getIsMasterAdmin() || Permission.isUserAuthorized('CcEditSaveCostCodes_RW', null))){
			if(me.lookupReference('saveHourcardButton').disabled && isFinalized == 1){
				me.lookupReference('saveCCButton').enable();
			}else{
					me.lookupReference('saveCCButton').disable();
			}
			
			if(!me.lookupReference('saveCCButton').disabled){
				me.lookupReference('updateCCButton').enable()
			}else{
				me.lookupReference('updateCCButton').disable()
			}
		}else{
			me.lookupReference('saveCCButton').hide();
			me.lookupReference('updateCCButton').hide()
		}
		me.lookupReference('copyEntriesButton').disable();

		if(Helper.isInternalUser()){
			me.lookupReference('eorEmpButton').show();
		}

	},

	createDynamicTabIndexes : function(isDomReady, setFocusOnFirstField) {
		// to change the tabIndexes after form rendered we need to set tabindex of DOM element
		var me = this, wndow = me.getView(), form = wndow.down('form');
		if (form) {
			var formFields = form.getForm().getFields();
			var tbIdx = 1;
			var lastField;
			Ext.each(formFields.items, function(field) {
				if (field) {
					var fieldSet = field.up('fieldset');
					var putIndex = true;
					if (fieldSet && (fieldSet.isHidden() || (fieldSet.collapsible && fieldSet.collapsed))) {
						putIndex = false;
					}
					if (field.xtype !== 'hiddenfield' && !field.readOnly && !field.isDisabled() && !field.isHidden() && field.ui !== "default-toolbar" && field.activeUI !== 'toolbar' && putIndex) {
						field.tabIndex = tbIdx;
						if (field.inputEl && isDomReady)
							field.inputEl.dom.tabIndex = tbIdx;
						if (tbIdx === 1 && setFocusOnFirstField) {
							field.focus();
						}
						tbIdx += 1;
						lastField = field;
					} else {
						if (field.inputEl && isDomReady)
							field.inputEl.dom.tabIndex = -1;
						field.tabIndex = -1;// no tab stop on hidden/disabled/readonly fields
					}
				}
			});

			var saveBtn = me.lookupReference('saveAsNewButton');
			var updateBtn = me.lookupReference('updateButton');

			if (lastField) {
				lastField.on('specialKey', function(field, e) {
					if (e.getKey() == e.TAB && !e.shiftKey) {
						e.stopEvent();
						if (saveBtn && !saveBtn.isDisabled())
							saveBtn.focus();
						else if (updateBtn && !updateBtn.isDisabled())
							updateBtn.focus();
					}
				});
			}

			if (updateBtn) {
				updateBtn.el.dom.tabIndex = tbIdx;
				updateBtn.tabIndex = tbIdx;
			}
			if (saveBtn) {
				saveBtn.el.dom.tabIndex = tbIdx;
				saveBtn.tabIndex = tbIdx;
			}
		}
	},

	onHourTimecardSelect : function(view, selectedRecord, item, index, event) {
		var me = this;
		var count = me.lookupReference('hourcardGrid').getSelection().length;
		var selectedHourtimecardRecord = me.lookupReference('hourcardGrid').getSelectionModel().getSelection();
		for(var i=0;i<selectedHourtimecardRecord.length;i++) {
			var selectedRecord = selectedHourtimecardRecord[i];
			if (selectedRecord != undefined) {
				var me = this;
				var selected = me.onEnableFringeHourcardSelect(selectedRecord);
				if (selected) {
					var batchStatus = Helper.getCurrentBatchData().batchStatus;
					var hourcardGrossRecord = Ext.create('CapsPay.model.timecard.HourTimecardGross');
					Ext.apply(hourcardGrossRecord.data, selectedRecord.getData());
					hourcardGrossRecord.set('workStartDate', Ext.util.Format.date(hourcardGrossRecord.get('workStartDate') + ' ', 'm/d/Y'));
					hourcardGrossRecord.set('workEndDate', Ext.util.Format.date(hourcardGrossRecord.get('workEndDate') + ' ', 'm/d/Y'));
					me.ignoreWorkStartDateCascade = true;
					var str = selectedRecord.data.isMealCon;
					var first = str == " " ? " " : str.split('/')[0];
					var second = str == " " ? " " : str.split('/')[1];
					hourcardGrossRecord.set('mp1Units', first);
					hourcardGrossRecord.set('mp2Units', second);
					hourcardGrossRecord.commit();
					if (hourcardGrossRecord.get('contractType') == null) {
						hourcardGrossRecord.set('contractType', Helper.getCurrentProjectData().contractType);
					}
					if (hourcardGrossRecord.get('isFringeable') != null && hourcardGrossRecord.get('isFringeable') == 1) {
						me.lookupReference('pensionHoursField').enable();
					} else {
						me.lookupReference('pensionHoursField').disable();
					}
					if (hourcardGrossRecord.get('isOverrideSickTimeHours') != null && hourcardGrossRecord.get('isOverrideSickTimeHours') == 1) {
						me.lookupReference('sickTimeHoursField').enable();
					} else {
						me.lookupReference('sickTimeHoursField').disable();
					}
					if (selectedRecord.getData().isShowLocation == 1) {
						me.lookupReference('expenseLocationField').show();
						if (selectedRecord.getData().expenseLocation != null) {
							me.lookupReference('expenseLocationField').setValue(selectedRecord.getData().expenseLocation);
						}
					} else {
						me.lookupReference('expenseLocationField').hide();
						me.lookupReference('expenseLocationField').setValue('');
					}
					me.loadDependentComboStore(hourcardGrossRecord.get('unionLocalId'), hourcardGrossRecord.get('contractId'), hourcardGrossRecord.get('contractUnionId'), hourcardGrossRecord.get('contractUnionScheduleId'), hourcardGrossRecord.get('contractUnionScheduleOccupationId'),
						hourcardGrossRecord.get('projectLocationId'), hourcardGrossRecord.get('clientProductionJobNumberId'), hourcardGrossRecord.get('workZoneId'), hourcardGrossRecord.get('workStatus'), hourcardGrossRecord.get('contractType'), hourcardGrossRecord);
					if ((batchStatus == 'Open' || batchStatus == 'Submitted' || batchStatus.toLowerCase() == 'inreview' || batchStatus.toLowerCase() == 'completed-ing') && Helper.getBatchType() != 'Reissue-Checks') {
						if (me.isNegativeTimeCard == false) {
							me.lookupReference('updateButton').enable();
							me.lookupReference('deleteButton').enable();
							me.lookupReference('recalculateFringeButton').enable();
						}
						me.lookupReference('viewDeductionButton').enable();
						me.lookupReference('viewFringeButton').enable();
						if (me.isNegativeTimeCard == false) {
							if (count <= 1) {
								me.lookupReference('updateButton').enable();
								me.lookupReference('saveAsNewButton').enable();
							} else {
								me.lookupReference('updateButton').disable();
								me.lookupReference('saveAsNewButton').disable();
							}
						}
					}
					if (hourcardGrossRecord.get('isContractActive') == 0 && !me.isOpen()) {
						me.lookupReference('contractCombo').hide();
						me.lookupReference('contractComboDspField').show();
						me.lookupReference('contractComboDspField').setValue(hourcardGrossRecord.get('contractName'));
						me.lookupReference('saveAsNewButton').disable();
						me.lookupReference('updateButton').disable();
						me.lookupReference('deleteButton').disable();
					} else {
						me.lookupReference('contractCombo').show();
						me.lookupReference('contractComboDspField').hide();
						me.lookupReference('contractComboDspField').setValue('');
					}
					me.createDynamicTabIndexes(true, true); // onHourTimecardSelect
					if (count == 1 && me.lookupReference('hourcardGrid').getSelection()[0].data.workStartDate == me.lookupReference('hourcardGrid').getSelection()[0].data.workEndDate) {
						me.lookupReference('copyEntriesButton').enable();
					} else if (count > 1) {
						me.lookupReference('copyEntriesButton').enable();
					} else {
						me.lookupReference('copyEntriesButton').disable();
					}
				}
			}else {
				me.lookupReference('updateButton').disable();
				me.lookupReference('deleteButton').disable();
			}
		}
	},

	onEnableFringeHourcardSelect : function(selectedRecord) {
		var me = this;
		var isFringe = me.fringeRecord(selectedRecord.data);
		if (me.isEnableFringes) {
			if (!isFringe) {
				return true;
			} else {
				return false;
			}
		} else if (!me.isEnableFringes) {
			if (isFringe) {
				return true;
			} else {
				return false;
			}
		}
	},

	onHourCardRender : function(field) {
		var me = this;
		if (!me.lookupReference('employeeDetailPanel').isHidden()) {
			me.lookupReference('txtSSN').focus(false, 10);
		} else {
			me.lookupReference('workStartDateField').focus(false, 10);
		}
	},

	initViewModel : function(viewModel) {
		var me = this;
		// initially disable all fields in timecardheader
		me.enableDisableFields(true);
		var clientId = Helper.getCurrentProjectData().clientId;
		var projectId = Helper.getCurrentProjectData().projectId;
		var batchId = Helper.getBatchId();
		var contractType = Helper.getCurrentProjectData().contractType;
		var clientType = Helper.getClientType();
		me.modifiedRecords = [];
		while(me.copyEntrieRecords.length > 0) {
			me.copyEntrieRecords.pop();
		}
		me.modifiedHourscardTk = [];
		me.lookupReference('sickTimeHoursField').hide();
		me.lookupReference('payAmountField').disable();
		me.lookupReference('updateButton').disable();
		me.lookupReference('deleteButton').disable();
		me.lookupReference('pensionGrossField').disable();
		me.lookupReference('pensionUnitsField').disable();
		var workLocationStore = me.getStore('workLocationComboList');
		if (clientType == 'VENUE') {
			me.lookupReference('ssnField').setFieldLabel('EID');
		} else {
			me.lookupReference('ssnField').setFieldLabel('SSN');
		}
		workLocationStore.getProxy().setExtraParams({
			'projectId' : projectId,
			'isExternalUser' : (Helper.isClientUser() || Helper.isExternalUser()) ? 1 : 0
		// that is based upon external user
		});
		var workLocationCombo = me.lookupReference('workLocationCombo');
		workLocationStore.load({
			callback : function() {
				if (workLocationCombo) {
					workLocationCombo.setStore(workLocationStore);
				}
			}
		});

		var contractStore = me.getStore('contractComboList');
		contractStore.getProxy().setExtraParams({
			'clientId' : clientId,
			'projectId' : projectId,
			'contractType' : contractType
		});
		contractStore.load();
		var clientProdJobNumberStore = me.getStore('clientProductionJobNumberComboList');
		clientProdJobNumberStore.getProxy().setExtraParams({
			'clientId' : clientId,
			'projectId' : projectId,
			'batchId' : batchId
		});
		clientProdJobNumberStore.load();
		// setting tracking keys
		Helper.setTrackingKeys(me);
		me.lookupReference('trackingKeysFieldSet').updateLayout();
	},

	loadDependentComboStore : function(unionLocalId, contractId, contractUnionId, contractUnionScheduleId, contractUnionScheduleOccupationId, projectLocationId, clientProductionJobNumberId, workZoneId, workStatus, contractType, selectedRecord) {
		var me = this;
		try {
			var unionStore = me.getStore('unionLocalComboList');
			if (contractId > 0) {
				unionStore.getProxy().setExtraParams({
					'contractId' : contractId
				});
				unionStore.load(function(records, operation, success) {
					if (success) {
						if (contractUnionId > 0) {
							var scheduleStore = me.getStore('scheduleComboList');
							scheduleStore.getProxy().setExtraParams({
								'contractUnionId' : contractUnionId
							});
							scheduleStore.load(function(records, operation, success) {
								if (success) {
									if (contractUnionScheduleId > 0) {
										var occStore = me.getStore('jobTitleComboList');
										occStore.getProxy().setExtraParams({
											'contractUnionScheduleId' : contractUnionScheduleId
										});
										occStore.load(function(records, operation, success) {
											if (success) {
												var recordIndex = unionStore.findExact('contractUnionId', contractUnionId);
												var record = unionStore.getAt(recordIndex);
												var workZoneStore = me.getStore('workZoneComboList');
												workZoneStore.getProxy().setExtraParams({
													'contractType' : contractType,
													'unionId' : record == null ? '' : record.get('unionId')
												});
												workZoneStore.load(function(records, operation, success) {
													if (success) {
														var workStatusStore = me.getStore('workStatusComboList');
														workStatusStore.getProxy().setExtraParams({
															'contractType' : contractType,
															'unionId' : record == null ? '' : record.get('unionId'),
															'isInternalUser' : Helper.isInternalUser() ? 1 : 0
														});
														workStatusStore.load(function(records, operation, success) {
															if (success) {
																// load form data
																if (selectedRecord) {
																	Ext.MessageBox.hide();
																	me.lookupReference('hourcardForm').loadRecord(selectedRecord);
																	if (selectedRecord.getData().payTypeCode != null) {
																		me.lookupReference('payTypeDescription').setValue(selectedRecord.getData().payTypeDescription);
																		me.getPayTypeDetailByPayType();
																	}
																	if (selectedRecord.getData().payUnits == selectedRecord.getData().pensionHours) {
																		me.lookupReference('pensionHoursField').setValue(selectedRecord.getData().pensionHours);
																	}
																	
																	var workStatusList = me.getStore('workStatusComboList');
																	var isShowPensionGross = 0, isShowPensionUnits = 0;
																	var workStatusIndex = workStatusList.findExact('workStatusDescription', selectedRecord.getData().workStatus);
																	if (workStatusIndex >= 0) {
																		var workStatusRecord = workStatusList.getAt(workStatusIndex); 
																		isShowPensionGross = workStatusRecord.get('isShowPensionGross');
																		isShowPensionUnits = workStatusRecord.get('isShowPensionUnits');
																	}
																	var penGross = me.lookupReference('pensionGrossField');
																	var penUnits = me.lookupReference('pensionUnitsField');
																	if (!isShowPensionGross) {
																		penGross.setValue('0');
																		penGross.disable();
																	} else {
																		penGross.enable();
																	}
																	if (!isShowPensionUnits) {
																		penUnits.setValue('0');
																		penUnits.disable();
																	} else {
																		penUnits.enable();
																	}
																} else {
																	if (contractId > 0) {
																		var contractRecord = me.getStore('contractComboList').findRecord('contractId', contractId);
																		if (contractRecord != null) {
																			me.lookupReference('contractCombo').setValue(contractId);
																			if (unionLocalId > 0) {
																				var unionRecord = me.getStore('unionLocalComboList').findRecord('unionLocalId', unionLocalId);
																				if (unionRecord != null) {
																					me.lookupReference('unionLocalCombo').setValue(unionRecord);
																				} else {
																					if (me.getStore('unionLocalComboList')) {
																						me.getStore('unionLocalComboList').removeAll();
																					}
																				}
																			} else {
																				if (me.getStore('unionLocalComboList')) {
																					me.getStore('unionLocalComboList').removeAll();
																				}
																			}
																			if (contractUnionScheduleId > 0) {
																				var scheduleRecord = me.getStore('scheduleComboList').findRecord('contractUnionScheduleId', contractUnionScheduleId);
																				if (scheduleRecord != null) {
																					me.lookupReference('scheduleCombo').setValue(contractUnionScheduleId);
																				} else {
																					if (me.getStore('scheduleComboList')) {
																						me.getStore('scheduleComboList').removeAll();
																					}
																				}
																			} else {
																				if (me.getStore('scheduleComboList')) {
																					me.getStore('scheduleComboList').removeAll();
																				}
																			}
																			if (contractUnionScheduleOccupationId > 0) {
																				var occRecord = me.getStore('jobTitleComboList').findRecord('contractUnionScheduleOccupationId', contractUnionScheduleOccupationId);
																				if (occRecord != null) {
																					me.lookupReference('jobTitleCombo').setValue(contractUnionScheduleOccupationId);
																				} else {
																					if (me.getStore('jobTitleComboList')) {
																						me.getStore('jobTitleComboList').removeAll();
																					}
																				}
																			} else {
																				if (me.getStore('jobTitleComboList')) {
																					me.getStore('jobTitleComboList').removeAll();
																				}
																			}
																		} else {
																			if (me.getStore('contractComboList').getCount() == 1) {
																				var contractCombo = me.lookupReference('contractCombo');
																				var selectedContract = me.getStore('contractComboList').getAt(0);
																				contractCombo.select(selectedContract);
																				contractCombo.fireEvent('select', contractCombo, selectedContract);
																			} else {
																				me.lookupReference('contractCombo').reset();
																				me.lookupReference('unionLocalCombo').reset();
																				me.lookupReference('scheduleCombo').reset();
																				me.lookupReference('jobTitleCombo').reset();
																			}
																		}
																	} else {
																		if (me.getStore('contractComboList').getCount() == 1) {
																			var contractCombo = me.lookupReference('contractCombo');
																			var selectedContract = me.getStore('contractComboList').getAt(0);
																			contractCombo.select(selectedContract);
																			contractCombo.fireEvent('select', contractCombo, selectedContract);
																		} else {
																			me.lookupReference('contractCombo').reset();
																			me.lookupReference('unionLocalCombo').reset();
																			me.lookupReference('scheduleCombo').reset();
																			me.lookupReference('jobTitleCombo').reset();
																		}	
																	}
	
																	if (projectLocationId > 0) {
																		var locationRecord = me.getStore('workLocationComboList').findRecord('projectLocationId', projectLocationId);
																		if (locationRecord != null) {
																			me.lookupReference('workLocationCombo').setValue(projectLocationId);
																		}
																	}
																	if (clientProductionJobNumberId > 0) {
																		var cpjnRecord = me.getStore('clientProductionJobNumberComboList').findRecord('clientProductionJobNumberId', clientProductionJobNumberId);
																		if (cpjnRecord != null) {
																			me.lookupReference('clientProdJobNumberCombo').setValue(clientProductionJobNumberId);
																		}
																	}
																	if (workZoneId > 0) {
																		me.lookupReference('workZoneCombo').setValue(workZoneId);
																	}
																	if (workStatus > 0) {
																		me.lookupReference('workStatusCombo').setValue(workStatus);
																	}
																}
																Ext.MessageBox.hide();
															}
														});
													}
												});
											}
										});
									} else {
										Ext.MessageBox.hide();
									}
								}
							});
						} else {
							Ext.MessageBox.hide();
						}
					}
				});
			} else {
				Ext.MessageBox.hide();
				// load form data
				if (selectedRecord) {
					me.lookupReference('hourcardForm').loadRecord(selectedRecord);
					if (selectedRecord.getData().payTypeCode != null) {
						me.lookupReference('payTypeDescription').setValue(selectedRecord.getData().payTypeDescription);
						me.getPayTypeDetailByPayType();
					}
					if (selectedRecord.getData().payUnits == selectedRecord.getData().pensionHours) {
						me.lookupReference('pensionHoursField').setValue();
					}
				}
			}
		} catch (e) {
			Ext.log.error(me.$className + ': Unhandled Exception: ', e.description || e.message);
			throw e;
		}
	},

	loadComboStore : function(contractId, contractUnionId, contractUnionScheduleId, contractType, unionId) {
		var me = this;
		if (contractId != null) {
			me.clearComboStore(true, true, true, true, true);
			var unionStore = me.getStore('unionLocalComboList');
			unionStore.getProxy().setExtraParams({
				'contractId' : contractId
			});
			unionStore.load(function(records, operation, success) {
				if (success) {
					if (unionStore.getCount() == 1) {
						me.clearComboStore(false, true, true, true, true);
						var selectedRecord = unionStore.getAt(0);
						var unionCombo = me.lookupReference('unionLocalCombo');
						unionCombo.select(selectedRecord);
						unionCombo.fireEvent('select', unionCombo, selectedRecord);
					}
				}
			});
		}

		if (contractUnionId != null) {
			var scheduleStore = me.getStore('scheduleComboList');
			scheduleStore.getProxy().setExtraParams({
				'contractUnionId' : contractUnionId
			});
			scheduleStore.load(function(records, operation, success) {
				if (success) {
					if (scheduleStore.getCount() == 1) {
						me.clearComboStore(false, false, true, false, false);
						var selectedRecord = scheduleStore.getAt(0);
						var scheduleCombo = me.lookupReference('scheduleCombo');
						scheduleCombo.select(selectedRecord);
						scheduleCombo.fireEvent('select', scheduleCombo, selectedRecord);
					}
				}
			});
		}

		if (contractUnionScheduleId != null) {
			me.clearComboStore(false, false, true, false, false);
			var occupationStore = me.getStore('jobTitleComboList');
			occupationStore.getProxy().setExtraParams({
				'contractUnionScheduleId' : contractUnionScheduleId
			});
			occupationStore.load(function(records, operation, success) {
				if (success) {
					if (occupationStore.getCount() == 1) {
						var selectedRecord = occupationStore.getAt(0);
						var jobTitleCombo = me.lookupReference('jobTitleCombo');
						jobTitleCombo.select(selectedRecord);
						jobTitleCombo.fireEvent('select', jobTitleCombo, selectedRecord);
					}
				}
			});
		}

		if (contractType != null && unionId != null && unionId != '') {
			var workZoneStore = me.getStore('workZoneComboList');
			workZoneStore.getProxy().setExtraParams({
				'contractType' : contractType,
				'unionId' : unionId
			});
			workZoneStore.load();
		}

		if (contractType != null && unionId != null && unionId != '') {
			var workStatusStore = me.getStore('workStatusComboList');
			workStatusStore.getProxy().setExtraParams({
				'contractType' : contractType,
				'unionId' : unionId,
				'isInternalUser' : Helper.isInternalUser() ? 1 : 0
			});
			workStatusStore.load();
		}
	},

	onTrackingKeysBlur : function(field, e) {
		if (!e.shiftKey && e.getKey() === e.TAB) {
			var me = this;
			var maxTrackingKeyId = 10;
			var trackingKeyRef = field.getReference();
			var regexPattern = /\d+/;
			var currTrackingKeyId = trackingKeyRef.match(regexPattern)[0];
			function hasNextTrackingKey(me, trackingKeyId) {
				var maxTrackingKeyId = 10;
				var nextKeyId = ++trackingKeyId;
				var hasTrackingKey = false;

				for (var i = trackingKeyId; i <= maxTrackingKeyId; i++ ) {
					var nextTrackingKey = me.lookupReference('tk' + nextKeyId + 'Name');
					if (nextTrackingKey && !nextTrackingKey.isHidden()) {
						hasTrackingKey = true;
						return true;
					}
				}

				return hasTrackingKey;
			}
			if (currTrackingKeyId && currTrackingKeyId.length > 0 && !Number.isNaN(currTrackingKeyId)) {
				currTrackingKeyId = Number.parseInt(currTrackingKeyId);
				var isNextTrackingKeyAvailable = hasNextTrackingKey(me, currTrackingKeyId);
				if (!isNextTrackingKeyAvailable) {
					e.stopEvent();
					var saveBtn = me.lookupReference('saveAsNewButton');
					var updateBtn = me.lookupReference('updateButton');
					if (updateBtn && !updateBtn.isDisabled()) {
						updateBtn.focus();
					} else if (saveBtn) {
						saveBtn.focus();
					}
				}
			}
		}
	},
	
	onChangeWorkStatus : function(combo, record) {
		var me = this;
		if (me.isOpen()) {
			var penGross = me.lookupReference('pensionGrossField');
			var penUnits = me.lookupReference('pensionUnitsField');
			if (combo.getSelectedRecord()) {
				if (combo.getSelectedRecord().get('isShowPensionGross')) {
					penGross.enable();
				} else {
					penGross.setValue('0');
					penGross.disable();
				}
				if (combo.getSelectedRecord().get('isShowPensionUnits')) {
					penUnits.enable();
				} else {
					penUnits.setValue('0');
					penUnits.disable();
				}
			} else {
				penGross.setValue('0');
				penGross.disable();
				penUnits.setValue('0');
				penUnits.disable();
			}
		}
	},

	onW4InfoBtnClick :function(btn) {
		var me = this;
		var eorEmployeeId = me.hourcardHeaderDetail.data.eorEmployeeId;
		var currentEmployee = me.hourcardHeaderDetail.data.lastName + ', ' + me.hourcardHeaderDetail.data.firstName;
		var w4InfoWindow = Ext.create('CapsPay.view.timecard.w4info.W4Info');
		if (me.hourcardHeaderDetail.data != null && eorEmployeeId != null) {
			var timecardW4InfoController = w4InfoWindow.getController();
			timecardW4InfoController.eorEmployeeId = eorEmployeeId;
			timecardW4InfoController.currentEmployee = currentEmployee;
			timecardW4InfoController.getW4InfoDetails(eorEmployeeId, currentEmployee);
		}
	},
	
	onHourAddClicked : function(btn){
		var me = this;
		var grossRoundValue=parseFloat(me.lookupReference('grossRoundValue').getValue());
		if(grossRoundValue < 0.25){
			var countValue =(grossRoundValue + 0.01).toFixed(2);
			me.lookupReference('grossRoundValue').setValue(countValue);
			me.lookupReference('grossSubButton').enable();
			if(countValue == 0.25)me.lookupReference('grossAddButton').disable();
		}		
	},
	
	onHourSubtractClicked : function(btn){
		var me = this;
		var grossRoundValue=parseFloat(me.lookupReference('grossRoundValue').getValue());
		if(grossRoundValue > -0.25){
			var countValue =(grossRoundValue - 0.01).toFixed(2);
			me.lookupReference('grossRoundValue').setValue(countValue);
			me.lookupReference('grossAddButton').enable();
			if(countValue == -0.25)me.lookupReference('grossSubButton').disable();
		}
	},
	
	onUpdateCCBtnClick : function(btn){
		var me = this;
		var formValue = me.lookupReference('hourcardForm').getValues();
		var hourcardGross = Ext.create('CapsPay.model.timecard.HourTimecardGross');
		if(me.lookupReference('hourcardGrid').getSelection()[0] == undefined){
			Helper.showMessage('Warning', "Please Select a record to update", null, Ext.MessageBox.WARNING);
			return;
		} 
		//var tcDayId = me.lookupReference('hourcardGrid').getSelection()[0].data.timecardDayId;
		var tcGrossId = me.lookupReference('hourcardGrid').getSelection()[0].data.timecardGrossId;
		if(me.modifiedHourscardTk.length>0){
			for(var i = 0; i< me.modifiedHourscardTk.length; i++){
				if(me.modifiedHourscardTk[i].timecardGrossId==tcGrossId){
					me.modifiedHourscardTk.splice(i,1);
				}
			}
		}
		
		me.lookupReference('hourcardGrid').getSelection()[0].set('tk1Value',formValue.tk1Value);
		me.lookupReference('hourcardGrid').getSelection()[0].set('tk2Value',formValue.tk2Value);
		me.lookupReference('hourcardGrid').getSelection()[0].set('tk3Value',formValue.tk3Value);
		me.lookupReference('hourcardGrid').getSelection()[0].set('tk4Value',formValue.tk4Value);
		me.lookupReference('hourcardGrid').getSelection()[0].set('tk5Value',formValue.tk5Value);
		me.lookupReference('hourcardGrid').getSelection()[0].set('tk6Value',formValue.tk6Value);
		me.lookupReference('hourcardGrid').getSelection()[0].set('tk7Value',formValue.tk7Value);
		me.lookupReference('hourcardGrid').getSelection()[0].set('tk8Value',formValue.tk8Value);
		me.lookupReference('hourcardGrid').getSelection()[0].set('tk9Value',formValue.tk9Value);
		me.lookupReference('hourcardGrid').getSelection()[0].set('tk10Value',formValue.tk10Value);
		
		
		var hourcardHeaderDetail = Ext.create('CapsPay.model.timecard.HourTimecard');
		if (hourcardHeaderDetail.get('timecardHeaderOverridenFromId')) {
			tcHeaderId = me.hourcardHeaderDetail.get('timecardHeaderOverridenFromId');
			me.unDeleteTimecardWhenRevertToCrew(timecardHeaderId);
		} else {
			tcHeaderId = me.hourcardHeaderDetail.get('timecardHeaderId');
		}
		
		var modifiedTk={
			
			timecardGrossId : tcGrossId,
			timecardHeaderId : tcHeaderId,
			tk1Value : formValue.tk1Value != "" ? formValue.tk1Value : null,
			tk2Value : formValue.tk2Value != "" ? formValue.tk2Value : null,
			tk3Value : formValue.tk3Value != "" ? formValue.tk3Value : null,
			tk4Value : formValue.tk4Value != "" ? formValue.tk4Value : null,
			tk5Value : formValue.tk5Value != "" ? formValue.tk5Value : null,
			tk6Value : formValue.tk6Value != "" ? formValue.tk6Value : null,
			tk7Value : formValue.tk7Value != "" ? formValue.tk7Value : null,
			tk8Value : formValue.tk8Value != "" ? formValue.tk8Value : null,
			tk9Value : formValue.tk9Value != "" ? formValue.tk9Value : null,
			tk10Value : formValue.tk10Value != "" ? formValue.tk10Value : null,
			userId : Helper.getLoginUserId()
					
		};
		
		me.modifiedHourscardTk.push(modifiedTk)
		
	},
	
	onSaveCCBtnClick : function(btn){
		var me = this;
		var tcHeaderId;
		if(me.modifiedHourscardTk.length==0){
			Helper.showMessage('Warning', "Please Update any record to Save", null, Ext.MessageBox.WARNING);
			return;
		}
		var paramsObject = {
			hourTimecardTrackingKeys : me.modifiedHourscardTk			
		};
		
		Ext.Ajax.request({
				url : "hourTimecardController/saveModifiedTkValues",
				timeout : 360000,
				method : 'POST',
				jsonData : paramsObject,
				success : function(response) {
					try {
						var obj = Ext.decode(response.responseText);
						if(obj.msg!=null){
							Ext.Msg.alert(obj.status, obj.msg);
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
		me.modifiedHourscardTk=[];
	},

	onTaxOverrideBtnClick : function(){
		var me = this;
		var timecardHeaderId = me.timecardHeaderId;
		var taxOverrideWindow = Ext.create('CapsPay.view.mainview.batch.timecards.hourtimecard.TaxOverrideWindow');
		var taxOverrideWindowController = taxOverrideWindow.getController();
		taxOverrideWindowController.loadGridData(timecardHeaderId);
	},

	onSelectHourcardGridRow : function(model, record, index, eOpts) {
		var me = this;
		selectedRecord = me.lookupReference('hourcardGrid').getSelection();
		if(me.isNegativeTimeCard==false) {
			if ((me.batchStatus != undefined) && (me.batchStatus != '') && me.batchStatus.length > 0 && ((me.batchStatus == 'Open' || me.batchStatus == 'Submitted' || me.batchStatus.toLowerCase() == 'inreview' || me.batchStatus.toLowerCase() == 'completed-ing' || Helper.getBatchType() == 'Reissue-Checks'))) {
				selectedRecord.length > 0 ? me.lookupReference('deleteButton').enable() : me.lookupReference('deleteButton').disable();
				selectedRecord.length < 1 ? me.lookupReference('saveAsNewButton').enable() : me.lookupReference('saveAsNewButton').disable();
				selectedRecord.length < 0 ? me.lookupReference('updateButton').enable() : me.lookupReference('updateButton').disable();
			} else if (me.batchStatus == undefined) {
				selectedRecord.length > 0 ? me.lookupReference('deleteButton').enable() : me.lookupReference('deleteButton').disable();
				selectedRecord.length < 1 ? me.lookupReference('saveAsNewButton').enable() : me.lookupReference('saveAsNewButton').disable();
				selectedRecord.length < 0 ? me.lookupReference('updateButton').enable() : me.lookupReference('updateButton').disable();

			}
		}
		if (selectedRecord.length == 1 && selectedRecord[0].data.workStartDate == selectedRecord[0].data.workEndDate) {
			me.lookupReference('copyEntriesButton').enable();
		} else if (selectedRecord.length > 1) {
			me.lookupReference('copyEntriesButton').enable();
		} else {
			me.lookupReference('copyEntriesButton').disable();
		}
	},

	calcGrossforLine: function (onDeletedClick, isSaveFlow) {
		var me = this;
		for (var k = me.modifiedRecords.length - 1; k >= 0; k--) {
			if (me.modifiedRecords[k].get('deleted') != 1) {
				me.modifiedRecords.splice(k, 1);
			}
		}
		var paidGross = me.getActualPaidGross();
		var timecardGrossList = me.getStore('hourTimecardList');
		var calcRate = me.calcRateforPaidGross();
		var total = 0.00;
		var totalGrossLineAmount = 0.00;
		for (var i = 0; i < timecardGrossList.getCount(); i++ ) {
			var hourcardGross = timecardGrossList.getAt(i);
			var scale = hourcardGross.get('scale');
			var payUnits = hourcardGross.get('payUnits');
			if (hourcardGross.get('actualWorkHours') != 0 && hourcardGross.get('actualWorkHours') != 1) {
				hourcardGross.set('payRate', calcRate);
				hourcardGross.set('calcPayRate', calcRate);
				hourcardGross.set('hourlyPayRate', calcRate);
				var payAmount = 0;
				payAmount = (calcRate * scale * payUnits).toFixed(2);
				totalGrossLineAmount = totalGrossLineAmount + parseFloat(payAmount);
				var diff = paidGross - totalGrossLineAmount;
				if ((diff > 0 && diff < 1) || diff < 0) {
					payAmount = parseFloat(payAmount) + parseFloat(diff.toFixed(2));
					total = total + parseFloat(payAmount);
				} else {
					total = total + parseFloat(payAmount);
				}
				hourcardGross.set('payAmount', payAmount);
			} else if (hourcardGross.get('actualWorkHours') == 1) {
				total = total + parseFloat(hourcardGross.get('payAmount'));
				hourcardGross.set('payAmount', hourcardGross.get('payAmount'));
			}
			hourcardGross.commit();
			if (onDeletedClick) {
				me.modifiedRecords.push(hourcardGross);
			}
			if (hourcardGross.get('actualWorkHours') == 0) {
				total = total + parseFloat(hourcardGross.get('payAmount'));
			}
		}
		me.lookupReference('totalGrossField').setText('Total Gross: ' + total.toFixed(2));
		me.lookupReference('totalGrossAmount').setValue(total.toFixed(2));
	},

	calcRateforPaidGross: function () {
		var me = this;
		var hourcardGrossStoreItems = Ext.ComponentQuery.query('#hourcardGrid')[0].getStore().data.items;
		var grossMultiplierScales = 0;
		for (var i = 0; i < hourcardGrossStoreItems.length; i++) {
			var record = hourcardGrossStoreItems[i].data;
			if (record.actualWorkHours != 0 && record.actualWorkHours != 1) {
				grossMultiplierScales = grossMultiplierScales + parseFloat(record.scale * record.payUnits);
			}
		}
		var paidGross = me.getActualPaidGross();

		var calcRate = (paidGross / grossMultiplierScales).toFixed(2);
		return calcRate;
	},

	getActualPaidGross : function () {
		var me = this;
		var hourcardGrossStoreItems = Ext.ComponentQuery.query('#hourcardGrid')[0].getStore().data.items;
		var paidGross = me.lookupReference('paidGrossField').getValue();
		var excludedPaidGross = 0.00;
		for (var i = 0; i < hourcardGrossStoreItems.length; i++) {
			var record = hourcardGrossStoreItems[i].data;
			if (record.actualWorkHours == 1) {
				var scale = record.scale;
				var payUnits = record.payUnits;
				var payRate = record.payRate;
				excludedPaidGross = excludedPaidGross + (payRate * scale * payUnits);
			}
		}
		if (parseFloat(excludedPaidGross) > parseFloat(paidGross)) {
			paidGross =  parseFloat(excludedPaidGross) - parseFloat(paidGross);
		} else {
			paidGross = parseFloat(paidGross) - parseFloat(excludedPaidGross);
		}
		return paidGross;
	},

	onCopyEntrieBtnClick : function (selectedRecord){
		var me = this;
		var timecardHeaderId = me.timecardHeaderId;
		var batchStatus = me.batchStatus;
		var selectedRecord = me.lookupReference('hourcardGrid').getSelection();
		for(var i=0;i<selectedRecord.length;i++){
			if(selectedRecord[i].data.workStartDate != selectedRecord[i].data.workEndDate){
				Helper.showMessage('Warning', "Please select records with same start and end date.", null, Ext.MessageBox.WARNING);
				return;
			}
		}
		for(var i=0;i<selectedRecord.length;i++){
			if(Ext.util.Format.date(selectedRecord[0].data.workStartDate,'Y-m-d') != Ext.util.Format.date(selectedRecord[i].data.workStartDate,'Y-m-d') ){
				Helper.showMessage('Warning', "All records must have same start date.", null, Ext.MessageBox.WARNING);
				return;
			}
		}
		if(selectedRecord.length > 10) {
			Helper.showMessage('Warning', "Please select 10 or less records.", null, Ext.MessageBox.WARNING);
			return;
		}
		var copyEntriesWindow = Ext.create('CapsPay.view.mainview.batch.timecards.hourtimecard.CopyEntries');
	},

	onOkBtnClick: function () {
		var me = this;
		var hourcardGrid = Ext.ComponentQuery.query('#hourcardGrid')[0];
		var selectedRecords = hourcardGrid.getSelection();
		var copyEntriesStartDate = me.lookupReference('ceWorkStartDateField').getValue();
		var copyEntriesEndDate = me.lookupReference('ceWorkEndDateField').getValue();

		if (Math.abs(Ext.Date.diff(new Date(copyEntriesStartDate), new Date(copyEntriesEndDate), 'd')) > 90) {
			Helper.showMessage('Warning', "Please select a start date within 90 days in the past or future.", null, Ext.MessageBox.WARNING);
			return;
		}
		if(Math.abs(Ext.Date.diff(new Date(copyEntriesStartDate), new Date(),'d') )> 90){
			Helper.showMessage('Warning', "Please select a start date within 90 days in the past or future.", null, Ext.MessageBox.WARNING);
			return;
		}
		if(copyEntriesStartDate > copyEntriesEndDate){
			Helper.showMessage('Warning', "Please select a start date less than or equal to end date.", null, Ext.MessageBox.WARNING);
			return;
		}
		var erroList = [];
		var list = [];
		selectedRecords.forEach(function (eachRecord) {
			var currentDate = Ext.Date.clone(copyEntriesStartDate);
			while (currentDate <= copyEntriesEndDate) {
				if (!me.lookupReference('isExcludeWeekends').getValue() || !me.isWeekend(currentDate)) {
					var record = {};
					var isUpdate = me.isRecordUpdated(currentDate,eachRecord.data.payTypeId);
					if (isUpdate) {
						record.workStartDate = currentDate;
						record.eachRecord = eachRecord;
						list.push(record);
						//me.duplicateGrossLine(eachRecord, currentDate);
					}else{

						record.workStartDate = currentDate;
						record.eachRecord = eachRecord;
						erroList.push(record);
					}
				}
				currentDate = Ext.Date.add(currentDate, Ext.Date.DAY, 1);
			}
		});
		if(erroList.length != 0){
			Ext.Msg.show({
				title : "Hour-card",
				msg : "This has the same start date and pay type as a row already in the list. Please click 'Confirm' to add this row to the list otherwise 'Cancel'",
				buttons : Ext.Msg.OKCANCEL,
				buttonText : {
					ok : 'Confirm'
				},
				icon : Ext.Msg.QUESTION,
				fn : function(btn) {
					if (btn === 'ok') {
						for(var i=0;i<list.length;i++){
							me.duplicateGrossLine(list[i].eachRecord, list[i].workStartDate)
						}
						for(var j=0;j < erroList.length;j++){
							me.duplicateGrossLine(erroList[j].eachRecord, erroList[j].workStartDate)
						}
						me.getView().close();
					}else{
						me.getView().close();
					}
				}
			});
		}else {
			for(var i=0;i<list.length;i++){
				me.duplicateGrossLine(list[i].eachRecord, list[i].workStartDate)
			}
			me.getView().close();
		}
	},

	isRecordUpdated: function (currentDate,payTypeId) {
		var me = this;
		var hourcardGrid = Ext.ComponentQuery.query('#hourcardGrid')[0];
		for(var i =0; i<hourcardGrid.getStore().getData().items.length;i++){
			var d = new Date(hourcardGrid.getStore().getData().items[i].data.workStartDate);//Ext.Date.parse(hourcardGrid.getStore().getData().items[i].data.workStartDate, 'D m/d/Y') !=  undefined ? Ext.Date.parse(hourcardGrid.getStore().getData().items[i].data.workStartDate, 'D m/d/Y') : Ext.Date.parse(hourcardGrid.getStore().getData().items[i].data.workStartDate, 'Y-m-d')
			if(d.getDate() == currentDate.getDate() && d.getMonth() == currentDate.getMonth() && d.getFullYear() == currentDate.getFullYear() && payTypeId== hourcardGrid.getSelection()[0].data.payTypeId){
				return false;
			}
		}
		return true;
	},

	isWeekend: function (date) {
		var day = date.getDay();
		return day === 6 || day === 0;
	},

	onAfterRender: function () {
		var me = this;
		var hourcardGrid = Ext.ComponentQuery.query('#hourcardGrid')[0];
		var selection = hourcardGrid.getSelection();
		if (selection.length === 0) {
			Ext.Msg.alert('Warning', 'Please select at least one record.');
			return;
		}
		var startDate = new Date(selection[0].data.workStartDate);
		switch (startDate.getDay()) {
			case 5:startDate.setDate(startDate.getDate() + 3);break;
			case 6:startDate.setDate(startDate.getDate() + 2);break;
			default:startDate.setDate(startDate.getDate() + 1);break;
		}
		me.lookupReference('ceWorkStartDateField').setValue(Ext.util.Format.date(startDate, 'm/d/Y'));
		me.lookupReference('ceWorkEndDateField').setValue(Ext.util.Format.date(startDate, 'm/d/Y'));
		me.lookupReference('isExcludeWeekends').setValue(1);
	},

	oncancelBtnClick : function(){
		var me = this;
		me.getView().destroy();
	},

	duplicateGrossLine : function(selectedRecord,copyEntriesStartDate){
		var me = this;
		var uniqueId = Ext.data.identifier.Uuid.Global.generate();
		var hourcardGross = Ext.create('CapsPay.model.timecard.HourTimecardGross');
		hourcardGross.set('workStartDate', Ext.util.Format.date(copyEntriesStartDate, 'Y-m-d'));
		hourcardGross.set('workEndDate', Ext.util.Format.date(copyEntriesStartDate, 'Y-m-d'));
		hourcardGross.set('id', uniqueId);
		hourcardGross.set('timecardHeaderId', selectedRecord.data.timecardHeaderId);
		hourcardGross.set('timecardDayId', selectedRecord.data.timecardDayId);
		hourcardGross.set('timecardDayId', selectedRecord.data.timecardDayId);
		hourcardGross.set('tk1Value', selectedRecord.data.tk1Value);
		hourcardGross.set('tk2Value', selectedRecord.data.tk2Value);
		hourcardGross.set('tk3Value', selectedRecord.data.tk3Value);
		hourcardGross.set('tk4Value', selectedRecord.data.tk4Value);
		hourcardGross.set('tk5Value', selectedRecord.data.tk5Value);
		hourcardGross.set('tk6Value', selectedRecord.data.tk6Value);
		hourcardGross.set('tk7Value', selectedRecord.data.tk7Value);
		hourcardGross.set('tk8Value', selectedRecord.data.tk8Value);
		hourcardGross.set('tk9Value', selectedRecord.data.tk9Value);
		hourcardGross.set('tk10Value', selectedRecord.data.tk10Value);
		hourcardGross.set('payTypeId', selectedRecord.data.payTypeId);
		hourcardGross.set('payType', selectedRecord.data.payType);
		hourcardGross.set('payTypeCode', selectedRecord.data.payTypeCode);
		hourcardGross.set('payTypeDescription', selectedRecord.data.payTypeDescription);
		hourcardGross.set('multiplier', selectedRecord.data.multiplier);
		hourcardGross.set('guaranteeHours', selectedRecord.data.isShowPensionGross);
		hourcardGross.set('workState', selectedRecord.data.workState);
		hourcardGross.set('isMultiple', selectedRecord.data.isMultiple);
		hourcardGross.set('isUsage', selectedRecord.data.isUsage);
		hourcardGross.set('isOverridePayAmount', selectedRecord.data.isOverridePayAmount);
		hourcardGross.set('isOverrideSickTimeHours', selectedRecord.data.isOverrideSickTimeHours);
		hourcardGross.set('isHideRate', selectedRecord.data.isHideRate);
		hourcardGross.set('isVacation', selectedRecord.data.isVacation);
		hourcardGross.set('isHoliday', selectedRecord.data.isHoliday);
		hourcardGross.set('isTaxable', selectedRecord.data.isTaxable);
		hourcardGross.set('isCompable', selectedRecord.data.isCompable);
		hourcardGross.set('isBillable', selectedRecord.data.isBillable);
		hourcardGross.set('isFringeable', selectedRecord.data.isFringeable);
		hourcardGross.set('isActualWork', selectedRecord.data.isActualWork);
		hourcardGross.set('pensionHours', selectedRecord.data.pensionHours);
		hourcardGross.set('sickTimeHours', selectedRecord.data.sickTimeHours);
		hourcardGross.set('actualWorkHours', selectedRecord.data.actualWorkHours);
		hourcardGross.set('contractId', selectedRecord.data.contractId);
		hourcardGross.set('contractType', selectedRecord.data.contractType);
		hourcardGross.set('contractName', selectedRecord.data.contractName);
		hourcardGross.set('contractUnionId', selectedRecord.data.contractUnionId);
		hourcardGross.set('unionId', selectedRecord.data.unionId);
		hourcardGross.set('contractUnionScheduleId', selectedRecord.data.contractUnionScheduleId);
		hourcardGross.set('contractUnionScheduleOccupationId', selectedRecord.data.contractUnionScheduleOccupationId);
		hourcardGross.set('occupationCode', selectedRecord.data.occupationCode);
		hourcardGross.set('occupationDescription', selectedRecord.data.occupationDescription);
		hourcardGross.set('startOfWeek', selectedRecord.data.startOfWeek);
		hourcardGross.set('endOfWeek', selectedRecord.data.endOfWeek);
		hourcardGross.set('workLocation', selectedRecord.data.workLocation);
		hourcardGross.set('locationId', selectedRecord.data.locationId);
		hourcardGross.set('geoCode', selectedRecord.data.geoCode);
		hourcardGross.set('payRate', selectedRecord.data.payRate);
		hourcardGross.set('hourlyPayRate', selectedRecord.data.hourlyPayRate);
		hourcardGross.set('hourlyOTRate', selectedRecord.data.hourlyOTRate);
		hourcardGross.set('workZoneId', selectedRecord.data.workZoneId);
		hourcardGross.set('workZone', selectedRecord.data.workZone);
		hourcardGross.set('workStatus', selectedRecord.data.workStatus);
		hourcardGross.set('isSickTimeAccrual', selectedRecord.data.isSickTimeAccrual);
		hourcardGross.set('calculateRate', selectedRecord.data.calculateRate);
		hourcardGross.set('payUnits', selectedRecord.data.payUnits);
		hourcardGross.set('scale', selectedRecord.data.scale);
		hourcardGross.set('payAmount', selectedRecord.data.payAmount);
		hourcardGross.set('clientProductionJobNumberId', selectedRecord.data.clientProductionJobNumberId);
		hourcardGross.set('productionJobNumberDescription', selectedRecord.data.productionJobNumberDescription);
		hourcardGross.set('isProduction', selectedRecord.data.isProduction);
		hourcardGross.set('voucherNumber', selectedRecord.data.voucherNumber);
		hourcardGross.set('day', selectedRecord.data.day);
		hourcardGross.set('expenseLocation', selectedRecord.data.expenseLocation);
		hourcardGross.set('isCwftExempt', selectedRecord.data.isCwftExempt);
		hourcardGross.set('updateCount', selectedRecord.data.updateCount);
		hourcardGross.set('deleted', selectedRecord.data.deleted);
		hourcardGross.set('updateUser', selectedRecord.data.updateUser);
		hourcardGross.set('batchId', selectedRecord.data.batchId);
		hourcardGross.set('batchType', selectedRecord.data.batchType);
		hourcardGross.set('timecardExpenseId', selectedRecord.data.timecardExpenseId);
		hourcardGross.set('projectLocationId', selectedRecord.data.projectLocationId);
		hourcardGross.set('unionLocalId', selectedRecord.data.unionLocalId);
		hourcardGross.set('productionJobNumber', selectedRecord.data.productionJobNumber);
		hourcardGross.set('expMask', selectedRecord.data.expMask);
		hourcardGross.set('expMaskCorp', selectedRecord.data.expMaskCorp);
		hourcardGross.set('isCommissionable', selectedRecord.data.isCommissionable);
		hourcardGross.set('isExpense', selectedRecord.data.isExpense);
		hourcardGross.set('isFeesable', selectedRecord.data.isFeesable);
		hourcardGross.set('isMisc', selectedRecord.data.isMisc);
		hourcardGross.set('isSession', selectedRecord.data.isSession);
		hourcardGross.set('isSupplementalPay', selectedRecord.data.isSupplementalPay);
		hourcardGross.set('revMask', selectedRecord.data.revMask);
		hourcardGross.set('sortOrder', selectedRecord.data.sortOrder);
		hourcardGross.set('projectEmployeeId', selectedRecord.data.projectEmployeeId);
		hourcardGross.set('locationCode', selectedRecord.data.locationCode);
		hourcardGross.set('isShowLocation', selectedRecord.data.isShowLocation);
		hourcardGross.set('eorEmployeeId', selectedRecord.data.eorEmployeeId);
		hourcardGross.set('ssn', selectedRecord.data.ssn);
		hourcardGross.set('firstName', selectedRecord.data.firstName);
		hourcardGross.set('lastName', selectedRecord.data.lastName);
		hourcardGross.set('userId', selectedRecord.data.userId);
		hourcardGross.set('isDeductionCalculated', selectedRecord.data.isDeductionCalculated);
		hourcardGross.set('isContractActive', selectedRecord.data.isContractActive);
		hourcardGross.set('pensionGross', selectedRecord.data.isContractUnionActive);
		hourcardGross.set('pensionUnits', selectedRecord.data.pensionUnits);
		hourcardGross.set('mp1Units', selectedRecord.data.mp1Units);
		hourcardGross.set('mp2Units', selectedRecord.data.mp2Units);
		hourcardGross.set('isMealCon', selectedRecord.data.isMealCon);
		hourcardGross.set('mealCon', selectedRecord.data.mealCon);
		hourcardGross.set('payTypeCodeDescription', selectedRecord.data.payTypeCodeDescription);
        hourcardGross.commit();
		var hourcardGrossStore =Ext.ComponentQuery.query('#hourcardGrid')[0].getStore();
		hourcardGrossStore.add(hourcardGross);
		me.copyEntrieRecords.push(hourcardGross);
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

	onMatchBtnClick : function(btn) {
		var me = this;
		var matchView = Ext.create('CapsPay.view.mainview.batch.timecards.eoremployeematch.EorEmployeeMatchWindow');
		var matchViewController = matchView.getController();
		var firstName = me.lookupReference('firstNameField').getValue();
		var lastName = me.lookupReference('lastNameField').getValue();
		var ssn = me.lookupReference('ssnField').getValue();
		var batchIdVal = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getValue();
		//var selectedTimecard = me.lookupReference('timecardGrid').getSelection()[0];
		var timecardHeaderId = null;
		if (me.hourcardHeaderDetail.data.timecardHeaderId != undefined) {
			timecardHeaderId = me.hourcardHeaderDetail.data.timecardHeaderId;
		}
		//matchViewController.lookupReference('tfTimecardHeaderId').setValue(timecardHeaderId);
		matchViewController.lookupReference('tfFirstName').setValue(firstName);
		matchViewController.lookupReference('tfLastName').setValue(lastName);
		matchViewController.lookupReference('tfSsn').setValue(ssn);
		matchViewController.lookupReference('tfProjectEmployeeId').setValue(me.hourcardHeaderDetail.data.projectEmployeeId);
		matchViewController.lookupReference('tfClientEmployeeId').setValue(me.hourcardHeaderDetail.data.clientEmployeeId);
		matchViewController.lookupReference('tfBatchId').setValue(batchIdVal);
		if (me.hourcardHeaderDetail.data.clientEmployeeAlternateID != null && me.hourcardHeaderDetail.data.clientEmployeeAlternateID != undefined) {
			matchViewController.lookupReference('tfAlternateEmployeeId').setValue(me.hourcardHeaderDetail.data.clientEmployeeAlternateID);
		}
		matchViewController.lookupReference('tfOldEorEmployeeId').setValue(me.hourcardHeaderDetail.data.eorEmployeeId);
		matchViewController.lookupReference('tfClientId').setValue(Helper.getClientId());

		matchViewController.lookupReference('tfTimecardHeaderId').setValue(timecardHeaderId);
		matchViewController.parentViewController = me;
		matchView.show();
	},
	onimportFileBtnClick: function()
	{
		var me=this;
		var paramsObject = {
			importFileReference : me.hourcardHeaderDetail.data.importFileReference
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

	renderTypeIcon: function (val) {
		if (!val) {
			return '';
		}
		var iconCls;
		if (val === 'E') {
			iconCls = 'fa fa-times-circle error-icon';
		} else {
			iconCls = 'fa fa-exclamation-triangle warning-icon';
		}
		return '<i class="' + iconCls + '"></i>';
	},

	renderMessageColumn: function (value, metaData, record) {
		if (!value) {
			return '';
		}
		var isResolved = record.get('isResolved') === 1;//&& record.get('type') === 'E'
		var text = Ext.String.htmlEncode(value);
		if (isResolved) {
			return '<span style="text-decoration: line-through; opacity: 0.6;">' + text + '</span>';
		} else {
			return text;
		}
	},

	onMessagesLoad: function (store, records) {
		Ext.each(records, function (record) {
			var isResolved = record.get('isResolved') === 1;
			record.set('selected', isResolved); // Pre-check
			record.set('disabled', isResolved); // Disable checkbox
		});
		// Now refresh the view
		var grid = this.lookupReference('messagesListGrid');
		if (grid && grid.getView()) {
			grid.getView().refresh(); // <== this is the key
		}
	},
	onResolveWarningsClick: function () {
		var me = this;
		var grid = me.lookupReference('messagesListGrid');
		var store = grid.getStore();
		var warningMessages = [];

		store.each(function (record) {
			if (record.get('severity') === 'W' && record.get('isResolved') === 0) {
				record.set('isResolved', 1);
				record.set('selected', true);
				warningMessages.push({
					message: record.get('message'),
					isResolved: 1,
					sourceId: record.get('sourceId'),
					importErrorId: record.get('importErrorId'),
					isImportError: record.get('isImportError'),
					severity: record.get('severity'),
					updateUser: Helper.getLoginUserId(),
                    isCapsValidation: record.get('isCapsValidation') == null ? 0 : record.get('isCapsValidation')
				});
			}
		});
		if (warningMessages.length === 0) {
			Ext.Msg.alert('Info', 'No warnings to resolve.');
			return;
		} else {
			Ext.Ajax.request({
				url: 'hourTimecardController/resolveHourtimecardWarnings',
				method: 'POST',
				jsonData: warningMessages,
				headers: {
					'Content-Type': 'application/json'
				},
				success: function (response) {
					if (response.status === 200) {
						me.lookupReference('resolveWarningsButton').disable();
						grid.getView().refresh();
					} else {
						Ext.Msg.alert('Error', obj.msg || 'Failed to resolve warnings.');
					}
				},
				failure: function (response) {
					Ext.Msg.alert('Error', response.responseText || 'Failed to resolve warnings.');
				}
			});
		}
	},
	onResolveErrorsClick: function () {
		var me = this;
		var grid = me.lookupReference('messagesListGrid');
		var store = grid.getStore();
		var errorMessages = [];

		store.each(function (record) {
			if (record.get('severity') === 'E' && record.get('isResolved') === 0) {
				record.set('isResolved', 1);
				record.set('selected', true);
				errorMessages.push({
					message: record.get('message'),
					isResolved: 1,
					sourceId: record.get('sourceId'),
					importErrorId: record.get('importErrorId'),
					isImportError: record.get('isImportError'),
					severity: record.get('severity'),
					updateUser: Helper.getLoginUserId(),
					isCapsValidation: record.get('isCapsValidation') == null ? 0 : record.get('isCapsValidation')
				});
			}
		});
		if (errorMessages.length === 0) {
			Ext.Msg.alert('Info', 'No errors to resolve.');
			return;
		} else {
			Ext.Ajax.request({
				url: 'hourTimecardController/resolveHourtimecardErrors',
				method: 'POST',
				jsonData: errorMessages,
				headers: {
					'Content-Type': 'application/json'
				},
				success: function (response) {
					if (response.status === 200) {
						me.lookupReference('resolveErrorsButton').disable();
						grid.getView().refresh();
					} else {
						Ext.Msg.alert('Error', response.responseText || 'Failed to resolve errors.');
					}
				},
				failure: function (response) {
					Ext.Msg.alert('Error', response.responseText || 'Failed to resolve errors.');
				}
			});
		}
	},
	setMessageListValues: function (msg,severity){
		var me = this;
		var msgList = [{
			type: severity,
			message: msg,
			isResolved: false,
			selected: 1,
			disabled: false,
			sourceId: null,
			importErrorId: null,
			isImportError: 1,
			severity: severity
		}];
		var messageGrid = me.lookupReference('messagesListGrid').getStore();
		if (messageGrid) {
			messageGrid.loadData(msgList);
			me.onMessagesLoad(messageGrid, messageGrid.getRange());
		}
	},

	validateTimecardDates : function(timecardDTOs) {
		var me = this;
		var firstPeriod = me.getPayPeriod(timecardDTOs[0].workStartDate);

		for (var i = 0; i < timecardDTOs.length; i++) {
			var dto = timecardDTOs[i];
			var startPeriod = me.getPayPeriod(dto.workStartDate);
			var endPeriod = me.getPayPeriod(dto.workEndDate);

			if (startPeriod !== firstPeriod || endPeriod !== firstPeriod) {
				return {
					isValid: false,
					message: "Work date must be within the semi-monthly pay period of either 1-15 or 16-EOM."
				};
			}
		}
		return { isValid: true };
	},

	getPayPeriod : function(date) {
		var date = new Date(date);
		var day = date.getDate();
		return day <= 15 ? '1-15' : '16-EOM';
	},
	onAutoDeductionDefaultChange: function(checkbox, newValue) {
		var me = this;
		if (newValue) {
			me.lookupReference('deductionType').show();
			var payInfo = me.payTypeInformation;
			if (payInfo) {
				me.lookupReference('deductionType')
					.setValue(payInfo.deductionType || 'No default value selected');
			}
		} else {
			me.lookupReference('deductionType').hide();
		}
	}
});