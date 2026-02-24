/**
 * Main's eor - EorEmployee details view controller
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.eoremployee.EorEmployeeController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.eor-eoremployee-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on respective button click
	 */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	requires : ['CapsPay.view.common.eoremployeesearch.EorEmployeeSearch',
	            'CapsPay.view.mainview.eor.eoremployee.VendorSearchWindow',
	            'CapsPay.view.mainview.eor.eoremployee.AgentSearchWindow',
	            'CapsPay.view.mainview.eor.eoremployee.EorEmployeeCorpState',
	            'CapsPay.model.eor.StateParams'],
	eorEmployeeDataDetail : null,
	isBillableDeduction : false,
	prevEorEmployeeData : null,
	prevMailingAddress : null,
	prevPermanentAddress : null,
	prevW4Federal : null,
	prevLOIData : null,
	prevCurrentW4Federal : null,
	prevIrsStatusLock : null,
	deleteCorpState : [],
	isPaidEmployee : 0,
	deletedDirectDepositRecords : [],
	isDDModified : false,
	paperlessCheckStubs : null,
	selectedState : null,
	spouseField : [],
	filingStatusField : [],
    displayFieldValues : [],

	onTabChange : function(tab, newTab, currentTab) {
		var me = this;
		var eorEmployeeId = me.lookupReference('eorEmployeeId');
		var tabReference = newTab.getReference();
		var eorEmployeeTabPanel = me.lookupReference('eorEmployeeTabPanel');

		if (Ext.isEmpty(eorEmployeeId.getValue()) && (tabReference != 'eorEmployeeData' && tabReference != 'eorEmployeeCorporation')) {
			eorEmployeeTabPanel.setActiveTab(me.lookupReference('eorEmployeeData'), true);
			me.getStore('stateComboList').filter('iso', 'US');
			me.getStore('stateComboMailingList').filter('iso', 'US');
			Helper.showMessage('Employee Data Error', "You must have a valid SSN to proceed.", null, Ext.MessageBox.INFO);
			me.lookupReference('txtSSN').focus();
			return false;
		} else {
			if (me.eorEmployeeChangeOrNot()) {
				if (!me.isEorEmployeeModified(tabReference)) {
					return true;
				} else if (!me.isEorEmployeeDirectDepositChange(tabReference, currentTab)) {
					return true;
				} else {
					if (tabReference == "deductionsTab") {
						var eorId = Helper.getEorId();
						var clientStore = me.getStore('clientTKComboList');
						clientStore.getProxy().setExtraParams({
							'eorId' : eorId
						});
						clientStore.load();
						me.loadEorEmployeeDeductionTabList();
						me.loadEorEmployeeDeductionNoteTabList();
						me.lookupReference('deductionTypeCombo').getStore().load();
					} else if (tabReference == "directDepositTab") {
						if (!me.isDDModified) {
							me.loadEorEmployeeDirectDepositTabList();
						}
						me.loadEorEmployeeDirectDepositNoteTabList();
					} else if (tabReference == "garnishmentsTab") {
						me.loadEorEmployeeGarnishmentTabList();
						me.loadEorEmployeeGarnishmentNoteTabList();
					} else if (tabReference == "stateW4Tab") {
						me.loadEorEmployeeStateW4TabList();
						me.loadEorEmployeeHeadTaxOptOutList();
					} else if (tabReference == "eorEmployeeTrustFundTab") {
						me.loadEorEmployeeTrustFundTabList();
						me.loadEorEmployeeMinorTrustFundNoteTabList();
					} else if (tabReference == "eorEmployeeClientsTab") {
						me.loadEorEmployeeClientTabList();
					} else if(tabReference == 'eorEmployeeEmergencyContactTab'){
						var eorEmployeeId2 = me.lookupReference('eorEmployeeId').getValue();
						me.loadEorEmployeeEmergencyContact(eorEmployeeId2);
					}
				}
			} else {
				if (me.lookupReference('txtEorEmployeeId').getValue() != '') {
					eorEmployeeTabPanel.setActiveTab(me.lookupReference('eorEmployeeData'), true);
					Helper.showMessage('Warning', "Changes will not be saved until all the required fields are completed", null, Ext.MessageBox.ALERT);
				}
			}
		}
	},

	eorEmployeeChangeOrNot : function() {
		var me = this;
		if (me.lookupReference('txtEorEmployeeId').getValue() != '') {
			return me.lookupReference('eorEmployeeDataForm').isValid();
		} else {
			return false;
		}
	},

	currentEorEmployeeDataList : function() {
		var me = this;
		var eorEmployeeDataList = me.lookupReference('eorEmployeeDataDetails').getValues();
		eorEmployeeDataList.eorEmployeeMasterId = parseInt(eorEmployeeDataList.eorEmployeeMasterId);
		eorEmployeeDataList.eorEmployeeId = parseInt(eorEmployeeDataList.eorEmployeeId);
		eorEmployeeDataList.ssn = me.lookupReference('txtEmployeeDataSSN').getValue();
		eorEmployeeDataList.lastName = me.lookupReference('txtLastName').getValue();
		eorEmployeeDataList.firstName = me.lookupReference('txtFirstName').getValue();
		eorEmployeeDataList.employeeStatus = me.lookupReference('cmbEmployeeStatus').getValue();
		eorEmployeeDataList.employeeTypeId = me.lookupReference('cmbEorDataEmployeeType').getValue();
		eorEmployeeDataList.eorHireDate = me.lookupReference('dtEorHireDate').getRawValue();
		eorEmployeeDataList.agentNum = me.lookupReference('nfAgentNumber').getValue();
		eorEmployeeDataList.agentName = me.lookupReference('nfAgentName').getValue();
		eorEmployeeDataList.termDate = me.lookupReference('dtTermDate').getRawValue();
		eorEmployeeDataList.alternateEmployeeID = me.lookupReference('txtAlternateID').getValue();
		eorEmployeeDataList.paystubNotificationOptIn = me.lookupReference('paystubNotification').getValue()? 1 : 0;
		eorEmployeeDataList.isPaperlessW2OptIn = me.lookupReference('isPaperlessW2').getValue()? 1 : 0;
		if (eorEmployeeDataList.employeeTypeId == 2) {
            eorEmployeeDataList.corpType = me.lookupReference('corpType').getValue();
        } else {
            eorEmployeeDataList.corpType = null;
        }
		if (eorEmployeeDataList.clientEmployeeAlternateID == "") {
			eorEmployeeDataList.clientEmployeeAlternateID = null;
		}
		if (eorEmployeeDataList.alternateEmployeeID == "") {
			eorEmployeeDataList.alternateEmployeeID = null;
		}
		if (eorEmployeeDataList.termDate == "") {
			eorEmployeeDataList.termDate = null;
		}
		if (eorEmployeeDataList.clientHireDate == "") {
			eorEmployeeDataList.clientHireDate = null;
		}
		if (eorEmployeeDataList.rehireDate == "") {
			eorEmployeeDataList.rehireDate = null;
		}
		if (eorEmployeeDataList.clientTermDate1 == "") {
			eorEmployeeDataList.clientTermDate1 = null;
		}
		if (eorEmployeeDataList.clientTermDate2 == "") {
			eorEmployeeDataList.clientTermDate2 = null;
		}
		if (eorEmployeeDataList.nraExpiryDate == "") {
			eorEmployeeDataList.nraExpiryDate = null;
		}
		if (eorEmployeeDataList.agentId == "") {
			eorEmployeeDataList.agentId = null;
		} else {
			eorEmployeeDataList.agentId = parseInt(eorEmployeeDataList.agentId);
		}
		if (eorEmployeeDataList.agentNum == "") {
			eorEmployeeDataList.agentNum = null;
		}
		if (eorEmployeeDataList.agentName == "") {
			eorEmployeeDataList.agentName = null;
		}
		if (eorEmployeeDataList.clientId == "") {
			eorEmployeeDataList.clientId = null;
		}
		if (eorEmployeeDataList.ethnicity == "") {
			eorEmployeeDataList.ethnicity = null;
		}
		if (eorEmployeeDataList.phone1 == "") {
			eorEmployeeDataList.phone1 = null;
		}
		if (eorEmployeeDataList.phone2 == "") {
			eorEmployeeDataList.phone2 = null;
		}
		if (eorEmployeeDataList.email == "") {
			eorEmployeeDataList.email = null;
		}
		if (eorEmployeeDataList.homeDepartment == "") {
			eorEmployeeDataList.homeDepartment = null;
		}
		if (eorEmployeeDataList.homeDivision == "") {
			eorEmployeeDataList.homeDivision = null;
		}
		if (eorEmployeeDataList.homeVenue == "") {
			eorEmployeeDataList.homeVenue = null;
		}
		if (eorEmployeeDataList.middleInitial == "") {
			eorEmployeeDataList.middleInitial = null;
		}
		if (eorEmployeeDataList.warningMessage == "") {
			eorEmployeeDataList.warningMessage = null;
		}
		if (eorEmployeeDataList.checkMemo == "") {
			eorEmployeeDataList.checkMemo = null;
		}
		if (eorEmployeeDataList.corpType == "") {
			eorEmployeeDataList.corpType = null;
		}
		if (eorEmployeeDataList.paystubNotificationOptIn == "") {
			eorEmployeeDataList.paystubNotificationOptIn = 0;
		}
		if (eorEmployeeDataList.isPaperlessW2OptIn == "") {
			eorEmployeeDataList.isPaperlessW2OptIn = 0;
		}
		delete eorEmployeeDataList.employeeUpdateCount;
		delete eorEmployeeDataList.eorEmployeeCorporationId;
		delete eorEmployeeDataList.updateCount;
		delete eorEmployeeDataList.isSsnVerified;
		delete eorEmployeeDataList.unlockSSN;
		delete eorEmployeeDataList.lockSSN;
		delete eorEmployeeDataList.isDirectDeposit;
		return eorEmployeeDataList;
	},
	
	currentEorEmployeeEmergencyContactList : function() {
		var me = this;
		var eorEmployeeEmergencyContactForm = me.lookupReference('eorEmployeeEmergencyContactForm').getValues();
		eorEmployeeEmergencyContactForm.eorEmployeeEmergencyContactId = parseInt(eorEmployeeEmergencyContactForm.eorEmployeeEmergencyContactId);
		
		delete eorEmployeeEmergencyContactForm.updateCount;
		return eorEmployeeEmergencyContactForm;
	},	

	isEorEmployeeModified : function(tab) {
		var me = this;
		if ((tab == 'eorEmployeeData' || tab == 'eorEmployeeCorporation')) {
			return true;
		}
		if (me.lookupReference('txtEorEmployeeId').getValue() != '') {
			// check whether permanent address is modified or not
			var validateMsg = "";
			var msgTitle = "";

			// check whether eor employee data is modified or not
			var eorEmployeeDataList = me.currentEorEmployeeDataList();
			if (me.prevEorEmployeeData != null) {
				if (!Ext.Object.equals(me.prevEorEmployeeData, eorEmployeeDataList)) {
					validateMsg = 'Changes have been made to the Eor Employee Data but not saved.<br/>';
					msgTitle = 'Eor Employee Data';
					me.showValidateMessage(validateMsg, msgTitle);
					return false;
				}
			}

			// check whether Permanent address is modified or not
			var permanentAddressList = me.lookupReference('eorEmployeeDataPRForm').getValues();
			if (me.prevPermanentAddress != null) {
				permanentAddressList.pEorEmployeeAddressId = parseInt(permanentAddressList.pEorEmployeeAddressId);
				if (permanentAddressList.pAddressLine1 == "") {
					permanentAddressList.pAddressLine1 = null;
				}
				if (permanentAddressList.pAddressLine2 == "") {
					permanentAddressList.pAddressLine2 = null;
				}
				if (permanentAddressList.pState == "") {
					permanentAddressList.pState = null;
				}
				if (permanentAddressList.pCountry == "") {
					permanentAddressList.pCountry = null;
				}
				if (!Ext.Object.equals(me.prevPermanentAddress, permanentAddressList)) {
					validateMsg = 'Changes have been made to the Permanent Address Data but not saved.<br/>';
					msgTitle = 'Permanent Address Data';
					me.showValidateMessage(validateMsg, msgTitle);
					return false;
				}
			}

			// check whether mailing address is modified or not
			var mailingAddressList = me.lookupReference('eorEmployeeDataMailingForm').getValues();
			if (me.prevMailingAddress != null) {
				mailingAddressList.mailingEorEmployeeAddressId = parseInt(mailingAddressList.mailingEorEmployeeAddressId);
				if (mailingAddressList.mailingAddressLine1 == "") {
					mailingAddressList.mailingAddressLine1 = null;
				}
				if (mailingAddressList.mailingAddressLine2 == "") {
					mailingAddressList.mailingAddressLine2 = null;
				}
				if (mailingAddressList.mailingState == "") {
					mailingAddressList.mailingState = null;
				}
				if (mailingAddressList.mailingCountry == "") {
					mailingAddressList.mailingCountry = null;
				}
				if (mailingAddressList && mailingAddressList.mailingEorEmployeeAddressId > 0 && !Ext.Object.equals(me.prevMailingAddress, mailingAddressList)) {
					validateMsg = 'Changes have been made to the Mailing Address Data but not saved.<br/>';
					msgTitle = 'Mailing Address Data';
					me.showValidateMessage(validateMsg, msgTitle);
					return false;
				}
			} else if (mailingAddressList.mailingAddressLine1 != "" || mailingAddressList.mailingCity != '' || mailingAddressList.mailingState != '' || mailingAddressList.mailingZip != '') {
				validateMsg = 'Changes have been made to the Mailing Address Data but not saved.<br/>';
				msgTitle = 'Mailing Address Data';
				me.showValidateMessage(validateMsg, msgTitle);
				return false;
			}

			// check whether w4 federal is modified or not
			var w4FedList = me.lookupReference('eorEmployeeDataFederalForm').getValues();
			w4FedList.w4FederalFilingStatus = me.lookupReference('cmbFilingStatus').getValue();
			w4FedList.w4FederalNumAllowances = me.lookupReference('nfNumAllowances').getValue();
			w4FedList.w4FederalExemptExpiry = me.lookupReference('dtExemptExpiry').getRawValue();
			w4FedList.w4FederalIsFwtExempt = me.lookupReference('cbFwtExempt').getValue() == true ? 1 : 0;
			w4FedList.w4FederalIsSuiResState = me.lookupReference('cbSuiResState').getValue() == true ? 1 : 0;
			w4FedList.w4FederalIsSpecifySuiState = me.lookupReference('cbSpecifySuiState').getValue() == true ? 1 : 0;
			w4FedList.w4FederalSuiState = me.lookupReference('cmbSuiState').getValue();
			w4FedList.w4FederalAdditionalWh = me.lookupReference('nfAdditionalWh').getValue();
			w4FedList.eorEmployeeW4FederalId = me.lookupReference('eorEmployeeW4FederalId').getValue();
			if (me.prevW4Federal != null && me.lookupReference('cmbEorDataEmployeeType').getValue() != 2) {
				if (w4FedList.eorEmployeeW4FederalId == null || w4FedList.eorEmployeeW4FederalId == '') {
					w4FedList.eorEmployeeW4FederalId = null;
				} else {
					w4FedList.eorEmployeeW4FederalId = parseInt(w4FedList.eorEmployeeW4FederalId);
				}
				if (w4FedList.w4FederalNumAllowances == null || Ext.isEmpty(w4FedList.w4FederalNumAllowances)) {
					w4FedList.w4FederalNumAllowances = null;
				} else {
					w4FedList.w4FederalNumAllowances = parseInt(w4FedList.w4FederalNumAllowances);
				}
				if (w4FedList.w4FederalExemptExpiry == "") {
					w4FedList.w4FederalExemptExpiry = null;
				}
				if (w4FedList.w4FederalSuiState == "") {
					w4FedList.w4FederalSuiState = null;
				}
				if (w4FedList.w4FederalFilingStatus == "") {
					w4FedList.w4FederalFilingStatus = null;
				}
				w4FedList.w4FederalAdditionalWh = Ext.util.Format.number(w4FedList.w4FederalAdditionalWh, '0.00');
				if (!Ext.Object.equals(me.prevW4Federal, w4FedList)) {
					validateMsg = 'Changes have been made to the W4 Federal Data but not saved.<br/>';
					msgTitle = 'W4 Federal Data';
					me.showValidateMessage(validateMsg, msgTitle);
					return false;
				}
			}
			
			// check whether Current W4 federal is modified or not			
			var currentW4FedList = me.lookupReference('eorEmployeeDataCurrentFederalForm').getValues();
			currentW4FedList.currentW4FederalFilingStatus = me.lookupReference('cmbCurrentFilingStatus').getValue();
			currentW4FedList.currentW4FederalExemptExpiry = me.lookupReference('dtCurrentExemptExpiry').getRawValue();
			currentW4FedList.currentW4FederalIsFwtExempt = me.lookupReference('cbCurrentFwtExempt').getValue() == true ? 1 : 0;
			currentW4FedList.currentW4FederalIsSuiResState = me.lookupReference('cbCurrentSuiResState').getValue() == true ? 1 : 0;
			currentW4FedList.currentW4FederalIsSpecifySuiState = me.lookupReference('cbCurrentSpecifySuiState').getValue() == true ? 1 : 0;
			currentW4FedList.currentW4FederalSuiState = me.lookupReference('cmbCurrentSuiState').getValue();
			currentW4FedList.currentW4FederalIsMultipleJobs = me.lookupReference('nfMultipleJobs').getValue() == true ? 1 : 0;
			currentW4FedList.currentW4FederalExtraWithholding = me.lookupReference('nfExtraWithholding').getValue();
			currentW4FedList.currentW4FederalDependentAmounts = me.lookupReference('nfCurrentDependentAmount').getValue();
			currentW4FedList.currentW4FederalOtherIncome = me.lookupReference('nfCurrentOtherIncome').getValue();
			currentW4FedList.currentW4FederalDeductions = me.lookupReference('nfCurrentDeductions').getValue();
			currentW4FedList.eorEmployeeCurrentW4FederalId = me.lookupReference('eorEmployeeCurrentW4FederalId').getValue();
			if (me.prevCurrentW4Federal != null && me.lookupReference('cmbEorDataEmployeeType').getValue() != 2) {
				if (currentW4FedList.eorEmployeeCurrentW4FederalId == null || currentW4FedList.eorEmployeeCurrentW4FederalId == '') {
					currentW4FedList.eorEmployeeCurrentW4FederalId = null;
				} else {
					currentW4FedList.eorEmployeeCurrentW4FederalId = parseInt(currentW4FedList.eorEmployeeCurrentW4FederalId);
				}
				if (currentW4FedList.currentW4FederalExemptExpiry == "") {
					currentW4FedList.currentW4FederalExemptExpiry = null;
				}
				if (currentW4FedList.currentW4FederalSuiState == "") {
					currentW4FedList.currentW4FederalSuiState = null;
				}
				if (currentW4FedList.currentW4FederalFilingStatus == "") {
					currentW4FedList.currentW4FederalFilingStatus = null;
				}
				currentW4FedList.currentW4FederalExtraWithholding = Ext.util.Format.number(currentW4FedList.currentW4FederalExtraWithholding, '0.00');
				currentW4FedList.currentW4FederalDependentAmounts = Ext.util.Format.number(currentW4FedList.currentW4FederalDependentAmounts, '0.00');
				currentW4FedList.currentW4FederalOtherIncome = Ext.util.Format.number(currentW4FedList.currentW4FederalOtherIncome, '0.00');
				currentW4FedList.currentW4FederalDeductions = Ext.util.Format.number(currentW4FedList.currentW4FederalDeductions, '0.00');
				if (!Ext.Object.equals(me.prevCurrentW4Federal, currentW4FedList)) {
					validateMsg = 'Changes have been made to the Current W4 Federal Data but not saved.<br/>';
					msgTitle = 'Current W4 Federal Data';
					me.showValidateMessage(validateMsg, msgTitle);
					return false;
				}
			}
			return true;
		} else {
			return true;
		}
	},

	showValidateMessage : function(validateMsg, msgTitle, tabpanel) {
		var me = this;
		validateMsg += "Press 'Yes' to save the data and move to the next tab.<br/>Press 'No' to return to the current tab and changes rolled back.<br/>Press 'Cancel' to simply return to the current tab.";
		Ext.Msg.show({
			title : '<b>' + msgTitle,
			msg : validateMsg,
			buttons : Ext.Msg.YESNOCANCEL,
			fn : function(btn) {
				if (btn === 'yes') {
					me.eorEMployeeSaveModifiedData();
				} else if (btn === 'no') {
					me.lookupReference('eorEmployeeTabPanel').setActiveTab(me.lookupReference('eorEmployeeData'), true);
					me.lookupReference('eorEmployeeDataForm').loadRecord(me.eorEmployeeDataDetail);
					me.lookupReference('tfClientEmployeeAlternateID').setValue('').disable();
				} else {
						me.lookupReference('eorEmployeeTabPanel').setActiveTab(me.lookupReference('eorEmployeeData'), true);
					}
					return;
			}
		});
	},

	isEorEmployeeDirectDepositChange : function(tab, currentTab) {
		var me = this;
		var isPaperlessCheckStub = me.lookupReference('isPaperlessCheckStubCb').getValue() ? 1 : 0;
		if (tab == 'directDepositTab') {
			return true;
		} else if (me.isDDModified || me.paperlessCheckStubs != isPaperlessCheckStub) {
			Helper.showMessage('Payment Alert', "Please save Direct Deposit information.", null, Ext.MessageBox.INFO);
			me.lookupReference('eorEmployeeTabPanel').setActiveTab(me.lookupReference('directDepositTab'), true);
			return false;
		} else if (me.lookupReference('directDepositTab') != undefined && currentTab.getReference() == 'directDepositTab') {
			if (me.getStore('eorEmployeeDirectDepositListTab').getCount() == 0 && me.lookupReference('isDirectDepositCb').getValue()) {
				var validateMsg = "Direct deposit is selected for this employee which requires at least one payment.<br/>Press 'Yes' to remove Direct deposit.<br/>Or<br/>Press 'No' to return to Direct Deposit to make a payment entry.";
				Ext.Msg.show({
					title : '<b>Direct Deposit Conflict',
					msg : validateMsg,
					buttons : Ext.Msg.YESNO,
					fn : function(btn) {
						if (btn === 'yes') {
							me.lookupReference('isDirectDepositCb').setValue(false);
							return true;
						} else if (btn === 'no') {
							me.lookupReference('eorEmployeeTabPanel').setActiveTab(me.lookupReference('directDepositTab'), true);
							me.lookupReference('isDirectDepositCb').setValue(true);
							return true;
						}
					}
				});
				return false;
			} else {
				return true;
			}
		} else {
			return true;
		}
	},

	onEorEmployeeDataRender : function(field) {
		var me = this;
		me.lookupReference('txtSSN').focus(false, 10);
		var stateStore = me.getStore('stateComboList');
		stateStore.filter('iso', 'US');
		var tbEorEmployeeTab = me.lookupReference('tbEorEmployeeTab');
		if (Ext.util.Format.date(new Date(), 'Y-m-d') >= '2020-01-01') {
			me.lookupReference('feldsetW4Federal').disable();
		}
		if (!Permission.isUserAuthorized('EorEmployee', null) && tbEorEmployeeTab) {
				tbEorEmployeeTab.hide();
				me.lookupReference('addEorEmployeeW4State').disable();
				me.lookupReference('deleteEorEmployeeW4State').disable();
				me.lookupReference('addEorEmployeeHeadTaxOptOut').disable();				
		}
		if (Permission.isUserAuthorized('EorEmployee_RO', null) && !Permission.isUserAuthorized('EorEmployeeNotePrivs_RW', null)) {
			me.lookupReference('addEorEmployeeDataNote').disable();
			me.lookupReference('deleteEorEmployeeDataNote').disable();
		}

		if (!Permission.isUserAuthorized('EorEmployeeW4SUI_Access', null)) {
			me.lookupReference('cbSuiResState').disable();
			me.lookupReference('cbSpecifySuiState').disable();
			me.lookupReference('cmbSuiState').disable();
			
			//Current W4 Federal
			me.lookupReference('cbCurrentSuiResState').disable();
			me.lookupReference('cbCurrentSpecifySuiState').disable();
			me.lookupReference('cmbCurrentSuiState').disable();
		}
		var rfLookIRSStatus = me.lookupReference('rfLookIRSStatus');
		if (!Permission.getIsMasterAdmin()) {
			if (!Permission.isUserAuthorized('EorEmployeeIRS_Status_LOCK', null) && !Permission.isUserAuthorized('EorEmployeeIRS_Status_UNLOCK', null)) {
				rfLookIRSStatus.disable();
			}
			if (Permission.isUserAuthorized('EorEmployeeIRS_Status_UNLOCK', null)) {
				rfLookIRSStatus.disable();
			}
		}
		if (!Permission.isUserAuthorized('EorEmployeeDeduction_RW', null) && !Permission.isUserAuthorized('EorEmployeeDeduction_RO', null)) {
			me.lookupReference('deductionsTab').tab.hide();
		}
		var addEorEmployeeDeduction = me.lookupReference('addEorEmployeeDeduction');
		if (!Permission.isUserAuthorized('EorEmployeeDeduction_RW', null) && addEorEmployeeDeduction) {
			addEorEmployeeDeduction.disable();
			me.lookupReference('deleteEorEmployeeDeduction').disable();
			me.lookupReference('addEorEmployeeDeductionNote').disable();
			me.lookupReference('deleteEorEmployeeDeductionNote').disable();
		}

		if (!Permission.isUserAuthorized('EorEmployeeGarnishment_RW', null) && !Permission.isUserAuthorized('EorEmployeeGarnishment_RO', null)) {
			me.lookupReference('garnishmentsTab').tab.hide();
		}
		var addEorEmployeeGarnishment = me.lookupReference('addEorEmployeeGarnishment');
		if (!Permission.isUserAuthorized('EorEmployeeGarnishment_RW', null) && addEorEmployeeGarnishment) {
			addEorEmployeeGarnishment.disable();
			me.lookupReference('deleteEorEmployeeGarnishment').disable();
			me.lookupReference('addEorEmployeeGarnishmentNote').disable();
			me.lookupReference('deleteEorEmployeeGarnishmentNote').disable();
		}

		if (!Permission.isUserAuthorized('EorEmployeePayment_RW', null) && !Permission.isUserAuthorized('EorEmployeePayment_RWOWNER', null) && !Permission.isUserAuthorized('EorEmployeePayment_RO', null)) {
			me.lookupReference('directDepositTab').tab.hide();
		}
		var addEorEmployeeDirectDeposit = me.lookupReference('addEorEmployeeDirectDeposit');
		if (!Permission.isUserAuthorized('EorEmployeePayment_RW', null) && !Permission.isUserAuthorized('EorEmployeePayment_RWOWNER', null) && addEorEmployeeDirectDeposit) {
			addEorEmployeeDirectDeposit.disable();
			me.lookupReference('deleteEorEmployeeDirectDeposit').disable();
			me.lookupReference('addEorEmployeeDirectDepositNote').disable();
			me.lookupReference('deleteEorEmployeeDirectDepositNote').disable();
		}
		var paystubNotification = me.lookupReference('paystubNotification');
		if (!Permission.isUserAuthorized('EorEmployeePaystubOptIn', null)) {
			paystubNotification.disable();
		}
		var isPaperlessW2 = me.lookupReference('isPaperlessW2');
		if (!Permission.isUserAuthorized('EorEmployeePaperlessW2OptIn_RW', null)) {
			isPaperlessW2.disable();
		}
		var eorEmployeeId = me.lookupReference('txtEorEmployeeId').getValue();
		if(eorEmployeeId == ""){
			me.lookupReference('addEorEmployeeDataNote').disable();
			me.lookupReference('clearEorEmployeeDataNote').disable();
			me.lookupReference('deleteEorEmployeeDataNote').disable();
		}
	},

	checkIsUserAuthorizedEorEmployeeData : function() {
		var me = this;
		if (!Permission.isUserAuthorized('EorEmployeeStatus_RW', null)) {
			me.lookupReference('cmbEmployeeStatus').disable();
		}
		if (!Permission.isUserAuthorized('EorEmployeeType_RW', null)) {
			me.lookupReference('cmbEorDataEmployeeType').disable();
		}
		if (!Permission.isUserAuthorized('EorEmployeeHireDate_RW', null)) {
			me.lookupReference('dtEorHireDate').disable();
		}
		var rfLookIRSStatus = me.lookupReference('rfLookIRSStatus');
		if (!Permission.getIsMasterAdmin()) {
			if (Permission.isUserAuthorized('EorEmployeeIRS_Status_LOCK', null)) {
				if (rfLookIRSStatus.getValue() == false && me.lookupReference('eorEmployeeId').getValue() != '') {
					rfLookIRSStatus.enable();
				}
			}
			if (Permission.isUserAuthorized('EorEmployeeIRS_Status_UNLOCK', null)) {
				if (rfLookIRSStatus.getValue() && me.lookupReference('eorEmployeeId').getValue() != '') {
					rfLookIRSStatus.enable();
				}
			}
			if (Permission.isUserAuthorized('EorEmployeeIRS_Status_LOCK', null) && Permission.isUserAuthorized('EorEmployeeIRS_Status_UNLOCK', null)) {
				rfLookIRSStatus.enable();
			}
		}
	},

	checkIsEmployeePaidOrNot : function(isEmployeePaid) {
		var me = this;
		var txtLastName = me.lookupReference('txtLastName');
		var txtFirstName = me.lookupReference('txtFirstName');
		var txtEorEmployeeSSN = me.lookupReference('txtEmployeeDataSSN');
		if (isEmployeePaid == 1 && !Permission.getIsMasterAdmin() && !Permission.isUserAuthorized('EorEmployeeAllowFirstLastNameSSNLock', null)) {
			txtLastName.disable();
			txtFirstName.disable();
			txtEorEmployeeSSN.disable();
		} else {
			txtLastName.enable();
			txtFirstName.enable();
			txtEorEmployeeSSN.enable();
		}
	},
	
	checkIsCorpEmployeePaidOrNot : function(isEmployeePaid) {
		var me = this;
		var txtEorCorpFEIN = me.lookupReference('txtEorCorpFEIN');
		var txtEorCorpName = me.lookupReference('txtEorCorpName');
		if (isEmployeePaid == 1 && !Permission.getIsMasterAdmin() && !Permission.isUserAuthorized('EorEmployee_Allow_Federal_CorpName', null)) {
			txtEorCorpFEIN.disable();
			txtEorCorpName.disable();
		} else {
			txtEorCorpFEIN.enable();
			txtEorCorpName.enable();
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
		} else if (empSearch == 'SSN4LastName') {
			txtSSN.hide();
			txtEmployee.show();
			txtEmployee1.show();
			txtEmployee.reset();
			txtEmployee1.reset();
		} else if (empSearch == 'Names') {
			txtSSN.hide();
			txtEmployee.show();
			txtEmployee1.show();
			txtEmployee.reset();
			txtEmployee1.reset();
		} else if (empSearch == 'Phone' || empSearch == 'Corp' || empSearch == 'CorpFedId' || empSearch == 'ETCEmployeeID' || empSearch == 'clientEmployeeAlternateID') {
			txtSSN.hide();
			txtEmployee.show();
			txtEmployee1.hide();
			txtEmployee.reset();
		}
		if(empSearch == 'clientEmployeeAlternateID' && (Helper.getClientId() == null || Helper.getClientId() == '' || Helper.getClientId() == undefined || Helper.getClientId() == 0)) {
			Helper.showMessage('Info', "Please select a client on the header to search by Alternate ID.", null, Ext.MessageBox.INFO);
			return false;
		}
	},

	onEnterKeyPressed : function(field, e) {
		var me = this;
		if (e.getKey() == e.ENTER) {
			me.loadEorEmployeeList();
		}
	},

	loadEorEmployeeList : function() {
		try {
			var me = this;
			me.clearFormData(me, false);
			var eorId = Helper.getEorId();
			var clientId = Helper.getClientId();
			var employeeSearchCombo = me.lookupReference('empSearchCombo');
			var searchType = employeeSearchCombo.getValue();
			var txtEmployee = me.lookupReference('txtEmployee');
			var txtEmployee1 = me.lookupReference('txtEmployee1');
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
			if(searchType == 'clientEmployeeAlternateID' && (Helper.getClientId() == null || Helper.getClientId() == '' || Helper.getClientId() == undefined || Helper.getClientId() == 0)) {
				Helper.showMessage('Info', "Please select a client on the header to search by Alternate ID.", null, Ext.MessageBox.INFO);
				return false;
			}
			if(searchType == 'clientEmployeeAlternateID') {
				var clientEmployeeAlternateID = txtEmployee.getValue();
				if(clientEmployeeAlternateID == null || clientEmployeeAlternateID.trim() == '') {
					Helper.showMessage('Info', "A valid Alternate ID is required.", null, Ext.MessageBox.INFO);
					return false;
				}
			}
			if (searchType == "SSN") {
				var ssnField = me.lookupReference('txtSSN');
				var ssn = ssnField.getValue();
				ssn = ssn.replace(/-/g, "");
				var regExp = /^\d{9}$/;
				if (!regExp.test(ssn)) {
					Helper.showMessage('Invalid Search', "Search must be a valid SSN with 9 digits.", null, Ext.MessageBox.INFO);
					return;
				}
				params.searchBy = ssn;
				ssnField.focus();
				me.getEorEmployeeList(params);
			} else if (searchType == "ETCEmployeeID") {
				var alternateEmployeeID = txtEmployee.getValue();
				params.searchBy = alternateEmployeeID;
				me.getEorEmployeeList(params);
            } else if (searchType == "clientEmployeeAlternateID") {
				var clientEmployeeAlternateID = txtEmployee.getValue();
				params.searchBy = clientEmployeeAlternateID;
				me.getEorEmployeeList(params);
			} else if (searchType == "SSN4LastName") {
				var ssn = txtEmployee.getValue();
				var lastName = txtEmployee1.getValue();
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
				var phone = txtEmployee.getValue();
				params.searchBy = phone;
				me.getEorEmployeeList(params);
			} else if (searchType == "Corp") {
				var corporation = txtEmployee.getValue();
				params.searchBy = corporation;
				me.getEorEmployeeList(params);
			} else if (searchType == "CorpFedId") {
				var corporationFedId = txtEmployee.getValue();
				params.searchBy = corporationFedId;
				me.getEorEmployeeList(params);
			} else {
				var lastName = txtEmployee.getValue();
				var firstName = txtEmployee1.getValue();
				lastName = lastName.replace(/'/g, "''");
				firstName = firstName.replace(/'/g, "''");
				params.searchBy = lastName + '#' + firstName;
				me.getEorEmployeeList(params);
			}
		} catch (e) {
			Ext.log.error(this.$className + ': Unhandled Exception: ', e.description || e.message);
			throw e;
		}
	},

	getEorEmployeeList : function(params) {
		try {
			var me = this;
			var txtEorEmployeeId = me.lookupReference('txtEorEmployeeId');
			if (txtEorEmployeeId.getValue() != '') {
				txtEorEmployeeId.setValue();
				me.lookupReference('dspCurrentEmployee').setValue();
				me.lookupReference('dspCurrentCorporation').setValue();
				me.lookupReference('eorEmployeeDataForm').reset();
				me.getStore('eorEmployeeDataNoteList').removeAll();
				me.lookupReference('eorEmployeeTabPanel').setActiveTab(me.lookupReference('eorEmployeeData'), true);
			}
			var eorEmployeeSearchWindow = Ext.create('CapsPay.view.common.eoremployeesearch.EorEmployeeSearch');
			var eorEmployeeSearchViewController = eorEmployeeSearchWindow.getController();
			eorEmployeeSearchViewController.parentViewController = me;
			Helper.showProgressWin('Loading...', 'Please wait...');
			var employeeSearchCombo = me.lookupReference('empSearchCombo');
			var searchType = employeeSearchCombo.getValue();
			eorEmployeeSearchViewController.lookupReference('empSearchCombo').setValue(params.searchType);
			if (params.searchType == "SSN") {
				eorEmployeeSearchViewController.lookupReference('txtSSN').setValue(params.searchBy);
			}
			var eorEmployeeSearchStore = eorEmployeeSearchViewController.getStore('eorEmpolyeeSearchList');
			eorEmployeeSearchStore.getProxy().setExtraParams(params);
			eorEmployeeSearchStore.load(function(records, operation, success) {
				if (success) {
					var txtSSN = me.lookupReference('txtSSN');
					var txtEmployee = me.lookupReference('txtEmployee');
					var txtEmployee1 = me.lookupReference('txtEmployee1');
					Ext.MessageBox.hide();
					var selectedRecord = eorEmployeeSearchStore.getAt(0);
					var ssn = txtSSN.getValue();
					for(var i=0; i<eorEmployeeSearchStore.getCount(); i++) {
						if(eorEmployeeSearchStore.getAt(i).get('clientEmployeeAlternateID') == null || eorEmployeeSearchStore.getAt(i).get('clientEmployeeAlternateID') == 0) {
							var index = eorEmployeeSearchStore.findBy(function (record, id) {
								return record.get('eorEmployeeId') == eorEmployeeSearchStore.getAt(i).get('eorEmployeeId');
							});
							if (index >= 0) {
								eorEmployeeSearchStore.getAt(index).data.clientEmployeeAlternateID = '';
								eorEmployeeSearchStore.getAt(index).commit();
							}
						}
					}
					ssn = ssn.replace(/-/g, "");
					if (eorEmployeeSearchStore.getCount() == 0) {
						eorEmployeeSearchWindow.destroy();
						if (searchType == "SSN") {
							Helper.showMessage('No Employee', 'No Employee with this SSN ' + txtSSN.getValue() + '.', null, Ext.MessageBox.ERROR);
						} else if (searchType == "ETCEmployeeID") {
							Helper.showMessage('No Employee', 'No Employee with this ETC Alternate Employee ID ' + txtEmployee.getValue() + '.', null, Ext.MessageBox.ERROR);
						} else if (searchType == "SSN4LastName") {
							Helper.showMessage('No Employee', 'No Employee with this SSN ' + txtEmployee.getValue() + ' and Last Name with ' + txtEmployee1.getValue() + '.', null, Ext.MessageBox.ERROR);
						} else if (searchType == "Names") {
							Helper.showMessage('No Employee', 'No Employee with this Last Name ' + txtEmployee.getValue() + ', First Name with ' + txtEmployee1.getValue() + '.', null, Ext.MessageBox.ERROR);
						} else if (searchType == "Phone") {
							Helper.showMessage('No Employee', 'No Employee with phone1 like ' + txtEmployee.getValue() + '.', null, Ext.MessageBox.ERROR);
						} else if (searchType == "Corp") {
							Helper.showMessage('No Employee', 'No Employee with Corp Name like ' + txtEmployee.getValue() + '.', null, Ext.MessageBox.ERROR);
						} else if (searchType == "CorpFedId") {
							Helper.showMessage('No Employee', 'No Employee with Fed Id like ' + txtEmployee.getValue() + '.', null, Ext.MessageBox.ERROR);
						}else if (searchType == "clientEmployeeAlternateID") {
							Helper.showMessage('No Employee', 'No Employee with Client Employee Alternate ID like ' + txtEmployee.getValue() + '.', null, Ext.MessageBox.ERROR);
						}
					} else if (eorEmployeeSearchStore.getCount() == 1) {
						if (searchType == 'SSN' && selectedRecord.get('ssn') != ssn) {
							eorEmployeeSearchViewController.lookupReference('eorEmployeeSearchGrid').setTitle('No exact match on the SSN. The results below match on 7 or 8 digits');
							eorEmployeeSearchViewController.lookupReference('txtSSN').setValue(ssn);
						} else {
							var currentEmployee = selectedRecord.get('lastName') + ', ' + selectedRecord.get('firstName') + ' : ' + selectedRecord.get('ssn').substring(0, 3) + '-' + selectedRecord.get('ssn').substring(3, 5) + '-' + selectedRecord.get('ssn').substring(5, 9);
							txtSSN.setValue('');
							me.lookupReference('txtEorEmployeeId').setValue(selectedRecord.get('eorEmployeeId'));
							me.lookupReference('dspCurrentEmployee').setValue(currentEmployee);
							if (selectedRecord.get('employeeTypeId') != null && selectedRecord.get('employeeTypeId') == 2) {
								var currentCorporation = selectedRecord.get('corporationName') + ' : ' + selectedRecord.get('fedId');
								me.lookupReference('dspCurrentCorporation').setValue(currentCorporation);
							} else {
								me.lookupReference('dspCurrentCorporation').setValue('');
							}
							// close the window
							me.loadEorEmployeeData(selectedRecord);
							me.loadEorEmployeeDataNoteTabList(selectedRecord);
							txtSSN.focus(false, 10);
						}
					} else {
						if (params.searchType == "SSN4LastName") {
							eorEmployeeSearchViewController.lookupReference('txtEmployee').setValue(txtEmployee.getValue());
							eorEmployeeSearchViewController.lookupReference('txtEmployee1').setValue(txtEmployee1.getValue());
						} else if (params.searchType == "EmployeeId" || params.searchType == "Phone" || params.searchType == "Corp" || params.searchType == "CorpFedId" || params.searchType == "ETCEmployeeID" || params.searchType == "clientEmployeeAlternateID") {
							eorEmployeeSearchViewController.lookupReference('txtEmployee').setValue(params.searchBy);
						} else if (params.searchType == 'SSN' && selectedRecord.get('ssn') != ssn) {
							eorEmployeeSearchViewController.lookupReference('eorEmployeeSearchGrid').setTitle('No exact match on the SSN. The results below match on 7 or 8 digits');
							eorEmployeeSearchViewController.lookupReference('txtSSN').setValue(ssn);
						} else {
							eorEmployeeSearchViewController.lookupReference('txtEmployee').setValue(txtEmployee.getValue());
							eorEmployeeSearchViewController.lookupReference('txtEmployee1').setValue(txtEmployee1.getValue());
						}
					}
				}
			});
			me.lookupReference('empSearchCombo').setValue('SSN');
		} catch (e) {
			Ext.log.error(this.$className + ': Unhandled Exception: ', e.description || e.message);
			throw e;
		}
	},

	onReloadEmployeeBtnClick : function() {
		var me = this;
		me.lookupReference('stateW4Cmb').reset();
		me.loadEorEmployeeData();
		me.loadEorEmployeeDataNoteTabList();
	},

	clearAllEorEmployeeInfo : function() {
		var me = this;
		// Reset Granshinment info
		if (!me.lookupReference('garnishmentsTab').tab.isHidden()) {
			me.onClearEorEmployeeGarnishmentBtnClick();
			me.onClearEorEmployeeGarnishmentNoteBtnClick();
		}
		// Reset Deduction info
		if (!me.lookupReference('deductionsTab').tab.isHidden()) {
			me.onClearEorEmployeeDeductionBtnClick();
			me.onClearEorEmployeeDeductionNoteBtnClick();
		}
		// Reset Direct Desopit info
		var isDirectDepositCb = me.lookupReference('isDirectDepositCb');
		if (isDirectDepositCb) {
			isDirectDepositCb.setValue(0);
		}
		me.isDDModified = false;

		if (!me.lookupReference('directDepositTab').tab.isHidden()) {
			me.onClearEorEmployeeDirectDepositBtnClick();
			me.onClearEorEmployeeDirectDepositNoteBtnClick();
		}
		// Reset Minor Trust Fund info
		if (!me.lookupReference('eorEmployeeTrustFundTab').tab.isHidden()) {
			me.onClearEorEmployeeMinorTrustFundBtnClick();
			me.onClearEorEmployeeMinorTrustFundNoteBtnClick();
		}
		me.lookupReference('eorEmployeeTabPanel').setActiveTab(me.lookupReference('eorEmployeeData'), true);
		me.getStore('EmergencyContactstateComboList').filter('iso', '');
		//reset eor employee font color
		me.lookupReference('eorEmployeeDataForm').getEl().setCls('');
	},

	onEorEmployeeDeleteBtnClick : function() {
		var me = this;
		var paramsObject = {
			eorEmployeeId : me.lookupReference('eorEmployeeId').getValue(),
			updateCount : me.lookupReference('txtUpdateCount').getValue(),
			updateUser : Helper.getLoginUserId()
		};
		Ext.Msg.show({
			title : 'Confirm',
			msg : 'Are you sure you want to delete this Employee?',
			buttons : Ext.Msg.YESNO,
			icon : Ext.Msg.QUESTION,
			fn : function(btn) {
				if (btn === 'yes') {
					me.sendAjaxRequestEmployeeDelete('eorEmployeeController/deleteEorEmployeeData', paramsObject);
				} else {
					return;
				}
			}
		});
	},
	sendAjaxRequestEmployeeDelete : function(serviceUrl, paramsObject) {
		var me = this;
		Helper.showProgressWin('Loading...', 'Please wait...');
		Ext.Ajax.request({
			url : serviceUrl,
			timeout : 360000,
			method : 'POST',
			params : paramsObject,
			success : function(response) {
				try {
					var result = Ext.decode(response.responseText);
					Ext.MessageBox.hide();
					if (result.hasExistingTimeCards) {
						Ext.Msg.show({
							title : 'ALERT',
							msg : 'This Eor Employee has existing timecards and cannot be deleted!',
							icon : Ext.Msg.INFO,
							buttons : Ext.Msg.OK
						});
					} else if (result.deleted) {
						Ext.Msg.show({
							title : 'ALERT',
							msg : 'Eor Employee successfully deleted',
							icon : Ext.Msg.INFO,
							buttons : Ext.Msg.OK
						});
						me.clearEorEmployeeAfterDelete();
					}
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

	clearEorEmployeeAfterDelete : function() {
		var me = this;
		me.lookupReference('eorEmployeeHeaderForm').reset();
		me.lookupReference('eorEmployeeDataForm').reset();
		me.lookupReference('eorEmployeeEmergencyContactForm').reset();
		//reset eor employee font color
		me.lookupReference('eorEmployeeDataForm').getEl().setCls('');
		me.lookupReference('mailingAddressPanel').collapse();
		me.clearUnlockSSN();
		me.lookupReference('txtLastName').enable();
		me.lookupReference('txtFirstName').enable();
		me.lookupReference('txtAlternateID').enable();
		me.lookupReference('tfClientEmployeeAlternateID').disable();
		me.prevMailingAddress = null;
		me.prevPermanentAddress = null;
		me.prevW4Federal = null;
		me.prevCurrentW4Federal = null;
		me.eorEmployeeDataDetail = null;
		me.prevLOIData = null;
		me.isDDModified = false;
		me.lookupReference('onReloadEmployeeBtn').setDisabled(true);
		me.lookupReference('tbDeleteBtn').setDisabled(true);
		me.getStore('eorEmployeeDataNoteList').removeAll();
		me.lookupReference('stateW4Cmb').reset();

		if (Permission.isUserAuthorized('EorEmployeeGarnishment_RW', null) || Permission.isUserAuthorized('EorEmployeeGarnishment_RO', null)) {
			me.lookupReference('eorEmployeeGarnishmentsForm').reset();
			me.onClearEorEmployeeGarnishmentBtnClick();
		}
		me.lookupReference('eorEmployeeDeductionForm').reset();
		me.lookupReference('eorEmployeeDirectDepositForm').reset();
		me.getStore('eorEmployeeClientListTab').removeAll();
		me.lookupReference('cmbEmployeeStatus').enable();
		me.lookupReference('cmbEorDataEmployeeType').enable();
		me.lookupReference('dtEorHireDate').enable();

		var eorEmployeeCorporation = me.lookupReference('eorEmployeeCorporation');
		var eorEmployeeTabPanel = me.lookupReference('eorEmployeeTabPanel');
		if (eorEmployeeCorporation != undefined) {
			me.lookupReference('eorEmployeeCorporationForm').reset();
			eorEmployeeTabPanel.remove(eorEmployeeCorporation, true);
		}
		if (me.lookupReference('eorEmployeeTrustFundTab') != undefined) {
			me.lookupReference('eorEmployeeTrustFundForm').reset();
			me.lookupReference('eorEmployeeTrustFundTab').tab.hide();
		}
		eorEmployeeTabPanel.setActiveTab(me.lookupReference('eorEmployeeData'), true);
		me.lookupReference('txtSSN').focus();
		me.getStore('stateComboList').filter('iso', 'US');
		me.getStore('stateComboMailingList').filter('iso', 'US');
		me.getStore('EmergencyContactstateComboList').filter('iso', '');
	},

	loadEorEmployeeData : function(selectedRecord) {
		var me = this;
		var eorId = Helper.getEorId();
		var eorEmployeeClientRehireStore = me.getStore('eorEmployeeClientRehireComboList');
		var txtEorEmployeeId = me.lookupReference('txtEorEmployeeId');
		eorEmployeeClientRehireStore.getProxy().setExtraParams({
			'eorId' : eorId,
			'eorEmployeeId' : txtEorEmployeeId.getValue(),
			'clientId' : 0
		});
		eorEmployeeClientRehireStore.load();
		var paramsObject = {
			eorId : eorId,
			eorEmployeeId : txtEorEmployeeId.getValue()
		};
		me.sendAjaxRequestForEorEmployeeData('eorEmployeeController/getEorEmployeeDataDetails', paramsObject);
	},

	sendAjaxRequestForEorEmployeeData : function(serviceUrl, paramsObject) {
		var me = this;
		Helper.showProgressWin('Loading...', 'Please wait...');
		Ext.Ajax.request({
			url : serviceUrl,
			timeout : 360000,
			method : 'GET',
			params : paramsObject,
			success : function(response) {
				try {
					var employeeSearchView = Ext.ComponentQuery.query('eorEmployeeSearchWindow')[0];
					if (employeeSearchView != undefined) {
						employeeSearchView.destroy();
					}
					var result = Ext.decode(response.responseText);
					if (result[0].termDate != null) {
						result[0].termDate = result[0].termDate.substring(0, 10);
					}
					result[0].updateDatetime = Ext.util.Format.date(new Date(result[0].updateDatetime), Helper.getDefaultDateTimeFormat());
					if(result[0].pUpdateDatetime != null){
						result[0].pUpdateDatetime = Ext.util.Format.date(new Date(result[0].pUpdateDatetime), Helper.getDefaultDateTimeFormat());
					}					
					if(result[0].loiUpdateDatetime!=null && result[0].loiUpdateDatetime!=""){
						result[0].loiUpdateDatetime = Ext.util.Format.date(new Date(result[0].loiUpdateDatetime), Helper.getDefaultDateTimeFormat());
					}					
					if (result[0].mailingUpdateDatetime != null) {
						result[0].mailingUpdateDatetime = Ext.util.Format.date(new Date(result[0].mailingUpdateDatetime), Helper.getDefaultDateTimeFormat());
					}
					if (result[0].w4FederalUpdateDatetime != null) {
						result[0].w4FederalUpdateDatetime = Ext.util.Format.date(new Date(result[0].w4FederalUpdateDatetime), Helper.getDefaultDateTimeFormat());
					}
					if (result[0].currentW4FederalUpdateDatetime != null) {
						result[0].currentW4FederalUpdateDatetime = Ext.util.Format.date(new Date(result[0].currentW4FederalUpdateDatetime), Helper.getDefaultDateTimeFormat());
					}
					var eorEmployeeDataRecord = Ext.create('CapsPay.model.eor.EorEmployeeData', {});
					Ext.apply(eorEmployeeDataRecord.data, result[0]);
					var eorEmployeeDataForm = me.lookupReference('eorEmployeeDataForm');
					eorEmployeeDataForm.reset();
					me.lookupReference('eorEmployeeDataNoteForm').reset();
					me.lookupReference('eorEmployeeEmergencyContactForm').reset();
					me.clearAllEorEmployeeInfo();
					me.lookupReference('tfClientEmployeeAlternateID').disable();
					if (eorEmployeeDataRecord.get('employeeStatus') == 'D' || eorEmployeeDataRecord.get('employeeStatus') == 'P') {
						eorEmployeeDataForm.getEl().setCls('updateEOREmployeeFontColor');
					}
					me.eorEmployeeDataDetail = eorEmployeeDataRecord;
					var stateStore = me.getStore('stateComboList');
					var txtAlternateID = me.lookupReference('txtAlternateID');
					var mailingCountry = me.lookupReference('mailingCountry');
					var mailingAddressPanel = me.lookupReference('mailingAddressPanel');
					stateStore.filter('iso', eorEmployeeDataRecord.get('pCountry'));
					if (eorEmployeeDataRecord.get('mailingCountry') != null || eorEmployeeDataRecord.get('mailingCountry') != "") {
						var stateMailingStore = me.getStore('stateComboMailingList');
						stateMailingStore.filter('iso', eorEmployeeDataRecord.get('mailingCountry'));
					}
					eorEmployeeDataForm.loadRecord(eorEmployeeDataRecord);
					me.lookupReference('tfClientEmployeeAlternateID').setValue('');
					if (eorEmployeeDataRecord.get('alternateEmployeeID') == null || eorEmployeeDataRecord.get('alternateEmployeeID') == "") {
						txtAlternateID.setDisabled(false);
					} else if (!Permission.getIsMasterAdmin()) {
						txtAlternateID.setDisabled(true);
					}
					if (eorEmployeeDataRecord.get('mailingCountry') == null || eorEmployeeDataRecord.get('mailingCountry') == "") {
						mailingCountry.setValue('US');
						var stateMailingStore = me.getStore('stateComboMailingList');
						stateMailingStore.filter('iso', 'US');
					}
					if (eorEmployeeDataRecord.get('mailingEorEmployeeAddressId') != null) {
						mailingAddressPanel.expand();
					} else {
						mailingAddressPanel.collapse();
					}
					Ext.MessageBox.hide();
					me.loadEorEmployeeDirectDepositTabList();
					me.setEorEmployeeData(eorEmployeeDataRecord.data);
					me.lookupReference('unlockSSN').setValue(0);
					me.lookupReference('lockSSN').setValue(0);
					me.unlockSSNVerified(eorEmployeeDataRecord.get('isSsnVerified'));
                    me.isPaidEmployee = eorEmployeeDataRecord.get('isEmployeePaid');
					if (eorEmployeeDataRecord.get('eorEmployeeCorporationId') != null && eorEmployeeDataRecord.get('employeeTypeId') == 2) {
						me.loadEorEmployeeCorporation(eorEmployeeDataRecord.get('eorEmployeeCorporationId'));
					} else {
						me.lookupReference('dspCurrentCorporation').setValue('');
					}

					var currentEmployee = eorEmployeeDataRecord.get('lastName') + ', ' + eorEmployeeDataRecord.get('firstName') + ' : ' + eorEmployeeDataRecord.get('ssn').substring(0, 3) + '-' + eorEmployeeDataRecord.get('ssn').substring(3, 5) + '-'
							+ eorEmployeeDataRecord.get('ssn').substring(5, 9);
					me.lookupReference('dspCurrentEmployee').setValue(currentEmployee);
					me.lookupReference('onReloadEmployeeBtn').setDisabled(false);
					me.lookupReference('tbDeleteBtn').setDisabled(false);
					me.checkIsUserAuthorizedEorEmployeeData();
					me.checkIsEmployeePaidOrNot(eorEmployeeDataRecord.get('isEmployeePaid'));
					var isDirectDepositCb = me.lookupReference('isDirectDepositCb');
					if (isDirectDepositCb) {
						isDirectDepositCb.setValue(eorEmployeeDataRecord.get('isDirectDeposit'));
					}
					if(eorEmployeeDataRecord.data.eorEmployeeId > 0){
                        if(Permission.isUserAuthorized('EorEmployeeNotePrivs_RW', null)|| Permission.isUserAuthorized('EorEmployee', null)){
                            me.lookupReference('addEorEmployeeDataNote').enable();
                            me.lookupReference('clearEorEmployeeDataNote').enable();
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
					//Ext.Msg.alert('Whoops', 'Something wrong happened!');
				}
			}
		});
	},

	setEorEmployeeData : function(record) {
		var me = this;
		me.prevPermanentAddress = {
			pEorEmployeeAddressId : record.pEorEmployeeAddressId,
			pAddressLine1 : record.pAddressLine1,
			pAddressLine2 : record.pAddressLine2,
			pCity : record.pCity,
			pState : (me.lookupReference('pCountry').getValue() != 'US' && me.lookupReference('stateCombo').getValue() == null) ? null : record.pState,
			pCountry : record.pCountry,
			pZip : record.pZip
		};
		if (record.mailingEorEmployeeAddressId != null) {
			me.prevMailingAddress = {
				mailingEorEmployeeAddressId : record.mailingEorEmployeeAddressId,
				mailingAddressLine1 : record.mailingAddressLine1,
				mailingAddressLine2 : record.mailingAddressLine2,
				mailingCity : record.mailingCity,
				mailingState : record.mailingState,
				mailingCountry : record.mailingCountry,
				mailingZip : record.mailingZip,
				mailingIsMailingActive : record.mailingIsMailingActive
			};
		}
		if (record.employeeTypeId != 2) {
			record.w4FederalAdditionalWh = Ext.util.Format.number(record.w4FederalAdditionalWh, '0.00');
			me.prevW4Federal = {
				eorEmployeeW4FederalId : record.eorEmployeeW4FederalId,
				w4FederalFilingStatus : record.w4FederalFilingStatus,
				w4FederalNumAllowances : record.w4FederalNumAllowances,
				w4FederalAdditionalWh : record.w4FederalAdditionalWh,
				w4FederalIsFwtExempt : record.w4FederalIsFwtExempt,
				w4FederalExemptExpiry : record.w4FederalExemptExpiry,
				w4FederalIsSuiResState : record.w4FederalIsSuiResState,
				w4FederalIsSpecifySuiState : record.w4FederalIsSpecifySuiState,
				w4FederalSuiState : record.w4FederalSuiState
			};
			
			//Current W4 Federal
			record.currentW4FederalExtraWithholding = Ext.util.Format.number(record.currentW4FederalExtraWithholding, '0.00');
			record.currentW4FederalDependentAmounts = Ext.util.Format.number(record.currentW4FederalDependentAmounts, '0.00');
			record.currentW4FederalOtherIncome = Ext.util.Format.number(record.currentW4FederalOtherIncome, '0.00');
			record.currentW4FederalDeductions = Ext.util.Format.number(record.currentW4FederalDeductions, '0.00');
			me.prevCurrentW4Federal = {
				eorEmployeeCurrentW4FederalId : record.eorEmployeeCurrentW4FederalId,
				currentW4FederalFilingStatus : record.currentW4FederalFilingStatus,
				currentW4FederalExtraWithholding : record.currentW4FederalExtraWithholding,
				currentW4FederalIsFwtExempt : record.currentW4FederalIsFwtExempt,
				currentW4FederalExemptExpiry : record.currentW4FederalExemptExpiry,
				currentW4FederalIsSuiResState : record.currentW4FederalIsSuiResState,
				currentW4FederalIsSpecifySuiState : record.currentW4FederalIsSpecifySuiState,
				currentW4FederalSuiState : record.currentW4FederalSuiState,
				currentW4FederalIsMultipleJobs : record.currentW4FederalIsMultipleJobs,
				currentW4FederalDependentAmounts : record.currentW4FederalDependentAmounts,
				currentW4FederalOtherIncome : record.currentW4FederalOtherIncome,
				currentW4FederalDeductions : record.currentW4FederalDeductions
			};
		}
		me.prevIrsStatusLock = record.currentW4FederalIsIrsStatusLock;

		me.prevEorEmployeeData = {
			eorEmployeeMasterId : record.eorEmployeeMasterId,
			eorEmployeeId : record.eorEmployeeId,
			ssn : record.ssn,
			lastName : record.lastName,
			firstName : record.firstName,
			alternateEmployeeID : record.alternateEmployeeID == "" ? null : record.alternateEmployeeID,
			gender : record.gender,
			birthDate : record.birthDate,
			email : record.email,
			isPayToAgent : record.isPayToAgent,
			agentId : record.agentId,
			agentNum : record.agentNum,
			agentName : record.agentName,
			payFrequency : record.payFrequency,
			homeVenue : record.homeVenue,
			clientId : record.clientId,
			employeeStatus : record.employeeStatus,
			citizenStatus : record.citizenStatus,
			eorHireDate : record.eorHireDate,
			phone1 : record.phone1,
			phone2 : record.phone2,
			isExpenseOnSepCheck : record.isExpenseOnSepCheck,
			homeDivision : record.homeDivision,
			clientHireDate : record.clientHireDate,
			termDate : record.termDate, // optional
			middleInitial : record.middleInitial,
			employeeTypeId : record.employeeTypeId,
			nraExpiryDate : record.nraExpiryDate, // optional
			ethnicity : record.ethnicity,
			warningMessage : record.warningMessage,
			checkMemo : record.checkMemo,
			homeDepartment : record.homeDepartment,
			rehireDate : record.rehireDate,
			clientTermDate1 : record.clientTermDate1,
			clientTermDate2 : record.clientTermDate2,
			isCompletedI9Received : record.isCompletedI9Received,
			isNonBinary: record.isNonBinary,
			paystubNotificationOptIn : record.paystubNotificationOptIn,
			isPaperlessW2OptIn : record.isPaperlessW2OptIn,
			corpType : record.corpType == "" ? null : record.corpType
		};
		//LOI Fields
		me.prevLOIData = {
			isLOIReceived : record.isLOIReceived,
			isLOIReceivedDate : record.isLOIReceivedDate,
			isLOIExpiryDate : record.isLOIExpiryDate,
		};
	},

	unlockSSNVerified : function(isSsnVerified) {
		var me = this;
		var txtEmployeeDataSSN = me.lookupReference('txtEmployeeDataSSN');
		var txtLastName = me.lookupReference('txtLastName');
		var cmbGender = me.lookupReference('cmbGender');
		var txtFirstName = me.lookupReference('txtFirstName');
		var dspEmployeeDataSSN = me.lookupReference('dspEmployeeDataSSN');
		var dspLastName = me.lookupReference('dspLastName');
		var dspGender = me.lookupReference('dspGender');
		var dspFirstName = me.lookupReference('dspFirstName');
		var unlockSSN = me.lookupReference('unlockSSN');
		var lockSSN = me.lookupReference('lockSSN');
		if (isSsnVerified == 1) {
			txtEmployeeDataSSN.hide();
			txtLastName.hide();
			cmbGender.hide();
			txtFirstName.hide();

			dspEmployeeDataSSN.show();
			dspLastName.show();
			dspGender.show();
			dspFirstName.show();
			dspEmployeeDataSSN.setValue(txtEmployeeDataSSN.getValue());
			dspLastName.setValue(txtLastName.getValue());
			dspGender.setValue(cmbGender.getRawValue());
			dspFirstName.setValue(txtFirstName.getValue());

			unlockSSN.show();
			lockSSN.hide();
		} else {
			txtEmployeeDataSSN.show();
			txtLastName.show();
			cmbGender.show();
			txtFirstName.show();

			dspEmployeeDataSSN.hide();
			dspLastName.hide();
			dspGender.hide();
			dspFirstName.hide();
			dspEmployeeDataSSN.setValue(txtEmployeeDataSSN.getValue());
			dspLastName.setValue(txtLastName.getValue());
			dspGender.setValue(cmbGender.getRawValue());
			dspFirstName.setValue(txtFirstName.getValue());

			unlockSSN.hide();
			lockSSN.show();
		}
		if (!Permission.isUserAuthorized('SSNVerfiedOverride', null)) {
			unlockSSN.hide();
			lockSSN.hide();
		}
	},

	clearUnlockSSN : function() {
		var me = this;
		me.lookupReference('txtEmployeeDataSSN').show();
		me.lookupReference('txtLastName').show();
		me.lookupReference('cmbGender').show();
		me.lookupReference('txtFirstName').show();
		var dspEmployeeDataSSN = me.lookupReference('dspEmployeeDataSSN');
		var dspLastName = me.lookupReference('dspLastName');
		var dspGender = me.lookupReference('dspGender');
		var dspFirstName = me.lookupReference('dspFirstName');

		dspEmployeeDataSSN.hide();
		dspLastName.hide();
		dspGender.hide();
		dspFirstName.hide();
		dspEmployeeDataSSN.setValue();
		dspLastName.setValue();
		dspGender.setValue();
		dspFirstName.setValue();

		me.lookupReference('unlockSSN').hide();
		me.lookupReference('lockSSN').hide();
	},

	onCheckedUnlockSSN : function(checkbox, newValue, oldValue, eOpts) {
		var me = this;
		var unlockSSN = me.lookupReference('unlockSSN');
		var lockSSN = me.lookupReference('lockSSN');
		if (newValue) {
			me.lookupReference('txtEmployeeDataSSN').show();
			me.lookupReference('txtLastName').show();
			me.lookupReference('cmbGender').show();
			me.lookupReference('txtFirstName').show();

			me.lookupReference('dspEmployeeDataSSN').hide();
			me.lookupReference('dspLastName').hide();
			me.lookupReference('dspGender').hide();
			me.lookupReference('dspFirstName').hide();

			unlockSSN.hide();
			if (Permission.getIsMasterAdmin() || Permission.isUserAuthorized('SSNVerfiedOverride', null)) {
				lockSSN.setValue(false);
				lockSSN.show();
			}
		}
	},

	onCheckedLockSSN : function(checkbox, newValue, oldValue, eOpts) {
		var me = this;
		var unlockSSN = me.lookupReference('unlockSSN');
		var lockSSN = me.lookupReference('lockSSN');
		if (newValue) {
			me.lookupReference('dspEmployeeDataSSN').show();
			me.lookupReference('dspLastName').show();
			me.lookupReference('dspGender').show();
			me.lookupReference('dspFirstName').show();

			me.lookupReference('txtEmployeeDataSSN').hide();
			me.lookupReference('txtLastName').hide();
			me.lookupReference('cmbGender').hide();
			me.lookupReference('txtFirstName').hide();

			unlockSSN.show();
			lockSSN.hide();
			unlockSSN.setValue(false);
		}
	},	
	
	loadEorEmployeeEmergencyContact : function(eorEmployeeId) {
		var me = this;
		var paramsObject = {
			eorEmployeeId : eorEmployeeId
		};
		me.eorEmployeeEmergencyContactAjaxRequest('eorEmployeeController/getEmployeeEmergencyContactList', paramsObject);
	},

	eorEmployeeEmergencyContactAjaxRequest : function(serviceUrl, paramsObject) {
		var me = this;
		Ext.Ajax.request({
			url : serviceUrl,
			timeout : 360000,
			method : 'GET',
			params : paramsObject,
			success : function(response) {
				try {			
					if (response.responseText != "") {
						var result = Ext.decode(response.responseText);
						result.updateDatetime = Ext.util.Format.date(new Date(result.updateDatetime), Helper.getDefaultDateTimeFormat());
						var eorEmployeeEmergencycontactRecord = Ext.create('CapsPay.model.eor.EorEmployeeEmergencyContact', {});
						Ext.apply(eorEmployeeEmergencycontactRecord.data, result);
						me.eorEmployeeEmergencyContactDetail = eorEmployeeEmergencycontactRecord;
						me.lookupReference('eorEmployeeEmergencyContactForm').reset();
						me.lookupReference('eorEmployeeEmergencyContactForm').loadRecord(eorEmployeeEmergencycontactRecord);
					}
					Ext.MessageBox.hide();
				} catch (ex) {
					// Hide the progress bar upon success of operation
					Ext.MessageBox.hide();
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
	
	loadEorEmployeeCorporation : function(eorEmployeeCorporationId) {
		var me = this;
		var paramsObject = {
			eorEmployeeCorporationId : eorEmployeeCorporationId
		};
		me.eorEmployeeCorpAjaxRequest('eorEmployeeController/getEorEmployeeCorporationById', paramsObject);
	},
	
	onSelectFwtExpirty : function() {
		me = this;
		var year = new Date().getFullYear() + 1;
		var defaultExemptyExpiry = year + '-02-15';
		me.lookupReference('dtExemptExpiry').setValue(defaultExemptyExpiry);
	},

	eorEmployeeCorpAjaxRequest : function(serviceUrl, paramsObject) {
		var me = this;
		Ext.Ajax.request({
			url : serviceUrl,
			timeout : 360000,
			method : 'GET',
			params : paramsObject,
			success : function(response) {
				try {
					var result = Ext.decode(response.responseText);
					result[0].updateDatetime = Ext.util.Format.date(new Date(result[0].updateDatetime), Helper.getDefaultDateTimeFormat());
					var eorEmployeeCorpRecord = Ext.create('CapsPay.model.eor.EorEmployeeCorporation', {});
					Ext.apply(eorEmployeeCorpRecord.data, result[0]);
					var stateCorpStore = me.getStore('stateComboCorpList');
					if (Ext.isEmpty(eorEmployeeCorpRecord.data.country) && !Ext.isEmpty(eorEmployeeCorpRecord.data.state)) {
						var recordIndex = stateCorpStore.findExact('state', eorEmployeeCorpRecord.data.state);
						if (recordIndex >= 0) {
							eorEmployeeCorpRecord.set('country',stateCorpStore.getAt(recordIndex).get('iso'));
						}
					}
					stateCorpStore.filter('iso', eorEmployeeCorpRecord.get('country'));
					var corpTypeCombo = me.lookupReference('corpType');
					if (corpTypeCombo.getStore().getCount() === 0) {
						corpTypeCombo.setStore(me.getViewModel().getStore('corporationTypeComboList'));
					}
					me.lookupReference('eorEmployeeCorporationForm').loadRecord(eorEmployeeCorpRecord);
					var currentCorporation = eorEmployeeCorpRecord.get('corpName') + ' : ' + eorEmployeeCorpRecord.get('fedId');
					me.lookupReference('dspCurrentCorporation').setValue(currentCorporation);
					me.checkIsCorpEmployeePaidOrNot(me.isPaidEmployee);
					var corpTypeCode = eorEmployeeCorpRecord.data.corpType;
					var corpStore = me.getViewModel().getStore('corporationTypeComboList');
					var matchedRecord = corpStore.findRecord('corpType', corpTypeCode, 0, false, true, true);
					if (matchedRecord) {
						me.lookupReference('displayCorpType').setValue(matchedRecord.get('corporationTypeValue'));
					} else {
						me.lookupReference('displayCorpType').setValue("");
					}
					var corpStateListStore = me.getStore('eorEmployeeCorpStateList');
					corpStateListStore.getProxy().setExtraParams({
						eorEmployeeCorporationId : eorEmployeeCorpRecord.get('eorEmployeeCorporationId')
					});

					corpStateListStore.load(function(records, operation, success) {
						if (success) {
							Ext.MessageBox.hide();
							if (records.length > 0) {
								if (corpStateListStore) {
									for (var i = 0; i < corpStateListStore.getCount(); i++ ) {
										me.lookupReference('eorEmployeeCorporationStateId' + i).setValue(corpStateListStore.getAt(i).data.eorEmployeeCorporationStateId);
										me.lookupReference('corpStateUpdateCount' + i).setValue(corpStateListStore.getAt(i).data.updateCount);
										me.lookupReference('corpStateCombo' + i).setValue(corpStateListStore.getAt(i).data.state);
										me.lookupReference('corpStateRegistrationTxt' + i).setValue(corpStateListStore.getAt(i).data.stateRegistrationId);
										me.lookupReference('corpStatusCombo' + i).setValue(corpStateListStore.getAt(i).data.status);
  										if(corpStateListStore.getAt(i).data.state != undefined && corpStateListStore.getAt(i).data.state != '' && corpStateListStore.getAt(i).data.state != null && corpStateListStore.getAt(i).data.state == 'CA'){
											me.lookupReference('eddRegistrationNumber' + i).enable()
											me.lookupReference('eddRegistrationNumber' + i).setValue(corpStateListStore.getAt(i).data.eddRegistrationNumber);
										}else{
											me.lookupReference('eddRegistrationNumber' + i).disable();
										}
										me.lookupReference('verificationEffectiveDate' + i).setValue(corpStateListStore.getAt(i).data.verificationEffectiveDate);
										me.lookupReference('verificationExpiryDate' + i).setValue(corpStateListStore.getAt(i).data.verificationExpiryDate);
									}
								}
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

	eorEMployeeSaveModifiedData : function() {
		var me = this;
		var permanentAddressIsLatest = false;
		var mailingAddressIsLatest = false;
		var w4FederalIsLatest = false;
		var currentW4FederalIsLatest = false;
		var eorId = Helper.getEorId();
		// check whether permanent address is modified or not
		var permanentAddressList = me.lookupReference('eorEmployeeDataPRForm').getValues();
		if (me.prevPermanentAddress != null) {
			permanentAddressList.pEorEmployeeAddressId = parseInt(permanentAddressList.pEorEmployeeAddressId);
			if (permanentAddressList.pAddressLine1 == "") {
				permanentAddressList.pAddressLine1 = null;
			}
			if (permanentAddressList.pAddressLine2 == "") {
				permanentAddressList.pAddressLine2 = null;
			}
			if (permanentAddressList.pState == "") {
				permanentAddressList.pState = null;
			}
			if (permanentAddressList.pCountry == "") {
				permanentAddressList.pCountry = null;
			}
			if (!Ext.Object.equals(me.prevPermanentAddress, permanentAddressList)) {
				permanentAddressIsLatest = true;
			}
		} else {
			permanentAddressIsLatest = true;
		}

		// check whether mailing address is modified or not
		var mailingAddressList = me.lookupReference('eorEmployeeDataMailingForm').getValues();
		if (me.prevMailingAddress != null) {
			mailingAddressList.mailingEorEmployeeAddressId = parseInt(mailingAddressList.mailingEorEmployeeAddressId);
			if (mailingAddressList.mailingAddressLine1 == "") {
				mailingAddressList.mailingAddressLine1 = null;
			}
			if (mailingAddressList.mailingAddressLine2 == "") {
				mailingAddressList.mailingAddressLine2 = null;
			}
			if (mailingAddressList.mailingState == "") {
				mailingAddressList.mailingState = null;
			}
			if (mailingAddressList.mailingCountry == "") {
				mailingAddressList.mailingCountry = null;
			}
			if (!Ext.Object.equals(me.prevMailingAddress, mailingAddressList)) {
				mailingAddressIsLatest = true;
			}
		} else if (mailingAddressList.mailingAddressLine1 != "" || mailingAddressList.mailingCity != '' || mailingAddressList.mailingState != '' || mailingAddressList.mailingZip != '') {
			mailingAddressIsLatest = true;
		}

		// check whether w4 federal is modified or not
		var w4FedList = me.lookupReference('eorEmployeeDataFederalForm').getValues();
		w4FedList.w4FederalFilingStatus = me.lookupReference('cmbFilingStatus').getValue();
		w4FedList.w4FederalNumAllowances = me.lookupReference('nfNumAllowances').getValue();
		w4FedList.w4FederalExemptExpiry = me.lookupReference('dtExemptExpiry').getRawValue();
		w4FedList.w4FederalIsFwtExempt = me.lookupReference('cbFwtExempt').getValue() == true ? 1 : 0;
		w4FedList.w4FederalIsSuiResState = me.lookupReference('cbSuiResState').getValue() == true ? 1 : 0;
		w4FedList.w4FederalIsSpecifySuiState = me.lookupReference('cbSpecifySuiState').getValue() == true ? 1 : 0;
		w4FedList.w4FederalSuiState = me.lookupReference('cmbSuiState').getValue();
		w4FedList.w4FederalAdditionalWh = me.lookupReference('nfAdditionalWh').getValue();
		w4FedList.eorEmployeeW4FederalId = me.lookupReference('eorEmployeeW4FederalId').getValue();
		if (me.prevW4Federal != null && me.lookupReference('cmbEorDataEmployeeType').getValue() != 2) {
			w4FedList.eorEmployeeW4FederalId = parseInt(w4FedList.eorEmployeeW4FederalId);
			w4FedList.w4FederalNumAllowances = parseInt(w4FedList.w4FederalNumAllowances);
			if (w4FedList.w4FederalExemptExpiry == "") {
				w4FedList.w4FederalExemptExpiry = null;
			}
			if (w4FedList.w4FederalSuiState == "") {
				w4FedList.w4FederalSuiState = null;
			}
			if (w4FedList.w4FederalFilingStatus == "") {
				w4FedList.w4FederalFilingStatus = null;
			}
			w4FedList.w4FederalAdditionalWh = Ext.util.Format.number(w4FedList.w4FederalAdditionalWh, '0.00');
			if (!Ext.Object.equals(me.prevW4Federal, w4FedList)) {
				w4FederalIsLatest = true;
			}
		} else {
			w4FederalIsLatest = true;
		}
		
		// check whether Current W4 federal is modified or not
		var currentW4FedList = me.lookupReference('eorEmployeeDataCurrentFederalForm').getValues();
		currentW4FedList.currentW4FederalFilingStatus = me.lookupReference('cmbCurrentFilingStatus').getValue();
		currentW4FedList.currentW4FederalExemptExpiry = me.lookupReference('dtCurrentExemptExpiry').getRawValue();
		currentW4FedList.currentW4FederalIsFwtExempt = me.lookupReference('cbCurrentFwtExempt').getValue() == true ? 1 : 0;
		currentW4FedList.currentW4FederalIsSuiResState = me.lookupReference('cbCurrentSuiResState').getValue() == true ? 1 : 0;
		currentW4FedList.currentW4FederalIsSpecifySuiState = me.lookupReference('cbCurrentSpecifySuiState').getValue() == true ? 1 : 0;
		currentW4FedList.currentW4FederalSuiState = me.lookupReference('cmbCurrentSuiState').getValue();
		currentW4FedList.currentW4FederalIsMultipleJobs = me.lookupReference('nfMultipleJobs').getValue() == true ? 1 : 0;
		currentW4FedList.currentW4FederalExtraWithholding = me.lookupReference('nfExtraWithholding').getValue();
		currentW4FedList.currentW4FederalDependentAmounts = me.lookupReference('nfCurrentDependentAmount').getValue();
		currentW4FedList.currentW4FederalOtherIncome = me.lookupReference('nfCurrentOtherIncome').getValue();
		currentW4FedList.currentW4FederalDeductions = me.lookupReference('nfCurrentDeductions').getValue();
		currentW4FedList.eorEmployeeCurrentW4FederalId = me.lookupReference('eorEmployeeCurrentW4FederalId').getValue();
		if (me.prevCurrentW4Federal != null && me.lookupReference('cmbEorDataEmployeeType').getValue() != 2) {
			if (currentW4FedList.eorEmployeeCurrentW4FederalId == null || currentW4FedList.eorEmployeeCurrentW4FederalId == '') {
				currentW4FedList.eorEmployeeCurrentW4FederalId = null;
			} else {
				currentW4FedList.eorEmployeeCurrentW4FederalId = parseInt(currentW4FedList.eorEmployeeCurrentW4FederalId);
			}
			if (currentW4FedList.currentW4FederalExemptExpiry == "") {
				currentW4FedList.currentW4FederalExemptExpiry = null;
			}
			if (currentW4FedList.currentW4FederalSuiState == "") {
				currentW4FedList.currentW4FederalSuiState = null;
			}
			if (currentW4FedList.currentW4FederalFilingStatus == "") {
				currentW4FedList.currentW4FederalFilingStatus = null;
			}
			currentW4FedList.currentW4FederalExtraWithholding = Ext.util.Format.number(currentW4FedList.currentW4FederalExtraWithholding, '0.00');
			currentW4FedList.currentW4FederalDependentAmounts = Ext.util.Format.number(currentW4FedList.currentW4FederalDependentAmounts, '0.00');
			currentW4FedList.currentW4FederalOtherIncome = Ext.util.Format.number(currentW4FedList.currentW4FederalOtherIncome, '0.00');
			currentW4FedList.currentW4FederalDeductions = Ext.util.Format.number(currentW4FedList.currentW4FederalDeductions, '0.00');
			if (!Ext.Object.equals(me.prevCurrentW4Federal, currentW4FedList)) {
				currentW4FederalIsLatest = true;
			}
		} else {
			currentW4FederalIsLatest = true;
		}

		var currentForm = me.lookupReference('eorEmployeeDataForm').getValues();
		delete currentForm.unlockSSN;
		delete currentForm.lockSSN;

		// Corporation Tab data
		if (me.lookupReference('cmbEorDataEmployeeType').getValue() == 2) {
			w4FederalIsLatest = false;
			var eorEmployeeCorp = me.lookupReference('eorEmployeeCorporationForm').getValues();
			eorEmployeeCorp.fedId = me.lookupReference('txtEorCorpFEIN').getValue();
			eorEmployeeCorp.corpName = me.lookupReference('txtEorCorpName').getValue();
			eorEmployeeCorp.eorId = eorId;
			eorEmployeeCorp.deleted = 0;

			var eorEmployeeCorporationStateDtoList = [];
			var corpStateArr = [];
			for (var i = 0; i < 10; i++ ) {
				var eorEmployeeCorporationStateForm = me.lookupReference('eorEmployeeCorporationStateForm' + i).getValues();
				eorEmployeeCorporationStateForm.deleted = 0;
				if (eorEmployeeCorporationStateForm.state != '' && eorEmployeeCorporationStateForm.state != null) {
					eorEmployeeCorporationStateDtoList.push(eorEmployeeCorporationStateForm);
					corpStateArr.push(eorEmployeeCorporationStateForm.state);
				}
			}
			var sortArr = corpStateArr.slice().sort();
			for (var i = 0; i < corpStateArr.length - 1; i++ ) {

				if (sortArr[i + 1] == sortArr[i]) {
					Helper.showMessage('Corporation Data Error', "Corporation States Cannot be Duplicated", null, Ext.MessageBox.INFO);
					return false;
				}
			}
			// for existing corp state list deleting
			if (me.deleteCorpState.length > 0) {
				for (var i = 0; i < me.deleteCorpState.length; i++ ) {
					eorEmployeeCorporationStateDtoList.push(me.deleteCorpState[i]);
				}
			}
			eorEmployeeCorp.eorEmployeeCorporationStateDtoList = eorEmployeeCorporationStateDtoList;
			currentForm.eorEmployeeCorporationDto = eorEmployeeCorp;
		}
		
		// EmergencyContact Tab data
		if (currentForm.eorEmployeeId != "") {
			currentForm.eorEmployeeEmergencyContactDto = me.lookupReference('eorEmployeeEmergencyContactForm').getValues();
			currentForm.isEmergencyContactFormEmpty = 1;
			Ext.Object.each(currentForm.eorEmployeeEmergencyContactDto, function(key, value, object) {
				if ((key != 'eorEmployeeEmergencyContactId' && key != 'updateCount') && currentForm.isEmergencyContactFormEmpty == 1) {
					if (Ext.isEmpty(value)) {
	                    currentForm.isEmergencyContactFormEmpty = 1;
					} else {
						currentForm.isEmergencyContactFormEmpty = 0;
					}
				}
			});
			
			if (Ext.isEmpty(currentForm.eorEmployeeEmergencyContactDto.eorEmployeeEmergencyContactId) && currentForm.isEmergencyContactFormEmpty == 1) {
				delete currentForm.eorEmployeeEmergencyContactDto;
			}
		}

		if (me.lookupReference('eorEmployeeDataForm').isValid() && me.isEorEmployeeDataValid() && me.isEorEmployeePAddress() && me.isEorEmployeeW4FedValid() && me.isEmployeeTypeCorp() && me.isEorEmployeeEmergencyContactValid()) {
			if (mailingAddressIsLatest && me.lookupReference('mailingAddressLine1').getValue().trim().length != 0) {
				if (me.isEorEmployeeMailingAddress()) {
					return false;
				}
			}
			currentForm.eorId = eorId;
			currentForm.ssn = me.lookupReference('txtEmployeeDataSSN').getValue();
			currentForm.lastName = me.lookupReference('txtLastName').getValue();
			currentForm.firstName = me.lookupReference('txtFirstName').getValue();
			currentForm.alternateEmployeeID = me.lookupReference('txtAlternateID').getValue();
			currentForm.employeeStatus = me.lookupReference('cmbEmployeeStatus').getValue();
			currentForm.employeeTypeId = me.lookupReference('cmbEorDataEmployeeType').getValue();
			currentForm.eorHireDate = me.lookupReference('dtEorHireDate').getRawValue();
			currentForm.employeeType = me.lookupReference('cmbEorDataEmployeeType').getSelectedRecord().get('employeeType');
			currentForm.corpType = me.lookupReference('corpType').getValue();
			currentForm.clientEmployeeAlternateID = me.lookupReference('tfClientEmployeeAlternateID').getValue();
			
			//w4 federal
			currentForm.w4FederalFilingStatus = me.lookupReference('cmbFilingStatus').getValue();
			currentForm.w4FederalNumAllowances = me.lookupReference('nfNumAllowances').getValue();
			currentForm.w4FederalExemptExpiry = me.lookupReference('dtExemptExpiry').getRawValue();
			currentForm.w4FederalIsFwtExempt = me.lookupReference('cbFwtExempt').getValue() == true ? 1 : 0;
			currentForm.w4FederalIsSuiResState = me.lookupReference('cbSuiResState').getValue() == true ? 1 : 0;
			currentForm.w4FederalIsSpecifySuiState = me.lookupReference('cbSpecifySuiState').getValue() == true ? 1 : 0;
			currentForm.w4FederalSuiState = me.lookupReference('cmbSuiState').getValue();
			currentForm.w4FederalAdditionalWh = me.lookupReference('nfAdditionalWh').getValue();
			currentForm.eorEmployeeW4FederalId = me.lookupReference('eorEmployeeW4FederalId').getValue();
			
			//current w4 federal
			currentForm.currentW4FederalFilingStatus = me.lookupReference('cmbCurrentFilingStatus').getValue();
			currentForm.currentW4FederalExemptExpiry = me.lookupReference('dtCurrentExemptExpiry').getRawValue();
			currentForm.currentW4FederalIsFwtExempt = me.lookupReference('cbCurrentFwtExempt').getValue() == true ? 1 : 0;
			currentForm.currentW4FederalIsSuiResState = me.lookupReference('cbCurrentSuiResState').getValue() == true ? 1 : 0;
			currentForm.currentW4FederalIsSpecifySuiState = me.lookupReference('cbCurrentSpecifySuiState').getValue() == true ? 1 : 0;
			currentForm.currentW4FederalSuiState = me.lookupReference('cmbCurrentSuiState').getValue();
			currentForm.currentW4FederalIsMultipleJobs = me.lookupReference('nfMultipleJobs').getValue() == true ? 1 : 0;
			currentForm.currentW4FederalExtraWithholding = me.lookupReference('nfExtraWithholding').getValue();
			currentForm.currentW4FederalDependentAmounts = me.lookupReference('nfCurrentDependentAmount').getValue();
			currentForm.currentW4FederalOtherIncome = me.lookupReference('nfCurrentOtherIncome').getValue();
			currentForm.currentW4FederalDeductions = me.lookupReference('nfCurrentDeductions').getValue();
			currentForm.eorEmployeeCurrentW4FederalId = me.lookupReference('eorEmployeeCurrentW4FederalId').getValue();
			
			currentForm.currentW4FederalIsIrsStatusLock = me.lookupReference('rfLookIRSStatus').getValue() == true ? 1 : 0;
			
			if (me.prevIrsStatusLock != null && me.prevIrsStatusLock != currentForm.currentW4FederalIsIrsStatusLock) {
				if (!currentW4FederalIsLatest) {
					if (currentForm.eorEmployeeCurrentW4FederalId == null || currentForm.eorEmployeeCurrentW4FederalId == '') {
						w4FederalIsLatest = true;
						currentForm.w4FederalIsIrsStatusLock = me.lookupReference('rfLookIRSStatus').getValue() == true ? 1 : 0;
					} else {
						currentW4FederalIsLatest = true;
					}
				}
			}
			
			currentForm.deleted = 0;
			currentForm.employeeDeleted = 0;
			if (currentForm.isSsnVerified == "" || me.lookupReference('unlockSSN').getValue()) {
				currentForm.isSsnVerified = 0;
			} else if (me.lookupReference('lockSSN').getValue()) {
				currentForm.isSsnVerified = 1;
			}
			if (currentForm.isPayToAgent == 0) {
				currentForm.agentId = '';
			}
			currentForm.permanentAddressIsLatest = permanentAddressIsLatest ? 1 : 0;
			currentForm.mailingAddressIsLatest = mailingAddressIsLatest ? 1 : 0;
			currentForm.w4FederalIsLatest = w4FederalIsLatest ? 1 : 0;
			currentForm.currentW4FederalIsLatest = currentW4FederalIsLatest ? 1 : 0;
			currentForm.updateUser = Helper.getLoginUserId();
			if (Ext.util.Format.date(new Date(), 'Y-m-d') >= '2020-01-01') {
				currentForm.w4FederalIsLatest = 0;
			}
			me.showProgressWindow('Updating, please wait...', 'Updating...');
			Ext.Ajax.request({
				url : 'eorEmployeeController/saveOrUpdateEorEmployeeData',
				timeout : 360000,
				method : 'POST',
				jsonData : currentForm,
				success : function(response) {
					try {
						var record = Ext.decode(response.responseText);
						Ext.MessageBox.hide();
						me.deleteCorpState = [];
						me.lookupReference('txtEorEmployeeId').setValue(record.eorEmployeeId);
						me.loadEorEmployeeData();
						Ext.MessageBox.hide();
						var currentEmployee = record.lastName + ', ' + record.firstName + ' : ' + record.ssn.substring(0, 3) + '-' + record.ssn.substring(3, 5) + '-' + record.ssn.substring(5, 9);
						me.lookupReference('txtEorEmployeeId').setValue(record.eorEmployeeId);
						me.lookupReference('dspCurrentEmployee').setValue(currentEmployee);
						if (record.employeeTypeId == 2) {
							var currentCorporation = record.eorEmployeeCorporationDto.corpName + ' : ' + record.eorEmployeeCorporationDto.fedId
							me.lookupReference('dspCurrentCorporation').setValue(currentCorporation);
						}
						me.lookupReference('onReloadEmployeeBtn').setDisabled(false);
						me.lookupReference('tbDeleteBtn').setDisabled(false);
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

	loadEorEmployeeDeductionTabList : function() {
		var me = this;
		me.lookupReference('eorEmployeeDeductionGrid').getStore().clearFilter();
		var eorEmployeeDeductionStore = me.getStore('eorEmployeeDeductionListTab');
		var eorEmployeeId = me.lookupReference('eorEmployeeId');
		if (eorEmployeeId.getValue()) {
			eorEmployeeDeductionStore.getProxy().setExtraParams({
				'eorEmployeeId' : eorEmployeeId.getValue()
			});
			eorEmployeeDeductionStore.load();
		}
	},

	loadEorEmployeeClientTabList : function(selectedRecord, window) {
		var me = this;
		var eorEmployeeClientStore = me.getStore('eorEmployeeClientListTab');
		eorEmployeeClientStore.getProxy().setExtraParams({
			'eorEmployeeId' : me.lookupReference('txtEorEmployeeId').getValue()
		});
		eorEmployeeClientStore.load();
	},

	loadEorEmployeeDataNoteTabList : function(selectedRecord) {
		var me = this;
		var EorEmployeeDataNoteStore = me.getStore('eorEmployeeDataNoteList');
		EorEmployeeDataNoteStore.getProxy().setExtraParams({
			'parentKey' : me.lookupReference('txtEorEmployeeId').getValue(),
			'parentTable' : 'EOREM'
		});
		EorEmployeeDataNoteStore.load();
	},

	onAddUpdateEorEmployeeDataNoteBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('eorEmployeeDataNoteForm');
		me.currentGrid = me.lookupReference('eorEmployeeDataNoteGrid');
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.parentKey = me.lookupReference('eorEmployeeId').getValue();
		formFieldValues.parentTable = 'EOREM';
		formFieldValues.userId = Helper.getLoginData().userId;
		formFieldValues.updateDatetime = Ext.Date.format(new Date(), 'Y-m-d h:i:s');
		if (me.currentForm.isValid()) {
			// update the record
			if (formFieldValues.textId != null && formFieldValues.textId != '') {
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
			}
			me.lookupReference('deleteEorEmployeeDataNote').setDisabled(true);
		}
	},

	onClearEorEmployeeDataNoteBtnClick : function(btn) {
		var me = this;
		me.lookupReference('eorEmployeeDataNoteForm').reset();
		me.lookupReference('deleteEorEmployeeDataNote').disable();
	},

	onDeleteEorEmployeeDataNoteBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('eorEmployeeDataNoteForm');
		me.currentGrid = me.lookupReference('eorEmployeeDataNoteGrid');
		var selectedRecord = me.currentGrid.getSelectionModel().getSelection()[0].data;
		selectedRecord.updateDatetime = null;
		me.deleteFormDetails(me.currentGrid, me.currentForm, selectedRecord);
	},

	onEorEmployeeDataNoteSelection : function(view, selectedRecord, item, index, event) {
		var me = this;
		if (selectedRecord != undefined) {
			// Getting the current form object
			me.currentForm = me.lookupReference('eorEmployeeDataNoteForm');
			// load record in form
			me.currentForm.loadRecord(selectedRecord);
			if (Permission.isUserAuthorized('EorEmployee_RO', null) && !Permission.isUserAuthorized('EorEmployeeNotePrivs_RW', null)) {
				me.lookupReference('addEorEmployeeDataNote').disable();
				me.lookupReference('deleteEorEmployeeDataNote').disable();
			} else {
				me.lookupReference('deleteEorEmployeeDataNote').setDisabled(false);
			}
		}
	},

	onClientRehireSelect : function() {
		var me = this;
		var clientRehire = me.lookupReference('clientRehireCombo').getSelectedRecord();
		if (clientRehire) {
			me.lookupReference('dfClientHireDate').setValue(clientRehire.get('clientHireDate'));
			me.lookupReference('dtRehireDate').setValue(clientRehire.get('rehireDate'));
			me.lookupReference('dfClientTermDate1').setValue(clientRehire.get('clientTermDate1'));
			me.lookupReference('dtClientTermDate2').setValue(clientRehire.get('clientTermDate2'));
			me.lookupReference('tfClientEmployeeAlternateID').enable();
			me.lookupReference('tfClientEmployeeAlternateID').setValue(clientRehire.get('clientEmployeeAlternateID'));
		}
	},

	onCountryComboSelect : function(cmb, record, eOpts) {
		var me = this;
		var cmbCountry = cmb.getValue();
		me.lookupReference('stateCombo').clearValue();
		var stateStore = me.getStore('stateComboList');
		if (cmbCountry) {
			stateStore.filter('iso', cmbCountry);
		}
	},
	
	onEmergencyCountryComboSelect : function(cmb, record, eOpts) {
		var me = this;
		var cmbCountry = cmb.getValue();
		me.lookupReference('stateEmergencyCombo').clearValue();
		var stateStore = me.getStore('EmergencyContactstateComboList');
		if (cmbCountry) {
			stateStore.filter('iso', cmbCountry);
		}
	},
	
	onEmergencyStateComboSelect : function(cmb, record, eOpts) {
		var me = this;
		var cmbCountry = me.lookupReference('cmbEorEmergencyCountry');
		if (Ext.isEmpty(cmbCountry.getValue()) && cmb.getSelectedRecord()) {
			cmbCountry.setValue(cmb.getSelectedRecord().get('iso'));
		}
	},

	onCountryComboMailingSelect : function(cmb, record, eOpts) {
		var me = this;
		var cmbCountry = cmb.getValue();
		me.lookupReference('stateComboMailing').clearValue();
		var stateStore = me.getStore('stateComboMailingList');
		if (cmbCountry) {
			stateStore.filter('iso', cmbCountry);
		}
	},

	onCountryComboCorpSelect : function(cmb, record, eOpts) {
		var me = this;
		var cmbCountry = cmb.getValue();
		me.lookupReference('cmbEorCorpState').clearValue();
		var stateStore = me.getStore('stateComboCorpList');
		if (cmbCountry) {
			stateStore.filter('iso', cmbCountry);
		}
	},

	isEmployeeTypeCorp : function() {
		var me = this;
		if (me.lookupReference('cmbEorDataEmployeeType').getValue() == 2) {
			if (me.isEorCorpTabValid()) {
				return true;
			} else {
				return false;
			}
		} else {
			return true;
		}
	},

	validateFedId : function() {
		var me = this;
		var fein = me.lookupReference('txtEorCorpFEIN').getValue();
		var regExp = /^\d{9}$/;
		if (!regExp.test(fein)) {
			return false;
		} else {
			return true;
		}
	},
	isCorpValid : function() {
		var me = this;
		var txtEorCorpName = me.lookupReference('txtEorCorpName');
		var cmbEorCorpCountry = me.lookupReference('cmbEorCorpCountry');
		var cmbEorCorpState = me.lookupReference('cmbEorCorpState');
		var cmbEorCorpZip = me.lookupReference('cmbEorCorpZip');
		var isW9Recieved = me.lookupReference('w9Received').getValue();
		var citizenStatus = me.lookupReference('cmbEmployeeCitizen').getSelectedRecord().get('citizenId');
		if (!me.validateFedId()) {
			Helper.showMessage('Corporation Data Error', "The Federal Registration Id must be nine(9) digits.", null, Ext.MessageBox.INFO);
			me.lookupReference('txtEorCorpFEIN').focus();
			return false;
		}
		if (Ext.isEmpty(txtEorCorpName.getValue())) {
			Helper.showMessage('Corporation Data Error', "The Corporation name cannot be blank", null, Ext.MessageBox.INFO);
			txtEorCorpName.focus();
			return false;
		}
		if ((cmbEorCorpCountry.getValue() == 'US') && (Ext.isEmpty(cmbEorCorpZip.getValue()) || cmbEorCorpZip.getValue().toString().trim().length < 5)) {
			Helper.showMessage('Zip Error', "Zip code should be at least of 5 digits", null, Ext.MessageBox.INFO);
			cmbEorCorpZip.focus();
			return false;
		}
		if ((cmbEorCorpCountry.getValue() == 'US' || cmbEorCorpCountry.getValue() == 'CA') && cmbEorCorpState.getValue() == null) {
			Helper.showMessage('Corporation Data Error', 'State must not be blank.', null, Ext.MessageBox.ERROR);
			cmbEorCorpState.focus();
			return false;
		}		
		if (me.lookupReference('sameAsMailingAddress').getValue() == 1 && me.lookupReference('isMailingActive').getValue() == 0) {
			Helper.showMessage('Info', 'Mailing Address cannot be inactivated when Corp tab is using "Same as Mailing Address"', null, Ext.MessageBox.INFO);
			return false;
		}
		if (!me.validateCorpType()) {
			var corpTypeCmb = me.lookupReference('corpType');
			corpTypeCmb.markInvalid('Invalid selection');
			return false;
		}
		if (!isW9Recieved && (citizenStatus == 'C' || citizenStatus == 'G')) {
			Helper.showMessage('Corporation Data Error', 'W9 Received is mandatory for CORP employees when the citizen status is either Citizen or GreenCard.', null, Ext.MessageBox.ERROR);
			return false;
		}
		return true;
	},

	isEorCorpTabValid : function() {
		var me = this;
		if (!me.validateFedId()) {
			var tab = me.lookupReference('eorEmployeeTabPanel');
			if (tab.getActiveTab().getReference() != 'eorEmployeeCorporation') {
				Helper.showMessage('Corporation Error', "A valid corporation is required to save a new Employee as a Corporation.", null, Ext.MessageBox.INFO);
				return false;
			}
		} else {
			if (me.isCorpValid() && me.lookupReference('eorEmployeeCorporationForm').isValid()) {
				return true;
			}
		}
	},

	onFEINCheck : function() {
		var me = this;
		var fein = me.lookupReference('txtEorCorpFEIN').getValue();
		if (fein.length == 9) {
			var paramsObject = {
				fein : fein
			};
			me.isFEINExistAjaxRequest('eorEmployeeController/fetchEorEmployeeCorpDataByFEIN', paramsObject);
		}
	},

	isFEINExistAjaxRequest : function(serviceUrl, paramsObject) {
		var me = this;
		Ext.Ajax.request({
			url : serviceUrl,
			timeout : 360000,
			method : 'GET',
			params : paramsObject,
			success : function(response) {
				try {
					if (response.responseText != '') {
						var result = Ext.decode(response.responseText);
						if (result.message != null) {
							Ext.Msg.show({
								title : 'Info',
								msg : result.message,
								icon : Ext.Msg.INFO,
								buttons : Ext.Msg.OK
							});
						} else {
							result.updateDatetime = Ext.util.Format.date(new Date(result.updateDatetime), Helper.getDefaultDateTimeFormat());
							var eorEmployeeCorpRecord = Ext.create('CapsPay.model.eor.EorEmployeeCorporation', {});
							Ext.apply(eorEmployeeCorpRecord.data, result);
							me.lookupReference('eorEmployeeCorporationForm').loadRecord(eorEmployeeCorpRecord);

							for (var i = 0; i < eorEmployeeCorpRecord.data.eorEmployeeCorporationStateDtoList.length; i++ ) {
								var corpState = eorEmployeeCorpRecord.data.eorEmployeeCorporationStateDtoList[i];
								me.lookupReference('eorEmployeeCorporationStateId' + i).setValue(corpState.eorEmployeeCorporationStateId);
								me.lookupReference('corpStateUpdateCount' + i).setValue(corpState.updateCount);
								me.lookupReference('corpStateCombo' + i).setValue(corpState.state);
								me.lookupReference('corpStateRegistrationTxt' + i).setValue(corpState.stateRegistrationId);
								me.lookupReference('corpStatusCombo' + i).setValue(corpState.status);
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
					//Ext.Msg.alert('Whoops', 'Something wrong happened!');
				}
			}
		});
	},

	isEorEmployeeDirectDepositChecked : function() {
		var me = this;
		if (me.lookupReference('directDepositTab') != undefined && !me.lookupReference('directDepositTab').tab.isHidden()) {
			if (me.getStore('eorEmployeeDirectDepositListTab').getCount() == 0 && me.lookupReference('isDirectDepositCb').getValue()) {
				var validateMsg = "Direct deposit is selected for this employee which requires at least one payment.<br/>Press 'Yes' to remove Direct deposit.<br/>Or<br/>Press 'No' to return to Direct Deposit to make a payment entry.";
				Ext.Msg.show({
					title : '<b>Direct Deposit Conflict',
					msg : validateMsg,
					buttons : Ext.Msg.YESNO,
					fn : function(btn) {
						if (btn === 'yes') {
							me.lookupReference('isDirectDepositCb').setValue(true);
							return true;
						} else if (btn === 'no') {
							me.lookupReference('isDirectDepositCb').setValue(true);
							return true;
						}
					}
				});
				return false;
			} else {
				return true;
			}
		} else {
			return true;
		}
	},

	onSaveBtnClick : function() {
		var me = this;
		if (!me.isEorEmployeeDirectDepositChecked()) {
			return false;
		}else {
			var tab = me.lookupReference('eorEmployeeTabPanel');
			if (tab.getActiveTab().getReference() == 'directDepositTab') {
				if (!me.onSaveEorEmployeeDirectDepositBtnClick()) {
					return;
				}
			}
			var permanentAddressIsLatest = false;
			var mailingAddressIsLatest = false;
			var w4FederalIsLatest = false;
			var currentW4FederalIsLatest = false;
			var eorId = Helper.getEorId();
			var birthDate = me.lookupReference('dtEmployeeBirthDate').getValue();
			var nowDate = new Date();
			var years = me.diffBetweenYears(nowDate,birthDate);
			if(years[0]>100 || (years[0]===100 && (years[1]>0||years[2]>0))){
	        	Helper.showMessage('Error', 'Please enter a valid Date Of Birth', null, Ext.MessageBox.ERROR);
				return;
	   		 }
			// check whether permanent address is modified or not
			var permanentAddressList = me.lookupReference('eorEmployeeDataPRForm').getValues();
			if (me.prevPermanentAddress != null) {
				permanentAddressList.pEorEmployeeAddressId = parseInt(permanentAddressList.pEorEmployeeAddressId);
				if (permanentAddressList.pAddressLine1 == "") {
					permanentAddressList.pAddressLine1 = null;
				}
				if (permanentAddressList.pAddressLine2 == "") {
					permanentAddressList.pAddressLine2 = null;
				}
				if (permanentAddressList.pState == "") {
					permanentAddressList.pState = null;
				}
				if (permanentAddressList.pCountry == "") {
					permanentAddressList.pCountry = null;
				}
				if (!Ext.Object.equals(me.prevPermanentAddress, permanentAddressList)) {
					permanentAddressIsLatest = true;
				}
			} else {
				permanentAddressIsLatest = true;
			}

			// check whether mailing address is modified or not
			var mailingAddressList = me.lookupReference('eorEmployeeDataMailingForm').getValues();
			if (me.prevMailingAddress != null) {
				mailingAddressList.mailingEorEmployeeAddressId = parseInt(mailingAddressList.mailingEorEmployeeAddressId);
				if (mailingAddressList.mailingAddressLine1 == "") {
					mailingAddressList.mailingAddressLine1 = null;
				}
				if (mailingAddressList.mailingAddressLine2 == "") {
					mailingAddressList.mailingAddressLine2 = null;
				}
				if (mailingAddressList.mailingState == "") {
					mailingAddressList.mailingState = null;
				}
				if (mailingAddressList.mailingCountry == "") {
					mailingAddressList.mailingCountry = null;
				}
				if (!Ext.Object.equals(me.prevMailingAddress, mailingAddressList)) {
					mailingAddressIsLatest = true;
				}
			} else if (mailingAddressList.mailingAddressLine1 != "" || mailingAddressList.mailingCity != '' || mailingAddressList.mailingState != '' || mailingAddressList.mailingZip != '') {
				mailingAddressIsLatest = true;
			}

			// check whether w4 federal is modified or not
			var w4FedList = me.lookupReference('eorEmployeeDataFederalForm').getValues();
			w4FedList.w4FederalFilingStatus = me.lookupReference('cmbFilingStatus').getValue();
			w4FedList.w4FederalNumAllowances = me.lookupReference('nfNumAllowances').getValue();
			w4FedList.w4FederalExemptExpiry = me.lookupReference('dtExemptExpiry').getRawValue();
			w4FedList.w4FederalIsFwtExempt = me.lookupReference('cbFwtExempt').getValue() == true ? 1 : 0;
			w4FedList.w4FederalIsSuiResState = me.lookupReference('cbSuiResState').getValue() == true ? 1 : 0;
			w4FedList.w4FederalIsSpecifySuiState = me.lookupReference('cbSpecifySuiState').getValue() == true ? 1 : 0;
			w4FedList.w4FederalSuiState = me.lookupReference('cmbSuiState').getValue();
			w4FedList.w4FederalAdditionalWh = me.lookupReference('nfAdditionalWh').getValue();
			w4FedList.eorEmployeeW4FederalId = me.lookupReference('eorEmployeeW4FederalId').getValue();
			if (me.prevW4Federal != null && me.lookupReference('cmbEorDataEmployeeType').getValue() != 2) {
				w4FedList.eorEmployeeW4FederalId = parseInt(w4FedList.eorEmployeeW4FederalId);
				w4FedList.w4FederalNumAllowances = parseInt(w4FedList.w4FederalNumAllowances);
				if (w4FedList.w4FederalExemptExpiry == "") {
					w4FedList.w4FederalExemptExpiry = null;
				}
				if (w4FedList.w4FederalSuiState == "") {
					w4FedList.w4FederalSuiState = null;
				}
				if (w4FedList.w4FederalFilingStatus == "") {
					w4FedList.w4FederalFilingStatus = null;
				}
				w4FedList.w4FederalAdditionalWh = Ext.util.Format.number(w4FedList.w4FederalAdditionalWh, '0.00');
				if (!Ext.Object.equals(me.prevW4Federal, w4FedList)) {
					w4FederalIsLatest = true;
				}
			} else {
				w4FederalIsLatest = true;
			}

			
			// check whether Current W4 federal is modified or not
			var currentW4FedList = me.lookupReference('eorEmployeeDataCurrentFederalForm').getValues();
			currentW4FedList.currentW4FederalFilingStatus = me.lookupReference('cmbCurrentFilingStatus').getValue();
			currentW4FedList.currentW4FederalExemptExpiry = me.lookupReference('dtCurrentExemptExpiry').getRawValue();
			currentW4FedList.currentW4FederalIsFwtExempt = me.lookupReference('cbCurrentFwtExempt').getValue() == true ? 1 : 0;
			currentW4FedList.currentW4FederalIsSuiResState = me.lookupReference('cbCurrentSuiResState').getValue() == true ? 1 : 0;
			currentW4FedList.currentW4FederalIsSpecifySuiState = me.lookupReference('cbCurrentSpecifySuiState').getValue() == true ? 1 : 0;
			currentW4FedList.currentW4FederalSuiState = me.lookupReference('cmbCurrentSuiState').getValue();
			currentW4FedList.currentW4FederalIsMultipleJobs = me.lookupReference('nfMultipleJobs').getValue() == true ? 1 : 0;
			currentW4FedList.currentW4FederalExtraWithholding = me.lookupReference('nfExtraWithholding').getValue();
			currentW4FedList.currentW4FederalDependentAmounts = me.lookupReference('nfCurrentDependentAmount').getValue();
			currentW4FedList.currentW4FederalOtherIncome = me.lookupReference('nfCurrentOtherIncome').getValue();
			currentW4FedList.currentW4FederalDeductions = me.lookupReference('nfCurrentDeductions').getValue();
			currentW4FedList.eorEmployeeCurrentW4FederalId = me.lookupReference('eorEmployeeCurrentW4FederalId').getValue();
			if (me.prevCurrentW4Federal != null && me.lookupReference('cmbEorDataEmployeeType').getValue() != 2) {
				if (currentW4FedList.eorEmployeeCurrentW4FederalId == null || currentW4FedList.eorEmployeeCurrentW4FederalId == '') {
					currentW4FedList.eorEmployeeCurrentW4FederalId = null;
				} else {
					currentW4FedList.eorEmployeeCurrentW4FederalId = parseInt(currentW4FedList.eorEmployeeCurrentW4FederalId);
				}
				if (currentW4FedList.currentW4FederalExemptExpiry == "") {
					currentW4FedList.currentW4FederalExemptExpiry = null;
				}
				if (currentW4FedList.currentW4FederalSuiState == "") {
					currentW4FedList.currentW4FederalSuiState = null;
				}
				if (currentW4FedList.currentW4FederalFilingStatus == "") {
					currentW4FedList.currentW4FederalFilingStatus = null;
				}
				currentW4FedList.currentW4FederalExtraWithholding = Ext.util.Format.number(currentW4FedList.currentW4FederalExtraWithholding, '0.00');
				currentW4FedList.currentW4FederalDependentAmounts = Ext.util.Format.number(currentW4FedList.currentW4FederalDependentAmounts, '0.00');
				currentW4FedList.currentW4FederalOtherIncome = Ext.util.Format.number(currentW4FedList.currentW4FederalOtherIncome, '0.00');
				currentW4FedList.currentW4FederalDeductions = Ext.util.Format.number(currentW4FedList.currentW4FederalDeductions, '0.00');
				if (!Ext.Object.equals(me.prevCurrentW4Federal, currentW4FedList)) {
					currentW4FederalIsLatest = true;
				}
			} else {
				currentW4FederalIsLatest = true;
			}
			var currentForm = me.lookupReference('eorEmployeeDataForm').getValues();
			delete currentForm.unlockSSN;
			delete currentForm.lockSSN;
			currentForm.source = "CAPSPAY";
			// Corporation Tab data
			//var corpStatus = "";
			if (me.lookupReference('cmbEorDataEmployeeType').getValue() == 2) {
				w4FederalIsLatest = false;
				currentW4FederalIsLatest = false;
				var eorEmployeeCorp = me.lookupReference('eorEmployeeCorporationForm').getValues();
				eorEmployeeCorp.fedId = me.lookupReference('txtEorCorpFEIN').getValue();
				eorEmployeeCorp.corpName = me.lookupReference('txtEorCorpName').getValue();
				eorEmployeeCorp.eorId = eorId;
				eorEmployeeCorp.deleted = 0;
                eorEmployeeCorp.updateUser = Helper.getLoginUserId();
				eorEmployeeCorp.isLOIReceived = me.lookupReference('loiReceived').getValue() ? 1 : 0;
				eorEmployeeCorp.isLOIReceivedDate = me.lookupReference('loiReceivedDate').getValue();
				eorEmployeeCorp.isLOIExpiryDate = me.lookupReference('loiExpiryDate').getValue();
				eorEmployeeCorp.loiUpdatedBy = me.lookupReference('loiUpdatedBy').getValue();
				eorEmployeeCorp.loiUpdateDatetime = me.lookupReference('loiUpdateDate').getValue();
				eorEmployeeCorp.loanOutSubmittedDate = eorEmployeeCorp.loanOutSubmittedDate === "" ? null : eorEmployeeCorp.loanOutSubmittedDate;
				//corpStatus = me.lookupReference('corpStatus').getRawValue() == "Do not use" ? "N" : me.lookupReference('corpStatus').getRawValue() == "Inactive" ? "I" : "A";
				currentForm.isW9Received = eorEmployeeCorp.isW9Received;
				currentForm.lastW9VerifiedDate = eorEmployeeCorp.lastW9VerifiedDate;
				currentForm.corpType = eorEmployeeCorp.corpType;
				currentForm.isLOIReceived = eorEmployeeCorp.isLOIReceived;
				currentForm.isLOIReceivedDate = eorEmployeeCorp.isLOIReceivedDate;
				currentForm.isLOIExpiryDate = eorEmployeeCorp.isLOIExpiryDate;
				currentForm.loiUpdatedBy = eorEmployeeCorp.loiUpdatedBy;
				currentForm.loiUpdateDatetime = eorEmployeeCorp.loiUpdateDatetime;
				var eorEmployeeCorporationStateDtoList = [];
				var corpStateArr = [];
				for (var i = 0; i < 10; i++ ) {
					var eorEmployeeCorporationStateForm = me.lookupReference('eorEmployeeCorporationStateForm' + i).getValues();
					if(eorEmployeeCorporationStateForm.eddRegistrationNumber != undefined && eorEmployeeCorporationStateForm.eddRegistrationNumber != null && eorEmployeeCorporationStateForm.eddRegistrationNumber.length > 10){
						Helper.showMessage('Corporation Data Error', "CA EDD Registration Number should not exceed 10 characters", null, Ext.MessageBox.INFO);
						return false;
					}
					eorEmployeeCorporationStateForm.deleted = 0;
					if (eorEmployeeCorporationStateForm.state != '' && eorEmployeeCorporationStateForm.state != null) {
						eorEmployeeCorporationStateDtoList.push(eorEmployeeCorporationStateForm);
						corpStateArr.push(eorEmployeeCorporationStateForm.state);
					}
				}
				var sortArr = corpStateArr.slice().sort();
				for (var i = 0; i < corpStateArr.length - 1; i++ ) {

					if (sortArr[i + 1] == sortArr[i]) {
						Helper.showMessage('Corporation Data Error', "Corporation States Cannot be Duplicated", null, Ext.MessageBox.INFO);
						return false;
					}
				}
				// for existing corp state list deleting
				if (me.deleteCorpState.length > 0) {
					for (var i = 0; i < me.deleteCorpState.length; i++ ) {
						eorEmployeeCorporationStateDtoList.push(me.deleteCorpState[i]);
					}
				}
				eorEmployeeCorp.eorEmployeeCorporationStateDtoList = eorEmployeeCorporationStateDtoList;
				currentForm.eorEmployeeCorporationDto = eorEmployeeCorp;
			}
			
			// Emergency Contact Tab data
			currentForm.eorEmployeeEmergencyContactDto = me.lookupReference('eorEmployeeEmergencyContactForm').getValues();
			currentForm.isEmergencyContactFormEmpty = 1;
			Ext.Object.each(currentForm.eorEmployeeEmergencyContactDto, function(key, value, object) {
				if ((key != 'eorEmployeeEmergencyContactId' && key != 'updateCount') && currentForm.isEmergencyContactFormEmpty == 1) {
					if (Ext.isEmpty(value)) {
	                    currentForm.isEmergencyContactFormEmpty = 1;
					} else {
						currentForm.isEmergencyContactFormEmpty = 0;
					}
				}
			});
			
			if (Ext.isEmpty(currentForm.eorEmployeeEmergencyContactDto.eorEmployeeEmergencyContactId) && currentForm.isEmergencyContactFormEmpty == 1) {
				delete currentForm.eorEmployeeEmergencyContactDto;
			}
			
		if (me.lookupReference('eorEmployeeDataForm').isValid() && me.isEorEmployeeDataValid() && me.isEorEmployeePAddress() && me.isEorEmployeeW4FedValid() && me.isEmployeeTypeCorp() && me.isEorEmployeeEmergencyContactValid()) {
				if (mailingAddressIsLatest && me.lookupReference('mailingAddressLine1').getValue().trim().length != 0) {
					if (me.isEorEmployeeMailingAddress()) {
						return false;
					}
				}
				currentForm.eorId = eorId;
				currentForm.ssn = me.lookupReference('txtEmployeeDataSSN').getValue();
				currentForm.lastName = me.lookupReference('txtLastName').getValue();
				currentForm.firstName = me.lookupReference('txtFirstName').getValue();
				currentForm.alternateEmployeeID = me.lookupReference('txtAlternateID').getValue();
				currentForm.employeeStatus = me.lookupReference('cmbEmployeeStatus').getValue();
				//currentForm.employeeStatus = corpStatus != "" ? corpStatus : me.lookupReference('cmbEmployeeStatus').getValue();
				currentForm.employeeTypeId = me.lookupReference('cmbEorDataEmployeeType').getValue();
				currentForm.eorHireDate = me.lookupReference('dtEorHireDate').getRawValue();
				currentForm.employeeType = me.lookupReference('cmbEorDataEmployeeType').getSelectedRecord().get('employeeType');
				currentForm.clientEmployeeAlternateID = me.lookupReference('tfClientEmployeeAlternateID').getValue();
				
				//w4 federal
				currentForm.w4FederalFilingStatus = me.lookupReference('cmbFilingStatus').getValue();
				currentForm.w4FederalNumAllowances = me.lookupReference('nfNumAllowances').getValue();
				currentForm.w4FederalExemptExpiry = me.lookupReference('dtExemptExpiry').getRawValue();
				currentForm.w4FederalIsFwtExempt = me.lookupReference('cbFwtExempt').getValue() == true ? 1 : 0;
				currentForm.w4FederalIsSuiResState = me.lookupReference('cbSuiResState').getValue() == true ? 1 : 0;
				currentForm.w4FederalIsSpecifySuiState = me.lookupReference('cbSpecifySuiState').getValue() == true ? 1 : 0;
				currentForm.w4FederalSuiState = me.lookupReference('cmbSuiState').getValue();
				currentForm.w4FederalAdditionalWh = me.lookupReference('nfAdditionalWh').getValue();
				currentForm.eorEmployeeW4FederalId = me.lookupReference('eorEmployeeW4FederalId').getValue();
				
				//current w4 federal
				currentForm.currentW4FederalFilingStatus = me.lookupReference('cmbCurrentFilingStatus').getValue();
				currentForm.currentW4FederalExemptExpiry = me.lookupReference('dtCurrentExemptExpiry').getRawValue();
				currentForm.currentW4FederalIsFwtExempt = me.lookupReference('cbCurrentFwtExempt').getValue() == true ? 1 : 0;
				currentForm.currentW4FederalIsSuiResState = me.lookupReference('cbCurrentSuiResState').getValue() == true ? 1 : 0;
				currentForm.currentW4FederalIsSpecifySuiState = me.lookupReference('cbCurrentSpecifySuiState').getValue() == true ? 1 : 0;
				currentForm.currentW4FederalSuiState = me.lookupReference('cmbCurrentSuiState').getValue();
				currentForm.currentW4FederalIsMultipleJobs = me.lookupReference('nfMultipleJobs').getValue() == true ? 1 : 0;
				currentForm.currentW4FederalExtraWithholding = me.lookupReference('nfExtraWithholding').getValue();
				currentForm.currentW4FederalDependentAmounts = me.lookupReference('nfCurrentDependentAmount').getValue();
				currentForm.currentW4FederalOtherIncome = me.lookupReference('nfCurrentOtherIncome').getValue();
				currentForm.currentW4FederalDeductions = me.lookupReference('nfCurrentDeductions').getValue();
				currentForm.eorEmployeeCurrentW4FederalId = me.lookupReference('eorEmployeeCurrentW4FederalId').getValue();
				currentForm.currentW4FederalIsIrsStatusLock = me.lookupReference('rfLookIRSStatus').getValue() == true ? 1 : 0;
				
				if (me.prevIrsStatusLock != null && me.prevIrsStatusLock != currentForm.currentW4FederalIsIrsStatusLock) {
					if (!currentW4FederalIsLatest) {
						if (currentForm.eorEmployeeCurrentW4FederalId == null || currentForm.eorEmployeeCurrentW4FederalId == '') {
							w4FederalIsLatest = true;
							currentForm.w4FederalIsIrsStatusLock = me.lookupReference('rfLookIRSStatus').getValue() == true ? 1 : 0;
						} else {
							currentW4FederalIsLatest = true;
						}
					}
				}
				
				currentForm.deleted = 0;
				currentForm.employeeDeleted = 0;
				if (currentForm.isPayToAgent == 0) {
					currentForm.agentId = '';
				}
				if (currentForm.isSsnVerified == "" || me.lookupReference('unlockSSN').getValue()) {
					currentForm.isSsnVerified = 0;
				} else if (me.lookupReference('lockSSN').getValue()) {
					currentForm.isSsnVerified = 1;
				}
				currentForm.permanentAddressIsLatest = permanentAddressIsLatest ? 1 : 0;
				currentForm.mailingAddressIsLatest = mailingAddressIsLatest ? 1 : 0;
				currentForm.w4FederalIsLatest = w4FederalIsLatest ? 1 : 0;
				currentForm.currentW4FederalIsLatest = currentW4FederalIsLatest ? 1 : 0;
				currentForm.updateUser = Helper.getLoginUserId();
				if (Ext.util.Format.date(new Date(), 'Y-m-d') >= '2020-01-01') {
					currentForm.w4FederalIsLatest = 0;
				}
				if (me.lookupReference('isDirectDepositCb')) {
					currentForm.isDirectDeposit = me.lookupReference('isDirectDepositCb').getValue() ? 1 : 0;
				}
				currentForm.paystubNotificationOptIn = me.lookupReference('paystubNotification').getValue() ? 1 : 0;
				currentForm.isPaperlessW2OptIn = me.lookupReference('isPaperlessW2').getValue() ? 1 : 0;
				if (Helper.getLoginData().userRoles != null && Helper.getLoginData().userRoles.includes('OPERATIONS_Coord')) {
					if (me.prevEorEmployeeData != null && me.prevEorEmployeeData.employeeStatus != currentForm.employeeStatus) {
						if (!((me.prevEorEmployeeData.employeeStatus == 'D' || me.prevEorEmployeeData.employeeStatus == 'P') && currentForm.employeeStatus == 'A')) {
							Ext.Msg.alert('Error', 'Client Coordinator can only update employees with Draft or Pending status to Active.');
							return;
						}
					}
				}
				this.showProgressWindow('Updating, please wait...', 'Updating...');

				Ext.Ajax.request({
					url : 'eorEmployeeController/saveOrUpdateEorEmployeeData',
					timeout : 600000,
					method : 'POST',
					jsonData : currentForm,
					success : function(response) {
						try {
							var record = Ext.decode(response.responseText);
							Ext.MessageBox.hide();
							me.deleteCorpState = [];
							if (record.newEorEmployee) {
								me.lookupReference('txtEorEmployeeId').setValue(record.eorEmployeeId);
								var eorMsg = 'A new EOR employee has been created.';
								if (record.message != null) {
									eorMsg = 'A new EOR employee has been created, but ' + record.message;
								}
								Ext.Msg.show({
									title : 'Info',
									msg : eorMsg,
									buttons : Ext.Msg.OK,
									icon : Ext.Msg.INFO,
									fn : function(btn) {
										if (btn === 'ok') {
											me.onReloadEmployeeBtnClick();
											var currentEmployee = record.lastName + ', ' + record.firstName + ' : ' + record.ssn.substring(0, 3) + '-' + record.ssn.substring(3, 5) + '-' + record.ssn.substring(5, 9);
											me.lookupReference('txtEorEmployeeId').setValue(record.eorEmployeeId);
											me.lookupReference('dspCurrentEmployee').setValue(currentEmployee);
											if (record.employeeTypeId == 2) {
												var currentCorporation = record.eorEmployeeCorporationDto.corpName + ' : ' + record.eorEmployeeCorporationDto.fedId
												me.lookupReference('dspCurrentCorporation').setValue(currentCorporation);
											}
										}
									}
								});
							} else {
								if (record.message != null) {
									Ext.Msg.show({
										title : 'Info',
										msg : record.message,
										icon : Ext.Msg.INFO,
										buttons : Ext.Msg.OK
									});
								} else {
									Ext.Msg.show({
										title : 'Info',
										msg : 'Eor Employee Updated Successfully',
										buttons : Ext.Msg.OK,
										icon : Ext.Msg.INFO,
										fn : function(btn) {
											if (btn === 'ok') {
												me.onReloadEmployeeBtnClick();
											}
										}
									});
								}
							}
							me.lookupReference('onReloadEmployeeBtn').setDisabled(false);
							me.lookupReference('tbDeleteBtn').setDisabled(false);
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
		}
	},

	isEorEmployeeDataValid : function(btn) {
		var me = this;
		var txtEmployeeSSN = me.lookupReference('txtEmployeeDataSSN');
		var txtLastName = me.lookupReference('txtLastName');
		var txtFirstName = me.lookupReference('txtFirstName');
		var employeeCitizen = me.lookupReference('cmbEmployeeCitizen');
		var eorEmployeeType = me.lookupReference('cmbEorDataEmployeeType');
		var employeeStatus = me.lookupReference('cmbEmployeeStatus');
		var termDate = me.lookupReference('dtTermDate');
		var nraExpiryDate = me.lookupReference('dfNraExpiryDate');
		var cbPayToAgent = me.lookupReference('cbPayToAgent');
		var nfAgentNumber = me.lookupReference('nfAgentNumber');

		if (!me.isClientRehireValid()) {
			return false;
		}
		var ssn = txtEmployeeSSN.getValue().replace(/-/g, "");
		var regExp = /^\d{9}$/;
		var re = /^[-_a-zA-Z.\-']+(\s+[-_a-zA-Z.\-']+)*$/;
		if (!regExp.test(ssn)) {
			Helper.showMessage('Employee Data Error', "You must have a valid SSN to proceed.", null, Ext.MessageBox.INFO);
			txtEmployeeSSN.focus();
			return false;
		}
		if ((txtEmployeeSSN.getValue().substring(0, 1) == '9')) {
			Helper.showMessage('Employee Data Error', "Employee cannot be saved with SSN starts with 9.", null, Ext.MessageBox.INFO);
			txtEmployeeSSN.focus();
			return false;
		}
		if (!((employeeCitizen.getValue() == 'N') && (eorEmployeeType.getRawValue() == 'Foreigner - Only allowed for work outside US'))) {
			// Check if ssn starts with 000 or 666 or 00 or 123-45-6789
			if ((txtEmployeeSSN.getValue().substring(0, 3) == '000') || (txtEmployeeSSN.getValue().substring(0, 3) == '666')) {
				Helper.showMessage('Employee Data Error', "SSN should not contain 000/666 at 1-3 position", null, Ext.MessageBox.INFO);
				txtEmployeeSSN.focus();
				return false;
			}
			if (txtEmployeeSSN.getValue().substring(3, 5) == '00') {
				Helper.showMessage('Employee Data Error', "SSN should not contain 00 at 4-5 position", null, Ext.MessageBox.INFO);
				txtEmployeeSSN.focus();
				return false;
			}
			if (txtEmployeeSSN.getValue().substring(5, 9) == '0000') {
				Helper.showMessage('Employee Data Error', "SSN should not contain 0000 at 6-9 position", null, Ext.MessageBox.INFO);
				txtEmployeeSSN.focus();
				return false;
			}
			if (txtEmployeeSSN.getValue() == '123456789') {
				Helper.showMessage('Employee Data Error', "Invalid SSN 123-45-6789", null, Ext.MessageBox.INFO);
				txtEmployeeSSN.focus();
				return false;
			}
		}
		if (!re.test(txtLastName.getValue())) {
			Helper.showMessage('Employee Data Error', 'Last Name may only have characters A-Z , "-" , "." and " ' + "'" + ' "', null, Ext.MessageBox.INFO);
			txtLastName.focus();
			return false;
		}
		if (!re.test(txtFirstName.getValue())) {
			Helper.showMessage('Employee Data Error', 'First Name may only have characters A-Z , "-" , "." and " ' + "'" + ' "', null, Ext.MessageBox.INFO);
			txtFirstName.focus();
			return false;
		}
		// Check if Employee Status is 'Terminated' , must have a valid Term Date
		if ((employeeStatus.getValue() == "T") && Ext.isEmpty(termDate.getValue())) {
			Helper.showMessage('Employee Data Error', "You must have a valid Term Date if Employee Status is 'Terminated'.", null, Ext.MessageBox.INFO);
			termDate.focus();
			return false;
		}

		if (eorEmployeeType.getRawValue().startsWith("NRA")) {
			if (Ext.isEmpty(nraExpiryDate.getValue())) {
				Helper.showMessage('Employee Data Error', "NRA Expiry Date should be specified for NRA Employees.", null, Ext.MessageBox.INFO);
				nraExpiryDate.focus();
				return false;
			}
		}

		// Check if Employee Types for a Citizen or Green Card are "W2" or "Corp".
		if (((employeeCitizen.getValue() == 'C') || (employeeCitizen.getValue() == 'G')) && (eorEmployeeType.getRawValue() != 'W2 Employee') && (eorEmployeeType.getRawValue() != 'Corporation')) {
			Helper.showMessage('Employee Data Error', "The only valid Employee Types for a Citizen or Green Card are 'W2' or 'Corp'.", null, Ext.MessageBox.INFO);
			eorEmployeeType.focus();
			return false;
		}

		// Check if Employee Types for a Non-Res Alien start with "NRA..."
		if ((employeeCitizen.getValue() == 'A') && !eorEmployeeType.getRawValue().startsWith("NRA") && eorEmployeeType.getRawValue() != 'Corporation') {
			Helper.showMessage('Employee Data Error', "The only valid Employee Types for a Non-Res Alien start with 'NRA...'.", null, Ext.MessageBox.INFO);
			eorEmployeeType.focus();
			return false;
		}

		if ((employeeCitizen.getValue() == 'N') && (eorEmployeeType.getRawValue() != 'Corporation') && (!eorEmployeeType.getRawValue().startsWith('Foreigner'))) {
			Helper.showMessage('Employee Data Error', "The only valid Employee Types for a Non-Citizen is 'Corp' or 'Foreigner'.", null, Ext.MessageBox.INFO);
			eorEmployeeType.focus();
			return false;
		}

		var birthDate = me.lookupReference('dtEmployeeBirthDate').getValue();
		var hireDate = me.lookupReference('dtEorHireDate').getValue();

		if (Ext.util.Format.date(hireDate, 'Y-m-d') < Ext.util.Format.date(birthDate, 'Y-m-d')) {
			Helper.showMessage('Employee Data Error', "Hire date should not be before Birth date", null, Ext.MessageBox.INFO);
			me.lookupReference('dtEorHireDate').focus();
			return false;
		}

		// Check if Pay to Agent is selected so there must be a valid Agent Number.
		if (cbPayToAgent.getValue()) {
			if (Ext.isEmpty(nfAgentNumber.getValue())) {
				Helper.showMessage('Employee Data Error', "Pay to Agent is selected so there must be a valid Agent Number.", null, Ext.MessageBox.INFO);
				nfAgentNumber.focus();
				return false;
			}
		}
		if (employeeStatus.getValue() == "P" && eorEmployeeType.getValue()!=2) {
			Helper.showMessage('Employee Data Error', "Pending status is only allowed for CORP.", null, Ext.MessageBox.INFO);
			return false;
		}
		return true;
	},
	
	isEorEmployeeEmergencyContactValid : function( ) {
		var me = this;
		var txtName = me.lookupReference('emergencyName');
		var txtAddress1  = me.lookupReference('emergencyAddress1');
		var txtAddress2 = me.lookupReference('emergencyAddress2');
		var txtCity = me.lookupReference('emergencyCity');
		var txtZip = me.lookupReference('emergencyZip');
		var txtMiddileinitial = me.lookupReference('emergencyMiddileinitial');
		var txtDayphone = me.lookupReference('emergencyDayphone');
		var txtMobilephone = me.lookupReference('emergencyMobilephone');
		var txtHomephone = me.lookupReference('emergencyHomephone');
		var txtRelationship = me.lookupReference('emergencyRelationship');
		var txtstateEmergencyCombo = me.lookupReference('stateEmergencyCombo');
		var countryValue = me.lookupReference('cmbEorEmergencyCountry');
		var regExp1 = /^\d{5}$/;
		var regExp2 = /^\d{5}-\d{4}$/;
		
		if(!(Ext.isEmpty(txtZip.getValue()))){	
			if (!(regExp1.test(txtZip.getValue().trim()) || regExp2.test(txtZip.getValue().trim()))) {
				Helper.showMessage( 'Emergency Contact Data Error',"Zip is not valid ", null, Ext.MessageBox.INFO);
				txtZip.focus();
				return false;
			}
			if ((txtZip.getValue().toString().trim().length < 5)) {
				Helper.showMessage('Zip Error', 'Zip code should be at least of 5 digits', null, Ext.MessageBox.ERROR);
				txtZip.focus();
				return false;
			}
		}		
		if(!(Ext.isEmpty(txtAddress1.getValue()))||!(Ext.isEmpty(txtAddress2.getValue()))||!(Ext.isEmpty(txtCity.getValue()))||!(Ext.isEmpty(txtZip.getValue()))
				||!(txtMiddileinitial== null)||!(Ext.isEmpty(txtDayphone.getValue()))||!(Ext.isEmpty(txtMobilephone.getValue()))||!(Ext.isEmpty(txtHomephone.getValue()))
				||!(Ext.isEmpty(txtRelationship.getValue()))||!(Ext.isEmpty(txtstateEmergencyCombo.getValue()))||!(Ext.isEmpty(countryValue.getValue())))
			{
				if (Ext.isEmpty(txtName.getValue())) {
					Helper.showMessage('Emergency Contact Data Error', "Name cannot be blank", null, Ext.MessageBox.INFO);
					txtLastName.focus();
					return false;
				}
				if(!(me.lookupReference('eorEmployeeEmergencyContactForm').isValid())){
					return false;
				}
				
			}

		if(!(me.lookupReference('eorEmployeeEmergencyContactForm').isValid())){
			return false;
		}
		  return true;
	},

	isEorEmployeePAddress : function() {
		var me = this;
		var regExp1 = /^\d{5}$/;
		var regExp2 = /^\d{5}-\d{4}$/;
		var countryValue = me.lookupReference('pCountry');
		var stateValue = me.lookupReference('stateCombo');
		var zipValue = me.lookupReference('pZip');

		if (countryValue.getValue() == null) {
			Helper.showMessage('Permanent Address Data Error', 'Country must not be blank.', null, Ext.MessageBox.ERROR);
			countryValue.focus();
			return false;
		}
		if ((countryValue.getValue() == 'US' || countryValue.getValue() == 'USA') && !(regExp1.test(zipValue.getValue().trim()) || regExp2.test(zipValue.getValue().trim()))) {
			Helper.showMessage('Permanent Address Data Error', 'Zip is not valid for a ' + countryValue.getRawValue() + ' address.', null, Ext.MessageBox.ERROR);
			zipValue.focus();
			return false;
		}
		if ((countryValue.getValue() == 'US' || countryValue.getValue() == 'CA') && stateValue.getValue() == null) {
			Helper.showMessage('Permanent Address Data Error', 'State must not be blank.', null, Ext.MessageBox.ERROR);
			stateValue.focus();
			return false;
		}
		if ((countryValue.getValue() == 'US') && (Ext.isEmpty(zipValue.getValue()) || zipValue.getValue().toString().trim().length < 5)) {
			Helper.showMessage('Zip Error', 'Zip code should be at least of 5 digits', null, Ext.MessageBox.ERROR);
			zipValue.focus();
			return false;
		}
		return true;
	},

	isEorEmployeeMailingAddress : function() {
		var me = this;
		var regExp1 = /^\d{5}$/;
		var regExp2 = /^\d{5}-\d{4}$/;
		var mailingAddressLine1 = me.lookupReference('mailingAddressLine1');
		var countryValue = me.lookupReference('mailingCountry');
		var stateValue = me.lookupReference('stateComboMailing');
		var zipValue = me.lookupReference('mailingZip');
		var cityValue = me.lookupReference('mailingCity');

		if (Ext.isEmpty(mailingAddressLine1.getValue()) && mailingAddressLine1.getValue().trim().length == 0) {
			Helper.showMessage('Mailing Address Data Error', 'Address 1 must not be blank.', null, Ext.MessageBox.ERROR);
			mailingAddressLine1.focus();
			return true;
		}
		if (Ext.isEmpty(cityValue.getValue()) && cityValue.getValue().trim().length == 0) {
			Helper.showMessage('Mailing Address Data Error', 'City must not be blank.', null, Ext.MessageBox.ERROR);
			cityValue.focus();
			return true;
		}
		if ((countryValue.getValue() == 'US' || countryValue.getValue() == 'CA') && stateValue.getRawValue().trim().length == 0) {
			Helper.showMessage('Mailing Address Data Error', 'State must not be blank.', null, Ext.MessageBox.ERROR);
			stateValue.focus();
			return true;
		}
		if ((countryValue.getValue() == 'US' || countryValue.getValue() == 'USA') && !(regExp1.test(zipValue.getValue().trim()) || regExp2.test(zipValue.getValue().trim()))) {
			Helper.showMessage('Mailing Address Data Error', 'Zip is not valid for a ' + countryValue.getRawValue() + ' address.', null, Ext.MessageBox.ERROR);
			zipValue.focus();
			return true;
		}
		if ((countryValue.getValue() == 'US') && (Ext.isEmpty(zipValue.getValue()) || zipValue.getValue().toString().trim().length < 5)) {
			Helper.showMessage('Zip Error', 'Zip code should be at least of 5 digits', null, Ext.MessageBox.ERROR);
			zipValue.focus();
			return true;
		}
		if ((Ext.isEmpty(mailingAddressLine1.getValue()) && mailingAddressLine1.getValue().toString().trim().length == 0) && (me.lookupReference('isMailingActive').getValue())) {
			Helper.showMessage('Mailing Address Data Error', 'A valid Mailing Address is required if Is Active is checked.', null, Ext.MessageBox.ERROR);
			mailingAddressLine1.focus();
			return true;
		}
		return false;
	},

	isClientRehireValid : function() {
		var me = this;
		var clientId = me.lookupReference('clientRehireCombo').getValue();
		var hireDate = me.lookupReference('dtEorHireDate').getValue();
		var rehireDate = me.lookupReference('dtRehireDate');
		var clientHireDate = me.lookupReference('dfClientHireDate');

		if (clientId != null && clientId != '') {
			if (rehireDate.getValue() != null) {
				if (clientHireDate.getValue() == null) {
					Helper.showMessage('Employee Data Error', "Re Hire date is invalid without Client hire date.", null, Ext.MessageBox.INFO);
					clientHireDate.focus();
					return false;
				}
			}

			if (clientHireDate.getValue() != null) {
				if (((new Date(clientHireDate.getValue()).getTime() - new Date().getTime()) / (1000 * 60 * 60 * 24) > 30)) {
					Helper.showMessage('Employee Data Error', "Client hire date Cannot be after 30 days from today", null, Ext.MessageBox.INFO);
					clientHireDate.focus();
					return false;
				}
			}

			if (clientHireDate.getValue() != null && hireDate != null) {
				if (clientHireDate.getValue() < hireDate) {
					Helper.showMessage('Employee Data Error', "Client-Hire Date must be Same/After EOR Hire Date.", null, Ext.MessageBox.INFO);
					clientHireDate.focus();
					return false;
				}
			}

			if (clientHireDate.getValue() != null && rehireDate.getValue() != null) {
				if (((new Date(rehireDate.getValue()).getTime() - new Date(clientHireDate.getValue()).getTime()) / (1000 * 60 * 60 * 24) < 30)) {
					Helper.showMessage('Employee Data Error', "Rehire date must be after 30 days of client hire date.", null, Ext.MessageBox.INFO);
					rehireDate.focus();
					return false;
				}
			}
		} else {
			return true;
		}
		return true;
	},

	isEorEmployeeW4FedValid : function(btn) {
		var me = this;
		var cmbFilingStatus = me.lookupReference('cmbFilingStatus');
		var cbSpecifySuiState = me.lookupReference('cbSpecifySuiState');
		var cmbSuiState = me.lookupReference('cmbSuiState');
		var birthDate = me.lookupReference('dtEmployeeBirthDate').getValue();
		var cmbEorDataEmployeeType = me.lookupReference('cmbEorDataEmployeeType').getRawValue();

		var nowDate = new Date();
		var past = new Date(birthDate);
		var nowYear = nowDate.getFullYear();
		var pastYear = past.getFullYear();
		var age = nowYear - pastYear;

		var dayCount = 0;

		while (nowDate >= past) {
			dayCount++;
			past.setDate(past.getDate() + 1);
		}

		if (age <= 12 && dayCount < 4384) {
			if (cmbFilingStatus.getRawValue() == 'Married') {
				if ((cmbEorDataEmployeeType != null) && (cmbEorDataEmployeeType != 'NRA - FWT Exempt (8233 on file)') && (cmbEorDataEmployeeType != 'NRA - FWT & SSEC/Medi Exempt (8233 & Totalization Agreement on file)')
						&& (cmbEorDataEmployeeType != 'NRA Student visa - FWT @ 14% SSEC/MEDI/FUTA/SUTA/SDI Exempt') && (cmbEorDataEmployeeType != 'Foreigner - Only allowed for work outside US')) {
					Helper.showMessage('W4 Federal Data Error', "Age is less than 12 so status must be single.", null, Ext.MessageBox.INFO);
					cmbFilingStatus.focus();
					return false;
				}

			}
		} else if (age <= 18 && dayCount < 6575) {
			if (cmbFilingStatus.getRawValue() == 'Married') {
				Helper.showMessage('Info', "Maritial status is Married and employee age is less than 18, Please verify.", null, Ext.MessageBox.INFO);
				cmbFilingStatus.focus();
				return false;
			}
		}
		if ((cbSpecifySuiState.getValue() == 1) && (cmbSuiState.getValue() == null)) {
			Helper.showMessage('W4 Federal Data Error', "Sui State must be a valid state if Specify Sui State is checked.", null, Ext.MessageBox.INFO);
			cmbSuiState.focus();
			return false;
		}
		if ((me.lookupReference('cbFwtExempt').getValue() == 1) && (me.lookupReference('dtExemptExpiry').getValue() == null)) {
			Helper.showMessage('W4 Federal Data Error', "Exempt Expiry must be a valid date if Is FWT Exempt is checked.", null, Ext.MessageBox.INFO);
			me.lookupReference('dtExemptExpiry').focus();
			return false;
		}
		return true;
	},

	isEorEmployeeCurrentW4FedValid : function(btn) {
		var me = this;
		var cmbCurrentFilingStatus = me.lookupReference('cmbCurrentFilingStatus');
		var cbCurrentSpecifySuiState = me.lookupReference('cbCurrentSpecifySuiState');
		var cmbCurrentSuiState = me.lookupReference('cmbCurrentSuiState');
		var birthDate = me.lookupReference('dtEmployeeBirthDate').getValue();
		var cmbEorDataEmployeeType = me.lookupReference('cmbEorDataEmployeeType').getRawValue();

		var nowDate = new Date();
		var past = new Date(birthDate);
		var nowYear = nowDate.getFullYear();
		var pastYear = past.getFullYear();
		var age = nowYear - pastYear;

		var dayCount = 0;

		while (nowDate >= past) {
			dayCount++;
			past.setDate(past.getDate() + 1);
		}

		if (age <= 12 && dayCount < 4384) {
			if (cmbCurrentFilingStatus.getRawValue() == 'Married') {
				if ((cmbEorDataEmployeeType != null) && (cmbEorDataEmployeeType != 'NRA - FWT Exempt (8233 on file)') && (cmbEorDataEmployeeType != 'NRA - FWT & SSEC/Medi Exempt (8233 & Totalization Agreement on file)')
						&& (cmbEorDataEmployeeType != 'NRA Student visa - FWT @ 14% SSEC/MEDI/FUTA/SUTA/SDI Exempt') && (cmbEorDataEmployeeType != 'Foreigner - Only allowed for work outside US')) {
					Helper.showMessage('Current W4 Federal Data Error', "Age is less than 12 so status must be single.", null, Ext.MessageBox.INFO);
					cmbCurrentFilingStatus.focus();
					return false;
				}

			}
		} else if (age <= 18 && dayCount < 6575) {
			if (cmbCurrentFilingStatus.getRawValue() == 'Married') {
				Helper.showMessage('Info', "Maritial status is Married and employee age is less than 18, Please verify.", null, Ext.MessageBox.INFO);
				cmbCurrentFilingStatus.focus();
				return false;
			}
		}
		if ((cbCurrentSpecifySuiState.getValue() == 1) && (cmbCurrentSuiState.getValue() == null)) {
			Helper.showMessage('Current W4 Federal Data Error', "Sui State must be a valid state if Specify Sui State is checked.", null, Ext.MessageBox.INFO);
			cbCurrentSpecifySuiState.focus();
			return false;
		}
		if ((me.lookupReference('cbCurrentFwtExempt').getValue() == 1) && (me.lookupReference('dtCurrentExemptExpiry').getValue() == null)) {
			Helper.showMessage('Current W4 Federal Data Error', "Exempt Expiry must be a valid date if Is FWT Exempt is checked.", null, Ext.MessageBox.INFO);
			me.lookupReference('dtCurrentExemptExpiry').focus();
			return false;
		}
		return true;
	},

	isMinor : function() {
		var me = this;
		var birthDate = me.lookupReference('dtEmployeeBirthDate').getValue();
		if (birthDate == null) {
			return false;
		}
		var minor = me.subYears(new Date(), 18);
		if (Ext.util.Format.date(birthDate, 'Y-m-d') > minor) {
			return true;
		}
		return false;
	},

	addYears : function(fromDate, years) {
		var year = parseInt(Ext.util.Format.date(fromDate, 'Y'));
		var month = Ext.util.Format.date(fromDate, 'm');
		var day = Ext.util.Format.date(fromDate, 'd');

		year = year + years;
		var newDate = year + "-" + month + "-" + day;
		return Ext.util.Format.date(newDate, 'Y-m-d');
	},

	subYears : function(fromDate, years) {
		var year = parseInt(Ext.util.Format.date(fromDate, 'Y'));
		var month = Ext.util.Format.date(fromDate, 'm');
		var day = Ext.util.Format.date(fromDate, 'd');

		year = year - years;
		var newDate = year + "-" + month + "-" + day;
		return Ext.util.Format.date(newDate, 'Y-m-d');
	},

	onFilingComboSelect : function(cmb, record, eOpts) {
		var me = this;
		var cmbFilingStatus = me.lookupReference('cmbFilingStatus');
		var birthDate = me.lookupReference('dtEmployeeBirthDate').getValue();
		var cmbEorDataEmployeeType = me.lookupReference('cmbEorDataEmployeeType').getRawValue();

		var nowDate = new Date();
		var past = new Date(birthDate);
		var nowYear = nowDate.getFullYear();
		var pastYear = past.getFullYear();
		var age = nowYear - pastYear;

		var dayCount = 0;

		while (nowDate >= past) {
			dayCount++;
			past.setDate(past.getDate() + 1);
		}

		if (age <= 12 && dayCount < 4384) {
			if (cmb.getRawValue() == 'Married') {
				if ((cmbEorDataEmployeeType != null) && (cmbEorDataEmployeeType != 'NRA - FWT Exempt (8233 on file)') && (cmbEorDataEmployeeType != 'NRA - FWT & SSEC/Medi Exempt (8233 & Totalization Agreement on file)')
						&& (cmbEorDataEmployeeType != 'NRA Student visa - FWT @ 14% SSEC/MEDI/FUTA/SUTA/SDI Exempt') && (cmbEorDataEmployeeType != 'Foreigner - Only allowed for work outside US')) {
					Helper.showMessage('W4 Federal Data Error', "Age is less than 12 so status must be single.", null, Ext.MessageBox.INFO);
					cmbFilingStatus.focus();
				}
			}
		} else if (age <= 18 && dayCount < 6575) {
			if (cmb.getRawValue() == 'Married') {
				Helper.showMessage('Info', "Maritial status is Married and employee age is less than 18, Please verify.", null, Ext.MessageBox.INFO);
				cmbFilingStatus.focus();
			}
		}
	},

	// Reseting the form
	onClearBtnClick : function(btn) {
		var me = this;
		Ext.Msg.show({
			title : 'Confirm',
			msg : 'Are you sure you want to clear this data?',
			buttons : Ext.Msg.YESNO,
			icon : Ext.Msg.QUESTION,
			fn : function(btn) {
				if (btn === 'yes') {
					me.clearFormData(me, true);
				} else {
					return;
				}
			}
		});
	},

	clearFormData : function(me, isClearHeader) {
		me.lookupReference('txtEorEmployeeId').reset();
		me.lookupReference('eorEmployeeDataForm').reset();
		me.lookupReference('dspCurrentEmployee').reset();
		me.lookupReference('dspCurrentCorporation').reset();
		//reset eor employee font color
		me.lookupReference('eorEmployeeDataForm').getEl().setCls('');
		me.lookupReference('eorEmployeeDataNoteForm').reset();
		me.lookupReference('mailingAddressPanel').collapse();
		me.clearUnlockSSN();
		me.lookupReference('txtEmployeeDataSSN').enable();
		me.lookupReference('txtLastName').enable();
		me.lookupReference('txtFirstName').enable();
		me.lookupReference('txtAlternateID').enable();
		me.lookupReference('calculateByCmb').disable();
		me.lookupReference('calculateOnCmb').disable();
		me.lookupReference('tfClientEmployeeAlternateID').disable();
		me.prevMailingAddress = null;
		me.prevPermanentAddress = null;
		me.prevW4Federal = null;
		me.prevCurrentW4Federal = null;
		me.eorEmployeeDataDetail = null;
		me.prevLOIData = null;
		me.prevEorEmployeeData = null;
		me.lookupReference('onReloadEmployeeBtn').setDisabled(true);
		me.lookupReference('tbDeleteBtn').setDisabled(true);
		me.getStore('eorEmployeeDataNoteList').removeAll();
		me.lookupReference('eorEmployeeEmergencyContactForm').reset();
		me.lookupReference('stateW4Cmb').reset();
		me.lookupReference('addEorEmployeeDataNote').disable();
		me.lookupReference('clearEorEmployeeDataNote').disable();

		var isDirectDepositCb = me.lookupReference('isDirectDepositCb');
		if (isDirectDepositCb) {
			isDirectDepositCb.setValue(0);
		}

		if (!me.lookupReference('garnishmentsTab').tab.isHidden()) {
			me.onClearEorEmployeeGarnishmentBtnClick();
			me.onClearEorEmployeeGarnishmentNoteBtnClick();
		}
		if (!me.lookupReference('deductionsTab').tab.isHidden()) {
			me.onClearEorEmployeeDeductionBtnClick();
			me.onClearEorEmployeeDeductionNoteBtnClick();
		}
		if (!me.lookupReference('directDepositTab').tab.isHidden()) {
			me.onClearEorEmployeeDirectDepositBtnClick();
			me.onClearEorEmployeeDirectDepositNoteBtnClick();
		}

		me.getStore('eorEmployeeClientListTab').removeAll();
		me.lookupReference('cmbEmployeeStatus').enable();
		me.lookupReference('cmbEorDataEmployeeType').enable();
		me.lookupReference('dtEorHireDate').enable();

		var eorEmployeeCorporation = me.lookupReference('eorEmployeeCorporation');
		var eorEmployeeTabPanel = me.lookupReference('eorEmployeeTabPanel');
		if (eorEmployeeCorporation != undefined) {
			me.lookupReference('eorEmployeeCorporationForm').reset();
			eorEmployeeTabPanel.remove(eorEmployeeCorporation, true);
		}
		if (eorEmployeeTabPanel != undefined) {
			me.onClearEorEmployeeMinorTrustFundBtnClick();
			me.onClearEorEmployeeMinorTrustFundNoteBtnClick();
			me.lookupReference('eorEmployeeTrustFundTab').tab.hide();
		}
		if (isClearHeader) {
			me.lookupReference('eorEmployeeHeaderForm').reset();
			me.lookupReference('txtSSN').focus();
		}
		eorEmployeeTabPanel.setActiveTab(me.lookupReference('eorEmployeeData'), true);

		me.getStore('stateComboList').filter('iso', 'US');
		me.getStore('stateComboMailingList').filter('iso', 'US');
		me.getStore('EmergencyContactstateComboList').filter('iso', '');
	},

	isHireBrithEqual : function() {
		var me = this;
		var birthDate = me.lookupReference('dtEmployeeBirthDate').getValue();
		var hireDate = me.lookupReference('dtEorHireDate').getValue();
		if (Ext.util.Format.date(hireDate, 'Y-m-d') == null) {
			return false;
		}
		if (me.lookupReference('dtEorHireDate').getValue() != null) {
			if (Ext.util.Format.date(hireDate, 'Y-m-d') == Ext.util.Format.date(birthDate, 'Y-m-d')) {
				return true;
			}
		}
		return false;
	},

	doBirthDateHireDateCheck : function() {
		var me = this;
		if (me.isHireBrithEqual()) {
			Helper.showMessage('Info', "Birth Date and Hire Date are Same", null, null);
		}
	},

	// to display Trust Fund Tab based on birth date age less than 18
	onBirthDateSelect : function(cmb, record, eOpts) {
		var me = this;
		var re = /^[0-9]{8}$/;
		var birthDate = me.lookupReference('dtEmployeeBirthDate').getValue();
		var nowDate = new Date();
		var today = new Date();
		var past = new Date(birthDate);
		var nowYear = nowDate.getFullYear();
		var pastYear = past.getFullYear();
		var age = nowYear - pastYear;
		var dayCount = 0;
		
		while (nowDate >= past) {
			dayCount++;
			past.setDate(past.getDate() + 1);
		}
		var dtEmployeeBirthDate = me.lookupReference('dtEmployeeBirthDate');
		var eorEmployeeTrustFundTab = me.lookupReference('eorEmployeeTrustFundTab');

		var rawValue = dtEmployeeBirthDate.getRawValue().trim();
		if (/^\d{8}$/.test(rawValue)) {
			var mm = rawValue.substring(0, 2);
			var dd = rawValue.substring(2, 4);
			var yyyy = rawValue.substring(4, 8);
			var formatted = yyyy + "-" + mm + "-" + dd;
			dtEmployeeBirthDate.setRawValue(formatted);
			birthDate = new Date(formatted);
		}
		// Case 2: MM/DD/YYYY (slashes)
		else if (/^\d{2}\/\d{2}\/\d{4}$/.test(rawValue)) {
			birthDate = new Date(rawValue);
		}
		// Case 3: YYYY-MM-DD (dashes)
		else if (/^\d{4}-\d{2}-\d{2}$/.test(rawValue)) {
			var parts = rawValue.split("-");
			var yyyy = parts[0], mm = parts[1], dd = parts[2];
			var formatted = yyyy + "-" + mm + "-" + dd;
			dtEmployeeBirthDate.setRawValue(formatted);
			birthDate = new Date(formatted);
		}
		if (dtEmployeeBirthDate.getRawValue().length >= 10) {
			if (birthDate > nowDate) {
				Helper.showMessage('Error', 'Please enter a valid Date Of Birth', null, Ext.MessageBox.ERROR);
			} else if (me.isMinor(birthDate)) {
				Helper.showMessage('Info', 'This person is a minor!', null, null);
				if (Permission.isUserAuthorized('EorEmployeeMinorTrustFund_RW', null) || Permission.isUserAuthorized('EorEmployeeMinorTrustFund_RO', null)) {
					eorEmployeeTrustFundTab.tab.show();

					if (!Permission.isUserAuthorized('EorEmployeeMinorTrustFund_RW', null) && me.lookupReference('addEorEmployeeMinorTrustFund')) {
						me.lookupReference('addEorEmployeeMinorTrustFund').disable();
						me.lookupReference('deleteEorEmployeeMinorTrustFund').disable();
						me.lookupReference('addEorEmployeeMinorTrustFundNote').disable();
						me.lookupReference('deleteEorEmployeeMinorTrustFundNote').disable();
					}
				}
			} else {
				if (eorEmployeeTrustFundTab != undefined) {
					eorEmployeeTrustFundTab.tab.hide();
				}
			}
		}
		/*else if (re.test(dtEmployeeBirthDate.getRawValue()) && dtEmployeeBirthDate.getRawValue().length == 8) {
			if (age <= 18 && dayCount < 6575) {
				dtEmployeeBirthDate.focus();
				if(birthDate > nowDate){
					Helper.showMessage('Error', 'Please enter a valid Date Of Birth', null, Ext.MessageBox.ERROR);
				} else {
					Helper.showMessage('Info', 'This person is a minor!', null, null);
				}
				if (Permission.isUserAuthorized('EorEmployeeMinorTrustFund_RW', null) || Permission.isUserAuthorized('EorEmployeeMinorTrustFund_RO', null)) {
					eorEmployeeTrustFundTab.tab.show();

					if (!Permission.isUserAuthorized('EorEmployeeMinorTrustFund_RW', null) && me.lookupReference('addEorEmployeeMinorTrustFund')) {
						me.lookupReference('addEorEmployeeMinorTrustFund').disable();
						me.lookupReference('deleteEorEmployeeMinorTrustFund').disable();
						me.lookupReference('addEorEmployeeMinorTrustFundNote').disable();
						me.lookupReference('deleteEorEmployeeMinorTrustFundNote').disable();
					}
				}
			} else {
				if (eorEmployeeTrustFundTab != undefined) {
					eorEmployeeTrustFundTab.tab.hide();
				}
			}
		}*/
	},

	onBirthDateEnterKeyPressed : function(field, e) {
		var me = this;
		if (e.getKey() == e.TAB) {
			me.onBirthDateEnter(field);
		}
	},

	onBirthDateEnter : function(field) {
		var me = this;
		var birthDate = me.lookupReference('dtEmployeeBirthDate').getValue();

		var nowDate = new Date();
		var past = new Date(birthDate);
		var nowYear = nowDate.getFullYear();
		var pastYear = past.getFullYear();
		var age = nowYear - pastYear;
		var dayCount = 0;
		while (nowDate >= past) {
			dayCount++;
			past.setDate(past.getDate() + 1);
		}
		var dtEmployeeBirthDate = me.lookupReference('dtEmployeeBirthDate');
		var eorEmployeeTrustFundTab = me.lookupReference('eorEmployeeTrustFundTab');
		if (dtEmployeeBirthDate.getRawValue().length == 6) {
			if (age <= 18 && dayCount < 6575) {
				dtEmployeeBirthDate.focus();
				if(birthDate > nowDate){
					Helper.showMessage('Error', 'Please enter a valid Date Of Birth', null, Ext.MessageBox.ERROR);
				}else{
					Helper.showMessage('Info', 'This person is a minor!', null, null);
				}
				if (Permission.isUserAuthorized('EorEmployeeMinorTrustFund_RW', null) || Permission.isUserAuthorized('EorEmployeeMinorTrustFund_RO', null)) {
					eorEmployeeTrustFundTab.tab.show();

					if (!Permission.isUserAuthorized('EorEmployeeMinorTrustFund_RW', null) && me.lookupReference('addEorEmployeeMinorTrustFund')) {
						me.lookupReference('addEorEmployeeMinorTrustFund').disable();
						me.lookupReference('deleteEorEmployeeMinorTrustFund').disable();
						me.lookupReference('addEorEmployeeMinorTrustFundNote').disable();
						me.lookupReference('deleteEorEmployeeMinorTrustFundNote').disable();
					}
				}
			} else {
				if (eorEmployeeTrustFundTab != undefined) {
					eorEmployeeTrustFundTab.tab.hide();
				}
			}
		}	
	},

	onEmployeeStatusComboSelect : function(cmb, record, eOpts) {
		var me = this;
		var status = me.lookupReference('cmbEmployeeStatus').getValue();
		if (status == 'T') {
			me.lookupReference('dtTermDate').enable();
		} else {
			me.lookupReference('dtTermDate').disable();
		}
	},

	loadCorpUi : function(i) {
		var genericCorpState = Ext.create('Ext.form.Panel', {
			border : false,
			reference : 'eorEmployeeCorporationStateForm' + i,
			layout : {
				type : 'hbox',
				pack : 'start',
				align : 'stretch'
			},
			margin : '4 0 4 0',
			items : [{
				xtype : 'customtextfield',
				fieldLabel : 'eorEmployeeCorporationState Id',
				hidden : true,
				reference : 'eorEmployeeCorporationStateId' + i,
				name : 'eorEmployeeCorporationStateId',
				anchor : '70%'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'UpdateCount',
				hidden : true,
				reference : 'corpStateUpdateCount' + i,
				name : 'updateCount',
				anchor : '70%'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				valueField : 'state',
				displayField : 'name',
				queryMode : 'local',
				forceSelection : false,
				width : 150,
				margin : '0 0 0 10',
				bind : {
					store : '{stateList}'
				},
				listConfig : {
					minWidth : 200
				},
				reference : 'corpStateCombo' + i,
				name : 'state',
				listeners : {
					change: function (combo, newValue, oldValue, eOpts) {
							if(newValue == 'CA'){
								this.up('panel').items.getAt(4).enable();
							}else{
								this.up('panel').items.getAt(4).setValue('');
								this.up('panel').items.getAt(4).disable();
							}
					}
				}
			}, {
				xtype : 'customtextfield',
				margin : '0 0 0 10',
				width : 200,
				reference : 'corpStateRegistrationTxt' + i,
				name : 'stateRegistrationId'
			},{
				xtype : 'textfield',
				width : 200,
				margin : '0 0 0 10',
				name : 'eddRegistrationNumber',
				reference : 'eddRegistrationNumber'+ i,
				maxLength : 10,
				maskRe : /^[a-zA-Z0-9]+$/,
				emptyText: 'Enter CA EDD Registration Number',
				dataIndex : 'eddRegistrationNumber'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				valueField : 'statusId',
				displayField : 'corpStateStatus',
				emptyText : 'Pick from List',
				queryMode : 'local',
				forceSelection : true,
				width : 150,
				margin : '0 0 0 10',
				bind : {
					store : '{employeeCorpStateStatusList}'
				},
				reference : 'corpStatusCombo' + i,
				name : 'status',
				listeners: {
                    select: function(combo, record) {
						var panel = combo.up('panel');
						var effectiveDateField = panel.down('[reference=verificationEffectiveDate' + i + ']');
						var expiryDateField = panel.down('[reference=verificationExpiryDate' + i + ']');
                        if (record && record.get('statusId') === 'ACT' && effectiveDateField && expiryDateField) {
							var today = new Date();
							var nextYear = Ext.Date.add(today, Ext.Date.YEAR, 1);
							effectiveDateField.setValue(today);
							expiryDateField.setValue(nextYear);
                        } else if (effectiveDateField && expiryDateField) {
							effectiveDateField.setValue("");
							expiryDateField.setValue("");
						}
                    }
                }
			}, {
				xtype : 'datefield',
				margin : '0 0 0 10',
				width : 150,
				format : Helper.getDefaultDateFormat(),
				reference : 'verificationEffectiveDate' + i,
				name : 'verificationEffectiveDate',
				listeners: {
                    select: function(datefield, selectedDate) {
                        if (selectedDate) {
                            var panel = datefield.up('panel');
                            var expiryDateField = panel.down('[reference=verificationExpiryDate' + i + ']');
                            if (expiryDateField) {
                                var expiryDate = Ext.Date.add(selectedDate, Ext.Date.YEAR, 1);
                                expiryDateField.setValue(expiryDate);
                            }
                        }
                    }
                }
			}, {
				xtype : 'datefield',
				margin : '0 0 0 10',
				width : 150,
				format : Helper.getDefaultDateFormat(),
				reference : 'verificationExpiryDate' + i,
				name : 'verificationExpiryDate'
			}, {
				xtype : 'button',
				iconCls : 'delete-icon',
				tooltip : 'Clear State',
				value : i,
				margin : '0 0 0 3',
				listeners : {
					click : 'onCorpStateClearBtnClick'
				}
			}]
		});
		return genericCorpState;
	},

	onCorpStateClearBtnClick : function(btn) {
		var me = this;
		var i = btn.value;
		var corpState = me.lookupReference('eorEmployeeCorporationStateForm' + i).getValues();
		if (corpState.eorEmployeeCorporationStateId != "") {
			corpState.deleted = 1;
			me.deleteCorpState.push(corpState);
			me.lookupReference('eorEmployeeCorporationStateForm' + i).reset();
		} else {
			me.lookupReference('eorEmployeeCorporationStateForm' + i).reset();
		}

	},

	// to display Corp tab when employee type is CORP
	onEmployeeTypeComboSelect : function(cmb, record, eOpts) {
		var me = this;
		var employeeType = '';
		if (cmb.getSelectedRecord()) {
			employeeType = cmb.getSelectedRecord().get('employeeType');
		}
		var employeeCitizen = me.lookupReference('cmbEmployeeCitizen').getValue();
		var cmbFilingStatus = me.lookupReference('cmbFilingStatus');
		var nfNumAllowances = me.lookupReference('nfNumAllowances');
		var cbFwtExempt = me.lookupReference('cbFwtExempt');
		var dtExemptExpiry = me.lookupReference('dtExemptExpiry');
		
		var cmbCurrentFilingStatus = me.lookupReference('cmbCurrentFilingStatus');
		var cbCurrentFwtExempt = me.lookupReference('cbCurrentFwtExempt');
		var dtCurrentExemptExpiry = me.lookupReference('dtCurrentExemptExpiry');
		var cnfExtraWithholding = me.lookupReference('nfExtraWithholding');
		var nfMultipleJobs = me.lookupReference('nfMultipleJobs');
		var nfCurrentDependentAmount = me.lookupReference('nfCurrentDependentAmount');
		var nfCurrentOtherIncome = me.lookupReference('nfCurrentOtherIncome');
		var nfCurrentDeductions = me.lookupReference('nfCurrentDeductions');
		var cbCurrentSuiResState = me.lookupReference('cbCurrentSuiResState');
		var cbCurrentSpecifySuiState = me.lookupReference('cbCurrentSpecifySuiState');
		var cmbCurrentSuiState = me.lookupReference('cmbCurrentSuiState');
		var nrfExtraWithholding = me.lookupReference('nfExtraWithholding');

		if (employeeType === 'CORP') { // When Corp is selected
			me.lookupReference('eorEmployeeTabPanel').insert(3, Ext.create('CapsPay.view.mainview.eor.eoremployee.EorEmployeeCorporation', {
				title : 'Corp',
				reference : 'eorEmployeeCorporation',
				listeners: {
					afterrender: function(tab) {
						var phoneField1 = tab.down('[name=phone1]');
						var phoneField2 = tab.down('[name=phone2]');
						if (phoneField1) {
							var rawVal = phoneField1.getValue();
							phoneField1.setRawValue(me.formatPhone(rawVal));
						}
						if (phoneField2) {
							var rawVal = phoneField2.getValue();
							phoneField2.setRawValue(me.formatPhone(rawVal));
						}
					}
				}
			}));
			var stateStore = me.getStore('stateComboCorpList');
			stateStore.filter('iso', 'US');
			var fieldSet = me.lookupReference('fieldSetCorpState');
			// Add column headers first
			fieldSet.add({
				xtype: 'container',
				layout: {
					type: 'hbox',
					align: 'stretch'
				},
				padding: '0 0 5 0',
				defaults: {
					xtype: 'displayfield',
					labelSeparator: '',
					style: 'font-weight:bold;font-size:15px;'
				},
				items: [{
					width: 60,
					margin: '0 0 0 60',
					value: 'State'
				}, {
					width: 100,
					margin: '0 0 0 116',
					value: 'CORP State ID'
				}, {
					width: 200,
                    margin: '0 0 0 65',
					value: 'CA EDD Registration Number'
				}, {
					width: 60,
					margin: '0 0 0 33',
					value: 'Status'
				}, {
					width: 150,
					margin: '0 0 0 60',
					value: 'Verification Effective Date'
				}, {
					width: 150,
					margin: '0 0 0 15',
					value: 'Verification Expire Date'
				}, {
					width: 36,
					value: ''
				}]
			});
			for (var i = 0; i < 10; i++ ) {
				var fields = me.loadCorpUi(i);
				fieldSet.add(fields);
			}

			me.lookupReference('feldsetW4Federal').disable();
			me.lookupReference('feldsetCurrentW4Federal').disable();
		} else {
			if (me.lookupReference('eorEmployeeCorporation') != undefined) {
				me.lookupReference('eorEmployeeTabPanel').remove(me.lookupReference('eorEmployeeCorporation'), true);
			}
			//2019 W4 Fed
			if (Ext.util.Format.date(new Date(), 'Y-m-d') < '2020-01-01') {
				me.lookupReference('feldsetW4Federal').enable();
				if (cmb.getSelectedRecord()) {
					if (cmb.getSelectedRecord().get('allowFedW4Override')) {
						if (me.lookupReference('rfLookIRSStatus').getValue() != 1) {
							if (!cmb.getRawValue().startsWith("NRA")) {
								cmbFilingStatus.enable();
							} else {
								cmbFilingStatus.setValue('4');
								cmbFilingStatus.disable();
							}
							nfNumAllowances.enable();
							if (cmb.getSelectedRecord().get('employeeType') == 'W2') {
								cbFwtExempt.enable();
							} else {
								cbFwtExempt.disable();
							}
							dtExemptExpiry.enable();
						}
					} else {
						if (me.lookupReference('rfLookIRSStatus').getValue() != 1) {
							if (!cmb.getRawValue().startsWith("NRA")) {
								cmbFilingStatus.setValue('1');
							} else {
								cmbFilingStatus.setValue('4');
								nfNumAllowances.setValue('1');
							}
							cbFwtExempt.setValue(false);
							dtExemptExpiry.setValue(null);
						}
						cmbFilingStatus.disable();
						nfNumAllowances.disable();
						cbFwtExempt.disable();
						dtExemptExpiry.disable();
					}
				}
			}
			
			//Current 2020 W4 Federal
			if (me.lookupReference('rfLookIRSStatus').getValue() != 1) {
				me.lookupReference('feldsetCurrentW4Federal').enable();
			}
			if (cmb.getSelectedRecord()) {
				if (cmb.getSelectedRecord().get('allowFedW4Override')) {
					if (me.lookupReference('rfLookIRSStatus').getValue() != 1) {
						if (!cmb.getRawValue().startsWith("NRA")) {
							cmbCurrentFilingStatus.enable();
						} else {
							cmbCurrentFilingStatus.setValue('4');
							cmbCurrentFilingStatus.disable();
						}
						if (cmb.getSelectedRecord().get('employeeType') == 'W2') {
							cbCurrentFwtExempt.enable();
						} else {
							cbCurrentFwtExempt.disable();
						}
						dtCurrentExemptExpiry.enable();
					}
				} else {
					if (me.lookupReference('rfLookIRSStatus').getValue() != 1) {
						if (!cmb.getRawValue().startsWith("NRA")) {
							cmbCurrentFilingStatus.setValue('1');
						} else {
							cmbCurrentFilingStatus.setValue('4');
						}
						cbCurrentFwtExempt.setValue(false);
						dtCurrentExemptExpiry.setValue(null);
					}
					
					cmbCurrentFilingStatus.disable();
					cbCurrentFwtExempt.disable();
					dtCurrentExemptExpiry.disable();
				}
			}
		}
		if(employeeCitizen==="A" && !(employeeType==="W2" ||employeeType==="NRAS1"||employeeType==="CORP")){
			cmbCurrentFilingStatus.disable();
			nrfExtraWithholding.enable();
			cbCurrentFwtExempt.disable();
			dtCurrentExemptExpiry.disable();
			nfMultipleJobs.disable();
			nfCurrentDependentAmount.disable();
			nfCurrentDependentAmount.reset();
			nfCurrentOtherIncome.disable();
			nfCurrentOtherIncome.reset();
			nfCurrentDeductions.disable();
			nfCurrentDeductions.reset();
			dtCurrentExemptExpiry.disable();
			dtCurrentExemptExpiry.reset();
		}else {
			if ((employeeCitizen === "A") && (employeeType === "W2" || employeeType === "NRAS1")) {
				nrfExtraWithholding.enable();
                cmbCurrentFilingStatus.enable();
                cbCurrentFwtExempt.enable();
                dtCurrentExemptExpiry.enable();
                nfMultipleJobs.enable();
                nfCurrentDependentAmount.enable();
                nfCurrentOtherIncome.enable();
                nfCurrentDeductions.enable();
                dtCurrentExemptExpiry.enable();
                cbCurrentSuiResState.enable();
                cbCurrentSpecifySuiState.enable();
                cmbCurrentSuiState.enable();
			}
		}
		var dfNraExpiryDate = me.lookupReference('dfNraExpiryDate');
		if (cmb.getRawValue().startsWith("NRA")) {
			dfNraExpiryDate.show();
		} else {
			dfNraExpiryDate.hide();
			dfNraExpiryDate.setValue(null);
		}
		var displayCorpType = me.lookupReference('displayCorpType');
		if (cmb.getRawValue().startsWith("Corp")) {
			var w9Received = me.lookupReference('w9Received');
			var lastW9VerifiedDate = me.lookupReference('lastW9VerifiedDate');
			if (!Permission.getIsMasterAdmin() && Permission.isUserAuthorized('EorEmployeeIsW9Fields', null)) {
				w9Received.enable();
				lastW9VerifiedDate.enable();
			} else if(!Permission.getIsMasterAdmin()){
				w9Received.disable();
				lastW9VerifiedDate.disable();
			}
			displayCorpType.show();
		} else {
			displayCorpType.hide();
		}
	},

	onLookIRSStatusChange : function(checkbox, newValue, oldValue, eOpts) {
		var me = this;
		var cmbFilingStatus = me.lookupReference('cmbFilingStatus');
		var cmbCurrentFilingStatus = me.lookupReference('cmbCurrentFilingStatus');
		var nfNumAllowances = me.lookupReference('nfNumAllowances');
		var rfLookIRSStatus = me.lookupReference('rfLookIRSStatus');
		var feldsetCurrentW4Federal = me.lookupReference('feldsetCurrentW4Federal');
		if (me.lookupReference('cmbEorDataEmployeeType').getValue() != 2) {
			if (newValue) {
				if (Ext.util.Format.date(new Date(), 'Y-m-d') < '2020-01-01') {
					cmbFilingStatus.setDisabled(true);
					nfNumAllowances.setDisabled(true);
				}
				feldsetCurrentW4Federal.setDisabled(true);
				cmbCurrentFilingStatus.setDisabled(true);
			} else {
				if (Ext.util.Format.date(new Date(), 'Y-m-d') < '2020-01-01') {
					cmbFilingStatus.setDisabled(false);
					nfNumAllowances.setDisabled(false);
				}
				feldsetCurrentW4Federal.setDisabled(false);
				cmbCurrentFilingStatus.setDisabled(false);
			}
		}
		if (!Permission.getIsMasterAdmin()) {
			if (Permission.isUserAuthorized('EorEmployeeIRS_Status_LOCK', null)) {
				rfLookIRSStatus.disable();
			}
			if (Permission.isUserAuthorized('EorEmployeeIRS_Status_UNLOCK', null)) {
				rfLookIRSStatus.disable();
			}
			if (Permission.isUserAuthorized('EorEmployeeIRS_Status_LOCK', null) && Permission.isUserAuthorized('EorEmployeeIRS_Status_UNLOCK', null)) {
				rfLookIRSStatus.enable();
			}
		}
	},

	/* Deduction Tab Starts */
	onClientEnter : function(field, e) {
		var me = this;
		if (e.getKey() == e.ENTER) {
			Helper.setClientId(0);
			me.clientSearch = true;
			me.refreshClientList();
		}
	},

	refreshClientList : function() {
		var me = this;
		var eorCombo = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		var clientCombo = me.lookupReference('clientCombo');
		if (Helper.getClientId() > 0) {
			// if user locked to one client, don't fetch data
			var clientStore = me.getStore('clientTKComboList');
			// search for client name in existing store data if not find then make remote method call to feth client list
			var recordIndex = clientStore.findExact('clientName', clientCombo.getRawValue(), 0, true, false, false);
			if (recordIndex >= 0) {
				clientStore.sort('clientName', 'Asc');
				var record = clientStore.getAt(recordIndex);
				clientCombo.setValue(record.get('clientId'));
			} else {
				me.getClientList(Helper.getEorId(), '', 0, null, false);
			}
		} else {
			if (Helper.getEorId() > 0) {
				me.getClientList(Helper.getEorId(), clientCombo.getRawValue(), 0, null, false);
			}
		}
	},

	getClientList : function(eorId, clientName, clientId, selectedRecord, isBillable) {
		var me = this;
		var clientStore = me.getStore('clientTKComboList');
		clientStore.getProxy().setExtraParams({
			'eorId' : eorId,
			'clientId' : clientId,
			'clientName' : clientName
		});
		clientStore.load(function(records, operation, success) {
			if (success) {
				var clientCombo = me.lookupReference('clientCombo');
				if (isBillable) {
					var clientSelected = clientStore.getAt(0);
					if (records.length == 1) {
						clientCombo.select(clientSelected);
					}
					if (me.isBillableDeduction) {
						me.loadClientTkComboFields();
					}
				} else {
					if (records.length == 1) {
						// if only one record is there then select the client automatically
						var selectedRecord = clientStore.getAt(0);
						if (selectedRecord == null) {
							selectedRecord = records[0];
							me.clientSelectedRecord = selectedRecord;
						}
						clientCombo.select(selectedRecord);
						clientCombo.fireEvent('select', clientCombo, selectedRecord);
					} else if (records.length == 0) {
						Helper.showMessage('Information', 'The client you entered does not exist.', null, Ext.MessageBox.INFO);
					} else {
						if (me.clientSearch == true) {
							me.clientSearch = true;
							clientCombo.getStore().clearFilter();
							clientCombo.expand();
						}
					}
				}
			}
		});
	},

	onUnionEnter : function(field, e) {
		var me = this;
		if (e.getKey() == e.ENTER) {
			var unionCombo = me.lookupReference('unionLocalCombo');
			me.unoinSearch = true;
			me.getUnionList(unionCombo.getRawValue(), null);
		}
	},

	getUnionList : function(unionId, selectedRecord) {
		var me = this;
		var unionStore = me.getStore('unionList');
		unionStore.getProxy().setExtraParams({
			'unionId' : unionId
		});
		unionStore.load(function(records, operation, success) {
			if (success) {
				var unionCombo = me.lookupReference('unionLocalCombo');
				if (records.length == 1) {
					// if only one record is there then select the client automatically
					var selectedRecord = unionStore.getAt(0);
					unionCombo.select(selectedRecord);
					unionCombo.fireEvent('select', unionCombo, selectedRecord);
				} else if (records.length == 0) {
					Helper.showMessage('Information', 'The union you entered does not exist.', null, Ext.MessageBox.INFO);
					// if client is not there then load default client list
					me.getUnionList('', 0);
				} else {
					if (me.unoinSearch == true) {
						unionCombo.getStore().clearFilter();
						unionCombo.expand();
					} else {
						me.lookupReference('unionLocalCombo').setValue(me.unionLocalId);
					}
				}
			}

		});
	},
	onUnionSelect : function() {

	},

	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		var me = this;
		me.onEorEmployeeDeductionGridSelection(view, selectedRecord, item, index, event);
	},
	onEorEmployeeDeductionGridSelection : function(view, selectedRecord, item, index, event) {
		var me = this;
		var calculateByCmb = me.lookupReference('calculateByCmb');
		if (selectedRecord != undefined) {
			// Getting the current form object
			me.lookupReference('eorEmployeeDeductionForm').reset();
			me.currentForm = me.lookupReference('eorEmployeeDeductionForm');
			// load record in form
			me.currentForm.loadRecord(selectedRecord);
			if (selectedRecord.get('clientId') != 0 && selectedRecord.get('isBillableDeduction') == 0) {
				me.lookupReference('rfRestrictToClient').setValue(true);
			}
			var eorCombo = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
			if (me.lookupReference('clientCombo').getValue() == null) {
				me.getClientList(Helper.getEorId(), '', selectedRecord.get('clientId'), selectedRecord, true);
				// me.setTKValues(selectedRecord);
			} else {
				if (me.isBillableDeduction) {
					me.loadClientTkComboFields();
					me.setTKValues(selectedRecord);
				}
			}
			if (selectedRecord.get('unionId') != '') {
				me.unoinSearch = false;
				me.unionLocalId = selectedRecord.get('unionLocalId');
				this.getUnionList(selectedRecord.get('unionId'), null);
				me.lookupReference('unionLocalCombo').setValue(selectedRecord.get('unionId'));
			}
			if (Permission.isUserAuthorized('EorEmployeeDeduction_RW', null)) {
				me.lookupReference('deleteEorEmployeeDeduction').enable();
			}
			if (!Permission.getIsMasterAdmin()) {
				calculateByCmb.setDisabled(true);
			}
			else {
				calculateByCmb.setDisabled(true);
			}

			// Check if employee has pretax deductions and disable Zero Net Check accordingly
			me.checkAndDisableZeroNetCheckForPretax();
		}
	},

	onClientSelect : function(cmb, record, eOpts) {
		var me = this;
		if (me.isBillableDeduction) {
			me.loadClientTkComboFields();
		} else {
			me.hideTKFields();
		}
	},

	onEorEmployeeDeductionTypeSelect : function(cmb, record, eOpts) {
		var me = this;
		var deductionType = cmb.getSelectedRecord();
		var calculateOnCmb = me.lookupReference('calculateOnCmb');
		var calculateByCmb = me.lookupReference('calculateByCmb');
		var clientCombo = me.lookupReference('clientCombo');
		if (deductionType) {
			me.lookupReference('payCycleCmb').setValue('AP');
			me.lookupReference('deductionDescriptionDsp').setValue(deductionType.get('description'));
			calculateOnCmb.setValue(deductionType.get('calculateOn'));
			calculateByCmb.setValue(deductionType.get('calculateBy'));
            var deductionClassId = deductionType.get('deductionClassId');
			if (!Permission.getIsMasterAdmin()) {
				calculateByCmb.setDisabled(true);
			}
			else {
				calculateByCmb.setDisabled(true);
			}
			
//			if (calculateOnCmb.getValue() == 'F') {
//				calculateByCmb.setValue('F');
//				calculateByCmb.setDisabled(true);
//			} else {
//				calculateByCmb.setDisabled(false);
//				calculateByCmb.setValue(deductionType.get('calculateBy'));
//			}
			// calculateByCmb.setValue(deductionType.get('calculateBy'));
            if (deductionClassId === 2 || deductionClassId === 3 || deductionClassId === 5 || deductionClassId === 6) {
                me.lookupReference('nfCapLifetimeAmount').disable();
                me.lookupReference('nfCapMonthAmount').disable();
                me.lookupReference('nfCapYtdAmount').disable();
                me.lookupReference('nfCapCheckAmount').disable();
                me.lookupReference('capYtdCatchupAmount1').disable();
                me.lookupReference('nfCapWorkPeriodAmount').disable();
            } else {
                me.lookupReference('nfCapLifetimeAmount').enable();
                me.lookupReference('nfCapMonthAmount').setDisabled(deductionType.get('capMonthAmount')>0);
                me.lookupReference('nfCapYtdAmount').setDisabled(deductionType.get('capYtdAmount') > 0);
                me.lookupReference('nfCapCheckAmount').enable();
                me.lookupReference('capYtdCatchupAmount1').enable();
                me.lookupReference('nfCapWorkPeriodAmount').enable();
            }
			me.lookupReference('nfCalculateRate').setValue(deductionType.get('calculateRate'));
			me.lookupReference('nfCapLifetimeAmount').setValue(deductionType.get('capLifeTimeAmount'));
			me.lookupReference('nfCapYtdAmount').setValue(deductionType.get('capYtdAmount'));
			me.lookupReference('nfCapWorkPeriodAmount').setValue(deductionType.get('capWorkPeriodAmount'));
			me.lookupReference('nfCapMonthAmount').setValue(deductionType.get('capMonthAmount'));
			me.lookupReference('nfCapCheckAmount').setValue(deductionType.get('capCheckAmount'));
			me.isBillableDeduction = deductionType.get('isBillableDeduction') ? true : false;
			var isRestrictToClient = deductionType.get('isRestrictToClient');
			(deductionType.get('description').startsWith('WIRE') && deductionType.get('description') != 'WIRE FEE') ? me.lookupReference('wireTemplateId').show() : me.lookupReference('wireTemplateId').hide();

            var is401CatchUpEligible = deductionType.get('is401CatchUpEligible');

			if (is401CatchUpEligible === 1) {
				me.lookupReference('rfAllow401KCatchUp').show();
				if (me.lookupReference('rfAllow401KCatchUp').getValue()) {
					me.lookupReference('rfHighlyCompensated').show();
				}
			} else {
				me.lookupReference('rfAllow401KCatchUp').hide();
				me.lookupReference('rfAllow401KCatchUp').setValue(0);
				me.lookupReference('rfHighlyCompensated').hide();
				me.lookupReference('rfHighlyCompensated').setValue(0);
			}

			// Check if employee has pretax deductions and disable Zero Net Check accordingly
			me.checkAndDisableZeroNetCheckForPretax();
		} else {
			me.lookupReference('wireTemplateId').hide();
			me.lookupReference('rfAllow401KCatchUp').hide();
			me.lookupReference('rfHighlyCompensated').hide();
		}

		if (me.isBillableDeduction) {
			clientCombo.show();
			me.lookupReference('lblBillableDeduction').show();
			me.displayRestrictToClient(false, isRestrictToClient);
		} else {
			clientCombo.hide();
			me.lookupReference('lblBillableDeduction').hide();
			me.hideTKFields();
			me.displayRestrictToClient(true, isRestrictToClient);
		}
		if (isRestrictToClient == '1') {
			clientCombo.show();
			me.displayRestrictToClient(true, isRestrictToClient);
		}
	},

	onAllow401KCatchUpChange : function(checkbox, newValue, oldValue, eOpts) {
		var me = this;

		if (newValue === true || newValue === 1) {
			var birthDate = me.lookupReference('dtEmployeeBirthDate').getValue();

			if (!birthDate) {
				Helper.showMessage('Error', 'Employee birth date is required to enable 401(k) catch-up contribution', null, Ext.MessageBox.ERROR);
				checkbox.setValue(0);
				return false;
			}
			var currentYear = new Date().getFullYear();
			var birthYear = new Date(birthDate).getFullYear();
			var ageAtEndOfYear = currentYear - birthYear;

			if (ageAtEndOfYear < 50) {
				Helper.showMessage('Error', 'The employee is not eligible for a 401(k) catch-up contribution since they must be age 50 by the end of the current calendar year', null, Ext.MessageBox.ERROR);
				checkbox.setValue(0);
				return false;
			}
			me.lookupReference('rfHighlyCompensated').show();
		} else {
			me.lookupReference('rfHighlyCompensated').hide();
			me.lookupReference('rfHighlyCompensated').setValue(0);
		}
	},

	checkAndDisableZeroNetCheckForPretax : function() {
		var me = this;
		var rfZeroNetCheck = me.lookupReference('rfZeroNetCheck');

		if (!rfZeroNetCheck) {
			console.log('ZERO NET CHECK: rfZeroNetCheck not found');
			return;
		}

		// Get current deduction being edited
		var currentDeductionId = me.lookupReference('eorEmployeeDeductionForm').getValues().eorEmployeeDeductionId;

		console.log('ZERO NET CHECK: ============ STARTING CHECK ============');
		console.log('ZERO NET CHECK: Current deduction ID:', currentDeductionId);

		// Get all deductions from the grid store (already loaded in memory)
		var gridStore = me.lookupReference('eorEmployeeDeductionGrid').getStore();
		var hasPretaxDeduction = false;

		// Pretax deductions that disable Zero Net Check:
		// - Symmetry_Tax_Id = 1: S125 Pretax Insurance
		// - Symmetry_Tax_Id = 2: Pretax 401(k)
		// - Symmetry_Tax_Id = 3: Pretax 403(b)
		// - Symmetry_Tax_Id = 4: Pretax 457
		// NOTE: Roth 401(k) (6) and Roth 403(b) (7) are post-tax and should NOT disable Zero Net Check
		var pretaxSymmetryTaxIds = [1, 2, 3, 4];

		console.log('ZERO NET CHECK: Grid store count:', gridStore.getCount());

		if (gridStore.getCount() === 0) {
			console.log('ZERO NET CHECK: Grid is empty, enabling checkbox');
			rfZeroNetCheck.setDisabled(false);
			rfZeroNetCheck.setFieldLabel('Zero Net Check');
			return;
		}

		// Check ALL active deductions in the grid
		var deductionCount = 0;
		var pretaxCount = 0;
		gridStore.each(function(record) {
			deductionCount++;
			var dedId = record.get('eorEmployeeDeductionId');
			var isActive = record.get('isActive');
			var symmetryTaxId = record.get('symmetryTaxId');
			var deductionType = record.get('deductionType');

			console.log('ZERO NET CHECK: [' + deductionCount + '] Deduction:', deductionType,
				'| ID:', dedId,
				'| Active:', isActive,
				'| SymmetryTaxId:', symmetryTaxId,
				'| Type:', typeof symmetryTaxId);

			// Skip inactive deductions
			if (!isActive || isActive == 0) {
				console.log('ZERO NET CHECK:     -> SKIPPED (inactive)');
				return true; // continue to next record
			}

			// Check if this is a pretax deduction (S125, Pretax 401K/403B/457)
			if (symmetryTaxId !== null && symmetryTaxId !== undefined) {
				var isPretax = pretaxSymmetryTaxIds.indexOf(symmetryTaxId) !== -1;
				console.log('ZERO NET CHECK:     -> isPretax?', isPretax, '(checking if', symmetryTaxId, 'is in', pretaxSymmetryTaxIds, ')');

				if (isPretax) {
					hasPretaxDeduction = true;
					pretaxCount++;
					console.log('ZERO NET CHECK:     -> *** FOUND PRETAX! ***');
					return false; // break the loop
				}
			} else {
				console.log('ZERO NET CHECK:     -> symmetryTaxId is NULL or UNDEFINED - cannot determine if pretax');
			}
		});

		console.log('ZERO NET CHECK: ============ SUMMARY ============');
		console.log('ZERO NET CHECK: Total deductions checked:', deductionCount);
		console.log('ZERO NET CHECK: Pretax deductions found:', pretaxCount);
		console.log('ZERO NET CHECK: Final hasPretaxDeduction:', hasPretaxDeduction);

		if (hasPretaxDeduction) {
			// Employee has pretax deductions - disable Zero Net Check
			console.log('ZERO NET CHECK: RESULT -> DISABLING checkbox');
			rfZeroNetCheck.setDisabled(true);
			rfZeroNetCheck.setValue(0);
			rfZeroNetCheck.setFieldLabel('Zero Net Check (Disabled - Pretax deductions exist)');
		} else {
			// Employee does not have pretax deductions - enable Zero Net Check
			console.log('ZERO NET CHECK: RESULT -> ENABLING checkbox');
			rfZeroNetCheck.setDisabled(false);
			rfZeroNetCheck.setFieldLabel('Zero Net Check');
		}
		console.log('ZERO NET CHECK: ============ END ============');
	},

	displayRestrictToClient : function(disp, isRestrictToClient) {
		var me = this;
		var rfRestrictToClient = me.lookupReference('rfRestrictToClient');
		if (disp) {
			rfRestrictToClient.show();
			if (isRestrictToClient == '1') {
				rfRestrictToClient.setValue(true);
			} else {
				rfRestrictToClient.setValue(false);
			}
		} else {
			rfRestrictToClient.hide();
			rfRestrictToClient.setValue(false);
		}
	},
	isRestrictToClientChecked : function(checkbox, newValue, oldValue, eOpts) {
		var me = this;
		var clientCombo = me.lookupReference('clientCombo');
		if (newValue) {
			clientCombo.show();
		} else {
			clientCombo.hide();
		}
	},

	setTKValues : function(selectedRecord) {
		var me = this;
		if (selectedRecord != undefined) {
			me.lookupReference('tk1').setValue(selectedRecord.get('tk1Value'));
			me.lookupReference('tk2').setValue(selectedRecord.get('tk2Value'));
			me.lookupReference('tk3').setValue(selectedRecord.get('tk3Value'));
			me.lookupReference('tk4').setValue(selectedRecord.get('tk4Value'));
			me.lookupReference('tk5').setValue(selectedRecord.get('tk5Value'));
			me.lookupReference('tk6').setValue(selectedRecord.get('tk6Value'));
			me.lookupReference('tk7').setValue(selectedRecord.get('tk7Value'));
			me.lookupReference('tk8').setValue(selectedRecord.get('tk8Value'));
			me.lookupReference('tk9').setValue(selectedRecord.get('tk9Value'));
			me.lookupReference('tk10').setValue(selectedRecord.get('tk10Value'));
		}
	},

	hideTKFields : function() {
		var me = this;
		var tk1 = me.lookupReference('tk1');
		var tk2 = me.lookupReference('tk2');
		var tk3 = me.lookupReference('tk3');
		var tk4 = me.lookupReference('tk4');
		var tk5 = me.lookupReference('tk5');
		var tk6 = me.lookupReference('tk6');
		var tk7 = me.lookupReference('tk7');
		var tk8 = me.lookupReference('tk8');
		var tk9 = me.lookupReference('tk9');
		var tk10 = me.lookupReference('tk10');
		tk1.hide();
		tk1.setValue('');
		tk2.hide();
		tk2.setValue('');
		tk3.hide();
		tk3.setValue('');
		tk4.hide();
		tk4.setValue('');
		tk5.hide();
		tk5.setValue('');
		tk6.hide();
		tk6.setValue('');
		tk7.hide();
		tk7.setValue('');
		tk8.hide();
		tk8.setValue('');
		tk9.hide();
		tk9.setValue('');
		tk10.hide();
		tk10.setValue('');
	},

	loadClientTkComboFields : function() {
		var me = this;
		var client = me.lookupReference('clientCombo').getSelectedRecord();
		var tk1 = me.lookupReference('tk1');
		var tk2 = me.lookupReference('tk2');
		var tk3 = me.lookupReference('tk3');
		var tk4 = me.lookupReference('tk4');
		var tk5 = me.lookupReference('tk5');
		var tk6 = me.lookupReference('tk6');
		var tk7 = me.lookupReference('tk7');
		var tk8 = me.lookupReference('tk8');
		var tk9 = me.lookupReference('tk9');
		var tk10 = me.lookupReference('tk10');
		if (client == null && me.clientSelectedRecord) {
			client = me.clientSelectedRecord
		}
		if (client) {
			tk1.setFieldLabel(client.get('tk1Name'));
			if (client.get('tk1Allow') == '1') {
				tk1.show();
			} else {
				tk1.setValue('');
				tk1.hide();
			}

			tk2.setFieldLabel(client.get('tk2Name'));
			if (client.get('tk2Allow') == '1') {
				tk2.show();
			} else {
				tk2.setValue('');
				tk2.hide();
			}

			tk3.setFieldLabel(client.get('tk3Name'));
			if (client.get('tk3Allow') == '1') {
				tk3.show();
			} else {
				tk3.setValue('');
				tk3.hide();
			}

			tk4.setFieldLabel(client.get('tk4Name'));
			if (client.get('tk4Allow') == '1') {
				tk4.show();
			} else {
				tk4.setValue('');
				tk4.hide();
			}

			tk5.setFieldLabel(client.get('tk5Name'));
			if (client.get('tk5Allow') == '1') {
				tk5.show();
			} else {
				tk5.setValue('');
				tk5.hide();
			}

			tk6.setFieldLabel(client.get('tk6Name'));
			if (client.get('tk6Allow') == '1') {
				tk6.show();
			} else {
				tk6.setValue('');
				tk6.hide();
			}

			tk7.setFieldLabel(client.get('tk7Name'));
			if (client.get('tk7Allow') == '1') {
				tk7.show();
			} else {
				tk7.setValue('');
				tk7.hide();
			}

			tk8.setFieldLabel(client.get('tk8Name'));
			if (client.get('tk8Allow') == '1') {
				tk8.show();
			} else {
				tk8.setValue('');
				tk8.hide();
			}

			tk9.setFieldLabel(client.get('tk9Name'));
			if (client.get('tk9Allow') == '1') {
				tk9.show();
			} else {
				tk9.setValue('');
				tk9.hide();
			}

			tk10.setFieldLabel(client.get('tk10Name'));
			if (client.get('tk10Allow') == '1') {
				tk10.show();
			} else {
				tk10.setValue('');
				tk10.hide();
			}
			me.clientSelectedRecord = null;
		}
	},

	onEorDeductionCalculateOnSelect : function(cmb, record, eOpts) {
		var me = this;
		var calculateOnCmb = me.lookupReference('calculateOnCmb');
		var calculateByCmb = me.lookupReference('calculateByCmb');
		if (calculateOnCmb.getValue() == 'F') {
			calculateByCmb.setValue('F');
			calculateByCmb.setDisabled(true);
		} else {
			calculateByCmb.setDisabled(false);
		}
	},

	onAddUpdateEorEmployeeDeductionBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('eorEmployeeDeductionForm');
		me.currentGrid = me.lookupReference('eorEmployeeDeductionGrid');
		var deductionTypeCombo = me.lookupReference('deductionTypeCombo');
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.eorEmployeeId = me.lookupReference('eorEmployeeId').getValue();
		formFieldValues.isBillableDeduction = me.isBillableDeduction ? 1 : 0;
		formFieldValues.calculateOn=me.lookupReference('calculateOnCmb').getValue();
		formFieldValues.calculateBy=me.lookupReference('calculateByCmb').getValue();
		formFieldValues.capYtdCatchupAmount = me.lookupReference('capYtdCatchupAmount1').getValue();
		formFieldValues.capYtdAmount = me.lookupReference('nfCapYtdAmount').getValue();
		formFieldValues.capMonthAmount=me.lookupReference('nfCapMonthAmount').getValue();
		formFieldValues.inActiveReason = me.lookupReference('deductionInActiveReasonCmb').getValue();	
		formFieldValues.calculateBy = me.lookupReference('calculateByCmb').getValue();
		if (deductionTypeCombo.getSelectedRecord()) {
			formFieldValues.deductionType = deductionTypeCombo.getSelectedRecord().get('deductionType');
		}
		formFieldValues.clientName = me.lookupReference('clientCombo').getRawValue();
		if (!me.isBillableDeduction && !me.lookupReference('rfRestrictToClient').getValue()) {
			formFieldValues.clientId = null;
			formFieldValues.clientName = '';
		}
		formFieldValues.userId = Helper.getLoginData().userId;
		if (me.currentForm.isValid() && me.isEorEmployeeDeductionClientCheck()) {
			// update the record
			if (formFieldValues.eorEmployeeDeductionId != null && formFieldValues.eorEmployeeDeductionId != '') {
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
			}
			me.lookupReference('deleteEorEmployeeDeduction').setDisabled(true);
		}
	},

	onClearEorEmployeeDeductionBtnClick : function() {
		var me = this;
		me.isBillableDeduction = false;
		me.lookupReference('eorEmployeeDeductionGrid').getSelectionModel().deselectAll();
		me.lookupReference('eorEmployeeDeductionGrid').getStore().clearFilter();
		me.lookupReference('eorEmployeeDeductionForm').reset();
		me.lookupReference('deleteEorEmployeeDeduction').disable();
		me.lookupReference('calculateByCmb').disable();
		me.lookupReference('calculateOnCmb').disable();
		me.lookupReference('nfCapYtdAmount').enable();
		me.lookupReference('nfCapMonthAmount').enable();
        me.lookupReference('nfCapLifetimeAmount').enable();
        me.lookupReference('nfCapCheckAmount').enable();
        me.lookupReference('capYtdCatchupAmount1').enable();
        me.lookupReference('nfCapWorkPeriodAmount').enable();
		me.clientSearch = false;
		me.lookupReference('clientCombo').reset();
		me.refreshClientList();
		me.hideTKFields();

		// When clearing the form, ENABLE Zero Net Check (user can select it for new deduction)
		// It will be disabled when they select a deduction type if employee has pretax deductions
		var rfZeroNetCheck = me.lookupReference('rfZeroNetCheck');
		if (rfZeroNetCheck) {
			rfZeroNetCheck.setDisabled(false);
			rfZeroNetCheck.setFieldLabel('Zero Net Check');
		}
	},

	onDeleteEorEmployeeDeductionBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('eorEmployeeDeductionForm');
		me.currentGrid = me.lookupReference('eorEmployeeDeductionGrid');
		var selectedRecord = me.currentGrid.getSelectionModel().getSelection()[0].data;
		selectedRecord.updateDatetime = null;
		selectedRecord.createDatetime = null;
		me.deleteFormDetails(me.currentGrid, me.currentForm, selectedRecord);
	},

	isEorEmployeeDeductionClientCheck : function() {
		var me = this;
		if (me.isEorEmployeeDeductionValid()) {
			var currentForm = me.lookupReference('eorEmployeeDeductionForm').getValues();
			var gridListStore = me.lookupReference('eorEmployeeDeductionGrid').getStore();
			var deductionTypeCombo = me.lookupReference('deductionTypeCombo');
			var recordCount = gridListStore.getCount();
			if ((me.isBillableDeduction && deductionTypeCombo.getValue() != null) || (me.lookupReference('rfRestrictToClient').getValue() && deductionTypeCombo.getValue() != null)) {
				for (var i = 0; i < recordCount; i++ ) {
					var record = gridListStore.data.items[i];
					if ((currentForm.eorEmployeeDeductionId != record.get('eorEmployeeDeductionId')) && record.get('clientId') != null) {
						if ((record.get('deductionTypeId') == deductionTypeCombo.getValue()) && (record.get('clientId') == me.lookupReference('clientCombo').getValue())) {
							Helper.showMessage('Error', deductionTypeCombo.getRawValue() + " Deduction is already saved for this Client, please select other Deduction type", null, Ext.MessageBox.INFO);
							deductionTypeCombo.focus();
							return false;
						}
					}
				}
			}
			return true;
		}
	},

	checkPrioities : function() {
		var me = this;
		var currentForm = me.lookupReference('eorEmployeeDeductionForm').getValues();
		var gridListStore = me.lookupReference('eorEmployeeDeductionGrid').getStore();
		var recordCount = gridListStore.getCount();
		if (me.lookupReference('rfDeductionActive').getValue() == 0)
			return true;
		for (var i = 0; i < recordCount; i++ ) {
			var record = gridListStore.data.items[i];
			if (record.get('isActive') == 0)
				continue;
			if (record.get('eorEmployeeDeductionId') == currentForm.eorEmployeeDeductionId)
				continue;
			if ((record.get('priority') == currentForm.priority) && (record.get('effectiveDate') == currentForm.effectiveDate)) {
				return false;
			}
		}
		return true;
	},

	checkZeroNet : function() {
		var me = this;
		var currentForm = me.lookupReference('eorEmployeeDeductionForm').getValues();
		var gridListStore = me.lookupReference('eorEmployeeDeductionGrid').getStore();
		var recordCount = gridListStore.getCount();
		for (var i = 0; i < recordCount; i++ ) {
			var record = gridListStore.data.items[i];
			if ((record.get('isZeroNet') == 1) && (record.get('eorEmployeeDeductionId') != currentForm.eorEmployeeDeductionId)) {
				return true;
			}
		}
		return false;
	},

	isEorEmployeeDeductionValid : function() {
		var me = this;
		var deductionInActiveReasonCmb = me.lookupReference('deductionInActiveReasonCmb');
		var clientCombo = me.lookupReference('clientCombo');
		var calculateByCmb = me.lookupReference('calculateByCmb');
		var rfZeroNetCheck = me.lookupReference('rfZeroNetCheck');
		var nfNetCheckMinimum = me.lookupReference('nfNetCheckMinimum');
		if (!me.lookupReference('rfDeductionActive').getValue()) {
			if (deductionInActiveReasonCmb.getValue() == null) {
				Helper.showMessage('Deduction Error', "An Inactive Reason needs to be selected if Is Active is not checked!", null, Ext.MessageBox.INFO);
				deductionInActiveReasonCmb.focus();
				return false;
			}
		}
		if (me.isBillableDeduction || me.lookupReference('rfRestrictToClient').getValue()) {
			if (clientCombo.getValue() == null) {
				var whichbox = me.isBillableDeduction ? 'Billable Deduction is required' : 'Restrict to Client is checked';
				Helper.showMessage('Deduction Error', whichbox + " and a Client needs to be selected.", null, Ext.MessageBox.INFO);
				clientCombo.focus();
				return false;
			}
		}
		if (me.isBillableDeduction) {
			var client = clientCombo.getSelectedRecord();
			var tk1 = me.lookupReference('tk1');
			var tk2 = me.lookupReference('tk2');
			var tk3 = me.lookupReference('tk3');
			var tk4 = me.lookupReference('tk4');
			var tk5 = me.lookupReference('tk5');
			var tk6 = me.lookupReference('tk6');
			var tk7 = me.lookupReference('tk7');
			var tk8 = me.lookupReference('tk8');
			var tk9 = me.lookupReference('tk9');
			var tk10 = me.lookupReference('tk10');
			if (client) {
				if ((client.get('tk1Req') == '1') && (tk1.getValue() == '')) {
					Helper.showMessage('Deduction Error', tk1.getFieldLabel() + " tracking key is required.", null, Ext.MessageBox.INFO);
					tk1.focus();
					return false;
				}
				if ((client.get('tk2Req') == '1') && (tk2.getValue() == '')) {
					Helper.showMessage('Deduction Error', tk2.getFieldLabel() + " tracking key is required.", null, Ext.MessageBox.INFO);
					tk2.focus();
					return false;
				}
				if ((client.get('tk3Req') == '1') && (tk3.getValue() == '')) {
					Helper.showMessage('Deduction Error', tk3.getFieldLabel() + " tracking key is required.", null, Ext.MessageBox.INFO);
					tk3.focus();
					return false;
				}
				if ((client.get('tk4Req') == '1') && (tk4.getValue() == '')) {
					Helper.showMessage('Deduction Error', tk4.getFieldLabel() + " tracking key is required.", null, Ext.MessageBox.INFO);
					tk4.focus();
					return false;
				}
				if ((client.get('tk5Req') == '1') && (tk5.getValue() == '')) {
					Helper.showMessage('Deduction Error', tk5.getFieldLabel() + " tracking key is required.", null, Ext.MessageBox.INFO);
					tk5.focus();
					return false;
				}
				if ((client.get('tk6Req') == '1') && (tk6.getValue() == '')) {
					Helper.showMessage('Deduction Error', tk6.getFieldLabel() + " tracking key is required.", null, Ext.MessageBox.INFO);
					tk6.focus();
					return false;
				}
				if ((client.get('tk7Req') == '1') && (tk7.getValue() == '')) {
					Helper.showMessage('Deduction Error', tk7.getFieldLabel() + " tracking key is required.", null, Ext.MessageBox.INFO);
					tk7.focus();
					return false;
				}
				if ((client.get('tk8Req') == '1') && (tk8.getValue() == '')) {
					Helper.showMessage('Deduction Error', tk8.getFieldLabel() + " tracking key is required.", null, Ext.MessageBox.INFO);
					tk8.focus();
					return false;
				}
				if ((client.get('tk9Req') == '1') && (tk9.getValue() == '')) {
					Helper.showMessage('Deduction Error', tk9.getFieldLabel() + " tracking key is required.", null, Ext.MessageBox.INFO);
					tk9.focus();
					return false;
				}
				if ((client.get('tk10Req') == '1') && (tk10.getValue() == '')) {
					Helper.showMessage('Deduction Error', tk10.getFieldLabel() + " tracking key is required.", null, Ext.MessageBox.INFO);
					tk10.focus();
					return false;
				}
			}
		}

		if (calculateByCmb.getValue() == '') {
			Helper.showMessage('Deduction Error', "Calculate By cannot be blank.", null, Ext.MessageBox.INFO);
			calculateByCmb.focus();
			return false;
		}

		if (rfZeroNetCheck.getValue()) {
			if (me.checkZeroNet()) {
				Helper.showMessage('Deduction Error', "Only (1) one 'Zero Net' Deduction is allowed.", null, Ext.MessageBox.INFO);
				rfZeroNetCheck.focus();
				return false;
			}
		}

		if (rfZeroNetCheck.getValue() && (calculateByCmb == 'P') && (me.lookupReference('nfCalculateRate').getValue() >= 100)) {
			Helper.showMessage('Deduction Error', "Amount/Percentage cannot be 100 or more when the Calculate By is Percentage and Zero Net Check is checked.", null, Ext.MessageBox.INFO);
			me.lookupReference('nfCalculateRate').focus();
			return false;
		}

		if (rfZeroNetCheck.getValue() && ((nfNetCheckMinimum.getValue() == null) || (nfNetCheckMinimum.getValue() != 0))) {
			Helper.showMessage('Deduction Error', "Net Check Minimum must be 0.00 if Zero Net Check is checked.", null, Ext.MessageBox.INFO);
			nfNetCheckMinimum.focus();
			return false;
		}
		var ba = me.lookupReference('bankAccount');
		var br = me.lookupReference('bankRoute');
		if (!(ba.getValue() == null || ba.getValue() == '') && (br.getValue() == null || br.getValue() == '')) {
			Helper.showMessage('Deduction Error', "Bank Route cannot be blank if Bank Account is not blank.", null, Ext.MessageBox.INFO);
			br.focus();
			return false;
		}
		if ((ba.getValue() == null || ba.getValue() == '') && !(br.getValue() == null || br.getValue() == '')) {
			Helper.showMessage('Deduction Error', "Bank Account cannot be blank if Bank Route is not blank.", null, Ext.MessageBox.INFO);
			ba.focus();
			return false;
		}
		var deductionTypeCombo = me.lookupReference('deductionTypeCombo');
		var unionLocalCombo = me.lookupReference('unionLocalCombo');
		if (deductionTypeCombo.getSelectedRecord()) {
			if ((deductionTypeCombo.getSelectedRecord().get('is401K') == 1) && (unionLocalCombo.getValue() == null)) {
				Helper.showMessage('Deduction Error', "For 401K a Union is required.", null, Ext.MessageBox.INFO);
				unionLocalCombo.focus();
				return false;
			}
		}
		return true;
	},

	deductionActiveCheckOrNot : function(field, newValue, oldValue, eOpts) {
		var me = this;
		var deductionInActiveReasonCmb = me.lookupReference('deductionInActiveReasonCmb');
		if (newValue) {
			deductionInActiveReasonCmb.disable();
			deductionInActiveReasonCmb.setValue('');
		} else {
			deductionInActiveReasonCmb.enable();
		}
	},
	// To get note list in deduction tab
	loadEorEmployeeDeductionNoteTabList : function() {
		var me = this;
		var EorEmployeeDeductionNoteStore = me.getStore('eorEmployeeDeductionNoteList');
		EorEmployeeDeductionNoteStore.getProxy().setExtraParams({
			'parentKey' : me.lookupReference('eorEmployeeId').getValue(),
			'parentTable' : 'EORDD'
		});
		EorEmployeeDeductionNoteStore.load();
	},

	onAddUpdateEorEmployeeDeductionNoteBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('eorEmployeeDeductionNoteForm');
		me.currentGrid = me.lookupReference('eorEmployeeDeductionNoteGrid');
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.parentKey = me.lookupReference('eorEmployeeId').getValue();
		formFieldValues.parentTable = 'EORDD';
		formFieldValues.userId = Helper.getLoginData().userId;
		formFieldValues.updateDatetime = Ext.Date.format(new Date(), 'Y-m-d h:i:s');
		if (me.currentForm.isValid()) {
			// update the record
			if (formFieldValues.textId != null && formFieldValues.textId != '') {
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
			}
			me.lookupReference('deleteEorEmployeeDeductionNote').setDisabled(true);
		}
	},
	onClearEorEmployeeDeductionNoteBtnClick : function(btn) {
		var me = this;
		me.lookupReference('eorEmployeeDeductionNoteForm').reset();
		me.lookupReference('deleteEorEmployeeDeductionNote').disable();
		me.lookupReference('eorEmployeeDeductionNoteGrid').getSelectionModel().deselectAll();
	},
	onDeleteEorEmployeeDeductionNoteBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('eorEmployeeDeductionNoteForm');
		me.currentGrid = me.lookupReference('eorEmployeeDeductionNoteGrid');
		var selectedRecord = me.currentGrid.getSelectionModel().getSelection()[0].data;
		selectedRecord.updateDatetime = null;
		me.deleteFormDetails(me.currentGrid, me.currentForm, selectedRecord);
	},
	onEorEmployeeDeductionNoteSelection : function(view, selectedRecord, item, index, event) {
		var me = this;
		if (selectedRecord != undefined) {
			// Getting the current form object
			me.currentForm = me.lookupReference('eorEmployeeDeductionNoteForm');
			// load record in form
			me.currentForm.loadRecord(selectedRecord);
			if (Permission.isUserAuthorized('EorEmployeeDeduction_RW', null)) {
				me.lookupReference('deleteEorEmployeeDeductionNote').enable();
			}
		}
	},
	/* Deduction Tab ends */

	/* Direct Deposit Starts */
	loadEorEmployeeDirectDepositTabList : function() {
		var me = this;
		me.isDDModified = false;
		var isPaperlessCheckstub = 1;
		var eorEmployeeDirectDepositStore = me.getStore('eorEmployeeDirectDepositListTab');
		me.deletedDirectDepositRecords = [];
		if (me.lookupReference('eorEmployeeId').getValue()) {
			eorEmployeeDirectDepositStore.getProxy().setExtraParams({
				'eorEmployeeId' : me.lookupReference('eorEmployeeId').getValue()
			});
			eorEmployeeDirectDepositStore.load();
		}
		var recordCount = eorEmployeeDirectDepositStore.getCount();
		if (recordCount > 0) {
			isPaperlessCheckstub = eorEmployeeDirectDepositStore.getAt(0).get('isPaperlessCheckStub');
			me.paperlessCheckStubs = isPaperlessCheckstub;
		} else {
			me.paperlessCheckStubs = 1;
		}
		me.lookupReference('isPaperlessCheckStubCb').setValue(isPaperlessCheckstub);
	},
	
	onEorEmployeeDirectDepositGridSelection : function(view, selectedRecord, item, index, event) {
		var me = this;
		if (selectedRecord != undefined) {
			// Getting the current form object
			me.currentForm = me.lookupReference('eorEmployeeDirectDepositForm');
			// load record in form
			me.currentForm.loadRecord(selectedRecord);
			if (Permission.isUserAuthorized('EorEmployeePayment_RW', null) || Permission.isUserAuthorized('EorEmployeePayment_RWOWNER', null)) {
				me.lookupReference('deleteEorEmployeeDirectDeposit').enable();
			}
		}
	},
	
	onSplitChange : function(checkbox, newValue, oldValue, eOpts) {
		var me = this;
		var flatAmount = me.lookupReference('flatAmount');
		var percentAmount = me.lookupReference('percentAmount');
		if (newValue.splitBy == 'F') {
			percentAmount.setDisabled(true);
			percentAmount.reset();
			flatAmount.setDisabled(false);
		} else if (newValue.splitBy == 'P') {
			flatAmount.setDisabled(true);
			percentAmount.setDisabled(false);
			flatAmount.reset();
		} else {
			flatAmount.setDisabled(false);
			percentAmount.setDisabled(false);
		}
	},
	
	onAddUpdateEorEmployeeDirectDepositBtnClick : function(){
		var me = this;
		me.currentForm = me.lookupReference('eorEmployeeDirectDepositForm');
		if (me.currentForm.isValid() && me.isDDValid()) {
			var formFieldValues = me.currentForm.getValues();
			
			var empDataLastName = me.lookupReference('txtLastName').getRawValue();
			var empDDLastName =me.lookupReference('ddTxtLastName').getRawValue();
			
			if(empDDLastName == null || empDDLastName.trim().length == 0){
				Helper.showMessage('Error', "Changes will not be saved until all the required fields are completed", null, Ext.MessageBox.INFO);
				return;
			}
			if(!Helper.isClientUser() && empDataLastName.toUpperCase() != empDDLastName.toUpperCase()) {
				Helper.showMessage('Error', "Last Name entered does not match with Employee data", null, Ext.MessageBox.INFO);
				return;
			}
			formFieldValues.deleted = 0;
			formFieldValues.eorEmployeeId = me.lookupReference('eorEmployeeId').getValue();
			formFieldValues.isPaperlessCheckStub = me.lookupReference('isPaperlessCheckStubCb').getValue() ? 1 : 0;
			me.lookupReference('isDirectDepositCb').setValue(1);
			formFieldValues.isDirectDeposit = 1;
			formFieldValues.updateUser = Helper.getLoginUserId();
			formFieldValues.userId = Helper.getLoginData().userId;
			formFieldValues.updateDatetime = new Date();
			formFieldValues.sequence = me.lookupReference('sequence').getValue();
			formFieldValues.ssn = me.lookupReference('txtEmployeeDataSSN').getValue();
			var directDepositStore = me.lookupReference('eorEmployeeDirectDepositGrid').getStore();
			var recordCount = directDepositStore.getCount();
			
			if (recordCount == 0) {
				formFieldValues.sequence = 1;
			} else {
				if (formFieldValues.sequence == null) {
					formFieldValues.sequence = recordCount + 1;
				}
			}
			me.showProgressWindow('Adding, please wait...', 'Adding...');
			if (me.isDirectDepositValidContent(formFieldValues)) {
				//check Bank Account Exist Or Not
				me.checkBankAccountExistOrNot(formFieldValues);
			}
		}
	},
	
	checkBankAccountExistOrNot : function(formFieldValues) {
		var me = this;
		var paramsObject = {
			eorEmployeePaymentId : formFieldValues.eorEmployeePaymentId,
			bankAccount : formFieldValues.bankAccount,
			sscnNumber         : formFieldValues.ssn
		}		
		Ext.Ajax.request({
			url : 'eorEmployeeController/checkDirectDepositBankAccountExistOrNot',
			timeout : 360000,
			method : 'GET',
			params : paramsObject,
			success : function(response) {
				try {
					var result = response.responseText;
					Ext.MessageBox.hide();
					if (!Ext.isEmpty(result)) {
						Helper.showMessage('Payment Alert', result, null, Ext.MessageBox.INFO);
						if (Permission.getIsMasterAdmin() || Permission.isUserAuthorized('EorEmployeeDirectDeposit', null)) {
							me.addOrUpdateRecordToDDStore(formFieldValues);
						} else {
							return false;
						}
					} else {
						me.addOrUpdateRecordToDDStore(formFieldValues);
					}
				} catch (ex) {
					// Hide the progress bar upon success of operation
					Ext.MessageBox.hide();
					Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
				}
			},
			failure : function(response) {
				Ext.MessageBox.hide();
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				} else {
					//Ext.Msg.alert('Whoops', 'Something wrong happened!');
				}
			}
		});
	},
	
	addOrUpdateRecordToDDStore : function(formFieldValues) {
		var me = this;
		me.isDDModified = true;
		var directDepositStore = me.lookupReference('eorEmployeeDirectDepositGrid').getStore();
		var directDeposit = Ext.create('CapsPay.model.eor.EorEmployeeDirectDeposit');
		Ext.apply(directDeposit.data, formFieldValues);
		if (formFieldValues.eorEmployeePaymentId == null || formFieldValues.eorEmployeePaymentId == 0) {
			if (formFieldValues.updateCount == '') {
				directDeposit.set('eorEmployeePaymentId',0);
				directDeposit.set('updateDatetime',null);
				delete directDeposit.data.id;
				directDepositStore.add(directDeposit.data);
			} else {
				var selectedIndex = me.lookupReference('eorEmployeeDirectDepositGrid').getSelectionModel().selectionStartIdx;
				directDepositStore.removeAt(selectedIndex);
				delete directDeposit.data.id;
				directDeposit.set('eorEmployeePaymentId',0);
				directDeposit.set('updateDatetime',null);
				directDepositStore.insert(selectedIndex, directDeposit.data);
			}
		} else {
			var selectedIndex = me.lookupReference('eorEmployeeDirectDepositGrid').getSelectionModel().selectionStartIdx;
			directDepositStore.removeAt(selectedIndex);
			delete directDeposit.data.id;
			directDeposit.set('updateDatetime',null);
			directDepositStore.insert(selectedIndex, directDeposit.data);
		}
		me.onClearEorEmployeeDirectDepositBtnClick();
	},
	onSaveEorEmployeeDirectDepositBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('eorEmployeeDirectDepositForm');
		me.currentGrid = me.lookupReference('eorEmployeeDirectDepositGrid');
		var isPaperlessCheckstub = me.lookupReference('isPaperlessCheckStubCb').getValue() ? 1 : 0;
		var directDepositListStore = me.currentGrid.getStore();
		var recordCount = directDepositListStore.getCount();
		if (recordCount > 3) {
			Helper.showMessage('Payment Error', "No more than 3 order of payments can be added", null, Ext.MessageBox.INFO);
			return false;
		}
		if (recordCount > 0) {
			var splitByValue = directDepositListStore.getAt(0).get('splitBy');
			for (var i = 0; i < recordCount; i++ ) {
				var record = directDepositListStore.getAt(i);
				if (splitByValue != record.get('splitBy')) {
					Helper.showMessage('Payment Alert', "Only one method can be used to divide payments. Please select all Flat or all Percentage splits.", null, Ext.MessageBox.INFO);
					return false;
				}
			}
			
			var totalPercent = 0;
			var limitBalance = 0;
			var splitBy = null;
			for (var i = 0; i < recordCount; i++ ) {
				var record = directDepositListStore.getAt(i);
				splitBy = record.get('splitBy');
				if (splitBy == 'P') {
					totalPercent = totalPercent + record.get('percentAmount');
				} else if (splitBy == 'F') {
					if ((recordCount - 1) != i && record.get('limitAmount') == 0) {
						limitBalance = limitBalance + record.get('limitAmount');
					} else if ((recordCount - 1) == i && record.get('limitAmount') != 0) {
						limitBalance = limitBalance + record.get('limitAmount');
					}
				}
			}
			if (totalPercent != 100 && splitBy == 'P') {
				Helper.showMessage('Payment Error', "Check your percentages. Please make sure the percentage amounts add up to 100%", null, Ext.MessageBox.INFO);
				return false;
			} else if (limitBalance != 0 && splitBy == 'F') {
				Helper.showMessage('Payment Error', "The last payment must accept the available balance. Please indicate $0.00 amount for the last payment.", null, Ext.MessageBox.INFO);
				return false;
			}
		}
				
		var eorEmployeeDirectDepositDto = [];
		//deleted records
		if (me.deletedDirectDepositRecords.length > 0) {
			for (var i = 0; i < me.deletedDirectDepositRecords.length; i++ ) {
				var deletedDD = me.deletedDirectDepositRecords[i].getData();
				deletedDD.updateDatetime = null;
				deletedDD.createDatetime = null;
				deletedDD.updateUser = Helper.getLoginUserId();
				deletedDD.userId = Helper.getLoginData().userId;
				eorEmployeeDirectDepositDto.push(deletedDD);
				
			}
		}
		
		for (var i = 0; i < recordCount; i++ ) {
			var directDeposit = directDepositListStore.getAt(i).getData();
			delete directDeposit['id'];
			directDeposit.updateDatetime = null;
			directDeposit.createDatetime = null;
			directDeposit.isPaperlessCheckStub = isPaperlessCheckstub;
			directDeposit.updateUser = Helper.getLoginUserId();
			directDeposit.userId = Helper.getLoginData().userId;
			eorEmployeeDirectDepositDto.push(directDeposit);
		}
		if (eorEmployeeDirectDepositDto.length == 0) {
			Helper.showMessage('Payment Error', "At Least one order of payment must be added to save Direct Deposit", null, Ext.MessageBox.INFO);
			return false;
		} else {
			me.saveEorEmployeeDirectDeposit(me.currentGrid, me.currentForm, eorEmployeeDirectDepositDto);
			return true;
		}
	},

	saveEorEmployeeDirectDeposit : function(currentGrid, currentForm, eorEmployeeDirectDepositDto) {
		var me = this;
		// Showing the progress bar
//		me.showProgressWindow('Saving, please wait...', 'Saving...');
		if(eorEmployeeDirectDepositDto.length > 0){
			for(var i = 0; i < eorEmployeeDirectDepositDto.length; i++){
				delete eorEmployeeDirectDepositDto[i].lastName;
			}
		}
		Ext.Ajax.setTimeout(6000000);
		Ext.Ajax.request({
			url : currentForm.url,
			timeout : 6000000, // 120 seconds
			method : 'POST',
			jsonData : eorEmployeeDirectDepositDto,
			success : function(response) {
				try {
					var record = Ext.decode(response.responseText);
//					Ext.MessageBox.hide();
					if (record != undefined) {
						currentGrid.getStore().load();
						currentForm.reset();
					}
					me.paperlessCheckStubs = me.lookupReference('isPaperlessCheckStubCb').getValue() ? 1 : 0;
					me.deletedDirectDepositRecords = [];
					me.isDDModified = false;
				} catch (ex) {
					// Hide the progress bar upon success of operation
					Ext.MessageBox.hide();
					if (ex.Message) {
						Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
					}
				}
			},
			failure : function(response) {
				Ext.MessageBox.hide();
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				}
			}
		});
	},

	onClearEorEmployeeDirectDepositBtnClick : function() {
		var me = this;
		me.lookupReference('eorEmployeeDirectDepositForm').reset();
		// Manually reset the isDirectDepositCb value as it is not tied to any form.
		me.lookupReference('deleteEorEmployeeDirectDeposit').disable();
		me.lookupReference('eorEmployeeDirectDepositGrid').getSelectionModel().deselectAll();
	},

	onDeleteEorEmployeeDirectDepositBtnClick : function(btn) {
		var me = this;
		var directDepositSelectedRecord = me.lookupReference('eorEmployeeDirectDepositGrid').getSelection()[0];
		var directDepositStore = me.lookupReference('eorEmployeeDirectDepositGrid').getStore();
		var recordCount = directDepositStore.getCount();
		if (me.lookupReference('isDirectDepositCb').getValue() && recordCount == 1) {
			Helper.showMessage('Error', "If Direct Deposit is checked there must be at least one payment listed. Uncheck Direct Deposit then delete the payment row.", null, Ext.MessageBox.INFO);
			return;
		} else {
			var recordIndex = directDepositStore.findExact('id', directDepositSelectedRecord.get('id'));
			if (directDepositSelectedRecord.get('eorEmployeePaymentId') > 0) {
				directDepositSelectedRecord.set('deleted', 1);
				directDepositSelectedRecord.set('isDirectDeposit', me.lookupReference('isDirectDepositCb').getValue());
				delete directDepositSelectedRecord.data.id;
				me.deletedDirectDepositRecords.push(directDepositSelectedRecord);
				directDepositStore.removeAt(recordIndex);
				me.isDDModified = true;
			} else {
				directDepositStore.removeAt(recordIndex);
				if (directDepositStore.getCount() == 0 && me.deletedDirectDepositRecords.length == 0) {
					me.isDDModified = false;
				}
			}
			
			//reset order of payment 
			var sequence = 0;
			var count = directDepositStore.getCount();
			for (var i = 0; i < count; i++ ) {
				sequence = sequence + 1;
				var record = directDepositStore.getAt(i);
				record.set('sequence',sequence);
				record.commit();
			}
		}
		me.onClearEorEmployeeDirectDepositBtnClick();
	},
	
	isDDValid : function() {
		var me = this;
		var bankRouteDD = me.lookupReference('bankRouteDD');
		var strBankRoute = bankRouteDD.getValue();
		var splitBy = me.lookupReference('splitBy').getValue();
		
		if (splitBy.splitBy == undefined) {
			Helper.showMessage('Payment Alert', "Please select any one of the Split By Amount", null, Ext.MessageBox.INFO);
			return false;
		}
		
		if (splitBy.splitBy == 'P' && me.lookupReference('percentAmount').getValue() == 0) {
			Helper.showMessage('Payment Alert', "Percentage Amount cannot be 0", null, Ext.MessageBox.INFO);
			return false;
		}
		
		if (strBankRoute.startsWith("4") || strBankRoute.startsWith("5") || strBankRoute.startsWith("9")) {
			Helper.showMessage('Payment Alert', "Invalid bank routing number. Please verify.", null, Ext.MessageBox.INFO);
			bankRouteDD.focus();
			return false;
		}
		var bankRouting2Digit = parseInt(strBankRoute.substring(0, 2));

		var bankRouteCheckSum = 3 * (parseInt("" + strBankRoute.charAt(0)) + parseInt("" + strBankRoute.charAt(3)) + parseInt("" + strBankRoute.charAt(6))) + 7 * (parseInt("" + strBankRoute.charAt(1)) + parseInt("" + strBankRoute.charAt(4)) + parseInt("" + strBankRoute.charAt(7)))
				+ ((parseInt("" + strBankRoute.charAt(2)) + parseInt("" + strBankRoute.charAt(5)) + parseInt("" + strBankRoute.charAt(8))));

		if (bankRouteCheckSum % 10 != 0 || !((bankRouting2Digit >= 0 && bankRouting2Digit <= 12) || (bankRouting2Digit >= 21 && bankRouting2Digit <= 32) || (bankRouting2Digit >= 61 && bankRouting2Digit <= 72) || bankRouting2Digit == 80)) {
			Helper.showMessage('Payment Alert', "Invalid bank routing number. Please verify.", null, Ext.MessageBox.INFO);
			bankRouteDD.focus();
			return false;
		}
		/*var recordCount = me.lookupReference('eorEmployeeDirectDepositGrid').getStore().getCount();
		if (recordCount >= 0) {
			if (!me.checkForGreatestLimit()) {
				return false;
			}
		}*/
		return true;
	},
	
	isDirectDepositValidContent : function(formFieldValues) {
		var me = this;
		if (me.checkDuplicate(formFieldValues)) {
			Ext.MessageBox.hide();
			Helper.showMessage('Payment Alert', "An existing Payment with the same Bank Name, Bank Route and Bank Account exists and cannot be duplicated.<br/>Please use a different Bank Account.", null, Ext.MessageBox.INFO);
			me.lookupReference('bankNameDD').focus();
			return false;
		}
		return true;
	},

	checkDuplicate : function(formFieldValues) {
		var me = this;
		var gridListStore = me.lookupReference('eorEmployeeDirectDepositGrid').getStore();
		var recordCount = gridListStore.getCount();
		for (var i = 0; i < recordCount; i++ ) {
			var record = gridListStore.getAt(i);
			if ((formFieldValues.sequence != record.get('sequence')) && (formFieldValues.bankName == record.get('bankName')) && (formFieldValues.bankRoute == record.get('bankRoute')) && (formFieldValues.bankAccount == record.get('bankAccount'))) {
				return true;
			}
		}
		return false;
	},

	checkForGreatestLimit : function() {
		var me = this;
		var seq = 0;
		var rows = new Ext.util.HashMap();
		var gridListStore = me.lookupReference('eorEmployeeDirectDepositGrid').getStore();
		var recordCount = gridListStore.getCount();
		for (var i = 0; i < recordCount; i++ ) {
			var record = gridListStore.data.items[i];
			if (record.get('eorEmployeePaymentId') == me.lookupReference('eorEmployeePaymentId').getValue()) {
				continue;
			}
			rows.add(record.get('sequence'));
			seq++;
		}
		var currentSeq = me.lookupReference('sequence').getValue();
		/*if (me.lookupReference('flatAmount').getValue() == '0.00') {
			me.lookupReference('sequence').setValue(10);
		}*/
		rows.add(me.lookupReference('sequence').getValue());
		seq++;
		if (seq > 3) {
			Helper.showMessage('Payment Error', "User cannot allowed to save more than 3 order of payrments", null, Ext.MessageBox.INFO);
			return false;
		}
		/*if (seq == rows.length) {
			Helper.showMessage('Payment Error', "All Payments must have unique sequence numbers and only one may be a value of 0.00.", null, Ext.MessageBox.INFO);
			return false;
		}*/
		return true;
	},
	
	onChangeSequence : function(field, newValue, oldValue, eOpts) {
		var me = this;
		if (me.lookupReference('flatAmount').getValue() == '0.00' && newValue != 10) {
			Helper.showMessage('Payment Alert', "There can only be one value of 0.00 and its Order of Payment must be 10. Either change the Limit Amount to a non-zero value and then change the Order of Payment or the system will automatically set the Order of Payment to 10 upon saving.", null,
					Ext.MessageBox.INFO);
			me.lookupReference('sequence').focus();
		}
	},

	// To get note list in DirectDeposit tab
	loadEorEmployeeDirectDepositNoteTabList : function() {
		var me = this;
		if(Helper.isClientUser()){
			me.lookupReference('ddTxtLastName').disable();
			me.lookupReference('ddTxtLastName').hide();
		}
		var EorEmployeeDirectDepositNoteStore = me.getStore('eorEmployeeDirectDepositNoteList');
		EorEmployeeDirectDepositNoteStore.getProxy().setExtraParams({
			'parentKey' : me.lookupReference('eorEmployeeId').getValue(),
			'parentTable' : 'EORPY'
		});
		EorEmployeeDirectDepositNoteStore.load();
	},
	onAddUpdateEorEmployeeDirectDepositNoteBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('eorEmployeeDirectDepositNoteForm');
		me.currentGrid = me.lookupReference('eorEmployeeDirectDepositNoteGrid');
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.parentKey = me.lookupReference('eorEmployeeId').getValue();
		formFieldValues.parentTable = 'EORPY';
		formFieldValues.userId = Helper.getLoginData().userId;
		formFieldValues.updateDatetime = Ext.Date.format(new Date(), 'Y-m-d h:i:s');
		if (me.currentForm.isValid()) {
			// update the record
			if (formFieldValues.textId != null && formFieldValues.textId != '') {
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
			}
			me.lookupReference('deleteEorEmployeeDirectDepositNote').setDisabled(true);
		}
	},
	onClearEorEmployeeDirectDepositNoteBtnClick : function(btn) {
		var me = this;
		me.lookupReference('eorEmployeeDirectDepositNoteForm').reset();
		me.lookupReference('deleteEorEmployeeDirectDepositNote').disable();
		me.lookupReference('eorEmployeeDirectDepositNoteGrid').getSelectionModel().deselectAll();
	},
	onDeleteEorEmployeeDirectDepositNoteBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('eorEmployeeDirectDepositNoteForm');
		me.currentGrid = me.lookupReference('eorEmployeeDirectDepositNoteGrid');
		var selectedRecord = me.currentGrid.getSelectionModel().getSelection()[0].data;
		selectedRecord.updateDatetime = null;
		me.deleteFormDetails(me.currentGrid, me.currentForm, selectedRecord);
	},
	onEorEmployeeDirectDepositNoteSelection : function(view, selectedRecord, item, index, event) {
		var me = this;
		if (selectedRecord != undefined) {
			// Getting the current form object
			me.currentForm = me.lookupReference('eorEmployeeDirectDepositNoteForm');
			// load record in form
			me.currentForm.loadRecord(selectedRecord);
			if (Permission.isUserAuthorized('EorEmployeePayment_RW', null) || Permission.isUserAuthorized('EorEmployeePayment_RWOWNER', null)) {
				me.lookupReference('deleteEorEmployeeDirectDepositNote').enable();
			}
		}
	},
	/* Direct Deposit Ends */

	/* Garnishment Starts */
	onGarnishTypeComboSelect : function(cmb, record, eOpts) {
		var me = this;
		var garnishType = cmb.getRawValue();
		if (garnishType == 'IRS_LEVY') {
			me.lookupReference('eorEmployeeGarnishmentsIRSLevyForm').reset();		
			me.lookupReference('rfIRSLevy').show();
			me.lookupReference('rfChildSupport').hide();
			me.lookupReference('rfBankruptcy').hide();
			me.lookupReference('rfState').hide();
			me.lookupReference('rfOther').hide();
			
		} else if (garnishType == 'CHILD_SUPPORT' || garnishType == 'SPOUSE_SUPPORT' || garnishType == 'SUPPORT') {
			me.lookupReference('rfIRSLevy').hide();
			me.lookupReference('rfChildSupport').show();
			if(garnishType == 'SPOUSE_SUPPORT'){
				me.lookupReference('eorEmployeeGarnishmentsChildSupportForm').reset();
				me.lookupReference('rfChildSupport').setTitle('Spouse Support');
			} else if(garnishType == 'CHILD_SUPPORT'){
				me.lookupReference('eorEmployeeGarnishmentsChildSupportForm').reset();
				me.lookupReference('rfChildSupport').setTitle('Child Support');
			} else {
				me.lookupReference('eorEmployeeGarnishmentsChildSupportForm').reset();
				me.lookupReference('rfChildSupport').setTitle('Support');
			}
			me.lookupReference('rfBankruptcy').hide();
			me.lookupReference('rfState').hide();
			me.lookupReference('rfOther').hide();
			
		} else if (garnishType == 'BANKRUPTCY') {
			me.lookupReference('eorEmployeeGarnishmentsBankruptcyForm').reset();
			me.lookupReference('rfIRSLevy').hide();
			me.lookupReference('rfChildSupport').hide();
			me.lookupReference('rfBankruptcy').show();
			me.lookupReference('rfState').hide();
			me.lookupReference('rfOther').hide();
			
		} else if (garnishType == 'STATE' || garnishType == 'SHERIFF' || garnishType == 'VEHICLE'  || garnishType == 'DEBT' ) {
			me.lookupReference('rfIRSLevy').hide();
			me.lookupReference('rfChildSupport').hide();
			me.lookupReference('rfBankruptcy').hide();
			me.lookupReference('rfState').show();
			if(garnishType == 'SHERIFF'){
				me.lookupReference('eorEmployeeGarnishmentsStateForm').reset();
				me.lookupReference('rfState').setTitle('Sheriff');
			} else if(garnishType == 'VEHICLE'){
				me.lookupReference('eorEmployeeGarnishmentsStateForm').reset();
				me.lookupReference('rfState').setTitle('Vehicle');
			} else if(garnishType == 'DEBT'){
				me.lookupReference('eorEmployeeGarnishmentsStateForm').reset();
				me.lookupReference('rfState').setTitle('Debt');
			} else{
				me.lookupReference('eorEmployeeGarnishmentsStateForm').reset();
				me.lookupReference('rfState').setTitle('State');
			}
			me.lookupReference('rfOther').hide();
			
		} else if (garnishType == 'OTHERS' || garnishType == 'EDUCATION') {
			me.lookupReference('rfIRSLevy').hide();
			me.lookupReference('rfChildSupport').hide();
			me.lookupReference('rfBankruptcy').hide();
			me.lookupReference('rfState').hide();
			me.lookupReference('rfOther').show();
			if(garnishType == 'EDUCATION'){
				me.lookupReference('eorEmployeeGarnishmentsOtherForm').reset();
				me.lookupReference('rfOther').setTitle('Education');
			} else{
				me.lookupReference('eorEmployeeGarnishmentsOtherForm').reset();
				me.lookupReference('rfOther').setTitle('Other');
			}
			
		} 
		
	},

	loadEorEmployeeGarnishmentTabList : function() {
		var me = this;
		me.getStore('eorEmployeeGarnishmentListTab').removeAll();
		var eorEmployeeGarnishmentStore = me.getStore('eorEmployeeGarnishmentListTab');
		var eorEmployeeId = me.lookupReference('eorEmployeeId');
		if (eorEmployeeId.getValue()) {
			eorEmployeeGarnishmentStore.getProxy().setExtraParams({
				'eorEmployeeId' : eorEmployeeId.getValue()
			});
			eorEmployeeGarnishmentStore.load();
		}
	},

	onEorEmployeeGarnishmentGridSelection : function(view, selectedRecord, item, index, event) {
		var me = this;
		if (selectedRecord != undefined) {
			// Getting the current form object
			if (selectedRecord.get('garnishmentType') == 'IRS_LEVY' ) {// IRS_LEVY
				me.currentForm = me.lookupReference('eorEmployeeGarnishmentsIRSLevyForm');
			} else if (selectedRecord.get('garnishmentType') == 'SUPPORT' || selectedRecord.get('garnishmentType') == 'SPOUSE_SUPPORT' || selectedRecord.get('garnishmentType') == 'CHILD_SUPPORT') {//SUPPORT, CHILD_SUPPORT & SPOUSE_SUPPORT
				me.currentForm = me.lookupReference('eorEmployeeGarnishmentsChildSupportForm');
			} else if (selectedRecord.get('garnishmentType') == 'BANKRUPTCY') {// BANKRUPTCY
				me.currentForm = me.lookupReference('eorEmployeeGarnishmentsBankruptcyForm');
			} else if (selectedRecord.get('garnishmentType') == 'STATE' || selectedRecord.get('garnishmentType') == 'VEHICLE' || selectedRecord.get('garnishmentType') == 'SHERIFF' || selectedRecord.get('garnishmentType') == 'DEBT') {// STATE & VEHICLE & SHERIFF & DEBT
				me.currentForm = me.lookupReference('eorEmployeeGarnishmentsStateForm');
			} else if (selectedRecord.get('garnishmentType') == 'OTHERS' || selectedRecord.get('garnishmentType') == 'EDUCATION') {// OTHER & EDUCCATION
				me.currentForm = me.lookupReference('eorEmployeeGarnishmentsOtherForm');
			}
			// load record in form
			var garnishmentTypeCombo = me.lookupReference('garnishmentTypeCombo');
			garnishmentTypeCombo.select(selectedRecord.get('garnishmentTypeId'));
			garnishmentTypeCombo.fireEvent('select', garnishmentTypeCombo, selectedRecord.get('garnishmentTypeId'));
			me.currentForm.loadRecord(selectedRecord);
			if (Permission.isUserAuthorized('EorEmployeeGarnishment_RW', null)) {
				me.lookupReference('deleteEorEmployeeGarnishment').enable();
			}
		}
	},
	loadGarnishmentTypeForm : function() {
		var me = this;
		var garnishment = me.lookupReference('garnishmentTypeCombo').getDisplayValue();
		if (garnishment == 'IRS_LEVY') {
			me.currentForm = me.lookupReference('eorEmployeeGarnishmentsIRSLevyForm');
		} else if (garnishment == 'SUPPORT' || garnishment == 'SPOUSE_SUPPORT' || garnishment == 'CHILD_SUPPORT') {
			me.currentForm = me.lookupReference('eorEmployeeGarnishmentsChildSupportForm');
		} else if (garnishment == 'BANKRUPTCY') {
			me.currentForm = me.lookupReference('eorEmployeeGarnishmentsBankruptcyForm');
		} else if (garnishment == 'STATE' || garnishment == 'VEHICLE' || garnishment == 'SHERIFF' || garnishment == 'DEBT') {
			me.currentForm = me.lookupReference('eorEmployeeGarnishmentsStateForm');
		} else if (garnishment == 'OTHERS' || garnishment == 'EDUCATION') {
			me.currentForm = me.lookupReference('eorEmployeeGarnishmentsOtherForm');
		}
		return me.currentForm;
	},

	getOutStanding : function() {
		var me = this;
		var garnishment = me.lookupReference('garnishmentTypeCombo').getDisplayValue();
		var outStanding = 0;
		if (garnishment == 'IRS_LEVY') {
			outStanding = me.lookupReference('rfIRSOutstandingCredit').getValue().substring(0, 1);
		} else if (garnishment == 'SUPPORT' || garnishment == 'SPOUSE_SUPPORT' || garnishment == 'CHILD_SUPPORT') {
			outStanding = me.lookupReference('rfChildSupportOutstandingCredit').getValue().substring(0, 1);
		} else if (garnishment == 'BANKRUPTCY') {
			outStanding = me.lookupReference('bankruptcyOutstandingCredit').getValue().substring(0, 1);
		} else if (garnishment == 'STATE' || garnishment == 'VEHICLE' || garnishment == 'SHERIFF' || garnishment == 'DEBT') {
			outStanding = me.lookupReference('rfStateOutstandingCredit').getValue().substring(0, 1);
		} else if (garnishment == 'OTHERS' || garnishment == 'EDUCATION') {
			outStanding = me.lookupReference('rfOtherOutstandingCredit').getValue().substring(0, 1);
		}
		return outStanding;
	},

	validateGarnishmentTypeForm : function() {
		var me = this;
		var garnishment = me.lookupReference('garnishmentTypeCombo').getDisplayValue();
		if (garnishment == 'IRS_LEVY') {
			me.validate = me.isIRSLEVYValid();
		} else if (garnishment == 'SUPPORT' || garnishment == 'SPOUSE_SUPPORT' || garnishment == 'CHILD_SUPPORT') {
			me.validate = me.isChildSupportValid();
		} else if (garnishment == 'BANKRUPTCY') {
			me.validate = me.isBankruptcyValid();
		} else if (garnishment == 'STATE' || garnishment == 'VEHICLE' || garnishment == 'SHERIFF' || garnishment == 'DEBT') {
			me.validate = me.isStateValid();
		} else if (garnishment == 'OTHERS' || garnishment == 'EDUCATION') {
			me.validate = me.isOtherValid();
		}
		return me.validate;
	},
	onAddUpdateEorEmployeeGarnishmentBtnClick : function(btn) {
		var me = this;
		var garnishmentTypeCombo = me.lookupReference('garnishmentTypeCombo');
		me.currentForm = me.loadGarnishmentTypeForm();
		me.currentGrid = me.lookupReference('eorEmployeeGarnishmentGrid');
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.outstandingCredit = "0.00";
		formFieldValues.eorEmployeeId = me.lookupReference('eorEmployeeId').getValue();
		formFieldValues.garnishmentTypeId = garnishmentTypeCombo.getValue();
		formFieldValues.garnishmentType = garnishmentTypeCombo.getRawValue();
		formFieldValues.userId = Helper.getLoginData().userId;
		if (me.currentForm.isValid() & me.validateGarnishmentTypeForm()) {
			// update the record
			if (formFieldValues.eorEmployeeGarnishmentId != null && formFieldValues.eorEmployeeGarnishmentId != '') {
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
			}
			garnishmentTypeCombo.reset();
			me.lookupReference('deleteEorEmployeeGarnishment').setDisabled(true);
		}
	},

	onClearEorEmployeeGarnishmentBtnClick : function() {
		var me = this;
		me.lookupReference('garnishmentTypeCombo').reset();
		me.lookupReference('deleteEorEmployeeGarnishment').disable();
		me.lookupReference('eorEmployeeGarnishmentsIRSLevyForm').reset();
		me.lookupReference('eorEmployeeGarnishmentsChildSupportForm').reset();
		me.lookupReference('eorEmployeeGarnishmentsBankruptcyForm').reset();
		me.lookupReference('eorEmployeeGarnishmentsStateForm').reset();
		me.lookupReference('eorEmployeeGarnishmentsOtherForm').reset();
		me.lookupReference('eorEmployeeGarnishmentGrid').getSelectionModel().deselectAll();
	},

	onDeleteEorEmployeeGarnishmentBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.loadGarnishmentTypeForm();
		me.currentGrid = me.lookupReference('eorEmployeeGarnishmentGrid');
		var selectedRecord = me.currentGrid.getSelectionModel().getSelection()[0].data;
		selectedRecord.updateDatetime = null;
		selectedRecord.createDatetime = null;
		me.deleteEorEmployeeGarnishmentFormDetails(me.currentGrid, me.currentForm, selectedRecord, false);
	},

	deleteEorEmployeeGarnishmentFormDetails : function(currentGrid, currentForm, formFieldValues, isGarnishmentNotes) {
		var me = this;
		if (!currentForm.isValid()) {
			return;
		}
		formFieldValues.deleted = 1;
		Ext.Msg.show({
			title : 'Confirm',
			msg : 'Are you sure you want to delete this row?',
			buttons : Ext.Msg.YESNO,
			icon : Ext.Msg.QUESTION,
			fn : function(btn) {
				if (btn === 'yes') {
					// Showing the progress bar
					me.showProgressWindow('Updating, please wait...', 'Updating...');
					// submiting the record
					me.deletingEorEmployeeGarnishmentFormDetails(Helper.DELETE_OPERATION, currentGrid, currentForm, formFieldValues, false, isGarnishmentNotes);
				} else {
					return;
				}
			}
		});
	},
	
	deletingEorEmployeeGarnishmentFormDetails : function(operation, currentGrid, currentForm, formValues, isGridListRefresh, isGarnishmentNotes) {
		var me = this;
		formValues.updateUser = Helper.getLoginUserId();
		Ext.Ajax.setTimeout(6000000);
		Ext.Ajax.request({
			url : currentForm.url,
			timeout : 6000000, // 120 seconds
			method : 'POST',
			jsonData : formValues,
			success : function(response) {
				try {
					var record = Ext.decode(response.responseText);
					if (record != undefined) {
						if (me.showPageSpecificMessageBasedUponUpdateCount(record)) {
							if (currentGrid.modelName != undefined) {
								if (isGridListRefresh == null || !isGridListRefresh) {
									var modelObj = Ext.create(currentGrid.modelName);
									// copy all record data to model object
									Ext.apply(modelObj.data, record);
									var uniqueFieldNameToSearch = modelObj.getIdProperty();
									var uniqueValueToSearch = modelObj.get(uniqueFieldNameToSearch);
									if (record.updateCount != undefined && record.updateCount >= 0) {
										me.updateStoreRecord(operation, record, currentGrid, currentForm, uniqueFieldNameToSearch, uniqueValueToSearch);
									}
								} else {
									me.reloadGrid(currentGrid, currentForm);
								}
							} else {
								Ext.MessageBox.hide();
							}
						}
					}
					if (isGarnishmentNotes) {
						me.lookupReference('deleteEorEmployeeGarnishmentNote').disable();
					} else {
						me.lookupReference('deleteEorEmployeeGarnishment').disable();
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

	// To get note list in Garnishment tab
	loadEorEmployeeGarnishmentNoteTabList : function() {
		var me = this;
		me.getStore('eorEmployeeGarnishmentNoteList').removeAll();
		var EorEmployeeGarnishmentNoteStore = me.getStore('eorEmployeeGarnishmentNoteList');
		EorEmployeeGarnishmentNoteStore.getProxy().setExtraParams({
			'parentKey' : me.lookupReference('eorEmployeeId').getValue(),
			'parentTable' : 'EORGR'
		});
		EorEmployeeGarnishmentNoteStore.load();
	},
	onAddUpdateEorEmployeeGarnishmentNoteBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('eorEmployeeGarnishmentNoteForm');
		me.currentGrid = me.lookupReference('eorEmployeeGarnishmentNoteGrid');
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.parentKey = me.lookupReference('eorEmployeeId').getValue();
		formFieldValues.parentTable = 'EORGR';
		formFieldValues.userId = Helper.getLoginData().userId;
		formFieldValues.updateDatetime = Ext.Date.format(new Date(), 'Y-m-d h:i:s');
		if (me.currentForm.isValid()) {
			// update the record
			if (formFieldValues.textId != null && formFieldValues.textId != '') {
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
			}
			me.lookupReference('deleteEorEmployeeGarnishmentNote').setDisabled(true);
		}
	},
	onClearEorEmployeeGarnishmentNoteBtnClick : function(btn) {
		var me = this;
		me.lookupReference('eorEmployeeGarnishmentNoteForm').reset();
		me.lookupReference('deleteEorEmployeeGarnishmentNote').disable();
		me.lookupReference('eorEmployeeGarnishmentNoteGrid').getSelectionModel().deselectAll();
	},
	onDeleteEorEmployeeGarnishmentNoteBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('eorEmployeeGarnishmentNoteForm');
		me.currentGrid = me.lookupReference('eorEmployeeGarnishmentNoteGrid');
		var selectedRecord = me.currentGrid.getSelectionModel().getSelection()[0].data;
		selectedRecord.updateDatetime = null;
		me.deleteEorEmployeeGarnishmentFormDetails(me.currentGrid, me.currentForm, selectedRecord, true);
	},
	onEorEmployeeGarnishmentNoteSelection : function(view, selectedRecord, item, index, event) {
		var me = this;
		if (selectedRecord != undefined) {
			// Getting the current form object
			me.currentForm = me.lookupReference('eorEmployeeGarnishmentNoteForm');
			// load record in form
			me.currentForm.loadRecord(selectedRecord);
			if (Permission.isUserAuthorized('EorEmployeeGarnishment_RW', null)) {
				me.lookupReference('deleteEorEmployeeGarnishmentNote').enable();
			}
		}
	},

	isIRSLEVYValid : function() {
		var me = this;
		if (!me.lookupReference('rfIRSActive').getValue()) {
			if (me.lookupReference('irsInActiveReason').getValue() == null) {
				Helper.showMessage('Garnishment Error', "An Inactive Reason needs to be selected if Is Active is not checked!", null, Ext.MessageBox.INFO);
				me.lookupReference('irsInActiveReason').focus();
				return false;
			}
		}
		if (me.lookupReference('irsReceived668D').getValue() == '') {
			if (me.lookupReference('irsFinalAmount').getValue() == '0.00') {
				Helper.showMessage('Garnishment Error', "If Received 668D is dated Final Amount must have a non-zero value.", null, Ext.MessageBox.INFO);
				me.lookupReference('irsFinalAmount').focus();
				return false;
			}
		}
		return true;
	},

	isChildSupportValid : function() {
		var me = this;
		if (!me.lookupReference('rfChildSupportActive').getValue()) {
			if (me.lookupReference('childSupportInActiveReason').getValue() == null) {
				Helper.showMessage('Garnishment Error', "An Inactive Reason needs to be selected if Is Active is not checked!", null, Ext.MessageBox.INFO);
				me.lookupReference('childSupportInActiveReason').focus();
				return false;
			}
		}
		if (me.lookupReference('childSupportCaseIdentifier').getValue() == '' && me.lookupReference('childSupportOrderIdentifier').getValue() == '') {
			Helper.showMessage('Garnishment Error', "Either Order Identifier OR Case Identifier must have a value.", null, Ext.MessageBox.INFO);
			me.lookupReference('childSupportCaseIdentifier').focus();
			return false;
		}
		return true;
	},

	isBankruptcyValid : function() {
		var me = this;
		if (!me.lookupReference('rfBankruptcyActive').getValue()) {
			if (me.lookupReference('bankruptcyInActiveReason').getValue() == null) {
				Helper.showMessage('Garnishment Error', "An Inactive Reason needs to be selected if Is Active is not checked!", null, Ext.MessageBox.INFO);
				me.lookupReference('bankruptcyInActiveReason').focus();
				return false;
			}
		}
		if (me.lookupReference('bankruptcyVendorId').getValue() == '' || me.lookupReference('bankruptcyVendorId').getValue() == '0') {
			Helper.showMessage('Garnishment Error', "Vendor is required.", null, Ext.MessageBox.INFO);
			me.lookupReference('bankruptcyVendorNumber').focus();
			return false;
		}
		return true;
	},

	isOtherValid : function() {
		var me = this;
		if (!me.lookupReference('rfOtherActive').getValue()) {
			if (me.lookupReference('otherInActiveReason').getValue() == null) {
				Helper.showMessage('Garnishment Error', "An Inactive Reason needs to be selected if Is Active is not checked!", null, Ext.MessageBox.INFO);
				me.lookupReference('otherInActiveReason').focus();
				return false;
			}
		}
		return true;
	},

	isStateValid : function() {
		var me = this;
		if (!me.lookupReference('rfStateActive').getValue()) {
			if (me.lookupReference('stateInActiveReason').getValue() == null) {
				Helper.showMessage('Garnishment Error', "An Inactive Reason needs to be selected if Is Active is not checked!", null, Ext.MessageBox.INFO);
				me.lookupReference('stateInActiveReason').focus();
				return false;
			}
		}
		return true;
	},
	/* Garnishment ends */

	/* State W4 Starts */
	loadEorEmployeeStateW4TabList : function() {
		var me = this;
		var stateW4ComboStore = me.getStore('stateW4ComboList');
		var eorEmployeeId = me.lookupReference('eorEmployeeId');
		if (eorEmployeeId.getValue()) {
			stateW4ComboStore.getProxy().setExtraParams({
				'eorEmployeeId' : eorEmployeeId.getValue()
			});
			stateW4ComboStore.load();
		}
	},

	/* State W4 ends */

	/* Trust Fund Starts */
	loadEorEmployeeTrustFundTabList : function() {
		var me = this;
		var eorEmployeeTrustFundStore = me.getStore('eorEmployeeTrustFundListTab');
		var eorEmployeeId = me.lookupReference('eorEmployeeId');
		if (eorEmployeeId.getValue()) {
			eorEmployeeTrustFundStore.getProxy().setExtraParams({
				'eorEmployeeId' : eorEmployeeId.getValue()
			});
			eorEmployeeTrustFundStore.load();
		}
	},

	onEorEmployeeMinorTrustFundGridSelection : function(view, selectedRecord, item, index, event) {
		var me = this;
		if (selectedRecord != undefined) {
			// Getting the current form object
			me.currentForm = me.lookupReference('eorEmployeeMinorTrustFundForm');
			// load record in form
			me.currentForm.loadRecord(selectedRecord);
			if (Permission.isUserAuthorized('EorEmployeeMinorTrustFund_RW', null)) {
				me.lookupReference('deleteEorEmployeeMinorTrustFund').enable();
			}
		}
	},

	onAddUpdateEorEmployeeMinorTrustFundBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('eorEmployeeMinorTrustFundForm');
		me.currentGrid = me.lookupReference('eorEmployeeMinorTrustFundGrid');
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.eorEmployeeId = me.lookupReference('eorEmployeeId').getValue();
		formFieldValues.expiryDate = me.lookupReference('expiryDateMinorTrustFund').getValue();
		formFieldValues.minimumContract = me.lookupReference('minimumContractMTF').getValue();
		formFieldValues.userId = Helper.getLoginData().userId;
		if (me.currentForm.isValid() && me.isMinorTrustFundValidate() && me.isMTFBankDetailsValid(formFieldValues)) {
			// update the record
			if (formFieldValues.eorEmployeeMinorTrustFundId != null && formFieldValues.eorEmployeeMinorTrustFundId != '') {
				if(formFieldValues.bankAccount != null && !Ext.isEmpty(formFieldValues.bankAccount.replace(/\s/g, ''))){
					me.checkMTFBankAccountExistOrNot(me.currentGrid, me.currentForm, formFieldValues, true);
				}else{
					me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
				}
			} else { // new record saving
				if (me.checkDuplicateMTF(formFieldValues) && formFieldValues.bankAccount != null && !Ext.isEmpty(formFieldValues.bankAccount.replace(/\s/g, ''))) {
					me.checkMTFBankAccountExistOrNot(me.currentGrid, me.currentForm, formFieldValues, false);
				}else if(me.checkDuplicateMTF(formFieldValues)){
					me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
				}
			}
			me.lookupReference('deleteEorEmployeeMinorTrustFund').setDisabled(true);
		}
	},
	
	checkMTFBankAccountExistOrNot : function(currentGrid, currentForm, formFieldValues, isUpdate) {
		var me = this;
		var paramsObject = {
			eorEmployeeMinorTrustFundId : formFieldValues.eorEmployeeMinorTrustFundId,
			bankAccount : formFieldValues.bankAccount,
			sscnNumber         : me.lookupReference('txtEmployeeDataSSN').getValue()
		}		
		Ext.Ajax.request({
			url : 'eorEmployeeController/checkMinorTrustFundBankAccountExistOrNot',
			timeout : 360000,
			method : 'GET',
			params : paramsObject,
			success : function(response) {
				try {
					var result = response.responseText;
					Ext.MessageBox.hide();
					if (!Ext.isEmpty(result)) {
						Helper.showMessage('Minor Trust Fund Error', result, null, Ext.MessageBox.INFO);
						return false;
					} else {
						me.saveFormDetails(currentGrid, currentForm, formFieldValues, isUpdate);
					}
				} catch (ex) {
					// Hide the progress bar upon success of operation
					Ext.MessageBox.hide();
					Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
				}
			},
			failure : function(response) {
				Ext.MessageBox.hide();
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				}
			}
		});
	},
	
	onBankNameChange : function() {
		var me = this;
		var bankNameMTF = me.lookupReference('bankNameMTF').getValue();
		if (!Ext.isEmpty(bankNameMTF)) {
			me.lookupReference('bankAddressMTF').enable();
			me.lookupReference('bankcityMTF').enable();
			me.lookupReference('bankStateMTF').enable();
			me.lookupReference('zipMTF').enable();
		} else{
			me.lookupReference('bankAddressMTF').reset();
			me.lookupReference('bankcityMTF').reset();
			me.lookupReference('bankStateMTF').reset();
			me.lookupReference('zipMTF').reset();
			me.lookupReference('bankAddressMTF').disable();
			me.lookupReference('bankcityMTF').disable();
			me.lookupReference('bankStateMTF').disable();
			me.lookupReference('zipMTF').disable();
		}
	},

	onClearEorEmployeeMinorTrustFundBtnClick : function() {
		var me = this;
		me.lookupReference('eorEmployeeMinorTrustFundForm').reset();
		me.lookupReference('deleteEorEmployeeMinorTrustFund').disable();
		me.lookupReference('eorEmployeeMinorTrustFundGrid').getSelectionModel().deselectAll();
	},

	onDeleteEorEmployeeMinorTrustFundBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('eorEmployeeMinorTrustFundForm');
		me.currentGrid = me.lookupReference('eorEmployeeMinorTrustFundGrid');
		var selectedRecord = me.currentGrid.getSelectionModel().getSelection()[0].data;
		selectedRecord.updateDatetime = null;
		selectedRecord.createDatetime = null;
		me.deleteFormDetails(me.currentGrid, me.currentForm, selectedRecord);
	},

	onMinorTrustFundComboSelect : function() {
		var me = this;
		var minorTrust = me.lookupReference('stateMinorTrustFund').getSelectedRecord();
		var expDate = me.calculateMinorExpiryDate(minorTrust.get('cutOffAge'), me.lookupReference('dtEmployeeBirthDate').getRawValue());
		me.lookupReference('expiryDateMinorTrustFund').setValue(expDate);
		me.lookupReference('minimumContractMTF').setValue(minorTrust.get('minimumContractAmount'));
		me.lookupReference('withholdPercentMTF').setValue(minorTrust.get('percentage'));
	},

	calculateMinorExpiryDate : function(cutOffAge, dob) {
		var dobArray = [];
		dobArray = dob.split("-");
		var bYr = parseInt(dobArray[0]);
		var expDate = cutOffAge + bYr + '-' + dobArray[1] + '-' + dobArray[2];
		return expDate;
	},

	isMinorTrustFundValidate : function() {
		var me = this;
		if (me.lookupReference('withholdPercentMTF').getValue() < me.lookupReference('stateMinorTrustFund').getSelectedRecord().get('percentage')) {
			Helper.showMessage('Minor Trust Fund Error', "The Withhold % cannot be less than the State minumum of " + me.lookupReference('stateMinorTrustFund').getSelectedRecord().get('percentage') + " %", null, Ext.MessageBox.INFO);
			me.lookupReference('withholdPercentMTF').focus();
			return false;
		}
		if (me.lookupReference('vendorIdMTF').getValue() == '' && me.lookupReference('vendor2IdMTF').getValue() != '') {
			Helper.showMessage('Minor Trust Fund Error', "Vendor2 cannot be submitted if Vendor is blank.", null, Ext.MessageBox.INFO);
			me.lookupReference('vendorNumberMTF').focus();
			return false;
		}
		return true;
	},

	checkDuplicateMTF : function(formFieldValues) {
		var me = this;
		var gridListStore = me.lookupReference('eorEmployeeMinorTrustFundGrid').getStore();
		var recordCount = gridListStore.getCount();
		for (var i = 0; i < recordCount; i++ ) {
			var record = gridListStore.data.items[i];
			if ((formFieldValues.state == record.get('state'))) {
				Helper.showMessage('Minor Trust Fund Error', formFieldValues.state + " already exists.  Please click on the state in the list and make your changes.", null, Ext.MessageBox.INFO);
				me.lookupReference('stateMinorTrustFund').focus();
				return false;
			}
		}
		return true;
	},
	
	isMTFBankDetailsValid : function(formFieldValues) {
		var me = this;
		var bankNameMTF = me.lookupReference('bankNameMTF').getValue();
		var bankRouteMTF = me.lookupReference('bankRouteMTF').getValue();
		var bankAccountMTF = me.lookupReference('bankAccountMTF').getValue();
		var bankAddressMTF = me.lookupReference('bankAddressMTF').getValue();
		var bankcityMTF = me.lookupReference('bankcityMTF').getValue();
		var bankStateMTF = me.lookupReference('bankStateMTF').getValue();
		var zipMTF = me.lookupReference('zipMTF').getValue();
		var regExp1 = /^\d{5}$/;
		var regExp2 = /^\d{5}-\d{4}$/;
		
		if (!Ext.isEmpty(bankNameMTF) && !Ext.isEmpty(bankRouteMTF) && !Ext.isEmpty(bankAccountMTF)) {
			if (!me.isMTFBankRouteValid()) {
				return false;
			}
			if (me.checkMTFDuplicateBankDetails(formFieldValues)) {
				Helper.showMessage('Minor Trust Fund Alert', "An existing Minor Trust Fund with the same Bank Name, Bank Route and Bank Account exists and cannot be duplicated.<br/>Please use a different Bank Account.", null, Ext.MessageBox.INFO);
				me.lookupReference('bankNameMTF').focus();
				return false;
			}
		} else if (!Ext.isEmpty(bankNameMTF) || !Ext.isEmpty(bankRouteMTF) || !Ext.isEmpty(bankAccountMTF)){
			Helper.showMessage('Minor Trust Fund Error', "Please enter Bank Name, Route and Account number.", null, Ext.MessageBox.INFO);
			return false;
		}
		
		if (!Ext.isEmpty(bankAddressMTF) && !Ext.isEmpty(bankcityMTF) && !Ext.isEmpty(bankStateMTF) && !Ext.isEmpty(zipMTF)) {
			if (zipMTF.toString().trim().length < 5) {
				Helper.showMessage('Minor Trust Fund Error', "Zip code should be at least of 5 digits", null, Ext.MessageBox.INFO);
				me.lookupReference('zipMTF').focus();
				return false;
			}
			
			if (!(regExp1.test(zipMTF.trim()) || regExp2.test(zipMTF.trim()))) {
				Helper.showMessage( 'Minor Trust Fund Error',"Zip is not valid ", null, Ext.MessageBox.INFO);
				me.lookupReference('zipMTF').focus();
				return false;
			}
			
		} else if (!Ext.isEmpty(bankAddressMTF) || !Ext.isEmpty(bankcityMTF) || !Ext.isEmpty(bankStateMTF) || !Ext.isEmpty(zipMTF)) {
			Helper.showMessage('Minor Trust Fund Error', "Please enter Bank Address, City, State and Zip Code.", null, Ext.MessageBox.INFO);
			return false;
		}
		return true;
	},
	
	isMTFBankRouteValid : function() {
		var me = this;
		var bankRouteMTF = me.lookupReference('bankRouteMTF');
		var strBankRoute = bankRouteMTF.getValue();
		
		if (!Ext.isEmpty(strBankRoute)) {
			if (strBankRoute.startsWith("4") || strBankRoute.startsWith("5") || strBankRoute.startsWith("9")) {
				Helper.showMessage('Minor Trust Fund Alert', "Invalid bank routing number. Please verify.", null, Ext.MessageBox.INFO);
				bankRouteMTF.focus();
				return false;
			}
			var bankRouting2Digit = parseInt(strBankRoute.substring(0, 2));
	
			var bankRouteCheckSum = 3 * (parseInt("" + strBankRoute.charAt(0)) + parseInt("" + strBankRoute.charAt(3)) + parseInt("" + strBankRoute.charAt(6))) + 7 * (parseInt("" + strBankRoute.charAt(1)) + parseInt("" + strBankRoute.charAt(4)) + parseInt("" + strBankRoute.charAt(7)))
					+ ((parseInt("" + strBankRoute.charAt(2)) + parseInt("" + strBankRoute.charAt(5)) + parseInt("" + strBankRoute.charAt(8))));
	
			if (bankRouteCheckSum % 10 != 0 || !((bankRouting2Digit >= 0 && bankRouting2Digit <= 12) || (bankRouting2Digit >= 21 && bankRouting2Digit <= 32) || (bankRouting2Digit >= 61 && bankRouting2Digit <= 72) || bankRouting2Digit == 80)) {
				Helper.showMessage('Minor Trust Fund Alert', "Invalid bank routing number. Please verify.", null, Ext.MessageBox.INFO);
				bankRouteMTF.focus();
				return false;
			}
		}
		return true;
	},
	checkMTFDuplicateBankDetails : function(formFieldValues) {
		var me = this;
		var gridListStore = me.lookupReference('eorEmployeeMinorTrustFundGrid').getStore();
		var recordCount = gridListStore.getCount();
		for (var i = 0; i < recordCount; i++ ) {
			var record = gridListStore.getAt(i);
			if ((formFieldValues.eorEmployeeMinorTrustFundId != record.get('eorEmployeeMinorTrustFundId')) && (formFieldValues.bankName == record.get('bankName')) && (formFieldValues.bankRoute == record.get('bankRoute')) && (formFieldValues.bankAccount == record.get('bankAccount'))) {
				return true;
			}
		}
		return false;
	},

	// To get note list in Trust Fund tab
	loadEorEmployeeMinorTrustFundNoteTabList : function() {
		var me = this;
		var eorEmployeeMinorTrustFundNoteStore = me.getStore('eorEmployeeMinorTrustFundNoteList');
		eorEmployeeMinorTrustFundNoteStore.getProxy().setExtraParams({
			'parentKey' : me.lookupReference('eorEmployeeId').getValue(),
			'parentTable' : 'EORTF'
		});
		eorEmployeeMinorTrustFundNoteStore.load();
	},
	onAddUpdateEorEmployeeMinorTrustFundNoteBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('eorEmployeeMinorTrustFundNoteForm');
		me.currentGrid = me.lookupReference('eorEmployeeMinorTrustFundNoteGrid');
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.parentKey = me.lookupReference('eorEmployeeId').getValue();
		formFieldValues.parentTable = 'EORTF';
		formFieldValues.userId = Helper.getLoginData().userId;
		formFieldValues.updateDatetime = Ext.Date.format(new Date(), 'Y-m-d h:i:s');
		if (me.currentForm.isValid()) {
			// update the record
			if (formFieldValues.textId != null && formFieldValues.textId != '') {
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
			}
			me.lookupReference('deleteEorEmployeeMinorTrustFundNote').setDisabled(true);
		}
	},
	onClearEorEmployeeMinorTrustFundNoteBtnClick : function(btn) {
		var me = this;
		me.lookupReference('eorEmployeeMinorTrustFundNoteForm').reset();
		me.lookupReference('deleteEorEmployeeMinorTrustFundNote').disable();
		me.lookupReference('eorEmployeeMinorTrustFundNoteGrid').getSelectionModel().deselectAll();
	},
	onDeleteEorEmployeeMinorTrustFundNoteBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('eorEmployeeMinorTrustFundNoteForm');
		me.currentGrid = me.lookupReference('eorEmployeeMinorTrustFundNoteGrid');
		var selectedRecord = me.currentGrid.getSelectionModel().getSelection()[0].data;
		selectedRecord.updateDatetime = null;
		me.deleteFormDetails(me.currentGrid, me.currentForm, selectedRecord);
	},
	onEorEmployeeMinorTrustFundNoteSelection : function(view, selectedRecord, item, index, event) {
		var me = this;
		if (selectedRecord != undefined) {
			// Getting the current form object
			me.currentForm = me.lookupReference('eorEmployeeMinorTrustFundNoteForm');
			// load record in form
			me.currentForm.loadRecord(selectedRecord);
			if (Permission.isUserAuthorized('EorEmployeeMinorTrustFund_RW', null)) {
				me.lookupReference('deleteEorEmployeeMinorTrustFundNote').enable();
			}
		}
	},
	/* Trust Fund ends */

	/* State W4 Starts */
	onStateW4ComboSelect : function(cmb, record, eopts) {
		var me = this;
		// write code here after state combo select
		me.lookupReference('fieldSetStateW4Param').removeAll(true);
		// clearing all reference holder of child items of this
		// container
		me.lookupReference('fieldSetStateW4Param').clearReferences();
		// get state params based upon state code
		if (cmb.getSelectedRecord()) {
			if (cmb.getRawValue() != '---') {
				me.getStateParams(cmb.getSelectedRecord().get('abbreviation'), cmb.getSelectedRecord().get('effectiveDate'), me.lookupReference('eorEmployeeId').getValue());
			}
		}
	},

	getStateParams : function(state, effectiveDate, eorEmployeeId) {
		var me = this;
		// get the params list based upon state code
		var stateParamsStore = Helper.getStoreObject('eorEmployeeController/getW4StateParamsList', 'CapsPay.model.eor.StateParams', {
			'state' : state,
			'effectiveDate' : effectiveDate,
			'eorEmployeeId' : eorEmployeeId
		}, false);
		stateParamsStore.load(function(records, operation, success) {
			if (success) {
				var paramsList = records;
				me.buildStateParamsUI(paramsList);
			}
		});

	},

	buildStateParamsUI : function(paramsList) {
		var me = this;
		var stateParamsFieldSet = me.lookupReference('fieldSetStateW4Param');
		selectedState = Ext.ComponentQuery.query('#stateW4Combo')[0].getValue();
		var hiddenfield = Ext.create('Ext.container.Container', {
			items : [{
				xtype : 'hiddenfield',
				fieldLabel : 'Count',
				reference : 'hfCount',
				value : paramsList.length
			}]
		});
		stateParamsFieldSet.add(hiddenfield);
		for (var i = 0; i < paramsList.length; i++ ) {
			var parameterType = paramsList[i].get('internalParamName');
			var fields = null;
			switch (parameterType) {
				case 'FILINGSTATUS':
				case 'RESIDENT_COUNTY_JAN_1':
				case 'PERCENTSTATE':
				case 'SUPPLEMENTAL':
				case 'WITHHOLDINGCODE':
				case 'RATETABLE':
				case 'ADDITIONALVETERAN':
				case 'ALLOWANCEBASEDONSPECIALDEDUCTION':
				case 'PREDOMINANT_CITY':
				case 'PERSONALEXEMPTION':
				case 'PRINCIPALEMPLOYMENT' :
					if(selectedState == "IA" && parameterType == "FILINGSTATUS"){
						me.filingStatusField = paramsList[i];
						fields = me.createCombo(paramsList[i], i);
					} else {
						fields = me.createCombo(paramsList[i], i);
					}
					break;
				case 'BASICALLOWANCES':
				case 'DEPENDENTEXEMPTIONS':
				case 'PERSONALEXEMPTIONS':
				case 'DEPENDENT_EXEMPTIONS_FIRST_CLAIM':
				case 'ADOPTION_EXEMPTIONS':
				case 'MOST_RECENT_WH':
				case 'ADDITIONALALLOWANCES':
				case 'REGULARALLOWANCES':
				case 'DEPENDENTS':
				case 'DEPENDENTALLOWANCES':
				case 'TOTALDEPENDENTS':
				case 'WORKING_IN_NON_RECIPROCAL':
				case 'TOTALALLOWANCESNYC':
				case 'NUMBERDEPENDENTS':
				case 'AGEANDBLINDNESSEXEMPTIONS':
				case 'ALLOWANCEBASEDONDEDUCTIONSOPTIONAL':
				case 'PERSONALALLOWANCES':
				case 'NUM_EMPLOYEES':
				case 'ADDITIONALCOUNTYWITHHOLDING' :
					fields = me.createNumberField(paramsList[i], i);
					break;
				case 'ADDITIONALWITHHOLDING':
				case 'REDUCEDWITHHOLDING':
				case 'REDUCED_WH_AMT':
				case 'ADDITIONALWH-NYC':
				case 'ADDITIONALWH-YONKERS':
				case 'ADDITIONALWHPERCENTAGE':
				case 'COUNTYPERCENT':
				case 'NONRESPERCENTAGE':
				case 'DEPENDENTS_AMT':
				case 'DEDUCTIONS':
				case 'OTHER_INCOME':
				case 'ANNUAL_WAGES':
				case 'HOURLY_RATE':
				case 'COMPANY_WAGES_YTD':
				case 'TOTALEXEMPTIONAMT':
				case 'QUARTERLY_GROSS_PAYROLL_AMT':
					fields = me.createCustomNumberField(paramsList[i], i);
					break;
				case 'EXEMPTEXPIRY':
					fields = me.createDateField(paramsList[i], i);
					break;
				case 'EXEMPT':
				case 'LOWINCOMETAXRATES':
				case 'TEXARKANARESIDENT':
				case 'POLITICALSUBDIVISION':
				case 'NONRESCERTIFICATE':
				case 'PERSONALBLINDNESS':
				case 'SPOUSEBLINDNESS':
				case 'HEADOFHOUSEHOLD':
				case 'FULLTIMESTUDENT':
				case 'RESIDENT':
				case 'MINIMUMRATE':
				case 'OPTIONALMARRIED':
				case 'TWOEARNERPERCENT':
				case '2020_W4':
				case 'TWO_JOBS':
				case 'YOUTH_EXEMPTION':
				case 'NJ_2020_ORIGINAL_RATE':
				case 'PA_RESIDENT_EXEMPTION':
				case 'DISABLE_PRORATION':
				case 'PRIMARY_EIT':
				case 'SPOUSEWORKS':
					fields = me.createRadioField(paramsList[i], i);
					break;
				//Params for Detroit Income Tax
				case 'SELFEXEMPTION':
				case 'SPOUSEEXEMPTION':
				case 'CHILDEXEMPTION':
					fields = me.createNumberFieldForDetriot(paramsList[i], i);
					break;
				case 'TOTALEXEMPTIONS':
					fields = me.createNumberFieldForTotalExempt(paramsList[i], i);
					break;
				case 'TOTALALLOWANCES':	
				case 'TOTAL_ALLOWANCE_VALUE':
					if(selectedState == "IA" && parameterType == "TOTALALLOWANCES"){
						me.displayFieldValues = paramsList[i];
						fields = me.createDisplayField(paramsList[i], i);
					} else {
						fields = me.createNumberField(paramsList[i], i);
					}
					break;
				default:
					//console.log('REPORT PARAMETER NOT FOUND!');
					break;
			}
			if (fields != null)
				stateParamsFieldSet.add(fields);
		}
		stateParamsFieldSet.add(me.createUpdateUser(paramsList[0], 0));
		// perform sizing of child items
		me.getView().updateLayout();
	},
	createUpdateUser : function(record, i, defaultValues) {
		var updateDatetime = record.get('updateDatetime').substring(0, 10);
		if (updateDatetime == '1970-01-01') {
			updateDatetime = '';
		} else {
			updateDatetime = record.get('updateDatetime');
		}
		var updateUser = Ext.create('Ext.container.Container', {
			layout : {
				type : 'column',
				pack : 'start'
			},
			margin : '5 0 0 0',
			items : [{
				xtype : 'displayfield',
				fieldLabel : 'Updated Userid',
				minWidth : 200,
				value : record.get('userId'),
				name : 'userId'
			}, {
				xtype : 'tbspacer',
				width : 120
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Update Date',
				value : updateDatetime,
				name : 'updateDatetime'
			}]
		});
		return updateUser;
	},
	createCombo : function(record, i, defaultValues) {
		var me = this;
		var cmb = Ext.create('Ext.form.Panel', {
			layout : {
				type : 'column',
				pack : 'start'
			},
			border : false,
			reference : 'eorEmployeeW4StateForm' + i,
			items : [{
				xtype : 'customtextfield',
				fieldLabel : 'eorEmployeeW4State Id',
				hidden : true,
				value : record.get('eorEmployeeW4StateId'),
				name : 'eorEmployeeW4StateId',
				anchor : '70%'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'internalParamName',
				hidden : true,
				name : 'internalParamName',
				value : record.get('internalParamName'),
				anchor : '70%'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'IsCurrentStateW4',
				hidden : true,
				name : 'isCurrentStateW4',
				value : record.get('isCurrentStateW4'),
				anchor : '70%'
			}, {
				xtype : 'combo',
				fieldLabel : record.get('description'),
				labelWidth : 160,
				labelSeparator : '',
				selectOnFocus : true,
				minWidth : 500,
				margin : '5 0 0 0',
				value : record.get('defaultValue'),
				queryMode : 'local',
				store : me.populateStore(record),
				name : 'paramValue',
				itemId : 'combo' + i,
				listeners : {
                    change: function (cmb, record, eOpts){
						var radioCheck = Ext.ComponentQuery.query('#exemptExpiryRadio');
						if(radioCheck != undefined && radioCheck.length > 0){
							radioCheck.forEach(radioCheckFunction);
							function radioCheckFunction(radio, index){
								if(selectedState == "IA" && (radio.fieldLabel == "Spouse Works" || radio.fieldLabel == "Non Resident Certificate")) {
									//radio.setValue({paramValue : false});
									radio.hide();
								} else if(selectedState == "IA" && (radio.fieldLabel == "Spouse Works" || radio.fieldLabel == "Non Resident Certificate")) {
									var value = spouseField.data.paramValue == "true" ? true : false;
									radio.hide();
									//radio.setValue({paramValue : value});
								}
                            }
						}
                    }
                }
			}, {
				xtype : 'label',
				width : 17,
				margin : '10 0 0 2',
				cls : 'info-icon',
				listeners : {
					render : function(p) {
						var theElem = p.getEl();
						var theTip = Ext.create('Ext.tip.Tip', {
							html : record.get('helpText'),
							margin : '10 0 0 20',
							shadow : false
						});

						p.getEl().on('mouseover', function() {
							theTip.showAt(theElem.getX(), theElem.getY());
						});

						p.getEl().on('mouseleave', function() {
							theTip.hide();
						});
					}
				}
			}]
		});
		if (record.get('paramValue') != '') {
			Ext.ComponentQuery.query('#combo' + i)[0].setValue(record.get('paramValue'));
		}
		return cmb;
	},

	createNumberField : function(record, i, defaultValues) {
		defaultValues = null;
		var genericNumberField = Ext.create('Ext.form.Panel', {
			layout : {
				type : 'column',
				pack : 'start'
			},
			border : false,
			reference : 'eorEmployeeW4StateForm' + i,
			items : [{
				xtype : 'customtextfield',
				fieldLabel : 'eorEmployeeW4State Id',
				hidden : true,
				reference : 'eorEmployeeW4StateId' + i,
				value : record.get('eorEmployeeW4StateId'),
				name : 'eorEmployeeW4StateId',
				anchor : '70%'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'internalParamName',
				hidden : true,
				name : 'internalParamName',
				value : record.get('internalParamName'),
				anchor : '70%'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'isCurrentStateW4',
				hidden : true,
				name : 'isCurrentStateW4',
				value : record.get('isCurrentStateW4'),
				anchor : '70%'
			}, {
				xtype : 'numberfield',
				labelSeparator : '',
				labelWidth : 160,
				minWidth : 500,
				margin : '5 0 0 0',
				hideTrigger : true,
				keyNavEnabled : false,
				mouseWheelEnabled : false,
				fieldLabel : record.get('description'),
				value : record.get('defaultValue'),
				name : 'paramValue',
				itemId : 'nf' + i
			}, {
				xtype : 'label',
				width : 17,
				margin : '10 0 0 2',
				cls : 'info-icon',
				listeners : {
					render : function(p) {
						var theElem = p.getEl();
						var theTip = Ext.create('Ext.tip.Tip', {
							html : record.get('helpText'),
							margin : '10 0 0 20',
							shadow : false
						});

						p.getEl().on('mouseover', function() {
							theTip.showAt(theElem.getX(), theElem.getY());
						});

						p.getEl().on('mouseleave', function() {
							theTip.hide();
						});
					}
				}
			}]
		});
		if (record.get('paramValue') != '') {
			Ext.ComponentQuery.query('#nf' + i)[0].setValue(record.get('paramValue'));
		}
		return genericNumberField;
	},

	createCustomNumberField : function(record, i, defaultValues) {
		defaultValues = null;
		var genericNumberField = Ext.create('Ext.form.Panel', {
			layout : {
				type : 'column',
				pack : 'start'
			},
			border : false,
			reference : 'eorEmployeeW4StateForm' + i,
			items : [{
				xtype : 'customtextfield',
				fieldLabel : 'eorEmployeeW4State Id',
				hidden : true,
				reference : 'eorEmployeeW4StateId' + i,
				value : record.get('eorEmployeeW4StateId'),
				name : 'eorEmployeeW4StateId',
				anchor : '70%'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'internalParamName',
				hidden : true,
				name : 'internalParamName',
				value : record.get('internalParamName'),
				anchor : '70%'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'isCurrentStateW4',
				hidden : true,
				name : 'isCurrentStateW4',
				value : record.get('isCurrentStateW4'),
				anchor : '70%'
			}, {
				xtype : 'customnumberfield',
				labelSeparator : '',
				fieldLabel : record.get('description'),
				labelWidth : 160,
				minWidth : 500,
				margin : '5 0 0 0',
				value : record.get('defaultValue'),
				name : 'paramValue',
				itemId : 'customnf' + i
			}, {
				xtype : 'label',
				width : 17,
				margin : '10 0 0 2',
				cls : 'info-icon',
				listeners : {
					render : function(p) {
						var theElem = p.getEl();
						var theTip = Ext.create('Ext.tip.Tip', {
							html : record.get('helpText'),
							margin : '10 0 0 20',
							shadow : false
						});

						p.getEl().on('mouseover', function() {
							theTip.showAt(theElem.getX(), theElem.getY());
						});

						p.getEl().on('mouseleave', function() {
							theTip.hide();
						});
					}
				}
			}]
		});
		if (record.get('paramValue') != '') {
			Ext.ComponentQuery.query('#customnf' + i)[0].setValue(record.get('paramValue'));
		}
		return genericNumberField;
	},
	
	createNumberFieldForDetriot : function(record, i, defaultValues) {
		defaultValues = null;
		var genericNumberField = Ext.create('Ext.form.Panel', {
			layout : {
				type : 'column',
				pack : 'start'
			},
			border : false,
			reference : 'eorEmployeeW4StateForm' + i,
			items : [{
				xtype : 'customtextfield',
				fieldLabel : 'eorEmployeeW4State Id',
				hidden : true,
				reference : 'eorEmployeeW4StateId' + i,
				value : record.get('eorEmployeeW4StateId'),
				name : 'eorEmployeeW4StateId',
				anchor : '70%'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'internalParamName',
				hidden : true,
				name : 'internalParamName',
				value : record.get('internalParamName'),
				anchor : '70%'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'isCurrentStateW4',
				hidden : true,
				name : 'isCurrentStateW4',
				value : record.get('isCurrentStateW4'),
				anchor : '70%'
			}, {
				xtype : 'numberfield',
				labelSeparator : '',
				labelWidth : 160,
				minWidth : 500,
				margin : '5 0 0 0',
				hideTrigger : true,
				keyNavEnabled : false,
				mouseWheelEnabled : false,
				fieldLabel : record.get('description'),
				value : record.get('defaultValue'),
				name : 'paramValue',
				reference : record.get('internalParamName'),
				itemId : 'nf' + i,
				listeners : {
					blur : 'onCalculateTotalExempt'
				}
			}, {
				xtype : 'label',
				width : 17,
				margin : '10 0 0 2',
				cls : 'info-icon',
				listeners : {
					render : function(p) {
						var theElem = p.getEl();
						var theTip = Ext.create('Ext.tip.Tip', {
							html : record.get('helpText'),
							margin : '10 0 0 20',
							shadow : false
						});

						p.getEl().on('mouseover', function() {
							theTip.showAt(theElem.getX(), theElem.getY());
						});

						p.getEl().on('mouseleave', function() {
							theTip.hide();
						});
					}
				}
			}]
		});
		if (record.get('paramValue') != '') {
			Ext.ComponentQuery.query('#nf' + i)[0].setValue(record.get('paramValue'));
		}
		return genericNumberField;
	},
	
	onCalculateTotalExempt : function() {
		var me = this;
		var selfExempt = parseFloat(me.lookupReference('SELFEXEMPTION').getValue());
		var spouseExempt = parseFloat(me.lookupReference('SPOUSEEXEMPTION').getValue());
		var childExempt = parseFloat(me.lookupReference('CHILDEXEMPTION').getValue());
		var total = selfExempt + spouseExempt + childExempt;
		me.lookupReference('TOTALEXEMPTIONS').setValue(total);
	},
	
	createNumberFieldForTotalExempt : function(record, i, defaultValues) {
		defaultValues = null;
		var genericNumberField = Ext.create('Ext.form.Panel', {
			layout : {
				type : 'column',
				pack : 'start'
			},
			border : false,
			reference : 'eorEmployeeW4StateForm' + i,
			items : [{
				xtype : 'customtextfield',
				fieldLabel : 'eorEmployeeW4State Id',
				hidden : true,
				reference : 'eorEmployeeW4StateId' + i,
				value : record.get('eorEmployeeW4StateId'),
				name : 'eorEmployeeW4StateId',
				anchor : '70%'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'internalParamName',
				hidden : true,
				name : 'internalParamName',
				value : record.get('internalParamName'),
				anchor : '70%'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'isCurrentStateW4',
				hidden : true,
				name : 'isCurrentStateW4',
				value : record.get('isCurrentStateW4'),
				anchor : '70%'
			}, {
				xtype : 'numberfield',
				labelSeparator : '',
				labelWidth : 160,
				minWidth : 500,
				margin : '5 0 0 0',
				hideTrigger : true,
				keyNavEnabled : false,
				mouseWheelEnabled : false,
				fieldLabel : record.get('description'),
				value : record.get('defaultValue'),
				name : 'paramValue',
				reference : record.get('internalParamName'),
				readOnly : true,
				itemId : 'nf' + i
			}, {
				xtype : 'label',
				width : 17,
				margin : '10 0 0 2',
				cls : 'info-icon',
				listeners : {
					render : function(p) {
						var theElem = p.getEl();
						var theTip = Ext.create('Ext.tip.Tip', {
							html : record.get('helpText'),
							margin : '10 0 0 20',
							shadow : false
						});

						p.getEl().on('mouseover', function() {
							theTip.showAt(theElem.getX(), theElem.getY());
						});

						p.getEl().on('mouseleave', function() {
							theTip.hide();
						});
					}
				}
			}]
		});
		if (record.get('paramValue') != '') {
			Ext.ComponentQuery.query('#nf' + i)[0].setValue(record.get('paramValue'));
		}
		return genericNumberField;
	},

	createRadioField : function(record, i, defaultValues) {
		var me = this;
		var paramValue = !Ext.isEmpty(record.get('paramValue')) && record.get('paramValue').toUpperCase() === 'TRUE';
		if(record.data.internalParamName == 'SPOUSEWORKS') spouseField = record;
		var cmb = Ext.create('Ext.form.Panel', {
			layout : {
				type : 'column',
				pack : 'start'
			},
			border : false,
			reference : 'eorEmployeeW4StateForm' + i,
			items : [{
				xtype : 'customtextfield',
				fieldLabel : 'eorEmployeeW4State Id',
				hidden : true,
				reference : 'eorEmployeeW4StateId' + i,
				value : record.get('eorEmployeeW4StateId'),
				name : 'eorEmployeeW4StateId',
				anchor : '70%'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'internalParamName',
				hidden : true,
				name : 'internalParamName',
				value : record.get('internalParamName'),
				anchor : '70%'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'isCurrentStateW4',
				hidden : true,
				name : 'isCurrentStateW4',
				value : record.get('isCurrentStateW4'),
				anchor : '70%'
			}, {
				xtype : 'radiogroup',
				fieldLabel : record.get('description'),
				labelWidth : 160,
				labelSeparator : '',
				minWidth : 500,
				margin : '5 0 0 0',
				columns : 2,
				reference : 'rd' + record.get('internalParamName') + i,
				itemId : 'exemptExpiryRadio',
				listeners : {					
					change: function(rb, newValue, oldValue, eOpts){
						var state = Ext.ComponentQuery.query('#stateW4Combo')[0].getValue();
						var date = new Date();
						var rDate = date.setFullYear(new Date().getFullYear() + 1, 1, 15);						
						if((paramValue == true || newValue.paramValue == true) && state == 'CA'){
							if(newValue.paramValue == true){								
								var exemptExpiryDate = Ext.ComponentQuery.query('#stateExemptExpiryDate')[0];
								exemptExpiryDate.setValue(Ext.util.Format.date(new Date(rDate), Helper.getDefaultDateFormat()));
							}
						}						
					}
				},
				items : [{
					boxLabel : 'Yes',
					name : 'paramValue',
					itemId : 'rdgrp' + i,
					inputValue : true,
					checked : paramValue,
					uncheckedValue:false
				}, {
					boxLabel : 'No',
					margin : '0 0 0 10',
					name : 'paramValue',
					checked : !paramValue,
					uncheckedValue: false,
					inputValue : false
				}]
			}]
		});
		if(selectedState == "IA"){
			const radioCheck = Ext.ComponentQuery.query('#exemptExpiryRadio');
			if(radioCheck != undefined && radioCheck.length > 0){
				radioCheck.forEach(radioSpouseCheckFunction);
				function radioSpouseCheckFunction(radio, index){
					if(selectedState == "IA" && (radio.fieldLabel == "Spouse Works"  || radio.fieldLabel == "Non Resident Certificate")) {
						radio.hide();
					}
				}
			}
		}
		return cmb;
	},
	
	createDateField : function(record, i, defaultValues) {	
		var me = this,
		view = me.getView();			
		var exemptExpiryDateField = Ext.create('Ext.form.Panel', {
			layout : {
				type : 'column',
				pack : 'start'
			},
			border : false,
			reference : 'eorEmployeeW4StateForm' + i,
			items : [{
				xtype : 'customtextfield',
				fieldLabel : 'eorEmployeeW4State Id',
				hidden : true,
				reference : 'eorEmployeeW4StateId' + i,
				value : record.get('eorEmployeeW4StateId'),
				name : 'eorEmployeeW4StateId',
				anchor : '70%'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'internalParamName',
				hidden : true,
				name : 'internalParamName',
				value : record.get('internalParamName'),
				anchor : '70%'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'isCurrentStateW4',
				hidden : true,
				name : 'isCurrentStateW4',
				value : record.get('isCurrentStateW4'),
				anchor : '70%'
			}, {
				xtype : 'datefield',
				fieldLabel : 'Exempt Expiry',
				labelWidth : 160,
				labelSeparator : '',
				width : 260,
				maxLength: 10,
                enforceMaxLength : true,
				margin : '5 0 0 0',
				format : Helper.getDefaultDateFormat(),
				reference : 'stateExemptExpiry',
				itemId : 'stateExemptExpiryDate',
				name : 'paramValue',
				value : record.get('paramValue'),
				listeners : {
					select: function (field, newValue, eOpts){
						var date = Ext.util.Format.date(new Date(), Helper.getDefaultDateFormat());
						var changedDate = Ext.util.Format.date(new Date(newValue), Helper.getDefaultDateFormat());	
						var exemptExpiryRadioBtn = view.down('#exemptExpiryRadio');  
						if(changedDate >= date && exemptExpiryRadioBtn){							
							exemptExpiryRadioBtn.setValue({
							paramValue : true
						  });
						}else{
							exemptExpiryRadioBtn.setValue({
							paramValue : false
						  });
						}						
					}
				}
			}]
		});
		return exemptExpiryDateField;
	},

	populateStore : function(record) {
		var parameterType = record.get('internalParamName');
		if (parameterType == 'FILINGSTATUS') {
			var listValues = record.get('listValues');
			if (listValues) {
				var data = listValues.split(',');
				var sourceStateValue = [];
				var sourceStateDisplay = [];
				for (var i = 0; i < data.length; i++ ) {
					var d = data[i].replace(' ', '');
					var arr = d.split('=');
					sourceStateValue.push(arr);
				}
				return sourceStateValue;
			}
		}

		if (parameterType == 'PERCENTSTATE') {
			var listValues = record.get('listValues');
			if (listValues) {
				var data = listValues.split(',');
				var sourceStateValue = [];
				var sourceStateDisplay = [];
				for (var i = 0; i < data.length; i++ ) {
					var d = data[i].replace(' ', '');
					var arr = d.split('=');
					sourceStateValue.push(arr);
				}
				return sourceStateValue;
			}
		}

		if (parameterType == 'SUPPLEMENTAL') {
			var listValues = record.get('listValues');
			if (listValues) {
				var data = listValues.split(',');
				var sourceStateValue = [];
				var sourceStateDisplay = [];
				for (var i = 0; i < data.length; i++ ) {
					var d = data[i].replace(' ', '');
					var arr = d.split('=');
					sourceStateValue.push(arr);
				}
				return sourceStateValue;
			}
		}

		if (parameterType == 'WITHHOLDINGCODE') {
			var listValues = record.get('listValues');
			if (listValues) {
				var data = listValues.split(',');
				var sourceStateValue = [];
				var sourceStateDisplay = [];
				for (var i = 0; i < data.length; i++ ) {
					var d = data[i].replace(' ', '');
					var arr = d.split('=');
					sourceStateValue.push(arr);
				}
				return sourceStateValue;
			}
		}

		if (parameterType == 'RATETABLE') {
			var listValues = record.get('listValues');
			if (listValues) {
				var data = listValues.split(',');
				var sourceStateValue = [];
				var sourceStateDisplay = [];
				for (var i = 0; i < data.length; i++ ) {
					var d = data[i].replace(' ', '');
					var arr = d.split('=');
					sourceStateValue.push(arr);
				}
				return sourceStateValue;
			}
		}

		if (parameterType == 'ADDITIONALVETERAN') {
			var listValues = record.get('listValues');
			if (listValues) {
				var data = listValues.split(',');
				var sourceStateValue = [];
				var sourceStateDisplay = [];
				for (var i = 0; i < data.length; i++ ) {
					var d = data[i].replace(' ', '');
					var arr = d.split('=');
					sourceStateValue.push(arr);
				}
				return sourceStateValue;
			}
		}

		if (parameterType == 'ALLOWANCEBASEDONSPECIALDEDUCTION') {
			var listValues = record.get('listValues');
			if (listValues) {
				var data = listValues.split(',');
				var sourceStateValue = [];
				var sourceStateDisplay = [];
				for (var i = 0; i < data.length; i++ ) {
					var d = data[i].replace(' ', '');
					var arr = d.split('=');
					sourceStateValue.push(arr);
				}
				return sourceStateValue;
			}
		}

		if (parameterType == 'PREDOMINANT_CITY' || parameterType == 'PRINCIPALEMPLOYMENT') {
			var listValues = record.get('listValues');
			if (listValues) {
				var data = listValues.split(',');
				var sourceStateValue = [];
				var sourceStateDisplay = [];
				for (var i = 0; i < data.length; i++ ) {
					var d = data[i].replace(' ', '');
					var arr = d.split('=');
					sourceStateValue.push(arr);
				}
				return sourceStateValue;
			}
		}

		if (parameterType == 'PERSONALEXEMPTION') {
			var listValues = record.get('listValues');
			if (listValues) {
				var data = listValues.split(',');
				var sourceStateValue = [];
				var sourceStateDisplay = [];
				for (var i = 0; i < data.length; i++ ) {
					var d = data[i].replace(' ', '');
					var arr = d.split('=');
					sourceStateValue.push(arr);
				}
				return sourceStateValue;
			}
		}

	},

	onEorEmployeeW4StateAdd : function() {
		var me = this;
		me.onEorEmployeeW4StateAddUpdateBtnClick(0);
	},

	onEorEmployeeW4StateDelete : function() {
		var me = this;
		Ext.Msg.show({
			title : 'Confirm Delete',
			msg : 'Please confirm you wish to delete this record.',
			buttons : Ext.Msg.YESNO,
			icon : Ext.Msg.QUESTION,
			fn : function(btn) {
				if (btn === 'yes') {
					// submiting the record
					if (me.lookupReference('stateW4Cmb').getValue()) {
						me.onEorEmployeeW4StateAddUpdateBtnClick(1);
					}
				} else {
					return;
				}
			}
		});
	},

	onEorEmployeeW4StateAddUpdateBtnClick : function(deleted) {
		var me = this;
		var formCount = me.lookupReference('hfCount').getValue();
		var state = me.lookupReference('stateW4Cmb').getValue();
		var eorEmployeeId = me.lookupReference('eorEmployeeId').getValue();
		var eorEmployeeW4StateList = [];
		for (var i = 0; i < formCount; i++ ) {
			if (!Ext.isEmpty(me.lookupReference('eorEmployeeW4StateForm' + i))) {
				var eorEmployeeW4StateForm = me.lookupReference('eorEmployeeW4StateForm' + i).getValues();
				if (state == 'MD' && me.lookupReference("stateCombo").getValue() != 'PA' && eorEmployeeW4StateForm.internalParamName == 'PA_RESIDENT_EXEMPTION') {
					eorEmployeeW4StateForm.paramValue = false;
				}
				if(state == 'CA'&& Ext.ComponentQuery.query('#exemptExpiryRadio')[0].getValue().paramValue == true){
					if (Ext.ComponentQuery.query('#stateExemptExpiryDate')[0].getValue() == null) {
						Helper.showMessage('Error', "Cannot save as exempt without expiry date", null, Ext.MessageBox.ERROR);
						return;
					}else if(!Ext.ComponentQuery.query('#stateExemptExpiryDate')[0].isValid()){
						Helper.showMessage('Error', Ext.ComponentQuery.query('#stateExemptExpiryDate')[0].getErrors()[0], null, Ext.MessageBox.ERROR);
						return;
					}				
				}
				if(selectedState == "IA" && eorEmployeeW4StateForm.internalParamName == "TOTALALLOWANCES"){
					eorEmployeeW4StateForm.paramValue = me.displayFieldValues.data.paramValue;
				}
				eorEmployeeW4StateForm.state = state;
				eorEmployeeW4StateForm.eorEmployeeId = eorEmployeeId;
				eorEmployeeW4StateForm.deleted = deleted;
				eorEmployeeW4StateForm.updateUser = Helper.getLoginUserId();
				eorEmployeeW4StateList.push(eorEmployeeW4StateForm);
			}
		}

		me.showProgressWindow('Updating, please wait...', 'Updating...');
		if (deleted == 0) {
			Ext.Ajax.request({
				url : 'eorEmployeeController/saveOrUpdateEorEmployeeW4State',
				timeout : 360000,
				method : 'POST',
				jsonData : eorEmployeeW4StateList,
				success : function(response) {
					try {
						var record = Ext.decode(response.responseText);
						Ext.MessageBox.hide();
						me.getStore('stateW4ComboList').removeAll();
						me.lookupReference('fieldSetStateW4Param').removeAll(true);
						// clearing all reference holder of child items of this container
						me.lookupReference('fieldSetStateW4Param').clearReferences();
						me.loadEorEmployeeStateW4TabList();
						me.lookupReference('stateW4Cmb').setValue(record[0].state);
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
		}
		if (deleted == 1 && eorEmployeeW4StateList[0].eorEmployeeW4StateId != '') {
			Ext.Ajax.request({
				url : 'eorEmployeeController/saveOrUpdateEorEmployeeW4State',
				timeout : 360000,
				method : 'POST',
				jsonData : eorEmployeeW4StateList,
				success : function(response) {
					try {
						Ext.MessageBox.hide();
						me.getStore('stateW4ComboList').removeAll();
						me.lookupReference('fieldSetStateW4Param').removeAll(true);
						// clearing all reference holder of child items of this container
						me.lookupReference('fieldSetStateW4Param').clearReferences();
						me.loadEorEmployeeStateW4TabList();
						me.lookupReference('stateW4Cmb').reset();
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
		} else {
			Ext.MessageBox.hide();
			me.lookupReference('fieldSetStateW4Param').removeAll(true);
			// clearing all reference holder of child items of this container
			me.lookupReference('fieldSetStateW4Param').clearReferences();
			me.lookupReference('stateW4Cmb').reset();
		}
	},

	onVendorNumberChange : function(field, newValue, oldValue) {
		var me = this;
		var refVendorName = null;
		var refVendorId = null;
		var refVendorNumber = null;
		var tab = me.lookupReference('eorEmployeeTabPanel');
		if (tab.getActiveTab().getReference() == 'deductionsTab') {
			refVendorName = 'txtVendorName';
			refVendorId = 'txtVendorId';
			refVendorNumber = 'txtVendorNumber';
		} else if (tab.getActiveTab().getReference() == 'eorEmployeeTrustFundTab') {
			refVendorName = 'vendorNameMTF';
			refVendorId = 'vendorIdMTF';
			refVendorNumber = 'vendorNumberMTF';
		} else if (tab.getActiveTab().getReference() == 'garnishmentsTab') {
			var garnishType = me.lookupReference('garnishmentTypeCombo').getRawValue();
			if (garnishType == 'IRS_LEVY') {
				refVendorName = 'irsVendorName';
				refVendorId = 'irsVendorId';
				refVendorNumber = 'irsVendorNumber';
			} else if (garnishType == 'CHILD_SUPPORT' || garnishType == 'SPOUSE_SUPPORT' || garnishType == 'SUPPORT') {
				refVendorName = 'childVendorName';
				refVendorId = 'childVendorId';
				refVendorNumber = 'childVendorNumber';
			} else if (garnishType == 'BANKRUPTCY') {
				refVendorName = 'bankruptcyVendorName';
				refVendorId = 'bankruptcyVendorId';
				refVendorNumber = 'bankruptcyVendorNumber';
			} else if (garnishType == 'STATE' || garnishType == 'SHERIFF' || garnishType == 'VEHICLE'  || garnishType == 'DEBT') {
				refVendorName = 'stateVendorName';
				refVendorId = 'stateVendorId';
				refVendorNumber = 'stateVendorNumber';
			} else if (garnishType == 'OTHERS' || garnishType == 'EDUCATION') {
				refVendorName = 'otherVendorName';
				refVendorId = 'otherVendorId';
				refVendorNumber = 'otherVendorNumber';
			}
		}

		if (newValue.length <= 0) {
			me.lookupReference(refVendorName).setValue('');
			me.lookupReference(refVendorId).setValue('');
			me.lookupReference(refVendorNumber).setValue('');
		}
	},

	onVendorNumber2Change : function(field, newValue, oldValue) {
		var me = this;
		if (newValue.length <= 0) {
			me.lookupReference('vendor2IdMTF').setValue('');
			me.lookupReference('vendor2NumberMTF').setValue('');
			me.lookupReference('vendor2NameMTF').setValue('');
		}
	},

	onFindVendorBtnClick : function(btn) {
		// To Open the vendor search window and populate vendor list
		var me = this;
		me.fetchVendorList();
	},

	onVendorNumberEnterClick : function(field, e, options) {
		var me = this;
		if (e.getKey() == e.ENTER || e.getKey() == e.TAB) {
			if (field.getValue() != "") {
				me.fetchVendorList();
			}
		}
	},

	onFindVendor2BtnClick : function(btn) {
		// To Open the vendor search window and populate vendor list
		var me = this;
		me.fetchVendorList(2);
	},

	onVendorNumber2EnterClick : function(field, e, options) {
		var me = this;
		if (e.getKey() == e.ENTER || e.getKey() == e.TAB) {
			if (field.getValue() != "") {
				me.fetchVendorList(2);
			}
		}
	},

	fetchVendorList : function(vendor2) {
		// To Open the vendor search window
		var me = this;
		var vendorSearchWindow = Ext.create('CapsPay.view.mainview.eor.eoremployee.VendorSearchWindow');
		var vendorSearchViewController = vendorSearchWindow.getController();
		var tab = me.lookupReference('eorEmployeeTabPanel');
		var refVendorName = null;
		var refVendorId = null;
		var refVendorNumber = null;

		if (tab.getActiveTab().getReference() == 'deductionsTab') {
			refVendorName = 'txtVendorName';
			refVendorId = 'txtVendorId';
			refVendorNumber = 'txtVendorNumber';
		} else if (tab.getActiveTab().getReference() == 'eorEmployeeTrustFundTab') {
			if (vendor2 == 2) {
				refVendorName = 'vendor2NameMTF';
				refVendorId = 'vendor2IdMTF';
				refVendorNumber = 'vendor2NumberMTF';
			} else {
				refVendorName = 'vendorNameMTF';
				refVendorId = 'vendorIdMTF';
				refVendorNumber = 'vendorNumberMTF';
			}
		} else if (tab.getActiveTab().getReference() == 'garnishmentsTab') {
			var garnishType = me.lookupReference('garnishmentTypeCombo').getRawValue();
			if (garnishType == 'IRS_LEVY') {
				refVendorName = 'irsVendorName';
				refVendorId = 'irsVendorId';
				refVendorNumber = 'irsVendorNumber';
			} else if (garnishType == 'CHILD_SUPPORT' || garnishType == 'SPOUSE_SUPPORT' || garnishType == 'SUPPORT') {
				refVendorName = 'childVendorName';
				refVendorId = 'childVendorId';
				refVendorNumber = 'childVendorNumber';
			} else if (garnishType == 'BANKRUPTCY') {
				refVendorName = 'bankruptcyVendorName';
				refVendorId = 'bankruptcyVendorId';
				refVendorNumber = 'bankruptcyVendorNumber';
			} else if (garnishType == 'STATE' || garnishType == 'SHERIFF' || garnishType == 'VEHICLE'  || garnishType == 'DEBT') {
				refVendorName = 'stateVendorName';
				refVendorId = 'stateVendorId';
				refVendorNumber = 'stateVendorNumber';
			} else if (garnishType == 'OTHERS' || garnishType == 'EDUCATION') {
				refVendorName = 'otherVendorName';
				refVendorId = 'otherVendorId';
				refVendorNumber = 'otherVendorNumber';
			}
		}

		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		if (me.lookupReference(refVendorNumber).getValue().trim() != '') {
			vendorSearchViewController.lookupReference('txtVendorNumber').setValue(me.lookupReference(refVendorNumber).getValue());
			if (vendor2 == 2) {
				vendorSearchViewController.lookupReference('txtVendor2').setValue(2);
			}
			var vendorSearchStore = vendorSearchViewController.getStore('vendorSearchList');
			vendorSearchStore.getProxy().setExtraParams({
				'eorId' : eorCmb.getValue(),
				'vendorNumber' : me.lookupReference(refVendorNumber).getValue().trim()
			});
			vendorSearchStore.load(function(records, operation, success) {
				if (success) {
					if (vendorSearchStore.getCount() == 0) {
						Helper.showMessage('Error', 'No Vendors found for me criteria.', null, Ext.MessageBox.ERROR);
					} else if (vendorSearchStore.getCount() == 1) {
						var selectedRecord = vendorSearchStore.getAt(0);
						me.lookupReference(refVendorNumber).setValue(selectedRecord.get('vendorNumber'));
						me.lookupReference(refVendorName).setValue(selectedRecord.get('vendorName'));
						me.lookupReference(refVendorId).setValue(selectedRecord.get('vendorId'));
						// close the window
						vendorSearchWindow.destroy();
					}
				}
			});
		} else {
			if (vendor2 == 2) {
				vendorSearchViewController.lookupReference('txtVendor2').setValue(2);
			}
		}
		// pass parent controller to pop up window
		vendorSearchViewController.parentViewController = me;
	},

	onAgentNumberChange : function(field, newValue, oldValue) {
		var me = this;
		if (newValue.length <= 0) {
			me.lookupReference('nfAgentNumber').setValue('');
			me.lookupReference('nfAgentName').setValue('');
			me.lookupReference('nfAgentId').setValue('');
		}
	},
	onFindAgentBtnClick : function(btn) {
		// To Open the Agent search window and populate vendor list
		var me = this;
		me.fetchAgentList();
	},

	onAgentNumberEnterClick : function(button, e, options) {
		var me = this;
		if (e.getKey() == e.ENTER) {
			me.fetchAgentList();
		}
	},
	fetchAgentList : function() {
		// To Open the agent search window
		var me = this;
		var agentSearchWindow = Ext.create('CapsPay.view.mainview.eor.eoremployee.AgentSearchWindow');
		var agentSearchViewController = agentSearchWindow.getController();

		if (me.lookupReference('nfAgentNumber').getValue().trim() != '') {
			agentSearchViewController.lookupReference('txtAgentNumber').setValue(me.lookupReference('nfAgentNumber').getValue());

			var agentSearchStore = agentSearchViewController.getStore('agentSearchList');
			agentSearchStore.getProxy().setExtraParams({
				'param' : 'agentNumber',
				'paramValue' : me.lookupReference('nfAgentNumber').getValue().trim()
			});
			agentSearchStore.load(function(records, operation, success) {
				if (success) {
					if (agentSearchStore.getCount() == 0) {
						Helper.showMessage('Error', 'No Agents found for me criteria.', null, Ext.MessageBox.ERROR);
					} else if (agentSearchStore.getCount() == 1) {
						var selectedRecord = agentSearchStore.getAt(0);
						me.lookupReference('nfAgentNumber').setValue(selectedRecord.get('agentNumber'));
						me.lookupReference('nfAgentName').setValue(selectedRecord.get('agentName'));
						me.lookupReference('nfAgentId').setValue(selectedRecord.get('agentId'));
						// close the window
						agentSearchWindow.destroy();
					}
				}
			});
		}
		// pass parent controller to pop up window
		agentSearchViewController.parentViewController = me;
	},
	
	/* Head Tax Opt Out Starts */
	loadEorEmployeeHeadTaxOptOutList : function() {
		var me = this;
		me.getStore('eorEmployeeHeadTaxOptOutList').removeAll();
		me.lookupReference('eorEmployeeHeadTaxOptOutForm').reset();
		var eorEmployeeHeadTaxOptOutStore = me.getStore('eorEmployeeHeadTaxOptOutList');
		me.getStore('headTaxComboList').load(); //To load Head Tax Combo
		var eorEmployeeId = me.lookupReference('eorEmployeeId');
		if (eorEmployeeId.getValue()) {
			eorEmployeeHeadTaxOptOutStore.getProxy().setExtraParams({
				'eorEmployeeId' : eorEmployeeId.getValue()
			});
			eorEmployeeHeadTaxOptOutStore.load();
		}
	},
	onEorEmployeeHeadTaxOptOutSelection : function(view, selectedRecord, item, index, event) {
		var me = this;
		if (selectedRecord != undefined) {
			// Getting the current form object
			me.currentForm = me.lookupReference('eorEmployeeHeadTaxOptOutForm');
			// load record in form
			me.currentForm.loadRecord(selectedRecord);
			if (Permission.isUserAuthorized('EorEmployee', null)) {
				me.lookupReference('deleteEorEmployeeHeadTaxOptOut').enable();
			}
		}
	},
	onAddUpdateEorEmployeeHeadTaxOptOutBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('eorEmployeeHeadTaxOptOutForm');
		me.currentGrid = me.lookupReference('eorEmployeeHeadTaxOptOutGrid');
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.taxTypeDescription = me.lookupReference('headTaxCmb').getRawValue();
		formFieldValues.eorEmployeeId = me.lookupReference('eorEmployeeId').getValue();
		formFieldValues.userId = Helper.getLoginData().userId;
		if (me.currentForm.isValid()) {
			// update the record
			if (formFieldValues.eorEmployeeHeadTaxOptOutId != null && formFieldValues.eorEmployeeHeadTaxOptOutId != '') {
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
			}
			me.lookupReference('deleteEorEmployeeHeadTaxOptOut').setDisabled(true);
		}
	},
	onClearEorEmployeeHeadTaxOptOutBtnClick : function(btn) {
		var me = this;
		me.lookupReference('eorEmployeeHeadTaxOptOutForm').reset();
		me.lookupReference('deleteEorEmployeeHeadTaxOptOut').disable();
		me.lookupReference('eorEmployeeHeadTaxOptOutGrid').getSelectionModel().deselectAll();
	},
	onDeleteEorEmployeeHeadTaxOptOutBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('eorEmployeeHeadTaxOptOutForm');
		me.currentGrid = me.lookupReference('eorEmployeeHeadTaxOptOutGrid');
		var selectedRecord = me.currentGrid.getSelectionModel().getSelection()[0].data;
		selectedRecord.updateDatetime = null;
		me.deleteFormDetails(me.currentGrid, me.currentForm, selectedRecord);
	},
	/* Head Tax Opt Out ends */
		
	onSelectCurrentFwtExpirty : function() {
		me = this;
		var year = new Date().getFullYear() + 1;
		var defaultExemptyExpiry = year + '-02-15';
		me.lookupReference('dtCurrentExemptExpiry').setValue(defaultExemptyExpiry);
	},
	
	onCurrentFilingComboSelect : function(cmb, record, eOpts) {
		var me = this;
		var cmbCurrentFilingStatus = me.lookupReference('cmbCurrentFilingStatus');
		var birthDate = me.lookupReference('dtEmployeeBirthDate').getValue();
		var cmbEorDataEmployeeType = me.lookupReference('cmbEorDataEmployeeType').getRawValue();

		var nowDate = new Date();
		var past = new Date(birthDate);
		var nowYear = nowDate.getFullYear();
		var pastYear = past.getFullYear();
		var age = nowYear - pastYear;

		var dayCount = 0;

		while (nowDate >= past) {
			dayCount++;
			past.setDate(past.getDate() + 1);
		}

		if (age <= 12 && dayCount < 4384) {
			if (cmb.getRawValue() == 'Married') {
				if ((cmbEorDataEmployeeType != null) && (cmbEorDataEmployeeType != 'NRA - FWT Exempt (8233 on file)') && (cmbEorDataEmployeeType != 'NRA - FWT & SSEC/Medi Exempt (8233 & Totalization Agreement on file)')
						&& (cmbEorDataEmployeeType != 'NRA Student visa - FWT @ 14% SSEC/MEDI/FUTA/SUTA/SDI Exempt') && (cmbEorDataEmployeeType != 'Foreigner - Only allowed for work outside US')) {
					Helper.showMessage('Current W4 Federal Data Error', "Age is less than 12 so status must be single.", null, Ext.MessageBox.INFO);
					cmbCurrentFilingStatus.focus();
				}
			}
		} else if (age <= 18 && dayCount < 6575) {
			if (cmb.getRawValue() == 'Married') {
				Helper.showMessage('Info', "Maritial status is Married and employee age is less than 18, Please verify.", null, Ext.MessageBox.INFO);
				cmbCurrentFilingStatus.focus();
			}
		}
	},
	
	onSameAsPermanentAddressChange : function(checkbox, newValue, oldValue, eOpts) {
		var me = this;
		var sameAsMailingAddress = me.lookupReference('sameAsMailingAddress');
		var corpAddress1 = me.lookupReference('corpAddress1');
		var corpAddress2 = me.lookupReference('corpAddress2');
		var corpCity = me.lookupReference('corpCity');
		var corpState = me.lookupReference('cmbEorCorpState');
		var corpCountry = me.lookupReference('cmbEorCorpCountry');
		var corpZip = me.lookupReference('cmbEorCorpZip');
		
		var pData = me.lookupReference('eorEmployeeDataPRForm').getValues();
		if (newValue) {
			sameAsMailingAddress.setValue(0);
			if (Ext.isEmpty(pData.pAddressLine1) || Ext.isEmpty(pData.pCity) || Ext.isEmpty(pData.pState)
					|| Ext.isEmpty(pData.pCountry) || Ext.isEmpty(pData.pZip)) {
				me.lookupReference('sameAsPermanentAddress').setValue(0);
				Helper.showMessage('Info', "Please enter the Permanent Address in Employee Data.", null, Ext.MessageBox.INFO);
			} else {
				var stateCorpStore = me.getStore('stateComboCorpList');
				stateCorpStore.filter('iso', pData.pCountry);
				corpAddress1.setValue(pData.pAddressLine1);
				corpAddress2.setValue(pData.pAddressLine2);
				corpCity.setValue(pData.pCity);
				corpState.setValue(pData.pState);
				corpCountry.setValue(pData.pCountry);
				corpZip.setValue(pData.pZip);
			}
		} else {
			corpAddress1.setValue('');
			corpAddress2.setValue('');
			corpCity.setValue('');
			corpState.setValue('');
			corpCountry.setValue('US');
			corpZip.setValue('');
		}
	},
	
	onSameAsMailingAddressChange : function(checkbox, newValue, oldValue, eOpts) {
		var me = this;
		var sameAsPermanentAddress = me.lookupReference('sameAsPermanentAddress');
		var corpAddress1 = me.lookupReference('corpAddress1');
		var corpAddress2 = me.lookupReference('corpAddress2');
		var corpCity = me.lookupReference('corpCity');
		var corpState = me.lookupReference('cmbEorCorpState');
		var corpCountry = me.lookupReference('cmbEorCorpCountry');
		var corpZip = me.lookupReference('cmbEorCorpZip');
		
		var mData = me.lookupReference('eorEmployeeDataMailingForm').getValues();
		if (newValue) {
			sameAsPermanentAddress.setValue(0);
			if (mData.mailingIsMailingActive == 1) {
				if (Ext.isEmpty(mData.mailingAddressLine1) || Ext.isEmpty(mData.mailingCity) || Ext.isEmpty(mData.mailingState)
						|| Ext.isEmpty(mData.mailingCountry) || Ext.isEmpty(mData.mailingZip)) {
					me.lookupReference('sameAsMailingAddress').setValue(0);
					Helper.showMessage('Info', "Please enter the Mailing Address in Employee Data.", null, Ext.MessageBox.INFO);
				} else {
					var stateCorpStore = me.getStore('stateComboCorpList');
					stateCorpStore.filter('iso', mData.mailingCountry);
					corpAddress1.setValue(mData.mailingAddressLine1);
					corpAddress2.setValue(mData.mailingAddressLine2);
					corpCity.setValue(mData.mailingCity);
					corpState.setValue(mData.mailingState);
					corpCountry.setValue(mData.mailingCountry);
					corpZip.setValue(mData.mailingZip);
				}
			} else {
				me.lookupReference('sameAsMailingAddress').setValue(0);
				Helper.showMessage('Info', "Mailing Address is either inactive or is not entered.", null, Ext.MessageBox.INFO);
			}
		} else {
			corpAddress1.setValue('');
			corpAddress2.setValue('');
			corpCity.setValue('');
			corpState.setValue('');
			corpCountry.setValue('US');
			corpZip.setValue('');
		}
	},
	
	
	onW9ReceivedChange : function(checkbox, newValue, oldValue, eOpts){
		var me = this;
		var w9Received = me.lookupReference('w9Received').getValue()? 1 : 0;
		var lastW9VerifiedDate = me.lookupReference('lastW9VerifiedDate');
		var lastW9VerifiedDateValue =lastW9VerifiedDate.getValue();
		if (w9Received==1 && lastW9VerifiedDateValue==null){
				lastW9VerifiedDate.setValue(new Date());
		}
	},
	
	checkDaysInMonth : function(year,month){
	   var yr=year;
       var mon=month;
       var feb=28;
       var dd=0;
       
	    if(mon===2 && yr%4===0)feb++;
	    
	    switch(mon)
	    {
			case 1: dd=31;
			break;
			case 2:dd=feb;
			break;
			case 3:dd=31;
			break;
			case 4:dd=30;
			break;
			case 5:dd=31;
			break;
			case 6:dd=30;
			break;
			case 7:dd=31;
			break;
			case 8:dd=31;
			break;
			case 9:dd=30;
			break;
			case 10:dd=31;
			break;
			case 11:dd=30;
			break;
			case 12:dd=31;
			break;
		}
	    return dd;    
	},
	
	   diffBetweenYears: function(d1, d2){
		var me = this;
		var dt1=d1;
		var day1=dt1.getDate();
		var month1=dt1.getMonth()+1;
		var year1=dt1.getFullYear();
		
		var dt2=new Date(d2);
		var day2=dt2.getDate();
		var month2=dt2.getMonth()+1;
		var year2=dt2.getFullYear();
		
		if(day1<day2)
		{
		    day1=day1+me.checkDaysInMonth(year1,month1);
			month1=month1-1;
	    }
		if(month1<month2)
		{
			month1=month1+12;
			year1=year1-1;
		}
		
		var diffOfYYYY=year1-year2;
		var diffOfMM=month1-month2;
		var diffOfDD=day1-day2;
		
		return [diffOfYYYY,diffOfMM,diffOfDD];
	},
	onCitizenStatusComboSelect : function(cmb, record, eOpts) {
		var me = this;
		var employeeCitizen = '';
		employeeCitizen = me.lookupReference('cmbEmployeeCitizen').getValue();
		var employeeType = me.lookupReference('cmbEorDataEmployeeType').getValue();
		var nrfExtraWithholding = me.lookupReference('nfExtraWithholding');
		var cmbCurrentFilingStatus = me.lookupReference('cmbCurrentFilingStatus');
		var cbCurrentFwtExempt = me.lookupReference('cbCurrentFwtExempt');
		var dtCurrentExemptExpiry = me.lookupReference('dtCurrentExemptExpiry');
		var nrfExtraWithholding = me.lookupReference('nfExtraWithholding');
		var nfMultipleJobs = me.lookupReference('nfMultipleJobs');
		var nfCurrentDependentAmount = me.lookupReference('nfCurrentDependentAmount');
		var nfCurrentOtherIncome = me.lookupReference('nfCurrentOtherIncome');
		var nfCurrentDeductions = me.lookupReference('nfCurrentDeductions');
		var cbCurrentSuiResState = me.lookupReference('cbCurrentSuiResState');
		var cbCurrentSpecifySuiState = me.lookupReference('cbCurrentSpecifySuiState');
		var cmbCurrentSuiState = me.lookupReference('cmbCurrentSuiState');
		if(employeeCitizen==="A" && !(employeeType===1 ||employeeType===5 || employeeType===2) && employeeType!=null){
			nrfExtraWithholding.enable();
			cmbCurrentFilingStatus.disable();
			cbCurrentFwtExempt.disable();
			cbCurrentFwtExempt.reset();
			dtCurrentExemptExpiry.disable();
			dtCurrentExemptExpiry.reset();
			nfMultipleJobs.disable();
			nfMultipleJobs.reset();
			nfCurrentDependentAmount.disable();
			nfCurrentDependentAmount.reset();
			nfCurrentOtherIncome.disable();
			nfCurrentOtherIncome.reset();
			nfCurrentDeductions.disable();
			nfCurrentDeductions.reset();
		}else{
			if((employeeCitizen==="A" || employeeCitizen==="C" || employeeCitizen==="G" || employeeCitizen==="N" )&& !(employeeType===1 ||employeeType===5) && employeeType!=null) {
				nrfExtraWithholding.enable();
				cmbCurrentFilingStatus.disable();
				cbCurrentFwtExempt.disable();
				dtCurrentExemptExpiry.enable();
				nfMultipleJobs.enable();
				nfCurrentDependentAmount.enable();
				nfCurrentOtherIncome.enable();
				nfCurrentDeductions.enable();
				dtCurrentExemptExpiry.disable();
				cbCurrentSuiResState.enable();
				cbCurrentSpecifySuiState.enable();
				cmbCurrentSuiState.enable();
			}
		}
		if((employeeCitizen==="N" || employeeCitizen==="G" || employeeCitizen==="A" || employeeCitizen==="C") && (employeeType===2) && employeeType!=null) {
			me.lookupReference('feldsetCurrentW4Federal').disable();
		}

	},
	createDisplayField : function(record, i, defaultValues) {
		defaultValues = null;
		var genericDisplayField = Ext.create('Ext.form.Panel', {
			layout : {
				type : 'column',
				pack : 'start'
			},
			border : false,
			reference : 'eorEmployeeW4StateForm' + i,
			items : [{
				xtype : 'customtextfield',
				fieldLabel : 'eorEmployeeW4State Id',
				hidden : true,
				reference : 'eorEmployeeW4StateId' + i,
				value : record.get('eorEmployeeW4StateId'),
				name : 'eorEmployeeW4StateId',
				anchor : '70%'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'internalParamName',
				hidden : true,
				name : 'internalParamName',
				value : record.get('internalParamName'),
				anchor : '70%'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'isCurrentStateW4',
				hidden : true,
				name : 'isCurrentStateW4',
				value : record.get('isCurrentStateW4'),
				anchor : '70%'
			}, {
				xtype : 'displayfield',
				labelSeparator : '',
				labelWidth : 160,
				minWidth : 500,
				margin : '5 0 0 0',
				hideTrigger : true,
				keyNavEnabled : false,
				mouseWheelEnabled : false,
				fieldLabel : record.get('description'),
				value : record.get('defaultValue'),
				name : 'paramValue',
				itemId : 'disf' + i
			}, {
				xtype : 'label',
				width : 17,
				margin : '10 0 0 2',
				cls : 'info-icon',
				listeners : {
					render : function(p) {
						var theElem = p.getEl();
						var theTip = Ext.create('Ext.tip.Tip', {
							html : record.get('helpText'),
							margin : '10 0 0 20',
							shadow : false
						});
						p.getEl().on('mouseover', function() {
							theTip.showAt(theElem.getX(), theElem.getY());
						});
						p.getEl().on('mouseleave', function() {
							theTip.hide();
						});
					}
				}
			}]
		});
		if (record.get('paramValue') != '') {
			Ext.ComponentQuery.query('#disf' + i)[0].setValue(record.get('paramValue'));
		}
		return genericDisplayField;
	},
	formatPhone: function(num) {
		num = num.replace(/\D/g, ''); // strip non-digits
		if (num.length === 10) {
			return '(' + num.slice(0, 3) + ') ' + num.slice(3, 6) + '-' + num.slice(6);
		}
		return num;
	},

	isMinor : function(birthDateStr) {
		// Parse entered date (assumed format: YYYY-MM-DD)
		var birthDate = new Date(birthDateStr);
		var today = new Date();

		// Calculate the date when the person turns 18
		var majorityDate = new Date(birthDate);
		majorityDate.setFullYear(majorityDate.getFullYear() + 18);

		// If today is before the 18th birthday, person is still minor
		return today < majorityDate;
	},

	onCorpTypeComboSelect : function(cmb, record, eOpts) {
		var me = this;
		var corpType = '';
		var employeeTypeId = null;
		var showInvalidLLCMessage = function() {
			Ext.Msg.alert('Corporation Data Error', 'This option is not available for selection. Please select either "LLC Taxed as S Corporation" or "LLC Taxed as C Corporation".');
			//cmb.setValue(null);
			cmb.markInvalid('Invalid selection');
		};
        if (cmb.getSelectedRecord()) {
			if (!me.validateCorpType()) {
				showInvalidLLCMessage();
			}
        }
	},
	validateCorpType: function () {
		var me = this;
		var corpType = me.lookupReference('corpType').getValue();
		var employeeTypeId = me.lookupReference('cmbEorDataEmployeeType').getSelectedRecord().get('employeeTypeId');
		if (me.prevEorEmployeeData != null) {
			if ((me.prevEorEmployeeData.employeeTypeId === 2 && employeeTypeId === 2 && me.prevEorEmployeeData.corpType != 'L' && corpType === 'L') ||
				(me.prevEorEmployeeData.employeeTypeId != 2 && employeeTypeId === 2 && corpType === 'L')) {
				return false;
			}
		} else if (me.prevEorEmployeeData == null && employeeTypeId === 2 && corpType === 'L') {
			return false;
		}
		return true;
	},

	onPayFrequencyComboSelect: function() {
		var me = this;
		Ext.Msg.show({
			title : 'Info',
			msg :  'Existing timecards must be updated manually.',
			buttons : Ext.Msg.OK,
			icon : Ext.Msg.INFO,
			fn : function(btn) {
				if (btn === 'ok') {
					return;
				}
			}
		});
	}
});
