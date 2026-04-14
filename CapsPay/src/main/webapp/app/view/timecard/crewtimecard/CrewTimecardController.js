/*
 * Crew Timecard  viewController
 * @author kshahu
 * */

Ext.define('CapsPay.view.timecard.crewtimecard.CrewTimecardController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.crewtimecard-viewctrl',
	requires : ['Ext.data.Store', 'CapsPay.model.timecard.CrewTimecard', 'CapsPay.view.timecard.expense.Expense', 'CapsPay.view.timecard.RulesWindow', 'CapsPay.view.timecard.detail.TimecardDetail', 'CapsPay.model.timecard.Detail', 'CapsPay.view.timecard.deduction.Deduction',
			'CapsPay.view.timecard.fringe.Fringe', 'CapsPay.view.timecard.total.TimecardTotal', 'CapsPay.view.timecard.ClientValidationWindow','CapsPay.model.eor.Agent', 'CapsPay.view.common.eoremployeesearch.EorEmployeeSearch', 'CapsPay.model.timecard.InheritMpApprovedStatus'],
	currentClientData : null,
	currentProjectData : null,
	loginData : null,
	// modifiedRecords : [],
	timecardHeaderId : null,
	timecardType : null,
	prevTimecardType : null,
	crewTimecardData : null,
	isEditable : false,
	errorList : null,
	requestType : null,
	deleteTimecardData : [],
	showTotalFlag : [],
	expenseList : [],
	tempDeductionList : [],
	isNegativeTimeCard : false,
	isStartOfWeekChanged : 0,
	isExternalUser : 0,
	checkAllowPartial : 0,
	isForeignTitle : null,
	isForeignLocation : null,
	retainColumns: false,
	retainTimesForNextTimecard : 0,
	inputNextTimecard : 0,
	isClientProdJobNumSetupExists : 0,

	onCrewTimeCardRender : function(field) {
		var me = this;
		if (me.crewTimecardData == null) {
			if (!me.lookupReference('employeeDetailPanel').isHidden()) {
				me.lookupReference('txtSSN').focus(false, 10);
				if (Helper.isClientUser()) {
					me.lookupReference('addressField').hide();
				}
			} else {
				me.lookupReference('workLocationCombo').focus(false, 10);
			}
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
						/*
						 * // close the window hourCardEmployeeSearchWindow.destroy();
						 */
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

	enableDisableFields : function(isDisabled) {
		var me = this;
		var crewTimecardForm = me.lookupReference('crewTimecardForm'); // Ext.ComponentQuery.query('crewtimecard')[0];
		if (crewTimecardForm != null) {
			crewTimecardForm.query('field, button').forEach(function(component) {
				component.setDisabled(isDisabled);
			});
		}
		var crewTimecardGrid = me.lookupReference('crewTimecardGrid');
		if (crewTimecardGrid != null) {
			crewTimecardGrid.getView().setHeight(180);
			crewTimecardGrid.getView().refresh();
		}	
	},

	initViewModel : function(viewModel) {
		var me = this;
		// initially disable all fields in timecardheader
		me.enableDisableFields(true);
		
		/** *Time Card Grid default column setting Start** */
		if (Helper.getClientType() == "COMMERCIAL") {
			/** *default setting for Commercials client ** */
			me.initializeDefaultColumns(true, false, false);
		} else {
			if (Helper.isVenue(Helper.getClientType(), Helper.getTimecardType())) {
				/** *default setting for Venue client and venue timecard type ** */
				me.initializeDefaultColumns(false, true, false);
			} else {
				/** *default setting for others ** */
				me.initializeDefaultColumns(false, false, true);
			}
		}
		/** *end of Time Card Grid default column setting Start ** */

		if (!Helper.isInternalUser()) {
			me.lookupReference('empSearchCombo').hide();
		}
		// check to display client prod job number based upon client type and user
		if ((Helper.getClientType() == "COMMERCIAL" || Helper.getClientType() == "VENUE") && Helper.isInternalUser()) {
			me.lookupReference('clientProdJobNumberCombo').show();
		} else {
			me.lookupReference('clientProdJobNumberCombo').hide();
		}

		// Check User to show frequency
		if (Helper.isInternalUser()) {
			me.lookupReference('taxFrequencyCombo').show();
			me.lookupReference('timecardPayrollSource').show();
			me.lookupReference('clientEmployeeAlternateIDField').show();
		} else {
			me.lookupReference('taxFrequencyCombo').hide();
			me.lookupReference('timecardPayrollSource').hide();
			me.lookupReference('clientEmployeeAlternateIDField').hide();
		}

		if ((Helper.getClientType() != "COMMERCIAL" && Helper.getClientType() != "VENUE")) {
			me.lookupReference('studioDspField').show();
			me.lookupReference('distantFieldSet').setVisible(true);
		} else {
			me.lookupReference('studioDspField').hide();
			me.lookupReference('distantFieldSet').setVisible(false);
		}

		// show/hide hourly rate based upon client type and unit combo
		if (Helper.getClientType() == "COMMERCIAL" || Ext.isEmpty(me.lookupReference('rateUnitCombo').getValue()) || (me.lookupReference('rateUnitCombo').getRawValue() == "Hour")) {
			me.lookupReference('hourlyRateField').hide();
		} else {
			me.lookupReference('hourlyRateField').show();
		}

		me.lookupReference('dayOverrideField').hide();
		// hide /show tracking keys
		if ((Helper.getClientType() == "COMMERCIAL") || (Helper.getClientType() == "VENUE")) {
			me.lookupReference('trackingKeysFieldSet').setVisible(false);
		} else {
			me.lookupReference('trackingKeysFieldSet').setVisible(true);
		}

		if (Helper.getClientType() == "COMMERCIAL") {
			// me.lookupReference('walkingMeal1Column').hide();
			me.lookupReference('hireLocationCombo').hide();
			me.lookupReference('jobTitleCombo').show();
		} else {
			// me.lookupReference('walkingMeal1Column').show();
			me.lookupReference('hireLocationCombo').show();
			me.lookupReference('jobTitleCombo').setReadOnly(true);// .hide();
		}
		
		// navigation buttons start
		if (Helper.isInternalUser() || Helper.getClientType() == "VENUE") {
			if (!Helper.isInternalUser()) {
				me.lookupReference('backFlaggedButton').hide();
				me.lookupReference('backNoTimecardButton').hide();
				me.lookupReference('flaggedCheckBox').hide();
				me.lookupReference('retainColumnCheckBox').hide();
				me.lookupReference('forwardNoTimecardCheckBox').hide();
				me.lookupReference('forwardFlaggedButton').hide();

			}
		} else {
			me.lookupReference('firstButton').hide();
			me.lookupReference('prevButton').hide();
			me.lookupReference('backFlaggedButton').hide();
			me.lookupReference('backNoTimecardButton').hide();
			me.lookupReference('flaggedCheckBox').hide();
			me.lookupReference('retainColumnCheckBox').hide();
			me.lookupReference('forwardNoTimecardButton').hide();
			me.lookupReference('forwardFlaggedButton').hide();
			me.lookupReference('nextButton').hide();
			me.lookupReference('lastButton').hide();
			me.lookupReference('saveTKButton').hide();
			me.lookupReference('allocationPrintButton').hide();
			me.lookupReference('timecardEntryButton').hide();
			me.lookupReference('arrowNext').hide();
			me.lookupReference('arrowPrev').hide(); 
			me.lookupReference('crewTimecardGrid').setHeight(395);
		}
		// navigation buttons end

		// features button start
		if (!Helper.isAccrualPayoutBatch(Helper.getBatchType())) {
			me.lookupReference('printButton').show();
			me.lookupReference('computeAndSaveButton').show();
			me.lookupReference('reimbersementButton').show();
			me.lookupReference('refreshButton').show();
			me.lookupReference('refreshButton').setDisabled(true);
			if (Helper.getClientType() != 'COMMERCIAL') {
				me.lookupReference('saveOnlyButton').show();
			} else {
				me.lookupReference('saveOnlyButton').hide();
			}

			if (Helper.isInternalUser() || Helper.getClientType() != "COMMERCIAL") {
				me.lookupReference('fringesButton').show();
				me.lookupReference('recalculateFringeButton').show();

			} else {
				me.lookupReference('fringesButton').hide();
				me.lookupReference('recalculateFringeButton').hide();
			}
			if (Helper.isInternalUser()) {
				me.lookupReference('deductionButton').show();
				me.lookupReference('deductionButton').setDisabled(true);
				me.lookupReference('allocationButton').hide();
				// me.lookupReference('sickVacationButton').hide();
			} else {
				me.lookupReference('deductionButton').hide();
				me.lookupReference('allocationButton').hide();
				me.lookupReference('sickVacationButton').hide();
			}

		} else {
			me.lookupReference('printButton').hide();
			me.lookupReference('computeAndSaveButton').hide();
			me.lookupReference('reimbersementButton').hide();
			me.lookupReference('refreshButton').hide();
		}

		if (Helper.isVenue(Helper.getClientType(), Helper.getTimecardType())) {
			me.lookupReference('venueHelpButton').show();
		} else {
			me.lookupReference('venueHelpButton').hide();
		}
		if (!Helper.isInternalUser() && Helper.getClientType() == "COMMERCIAL") {
			me.lookupReference('totalsButton').hide();
			me.lookupReference('detailsButton').hide();
			me.lookupReference('fringesButton').hide();
			me.lookupReference('recalculateFringeButton').hide();
		} else {
			me.lookupReference('totalsButton').show();
			me.lookupReference('detailsButton').show();
			me.lookupReference('fringesButton').show();
			me.lookupReference('recalculateFringeButton').show();
		}
		if (!Helper.isInternalUser()) {
			me.lookupReference('rulesButton').hide();
			me.lookupReference('overrideButton').hide();
		}
		if (Helper.getCurrentClientData().isForceNoFringeCalc == 1) {
			me.lookupReference('fringesButton').hide();
			me.lookupReference('recalculateFringeButton').hide();
		}
		if (Helper.getClientType() != "COMMERCIAL") {
			me.lookupReference('saveOnlyButton').hide();
		}
		// features button end

		// Total Gross Amounts Start
		if (!Helper.isInternalUser()) {
			me.lookupReference('estimatedGrossField').hide();
		} else {
			me.lookupReference('estimatedGrossField').show();
		}

		if (Helper.getClientType() == "VENUE") {
			me.lookupReference('employeeGrossField').setFieldLabel("Invoice Gross");
		}
		if (Helper.isHideGross()) {
			me.lookupReference('employeeGrossField').hide();
		} else {
			me.lookupReference('employeeGrossField').show();
		}
		// Total Gross Amounts End

		// Copy Buttons Start
		if (!Helper.isVenue(Helper.getClientType(), Helper.getTimecardType()) && !Helper.isAccrualPayoutBatch(Helper.getBatchType())) {
			me.lookupReference('duplicateEmployeeToFollowingWeekButton').show();
			me.lookupReference('duplicateEmployeeAndTimesToFollowingWeek').show();

		} else {
			me.lookupReference('duplicateEmployeeToFollowingWeekButton').setText("Copy times for Employee (next week)");
			me.lookupReference('duplicateEmployeeToFollowingWeekButton').hide();
			me.lookupReference('duplicateEmployeeAndTimesToFollowingWeek').hide();
			me.lookupReference('duplicateEmployeeAndTimesToFollowingWeek').setText('Duplicate Employee & Times to following week');
		}
		if (Helper.getClientType() == "COMMERCIAL") {
			me.lookupReference('inputNextTimecardButton').show();
			me.lookupReference('retainTimesForNextTimecardButton').show();

		} else {
			me.lookupReference('inputNextTimecardButton').hide();
			me.lookupReference('retainTimesForNextTimecardButton').setText('New times for new Employee (next week)');
			me.lookupReference('retainTimesForNextTimecardButton').hide();
			me.lookupReference('retainTimesForNextTimecardButton').setText('Copy times for new Employee (next week)');
		}
		// Copy Buttons End

		// Help Button (Non Venue) Start
		if (!Helper.isVenue(Helper.getClientType(), Helper.getTimecardType())) {
			me.lookupReference('nonVenueHelpButton').show();
		} else {
			me.lookupReference('nonVenueHelpButton').hide();
		}
		// Help Button (Non Venue) End

		// load default combos
		Helper.setClientId(Helper.getCurrentClientData().clientId);
		// load work location combo
		me.loadWorkLocations();
		// load client production job number combo
		me.loadClientProdJobNumbers();
		// set tracking key column in timecard day grid
		me.setTrackingKeysColumn();
	},

	initializeDefaultColumns : function(isCommercial, isVenue, isOthers) {
		var me = this;
		
		me.lookupReference('consecutiveDayNumberColumn').setHidden(true);
		me.lookupReference('consecutiveColumn').setHidden(true);
		me.lookupReference('travelToLeaveColumn').setHidden(true);
		me.lookupReference('travelToArriveColumn').setHidden(true);
		me.lookupReference('sagMakeUpWardToInColumn').setHidden(true);
		me.lookupReference('sagMakeUpWardToOutColumn').setHidden(true);

		if (Helper.isVenue(Helper.getClientType(), Helper.getTimecardType())) {
			me.lookupReference('timeInColumn').setText('In Time');
		} else {
			me.lookupReference('timeInColumn').setText('Time In');
		}
		me.lookupReference('ndbColumn').setHidden(!isCommercial);

		// hide columns
		if (Helper.getClientType() == "COMMERCIAL" && !Helper.isInternalUser() && Helper.getTimecardType() != "CREW") {
			me.lookupReference('ndbTimeOutColumn').setHidden(true);
			me.lookupReference('ndbTimeInColumn').setHidden(true);
		} else {
			me.lookupReference('ndbTimeOutColumn').setHidden(!isCommercial);
			me.lookupReference('ndbTimeInColumn').setHidden(!isCommercial);
		}
		if (Helper.isClientUser()) {
			me.lookupReference('ndbTimeOutColumn').setHidden(true);
			me.lookupReference('ndbTimeInColumn').setHidden(true);
			me.lookupReference('ndbColumn').setHidden(false);
		}
		me.lookupReference('meal1GraceColumn').setHidden(true);
		if (Helper.isVenue(Helper.getClientType(), Helper.getTimecardType())) {
			me.lookupReference('meal1TimeOutColumn').setText("Meal 1 Out Time");
		} else {
			me.lookupReference('meal1TimeOutColumn').setText("Meal1 Out");
		}
		if (Helper.isVenue(Helper.getClientType(), Helper.getTimecardType())) {
			me.lookupReference('meal1TimeInColumn').setText("Meal1 In Time");
		} else {
			me.lookupReference('meal1TimeInColumn').setText("Meal1 In");
		}

		if (Helper.getClientType() == "COMMERCIAL") {
			me.lookupReference('walkingMeal1Column').setHidden(true);
			// me.lookupReference('hireLocationCombo').hide();
			// me.lookupReference('jobTitleCombo').show();
		} else {
			me.lookupReference('walkingMeal1Column').setHidden(true);
			// me.lookupReference('hireLocationCombo').show();
			// me.lookupReference('jobTitleCombo').setReadOnly(true);//.hide();
		}
		me.lookupReference('meal2GraceColumn').setHidden(true);
		me.lookupReference('meal2TimeOutColumn').setHidden(true);
		if (Helper.isVenue(Helper.getClientType(), Helper.getTimecardType())) {
			me.lookupReference('meal2TimeOutColumn').setText("Meal 2 Out Time");
		} else {
			me.lookupReference('meal2TimeOutColumn').setText("Meal2 Out");
		}
		me.lookupReference('meal2TimeInColumn').setHidden(true);
		if (Helper.isVenue(Helper.getClientType(), Helper.getTimecardType())) {
			me.lookupReference('meal2TimeInColumn').setText("Meal2 In Time");
		} else {
			me.lookupReference('meal2TimeInColumn').setText("Meal2 In");
		}
		me.lookupReference('meal2WalkingColumn').setHidden(true);
		me.lookupReference('wrapGraceColumn').setHidden(true);
		if (Helper.isVenue(Helper.getClientType(), Helper.getTimecardType())) {
			me.lookupReference('timeOutColumn').setText("Out Time");
		} else {
			me.lookupReference('timeOutColumn').setText("Out");
		}

		// sag columns
		me.lookupReference('sagMakeUpWardFromInColumn').setHidden(true);
		me.lookupReference('sagMakeUpWardFromOutColumn').setHidden(true);
		me.lookupReference('travelFromLeaveColumn').setHidden(true);
		me.lookupReference('travelFromArriveColumn').setHidden(true);
		me.lookupReference('bumpColumn').setHidden(true);
		me.lookupReference('allowanceColumn').setHidden(true);
		me.lookupReference('sagStuntAdjustmentColumn').setHidden(true);
		me.lookupReference('otherAdjustmentColumn').setHidden(true);

		// sag check box columns
		me.lookupReference('wetColumn').setHidden(true);
		me.lookupReference('smokeColumn').setHidden(true);
		me.lookupReference('dustColumn').setHidden(true);
		me.lookupReference('snowColumn').setHidden(true);
		me.lookupReference('wigColumn').setHidden(true);
		me.lookupReference('makeUpColumn').setHidden(true);

		me.lookupReference('driveTimeColumn').setHidden(true);
		me.lookupReference('unPaidTravelHoursFromColumn').setHidden(true);
		me.lookupReference('unPaidTravelHoursToColumn').setHidden(true);
		me.lookupReference('setDismissalColumn').setHidden(true);
		me.lookupReference('holidayColumn').setHidden(true);
		me.lookupReference('halfDayColumn').setHidden(true);
		if (Helper.isVenue(Helper.getClientType(), Helper.getTimecardType())) {
			me.lookupReference('workStatusColumn').setHidden(true);
		} else {
			me.lookupReference('workStatusColumn').setHidden(false);
		}
		if (Helper.isVenue(Helper.getClientType(), Helper.getTimecardType()) || Helper.getClientType() == "COMMERCIAL") {
			me.lookupReference('onProductionColumn').setHidden(true);
		} else {
			me.lookupReference('onProductionColumn').setHidden(false);
		}
		if (Helper.isVenue(Helper.getClientType(), Helper.getTimecardType())) {
			me.lookupReference('workZoneColumn').setHidden(true);
		} else {
			me.lookupReference('workZoneColumn').setHidden(false);
		}
		me.lookupReference('sickOrVacationColumn').setHidden(true);
		me.lookupReference('sickOrVacationHoursColumn').setHidden(true);
		me.lookupReference('waiveMp1Column').setHidden(true);
		me.lookupReference('waiveMp2Column').setHidden(true);
		me.lookupReference('waiveNPColumn').setHidden(true);
		me.lookupReference('waive150Column').setHidden(true);
		me.lookupReference('workLocationColumn').setHidden(true);
		// occupation column
		me.lookupReference('jobTitleColumn').setHidden(true);
		me.lookupReference('scaleRateColumn').setHidden(true);
		me.lookupReference('negotiateRateColumn').setHidden(true);
		me.lookupReference('scaleOTRateColumn').setHidden(true);
		me.lookupReference('guaranteeHoursColumn').setHidden(true);
		me.lookupReference('forceHoursColumn').setHidden(true);
		me.lookupReference('forceColumn').setHidden(true);
		if (Helper.isVenue(Helper.getClientType(), Helper.getTimecardType())) {
			me.lookupReference('venueHighHoursColumn').setHidden(false);
			me.lookupReference('venueConstructHoursColumn').setHidden(false);
			me.lookupReference('venueRiggingHoursColumn').setHidden(false);
		} else {
			me.lookupReference('venueHighHoursColumn').setHidden(true);
			me.lookupReference('venueConstructHoursColumn').setHidden(true);
			me.lookupReference('venueRiggingHoursColumn').setHidden(true);
		}
		me.lookupReference('venueHighMaintenanceColumn').setHidden(true);
		me.lookupReference('venueConstructMaintenanceColumn').setHidden(true);
		me.lookupReference('venueRiggingMaintenanceColumn').setHidden(true);
		me.lookupReference('venueBaseMaintenance100Column').setHidden(true);
		me.lookupReference('venueBaseMaintenance150Column').setHidden(true);
		me.lookupReference('venueBaseMaintenance200Column').setHidden(true);
		me.lookupReference('venueLoading100Column').setHidden(true);
		me.lookupReference('venueLoading150Column').setHidden(true);
		me.lookupReference('venueLoading200Column').setHidden(true);
		me.lookupReference('isVenueMealPaidColumn').setHidden(true);
		me.lookupReference('job100Column').setHidden(true);
		me.lookupReference('job150Column').setHidden(true);
		me.lookupReference('job200Column').setHidden(true);
		if (Helper.isVenue(Helper.getClientType(), Helper.getTimecardType())) {
			if (Helper.getCurrentClientData().isUseShowMaint == 1) {
				me.lookupReference('tk1Column').setHidden(false);
				me.lookupReference('tk2Column').setHidden(false);
				me.lookupReference('tk3Column').setHidden(false);
				me.lookupReference('tk4Column').setHidden(false);
				me.lookupReference('tk5Column').setHidden(false);
				me.lookupReference('tk6Column').setHidden(false);
				me.lookupReference('tk7Column').setHidden(false);
				me.lookupReference('tk8Column').setHidden(false);
				me.lookupReference('tk9Column').setHidden(false);
				me.lookupReference('tk10Column').setHidden(false);
			} else {
				me.lookupReference('tk1Column').setHidden(true);
				me.lookupReference('tk2Column').setHidden(true);
				me.lookupReference('tk3Column').setHidden(true);
				me.lookupReference('tk4Column').setHidden(true);
				me.lookupReference('tk5Column').setHidden(true);
				me.lookupReference('tk6Column').setHidden(true);
				me.lookupReference('tk7Column').setHidden(true);
				me.lookupReference('tk8Column').setHidden(true);
				me.lookupReference('tk9Column').setHidden(true);
				me.lookupReference('tk10Column').setHidden(true);
			}

		} else {
			me.lookupReference('tk1Column').setHidden(false);
			me.lookupReference('tk2Column').setHidden(false);
			me.lookupReference('tk3Column').setHidden(false);
			me.lookupReference('tk4Column').setHidden(false);
			me.lookupReference('tk5Column').setHidden(false);
			me.lookupReference('tk6Column').setHidden(false);
			me.lookupReference('tk7Column').setHidden(false);
			me.lookupReference('tk8Column').setHidden(false);
			me.lookupReference('tk9Column').setHidden(false);
			me.lookupReference('tk10Column').setHidden(false);
		}
		if (!Helper.isInternalUser()) {
			me.lookupReference('cpjnColumn').setHidden(true);
		} else {
			me.lookupReference('cpjnColumn').setHidden(false);
		}

		me.addColumnToggleButtons();
		me.setMpApprovedState();
	},

	addColumnToggleButtons: function() {
		
		var me = this;
		var gridTopButtonBar=me.lookupReference('gridButtons');
		
		var isCommercialClient = Helper.getClientType() === "COMMERCIAL",
			isVenueClient = Helper.getClientType() === "VENUE",
			isVenue = Helper.isVenue(Helper.getClientType(), Helper.getTimecardType()),
			isInternalUser = Helper.isInternalUser(),
			timeCardType = Helper.getTimecardType(),
			isCrewTimeCard = Ext.isEmpty(timeCardType) || timeCardType == "C" || timeCardType == "CREW";
		
		// show/hide grid buttons
		var skipRetainCheck = true;
		
		// Common Button configs.
		var addWorkLocationButton = {
			xtype : 'button',
			text : "Add'l Work Locs",
			reference : 'addWorkLocationButton',
			tooltip : "Click this button to change the location on any given day for an employee.  If a location is not indicated on a day, the day's location will default from the timecard header.  *Please note the only locations that will be available for selection will be those that have been indicated as locations for the project by the production company administrator of CAPSPay.  If you require an additional location to be added please speak to the company administrator.",
			enableToggle : true,
			listeners : {
				toggle : function() {
					me.showHideLocationColumns(false, skipRetainCheck);
				}
			}
		}, 
		graceButton = 	
		{
			xtype : 'button',
			text : 'Grace',
			reference : 'graceButton',
			tooltip : "Click this button if you would like to indicate 'grace' was called for the first meal or at wrap for any given day.",
			enableToggle : true,
			listeners : {
				toggle : function() {
					me.showHideMeal1GraceColumns(false, skipRetainCheck);
				}
			}
		}, 
		walkingButton = 
		{
			xtype : 'button',
			text : 'Walking',
			reference : 'walkingButton',
			tooltip : 'Click this button to indicate when a walking meal was provided to an employee for any given day.',
			enableToggle : true,
			listeners : {
				toggle : function() {
					me.showHideMeal1WalkingColumn(false, skipRetainCheck);
				}
			}
		},
		cpjnButton = 
		{
			xtype : 'button',
			text : 'CPJN',
			reference : 'cpjnButton',
			enableToggle : true,
			listeners : {
				toggle : function(btn, pressed) {
					me.showHideClientProdJobNumColumns(true, skipRetainCheck);
				}
			}
		},
		trackingKeysButton = 
		{
			xtype : 'button',
			text : 'Keys',
			enableToggle : true,
			reference : 'trackingKeysButton',
			listeners : {
				toggle : function() {
					me.showHideTrackingKeysColumns(false, skipRetainCheck);
				}
			}
		},
		meal2DeductionButton = {
			xtype : 'button',
			text : 'Ded 2nd Meal',
			reference : 'meal2DeductionButton', 
			enableToggle : true,
			tooltip : "Click this button to add 2nd Meal in and out times that are to be DEDUCTED from hours paid.",
			listeners : {
				toggle : function() {
					me.showHideMeal2Columns(false, skipRetainCheck);
				}
			}
		},
		consecutiveDaysButton = {
			xtype : 'button',
			text : 'Days',
			reference : 'consecutiveDaysButton',
			enableToggle : true,
			listeners : {
				toggle : function() {
					me.showHideConsecdayColumns(false, skipRetainCheck);
				}
			}
		};

		var jobTitleButton = {
				xtype : 'button',
				text : "Add'l Job Title",
				reference : 'jobTitleButton',
				tooltip : "Click this button to change an employee's job title within the same union and/or rate for the day.  To change an employee's job title AND union, open a separate   *Please note two different unions for the same employee cannot be paid on the same",
				enableToggle : true,				
				listeners : {
					toggle : function() {
						me.showHideOccupationColumns(false, skipRetainCheck);
					}
				}
			};
		
		
		if (!isVenue) {
			var halfdayButton = {
						xtype : 'button',
						text : 'Halfday',
						reference : 'halfdayButton',
						enableToggle : true,
						tooltip : "Click this button to pay a half day.  *Please note that for the majority of commercial union contracts half days are not permitted and 8 hours at scale is the minimum that can be paid.",
						listeners : {
							toggle : function() {								
								me.showHideHalfdayColumns(false, skipRetainCheck);
							}
						}
					};
			var hideDriveTimeButton = {
						xtype : 'button',
						text : 'Drive Time',
						enableToggle : true,
						hidden : true,
						tooltip : "Click this button to add drive time that is to be paid at STRAIGHT TIME (usually used when a job is 'out of the zone').  The value for this field should be the  TOTAL drive time for the day to be paid at straight time.  *Please note this field should NOT be used when a location is considered to be distant/overnight.",
						reference : 'hideDriveTimeButton',
						listeners : {
							toggle : function() {
								me.showHideTravelColumns(false, skipRetainCheck);
							}
						}
					};
			gridTopButtonBar.add([halfdayButton, meal2DeductionButton, hideDriveTimeButton]);
	
			if (isCommercialClient) {
				var unpaidTravelButton = {
					xtype : 'button',
					text : 'Unpaid Travel',
					reference : 'unpaidTravelButton',
					tooltip : "Click this button to indicate the amount of time to be deducted for travel to/from hotel to/from set on a DISTANT location under the CPA.  *Please note the maximum deductible travel time is 1 hour total per day.  If you enter more than I hour on any given day, the maximum that will be deducted is 1 hour starting from the 1st part of the day.  Use hotel departure and arrival for your 'Time In' and 'Out'.  You must enter time both at the beginning and end of the day.",
					enableToggle : true,
					hidden: !isCrewTimeCard,
					listeners : {
						toggle : function() {
							me.showHideUnpaidTravelColumns(false, skipRetainCheck);
						}
					}
				}
				gridTopButtonBar.add(unpaidTravelButton);
				if (isCrewTimeCard) {
					me.lookupReference('unpaidTravelButton').show();
				} else {
					me.lookupReference('unpaidTravelButton').hide();
				}
	
			}
			
			gridTopButtonBar.add(jobTitleButton);
	
			var rateUnitCombo=me.lookupReference('rateUnitCombo');
			if (isCrewTimeCard || Ext.isEmpty(rateUnitCombo.getValue()) || (rateUnitCombo.getRawValue() == "Week")) {
				me.lookupReference('jobTitleButton').show();
			} else {
				me.lookupReference('jobTitleButton').hide();
			}
			gridTopButtonBar.add(addWorkLocationButton);
	
			if (isInternalUser || !isCommercialClient) {
				gridTopButtonBar.add([{
					xtype : 'button',
					text : 'Status',
					enableToggle : true,
					// pressed : true,
					reference : 'workStatusButton',
					listeners : {
						toggle : function() {
							me.showHideStatusColumns(false, skipRetainCheck);
						}
					}
				}, {
					xtype : 'button',
					text : 'On Prod',
					reference : 'onProdButton',
					enableToggle : true,
					listeners : {
						toggle : function() {
							me.showHideOnProdColumns(false, skipRetainCheck);
						}
					}
				}, {
					xtype : 'button',
					text : 'Work Zone ',
					// pressed : true,
					reference : 'workZoneButton',
					enableToggle : true,
					listeners : {
						toggle : function() {
							me.showHideWorkZoneColumns(false, skipRetainCheck);
						}
					}
				}, {
					xtype : 'button',
					text : 'NDB',
					reference : 'ndbButton',
					enableToggle : true,
					listeners : {
						toggle : function() {
							me.showHideNDBColumns(false, skipRetainCheck);
						}
					}
				}, graceButton, walkingButton]);
	
			}
	
			if (Helper.isClientUser() && isCommercialClient) {
				gridTopButtonBar.add([graceButton, walkingButton,
					{
					xtype : 'button',
					text : 'NDB',
					reference : 'ndbButton',
					enableToggle : true,
					listeners : {
						toggle : function() {
							me.showHideNDBColumns(false, skipRetainCheck);
						}
					 }
					}
				]);
			}
	
			if (isInternalUser || !isCommercialClient) {
				if (Helper.getCurrentProjectData().isOptionToWaiveMP == 1) {
					gridTopButtonBar.add({
						xtype : 'button',
						text : 'MP',
						enableToggle : true,
						reference : 'mealPenaltyButton',
						listeners : {
							toggle : function() {
								me.showHideMPColumns(false, skipRetainCheck);
							}
						}
					});
				}
	
				if (!isCommercialClient) {
					gridTopButtonBar.add({
						xtype : 'button',
						text : 'Travel Times',
						reference : 'travelTimeButton',
						enableToggle : true,
						listeners : {
							toggle : function() {
								me.showHideTravelTimeColumns(false, skipRetainCheck);
							}
						}
					});
				}
	
				gridTopButtonBar.add([trackingKeysButton, consecutiveDaysButton]);

				if (isInternalUser) {
					gridTopButtonBar.add({
						xtype : 'button',
						text : 'Make Up',
						reference : 'makeUpButton',
						enableToggle : true,
						listeners : {
							toggle : function() {
								me.showHideMakeUpColumns(false, skipRetainCheck);
							}
						}
					});
				}
	
				gridTopButtonBar.add({
					xtype : 'button',
					text : 'SAG Cbs',
					reference : 'sagCheckBoxButton',
					enableToggle : true,
					listeners : {
						toggle : function() {
							me.showHideSagCheckBoxes(false);
						}
					}
				});
	
			}
	
			if ((isCommercialClient || isVenueClient) && isInternalUser) {
				gridTopButtonBar.add(cpjnButton);
			}
	
		} else {
	
			if (Helper.getCurrentClientData().isUseShowMaint == 1) {
				gridTopButtonBar.add({
					xtype : 'button',
					text : 'Maintenance',
					reference : 'venueMaintenanceButton',
					tooltip : 'Click this button to show/hide Maintenance fields.',
					enableToggle : true,
					listeners : {
						toggle : function(btn, pressed) {
							me.onMaintenanceBtnClick(btn, pressed);
						}
					}
				});
			} else {
				gridTopButtonBar.add(trackingKeysButton);
			}

			gridTopButtonBar.add([
				{
					xtype : 'button',
					text : 'Truck Loading',
					reference : 'venueLoadingButton',
					enableToggle : true,
					listeners : {
						toggle : function() {
							me.showHideVenueLoadingColumns(false, skipRetainCheck);
						}
					}
				},
				jobTitleButton,
				{
					xtype : 'button',
					text : 'Day Split',
					reference : 'daySplitButton',
					enableToggle : true,
					tooltip : "Click this button to split hours between the employee's regular job and temporary position.",
					listeners : {
						toggle : function() {
							me.showHideDaySplitColumns(false, skipRetainCheck);
						}
					}
				},
				addWorkLocationButton]);
	
			gridTopButtonBar.add(meal2DeductionButton);
			var meal2DeductionButton = me.lookupReference('meal2DeductionButton'); 
			if (meal2DeductionButton && isVenueClient) {
				meal2DeductionButton.setText("2nd Meal");
			} else {
				if (meal2DeductionButton) {
					meal2DeductionButton.setText("Ded 2nd Meal");
				}
			}
			if (isInternalUser) {
				gridTopButtonBar.add(consecutiveDaysButton);
	
				if ((isCommercialClient || isVenueClient) && isInternalUser) {
					gridTopButtonBar.add(cpjnButton);
				}
			}	
		}
	},

	loadWorkZones : function(unionId) {
		var me = this;
		var workZoneStore = me.getStore('workZoneComboList');
		workZoneStore.getProxy().setExtraParams({
			'contractType' : Helper.getCurrentProjectData().contractType,
			'unionId' : unionId
		});
		workZoneStore.load();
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
	loadWorkLocations : function() {
		var me = this;
		var workLocationStore = me.getStore('workLocationComboList');
		workLocationStore.getProxy().setExtraParams({
			'projectId' : Helper.getProjectId(),// Helper.getProjectId(),
			'isExternalUser' : (Helper.isClientUser() || Helper.isExternalUser()) ? 1 : 0
		// that is based upon external user
		});
		workLocationStore.load(function(records, operation, success) {
			if (success) {
				/*
				 * if (workLocationStore.getCount() == 1) { var selectedRecord = workLocationStore.getAt(0); var workLocationCombo = me.lookupReference('workLocationCombo'); workLocationCombo.select(selectedRecord);
				 * workLocationCombo.fireEvent('select',workLocationCombo,selectedRecord); }
				 */
			}
		});
	},
	
	loadTimecardWorkLocation : function(projectId) {
		var me = this;
		var workLocationStore = me.getStore('workLocationComboList');
		workLocationStore.getProxy().setExtraParams({
			'projectId' : projectId,
			'isExternalUser' : (Helper.isClientUser() || Helper.isExternalUser()) ? 1 : 0
		// that is based upon external user
		});
		workLocationStore.load(function(records, operation, success) {
			if (success) {
				/*
				 * if (workLocationStore.getCount() == 1) { var selectedRecord = workLocationStore.getAt(0); var workLocationCombo = me.lookupReference('workLocationCombo'); workLocationCombo.select(selectedRecord);
				 * workLocationCombo.fireEvent('select',workLocationCombo,selectedRecord); }
				 */
			}
		});
	},

	loadClientProdJobNumbers : function() {
		var me = this;
		var clientProdJobNumberStore = me.getStore('clientProductionJobNumberComboList');
		clientProdJobNumberStore.getProxy().setExtraParams({
			'clientId' : Helper.getClientId(),
			'projectId' : Helper.getProjectId(),
			'batchId' : Helper.getBatchId()
		});
		clientProdJobNumberStore.load();
	},

	loadUnionLocals : function(locationId) {
		var me = this;
		var unionId = me.crewTimecardData.unionId;
		var occupationCode = me.crewTimecardData.occupationCode;

		if (me.lookupReference('unionLocalCombo') && me.lookupReference('unionLocalCombo').getStore()) {
			me.lookupReference('unionLocalCombo').reset();
			me.lookupReference('unionLocalComboDspField').reset();
		}
		if (me.lookupReference('jobTitleCombo') && me.lookupReference('jobTitleCombo').getStore()) {
			me.lookupReference('jobTitleCombo').reset();
			me.lookupReference('jobTitleComboDspField').reset();
		}
		me.lookupReference('scaleOTRateField').setValue();
		me.lookupReference('scaleOTRateField').hide();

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
					me.lookupReference('unionLocalComboDspField').setValue(me.lookupReference('unionLocalCombo').getRawValue());
					me.loadJobTitlesBasedOnUnion(locationId, selectedRecord.get('unionId'), occupationCode);
				} else {
					var workIndex = unionLocalStore.findExact('unionId', unionId);
					if (workIndex >= 0) {
						var selectedRecord = unionLocalStore.getAt(workIndex);
						var unionLocalCombo = me.lookupReference('unionLocalCombo');
						unionLocalCombo.select(selectedRecord);
						unionLocalCombo.fireEvent('select', unionLocalCombo, selectedRecord);
						me.lookupReference('unionLocalComboDspField').setValue(me.lookupReference('unionLocalCombo').getRawValue());
						me.loadJobTitlesBasedOnUnion(locationId, selectedRecord.get('unionId'), occupationCode);
					}
				}
			}
		});
	},

	loadJobTitlesBasedOnUnion : function(locationId, unionId, occupationCode) {
		var me = this;	
		var jobTitleStore = me.getStore('jobTitleComboList');		
		jobTitleStore.getProxy().setExtraParams({
			'clientId' : Helper.getClientId(),
			'projectId' : Helper.getProjectId(),
			'locationId' : locationId, // batch location id,
			'contractType' : Helper.getCurrentProjectData().contractType, // based upon batch,
			'unionId' : unionId,// get union id based upon
			'isHRCSchedules' : 0
		});
		
		jobTitleStore.load(function(records, operation, success) {
			if (success) {
				if (jobTitleStore.getCount() == 1) {
					var selectedRecord = jobTitleStore.getAt(0);
					var jobTitleCombo = me.lookupReference('jobTitleCombo');
					jobTitleCombo.select(selectedRecord);
					jobTitleCombo.fireEvent('select', jobTitleCombo, selectedRecord);
					me.lookupReference('jobTitleComboDspField').setValue(me.lookupReference('jobTitleCombo').getRawValue());
				} else {
					var workIndex = jobTitleStore.findExact('occupationCode', occupationCode);
					if (workIndex >= 0) {
						var selectedRecord = jobTitleStore.getAt(workIndex);
						var jobTitleCombo = me.lookupReference('jobTitleCombo');
						jobTitleCombo.select(selectedRecord);
						jobTitleCombo.fireEvent('select', jobTitleCombo, selectedRecord);
						me.lookupReference('jobTitleComboDspField').setValue(me.lookupReference('jobTitleCombo').getRawValue());
					}

				}
			}
		});
	},

	loadJobTitles : function(locationId, unionId) {
		var me = this;
		var jobTitleCombo = me.lookupReference('jobTitleCombo');
		var occupationCode = me.crewTimecardData.occupationCode;
		if (jobTitleCombo) {
			jobTitleCombo.reset();
			me.lookupReference('jobTitleComboDspField').reset();
		}
		var jobTitleStore = jobTitleCombo.getStore();
		jobTitleStore.getProxy().setExtraParams({
			'clientId' : Helper.getClientId(),
			'projectId' : Helper.getProjectId(),
			'locationId' : locationId, // batch location id,
			'contractType' : Helper.getCurrentProjectData().contractType, // based upon batch,
			'unionId' : unionId,// get union id based upon
			'isHRCSchedules' : 0
		});
		
		jobTitleStore.load(function(records, operation, success) {
			if (success) {
				var jobTitleCombo = me.lookupReference('jobTitleCombo');
				if(!jobTitleCombo.getStore() && jobTitleStore.getCount() > 0) {
					jobTitleCombo.bindStore(jobTitleStore);
				}
				if (jobTitleStore.getCount() == 1) {
					var selectedRecord = jobTitleStore.getAt(0);
					jobTitleCombo.select(selectedRecord);
					jobTitleCombo.fireEvent('select', jobTitleCombo, selectedRecord);
					me.lookupReference('jobTitleComboDspField').setValue(jobTitleCombo.getRawValue());
				} else {
					var workIndex = jobTitleStore.findExact('occupationCode', occupationCode);
					if (workIndex >= 0) {
						var selectedRecord = jobTitleStore.getAt(workIndex);
						jobTitleCombo.select(selectedRecord);
						jobTitleCombo.fireEvent('select', jobTitleCombo, selectedRecord);
						me.lookupReference('jobTitleComboDspField').setValue(jobTitleCombo.getRawValue());
					}
				}
			}
		});
	},

	loadHirelocations : function(locationId, unionId) {
		var me = this;
		if (me.lookupReference('hireLocationCombo')) {
			me.lookupReference('hireLocationCombo').reset();
		}
		var hireLocationStore = me.getStore('hireLocationComboList');
		hireLocationStore.getProxy().setExtraParams({
			'clientId' : Helper.getClientId(),
			'projectId' : Helper.getProjectId(),
			'locationId' : locationId, // batch location id,
			'unionId' : unionId
		// get union id based upon
		});
		hireLocationStore.load();
	},

	/**
	 * Sets the grid dates.
	 * 
	 * @return true, if successful
	 */		
	setGridDates : function(dateField) {
		var me = this;
		var isDateSet = true;
		try {
			var dateRawVal =  dateField.getRawValue();
			var rawVal = dateRawVal ? dateRawVal.replace(/\//g, "") : "";
			if (dateField.isValid() && rawVal.length >= 8) {				
				var startOfWeek = Ext.util.Format.date(dateField.getRawValue(), 'Y-m-d');
				if (startOfWeek == me.crewTimecardData.startOfWeek && startOfWeek == me.getStore('timecardDayList').getAt(0).get('gridDate')) {
					return false;
				}
				var startDate = Ext.Date.parse(dateField.getRawValue(), 'm/d/Y');
				if (me.crewTimecardData.timecardSOW == "SUNPRIOR") {						
					var dow = startDate.getDay();
					if (dow != 0) {
						startDate = Ext.Date.subtract(new Date(dateField.getValue()), Ext.Date.DAY, dow);
						dateField.setValue(startDate);
					}
				}
				// Get Holiday Dates in timecard week.
				var holidayList = [];
				Ext.Ajax.request({
					url : 'crewTimecardController/getHolidayList',
					timeout : 360000,
					async: false,
					method : 'POST',
					headers : { 'Accept' : 'application/json' },
					params : {
						clientType: me.crewTimecardData.clientType,
						timecardType: me.crewTimecardData.timecardType,
						contractId: me.crewTimecardData.contractId,
						unionId: me.crewTimecardData.unionId,
						startOfWeek: startOfWeek,
						endOfWeek: Ext.Date.add(new Date(dateField.getValue()), Ext.Date.DAY, 7),
						timecardHeaderId: 0,
						projectEmployeeId: me.crewTimecardData.projectEmployeeId
					},
					success : function(response) {
						try {
							holidayList = Ext.decode(response.responseText);
							if (Ext.isArray(holidayList) == false){
								holidayList = [];
							}
						} catch (ex) { }
					},
					failure : function(response) {
						if (response.responseText) {
							Ext.Msg.alert('Error', response.responseText);
						} else {
							//Ext.Msg.alert('Whoops', 'Something wrong happened!');
						}
					}
				});
				
				var timecardDayList = me.getStore('timecardDayList');
				var noHolidayDates = true;
				for (var j = 0; j < timecardDayList.getCount(); j++ ) {
					var record = timecardDayList.getAt(j);
					// record.set('gridDate', startDate);
					record.set('gridDate', Ext.util.Format.date(startDate, 'Y-m-d'));
					// record.set('gridDayOfWeek', startDate.getDay());
					
					record.set('isHoliday', false);
					record.set('isContractUnionHoliday', false);
					// Update Holiday Flags.
					for (var k = 0; k < holidayList.length; k++){
						if (holidayList[k].holidayDate == Ext.util.Format.date(startDate, 'Y-m-d')){
							if (noHolidayDates){
								noHolidayDates = false;
							}
							record.set('isHoliday', true);
							record.set('isContractUnionHoliday', true);
						}
					}
					record.commit();
					startDate = Ext.Date.add(startDate, Ext.Date.DAY, 1);
				}
				me.crewTimecardData.endOfWeek = Ext.Date.add(new Date(dateField.getValue()), Ext.Date.DAY, 7);
				if(noHolidayDates){
					me.lookupReference('holidayColumn').hide();
				} else {
					me.lookupReference('holidayColumn').show();
				}
				me.isStartOfWeekChanged = 1;
				if (me.requestType == "CopyTimesSameEmployee") {
					me.checkBatchDefaultsForRetainTC();
				} else {
					me.checkBatchDefaults();
				}
				dateField.prevValue = dateRawVal;
				/* me.hideHolidayColumn(); */
				return isDateSet;
			} else {
				return false;
			}
		} catch (e) {
			Ext.log.error(me.$className + ': Unhandled Exception: ', e.description || e.message);
			throw e;
		}

	},
	
	checkBatchDefaults : function() {
		var me = this;
		try {
			var extraParams = {
				'batchId' : Helper.getBatchId()
			};
			var storeObject = Helper.getStoreObject("crewTimecardController/getBatchDefaultList", 'CapsPay.model.project.BatchDefault', extraParams, false);
			storeObject.load(function(records, operation, success) {
				if (success) {
					if (operation._response.responseText != "") {
						if (records.length > 0) {
							var j = 0;
							var timecardDayListStore = me.lookupReference('crewTimecardGrid').getStore();
							for (var i = 0; i < timecardDayListStore.getCount(); i++ ) {
								var timecardDay = timecardDayListStore.getAt(i);
								if (timecardDay.get('timecardDayId') == 0) {
									if (timecardDay.get('tk1Value') == "" && timecardDay.get('timeIn') == "" && timecardDay.get('meal1TimeOut') == "" && timecardDay.get('meal1TimeIn') == "" && timecardDay.get('timeOut') == "") {
										me.clearGridDates(timecardDay);
									}
									for (var j = 0; j < records.length; j++ ) {
										if ((timecardDay.get('gridDate') == records[j].get('shootDate'))) {
											timecardDay.set("isProduction", 1);
											timecardDay.set("workStatus", "Work");
											timecardDay.set("workStatusDescription", "SHOOT");
											timecardDay.set("workZone", records[j].get('workZone'));
											timecardDay.set("isNdb", records[j].get('isNdbFlag'));
											timecardDay.set("ndbTimeIn", Helper.isClientUser() ? "" : records[j].get('crewCallTime'));
											timecardDay.set("ndbTimeOut", Helper.isClientUser() ? "" : records[j].get('crewCallTime'));
											timecardDay.set("isWalkingMeal2", records[j].get('isWalkingMeal'));
											timecardDay.set("isApplyGracePeriod1", records[j].get('isGraceMeal1'));
											timecardDay.set("isApplyGracePeriod2", records[j].get('isGraceMeal2'));
											timecardDay.set("isApplyWrapPeriod", records[j].get('isGraceWrap'));
	
//											timecardDay.set("timeIn", "");
											timecardDay.set("sickOrVacation", "");
											timecardDay.set("sickOrVacationHours", "");
											if (me.crewTimecardData.projectLocationId != records[j].get('projectLocationId')) {
												timecardDay.set("projectLocationId", records[j].get('projectLocationId'));
												me.lookupReference('workLocationColumn').setHidden(false);
											} else {
												timecardDay.set("projectLocationId", "");
											}
											timecardDay.commit();
										}
									}
								} 
							}
						}
					}
				}
			});
		} catch (e) {
			Ext.MessageBox.hide();
			Ext.log.error(me.$className + ': Unhandled Exception: ', e.description || e.message);
			throw e;
		}
	},
	
	checkBatchDefaultsForRetainTC : function() {
		var me = this;
		try {
			var extraParams = {
				'batchId' : Helper.getBatchId()
			};
			var storeObject = Helper.getStoreObject("crewTimecardController/getBatchDefaultList", 'CapsPay.model.project.BatchDefault', extraParams, false);
			storeObject.load(function(records, operation, success) {
				if (success) {
					if (operation._response.responseText != "") {
						if (records.length > 0) {
							var j = 0;
							var timecardDayListStore = me.lookupReference('crewTimecardGrid').getStore();
							for (var i = 0; i < timecardDayListStore.getCount(); i++ ) {
								var timecardDay = timecardDayListStore.getAt(i);
								if (timecardDay.get('timecardDayId') == 0) {
									if (timecardDay.get('tk1Value') == "" && timecardDay.get('timeIn') == "" && timecardDay.get('timeOut') == "") {
										me.clearGridDates(timecardDay);
									}
									for (var j = 0; j < records.length; j++ ) {
										if ((timecardDay.get('gridDate') == records[j].get('shootDate'))) {
											timecardDay.set("isProduction", 1);
											timecardDay.set("workStatus", "Work");
											timecardDay.set("workStatusDescription", "SHOOT");
											timecardDay.set("workZone", records[j].get('workZone'));
											timecardDay.set("isNdb", records[j].get('isNdbFlag'));
											timecardDay.set("ndbTimeIn", records[j].get('crewCallTime'));
											timecardDay.set("ndbTimeOut", records[j].get('crewCallTime'));
											timecardDay.set("isWalkingMeal2", records[j].get('isWalkingMeal'));
											timecardDay.set("isApplyGracePeriod1", records[j].get('isGraceMeal1'));
											timecardDay.set("isApplyGracePeriod2", records[j].get('isGraceMeal2'));
											timecardDay.set("isApplyWrapPeriod", records[j].get('isGraceWrap'));
	
//											timecardDay.set("timeIn", "");
											timecardDay.set("sickOrVacation", "");
											timecardDay.set("sickOrVacationHours", "");
											if (me.crewTimecardData.projectLocationId != records[j].get('projectLocationId')) {
												timecardDay.set("projectLocationId", records[j].get('projectLocationId'));
												me.lookupReference('workLocationColumn').setHidden(false);
											} else {
												timecardDay.set("projectLocationId", "");
											}
											timecardDay.commit();
										}
									}
								} else if (timecardDay.get('timecardDayId') == 0 && timecardDay.get('workStatusDescription') == "Shoot" && timecardDay.get('tk1Value') == "") {
									me.clearGridDates(timecardDay);
								}
							}
						}
					}
				}
			});
		} catch (e) {
			Ext.MessageBox.hide();
			Ext.log.error(me.$className + ': Unhandled Exception: ', e.description || e.message);
			throw e;
		}
	},
	
	clearGridDates : function(record) {
		var me = this;
		record.set("isHalfDay", 0);
		record.set("workStatus", "");
		record.set("workStatusDescription", "");
		record.set("isProduction", 0);
		record.set("workZone", "");
		record.set("travelToLeave", "");
		record.set("travelToArrive", "");
		record.set("sagMakeUpWardToIn", "");
		record.set("sagMakeUpWardToOut", "");
		record.set("timeIn", "");
		record.set("isNdb", 0);
		record.set("ndbTimeOut", "");
		record.set("ndbTimeIn", "");
		record.set("isApplyGracePeriod1", 0);
		record.set("meal1TimeOut", "");
		record.set("meal1TimeIn", "");
		record.set("isWalkingMeal1", 0);
		record.set("isApplyGracePeriod2", 0);
		record.set("meal2TimeOut", "");
		record.set("meal2TimeIn", "");
		record.set("isWalkingMeal2", 0);
		record.set("isApplyWrapPeriod", 0);
		record.set("timeOut", "");
		record.set("venueHighHours", "");
		record.set("venueHighMaintenance", "");
		record.set("venueConstructHours", "");
		record.set("venueConstructMaintenance", "");
		record.set("venueRiggingHours", "");
		record.set("venueRiggingMaintenance", "");
		record.set("venueBaseMaintenance100", "");
		record.set("venueBaseMaintenance150", "");
		record.set("venueBaseMaintenance200", "");
		record.set("venueLoading100", "");
		record.set("venueLoading150", "");
		record.set("venueLoading200", "");
		record.set("isVenueMealPaid", 0);
		record.set("sagMakeUpWardFromIn", "");
		record.set("sagMakeUpWardFromOut", "");
		record.set("travelFromLeave", "");
		record.set("travelFromArrive", "");
		record.set("isWet", false);
		record.set("isSmoke", false);
		record.set("isDust", false);
		record.set("isSnow", false);
		record.set("isWig", false);
		record.set("isMakeup", false);
		record.set("bump", "");
		record.set("allowance", "");
		record.set("sagStuntAdjustment", "");
		record.set("otherAdjustment", "");
		record.set("travelHours", "");
		record.set("unPaidTravelHoursTo", "");
		record.set("unPaidTravelHoursFrom", "");
		record.set("timeSetDismissal", "");
		record.set("isWaiveMp1", false);
		record.set("isWaiveMp2", false);
		// record.set("e_waive_NP", false);
		// record.set("e_waive_150", false);
		record.set("rvHours", "");
		record.set("rvHoursOverride", "");
		record.set("projectLocationId", "");
		record.set("locationId", "");
		record.set("locationCode", "");
		record.set("workState", "");
		record.set("jobTitle", "");
		record.set("occupationCode", "");
		record.set("job100", "");
		record.set("job150", "");
		record.set("job200", "");
		record.set("scaleRate", "");
		record.set("payRate", "");
		// record.set("e_PremBasedOnHours", "");
		record.set("guaranteeHours", "");
		record.set("tk1Value", "");
		record.set("tk2Value", "");
		record.set("tk3Value", "");
		record.set("tk4Value", "");
		record.set("tk5Value", "");
		record.set("tk6Value", "");
		record.set("tk7Value", "");
		record.set("tk8Value", "");
		record.set("tk9Value", "");
		record.set("tk10Value", "");
		record.set("clientProductionJobNumberId", "");
		record.set("sickOrVacation", "");
		record.set("sickOrVacationHours", "");
		record.set("contractUnionScheduleOccupationId", "");
		record.set("occupationId", "");
		record.set("punchTimeIn", "");
		record.set("punchTimeMeal1Out", "");
		record.set("punchTimeMeal1In", "");
		record.set("punchTimeOut", "");
		record.set("worked1xHours", "");
		record.set("workedAllHours", "");
		record.set("paid1xHours", "");
		record.set("paidAllHours", "");
		record.set("pensionHours", "");
		record.set("priorityDay", 0);
		record.set("prodFee", 0);
		record.set("prodFeeCap", 0);
		record.set("prodFeeUnits", "");
		record.set("rvCalculatedGross", 0);
		record.set("rvCalculatedHours", 0);

		// record.set("cdRule", null);
		record.set("cdRuleId", 0);
		record.set("cdRuleName", null);
		record.set("codRuleId", null);
		record.set("codRuleName", null);
		record.set("hourlyOtRate", "");
		record.set("hourlyPayRate", "");
		record.set("hourlyScaleRate", "");
		record.set("mpRuleId", 0);
		record.set("mpRuleName", null);
		record.set("npRuleId", 0);
		record.set("npRuleName", null);
		record.set("otPremiumBasedOn", "");
		record.set("otRuleId", 0);
		record.set("otRuleName", null);
		record.set("rvRuleId", 0);
		record.set("rvRuleName", null);

		record.set("timecardHeaderId", 0);
		record.set("timecardDayId", 0);
		record.set("isMpApproved", 0);

		record.commit();
	},
	/*
	 * hideHolidayColumn : function() { var me = this; var crewData = me.crewTimecardData.timecardDayList; for (var i = 0; i < crewData.length; i++) { if (crewData[i].isContractUnionHoliday == 1) { var store = me.lookupReference('crewTimecardGrid').getStore(); var record =
	 * store.getAt(i); var gridDate = record.get('gridDate'); var timecardId = record.get('timecardDayId');
	 * 
	 * if (timecardId != 0) { record.set('deleted', 1); var timecardDay1 = Ext.create('CapsPay.model.timecard.TimecardDay'); Ext.apply(timecardDay1.data, record.data); me.deleteTimecardData.push(timecardDay1.data); } var timecardDay = Ext.create('CapsPay.model.timecard.TimecardDay');
	 * Ext.apply(record.data, timecardDay.data); record.set('gridDate', gridDate); record.set('gridDayNumber', 0); record.commit(); me.lookupReference('holidayColumn').hide(); } } },
	 */
	/*
	 * onEmployeeSelect : function(view, selectedRecord, item, index, event) { var me = this; me.lookupReference('employeeDetailPanel').show(); //this.lookupReference('eorEmployeeSearchList').setValue(selectedRecord.get('firstName')); var me = this;
	 * me.lookupReference('employeePanel').loadRecord(selectedRecord); me.getCrewTimecardDefaultsSettingBySsn(selectedRecord); },
	 */

	setTrackingKeysFields : function(timecardHeaderRecord) {
		var me = this;
		try {
			var trackingKeyRecord = Helper.getCurrentProjectData();
			if (timecardHeaderRecord.get('clientType') != "COMMERCIAL" && timecardHeaderRecord.get('clientType') != "VENUE") {
				if (trackingKeyRecord.tk1Allow == 1) {
					me.lookupReference('tk1Name').setFieldLabel(trackingKeyRecord.tk1Name);
					me.lookupReference('tk1Name').show();
				} else {
					me.lookupReference('tk1Name').hide();
				}
				if (trackingKeyRecord.tk2Allow == 1) {
					me.lookupReference('tk2Name').setFieldLabel(trackingKeyRecord.tk2Name);
					me.lookupReference('tk2Name').show();
				} else {
					me.lookupReference('tk2Name').hide();
				}
				if (trackingKeyRecord.tk3Allow == 1) {
					me.lookupReference('tk3Name').setFieldLabel(trackingKeyRecord.tk3Name);
					me.lookupReference('tk3Name').show();
				} else {
					me.lookupReference('tk3Name').hide();
				}
				if (trackingKeyRecord.tk4Allow == 1) {
					me.lookupReference('tk4Name').setFieldLabel(trackingKeyRecord.tk4Name);
					me.lookupReference('tk4Name').show();
				} else {
					me.lookupReference('tk4Name').hide();
				}
				if (trackingKeyRecord.tk5Allow == 1) {
					me.lookupReference('tk5Name').setFieldLabel(trackingKeyRecord.tk5Name);
					me.lookupReference('tk5Name').show();
				} else {
					me.lookupReference('tk5Name').hide();
				}
				if (trackingKeyRecord.tk6Allow == 1) {
					me.lookupReference('tk6Name').setFieldLabel(trackingKeyRecord.tk6Name);
					me.lookupReference('tk6Name').show();
				} else {
					me.lookupReference('tk6Name').hide();
				}
				if (trackingKeyRecord.tk7Allow == 1) {
					me.lookupReference('tk7Name').setFieldLabel(trackingKeyRecord.tk7Name);
					me.lookupReference('tk7Name').show();
				} else {
					me.lookupReference('tk7Name').hide();
				}
				if (trackingKeyRecord.tk8Allow == 1) {
					me.lookupReference('tk8Name').setFieldLabel(trackingKeyRecord.tk8Name);
					me.lookupReference('tk8Name').show();
				} else {
					me.lookupReference('tk8Name').hide();
				}
				if (trackingKeyRecord.tk9Allow == 1) {
					me.lookupReference('tk9Name').setFieldLabel(trackingKeyRecord.tk9Name);
					me.lookupReference('tk9Name').show();
				} else {
					me.lookupReference('tk9Name').hide();
				}
				if (trackingKeyRecord.tk10Allow == 1) {
					me.lookupReference('tk10Name').setFieldLabel(trackingKeyRecord.tk10Name);
					me.lookupReference('tk10Name').show();
				} else {
					me.lookupReference('tk10Name').hide();
				}
			} else {
				me.lookupReference('tk1Name').hide();
				me.lookupReference('tk2Name').hide();
				me.lookupReference('tk3Name').hide();
				me.lookupReference('tk4Name').hide();
				me.lookupReference('tk5Name').hide();
				me.lookupReference('tk6Name').hide();
				me.lookupReference('tk7Name').hide();
				me.lookupReference('tk8Name').hide();
				me.lookupReference('tk9Name').hide();
				me.lookupReference('tk10Name').hide();
			}
		} catch (e) {
			Ext.log.error(me.$className + ': Unhandled Exception: ', e.description || e.message);
			throw e;
		}

	},

	loadExistingTimecard : function(timecardHeaderId, timecardType, request) {
		var me = this;
		// hide the emplyee search panel if it is existing timecard
		me.lookupReference('employeeDetailPanel').hide();
		me.timecardHeaderId = timecardHeaderId;
		var storeObject = Helper.getStoreObject('crewTimecardController/getCrewTimecardHeaderDetail', 'CapsPay.model.timecard.CrewTimecard', {
			'timecardHeaderId' : timecardHeaderId,
			'timecardType' : timecardType
		}, false);
		storeObject.load(function(records, operation, success) {
			if (success) {

				var crewTimecardDetail = Ext.decode(operation._response.responseText);
				if (crewTimecardDetail != undefined) {
					me.crewTimecardData = crewTimecardDetail;
					//me.loadTimecardWorkLocation(crewTimecardDetail.projectId);
					// load crew timecard
					me.loadTimecard(crewTimecardDetail, request);
					if(crewTimecardDetail.payrollSourceId == 10 && crewTimecardDetail.isCalcError == 1){
						me.lookupReference('employeeDetailPanel').show();
					}
					me.lookupReference('textIdReference').setValue(crewTimecardDetail.textId);
					if(!Helper.isClientUser()) {
						me.updatePayrollSourceColor(crewTimecardDetail.timecardPayrollSource)
					}
					me.isClientProdJobNumSetupExists = crewTimecardDetail.isClientProdJobNumSetupExists;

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
							me.crewTimecardData = crewTimecardData;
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
							me.crewTimecardData = crewTimecardData;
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

	getCrewTimecardDefaultsSettingByExternalSsn : function(ssn, eorEmployeeSearchWindow) {
		var me = this;
		try {
			Helper.showProgressWin('Loading...', 'Please wait...');
			var eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
			var extraParams = {
				'eorId' : eorId.getValue(),
				'clientId' : Helper.getCurrentClientData().clientId,
				'projectId' : Helper.getCurrentProjectData().projectId,
				'batchId' : Helper.getBatchId(),
				'sscn' : ssn,
				'eorEmployeeId' : null,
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
						if (crewTimecardData.ssn == null) {
							crewTimecardData.ssn = ssn;
							me.lookupReference('ssnField').setValue(ssn);
						}
						me.crewTimecardData = crewTimecardData;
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

	},

	loadTimecard : function(crewTimecardData, request) {
		var me = this;
		me.deleteTimecardData = [];
		// enable fields and button
		me.enableDisableFields(false);
		me.lookupReference('workLocationCombo').focus(false, 10);
		// load header detail
		me.loadDependentCombo(crewTimecardData, request);
		if(!Helper.isClientUser()) {
			me.updatePayrollSourceColor(crewTimecardData.timecardPayrollSource);
		}
	},

	loadGridJobTitles : function(locationId, unionId, projectEmployeeId) {
		var me = this;
		try {
			// load grid jobtile combo if client type is not commercial
			var gridOccupationStore = me.getStore('timecardDayJobTitleComboList');
			if (Helper.getClientType() != "COMMERCIAL" && projectEmployeeId != "" && projectEmployeeId != null) {
				gridOccupationStore.getProxy().url = 'crewTimecardController/getProjectEmployeeOccupationComboListForTimecard';
				gridOccupationStore.getProxy().setExtraParams({
					'projectEmployeeId' : projectEmployeeId
				});
				gridOccupationStore.load();
			} else {
				gridOccupationStore.getProxy().url = 'contractUnionScheduleOccupationController/getOccupationComboListForTimecard';
				gridOccupationStore.getProxy().setExtraParams({
					'clientId' : Helper.getClientId(),
					'projectId' : Helper.getProjectId(),
					'locationId' : locationId, // batch location id,
					'contractType' : Helper.getCurrentProjectData().contractType, // based upon batch,
					'unionId' : unionId,// get union id based upon
					'isHRCSchedules' : 0
				});
				gridOccupationStore.load();
			}
		} catch (e) {
			Ext.log.error(me.$className + ': Unhandled Exception: ', e.description || e.message);
			throw e;
		}
	},

	/**
	 * Clear grid.
	 */
	clearGrid : function() {
		var me = this;
		var timecardDayListStore = me.getStore('timecardDayList');

		for (var i = 0; i < timecardDayListStore.getCount(); i++ ) {
			var record = timecardDayListStore.getAt(i);
			record.set("isHalfDay", 0);
			record.set("workStatus", "");
			record.set("workStatusDescription", "");
			record.set("isProduction", 0);
			record.set("workZone", "");
			record.set("travelToLeave", "");
			record.set("travelToArrive", "");
			record.set("sagMakeUpWardToIn", "");
			record.set("sagMakeUpWardToOut", "");
			record.set("timeIn", "");
			record.set("isNdb", 0);
			record.set("ndbTimeOut", "");
			record.set("ndbTimeIn", "");
			record.set("isApplyGracePeriod1", 0);
			record.set("meal1TimeOut", "");
			record.set("meal1TimeIn", "");
			record.set("isWalkingMeal1", 0);
			record.set("isApplyGracePeriod2", 0);
			record.set("meal2TimeOut", "");
			record.set("meal2TimeIn", "");
			record.set("isWalkingMeal2", 0);
			record.set("isApplyWrapPeriod", 0);
			record.set("timeOut", "");
			record.set("venueHighHours", "");
			record.set("venueHighMaintenance", "");
			record.set("venueConstructHours", "");
			record.set("venueConstructMaintenance", "");
			record.set("venueRiggingHours", "");
			record.set("venueRiggingMaintenance", "");
			record.set("venueBaseMaintenance100", "");
			record.set("venueBaseMaintenance150", "");
			record.set("venueBaseMaintenance200", "");
			record.set("venueLoading100", "");
			record.set("venueLoading150", "");
			record.set("venueLoading200", "");
			record.set("isVenueMealPaid", 0);
			record.set("sagMakeUpWardFromIn", "");
			record.set("sagMakeUpWardFromOut", "");
			record.set("travelFromLeave", "");
			record.set("travelFromArrive", "");
			record.set("isWet", false);
			record.set("isSmoke", false);
			record.set("isDust", false);
			record.set("isSnow", false);
			record.set("isWig", false);
			record.set("isMakeup", false);
			record.set("bump", "");
			record.set("allowance", "");
			record.set("sagStuntAdjustment", "");
			record.set("otherAdjustment", "");
			record.set("travelHours", "");
			record.set("unPaidTravelHoursTo", "");
			record.set("unPaidTravelHoursFrom", "");
			record.set("timeSetDismissal", "");
			record.set("isWaiveMp1", false);
			record.set("isWaiveMp2", false);
			// record.set("e_waive_NP", false);
			// record.set("e_waive_150", false);
			record.set("rvHours", "");
			record.set("rvHoursOverride", "");
			record.set("locationId", "");
			record.set("projectLocationId", "");
			record.set("locationCode", "");
			record.set("workState", "");
			record.set("jobTitle", "");
			record.set("occupationCode", "");
			record.set("job100", "");
			record.set("job150", "");
			record.set("job200", "");
			record.set("scaleRate", "");
			record.set("payRate", "");
			// record.set("e_PremBasedOnHours", "");
			record.set("guaranteeHours", "");
			record.set("tk1Value", "");
			record.set("tk2Value", "");
			record.set("tk3Value", "");
			record.set("tk4Value", "");
			record.set("tk5Value", "");
			record.set("tk6Value", "");
			record.set("tk7Value", "");
			record.set("tk8Value", "");
			record.set("tk9Value", "");
			record.set("tk10Value", "");
			record.set("clientProductionJobNumberId", "");
			record.set("sickOrVacation", "");
			record.set("sickOrVacationHours", "");
			record.set("contractUnionScheduleOccupationId", "");
			record.set("occupationId", "");
			record.set("punchTimeIn", "");
			record.set("punchTimeMeal1Out", "");
			record.set("punchTimeMeal1In", "");
			record.set("punchTimeOut", "");
			record.set("worked1xHours", "");
			record.set("workedAllHours", "");
			record.set("paid1xHours", "");
			record.set("paidAllHours", "");
			record.set("pensionHours", "");
			record.set("priorityDay", 0);
			record.set("prodFee", 0);
			record.set("prodFeeCap", 0);
			record.set("prodFeeUnits", "");
			record.set("rvCalculatedGross", 0);
			record.set("rvCalculatedHours", 0);

			// record.set("cdRule", null);
			record.set("cdRuleId", 0);
			record.set("cdRuleName", null);
			record.set("codRuleId", null);
			record.set("codRuleName", null);
			record.set("hourlyOtRate", "");
			record.set("hourlyPayRate", "");
			record.set("hourlyScaleRate", "");
			record.set("mpRuleId", 0);
			record.set("mpRuleName", null);
			record.set("npRuleId", 0);
			record.set("npRuleName", null);
			record.set("otPremiumBasedOn", "");
			record.set("otRuleId", 0);
			record.set("otRuleName", null);
			record.set("rvRuleId", 0);
			record.set("rvRuleName", null);

			record.set("timecardHeaderId", 0);
			record.set("timecardDayId", 0);

			record.commit();

		}

	},

	loadTimecardDayData: function(crewTimecardData, request) {
		var me = this;
		var crewTimecardGridStore = me.lookupReference('crewTimecardGrid').getStore();
		if (request != 'Refresh') {
			if (me.requestType == 'CopyTimesNewEmployee') {
				var noOfDaysForCopyTimes = Ext.create('Ext.data.Store');
				Ext.apply(noOfDaysForCopyTimes.data, crewTimecardGridStore.data);
		
				/*
				 * noOfDaysForCopyTimes.filterBy(function(record){ if (record.get('timecardDayId') != null && record.get('timecardDayId') != 0) return true; }); var temp = noOfDaysForCopyTimes.data; var temp1 = me.lookupReference('crewTimecardGrid').getStore().data; if
				 * (temp1.length != 7) { me.lookupReference('crewTimecardGrid').getStore().data = temp; noOfDaysForCopyTimes.data = temp1; }
				 */
				var toggle = this.lookupReference('crewTimeFormatToggle');
				var activeVal = toggle ? toggle.getValue() : null;
				if (Ext.isArray(activeVal)) activeVal = activeVal[0];

				for (var i = 0; i < crewTimecardData.timecardDayList.length; i++ ) {
					var record = crewTimecardData.timecardDayList[i];
		
					var dayCopyTimes = noOfDaysForCopyTimes.findRecord('gridIndex', record.gridIndex);
					if (dayCopyTimes != null) {
						var gridDate = record.gridDate;
						var isContractUnionHoliday = record.isContractUnionHoliday;
						var isHoliday = record.isHoliday;
						// convert time before making it null
						if (activeVal == 1) {
							if (dayCopyTimes.data.timeIn != "") {
								dayCopyTimes.data.timeIn = me.convertStandardTimeToMilitery(dayCopyTimes.data.timeIn);
							}
							if (dayCopyTimes.data.timeOut != "") {
								dayCopyTimes.data.timeOut = me.convertStandardTimeToMilitery(dayCopyTimes.data.timeOut);
							}
							if (dayCopyTimes.data.ndbTimeOut != "") {
								dayCopyTimes.data.ndbTimeOut = me.convertStandardTimeToMilitery(dayCopyTimes.data.ndbTimeOut);
							}
							if (dayCopyTimes.data.ndbTimeIn != "") {
								dayCopyTimes.data.ndbTimeIn = me.convertStandardTimeToMilitery(dayCopyTimes.data.ndbTimeIn);
							}
							if (dayCopyTimes.data.meal1TimeOut != "") {
								dayCopyTimes.data.meal1TimeOut = me.convertStandardTimeToMilitery(dayCopyTimes.data.meal1TimeOut);
							}
							if (dayCopyTimes.data.meal1TimeIn != "") {
								dayCopyTimes.data.meal1TimeIn = me.convertStandardTimeToMilitery(dayCopyTimes.data.meal1TimeIn);
							}
							if (dayCopyTimes.data.meal2TimeOut != "") {
								dayCopyTimes.data.meal2TimeOut = me.convertStandardTimeToMilitery(dayCopyTimes.data.meal2TimeOut);
							}
							if (dayCopyTimes.data.meal2TimeIn != "") {
								dayCopyTimes.data.meal2TimeIn = me.convertStandardTimeToMilitery(dayCopyTimes.data.meal2TimeIn);
							}
							if (dayCopyTimes.data.unPaidTravelHoursFrom != "") {
								dayCopyTimes.data.unPaidTravelHoursFrom = me.convertStandardTimeToMilitery(dayCopyTimes.data.unPaidTravelHoursFrom);
							}
							if (dayCopyTimes.data.travelHours != "") {
								dayCopyTimes.data.travelHours = me.convertStandardTimeToMilitery(dayCopyTimes.data.travelHours);
							}
							if (dayCopyTimes.data.unPaidTravelHoursTo != "") {
								dayCopyTimes.data.unPaidTravelHoursTo = me.convertStandardTimeToMilitery(dayCopyTimes.data.unPaidTravelHoursTo);
							}
							if (dayCopyTimes.data.sagMakeUpWardToOut != "") {
								dayCopyTimes.data.sagMakeUpWardToOut = me.convertStandardTimeToMilitery(dayCopyTimes.data.sagMakeUpWardToOut);
							}
							if (dayCopyTimes.data.sagMakeUpWardToIn != "") {
								dayCopyTimes.data.sagMakeUpWardToIn = me.convertStandardTimeToMilitery(dayCopyTimes.data.sagMakeUpWardToIn);
							}
							if (dayCopyTimes.data.sagMakeUpWardFromIn != "") {
								dayCopyTimes.data.sagMakeUpWardFromIn = me.convertStandardTimeToMilitery(dayCopyTimes.data.sagMakeUpWardFromIn);
							}
							if (dayCopyTimes.data.sagMakeUpWardFromOut != "") {
								dayCopyTimes.data.sagMakeUpWardFromOut  = me.convertStandardTimeToMilitery(dayCopyTimes.data.sagMakeUpWardFromOut);
							}
							if (dayCopyTimes.data.travelFromLeave != "") {
								dayCopyTimes.data.travelFromLeave = me.convertStandardTimeToMilitery(dayCopyTimes.data.travelFromLeave);
							}
							if (dayCopyTimes.data.travelToLeave != "") {
								dayCopyTimes.data.travelToLeave = me.convertStandardTimeToMilitery(dayCopyTimes.data.travelToLeave);
							}
							if (dayCopyTimes.data.travelFromArrive != "") {
								dayCopyTimes.data.travelFromArrive = me.convertStandardTimeToMilitery(dayCopyTimes.data.travelFromArrive);
							}
							if (dayCopyTimes.data.travelToArrive != "") {
								dayCopyTimes.data.travelToArrive = me.convertStandardTimeToMilitery(dayCopyTimes.data.travelToArrive);
							}
						}
						dayCopyTimes = dayCopyTimes.copy(null);
						Ext.apply(record, dayCopyTimes.data);
						record.gridDate = gridDate;
						record.isContractUnionHoliday = isContractUnionHoliday;
						record.isHoliday = isHoliday;
						record.timecardDayId = null;
						record.occupationId = null;
						record.contractUnionScheduleOccupationId = null;
						record.locationId = null;
						record.locationCode = null;
						record.occupationCode = null;
						record.jobTitle = null;
//						record.projectLocationId = null;
						record.hourlyPayRate = null;
						record.otPremiumBasedOn = '';
						record.unionId = "";
						record.unionLocalId = "";
						record.hourlyScaleRate = null;
						record.scaleRate = null;
						record.payRate = null;
						// record.scaleOTRate = null;
						record.guaranteeHours = null;
						record.hourlyOtRate = null;
						record.cdRuleId = null;
						record.cdRuleName = null;
						record.codRuleId = null;
						record.codRuleName = null;
						record.mpRuleId = null;
						record.mpRuleName = null;
						record.npRuleId = null;
						record.npRuleName = null;
						record.otRuleId = null;
						record.otRuleName = null;
						record.isWaiveMp1 = false;
						record.isWaiveMp2 = false;
					}
				}
				noOfDaysForCopyTimes = null;
				crewTimecardGridStore.loadData(crewTimecardData.timecardDayList);
				me.checkBatchDefaultsForRetainTC();
			} else {
				if (Ext.isArray(crewTimecardData.timecardDayList) && crewTimecardData.timecardDayList.length > 0) {
					// set default work status as 'HOL' if holidayColumn is checked
					for(var i=0; i<crewTimecardData.timecardDayList.length; i++) {
						var record = crewTimecardData.timecardDayList[i];
						if (record.jobTitle==null || record.jobTitle=='') {
							record.scaleOtRate = '';
						}
						if (record.is111MpApproved == 1) {
							me.showHideMPApprovedColumns(true, true);
						}
					}
					if (crewTimecardData.contractId != null) {
						me.getUniqueContractId(crewTimecardData.contractId);
					}
				}
				crewTimecardGridStore.loadData(crewTimecardData.timecardDayList);
			}
		
		} else {
			/* TODO: 
			 * There is a possible null pointer here, need to check if we need to handle it.
			 * When the user clicks on duplicate timecard buttons & then hits refresh there is a possibility that timecardDayList will be null.
			 * Ideally refresh button should be enabled to handle this.. need to check with team on the same.
			 */
			crewTimecardGridStore.loadData(crewTimecardData.timecardDayList);
			//me.getStore('timecardDayList').loadData(crewTimecardData.timecardDayList);
			for (var i = 0; i < crewTimecardGridStore.getCount(); i++ ) {
				var record = me.getStore('timecardDayList').getAt(i);
				var workStatusDescription=record.get('workStatusDescription');
				var timeIn=record.get('timeIn');
				var timeOut=record.get('timeOut');
				if (!Ext.isEmpty(workStatusDescription) || ((Ext.isNumeric(timeIn) && me.getFloatValue(timeIn) > 0) || (Ext.isNumeric(timeOut) && me.getFloatValue(timeOut) > 0))) {
					if (crewTimecardData.occupationCode != null && crewTimecardData.occupationCode != "" && crewTimecardData.occupationCode != record.get('occupationCode')) {
						if (me.lookupReference('jobTitleCombo') != null) {
							record.set('jobTitle', record.get('jobTitle'));
						} else {
							record.set('jobTitle', '');
						}
					} else {
						record.set('jobTitle', '');
					}
		
					/*
					 * if (record.get('scaleRate') != null && record.get('scaleRate') > 0 && record.get('scaleRate') == crewTimecardData.scaleRate) { record.set('scaleRate', ''); }
					 */
					var payRate=record.get('payRate');
					
					if (Ext.isNumeric(payRate) && payRate > 0 && payRate == crewTimecardData.payRate) {
						record.set('payRate', '');
					}
		
					var guaranteedHours=record.get('guaranteeHours');
					if (guaranteedHours > 0) {
						var workZone=record.get('workZone');
						if (!Ext.isEmpty(workZone) && workZone.toUpperCase() != "DISTANT" && Ext.isNumeric(crewTimecardData.distantGuaranteeHour) && crewTimecardData.distantGuaranteeHours > 0) {
							if (guaranteedHours == crewTimecardData.distantGuaranteeHours && guaranteedHours == crewTimecardData.guaranteeHours) {
								record.set('guaranteeHours', '');
							}
		
						} else {
							if (guaranteedHours == crewTimecardData.guaranteeHours) {
								record.set('guaranteeHours', '');
							}
						}
					} else {
						record.set('guaranteeHours', '');
					}
		
				} else {
					record.set('jobTitle', '');
					// record.set('scaleRate', '');
					record.set('payRate', '');
					record.set('guaranteeHours', '');
				}
			}
		}
	},
	
	toggleActionButtons: function(timecardHeaderRecord) {
		var me = this;
		var computeAndSaveButton = me.lookupReference('computeAndSaveButton');
		var overrideButton = me.lookupReference('overrideButton');
		var refreshButton = me.lookupReference('refreshButton');
		var duplicateEmployeeToFollowingWeekButton = me.lookupReference('duplicateEmployeeToFollowingWeekButton');
		var inputNextTimecardButton = me.lookupReference('inputNextTimecardButton');
		var duplicateEmployeeAndTimesToFollowingWeek = me.lookupReference('duplicateEmployeeAndTimesToFollowingWeek');
		var retainTimesForNextTimecardButton = me.lookupReference('retainTimesForNextTimecardButton');
		var saveOnlyButton = me.lookupReference('saveOnlyButton');
		var recalculateFringeButton = me.lookupReference('recalculateFringeButton');
		var isFinalized = Helper.getInvoiceGroupFinalizeStatusByBatchId(Helper.getBatchId());
		if (me.isOpen()) {
			if (!Helper.isAccrualPayoutBatch(timecardHeaderRecord.get('batchType'))) {
				computeAndSaveButton.enable();
			}
			overrideButton.enable();
			var printButton = me.lookupReference('printButton');
			if (timecardHeaderRecord.get('timecardHeaderId') > 0 || me.requestType == "NewTimesSameEmployee") {
				printButton.enable();
				refreshButton.enable();
	
				duplicateEmployeeToFollowingWeekButton.enable();
				inputNextTimecardButton.enable();
				duplicateEmployeeAndTimesToFollowingWeek.enable();
				retainTimesForNextTimecardButton.enable();
				if (timecardHeaderRecord.get('clientType') != "COMMERCIAL") {
					saveOnlyButton.enable();
				}
			} else {
				printButton.disable();
				refreshButton.disable();
				duplicateEmployeeToFollowingWeekButton.disable();
				inputNextTimecardButton.enable();
				duplicateEmployeeAndTimesToFollowingWeek.disable();
				retainTimesForNextTimecardButton.disable();
				if (timecardHeaderRecord.get('clientType') != "COMMERCIAL") {
					saveOnlyButton.disable();
				}
			}
	
		} else {
			// Don't allow any changes if Batch not in "Open" Status
			refreshButton.disable();
			duplicateEmployeeToFollowingWeekButton.disable();
			inputNextTimecardButton.disable();
			duplicateEmployeeAndTimesToFollowingWeek.disable();
			retainTimesForNextTimecardButton.disable();
			if (timecardHeaderRecord.get('clientType') != "COMMERCIAL") {
				saveOnlyButton.disable();
			}
			computeAndSaveButton.disable();
			overrideButton.disable();
			recalculateFringeButton.disable();
	
		}
		if (!Permission.isUserAuthorized("PcWorkBatch",null)) {
			me.isEditable = false;
			refreshButton.disable();
			duplicateEmployeeToFollowingWeekButton.disable();
			inputNextTimecardButton.disable();
			duplicateEmployeeAndTimesToFollowingWeek.disable();
			retainTimesForNextTimecardButton.disable();
			saveOnlyButton.disable();
			computeAndSaveButton.disable();
			overrideButton.disable();
			recalculateFringeButton.disable();
		}
		if(Helper.isInternalUser() && (Permission.getIsMasterAdmin() || Permission.isUserAuthorized('CcEditSaveCostCodes_RW', null))){
				if(me.lookupReference('computeAndSaveButton').disabled && isFinalized == 1){
					me.lookupReference('saveCCButton').enable();
				}else{
					me.lookupReference('saveCCButton').disable();
				}
			}else{
				me.lookupReference('saveCCButton').hide();
		}

		if(Helper.isInternalUser()){
			me.lookupReference('eorEmpButton').show();
		}
		//me.setMpAllowedDefault();
	},
	
	populateHeaderDetails: function(crewTimecardData, timecardHeaderRecord) {
		var me = this;
		var startofWeekField = me.lookupReference('startofWeekField'),
			workLocationCombo = me.lookupReference('workLocationCombo');
		var startofWeekDspField=me.lookupReference('startofWeekDspField');		
		var workLocationComboDspField=me.lookupReference('workLocationComboDspField');
		
		if (timecardHeaderRecord.get('clientType') == "VENUE") {
			startofWeekField.hide();
			startofWeekField.setReadOnly(true);// .hide();
			startofWeekDspField.show();
			startofWeekDspField.setValue(startofWeekField.getRawValue());
			/* me.lookupReference('workLocationCombo').show(); */
			workLocationCombo.hide();
			workLocationCombo.setReadOnly(true);// .hide();
			workLocationComboDspField.show();
			workLocationComboDspField.setValue(workLocationCombo.getRawValue());
		} else {
			startofWeekField.show();
			startofWeekField.setReadOnly(false);// .show();
			startofWeekDspField.hide();
			workLocationCombo.show();
			workLocationCombo.setReadOnly(false);
			workLocationComboDspField.hide();
		}
	
		if (timecardHeaderRecord.get('clientProductionJobNumberId') > 0) {
			me.lookupReference('clientProdJobNumberCombo').setValue(timecardHeaderRecord.get('clientProductionJobNumberId'));
		}
	
		var unionLocalCombo=me.lookupReference('unionLocalCombo');
		var jobTitleCombo=me.lookupReference('jobTitleCombo');
		var isCommercial = timecardHeaderRecord.get('clientType') == "COMMERCIAL";//TODO
		if (isCommercial) {
			unionLocalCombo.show();
			unionLocalCombo.setReadOnly(false);// show();
			var hideDriveTimeButton = me.lookupReference('hideDriveTimeButton');
			if (hideDriveTimeButton && timecardHeaderRecord.get('unionId') == "DGA") {
				hideDriveTimeButton.hide();
			} else {
				if (hideDriveTimeButton && timecardHeaderRecord.get('isHideDriveTime') > 0) {
					hideDriveTimeButton.hide();
				} else {
					if (hideDriveTimeButton) {
						hideDriveTimeButton.show();
					}
				}
			}
			jobTitleCombo.show();
			jobTitleCombo.setReadOnly(false);// .show();
		} else {
			/* me.lookupReference('jobTitleCombo').show(); */
			jobTitleCombo.hide();
			jobTitleCombo.setReadOnly(true);// .hide();
			var jobTitleComboDspField=me.lookupReference('jobTitleComboDspField');
			jobTitleComboDspField.show();
			jobTitleComboDspField.setValue(jobTitleCombo.getRawValue());
			/* me.lookupReference('unionLocalCombo').show(); */
			unionLocalCombo.hide();
			unionLocalCombo.setReadOnly(true);// show();
			var unionLocalComboDspField=me.lookupReference('unionLocalComboDspField');
			unionLocalComboDspField.show();
			unionLocalComboDspField.setValue(unionLocalCombo.getRawValue());
		}
		/*
		 * if (timecardHeaderRecord.get('unionId') > 0) { me.lookupReference('unionLocalCombo').setValue(timecardHeaderRecord.get('unionId')); } if (timecardHeaderRecord.get('occupationId') > 0) {
		 * me.lookupReference('jobTitleCombo').setValue(timecardHeaderRecord.get('occupationId')); }
		 */
	
		var distantNegotiateRateField=me.lookupReference('distantNegotiateRateField');
		var distantPayRate=timecardHeaderRecord.get('distantPayRate');
		if (distantPayRate != null && distantPayRate != 0) {
			distantNegotiateRateField.setValue(Ext.util.Format.number(distantPayRate, '0.0000'));
		} else {
			distantNegotiateRateField.setValue("");
		}
		var distantGuaranteeHoursField=me.lookupReference('distantGuaranteeHoursField');
		var distantGuaranteeHours=timecardHeaderRecord.get('distantGuaranteeHours');
		if (distantGuaranteeHours != null && distantGuaranteeHours != 0) {
			distantGuaranteeHoursField.setValue(Ext.util.Format.number(distantGuaranteeHours, '0.00'));
		} else {
			distantGuaranteeHoursField.setValue("");
		}
		var distantHourlyRateField=me.lookupReference('distantHourlyRateField');
		var distantHourlyPayRate=timecardHeaderRecord.get('distantHourlyPayRate');
		if (distantHourlyPayRate != null && distantHourlyPayRate != 0) {
			distantHourlyRateField.setValue(Ext.util.Format.number(distantHourlyPayRate, '0.00'));
		} else {
			distantHourlyRateField.setValue("");
		}
		var distantGuaranteeDaysField=me.lookupReference('distantGuaranteeDaysField');
		var distantGuaranteeDays=timecardHeaderRecord.get('distantGuaranteeDays');
		if (distantGuaranteeDays != null && distantGuaranteeDays != 0) {
			distantGuaranteeDaysField.setValue(distantGuaranteeDays);
		} else {
			distantGuaranteeDaysField.setValue("");
		}
		var distantScaleOtRateField=me.lookupReference('distantScaleOtRateField');
		var distantHourlyOtRate=timecardHeaderRecord.get('distantHourlyOtRate');
		if (distantHourlyOtRate != null && distantHourlyOtRate != 0) {
			distantScaleOtRateField.setValue(Ext.util.Format.number(distantHourlyOtRate, '0.00'));
		} else {
			distantScaleOtRateField.setValue("");
		}
	
		var negotiatedRateField=me.lookupReference('negotiatedRateField');		
		negotiatedRateField.setValue(timecardHeaderRecord.get('negotiationRate'));
		var hourlyRateField=me.lookupReference('hourlyRateField');
		hourlyRateField.setValue(timecardHeaderRecord.get('hourlyPayRate'));
	
		// hide or show isCfwtExempt
		var isCwftExemptCheckBox=me.lookupReference('isCwftExemptCheckBox');
		var isCfwtExempt=timecardHeaderRecord.get('isCfwtExempt');
		if (isCfwtExempt == 1) {
			isCwftExemptCheckBox.show();
			isCwftExemptCheckBox.setValue(isCfwtExempt == 1 ? 1 : 0);
		} else {
			if (timecardHeaderRecord.get('isCfwtExemptForBatch') == 1) {
				isCwftExemptCheckBox.show();
				isCwftExemptCheckBox.setValue(isCfwtExempt == 1 ? 1 : 0);
			} else {
				isCwftExemptCheckBox.hide();
				isCwftExemptCheckBox.setValue(0);
			}
		}
		// hide or show sick time accrual
		var sickTimeAccrualCheckBox=me.lookupReference('sickTimeAccrualCheckBox');
		var isSickTimeAccrual=timecardHeaderRecord.get('isSickTimeAccrual');
		if (isSickTimeAccrual == 1) {
			sickTimeAccrualCheckBox.setHidden(Permission.getIsMasterAdmin() ? false : true);// .show();
			sickTimeAccrualCheckBox.setValue(isSickTimeAccrual == 1 ? 1 : 0);
		} else {
			if (timecardHeaderRecord.get('isSickTimeAccrualForProject') == 1) {
				sickTimeAccrualCheckBox.setHidden(Permission.getIsMasterAdmin() ? false : true);
				sickTimeAccrualCheckBox.setValue(isSickTimeAccrual == 1 ? 1 : 0);
			} else {
				sickTimeAccrualCheckBox.hide();
				sickTimeAccrualCheckBox.setValue(0);
			}
		}
		sickTimeAccrualCheckBox.setHidden(true);
		/*
		 * if (me.getFloatValue(timecardHeaderRecord.get('guaranteeHours')) > 0 && me.getFloatValue(timecardHeaderRecord.get('guaranteeHours')) <= 24) { me.lookupReference('guaranteedHoursField').setValue(timecardHeaderRecord.get('guaranteeHours')); } else { if
		 * (timecardHeaderRecord.get('guaranteeHours') > 0 && timecardHeaderRecord.get('guaranteeHours') > 24) { me.lookupReference('guaranteedHoursField').setValue(timecardHeaderRecord.get('guaranteeHours')); } }
		 */
	
		// if unlockCommercialOccPayRates based on client ischecked then negotiatedRate, rate unit, guaranteed hours field are ready only
		var rateUnitCombo=me.lookupReference('rateUnitCombo');
		var guaranteedHoursField=me.lookupReference('guaranteedHoursField');
		var negotiatedRateDspField=me.lookupReference('negotiatedRateDspField');
		var rateUnitComboDspField=me.lookupReference('rateUnitComboDspField');
		var guaranteedHoursDspField=me.lookupReference('guaranteedHoursDspField');
		var headerBatchId = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getValue();
		var timecardDetailStore = Helper.getStoreObject('timecardController/getTimecardHeaderDetails', 'CapsPay.model.batch.Timecard', {
				'batchId' : headerBatchId
			}, false);
			timecardDetailStore.load(function(records, operation, success){
		if (success) {
				var timecardDetail = Ext.decode(operation._response.responseText);
				var payrollSource = timecardDetail.payrollSourceId;
		if (payrollSource == 10 && Helper.getCurrentClientData().unlockCommercialOccPayRates == 0){
			Helper.getCurrentClientData().unlockCommercialOccPayRates = 1;
		}
		if (Helper.getCurrentClientData().unlockCommercialOccPayRates == 0) {
			negotiatedRateField.setReadOnly(true);
			rateUnitCombo.setReadOnly(true);
			guaranteedHoursField.setReadOnly(true);
	
			// showing Display field for neg rate
			/* me.lookupReference('negotiatedRateField').show(); */
			negotiatedRateField.hide();
			negotiatedRateDspField.show();
			negotiatedRateDspField.setValue(negotiatedRateField.getValue());
			// showing Display field for rate unit
			/* me.lookupReference('rateUnitCombo').show(); */
			rateUnitCombo.hide();
			rateUnitComboDspField.show();
			rateUnitComboDspField.setValue(rateUnitCombo.getRawValue());
			// showing Display field for gty hours
			/* me.lookupReference('guaranteedHoursField').show(); */
			guaranteedHoursField.hide();
			guaranteedHoursDspField.show();
			guaranteedHoursDspField.setValue(guaranteedHoursField.getValue());
		}
		var rateUnit=timecardHeaderRecord.get('rateUnit');
		var guaranteedDaysField=me.lookupReference('guaranteedDaysField');
		var scaleOTRateField=me.lookupReference('scaleOTRateField');
		var scaleOTRateDspField=me.lookupReference('scaleOTRateDspField');
		var guaranteeDays=timecardHeaderRecord.get('guaranteeDays');
		var guaranteeHours=timecardHeaderRecord.get('guaranteeHours');
		if (isCommercial) {
			// load pay line info for commercials
			me.setPayLineInfoForCommercial(timecardHeaderRecord);
		} else {			
			negotiatedRateField.setValue(timecardHeaderRecord.get('negotiationRate'));
			if (rateUnit == "W") {
				rateUnitCombo.setValue(rateUnit);
				hourlyRateField.show();
				hourlyRateField.enable();
			} else {
				if (rateUnit == "D") {
					rateUnitCombo.setValue(rateUnit);
					rateUnitCombo.show();
					rateUnitCombo.setReadOnly(true);
				} else {
					rateUnitCombo.setValue(rateUnit);
					rateUnitCombo.show();
					rateUnitCombo.setReadOnly(true);
				}
			}
			guaranteedHoursField.setValue(guaranteeHours);
			hourlyRateField.setValue(timecardHeaderRecord.get('hourlyPayRate'));
			guaranteedDaysField.setValue(guaranteeDays);
			// showing Display field for neg rate
			/* me.lookupReference('negotiatedRateField').show(); */
			negotiatedRateField.hide();
			negotiatedRateField.setReadOnly(true);// .hide();
			negotiatedRateDspField.show();
			negotiatedRateDspField.setValue(negotiatedRateField.getValue());
			// showing Display field for rate unit
			/* me.lookupReference('rateUnitCombo').show(); */
			rateUnitCombo.hide();
			rateUnitCombo.setReadOnly(true);// .hide();
			rateUnitComboDspField.show();
			rateUnitComboDspField.setValue(rateUnitCombo.getRawValue());
			// showing Display field for gty hours
			/* me.lookupReference('guaranteedHoursField').show(); */
			guaranteedHoursField.hide();
			guaranteedHoursField.setReadOnly(true);// .hide();
			guaranteedHoursDspField.show();
			guaranteedHoursDspField.setValue(guaranteedHoursField.getValue());
			// me.lookupReference('hourlyRateField').disable();
			// me.lookupReference('guaranteedDaysField').disable();
			// me.lookupReference('scaleOTRateField').show();
			scaleOTRateField.hide();
			scaleOTRateField.setReadOnly(true);
			scaleOTRateDspField.hide();
			scaleOTRateDspField.setValue(scaleOTRateField.getValue());
			if (timecardHeaderRecord.get('isHideGuaranteedHours') == 1) {
				guaranteedHoursField.hide();
				guaranteedHoursDspField.hide();
				hourlyRateField.hide();
				guaranteedDaysField.hide();
				scaleOTRateField.hide();
				scaleOTRateDspField.hide();
				// distant field
				distantHourlyRateField.hide();
				distantGuaranteeDaysField.hide();
				distantGuaranteeHoursField.hide();
				distantScaleOtRateField.hide();
				// me.lookupReference('distantHourlyRateField').hide();
	
			} else {
				if (rateUnit == "W") {
					/* me.lookupReference('guaranteedHoursField').show(); */
					guaranteedHoursField.hide();
					guaranteedHoursField.setReadOnly(true);// .hide();
					guaranteedHoursDspField.show();
					guaranteedHoursDspField.setValue(guaranteedHoursField.getValue());
					/* me.lookupReference('guaranteedDaysField').show(); */
					guaranteedDaysField.hide();
					guaranteedDaysField.setReadOnly(true);// .hide();
					var guaranteedDaysDspField=me.lookupReference('guaranteedDaysDspField');
					guaranteedDaysDspField.show();
					guaranteedDaysDspField.setValue(guaranteedDaysField.getValue());
					distantGuaranteeDaysField.show();
					distantGuaranteeHoursField.show();
				} else {
					guaranteedHoursField.hide();
					// me.lookupReference('guaranteedHoursDspField').hide();
					guaranteedDaysField.hide();
					distantGuaranteeDaysField.hide();
					distantGuaranteeHoursField.hide();
				}
	
				if (rateUnit != "H" && distantHourlyPayRate != null && distantHourlyPayRate > 0) {
					distantHourlyRateField.show();
					/* me.lookupReference('hourlyRateField').show(); */
					hourlyRateField.hide();
					hourlyRateField.setReadOnly(true);// .hide();
					var hourlyRateDspField=me.lookupReference('hourlyRateDspField');
					hourlyRateDspField.show();
					hourlyRateDspField.setValue(hourlyRateField.getValue());
				} else {
					distantHourlyRateField.hide();
					hourlyRateField.hide();
				}
				// me.lookupReference('hourlyRateField').hide();
				// me.lookupReference('guaranteedHoursField').hide();
				// me.lookupReference('guaranteedDaysField').hide();
			}
		//	me.hideOtPrem();
		}
	
		guaranteedHoursField.setValue(guaranteeHours);
		guaranteedDaysField.setValue(guaranteeDays);
		var noofdays = 0;
		for (var i = 0; i < crewTimecardData.timecardDayList.length; i++ ) {
			if (crewTimecardData.timecardDayList[i].timecardDayId != 0) {
				noofdays = noofdays + 1;
			}
		}
		var allowPartialWorkWeekCheckBox=me.lookupReference('allowPartialWorkWeekCheckBox');
		if (!Helper.isCommercialClient()) {
			var selectedRecord=jobTitleCombo.getSelectedRecord();
			if (selectedRecord != null) {
				var isExemptIndicator=selectedRecord.get('isExemptIndicator');
				if ((isExemptIndicator == 0) && rateUnit == "W") {
					if (guaranteeDays > noofdays) {
						allowPartialWorkWeekCheckBox.show();
					} else {
						allowPartialWorkWeekCheckBox.hide();
						allowPartialWorkWeekCheckBox.setValue(false);
					}
				} else if ((isExemptIndicator == 1) && rateUnit == "W") {
					if (guaranteeDays > noofdays) {
						allowPartialWorkWeekCheckBox.show();
						allowPartialWorkWeekCheckBox.setValue(true);
					} else {
						allowPartialWorkWeekCheckBox.hide();
						allowPartialWorkWeekCheckBox.setValue(false);
					}
				} else {
					allowPartialWorkWeekCheckBox.hide();
					allowPartialWorkWeekCheckBox.setValue(false);
				}
			}
		} else {
			allowPartialWorkWeekCheckBox.hide();
			allowPartialWorkWeekCheckBox.setValue(false);
		}
		
		var payPremiumOTCheckBox=me.lookupReference('payPremiumOTCheckBox');
		if (timecardHeaderRecord.get('isScaleOT') == 1) {
			var hourlyOTRate=timecardHeaderRecord.get('hourlyOTRate');
			if (isCommercial) {
				scaleOTRateField.show();
				scaleOTRateField.setValue(hourlyOTRate);
			} else {
				scaleOTRateField.setValue(hourlyOTRate);
				// me.lookupReference('scaleOTRateField').show();
				// me.lookupReference('scaleOTRateField').hide();
				scaleOTRateField.setReadOnly(true);
				// me.lookupReference('scaleOTRateDspField').hide();
				scaleOTRateDspField.setValue(hourlyOTRate);
				distantScaleOtRateField.show();
				distantScaleOtRateField.setValue(distantHourlyOtRate);
			}
			payPremiumOTCheckBox.hide();
			payPremiumOTCheckBox.setValue(false);
	
		} else {
			scaleOTRateField.hide();
			distantScaleOtRateField.hide();
		}
		// if current Batch - Ignore Ot Premium is checked
		isAllowPremiumOT = timecardHeaderRecord.get('isAllowPremiumOT'); 
		if (timecardHeaderRecord.get('isForcePremOtBased10') == 1) {
			payPremiumOTCheckBox.setValue(true);
		} else if (isAllowPremiumOT == 1) {
			payPremiumOTCheckBox.setHidden(false);
		} else if (isAllowPremiumOT != 1) {
			payPremiumOTCheckBox.hide();
			payPremiumOTCheckBox.setValue(false);
		}
	
		me.lookupReference('taxFrequencyCombo').setValue(timecardHeaderRecord.get('taxFrequency'));
	
		var hireLocationCombo=me.lookupReference('hireLocationCombo');
		var hireLocationId=timecardHeaderRecord.get('hireLocationId');
		var isRequiredHireLocation=timecardHeaderRecord.get('isRequiredHireLocation');
		if (!isCommercial || hireLocationId == null || isRequiredHireLocation == 1) {
			hireLocationCombo.hide();
		} else {
			if (hireLocationId != 0 && isRequiredHireLocation == 0) {
				hireLocationCombo.show();
			} else {
				hireLocationCombo.hide();
			}
	
		}
		if (hireLocationId > 0) {
			hireLocationCombo.setValue(hireLocationId);
		}
			}
		});
	
	},
	
	toggleVenueColumnsAndButtons: function(timecardHeaderRecord) {
		var me = this;
		if (timecardHeaderRecord.get('clientType') == "VENUE") {
			var venueMaintenanceButton = me.lookupReference('venueMaintenanceButton');
			if (timecardHeaderRecord.get('isVenueMaintCostcodeTime') == 1) {
				var venueMaintCostcodeValue=timecardHeaderRecord.get('venueMaintCostcodeValue');				
				var venueHighMaintenanceColumn=me.lookupReference('venueHighMaintenanceColumn');
				var venueConstructMaintenanceColumn=me.lookupReference('venueConstructMaintenanceColumn');
				var venueRiggingMaintenanceColumn=me.lookupReference('venueRiggingMaintenanceColumn');
				var venueBaseMaintenance100Column=me.lookupReference('venueBaseMaintenance100Column');
				var venueBaseMaintenance150Column=me.lookupReference('venueBaseMaintenance150Column');
				var venueBaseMaintenance200Column=me.lookupReference('venueBaseMaintenance200Column');
				
				if (venueMaintenanceButton) {
					venueMaintenanceButton.setText(venueMaintCostcodeValue);
				}
				venueHighMaintenanceColumn.setText("High " + venueMaintCostcodeValue + " Hours");				
				venueConstructMaintenanceColumn.setText("Construction " + venueMaintCostcodeValue);
				venueRiggingMaintenanceColumn.setText("Rigging " + venueMaintCostcodeValue);
				venueBaseMaintenance100Column.setText("Base " + venueMaintCostcodeValue + "1X Hours");
				venueBaseMaintenance150Column.setText("Base " + venueMaintCostcodeValue + "1.5X Hours");
				
				venueBaseMaintenance200Column.setText("Base " + venueMaintCostcodeValue + "2X Hours");
				
				if (venueMaintenanceButton && Helper.getCurrentClientData().isUseShowMaint == 1) {
					venueMaintenanceButton.show();
				}	
			} else {
				if (venueMaintenanceButton && Helper.getCurrentClientData().isUseShowMaint == 1) {
					venueMaintenanceButton.hide();
				}
			}
	
			var isVenueLoadingTime = timecardHeaderRecord.get('isVenueLoadingTime');
			var venueLoadingButton = me.lookupReference('venueLoadingButton'); 
			if (venueLoadingButton) {
				venueLoadingButton.setHidden(isVenueLoadingTime !== 1);
			}
			
			var isVenueJobTitleDaySplit = timecardHeaderRecord.get('isVenueJobTitleDaySplit');
			var daySplitButton = me.lookupReference('daySplitButton');
			if (daySplitButton) {
				daySplitButton.setHidden(isVenueJobTitleDaySplit !== 1);
			}
		}
	},

	loadHeaderDetail : function(crewTimecardData, request) {
		var me = this;
		try {
			Ext.MessageBox.hide();
			// to clear expense list
			me.expenseList = [];
			// to clear deduction list
			me.tempDeductionList = [];
			me.isStartOfWeekChanged = 0;
			var crewTimecardGridStore = me.lookupReference('crewTimecardGrid').getStore();
			// setting totals
			if (me.showTotalFlag == 1) {
				me.showTotalFlag = 0;
				me.showTotals();
			}
			if (me.checkAllowPartial == 1) {
				me.checkAllowPartial = 0;
				var errorList = [];
				errorList.push('Allow Partial Work should be Checked if No of days is less than Guaranteed Days');
				me.showErrors(errorList);
			}
			if (me.requestType != 'CopyTimesNewEmployee') {
				if (crewTimecardData.isStandardTime != null) {
					var segBtn = Ext.ComponentQuery.query('segmentedbutton[reference=crewTimeFormatToggle]')[0];
					if (segBtn) {
						// set the correct pressed item based on API value
						segBtn.setValue(crewTimecardData.isStandardTime);

						// also update active/inactive styles
						segBtn.items.each(function (item) {
							if (item.value == crewTimecardData.isStandardTime) {
								item.addCls('seg-btn-active');
								item.removeCls('seg-btn-inactive');
							} else {
								item.addCls('seg-btn-inactive');
								item.removeCls('seg-btn-active');
							}
						});
					}
				}
			}

			if (crewTimecardData.timecardHeaderId > 0) {
				var timecardList = crewTimecardData.timecardDayList;
				var hasTimecardDayId = timecardList.some(function(item) {
					return item.timecardDayId !== null && item.timecardDayId !== undefined;
				});
				if (hasTimecardDayId && (crewTimecardData.batchType != 'Adjustment' || crewTimecardData.totalGross < 0 || crewTimecardData.batchStatus.toLowerCase() != 'open')) {
                    me.lookupReference('crewTimeFormatToggle').enable();
                    me.lookupReference('crewTimeFormatToggle').disable();
				} else {
					me.lookupReference('crewTimeFormatToggle').enable();
				}
			} else {
				me.lookupReference('crewTimeFormatToggle').enable();
			}

			// load timecard day data
			me.loadTimecardDayData(crewTimecardData, request);
			// setting totals
			// if (me.showTotalFlag == 1) { me.showTotalFlag = 0; me.showTotals(); }
			
			// setting timecard type
			me.timecardType = crewTimecardData.timecardType;
			me.prevTimecardType = crewTimecardData.prevTimecardType;
			// end of timecard type
			var timecardHeaderRecord = Ext.create('Ext.data.Model');
			Ext.apply(timecardHeaderRecord.data, crewTimecardData);
			
			var externalSsn = null;			
			var ssnField = me.lookupReference('ssnField');
			var ssnTextField = me.lookupReference('ssnTextField');
			if (me.isExternalUser == 1) {
					externalSsn = timecardHeaderRecord.data.ssn;

			}
			// load header detail
			if(timecardHeaderRecord.data.clientEmployeeAlternateId != undefined && timecardHeaderRecord.data.clientEmployeeAlternateId == 0 ){
				var clientEmployeeAlternateId = timecardHeaderRecord.get('clientEmployeeAlternateId');
				clientEmployeeAlternateId = clientEmployeeAlternateId == 0 ? "" : clientEmployeeAlternateId;
				timecardHeaderRecord.set('clientEmployeeAlternateId', clientEmployeeAlternateId);
			}

			me.lookupReference('timecardHeaderPanel').loadRecord(timecardHeaderRecord);
			var lastNameTextField = me.lookupReference('lastNameTextField');
			var firstNameTextField = me.lookupReference('firstNameTextField');
			if(Helper.isClientUser()){
				me.lookupReference('agentNameField').hide();
				me.lookupReference('agentAddressField').hide();
				me.lookupReference('timecardPayrollSource').hide();
				me.lookupReference('clientEmployeeAlternateIDField').hide();
			}
			if (me.isExternalUser == 1) {
				if (me.getStore('eorEmpolyeeExternalSearchList').count() == 0) {
					me.lookupReference('lastNameField').setValue('');
					me.lookupReference('firstNameField').setValue('');
					me.lookupReference('employeeTypeField').setValue('');
					me.lookupReference('corporationNameField').setValue('');
					me.lookupReference('agentNameField').setVisible('');
					me.lookupReference('agentAddressField').setVisible('');
				}
				ssnField.setValue(externalSsn);
				lastNameTextField.focus();
			} else if(timecardHeaderRecord.data.isCEDraft ==1 || timecardHeaderRecord.data.isPEDraft ==1){
				me.lookupReference('lastNameField').hide();
				lastNameTextField.show();
				lastNameTextField.setValue(timecardHeaderRecord.data.lastName);
				me.lookupReference('firstNameField').hide();
				firstNameTextField.show();
				firstNameTextField.setValue(timecardHeaderRecord.data.firstName);
				me.lookupReference('ssnField').hide();
				me.lookupReference('ssnTextField').show();
				ssnTextField.setValue(ssnField.getValue());
			} else {
				me.lookupReference('lastNameField').show();
				lastNameTextField.hide();
				me.lookupReference('firstNameField').show();
				firstNameTextField.hide();
				ssnField.show();
				ssnTextField.hide();

				// Fill Employee Details
				var eorEmployeeExternalSearchStore = me.getStore('eorEmpolyeeExternalSearchList');
				
				if (eorEmployeeExternalSearchStore.getCount() == 1) {
					var emEmployeeRecord = eorEmployeeExternalSearchStore.getAt(0);
					
					me.lookupReference('ssnField').setValue(emEmployeeRecord.get('ssn'));
					me.lookupReference('firstNameField').setValue(emEmployeeRecord.get('firstName')); 
					me.lookupReference('lastNameField').setValue(emEmployeeRecord.get('lastName'));
					me.lookupReference('employeeTypeField').setValue(emEmployeeRecord.get('employeeTypeName'));
					me.lookupReference('corporationNameField').setValue(emEmployeeRecord.get('corporationName'));
			
				}
			}
			
			var isCommercialClient = Helper.getClientType() == "COMMERCIAL";			
			if (isCommercialClient) {
				// set job title if not found in job title combo
				var jobTitleStore = me.getStore('jobTitleComboList');
				var jobTitleExists = jobTitleStore.findRecord('occupationCode', crewTimecardData.occupationCode);
				if (jobTitleExists == null) {
					var jobTitleExists = jobTitleStore.findRecord('description', crewTimecardData.jobTitle);
					if (jobTitleExists == null) {
						me.lookupReference('jobTitleCombo').setRawValue('');
					}
				}

				var jobTitleIndex = jobTitleStore.findExact('occupationCode', crewTimecardData.occupationCode);
				if (jobTitleIndex < 0) {
					var jobDescriptionIndex = jobTitleStore.findExact('description', crewTimecardData.jobTitle);
					if (jobDescriptionIndex < 0) {
						me.lookupReference('jobTitleCombo').setRawValue('');
					}
				}

				// set Unoin if not found in Unoin combo
				var unoinStore = me.getStore('unionLocalComboList');
				var unoinExists = unoinStore.findRecord('unionId', crewTimecardData.unionId);
				if (unoinExists == null) {
					me.lookupReference('unionLocalCombo').setRawValue('');
					if (unoinStore.getCount() == 1) {
						var selectedRecord = unoinStore.getAt(0);
						var contractUnionCombo = me.lookupReference('unionLocalCombo');
						contractUnionCombo.select(selectedRecord);
						contractUnionCombo.fireEvent('select', contractUnionCombo, selectedRecord);
					}
				} else {
					if (crewTimecardData.timecardHeaderId == null) {
						me.isUnionAndMpApproved(unoinExists.data.unionLocalId);
					}
				}
			}
			// check for workLocation exist or not
			var workLocationCombo = me.lookupReference('workLocationCombo');
			
			if (crewTimecardData.locationId != null && crewTimecardData.locationId != "") {
				var workLocationStore = me.getStore('workLocationComboList');
				var workLocationRecord = workLocationStore.findRecord('projectLocationId', crewTimecardData.projectLocationId);
				if (workLocationRecord == null) {
					// if (workLocationStore.getCount() == 1) {
					if (workLocationStore.getCount() > 0) {
						var selectedRecord = workLocationStore.getAt(0);						
						workLocationCombo.select(selectedRecord);
						workLocationCombo.fireEvent('select', workLocationCombo, selectedRecord);
					}
				}
			}

			if (request == 'Refresh') {
				me.lookupReference('dayOverrideField').setValue(0);
			}
			// set the ssn field
			if (Helper.isInternalUser()) {
				ssnField.setValue(timecardHeaderRecord.get('ssn'));
			}
			
			var startofWeekField = me.lookupReference('startofWeekField'),
				timecardSOW = timecardHeaderRecord.get('timecardSOW'),
				disabledDays = timecardSOW == "SUNONLY" ? [1, 2, 3, 4, 5, 6] : (timecardSOW == "SUNPRIOR" ? [] : []);
			
			startofWeekField.setDisabledDays(disabledDays);			

			if (Helper.isAccrualPayoutBatch(timecardHeaderRecord.get('batchType')) || !me.isOpen()) {
				me.isEditable = false;
			} else {
				me.isEditable = true;
			}

			me.toggleActionButtons(timecardHeaderRecord);
			
			if (timecardHeaderRecord.get('ssn') != null && (timecardHeaderRecord.get('ssn').length >= 9 || timecardHeaderRecord.get('timecardHeaderId') > 0)) {
				// set project info
				var headerProjectCombo = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
				me.lookupReference('projectInfoLbl').setValue("Project: " + headerProjectCombo.getRawValue() + "  Batch: " + timecardHeaderRecord.get('batchId'));
				me.lookupReference('batchPayrollSourceInfoLbl').setValue("Batch Payroll Source: " + timecardHeaderRecord.get('batchPayrollSource'));
				me.lookupReference('projectSourceInfoLbl').setValue("Project Source: " + timecardHeaderRecord.get('projectSource'));
				var userId=timecardHeaderRecord.get('userId');
				var createdId=timecardHeaderRecord.get('createdId');
				var createdOn=timecardHeaderRecord.get('createdOn');
				var computedByInfoLbl=me.lookupReference('computedByInfoLbl');
				var createdByInfoLbl=me.lookupReference('createdByInfoLbl');
				if (userId == null) {
					computedByInfoLbl.setValue("");
				} else {
					computedByInfoLbl.setValue("Last Computed By: " + userId + " On  : " + timecardHeaderRecord.get('updateDatetime'));
				}
				if (createdId == null || createdOn == null) {
					createdByInfoLbl.setValue("");
					me.lookupReference('createdTabSeperator').hide();
				} else {
					createdByInfoLbl.setValue("Created By: " + createdId + " On  : " + createdOn);
					me.lookupReference('createdTabSeperator').show();
				}
				/*if (timecardHeaderRecord.get('timecardHeaderId') > 0) {
					me.lookupReference('timecardEntryButton').show();
				}*/
			}

			// show/hide holidaycolumns
			me.showHideHolidayCols(timecardHeaderRecord);
			
			me.populateHeaderDetails(crewTimecardData, timecardHeaderRecord);
			// setting tracking key fields for non commercial and venue card
			me.setTrackingKeysFields(timecardHeaderRecord);
			var unpaidTravelButton = me.lookupReference('unpaidTravelButton'); 
			if (timecardHeaderRecord.get('isHideUnpaidTravel') == 1) {
				if (unpaidTravelButton) {
					unpaidTravelButton.hide();
				}
				me.lookupReference('unPaidTravelHoursFromColumn').setHidden(true);
				me.lookupReference('unPaidTravelHoursToColumn').setHidden(true);
			} else {
				if (unpaidTravelButton) {
					unpaidTravelButton.show();
				}
			}
			/*
			 * if (timecardHeaderRecord.get('clientType') != "COMMERCIAL" || timecardHeaderRecord.get('clientType') != "VENUE") { if (timecardHeaderRecord.get('tk1Allow') == 1 ) { me.lookupReference('tk1Name').setFieldLabel(timecardHeaderRecord.get('tk1Name'));
			 * me.lookupReference('tk1Name').setValue(timecardHeaderRecord.get('tk1Value')); me.lookupReference('tk1Name').show(); } else { me.lookupReference('tk1Name').hide(); } if (timecardHeaderRecord.get('tk2Allow') == 1 ) {
			 * me.lookupReference('tk2Name').setFieldLabel(timecardHeaderRecord.get('tk2Name')); me.lookupReference('tk2Name').setValue(timecardHeaderRecord.get('tk2Value')); me.lookupReference('tk2Name').show(); } else { me.lookupReference('tk2Name').hide(); } if
			 * (timecardHeaderRecord.get('tk3Allow') == 1 ) { me.lookupReference('tk3Name').setFieldLabel(timecardHeaderRecord.get('tk3Name')); me.lookupReference('tk3Name').setValue(timecardHeaderRecord.get('tk3Value')); me.lookupReference('tk3Name').show(); } else {
			 * me.lookupReference('tk3Name').hide(); } if (timecardHeaderRecord.get('tk4Allow') == 1 ) { me.lookupReference('tk4Name').setFieldLabel(timecardHeaderRecord.get('tk4Name')); me.lookupReference('tk4Name').setValue(timecardHeaderRecord.get('tk4Value'));
			 * me.lookupReference('tk4Name').show(); } else { me.lookupReference('tk4Name').hide(); } if (timecardHeaderRecord.get('tk5Allow') == 1 ) { me.lookupReference('tk5Name').setFieldLabel(timecardHeaderRecord.get('tk5Name'));
			 * me.lookupReference('tk5Name').setValue(timecardHeaderRecord.get('tk5Value')); me.lookupReference('tk5Name').show(); } else { me.lookupReference('tk5Name').hide(); } if (timecardHeaderRecord.get('tk6Allow') == 1 ) {
			 * me.lookupReference('tk6Name').setFieldLabel(timecardHeaderRecord.get('tk6Name')); me.lookupReference('tk6Name').setValue(timecardHeaderRecord.get('tk6Value')); me.lookupReference('tk6Name').show(); } else { me.lookupReference('tk6Name').hide(); } if
			 * (timecardHeaderRecord.get('tk7Allow') == 1 ) { me.lookupReference('tk7Name').setFieldLabel(timecardHeaderRecord.get('tk7Name')); me.lookupReference('tk7Name').setValue(timecardHeaderRecord.get('tk7Value')); me.lookupReference('tk7Name').show(); } else {
			 * me.lookupReference('tk7Name').hide(); } if (timecardHeaderRecord.get('tk8Allow') == 1 ) { me.lookupReference('tk1Name').setFieldLabel(timecardHeaderRecord.get('tk8Name')); me.lookupReference('tk8Name').setValue(timecardHeaderRecord.get('tk8Value'));
			 * me.lookupReference('tk8Name').show(); } else { me.lookupReference('tk8Name').hide(); } if (timecardHeaderRecord.get('tk9Allow') == 1 ) { me.lookupReference('tk9Name').setFieldLabel(timecardHeaderRecord.get('tk9Name'));
			 * me.lookupReference('tk9Name').setValue(timecardHeaderRecord.get('tk9Value')); me.lookupReference('tk9Name').show(); } else { me.lookupReference('tk9Name').hide(); } if (timecardHeaderRecord.get('tk10Allow') == 1 ) {
			 * me.lookupReference('tk10Name').setFieldLabel(timecardHeaderRecord.get('tk10Name')); me.lookupReference('tk10Name').setValue(timecardHeaderRecord.get('tk10Value')); me.lookupReference('tk10Name').show(); } else { me.lookupReference('tk10Name').hide(); } } else {
			 * me.lookupReference('tk1Name').hide(); me.lookupReference('tk2Name').hide(); me.lookupReference('tk3Name').hide(); me.lookupReference('tk4Name').hide(); me.lookupReference('tk5Name').hide(); me.lookupReference('tk6Name').hide(); me.lookupReference('tk7Name').hide();
			 * me.lookupReference('tk8Name').hide(); me.lookupReference('tk9Name').hide(); me.lookupReference('tk10Name').hide(); }
			 */
			var flaggedCheckBox=me.lookupReference('flaggedCheckBox');
			flaggedCheckBox.setValue(timecardHeaderRecord.get('isFlagged'));
			me.lookupReference('notesField').setValue(timecardHeaderRecord.get('notes'));
			me.checkAndSetRateUnits();
			
			var jobTitleButton=me.lookupReference('jobTitleButton');
			
			if (jobTitleButton) {
				jobTitleButton.setHidden(timecardHeaderRecord.get('rateUnit') == "W")
			}
			
			me.toggleVenueColumnsAndButtons(timecardHeaderRecord);
			// check halfday allowed or not
			if (!Helper.isVenue(Helper.getClientType(), Helper.getTimecardType())) {
				var halfdayButton = me.lookupReference('halfdayButton');
				if (halfdayButton && timecardHeaderRecord.get('isHalfDayAllowed') == 1) {
					halfdayButton.show();
				} else {
					if (halfdayButton && !Helper.isClientUser()) {
						halfdayButton.hide();
					} else if (halfdayButton && Helper.isClientUser() && Helper.getCurrentClientData().clientType == "FEATURE") {
						halfdayButton.hide();
					}
				}
			}
			
			me.toggleDetailListColumns(request,timecardHeaderRecord, isCommercialClient);
			
			var recalculateFringeButton=me.lookupReference('recalculateFringeButton');
			var fringesButton=me.lookupReference('fringesButton');
			if (Helper.isInternalUser()) {
				if (Helper.getCurrentClientData().isForceNoFringeCalc == 1) {
					fringesButton.hide();
					recalculateFringeButton.hide();
				} else {
					fringesButton.show();
					recalculateFringeButton.show();
				}
			} else {
				if (isCommercialClient) {
					fringesButton.hide();
				}
				recalculateFringeButton.hide();
			}

			// features button
			if (Helper.isInternalUser()) {
				var sickVacationButton=me.lookupReference('sickVacationButton');
				if (timecardHeaderRecord.get('unionId') == "NON") {
					sickVacationButton.show();
				} else {
					sickVacationButton.hide();
				}
			}
			var estimatedGrossField=me.lookupReference('estimatedGrossField');
			var employeeGrossField=me.lookupReference('employeeGrossField');
			
			var estimatedGross=timecardHeaderRecord.get('estimatedGross');
			var totalEmployeeGross=timecardHeaderRecord.get('totalEmployeeGross');
			
			estimatedGrossField.setValue(estimatedGross != null ? estimatedGross : '0.00');
			employeeGrossField.setValue(totalEmployeeGross != null ? totalEmployeeGross : '0.00');
			
			if(!Helper.isClientUser()){
				me.lookupReference('addButton').show();
				me.lookupReference('subButton').show();
				me.lookupReference('grossRoundValue').show();
				me.lookupReference('grossRoundValue').setValue(timecardHeaderRecord.data.roundedGross!= 0 ? timecardHeaderRecord.data.roundedGross : '0.00');
				if(timecardHeaderRecord.data.timecardHeaderId !=null){
					me.lookupReference('addButton').enable();
					me.lookupReference('subButton').enable();
					if(timecardHeaderRecord.data.roundedGross == 0.25){
						me.lookupReference('addButton').disable();
					}else if(timecardHeaderRecord.data.roundedGross == -0.25){
						me.lookupReference('subButton').disable();
					}
				}else{
					me.lookupReference('addButton').disable();
					me.lookupReference('subButton').disable();
				}
			}			
			if (employeeGrossField.getValue() < 0 || timecardHeaderRecord.get('isPensionAdjustment') == 1) {
				me.isNegativeTimeCard = true;
				me.lookupReference('computeAndSaveButton').disable();
				if (employeeGrossField.getValue() < 0) {
					recalculateFringeButton.disable();
				}
				me.lookupReference('overrideButton').disable();
			}
			if (estimatedGross > 0) {
				if ((estimatedGross > totalEmployeeGross) || (estimatedGross < totalEmployeeGross)) {
					flaggedCheckBox.setValue(true);
					flaggedCheckBox.setDisabled(true);
				} else {
					flaggedCheckBox.setValue(false);
					flaggedCheckBox.setDisabled(true);
				}
			} else {
				flaggedCheckBox.setValue(false);
				flaggedCheckBox.setDisabled(true);
			}
			if(!Helper.isClientUser()){
				me.lookupReference('w4InfoButton').show();
			}
			var grid = me.lookupReference('crewTimecardGrid');
			var store = grid.getStore();
			var toggle = this.lookupReference('crewTimeFormatToggle');
			var activeVal = toggle ? toggle.getValue() : null;
			if (Ext.isArray(activeVal)) activeVal = activeVal[0];
			if (activeVal == 1) {
				store.each(function (rec) {
					if (rec.get('timeIn') != "") {
						var timeIn = me.convertMilitaryToStandard(rec.get('timeIn'));
						rec.set('timeIn', timeIn);
					}
					if (rec.get('ndbTimeOut') != "") {
						var ndbTimeOut = me.convertMilitaryToStandard(rec.get('ndbTimeOut'));
						rec.set('ndbTimeOut', ndbTimeOut);
					}
					if (rec.get('ndbTimeIn') != "") {
						var ndbTimeIn = me.convertMilitaryToStandard(rec.get('ndbTimeIn'));
						rec.set('ndbTimeIn', ndbTimeIn);
					}
					if (rec.get('meal1TimeOut') != "") {
						var meal1TimeOut = me.convertMilitaryToStandard(rec.get('meal1TimeOut'));
						rec.set('meal1TimeOut', meal1TimeOut);
					}
					if (rec.get('meal1TimeIn') != "") {
						var meal1TimeIn = me.convertMilitaryToStandard(rec.get('meal1TimeIn'));
						rec.set('meal1TimeIn', meal1TimeIn);
					}
					if (rec.get('meal2TimeOut') != "") {
						var meal2TimeOut = me.convertMilitaryToStandard(rec.get('meal2TimeOut'));
						rec.set('meal2TimeOut', meal2TimeOut);
					}
					if (rec.get('meal2TimeIn') != "") {
						var meal2TimeIn = me.convertMilitaryToStandard(rec.get('meal2TimeIn'));
						rec.set('meal2TimeIn', meal2TimeIn);
					}
					if (rec.get('timeOut') != "") {
						var timeOut = me.convertMilitaryToStandard(rec.get('timeOut'));
						rec.set('timeOut', timeOut);
					}
					if (rec.get('unPaidTravelHoursFrom') != "") {
						var unPaidTravelHoursFrom = me.convertMilitaryToStandard(rec.get('unPaidTravelHoursFrom'));
						rec.set('unPaidTravelHoursFrom', unPaidTravelHoursFrom);
					}
					if (rec.get('travelHours') != "") {
						var travelHours = me.convertMilitaryToStandard(rec.get('travelHours'));
						rec.set('travelHours', travelHours);
					}
					if (rec.get('unPaidTravelHoursTo') != "") {
						var unPaidTravelHoursTo = me.convertMilitaryToStandard(rec.get('unPaidTravelHoursTo'));
						rec.set('unPaidTravelHoursTo', unPaidTravelHoursTo);
					}
					if (rec.get('sagMakeUpWardToIn') != "") {
						var sagMakeUpWardToIn = me.convertMilitaryToStandard(rec.get('sagMakeUpWardToIn'));
						rec.set('sagMakeUpWardToIn', sagMakeUpWardToIn);
					}

					if (rec.get('sagMakeUpWardToOut') != "") {
						var sagMakeUpWardToOut = me.convertMilitaryToStandard(rec.get('sagMakeUpWardToOut'));
						rec.set('sagMakeUpWardToOut', sagMakeUpWardToOut);
					}
					if (rec.get('sagMakeUpWardFromIn') != "") {
						var sagMakeUpWardFromIn = me.convertMilitaryToStandard(rec.get('sagMakeUpWardFromIn'));
						rec.set('sagMakeUpWardFromIn', sagMakeUpWardFromIn);
					}

					if (rec.get('sagMakeUpWardFromOut') != "") {
						var sagMakeUpWardFromOut = me.convertMilitaryToStandard(rec.get('sagMakeUpWardFromOut'));
						rec.set('sagMakeUpWardFromOut', sagMakeUpWardFromOut);
					}
					if (rec.get('travelFromLeave') != "") {
						var travelFromLeave = me.convertMilitaryToStandard(rec.get('travelFromLeave'));
						rec.set('travelFromLeave', travelFromLeave);
					}

					if (rec.get('travelToLeave') != "") {
						var travelToLeave = me.convertMilitaryToStandard(rec.get('travelToLeave'));
						rec.set('travelToLeave', travelToLeave);
					}
					if (rec.get('travelFromArrive') != "") {
						var travelFromArrive = me.convertMilitaryToStandard(rec.get('travelFromArrive'));
						rec.set('travelFromArrive', travelFromArrive);
					}

					if (rec.get('travelToArrive') != "") {
						var travelToArrive = me.convertMilitaryToStandard(rec.get('travelToArrive'));
						rec.set('travelToArrive', travelToArrive);
					}
				});
			}
			Ext.MessageBox.hide();
		} catch (e) {
			//me.retainColumns = false;
			Ext.log.error(me.$className + ': Unhandled Exception: ', e.description || e.message);
			throw e;
		}
		//me.retainColumns = false;
	},
	
	toggleDetailListColumns: function(request, timecardHeaderRecord, isCommercialClient) {
		var me = this;		
		if (request != "Refresh") {
			// kamal add code here to hide/show the Grid buttons/columns
			var timecardType = Helper.getTimecardType();
			var is7DSAGTimecard = timecardType == "7DSAG";
			var isCREW2Timecard = timecardType == "CREW2";
			var hideDriveTimeButton = me.lookupReference('hideDriveTimeButton');
			var trackingKeysButton = me.lookupReference('trackingKeysButton');
			var isTravelTimesFound = timecardHeaderRecord.get('isTravelTimesFound');
			var makeUpButton = me.lookupReference('makeUpButton');
			if (!Ext.isEmpty(timecardType) && (is7DSAGTimecard || isCREW2Timecard)) {
				if (hideDriveTimeButton) {
					hideDriveTimeButton.hide();
				}
				var sagCheckBoxButton = me.lookupReference('sagCheckBoxButton');
				if (is7DSAGTimecard) {
					if (sagCheckBoxButton) {
						sagCheckBoxButton.hide();
					}
					if (timecardHeaderRecord.get('isMakeupFound') == 1) {
						me.showHideMakeUpColumns(true);
					}
				} else {
					if (sagCheckBoxButton) {
						sagCheckBoxButton.hide();
					}
					if (makeUpButton) {
						makeUpButton.hide();
					}
				}
	
				// If Option To Waive MP is set on, then un-hide columns
				var mealPenaltyButton = me.lookupReference('mealPenaltyButton');
				if (timecardHeaderRecord.get('isOptionToWaiveMp') == 1) {
					if (mealPenaltyButton)
						mealPenaltyButton.show();
				} else {
					if (mealPenaltyButton)
						mealPenaltyButton.hide();
				}
				if (timecardHeaderRecord.get('isWaiveMPFound') == 1) {
					me.showHideMPColumns(true);
				}
	
				if (!isCREW2Timecard) {
					me.showHideSAGColumns(false);
				}
				if (isTravelTimesFound == 1) {
					me.showHideTravelTimeColumns(true);
				} else {
					me.showHideTravelTimeColumns(false);
				}
	
				if (timecardHeaderRecord.get('sumToTotal') != "W") {
					if (trackingKeysButton) {
						trackingKeysButton.show();
					}
				} else {
					if (trackingKeysButton) {
						trackingKeysButton.hide();
					}
				}	
			} else {	
				me.hideSagColumns();
				if (isTravelTimesFound == 1) {
					me.showHideTravelTimeColumns(true);
				}
				var isCREWTimecard = timecardType == "CREW";
				if (timecardType == null || isCREWTimecard || timecardType == "C") {
					// This is the Commercial single column Travel in hours (not a time)
					// If any Travel found in Grid, then un-hide columns
					var unionId=timecardHeaderRecord.get('unionId');
					if (unionId != null && unionId.indexOf('DGA') >= 0) {
						if (hideDriveTimeButton) {
							hideDriveTimeButton.hide();
						}
						timecardHeaderRecord.set('isTravelHoursFound', 0);
					} else {
						if (timecardHeaderRecord.get('isHideDriveTime') == 1) {
							if (hideDriveTimeButton) {
								hideDriveTimeButton.hide();
							}
							timecardHeaderRecord.set('isTravelHoursFound', 0);
						} else {
							if (hideDriveTimeButton) {
								hideDriveTimeButton.show();
							}
							// me.showHideTravelColumns(null, false);
						}
					}
	
					if (timecardHeaderRecord.get('isTravelHoursFound') == 1) {
						if (me.lookupReference('driveTimeColumn').isHidden()) {
							// me.showHideTravelColumns(null, false);
							me.showHideTravelColumns(true);
						}
					}
					/*
					 * else { if (!me.lookupReference('driveTimeColumn').isHidden()) { //me.showHideTravelColumns(null, true); me.lookupReference('hideDriveTimeButton').toggle(false); //me.lookupReference('hideDriveTimeButton').setPressed(true); } }
					 */
					var unPaidTravelHoursFromColumn=me.lookupReference('unPaidTravelHoursFromColumn');
					var unPaidTravelHoursToColumn=me.lookupReference('unPaidTravelHoursToColumn');
					if (timecardHeaderRecord.get('isUnpaidTravelHoursFound') == 1) {
						if (unPaidTravelHoursFromColumn.isHidden() || unPaidTravelHoursToColumn.isHidden()) {
							me.showHideUnpaidTravelColumns(true);
							// me.showHideUnpaidTravelColumns(null, false);
						}
					} else {
						if (!unPaidTravelHoursFromColumn.isHidden() || !unPaidTravelHoursToColumn.isHidden()) {
							me.showHideUnpaidTravelColumns(false);
							// me.showHideUnpaidTravelColumns(null, true);
						}
					}
					var setDismissalColumn=me.lookupReference('setDismissalColumn');
					if (timecardHeaderRecord.get('isSetDismissalFound') == 1) {
						if (setDismissalColumn.isHidden()) {
							setDismissalColumn.setHidden(false);
						}
					} else {
						if (!setDismissalColumn.isHidden()) {
							setDismissalColumn.setHidden(true);
						}
					}
				} else {
					if (hideDriveTimeButton) {
						hideDriveTimeButton.hide();
					}
					var unpaidTravelButton = me.lookupReference('unpaidTravelButton');
					if (unpaidTravelButton) {
						unpaidTravelButton.hide();
					}
				}
				if (trackingKeysButton) {
					trackingKeysButton.enable();
				}
			}
	
			/*
			 * //If any Holidays found in Grid, then un-hide columns if (timecardHeaderRecord.get('isHolidayFound') == 1) { if (me.lookupReference('holidayColumn').isHidden()) { me.lookupReference('holidayColumn').setHidden(false); } } else { if
			 * (!me.lookupReference('holidayColumn').isHidden()) { me.lookupReference('holidayColumn').setHidden(true); } }
			 */
	
			// Never show Work Status for Venues
			var isVenue=Helper.isVenue(Helper.getClientType(), timecardType);
			var workStatusColumn=me.lookupReference('workStatusColumn');
			if (isVenue) {
				if (!workStatusColumn.isHidden()) {
					me.showHideStatusColumns(false);
				}
			} else {
				// If any Work Status details found in Grid, then un-hide columns
				if (timecardHeaderRecord.get('isWorkStatusFound') == 1) {
					if (workStatusColumn.isHidden()) {
						me.showHideStatusColumns(true);
					}
				}
				/*
				 * else { if (!me.lookupReference('workStatusColumn').isHidden()) { me.lookupReference('workStatusButton').setPressed(true); } }
				 */
			}
			// If any Prod details found in Grid, then un-hide columns (for Internal Users)
			if (timecardHeaderRecord.get('isOnProductionFound') == 1 && Helper.isInternalUser()) {
				if (me.lookupReference('onProductionColumn').isHidden()) {
					me.showHideOnProdColumns(true);
				}			
			}
	
			// Never show Work Zone for Venues
			var workZoneColumn=me.lookupReference('workZoneColumn');
			if (isVenue) {
				if (!workZoneColumn.isHidden()) {
					me.showHideWorkZoneColumns(false);
				}
			} else {
				// If any Work Zone (Locale) details found in Grid, then un-hide columns
				if (timecardHeaderRecord.get('isWorkZoneFound') == 1) {
					if (workZoneColumn.isHidden()) {
						me.showHideWorkZoneColumns(true);
					}
				}
				/*
				 * else { if (!me.lookupReference('workZoneColumn').isHidden()) { me.lookupReference('workZoneButton').setPressed(true); } }
				 */
			}
	
			// Never show NDB Details for Venues
			var ndbColumn=me.lookupReference('ndbColumn');
			if (isVenue) {
				if (!ndbColumn.isHidden()) {
					me.showHideNDBColumns(false);
				}
			} else {
				// If any NDB details found in Grid, then un-hide columns
				if (timecardHeaderRecord.get('isNdbFound') == 1) {
					if (ndbColumn.isHidden()) {
						me.showHideNDBColumns(true);
					}
				} else {
					if (Helper.getClientType() != "COMMERCIAL" && !ndbColumn.isHidden()) {
						me.showHideNDBColumns(false);
					}
				}
			}
	
			// If any Meal 2 details found in Grid, then un-hide columns
			var meal2TimeOutColumn=me.lookupReference('meal2TimeOutColumn');
			var meal2TimeInColumn=me.lookupReference('meal2TimeInColumn');
			if (timecardHeaderRecord.get('isMeal2Found') == 1) {
				if (meal2TimeOutColumn.isHidden() || meal2TimeInColumn.isHidden()) {
					// me.showHideMeal2Columns(null, false);
					me.showHideMeal2Columns(true);
				}
			} else {
				if (!meal2TimeOutColumn.isHidden() || !meal2TimeInColumn.isHidden()) {
					// me.showHideMeal2Columns(null, true);
					me.showHideMeal2Columns(false);
				}
			}
	
			// If any Grace Meal details found in Grid, then un-hide columns
			// TODO: If we have to retain Grace columns based on the retail columns check box, update logic here.
			var meal1GraceColumn=me.lookupReference('meal1GraceColumn');
			var wrapGraceColumn=me.lookupReference('wrapGraceColumn');
			var meal2GraceColumn=me.lookupReference('meal2GraceColumn');
			if (timecardHeaderRecord.get('isGraceFound') == 1) {
				if (meal1GraceColumn.isHidden() || wrapGraceColumn.isHidden()) {
					meal1GraceColumn.setHidden(false);
					wrapGraceColumn.setHidden(false);
					if (!meal2GraceColumn.isHidden()) {
						me.showHideMeal2Columns(false);
						// me.showHideMeal2Columns(null, false);
					}
				}
			} else {
				if (!me.retainColumns && (!meal1GraceColumn.isHidden() || !wrapGraceColumn.isHidden())) {
					meal1GraceColumn.setHidden(true);
					wrapGraceColumn.setHidden(true);
					if (!meal2GraceColumn.isHidden()) {
						me.showHideMeal2Columns(false);
						// me.showHideMeal2Columns(null, true);
					}
				}
			}
	
			// check walking meal allow or not
			var isAllowWalkingMeals=timecardHeaderRecord.get('isAllowWalkingMeals');
			if (!isVenue) {
				var walkingButton = me.lookupReference('walkingButton');
				if (walkingButton) {
					walkingButton.setHidden(isAllowWalkingMeals !== 1);
				}				
			}
	
			// If any Walking Meal details found in Grid, then un-hide columns
			var meal2WalkingColumn=me.lookupReference('meal2WalkingColumn');
			var walkingMeal1Column=me.lookupReference('walkingMeal1Column');
			if (timecardHeaderRecord.get('isWalkingFound') == 1) {
				if (isCommercialClient) {
					if (meal2WalkingColumn.isHidden()) {
						meal2WalkingColumn.setHidden(false);
					}
				} else {
					if (walkingMeal1Column.isHidden()) {
						me.showHideMeal1WalkingColumn(true);
						if (!meal2TimeOutColumn.isHidden() || !meal2TimeInColumn.isHidden()) {
							meal2WalkingColumn.setHidden(true);
						}
					}
				}
	
			} else {
				if (isAllowWalkingMeals != 1 && (!walkingMeal1Column.isHidden() || !meal2WalkingColumn.isHidden())) {
					me.showHideMeal1WalkingColumn(false);
					if (!meal2TimeOutColumn.isHidden() || !meal2TimeInColumn.isHidden()) {
						meal2WalkingColumn.setHidden(true);
					}
				}
			}
	
			// If Option To Waive MP is set on, then un-hide columns
			var waiveMp1Column=me.lookupReference('waiveMp1Column');
			var waiveMp2Column=me.lookupReference('waiveMp2Column');
			if (timecardHeaderRecord.get('isOptionToWaiveMp') == 1) {
				if (waiveMp1Column.isHidden() || waiveMp2Column.isHidden()) {
					me.showHideMPColumns(true);	
				}
			} else {
				if (timecardHeaderRecord.get('isWaiveMPFound') == 1) {
					if (waiveMp1Column.isHidden() || waiveMp2Column.isHidden()) {
						waiveMp1Column.setHidden(false);
					}
				} else {
					if (!waiveMp1Column.isHidden() || !waiveMp2Column.isHidden()) {
						if (me.requestType != 'CopyTimesNewEmployee') {
							me.showHideMPColumns(false);
						}
					}
				}
			}
	
			/*
			 * //If any Waive NP details found in Grid, then un-hide columns if (timecardHeaderRecord.get('isWaiveNPFound') == 1) { if (me.lookupReference('waiveNPColumn').isHidden()) { me.lookupReference('waiveNPColumn').setHidden(false); } } else { if
			 * (!me.lookupReference('waiveNPColumn').isHidden()) { me.lookupReference('waiveNPColumn').setHidden(true); } }
			 * 
			 * //If any 150 Waived found in Grid, then un-hide columns if (timecardHeaderRecord.get('isWaive150Found') == 1) { if (me.lookupReference('waive150Column').isHidden()) { me.lookupReference('waive150Column').setHidden(false); } } else { if
			 * (!me.lookupReference('waive150Column').isHidden()) { me.lookupReference('waive150Column').setHidden(true); } }
			 */
	
			// If any Force Calls found in Grid, then un-hide columns
			var forceHoursColumn=me.lookupReference('forceHoursColumn');
			var forceColumn=me.lookupReference('forceColumn');
			if (timecardHeaderRecord.get('isForceHoursFound') == 1) {
				if (forceHoursColumn.isHidden()) {
					forceHoursColumn.setHidden(false);
				}
				if (!forceColumn.isHidden()) {
					forceColumn.setHidden(true);
				}
			} else {
				if (!forceHoursColumn.isHidden()) {
					forceHoursColumn.setHidden(true);
				}
				if (timecardHeaderRecord.get('isForceFound') == 1) {
					if (forceColumn.isHidden()) {
						forceColumn.setHidden(false);
					}
				} else {
					if (!forceColumn.isHidden()) {
						forceColumn.setHidden(true);
					}
				}
			}
	
			if (trackingKeysButton && trackingKeysButton.isHidden()) {
				// Don't show Tracking Keys in Grid
				me.showHideTrackingKeysColumns(false);
			} else {
				if (timecardHeaderRecord.get('isTrackingKeyFound') == 1) {
					me.showHideTrackingKeysColumns(true);				
				}
			}
			var scaleRateColumn=me.lookupReference('scaleRateColumn');
			var scaleOTRateColumn=me.lookupReference('scaleOTRateColumn');
			var jobTitleColumn=me.lookupReference('jobTitleColumn');
			var negotiateRateColumn=me.lookupReference('negotiateRateColumn');
			var guaranteeHoursColumn=me.lookupReference('guaranteeHoursColumn');
			if (isVenue) {
				// Helper.getCurrentClientData().isUseShowMaint
				// add code here to show/hide tracking keys
				var venueHighHoursColumn=me.lookupReference('venueHighHoursColumn');
				var isVenueHighTime=timecardHeaderRecord.get('isVenueHighTime');
				if (isVenueHighTime == 0) {
					if (!venueHighHoursColumn.isHidden()) {
						venueHighHoursColumn.setHidden(true);
					}
				}
				var venueConstructHoursColumn=me.lookupReference('venueConstructHoursColumn');
				var isVenueConstructTime=timecardHeaderRecord.get('isVenueConstructTime');
				if (isVenueConstructTime == 0) {
					if (!venueConstructHoursColumn.isHidden()) {
						venueConstructHoursColumn.setHidden(true);
					}
				}
				var venueRiggingHoursColumn=me.lookupReference('venueRiggingHoursColumn');
				var isVenueRiggingTime=timecardHeaderRecord.get('isVenueRiggingTime');
				if (isVenueRiggingTime == 0) {
					if (!venueRiggingHoursColumn.isHidden()) {
						venueRiggingHoursColumn.setHidden(true);
					}
				}
	
				if (Helper.getClientType() == "VENUE") {
					if (isVenueHighTime == 1) {
						if (venueHighHoursColumn.isHidden()) {
							venueHighHoursColumn.setHidden(false);
						}
					} else {
						if (!venueHighHoursColumn.isHidden()) {
							venueHighHoursColumn.setHidden(true);
						}
					}
					if (isVenueConstructTime == 1) {
						if (venueConstructHoursColumn.isHidden()) {
							venueConstructHoursColumn.setHidden(false);
						}
					} else {
						if (!venueConstructHoursColumn.isHidden()) {
							venueConstructHoursColumn.setHidden(true);
						}
					}
					if (isVenueRiggingTime == 1) {
						if (venueRiggingHoursColumn.isHidden()) {
							venueRiggingHoursColumn.setHidden(false);
						}
					} else {
						if (!venueRiggingHoursColumn.isHidden()) {
							venueRiggingHoursColumn.setHidden(true);
						}
					}
				}
	
				var venueHighMaintenanceColumn=me.lookupReference('venueHighMaintenanceColumn');
				var venueConstructMaintenanceColumn=me.lookupReference('venueConstructMaintenanceColumn');
				var venueRiggingMaintenanceColumn=me.lookupReference('venueRiggingMaintenanceColumn');
				var venueBaseMaintenance100Column=me.lookupReference('venueBaseMaintenance100Column');
				var venueBaseMaintenance150Column=me.lookupReference('venueBaseMaintenance150Column');
				var venueBaseMaintenance200Column=me.lookupReference('venueBaseMaintenance200Column');
				if (timecardHeaderRecord.get('isMaintFound') == 1) {
					if (isVenueHighTime == 1 && venueHighMaintenanceColumn.isHidden()) {
						venueHighMaintenanceColumn.setHidden(false);
					}
					if (isVenueConstructTime == 1 && venueConstructMaintenanceColumn.isHidden()) {
						venueConstructMaintenanceColumn.setHidden(false);
					}
					if (isVenueRiggingTime == 1 && venueRiggingMaintenanceColumn.isHidden()) {
						venueRiggingMaintenanceColumn.setHidden(false);
					}
					if (venueBaseMaintenance100Column.isHidden() && venueBaseMaintenance150Column.isHidden() && venueBaseMaintenance200Column.isHidden()) {
						me.showHideVenueMaintCols(null, false);
					}
	
				} else {
					if (isVenueHighTime == 0 && !venueHighMaintenanceColumn.isHidden()) {
						venueHighMaintenanceColumn.setHidden(true);
					}
					if (isVenueConstructTime == 0 && !venueConstructMaintenanceColumn.isHidden()) {
						venueConstructMaintenanceColumn.setHidden(true);
					}
					if (isVenueRiggingTime == 0 && !venueRiggingMaintenanceColumn.isHidden()) {
						venueRiggingMaintenanceColumn.setHidden(true);
					}
					if (!venueBaseMaintenance100Column.isHidden() && !venueBaseMaintenance150Column.isHidden() && !venueBaseMaintenance200Column.isHidden()) {
						me.showHideVenueMaintCols(null, true);
					}
				}
	
				// check loading found or not
				var venueLoading100Column=me.lookupReference('venueLoading100Column');
				var venueLoading150Column=me.lookupReference('venueLoading150Column');
				var venueLoading200Column=me.lookupReference('venueLoading200Column');
				if (timecardHeaderRecord.get('isLoadingFound') == 1) {
					if (venueLoading100Column.isHidden() && venueLoading150Column.isHidden() && venueLoading200Column.isHidden()) {
						me.showHideVenueLoadingColumns(true);
						// me.showHideVenueLoadingColumns(null, false);
					}
				} else {
					if (!venueLoading100Column.isHidden() && !venueLoading150Column.isHidden() && !venueLoading200Column.isHidden()) {
						me.showHideVenueLoadingColumns(false);
						// me.showHideVenueLoadingColumns(null, true);
					}
				}
	
				// check day split found or not
				var job100Column=me.lookupReference('job100Column');
				var job150Column=me.lookupReference('job150Column');
				var job200Column=me.lookupReference('job200Column');
				if (timecardHeaderRecord.get('isDaySplitFound') == 1) {
					if (job100Column.isHidden() && job150Column.isHidden() && job200Column.isHidden()) {
	
						me.showHideDaySplitColumns(true);
						// me.showHideDaySplitColumns(null, true);
					}
					if (scaleRateColumn.isHidden() && jobTitleColumn.isHidden() && negotiateRateColumn.isHidden() && guaranteeHoursColumn.isHidden()) {
	
						me.showHideOccupationColumns(true);
						// me.showHideOccupationColumns(null, true);
					}
	
				} else {
					if (!job100Column.isHidden() && !job150Column.isHidden() && !job200Column.isHidden()) {
						me.showHideDaySplitColumns(false);
						// me.showHideDaySplitColumns(null, true);
					}
				}
	
			}
	
			// If any Half Days found in Grid, then un-hide columns
			var halfDayColumn=me.lookupReference('halfDayColumn');
			if (timecardHeaderRecord.get('isHalfDayFound') == 1) {
				if (halfDayColumn.isHidden()) {
					// me.showHideHalfdayColumns(null, false);
					me.showHideHalfdayColumns(true);
				}
	
			} else {
				if (timecardHeaderRecord.get('isHalfDayAllowed') == 0 && !halfDayColumn.isHidden()) {
					// me.showHideHalfdayColumns(null, true);
					me.showHideHalfdayColumns(false);
				}
			}
	
			// If any Day overrides, then un-hide columns
			var consecutiveDayNumberColumn=me.lookupReference('consecutiveDayNumberColumn');
			var consecutiveColumn=me.lookupReference('consecutiveColumn');
			if (timecardHeaderRecord.get('isOverrideConsecutiveDay') == 1 || (timecardHeaderRecord.get('dayOverride') != null && timecardHeaderRecord.get('dayOverride') > 0)) {
				if (consecutiveDayNumberColumn.isHidden() && consecutiveColumn.isHidden()) {
					me.showHideConsecdayColumns(true);
					// me.showHideConsecdayColumns(null, true);
				}
	
			} else {
				if (!consecutiveDayNumberColumn.isHidden() && !consecutiveColumn.isHidden()) {
					me.showHideConsecdayColumns(false);
				}
			}
	
			// If any Location overrides, then un-hide columns
			var workLocationColumn=me.lookupReference('workLocationColumn');			
			if (timecardHeaderRecord.get('isLocationFound') == 1) {
				if (workLocationColumn.isHidden()) {
					// me.showHideLocationColumns(null, true);
					me.showHideLocationColumns(true);
				}
	
			} else {
				if (!workLocationColumn.isHidden()) {
					// me.showHideLocationColumns(null, false);
					me.showHideLocationColumns(false);
				}
			}
	
			// If any Occupation overrides, then un-hide columns
			if (timecardHeaderRecord.get('isOccFound') == 1) {
				if (scaleRateColumn.isHidden() && jobTitleColumn.isHidden() && negotiateRateColumn.isHidden() && guaranteeHoursColumn.isHidden()) {
					// me.showHideOccupationColumns(null, true);
					me.showHideOccupationColumns(true);
				} else if (scaleOTRateColumn.isHidden() && !jobTitleColumn.isHidden()) {
					me.showHideOccupationColumns(true);
				}
	
			} else {
				if (scaleRateColumn.isHidden() && !jobTitleColumn.isHidden() && !negotiateRateColumn.isHidden() && !guaranteeHoursColumn.isHidden()) {
					// me.showHideOccupationColumns(null, false);
					me.showHideOccupationColumns(false);
				}
			}
	
			if (Helper.isCommercialClient()) {
				if (hideDriveTimeButton && timecardHeaderRecord.get('isHideDriveTime') == 1) {
					hideDriveTimeButton.hide();
				} else {
					if (hideDriveTimeButton) {
						hideDriveTimeButton.show();
					}
				}
			}

			// hide client production job number button/column
			me.showHideClientProdJobNumColumns(false);
			// me.lookupReference('cpjnButton').toggle(false);//.setPressed(false);
			// Enf of Day Grid buttons
		}
		if (me.requestType == 'NewTimesSameEmployee') {
			me.timecardHeaderId = null;
			me.lookupReference('timecardHeaderId').setValue(null);
			me.lookupReference('textIdReference').setValue(null);
			// Increment Start Date by 1 Week
			me.lookupReference('startofWeekField').getRawValue();
			
			if (me.crewTimecardData) {
				me.crewTimecardData.timecardHeaderId = null;
			}
			// Increment Start Date by 1 Week
			var followingStartDate = me.getFollowingStartDate();
			if (Ext.isDate(followingStartDate)) {
				var startOfWeekField = me.lookupReference('startofWeekField');
				startOfWeekField.setValue(followingStartDate);
				me.setGridDates(startOfWeekField);
				me.clearGrid();
				me.lookupReference('notesField').setValue('');
				me.lookupReference('estimatedGrossField').setValue('0.00');
				me.lookupReference('employeeGrossField').setValue('0.00');
				me.lookupReference('computedByInfoLbl').setValue('');
				me.lookupReference('createdByInfoLbl').setValue('');
				me.lookupReference('createdTabSeperator').hide();
			}
		}
	},

	hideSagColumns : function() {
		var me = this;
		if (me.lookupReference('makeUpButton'))
			me.lookupReference('makeUpButton').hide();
		if (me.lookupReference('sagCheckBoxButton'))
			me.lookupReference('sagCheckBoxButton').hide();
	},

	showHideSAGColumns : function(isHide) {
		var me = this;
		me.lookupReference('travelFromLeaveColumn').setHidden(isHide);
		me.lookupReference('travelFromArriveColumn').setHidden(isHide);
		var sagMakeUpWardFromInColumn=me.lookupReference('sagMakeUpWardFromInColumn');
		var sagMakeUpWardFromOutColumn=me.lookupReference('sagMakeUpWardFromOutColumn');
		var sagMakeUpWardToInColumn=me.lookupReference('sagMakeUpWardToInColumn');
		var sagMakeUpWardToOutColumn=me.lookupReference('sagMakeUpWardToOutColumn');
		if (Helper.getTimecardType() == "CREW2" || Helper.getTimecardType() == "C2") {
			sagMakeUpWardFromInColumn.setHidden(true);
			sagMakeUpWardFromOutColumn.setHidden(true);
			sagMakeUpWardToInColumn.setHidden(true);
			sagMakeUpWardToOutColumn.setHidden(true);
		} else {
			sagMakeUpWardFromInColumn.setHidden(isHide);
			sagMakeUpWardFromOutColumn.setHidden(isHide);
			sagMakeUpWardToInColumn.setHidden(isHide);
			sagMakeUpWardToOutColumn.setHidden(isHide);
		}
		me.lookupReference('travelToLeaveColumn').setHidden(isHide);
		me.lookupReference('travelToArriveColumn').setHidden(isHide);

		me.lookupReference('bumpColumn').setHidden(true);
		me.lookupReference('allowanceColumn').setHidden(true);

		me.lookupReference('sagStuntAdjustmentColumn').setHidden(isHide);
		me.lookupReference('otherAdjustmentColumn').setHidden(true);

	},

	setPayLineInfoForCommercial : function(timecardHeaderRecord) {
		var me = this;
		try {
			if (timecardHeaderRecord.get('timecardHeaderId') <= 0) {
				return;
			}
			var unionRecord = me.lookupReference('unionLocalCombo').getSelectedRecord();
			if (timecardHeaderRecord.get('negotiationRate') > 0) {
				timecardHeaderRecord.set('isPayPremiumOt', me.crewTimecardData.isPayPremiumOt);
				timecardHeaderRecord.set('payPremiumOTBasedOn', me.crewTimecardData.payPremiumOTBasedOn);				
				me.lookupReference('negotiatedRateField').setValue(me.crewTimecardData.negotiationRate);
				if (me.getFloatValue(me.crewTimecardData.guaranteeHours) > 0) {
					me.lookupReference('guaranteedHoursField').setValue(me.crewTimecardData.guaranteeHours);
				} else {
					me.lookupReference('guaranteedHoursField').setValue(0.00);
				}
				if (timecardHeaderRecord.get('rateUnit') == "W") {
					me.lookupReference('rateUnitCombo').setValue("W");
				} else {
					if (timecardHeaderRecord.get('rateUnit') == "D") {
						me.lookupReference('rateUnitCombo').setValue("D");
					} else {
						me.lookupReference('rateUnitCombo').setValue("H");
					}
				}
			// For adjustment batch, there can be a case where negotiation rate will be negative.
			} else if (timecardHeaderRecord.get('batchType') !== "Adjustment") {
				me.lookupReference('negotiatedRateField').reset();
				me.lookupReference('rateUnitCombo').reset();
				me.lookupReference('guaranteedHoursField').reset();
				me.lookupReference('hourlyRateField').reset();
				me.lookupReference('guaranteedDaysField').reset();
				me.lookupReference('scaleOTRateField').reset();
			}

			// Now set Visibility
			if (timecardHeaderRecord.get('isUnlockCommOccPayRates') != 1 && unionRecord != undefined && unionRecord.get('isNonUnion') != 1
			// && unionRecord.
			&& timecardHeaderRecord.get('negotiatedRate') > 0) {
				me.lookupReference('negotiatedRateField').setReadOnly(true);
				// showing display field for neg rate
				me.lookupReference('negotiatedRateField').hide();
				me.lookupReference('negotiatedRateDspField').show();
				me.lookupReference('negotiatedRateDspField').setValue(me.lookupReference('negotiatedRateField').getValue());
				if (unionRecord.get('isNonUnion') == 1) {
					me.showHideNonUnionField();
				} else {
					me.lookupReference('guaranteedDaysField').hide();
					if (timecardHeaderRecord.get('rateUnit') == "W") {
						/* me.lookupReference('guaranteedDaysField').show(); */
						me.lookupReference('guaranteedDaysField').hide();
						me.lookupReference('guaranteedDaysField').setReadOnly(true);// .hide();
						me.lookupReference('guaranteedDaysDspField').show();
						me.lookupReference('guaranteedDaysDspField').setValue(me.lookupReference('guaranteedDaysField').getValue());
						/* me.lookupReference('hourlyRateField').show(); */
						me.lookupReference('hourlyRateField').hide();
						me.lookupReference('hourlyRateField').setReadOnly(true);// .hide();
						me.lookupReference('hourlyRateDspField').show();
						me.lookupReference('hourlyRateDspField').setValue(me.lookupReference('hourlyRateField').getValue());
					}
					// showing Display field for rate unit
					/* me.lookupReference('rateUnitCombo').show(); */
					me.lookupReference('rateUnitCombo').hide();
					me.lookupReference('rateUnitCombo').setReadOnly(true);// .hide();
					me.lookupReference('rateUnitComboDspField').show();
					me.lookupReference('rateUnitComboDspField').setValue(me.lookupReference('rateUnitCombo').getRawValue());
					// showing Display field for gty hours
					/* me.lookupReference('guaranteedHoursField').show(); */
					me.lookupReference('guaranteedHoursField').hide();
					me.lookupReference('guaranteedHoursField').setReadOnly(true);// .hide();
					me.lookupReference('guaranteedHoursDspField').show();
					me.lookupReference('guaranteedHoursDspField').setValue(me.lookupReference('guaranteedHoursField').getValue());
					/* me.lookupReference('hourlyRateField').show(); */
					me.lookupReference('hourlyRateField').hide();
					me.lookupReference('hourlyRateField').setReadOnly(true);// .hide();
					me.lookupReference('hourlyRateDspField').show();
					me.lookupReference('hourlyRateDspField').setValue(me.lookupReference('hourlyRateField').getValue());
					if (timecardHeaderRecord.get('isScaleOT') == 1) {
						me.lookupReference('scaleOTRateField').show();
						me.hideOtPrem();
					} else {
						me.lookupReference('scaleOTRateField').hide();
						if ((timecardHeaderRecord.get('isIgnorePremiumOT') != 1 && !Helper.isClientUser()) && timecardHeaderRecord.get('rateUnit') == "D") {
							me.showOtPremReadOnly();
						} else {
							me.hideOtPrem();
						}
					}
				}
			} else {
				me.lookupReference('negotiatedRateField').show();
				if (unionRecord != null && unionRecord.get('isNonUnion') == 1) {
					me.showHideNonUnionField();
				} else {
					me.lookupReference('rateUnitCombo').show();
					me.lookupReference('guaranteedHoursField').show();
					me.lookupReference('hourlyRateField').hide();
					if (timecardHeaderRecord.get('rateUnit') == "W") {
						me.lookupReference('guaranteedDaysField').show();
					} else {
						me.lookupReference('guaranteedDaysField').hide();
					}

					if (timecardHeaderRecord.get('isScaleOT') == 1) {
						me.lookupReference('scaleOTRateField').show();
						me.hideOtPrem();
					} else {
						me.lookupReference('scaleOTRateField').hide();
						if (timecardHeaderRecord.get('timecardHeaderId') == null || timecardHeaderRecord.get('timecardHeaderId') < 0) {
							// Reset to Batch Default for new TCs without prior payments for this employee
							timecardHeaderRecord.set('isPayPremiumOt', timecardHeaderRecord.get('isAllowPremiumOT'));
						}
						if (timecardHeaderRecord.get('rateUnit') == "D" || timecardHeaderRecord.get('rateUnit') == "H") {
							me.checkAndHideOrShowOtPrem(unionRecord);
						} else {
							me.hideOtPrem();
						}
					}

				}
			}
		} catch (e) {
			Ext.log.error(me.$className + ': Unhandled Exception: ', e.description || e.message);
			throw e;
		}
	},

	showHideNonUnionField : function() {
		var me = this;
		me.lookupReference('guaranteedDaysField').hide();
		me.lookupReference('hourlyRateField').hide();
		me.lookupReference('guaranteedHoursField').hide();
		me.lookupReference('guaranteedHoursDspField').hide();
		me.lookupReference('rateUnitCombo').setValue('H');
		me.lookupReference('rateUnitCombo').setReadOnly(true);
		// showing Display field for rate unit
		me.lookupReference('rateUnitCombo').hide();
		me.lookupReference('rateUnitComboDspField').show();
		me.lookupReference('rateUnitComboDspField').setValue(me.lookupReference('rateUnitCombo').getRawValue());
		me.lookupReference('scaleOTRateField').hide();
		me.hideOtPrem();
	},

	/**
	 * Show ot prem read only.
	 */
	showOtPremReadOnly : function() {
		var me = this;
		me.lookupReference('payPremiumOTCheckBox').setReadOnly(true);
		if (me.crewTimecardData.isPayPremiumOt == 1) {
			me.lookupReference('payPremiumOTCheckBox').setValue(1);
		} else {
			me.hideOtPrem();
		}
	},

	showHideHolidayCols : function(timecardHeaderRecord) {
		var me = this;
		var holidayFound = false;
		var timecardDayList = timecardHeaderRecord.get('timecardDayList');
		for (var i = 0; i < timecardDayList.length; i++ ) {
			if (timecardDayList[i].isContractUnionHoliday == 1) {
				holidayFound = true;
				break;
			}
		}
		// If any Holidays found in Grid, then un-hide columns
		if (holidayFound) {
			me.lookupReference('holidayColumn').show();
			/* me.lookupReference('holidayColumn').disable(); */
			return true;
		} else {
			me.lookupReference('holidayColumn').hide();
		}
	},

	/*
	 * getDayOfWeek : function (index) { var dayNames = ["","Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]; return dayNames[index]; },
	 */

	isOpen : function() {
		var me = this, 
			batchInformation = Helper.getCurrentBatchData(), 
			batchType = batchInformation.batchType, 
			batchStatus = batchInformation.batchStatus, 
			batchType = batchInformation.batchType;
		if (me.crewTimecardData.isNegativeAdjustment == 0 
				&& batchType != "Reissue-Checks"
				&& (batchStatus.toLowerCase() == 'open' 
						|| (!Helper.isClientUser() 
								&& (batchStatus.toLowerCase() == 'submitted' || batchStatus.toLowerCase() == 'inreview' || batchStatus.toLowerCase() == 'completed-ing')))) {
			return true;
		}
		
		return false;
	},

	loadDependentCombo : function(crewTimecardData, request) {
		var me = this;
		try {
			if (crewTimecardData.locationId != null) {
				var unionLocalStore = me.getStore('unionLocalComboList');
				unionLocalStore.getProxy().setExtraParams({
					'clientId' : Helper.getClientId(),
					'projectId' : Helper.getProjectId(),
					'locationId' : crewTimecardData.locationId != null ? crewTimecardData.locationId : 0, // batch location id,
					'contractType' : Helper.getCurrentProjectData().contractType, // based upon batch,
					'isHRCSchedules' : 0
				});
				unionLocalStore.load(function(records, operation, success) {
					if (success) {
						if (records.length == 1 && Ext.isEmpty(crewTimecardData.unionId)) {
							crewTimecardData.unionId = records[0].get('unionId');
						}
						if (crewTimecardData.unionId != null) {
							// load work zones
							me.loadWorkZones(crewTimecardData.unionId);
							// load work status
							me.loadWorkStatus(crewTimecardData.unionId);

							// load hirelocation
							var hireLocationStore = me.getStore('hireLocationComboList');
							hireLocationStore.getProxy().setExtraParams({
								'clientId' : Helper.getClientId(),
								'projectId' : Helper.getProjectId(),
								'locationId' : crewTimecardData.locationId, // batch location id,
								'unionId' : crewTimecardData.unionId
							// get union id based upon
							});
							hireLocationStore.load(function(records, operation, success) {
								if (success) {
									// me.loadHeaderDetail(crewTimecardData);
									// this line is used to set the union id if union id is not there in unionlocalcombo
									var unionExists = unionLocalStore.findRecord('unionId', crewTimecardData.unionId);
									if (unionLocalStore.getCount() == 1 && unionExists != null) {
										var selectedRecord = unionLocalStore.getAt(0);
										crewTimecardData.unionId = selectedRecord.get('unionId');
									}

									var jobTitleStore = me.getStore('jobTitleComboList');
									// load grid job titles
									me.loadGridJobTitles(crewTimecardData.locationId, crewTimecardData.unionId, crewTimecardData.projectEmployeeId);
									
									jobTitleStore.getProxy().setExtraParams({
										'clientId' : Helper.getClientId(),
										'projectId' : Helper.getProjectId(),
										'locationId' : crewTimecardData.locationId, // batch location id,
										'contractType' : Helper.getCurrentProjectData().contractType, // based upon batch,
										'unionId' : crewTimecardData.unionId,// get union id based upon
										'isHRCSchedules' : 0
									});
									jobTitleStore.load(function(records, operation, success) {
										if (success) {
											// this line is used to set the Job title if schedule occupation is does not match
											var jobTitleExists = jobTitleStore.findRecord('occupationCode', crewTimecardData.occupationCode);
											if (jobTitleExists == null) {
												var jobTitleExists = jobTitleStore.findRecord('description', crewTimecardData.jobTitle);
												if (jobTitleExists != null) {
													crewTimecardData.occupationCode = jobTitleExists.get('occupationCode');
												} else {
													var jobTitleExists = jobTitleStore.findRecord('occupationCode', crewTimecardData.occupationCode);
													if (jobTitleExists != null) {
														crewTimecardData.occupationCode = jobTitleExists.get('occupationCode');
													}
												}
											}

											me.loadHeaderDetail(crewTimecardData, request);
											/*if (crewTimecardData.timecardHeaderId) {
												me.getUniqueContractId(Helper.getClientId(), Helper.getProjectId(), me.crewTimecardData.locationId, Helper.getCurrentProjectData().contractType,
													jobTitleExists.get('occupationCode'), unionExists.get('unionLocalId'));
											}*/
										}
									});
								}

							});

							/*
							 * // this line is used to set the union id if union id is not there in unionlocalcombo var unionExists = unionLocalStore.findRecord('unionId', crewTimecardData.unionId); if (unionLocalStore.getCount() == 1 && unionExists == null) { var selectedRecord =
							 * unionLocalStore.getAt(0); crewTimecardData.unionId = selectedRecord.get('unionId'); }
							 * 
							 * var jobTitleStore = me.getStore('jobTitleComboList'); jobTitleStore.getProxy().setExtraParams({ 'clientId' : Helper.getClientId(), 'projectId' : Helper.getProjectId(), 'locationId' : crewTimecardData.locationId, // batch location id, 'contractType' :
							 * Helper.getCurrentProjectData().contractType, // based upon batch, 'unionId' : crewTimecardData.unionId,// get union id based upon 'isHRCSchedules' : 0 }); jobTitleStore.load(function(records, operation, success) { if (success) { // this line is used to
							 * set the Job title if schedule occupation is does not match var jobTitleExists = jobTitleStore.findRecord('contractUnionScheduleOccupationId', crewTimecardData.contractUnionScheduleOccupationId); if (jobTitleExists == null) { var jobTitleExists =
							 * jobTitleStore.findRecord('description', crewTimecardData.jobTitle); if (jobTitleExists != null) { crewTimecardData.contractUnionScheduleOccupationId = jobTitleExists.get('contractUnionScheduleOccupationId'); } else { var jobTitleExists =
							 * jobTitleStore.findRecord('occupationCode', crewTimecardData.occupationCode); if (jobTitleExists != null) { crewTimecardData.contractUnionScheduleOccupationId = jobTitleExists.get('contractUnionScheduleOccupationId'); } } } if
							 * (crewTimecardData.hireLocationId != null) { var hireLocationStore = me.getStore('hireLocationComboList'); hireLocationStore.getProxy().setExtraParams({ 'clientId' : Helper.getClientId(), 'projectId' : Helper.getProjectId(), 'locationId' :
							 * crewTimecardData.locationId, // batch location id, 'unionId' : crewTimecardData.unionId// get union id based upon }); hireLocationStore.load(function(records, operation, success) { if (success) { me.loadHeaderDetail(crewTimecardData); }
							 * 
							 * }); } else { me.loadHeaderDetail(crewTimecardData); } } });
							 */

						} else {
							me.loadHeaderDetail(crewTimecardData, request);
						}
					}
				});
			} else {
				me.loadHeaderDetail(crewTimecardData, request);
			}
		} catch (e) {
			Ext.log.error(me.$className + ': Unhandled Exception: ', e.description || e.message);
			throw e;
		}

	},

	onWorkLocationSelect : function(combo, record) {
		var me = this;
		// load union locals
		me.loadUnionLocals(record.get('locationId'));
	},
	onUnionLocalSelect : function(combo, record) {
		var me = this;
		var hideDriveTimeButton = me.lookupReference('hideDriveTimeButton');
		var unpaidTravelButton = me.lookupReference('unpaidTravelButton');
		try {
			if (record.get('unionLocalId') > 0) {
				if (record.get('unionId') == "NON") {
					me.lookupReference('sickVacationButton').show();
				} else {
					me.lookupReference('sickVacationButton').hide();
					// hide the sick/vacation column and sick/vacation hours column
					me.lookupReference('sickOrVacationColumn').hide();
					me.lookupReference('sickOrVacationHoursColumn').hide();
				}

				if (record.get('isAllowOtPremium') == 1) {
					if (me.crewTimecardData != null && me.crewTimecardData.isUnlockCommOccPayRates != 0 && me.crewTimecardData.unionId == record.get('unionId')
							&& me.crewTimecardData.occupationId == (me.lookupReference('jobTitleCombo').getSelectedRecord() != undefined ? me.lookupReference('jobTitleCombo').getSelectedRecord().get('occupationCode') : '') && me.getFloatValue(me.crewTimecardData.negotiatedRate) > 0) {
						me.showOtPremReadOnly();
					} else {
						me.checkAndHideOrShowOtPrem(record);
					}
				} else {
					me.checkAndHideOrShowOtPrem(record);
				}
				if (Helper.isCommercialClient()) {
					var occupation = me.lookupReference('jobTitleCombo').getSelectedRecord();
					if (occupation) {
						if (hideDriveTimeButton && occupation.get('isHideDriveTime') == 1) {
							hideDriveTimeButton.hide();
						} else {
							if (hideDriveTimeButton) {
								hideDriveTimeButton.show();
							}
						}
					}
					me.lookupReference('scaleOTRateField').setValue();
					me.lookupReference('scaleOTRateField').hide();
				}
				if (record.get('isHideUnpaidTravel') == 1) {
					if (unpaidTravelButton) {
						unpaidTravelButton.hide();
					}
					me.lookupReference('unPaidTravelHoursFromColumn').setHidden(true);
					me.lookupReference('unPaidTravelHoursToColumn').setHidden(true);
				} else if(unpaidTravelButton != null){
					unpaidTravelButton.show();
				}
				me.isUnionAndMpApproved(record.get('unionLocalId'));
				var inheritStore = me.getStore('inheritMpApprovedStatus');
				var rec = inheritStore && inheritStore.first();
				if (!rec) {
					return;
				}

				var batchInherited = rec.get('batchIs111MpApproved');
				var grid = me.lookupReference('crewTimecardGrid');

				var defaultValueSet = 0;
				if (batchInherited == 1) {
					defaultValueSet = 1;
				}

				var store = grid.getStore();
				store.each(function (rec) {
					rec.set({
						is111MpApproved: defaultValueSet
					});
				});
			}

			me.checkAndSetRateUnits();
			/*
			 * if (me.crewTimecardData.timecardHeaderId < 1) { me.crewTimecardData.isRequiredHireLocation = 1; } else { if (me.crewTimecardData.isRequiredHireLocation != 1) { me.loadHirelocations(me.crewTimecardData.locationId, me.crewTimecardData.unionId); } }
			 */
			
			// load job titles
			var workLocationCombo = me.lookupReference('workLocationCombo').getSelectedRecord();
			if (workLocationCombo) {
				me.loadJobTitles(workLocationCombo.get('locationId'), me.lookupReference('unionLocalCombo').getRawValue());
				me.loadGridJobTitles(workLocationCombo.get('locationId'), me.lookupReference('unionLocalCombo').getRawValue(), me.lookupReference('projectEmployeeField').getValue());
				// load hirelocation
				me.loadHirelocations(workLocationCombo.get('locationId'), me.lookupReference('unionLocalCombo').getRawValue());
				// load work zone combo
				me.loadWorkZones(me.lookupReference('unionLocalCombo').getRawValue());
				// load work status combo
				me.loadWorkStatus(me.lookupReference('unionLocalCombo').getRawValue());
				// load job title and hirelocation for saved timecard
				if (me.crewTimecardData.unionId == record.get('unionId')) {
					var jobTitleStore = me.getStore('jobTitleComboList');
					var jobTitleExists = jobTitleStore.findRecord('occupationCode', me.crewTimecardData.occupationCode);
					if (jobTitleExists == null) {
						var jobTitleExists = jobTitleStore.findRecord('description', me.crewTimecardData.jobTitle);
						if (jobTitleExists == null) {
							me.lookupReference('jobTitleCombo').setValue(me.crewTimecardData.occupationCode);
						}
					}
					me.lookupReference('hireLocationCombo').setValue(me.crewTimecardData.hireLocationId);
				}
				/*else {
					me.showHideMPApprovedColumns(false, true);
				}*/
			}


		} catch (e) {
			Ext.log.error(me.$className + ': Unhandled Exception: ', e.description || e.message);
			throw e;
		}
	},

	checkAndSetRateUnits : function() {
		var me = this;
		try {
			var unionRecord = me.lookupReference('unionLocalCombo').getSelectedRecord();
			var halfdayButton = me.lookupReference('halfdayButton'); 
			if (me.crewTimecardData != null && me.crewTimecardData.clientType == "COMMERCIAL") {
				if (unionRecord != null && unionRecord.get('isNonUnion') == 1) {
					if (halfdayButton) {
						halfdayButton.hide();
					}
					if (me.lookupReference('rateUnitCombo').getValue() == "H") {
						me.getStore('rateUnitComboList').filter('rateUnit', 'H');
					}
					if (me.lookupReference('rateUnitCombo').getValue() != "H") {
						me.lookupReference('negotiatedRateField').show();
					}
					me.lookupReference('rateUnitCombo').setValue('H');
					me.lookupReference('rateUnitCombo').setReadOnly(true);// .hide();
					me.lookupReference('rateUnitCombo').hide();
					me.lookupReference('rateUnitComboDspField').show();
					me.lookupReference('rateUnitComboDspField').setValue(me.lookupReference('rateUnitCombo').getRawValue());
					me.lookupReference('guaranteedHoursField').setValue('0.00');
					me.lookupReference('guaranteedHoursField').hide();
					me.lookupReference('guaranteedHoursDspField').hide();
					me.lookupReference('guaranteedHoursDspField').setValue('0.00');
					me.hideOtPrem();

				} else {
					if (halfdayButton) {
						halfdayButton.show();
					}
				}
			}
		} catch (e) {
			Ext.log.error(me.$className + ': Unhandled Exception: ', e.description || e.message);
			throw e;
		}
	},

	/**
	 * Show ot prem read only.
	 */
	showOtPremReadOnly : function() {
		var me = this;
		me.lookupReference('payPremiumOTCheckBox').setReadOnly(true);
		me.lookupReference('payPremiumOTCheckBox').disable();
		if (me.crewTimecardData.isPayPremiumOt == 1) {
			me.lookupReference('payPremiumOTCheckBox').show();
			me.lookupReference('payPremiumOTCheckBox').setValue(1);
		} else {
			me.hideOtPrem();
		}
	},
	/**
	 * Hide ot prem.
	 */
	hideOtPrem : function() {
		var me = this;
		me.lookupReference('payPremiumOTCheckBox').hide();
		me.lookupReference('payPremiumOTCheckBox').setValue(0);
	},
	/**
	 * Check and hide ot prem.
	 */
	checkAndHideOrShowOtPrem : function(record) {
		var me = this;
		try {
			if (me.crewTimecardData != null && me.crewTimecardData.clientType == "COMMERCIAL" && (!Helper.isClientUser() || (Helper.isClientUser() && Helper.getCurrentClientData().ignorePremiumOt == 2))) {
				if (me.lookupReference('unionLocalCombo').getSelectedRecord()) {
					if (me.lookupReference('unionLocalCombo').getSelectedRecord().get('isAllowOtPremium') == 1) {
						if (me.isUnlockCommOccPayRates != 0 && me.crewTimecardData.unionId == record.get('unionId')
								&& me.crewTimecardData.occupationId == (me.lookupReference('jobTitleCombo').getSelectedRecord() != undefined ? me.lookupReference('jobTitleCombo').getSelectedRecord().get('occupationCode') : '')
								&& me.getFloatValue(me.crewTimecardData.negotiatedRate) > 0) {
							me.showOtPremReadOnly();
						} else {
							me.lookupReference('payPremiumOTCheckBox').show();
							if (me.crewTimecardData.isForcePremOtBased10 == 1) {
								me.lookupReference('payPremiumOTCheckBox').setValue(1);
							} else if (me.crewTimecardData.isPayPremiumOt == 1) {
								me.lookupReference('payPremiumOTCheckBox').setValue(1);
							}
						}
					} else {
						me.hideOtPrem();
					}
				}
			} else {
				me.hideOtPrem();
			}
		} catch (e) {
			Ext.log.error(me.$className + ': Unhandled Exception: ', e.description || e.message);
			throw e;
		}
	},

	onJobTitleSelect : function(combo, record) {
		var me = this;
			if (me.crewTimecardData.jobTitle == record.get('jobTitle')) {
			me.lookupReference('negotiatedRateField').setValue(me.crewTimecardData.negotiationRate);
			me.lookupReference('rateUnitCombo').setValue(me.crewTimecardData.rateUnit);
			me.lookupReference('guaranteedHoursField').setValue(me.crewTimecardData.guaranteeHours);
			if (me.crewTimecardData.timecardHeaderId != null && me.crewTimecardData.timecardHeaderId > 0 && me.crewTimecardData.isScaleOT == 1) {
				me.lookupReference('scaleOTRateField').setValue(me.crewTimecardData.hourlyOTRate);
				me.lookupReference('scaleOTRateDspField').setValue(me.crewTimecardData.hourlyOTRate);
				me.lookupReference('scaleOTRateField').show();
			}
			me.lookupReference('negotiatedRateDspField').setValue(me.crewTimecardData.negotiationRate);
			me.lookupReference('rateUnitComboDspField').setValue(me.crewTimecardData.rateUnit);
			me.lookupReference('guaranteedHoursDspField').setValue(me.crewTimecardData.guaranteeHours);
		} else {
			if (me.crewTimecardData.clientType == "COMMERCIAL") {
				if(!(me.crewTimecardData.payrollSourceId == 10 && me.crewTimecardData.isCalcError == 1)){
					me.lookupReference('negotiatedRateField').setValue();
					me.lookupReference('rateUnitCombo').setValue();
					me.lookupReference('guaranteedHoursField').setValue();
					me.lookupReference('scaleOTRateField').setValue();
					me.lookupReference('scaleOTRateField').hide();
					me.lookupReference('negotiatedRateDspField').setValue();
					me.lookupReference('rateUnitComboDspField').setValue();
					me.lookupReference('guaranteedHoursDspField').setValue();
					me.lookupReference('scaleOTRateDspField').setValue();
				}
			}
		}		
		var hideDriveTimeButton = me.lookupReference('hideDriveTimeButton'); 
		if (Helper.isCommercialClient()) {
			if (hideDriveTimeButton && record.get('isHideDriveTime') == 1) {
				hideDriveTimeButton.hide();
			} else {
				if (hideDriveTimeButton) {
					hideDriveTimeButton.show();
				}
			}
		}
		var unionLocal = me.lookupReference('unionLocalCombo').getSelectedRecord();
		var unpaidTravelButton = me.lookupReference('unpaidTravelButton');
		if (unionLocal) {
			if (unionLocal.get('isHideUnpaidTravel') == 1 || record.get('isHideUnpaidTravel') == 1) {
				if (unpaidTravelButton) {
					unpaidTravelButton.hide();
				}
				me.lookupReference('unPaidTravelHoursFromColumn').setHidden(true);
				me.lookupReference('unPaidTravelHoursToColumn').setHidden(true);
			} else if(unpaidTravelButton != null){
				unpaidTravelButton.show();
			}
		}
		/*if (me.crewTimecardData.timecardHeaderId > 0) {
			me.isUnionAndMpApproved(unionLocal.get('unionLocalId'));
		}*/

		// me.getUniqueContractId(Helper.getClientId(), Helper.getProjectId(), me.crewTimecardData.locationId, Helper.getCurrentProjectData().contractType, record.get('occupationCode'), unionLocal.get('unionLocalId'));
		/*var inheritStore = me.getStore('inheritMpApprovedStatus');
		var rec = inheritStore && inheritStore.first();
		if (!rec) {
			return;
		}

		var batchInherited = rec.get('batchIs111MpApproved');
		var grid = me.lookupReference('crewTimecardGrid');

		var defaultValueSet = 0;
		if (batchInherited == 1) {
			defaultValueSet = 1;
		}

		var store = grid.getStore();
		store.each(function (rec) {
			rec.set({
				is111MpApproved: defaultValueSet
			});
		});*/
	},
	
	isRetainColumnsChecked : function() {
		var me = this;
			retainColumnCheckBox = me.lookupReference('retainColumnCheckBox');			
			
		me.retainColumns = retainColumnCheckBox && retainColumnCheckBox.getValue() ? true : false;
			
		return me.retainColumns;
	},
	
	onRetainColumnsCheck: function(field, newValue) {
		if (field) {
			var me = this;			
			me.retainColumns = newValue;			
		}
	},

	showHideHalfdayColumns : function(showHalfDay, skipRetainCheck) {
		var me = this,			
			halfDayColumn = me.lookupReference('halfDayColumn');			
		
		if (!skipRetainCheck && me.retainColumns) return;
		
		if (showHalfDay && !me.retainColumns) {
			halfDayColumn.setHidden(false);
		} else {
			if (halfDayColumn.isHidden()) {
				halfDayColumn.setHidden(false);
			} else {
				halfDayColumn.setHidden(true);
			}
		}
	},

	showHideMeal2Columns : function(showDed2ndMeal, skipRetainCheck) {
		var me = this;
		
		if (!skipRetainCheck && me.retainColumns) {
			return;
		}
		/*
		 * var me = this; me.lookupReference('meal2TimeOutColumn').setHidden(!pressed); me.lookupReference('meal2TimeInColumn').setHidden(!pressed); if (me.lookupReference('meal1GraceColumn').isHidden() && me.lookupReference('wrapGraceColumn').isHidden()) {
		 * me.lookupReference('meal2GraceColumn').setHidden(true); } else { me.lookupReference('meal2GraceColumn').setHidden(!pressed); } if (me.crewTimecardData.clientType != "COMMERCIAL" ) { if (me.crewTimecardData.isAllowWalkingMeals == 1) {
		 * me.lookupReference('meal2WalkingColumn').setHidden(false); } else { me.lookupReference('meal2WalkingColumn').setHidden(true); } }
		 */	
		
		var meal2TimeOutColumn=me.lookupReference('meal2TimeOutColumn');
		var meal2TimeInColumn=me.lookupReference('meal2TimeInColumn');
		var meal2GraceColumn=me.lookupReference('meal2GraceColumn');
		var meal1GraceColumn=me.lookupReference('meal1GraceColumn');
		var wrapGraceColumn=me.lookupReference('wrapGraceColumn');
		if (showDed2ndMeal) {
			meal2TimeOutColumn.setHidden(false);
			meal2TimeInColumn.setHidden(false);
			if (meal1GraceColumn.isHidden() && wrapGraceColumn.isHidden()) {
				meal2GraceColumn.setHidden(true);
			} else {
				meal2GraceColumn.setHidden(false);
			}
		} else {
			if (meal2TimeOutColumn.isHidden() || meal2TimeInColumn.isHidden()) {
				meal2TimeOutColumn.setHidden(false);
				meal2TimeInColumn.setHidden(false);
				if (meal1GraceColumn.isHidden() && wrapGraceColumn.isHidden()) {
					meal2GraceColumn.setHidden(true);
				} else {
					meal2GraceColumn.setHidden(false);
				}
			} else {
				meal2TimeOutColumn.setHidden(true);
				meal2TimeInColumn.setHidden(true);
				if (meal1GraceColumn.isHidden() && wrapGraceColumn.isHidden()) {
					meal2GraceColumn.setHidden(true);
				} else {
					meal2GraceColumn.setHidden(true);
				}
			}
		}
	},

	showHideTravelColumns : function(showTravel, skipRetainCheck) {
		var me = this;
		
		if (!skipRetainCheck && me.retainColumns) {
			return;
		}
		var driveTimeColumn=me.lookupReference('driveTimeColumn');
		if (showTravel) {
			driveTimeColumn.setHidden(false);
		} else {
			if (driveTimeColumn.isHidden()) {
				driveTimeColumn.setHidden(false);
			} else {
				driveTimeColumn.setHidden(true);
			}
		}
	},

	showHideUnpaidTravelColumns : function(showUnpaidTravels, skipRetainCheck) {
		var me = this;
		
		if (!skipRetainCheck && me.retainColumns) {
			return;
		}
		var unPaidTravelHoursFromColumn=me.lookupReference('unPaidTravelHoursFromColumn');
		var unPaidTravelHoursToColumn=me.lookupReference('unPaidTravelHoursToColumn');
		if (showUnpaidTravels) {
			unPaidTravelHoursFromColumn.setHidden(false);
			unPaidTravelHoursToColumn.setHidden(false);
		} else {
			if (unPaidTravelHoursFromColumn.isHidden() || unPaidTravelHoursToColumn.isHidden()) {
				unPaidTravelHoursFromColumn.setHidden(false);
				unPaidTravelHoursToColumn.setHidden(false);
			} else {
				unPaidTravelHoursFromColumn.setHidden(true);
				unPaidTravelHoursToColumn.setHidden(true);
			}
		}
	},

	showHideOccupationColumns : function(showOccupation, skipRetainCheck) {
		var me = this;
		
		if (!skipRetainCheck && me.retainColumns) {
			return;
		}
		/*
		 * var me = this; me.lookupReference('scaleRateColumn').hide(); me.lookupReference('jobTitleColumn').setHidden(!pressed); me.lookupReference('negotiateRateColumn').setHidden(!pressed); if (me.crewTimecardData.isScaleOT == 1) { me.lookupReference('scaleOTRateColumn').show(); }
		 * else{ me.lookupReference('scaleOTRateColumn').hide(); } me.lookupReference('guaranteeHoursColumn').setHidden(!pressed); if (me.crewTimecardData.clientType == "VENUE" ) { me.lookupReference('negotiateRateColumn').hide(); me.lookupReference('scaleOTRateColumn').hide();
		 * me.lookupReference('guaranteeHoursColumn').hide(); }
		 */

		if (showOccupation) {
			me.lookupReference('jobTitleColumn').setHidden(false);
			me.lookupReference('negotiateRateColumn').setHidden(false);
			me.lookupReference('guaranteeHoursColumn').setHidden(false);
		} else {
			if (me.lookupReference('jobTitleColumn').isHidden()) {
				me.lookupReference('jobTitleColumn').setHidden(false);
				me.lookupReference('negotiateRateColumn').setHidden(false);
				me.lookupReference('guaranteeHoursColumn').setHidden(false);
			} else {
				me.lookupReference('jobTitleColumn').setHidden(true);
				me.lookupReference('negotiateRateColumn').setHidden(true);
				me.lookupReference('guaranteeHoursColumn').setHidden(true);
			}
		}

		if (me.crewTimecardData.isScaleOT == 1) {
			me.lookupReference('scaleOTRateColumn').show();
			if (me.lookupReference('jobTitleColumn').isHidden()) {
				me.lookupReference('scaleOTRateColumn').hide();
			}
		} else {
			me.lookupReference('scaleOTRateColumn').hide();
		}
		if (me.crewTimecardData.clientType == "VENUE") {
			me.lookupReference('negotiateRateColumn').hide();
			me.lookupReference('scaleOTRateColumn').hide();
			me.lookupReference('guaranteeHoursColumn').hide();
		}

	},

	showHideLocationColumns : function(showLocation, skipRetainCheck) {
		var me = this;
		
		if (!skipRetainCheck && me.retainColumns) {
			return;
		}
		
		me.lookupReference('workStateColumn').hide();		
		if (showLocation) {
			me.lookupReference('workLocationColumn').setHidden(false);
		} else {
			if (me.lookupReference('workLocationColumn').isHidden()) {
				me.lookupReference('workLocationColumn').setHidden(false);
			} else {
				me.lookupReference('workLocationColumn').setHidden(true);
			}
		}

	},
	showHideStatusColumns : function(showStatus, skipRetainCheck) {
		var me = this;
		if (!skipRetainCheck && me.retainColumns) {
			return;
		}
		var workStatusColumn=me.lookupReference('workStatusColumn');
		if (showStatus) {
			workStatusColumn.setHidden(false);
		} else {
			if (workStatusColumn.isHidden()) {
				workStatusColumn.setHidden(false);
			} else {
				workStatusColumn.setHidden(true);
			}
		}

	},
	showHideOnProdColumns : function(showProd, skipRetainCheck) {
		var me = this;
		if (!skipRetainCheck && me.retainColumns) {
			return;
		}
		var onProductionColumn=me.lookupReference('onProductionColumn');
		if (showProd) {
			onProductionColumn.setHidden(false);
		} else {
			if (onProductionColumn.isHidden()) {
				onProductionColumn.setHidden(false);
			} else {
				onProductionColumn.setHidden(true);
			}
		}
	},
	showHideWorkZoneColumns : function(showWorkZone, skipRetainCheck) {
		var me = this;
		if (!skipRetainCheck && me.retainColumns) {
			return;
		}
		var workZoneColumn=me.lookupReference('workZoneColumn');
		if (showWorkZone) {
			workZoneColumn.setHidden(false);
		} else {
			if (workZoneColumn.isHidden()) {
				workZoneColumn.setHidden(false);
			} else {
				workZoneColumn.setHidden(true);
			}
		}
	},
	showHideNDBColumns : function(showNdb, skipRetainCheck) {
		var me = this;
		if (!skipRetainCheck && me.retainColumns) {
			return;
		}
		var ndbColumn=me.lookupReference('ndbColumn');
		var ndbTimeOutColumn=me.lookupReference('ndbTimeOutColumn');
		var ndbTimeInColumn=me.lookupReference('ndbTimeInColumn');
		var isCommercialClient = me.crewTimecardData.clientType == "COMMERCIAL";
		if (showNdb) {
			ndbColumn.setHidden(false);
			if (!isCommercialClient || Helper.isInternalUser()) {
				ndbTimeOutColumn.setHidden(false);
				ndbTimeInColumn.setHidden(false);
			}
		} else {
			if (ndbColumn.isHidden()) {
				ndbColumn.setHidden(false);
				if (!isCommercialClient || Helper.isInternalUser()) {
					ndbTimeOutColumn.setHidden(false);
					ndbTimeInColumn.setHidden(false);
				}
			} else {
				ndbColumn.setHidden(true);
				if (!isCommercialClient || Helper.isInternalUser()) {
					ndbTimeOutColumn.setHidden(true);
					ndbTimeInColumn.setHidden(true);
				}
			}
		}
		if (Helper.isClientUser()) {
			ndbTimeOutColumn.setHidden(true);
			ndbTimeInColumn.setHidden(true);
			
			if(ndbColumn.isHidden()){
				ndbColumn.setHidden(true);
			}else{
				ndbColumn.setHidden(false);
			}
		}
	},
	showHideMeal1GraceColumns : function(showGrace, skipRetainCheck) {
		var me = this;
		//console.log('showHideMeal1GraceColumns', skipRetainCheck, me.retainColumns);
		if (!skipRetainCheck && me.retainColumns) {
			return;
		}
		
		var meal1GraceColumn=me.lookupReference('meal1GraceColumn');
		var wrapGraceColumn=me.lookupReference('wrapGraceColumn');
		var meal2GraceColumn=me.lookupReference('meal2GraceColumn');
		var meal2TimeOutColumn=me.lookupReference('meal2TimeOutColumn');
		var meal2TimeInColumn=me.lookupReference('meal2TimeInColumn');
		if (showGrace) {
			meal1GraceColumn.setHidden(false);
			wrapGraceColumn.setHidden(false);
			if (meal2TimeOutColumn.isHidden() && meal2TimeInColumn.isHidden()) {
				meal2GraceColumn.setHidden(true);
			} else {
				meal2GraceColumn.setHidden(false);
			}
		} else {
			if (meal1GraceColumn.isHidden() || wrapGraceColumn.isHidden()) {
				meal1GraceColumn.setHidden(false);
				wrapGraceColumn.setHidden(false);
				if (meal2TimeOutColumn.isHidden() && meal2TimeInColumn.isHidden()) {
					meal2GraceColumn.setHidden(true);
				} else {
					meal2GraceColumn.setHidden(false);
				}
			} else {
				meal1GraceColumn.setHidden(true);
				wrapGraceColumn.setHidden(true);
				if (meal2TimeOutColumn.isHidden() && meal2TimeInColumn.isHidden()) {
					meal2GraceColumn.setHidden(true);
				} else {
					meal2GraceColumn.setHidden(true);
				}
			}
		}

	},
	/*
	 * showHideMeal2GraceColumns : function(btn, pressed) { var me = this; me.lookupReference('meal2GraceColumn').setHidden(!pressed); },
	 */
	showHideMeal1WalkingColumn : function(showMeal1Walking, skipRetainCheck) {
		var me = this;
		
		if (!skipRetainCheck && me.retainColumns) {
			return;
		}
		if (showMeal1Walking) {
			// Ignore clicks if Walking Meals not allowed
			if (me.crewTimecardData.isAllowWalkingMeals == 1) {
				if (me.crewTimecardData.clientType == "COMMERCIAL") {
					me.lookupReference('meal2WalkingColumn').setHidden(false);
				} else {
					me.lookupReference('walkingMeal1Column').setHidden(false);
					me.lookupReference('meal2WalkingColumn').setHidden(false);
				}
			}
		} else {
			if (me.lookupReference('meal2WalkingColumn').isHidden()) {
				if (me.crewTimecardData.clientType == "COMMERCIAL") {
					me.lookupReference('meal2WalkingColumn').setHidden(false);
				} else if (me.lookupReference('meal2WalkingColumn').isHidden()) {
					me.lookupReference('walkingMeal1Column').setHidden(false);
					me.lookupReference('meal2WalkingColumn').setHidden(false);
				}
			} else {
				if (me.crewTimecardData.clientType == "COMMERCIAL") {
					me.lookupReference('meal2WalkingColumn').setHidden(true);
				} else {
					me.lookupReference('walkingMeal1Column').setHidden(true);
					me.lookupReference('meal2WalkingColumn').setHidden(true);
				}
			}
			/*
			 * if (me.crewTimecardData.isAllowWalkingMeals == 1) { if (me.crewTimecardData.isAllowWalkingMeals == 1) { if (me.crewTimecardData.clientType == "COMMERCIAL") { me.lookupReference('meal2WalkingColumn').setHidden(false); } else {
			 * me.lookupReference('walkingMeal1Column').setHidden(false); me.lookupReference('meal2WalkingColumn').setHidden(false); } } } else { if (me.crewTimecardData.isAllowWalkingMeals == 1) { if (me.crewTimecardData.clientType == "COMMERCIAL") {
			 * me.lookupReference('meal2WalkingColumn').setHidden(true); } else { me.lookupReference('walkingMeal1Column').setHidden(true); me.lookupReference('meal2WalkingColumn').setHidden(true); } } }
			 */
		}

	},

	showHideMPColumns : function(showMp, skipRetainCheck) {
		var me = this;
		if (!skipRetainCheck && me.retainColumns) {
			return;
		}
		var waiveMp1Column=me.lookupReference('waiveMp1Column');
		var waiveMp2Column=me.lookupReference('waiveMp2Column');
		if (showMp) {
			waiveMp1Column.setHidden(false);
			waiveMp2Column.setHidden(false);
		} else {
			if (waiveMp1Column.isHidden() || waiveMp2Column.isHidden()) {
				waiveMp1Column.setHidden(false);
				waiveMp2Column.setHidden(false);
			} else {
				waiveMp1Column.setHidden(true);
				waiveMp2Column.setHidden(true);
			}
		}
	},

	showHideTravelTimeColumns : function(showTravelTimes, skipRetainCheck) {
		var me = this;
		if (!skipRetainCheck && me.retainColumns) {
			return;
		}
		var travelToLeaveColumn=me.lookupReference('travelToLeaveColumn');
		var travelToArriveColumn=me.lookupReference('travelToArriveColumn');
		var travelFromLeaveColumn=me.lookupReference('travelFromLeaveColumn');
		var travelFromArriveColumn=me.lookupReference('travelFromArriveColumn');
		if (showTravelTimes) {
			travelToLeaveColumn.setHidden(false);
			travelToArriveColumn.setHidden(false);
			travelFromLeaveColumn.setHidden(false);
			travelFromArriveColumn.setHidden(false);
		} else {
			if (travelToLeaveColumn.isHidden() || travelToArriveColumn.isHidden() || travelFromLeaveColumn.isHidden() || travelFromArriveColumn.isHidden()) {
				travelToLeaveColumn.setHidden(false);
				travelToArriveColumn.setHidden(false);
				travelFromLeaveColumn.setHidden(false);
				travelFromArriveColumn.setHidden(false);
			} else {
				travelToLeaveColumn.setHidden(true);
				travelToArriveColumn.setHidden(true);
				travelFromLeaveColumn.setHidden(true);
				travelFromArriveColumn.setHidden(true);
			}
		}

	},
	showHideMakeUpColumns : function(showMakeUp, skipRetainCheck) {
		var me = this;
		if (!skipRetainCheck && me.retainColumns) {
			return;
		}
		var sagMakeUpWardFromInColumn=me.lookupReference('sagMakeUpWardFromInColumn');
		var sagMakeUpWardFromOutColumn=me.lookupReference('sagMakeUpWardFromOutColumn');
		var sagMakeUpWardToInColumn=me.lookupReference('sagMakeUpWardToInColumn');
		var sagMakeUpWardToOutColumn=me.lookupReference('sagMakeUpWardToOutColumn');
		if (showMakeUp) {
			sagMakeUpWardFromInColumn.setHidden(false);
			sagMakeUpWardFromOutColumn.setHidden(false);
			sagMakeUpWardToInColumn.setHidden(false);
			sagMakeUpWardToOutColumn.setHidden(false);
		} else {
			if (sagMakeUpWardFromInColumn.isHidden() || sagMakeUpWardFromOutColumn.isHidden() || sagMakeUpWardToInColumn.isHidden() || sagMakeUpWardToOutColumn.isHidden()) {
				sagMakeUpWardFromInColumn.setHidden(false);
				sagMakeUpWardFromOutColumn.setHidden(false);
				sagMakeUpWardToInColumn.setHidden(false);
				sagMakeUpWardToOutColumn.setHidden(false);
			} else {
				sagMakeUpWardFromInColumn.setHidden(true);
				sagMakeUpWardFromOutColumn.setHidden(true);
				sagMakeUpWardToInColumn.setHidden(true);
				sagMakeUpWardToOutColumn.setHidden(true);
			}
		}
	},

	showHideClientProdJobNumColumns : function(isToggleBtnClick, skipRetainCheck) {
		var me = this;
		// Always hidden for External Users
		if (!Helper.isInternalUser() || (!skipRetainCheck && me.retainColumns)) {
			return;
		}
		//console.log('showHideClientProdJobNumColumns', me.retainColumns, isToggleBtnClick);				
		var cpjnColumn = me.lookupReference('cpjnColumn');
		var cpjnButton = me.lookupReference('cpjnButton');
		if (!isToggleBtnClick) {
			// no cpjns in the client			
			var clientProdJobNumberCombo = me.lookupReference('clientProdJobNumberCombo');
			if (me.crewTimecardData.isCpjnAvailable == 1) {
				if (cpjnButton) {
					cpjnButton.show();
				}
				clientProdJobNumberCombo.show();
				cpjnColumn.setHidden(false);
			} else {
				if (cpjnButton){
					cpjnButton.hide();
				}
				clientProdJobNumberCombo.hide();
				cpjnColumn.setHidden(true);
			}
		} else {
			cpjnColumn.setHidden(!cpjnButton.pressed);
		}
	},

	showHideSagCheckBoxes : function(pressed) {
		var me = this;		
		me.lookupReference('wetColumn').setHidden(!pressed);
		me.lookupReference('smokeColumn').setHidden(!pressed);
		me.lookupReference('dustColumn').setHidden(!pressed);
		me.lookupReference('snowColumn').setHidden(!pressed);
		me.lookupReference('wigColumn').setHidden(!pressed);
		me.lookupReference('makeUpColumn').setHidden(!pressed);
	},

	onMaintenanceBtnClick : function(btn, pressed) {
		var me = this;		
		if (me.crewTimecardData.isVenueConstructTime == 1) {
			me.lookupReference('venueConstructMaintenanceColumn').setHidden(!pressed);
		}
		if (me.crewTimecardData.isVenueRiggingTime == 1) {
			me.lookupReference('venueRiggingMaintenanceColumn').setHidden(!pressed);
		}
		me.showHideVenueMaintCols(btn, pressed);
	},

	showHideVenueMaintCols : function(btn, pressed) {
		var me = this;
		if (!btn && me.retainColumns) return;
		me.lookupReference('venueBaseMaintenance100Column').setHidden(!pressed);
		me.lookupReference('venueBaseMaintenance150Column').setHidden(!pressed);
		me.lookupReference('venueBaseMaintenance200Column').setHidden(!pressed);
	},
	showHideVenueLoadingColumns : function(showVenueLoading, skipRetainCheck) {
		var me = this;
		if (!skipRetainCheck && me.retainColumns) {
			return;
		}
		var venueLoading100Column=me.lookupReference('venueLoading100Column');
		var venueLoading150Column=me.lookupReference('venueLoading150Column');
		var venueLoading200Column=me.lookupReference('venueLoading200Column');
		if (showVenueLoading) {
			venueLoading100Column.setHidden(false);
			venueLoading150Column.setHidden(false);
			venueLoading200Column.setHidden(false);
		} else {
			if (venueLoading100Column.isHidden() || venueLoading150Column.isHidden() || venueLoading200Column.isHidden()) {
				venueLoading100Column.setHidden(false);
				venueLoading150Column.setHidden(false);
				venueLoading200Column.setHidden(false);
			} else {
				venueLoading100Column.setHidden(true);
				venueLoading150Column.setHidden(true);
				venueLoading200Column.setHidden(true);
			}

		}

	},

	showHideDaySplitColumns : function(showDaySplit, skipRetainCheck) {
		var me = this;
		if (!skipRetainCheck && me.retainColumns) {
			return;
		}
		var job100Column=me.lookupReference('job100Column');
		var job150Column=me.lookupReference('job150Column');
		var job200Column=me.lookupReference('job200Column');
		if (showDaySplit) {
			job100Column.setHidden(false);
			job150Column.setHidden(false);
			job200Column.setHidden(false);
		} else {
			if (job100Column.isHidden() || job100Column.isHidden() || job100Column.isHidden()) {
				job100Column.setHidden(false);
				job150Column.setHidden(false);
				job200Column.setHidden(false);
			} else {
				job100Column.setHidden(true);
				job150Column.setHidden(true);
				job200Column.setHidden(true);
			}
		}

	},

	setTrackingKeysColumn : function() {
		var me = this;
		try {
			var trackingKeyRecord = Helper.getCurrentProjectData();
			if (trackingKeyRecord != undefined) {
				if (trackingKeyRecord.tk1Allow == 1) {
					me.lookupReference('tk1Column').setText(trackingKeyRecord.tk1Name);
					me.lookupReference('tk1Column').show();
				} else {
					me.lookupReference('tk1Column').hide();
				}
				if (trackingKeyRecord.tk2Allow == 1) {
					me.lookupReference('tk2Column').setText(trackingKeyRecord.tk2Name);
					me.lookupReference('tk2Column').show();
				} else {
					me.lookupReference('tk2Column').hide();
				}
				if (trackingKeyRecord.tk3Allow == 1) {
					me.lookupReference('tk3Column').setText(trackingKeyRecord.tk3Name);
					me.lookupReference('tk3Column').show();
				} else {
					me.lookupReference('tk3Column').hide();
				}
				if (trackingKeyRecord.tk4Allow == 1) {
					me.lookupReference('tk4Column').setText(trackingKeyRecord.tk4Name);
					me.lookupReference('tk4Column').show();
				} else {
					me.lookupReference('tk4Column').hide();
				}
				if (trackingKeyRecord.tk5Allow == 1) {
					me.lookupReference('tk5Column').setText(trackingKeyRecord.tk5Name);
					me.lookupReference('tk5Column').show();
				} else {
					me.lookupReference('tk5Column').hide();
				}
				if (trackingKeyRecord.tk6Allow == 1) {
					me.lookupReference('tk6Column').setText(trackingKeyRecord.tk6Name);
					me.lookupReference('tk6Column').show();
				} else {
					me.lookupReference('tk6Column').hide();
				}
				if (trackingKeyRecord.tk7Allow == 1) {
					me.lookupReference('tk7Column').setText(trackingKeyRecord.tk7Name);
					me.lookupReference('tk7Column').show();
				} else {
					me.lookupReference('tk7Column').hide();
				}
				if (trackingKeyRecord.tk8Allow == 1) {
					me.lookupReference('tk8Column').setText(trackingKeyRecord.tk8Name);
					me.lookupReference('tk8Column').show();
				} else {
					me.lookupReference('tk8Column').hide();
				}
				if (trackingKeyRecord.tk9Allow == 1) {
					me.lookupReference('tk9Column').setText(trackingKeyRecord.tk9Name);
					me.lookupReference('tk9Column').show();
				} else {
					me.lookupReference('tk9Column').hide();
				}
				if (trackingKeyRecord.tk10Allow == 1) {
					me.lookupReference('tk10Column').setText(trackingKeyRecord.tk10Name);
					me.lookupReference('tk10Column').show();
				} else {
					me.lookupReference('tk10Column').hide();
				}
			}
		} catch (e) {
			Ext.log.error(me.$className + ': Unhandled Exception: ', e.description || e.message);
			throw e;
		}

	},

	hideTrackingKeys : function() {
		var me = this;
		me.lookupReference('tk1Column').hide();
		me.lookupReference('tk2Column').hide();
		me.lookupReference('tk3Column').hide();
		me.lookupReference('tk4Column').hide();
		me.lookupReference('tk5Column').hide();
		me.lookupReference('tk6Column').hide();
		me.lookupReference('tk7Column').hide();
		me.lookupReference('tk8Column').hide();
		me.lookupReference('tk9Column').hide();
		me.lookupReference('tk10Column').hide();
	},

	showHideTrackingKeysColumns : function(showTrackingKey, skipRetainCheck) {
		var me = this;
		if (!skipRetainCheck && me.retainColumns) {
			return;
		}
		if (showTrackingKey) {
			me.setTrackingKeysColumn();
		} else {
			if (me.lookupReference('tk1Column').isHidden()) {
				me.setTrackingKeysColumn();
			} else {
				me.hideTrackingKeys();
			}
		}

		/*
		 * if (!pressed) { me.setTrackingKeysColumn(); } else { me.lookupReference('tk1Column').hide(); me.lookupReference('tk2Column').hide(); me.lookupReference('tk3Column').hide(); me.lookupReference('tk4Column').hide(); me.lookupReference('tk5Column').hide();
		 * me.lookupReference('tk6Column').hide(); me.lookupReference('tk7Column').hide(); me.lookupReference('tk8Column').hide(); me.lookupReference('tk9Column').hide(); me.lookupReference('tk10Column').hide(); }
		 */
	},
	showHideConsecdayColumns : function(showConsecutive, skipRetainCheck) {
		var me = this;
		if (!skipRetainCheck && me.retainColumns) {
			return;
		}
		if (showConsecutive) {
			me.lookupReference('consecutiveDayNumberColumn').setHidden(false);
			me.lookupReference('consecutiveColumn').setHidden(false);
			me.lookupReference('dayOverrideField').setHidden(false);
		} else {
			if (me.lookupReference('consecutiveDayNumberColumn').isHidden() || me.lookupReference('consecutiveColumn').isHidden() || me.lookupReference('dayOverrideField').isHidden()) {
				me.lookupReference('consecutiveDayNumberColumn').setHidden(false);
				me.lookupReference('consecutiveColumn').setHidden(false);
				me.lookupReference('dayOverrideField').setHidden(false);
			} else {
				me.lookupReference('consecutiveDayNumberColumn').setHidden(true);
				me.lookupReference('consecutiveColumn').setHidden(true);
				me.lookupReference('dayOverrideField').setHidden(true);
			}
		}
	},
	showHideMPApprovedColumns : function(showMPApproved, skipRetainCheck) {
		var me = this;
		var mpApprovedColumn= me.lookupReference('MPApprovedColumn');
		if (showMPApproved) {
			mpApprovedColumn.setHidden(false);
		} else {
			mpApprovedColumn.setHidden(true);
		}
	},

	isChanged : function() {
		var me = this;
		var isChange = false;
		if (me.timecardHeaderId == null || me.timecardHeaderId == 0) {
			// New Timecard
			return true;
		}
		if (Helper.getClientType() == "VENUE") {
			var noOfModifiedRecords = me.getStore('timecardDayList').getModifiedRecords().length;
			if (noOfModifiedRecords > 0) {
				isChange = true;
			}
		}
		return isChange;
	},

	getTimecard : function(type) {
		var me = this;
		if (me.isChanged()) {
			Ext.Msg.show({
				title : 'Confirm',
				msg : "Are you sure you want to scroll, changes will be lost?",
				buttons : Ext.Msg.YESNO,
				icon : Ext.Msg.QUESTION,
				fn : function(btn) {
					if (btn == 'yes') {
						me.getTimecardFromBatch(type);
					}
				}

			});
		} else {
			me.getTimecardFromBatch(type);
		}
	},

	// Navigation buttons handler
	onFirstBtnClick : function(btn) {
		var me = this;
		me.getTimecard("first");
	},
	onPrevBtnClick : function(btn) {
		var me = this;
		me.getTimecard("prev");
	},
	onPrevFlaggedBtnClick : function(btn) {
		var me = this;
		me.getTimecard("prevFlagged");
	},
	onPrevNoTimecardBtnClick : function(btn) {
		var me = this;
		me.getTimecard("prevNoTc");
	},
	onNextNoTimecardBtnClick : function(btn) {
		var me = this;
		me.getTimecard("nextNoTc");
	},
	onNextFlaggedBtnClick : function(btn) {
		var me = this;
		me.getTimecard("nextFlagged");
	},
	onNextBtnClick : function(btn) {
		var me = this;
		me.getTimecard("next");
	},
	onLastBtnClick : function(btn) {
		var me = this;
		me.getTimecard("last");
	},
	onSaveTkBtnClick : function(btn) {

	},
	onAllocationPrintBtnClick : function(btn) {
		var me = this;
		var batchInformation = Helper.getCurrentBatchData();
		if (batchInformation != null) {
			var batchType = batchInformation.batchType;
			var reportName = "caps_tc_batch_Alloc";
			var timecardHeaderId = null;
			var hideGross = Helper.isHideGross() ? 1 : 0;
			if (me.crewTimecardData != undefined && me.crewTimecardData.timecardHeaderId != 0) {
				timecardHeaderId = me.crewTimecardData.timecardHeaderId;
			}
			me.showAllocationReport(reportName, Helper.getBatchId(), hideGross, timecardHeaderId);
		}
	},
	showAllocationReport: function(reportName, batchId, hideGross, timecardHeaderId) {
		var me = this;
		var paramsObject = {
			reportName : reportName,
			batch_key : batchId,
			header_key : timecardHeaderId,
			only_flagged : 0,
			only_having_notes : 0,
			hide_gross : hideGross
		};
		var params = {
			params : Ext.encode(paramsObject)
		};
		me.sendAjaxRequestForReport('timecardController/generateAllocationTcReport', params);
	},

	// feature buttons handler
	onPrintBtnClick : function(btn) {
		var me = this;
		var batchInformation = Helper.getCurrentBatchData();
		if (batchInformation != null) {
			var batchType = batchInformation.batchType;
			var reportName = "caps_tc_batch";
			var timecardHeaderId = null;
			var hideGross = Helper.isHideGross() ? 1 : 0;
			if (me.crewTimecardData != undefined && me.crewTimecardData.timecardHeaderId != 0) {
				timecardHeaderId = me.crewTimecardData.timecardHeaderId;
			}
			/*else{
				if(me.crewTimecardData===undefined){
					Helper.saveAPILog("onPrintBtnClick","Crew Timecard Data is undefined in onPrintBtnClick","CrewTimecardData::"+me.crewTimecardData,Helper._loginData!==undefined?Helper._loginData.userId:"");
				}else if(me.crewTimecardData != undefined && me.crewTimecardData.timecardHeaderId===0){
					Helper.saveAPILog("onPrintBtnClick","Crew Timecard timecardHeaderId is zero in onPrintBtnClick","TimecardHeaderId::"+me.crewTimecardData.timecardHeaderId,Helper._loginData!==undefined?Helper._loginData.userId:"");
				}
			}*/
			if (batchType.toUpperCase() == "Extras".toUpperCase()) {
				reportName = "caps_tc_1day";
			} else {
				if (!Helper.isCommercialClient()) {
					if (me.crewTimecardData.timecardType != null && me.crewTimecardData.timecardType.toUpperCase() == "7DSAG") {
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
			me.showBatchReport(reportName, Helper.getBatchId(), hideGross, timecardHeaderId);
		}

	},

	showBatchReport : function(reportName, batchId, hideGross, timecardHeaderId) {
		var me = this;
		var paramsObject = {
			reportName : reportName,
			batch_key : batchId,
			header_key : timecardHeaderId,
			only_flagged : 0,
			only_having_notes : 0,
			hide_gross : hideGross
		};
		var params = {
			params : Ext.encode(paramsObject)
		};
		me.sendAjaxRequestForReport('timecardController/generateTcReport', params);
	},

	sendAjaxRequestForReport : function(serviceUrl, paramsObject) {
		var me = this;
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

	onComputeAndSaveClick : function(btn) {
		// write code here to save the crew timecard
		var me = this;
		try {
			// Close any active cell editor so its blur handler runs formatTimeEntry
			// before we validate the store. This prevents a raw unformatted value
			// (e.g. "1024") from bypassing the chart check.
			var grid = me.lookupReference('crewTimecardGrid');
			if (grid) {
				var plugins = grid.getPlugins ? grid.getPlugins() : [];
				for (var pi = 0; pi < plugins.length; pi++) {
					if (plugins[pi] && plugins[pi].completeEdit) {
						plugins[pi].completeEdit();
						break;
					}
				}
			}

			// Guard: scan every store record for invalid decimal time values
			var toggle = me.lookupReference('crewTimeFormatToggle');
			var toggleVal = toggle ? toggle.getValue() : null;
			if (Ext.isArray(toggleVal)) toggleVal = toggleVal[0];
			if (toggleVal != 1) {
				var timecardStore = me.lookupReference('crewTimecardGrid').getStore();
				var timeFields = ['timeIn', 'ndbTimeOut', 'ndbTimeIn', 'meal1TimeOut', 'meal1TimeIn',
					'meal2TimeOut', 'meal2TimeIn', 'timeOut', 'unPaidTravelHoursFrom', 'travelHours',
					'unPaidTravelHoursTo', 'sagMakeUpWardToIn', 'sagMakeUpWardToOut', 'sagMakeUpWardFromIn',
					'sagMakeUpWardFromOut', 'travelFromLeave', 'travelToLeave', 'travelFromArrive', 'travelToArrive'];
				var allowedDecimalParts = [
					"00","02","03","05","07","08","10","12","13","15","17","18","20","22","23",
					"25","27","28","30","32","33","35","37","38","40","42","43","45","47","48",
					"50","52","53","55","57","58","60","62","63","65","67","68","70","72","73",
					"75","77","78","80","82","83","85","87","88","90","92","93","95","97","98"
				];
				var hasInvalidTime = false;
				timecardStore.each(function(record) {
					timeFields.forEach(function(fieldName) {
						var val = record.get(fieldName);
						if (val && val !== '') {
							var parts = String(val).split('.');
							if (parts.length === 2) {
								var dec = parts[1];
								if (dec.length === 1) dec += '0';
								if (allowedDecimalParts.indexOf(dec) === -1) {
									hasInvalidTime = true;
								}
							}
						}
					});
				});
				if (hasInvalidTime) {
					Helper.showMessage('Invalid Time Entry',
						'One or more time fields contain an invalid decimal value. Please refer to the Time conversion chart and correct before saving.',
						null, Ext.MessageBox.ERROR);
					return;
				}
			}

			me.retainColumns = false;
			me.isRetainColumnsChecked();
			var headerBatchCombo = Helper.getCurrentBatchData();
			// var batchInformation = null;
			if (headerBatchCombo != null) {
				var batchInformation = headerBatchCombo;
				var status = batchInformation.batchStatus;
				var isOpen = false;
				if ((status != '') && status.length > 0 && (("open".startsWith(status.toLowerCase())) || (!Helper.isExternalUser() && (status.toLowerCase() == 'submitted') || status.toLowerCase() == 'inreview' || status.toLowerCase() == "completed-ing"))) {
					isOpen = true;
				}
				if (!isOpen) {
					Helper.showMessage("Error", Ext.Date.format(new Date(), 'm/d/y h:m:s') + " - The Batch is not in an 'Open' Status - No changes allowed.", null, Ext.MessageBox.ERROR);
					return;
				}
			}
            var oldDayList = me.crewTimecardData.timecardDayList || [];
			var timecardHeaderDetail = me.lookupReference('timecardHeaderPanel');
			var timecardDayGridStore = me.lookupReference('crewTimecardGrid').getStore();
			var crewTimecardData = timecardHeaderDetail.getValues();
			crewTimecardData.ssn = me.lookupReference('ssnField').getValue();
			if(crewTimecardData.ssn.startsWith("X") || crewTimecardData.ssn.length != 9) {
				Helper.showMessage('Info', "SSN must be 9 digits.", null, Ext.MessageBox.INFO);
				return;
			}
			if(crewTimecardData.isPEDraft == 0 && crewTimecardData.isCEDraft == 0){
				crewTimecardData.ssn = me.lookupReference('ssnField').getValue();
				crewTimecardData.lastName = me.lookupReference('lastNameField').getValue();
				if(crewTimecardData.lastName!=null)
					{
						crewTimecardData.lastName=crewTimecardData.lastName.trim();
					}
					if(crewTimecardData.lastName==""||crewTimecardData.lastName==null){
						crewTimecardData.lastName = me.lookupReference('lastNameTextField').getValue();
					}

					crewTimecardData.firstName = me.lookupReference('firstNameField').getValue();
					if(crewTimecardData.firstName!=null){
						crewTimecardData.firstName=crewTimecardData.firstName.trim();
					}

					if(crewTimecardData.firstName==""||crewTimecardData.firstName==null){
						crewTimecardData.firstName = me.lookupReference('firstNameTextField').getValue();
					}
					if(crewTimecardData.ssn.startsWith("X") || crewTimecardData.ssn.length != 9){
						Helper.showMessage('Info', "SSN must be 9 digits.", null, Ext.MessageBox.INFO);
						return;
					}else if((crewTimecardData.lastName == "" || crewTimecardData.lastName==null)|| (crewTimecardData.firstName == ""||crewTimecardData.firstName==null)){
						Helper.showMessage('Info', "For Client or Project Employee creation, Last Name & First Name fields are mandatory", null, Ext.MessageBox.INFO);
						return;
					}
					crewTimecardData.occupationId = null;
				}
				/*crewTimecardData.ssn = me.lookupReference('ssnField').getValue();
					crewTimecardData.lastName = me.lookupReference('lastNameField').getValue();
					crewTimecardData.firstName = me.lookupReference('firstNameField').getValue();*/
				if(crewTimecardData.isPEDraft == 1 || crewTimecardData.isCEDraft == 1){
					crewTimecardData.ssn = me.lookupReference('ssnField').getValue();
					crewTimecardData.lastName = me.lookupReference('lastNameField').getValue();
					if(crewTimecardData.lastName!=null)
					{
						crewTimecardData.lastName=crewTimecardData.lastName.trim();
					}
					if(crewTimecardData.lastName==""||crewTimecardData.lastName==null){
						crewTimecardData.lastName = me.lookupReference('lastNameTextField').getValue();
					}

					crewTimecardData.firstName = me.lookupReference('firstNameField').getValue();
					if(crewTimecardData.firstName!=null){
						crewTimecardData.firstName=crewTimecardData.firstName.trim();
					}

					if(crewTimecardData.firstName==""||crewTimecardData.firstName==null){
						crewTimecardData.firstName = me.lookupReference('firstNameTextField').getValue();
					}
					if(crewTimecardData.ssn.startsWith("X") || crewTimecardData.ssn.length != 9){
						Helper.showMessage('Info', "SSN must be 9 digits.", null, Ext.MessageBox.INFO);
						return;
					}else if((crewTimecardData.lastName == "" || crewTimecardData.lastName==null)|| (crewTimecardData.firstName == ""||crewTimecardData.firstName==null)){
						Helper.showMessage('Info', "For Client or Project Employee creation, Last Name & First Name fields are mandatory", null, Ext.MessageBox.INFO);
						return;
					}
				}

			crewTimecardData.roundedGross = me.lookupReference('grossRoundValue').getValue();
			crewTimecardData.textId = me.lookupReference('textIdReference').getValue();
			if (me.lookupReference('timecardPayrollSource').getValue() == null) {
				if (Helper.isInternalUser()) {
					crewTimecardData.isDeductionCalculated = 1;
					crewTimecardData.timecardPayrollSource = "CAPS"
				} else {
					crewTimecardData.isDeductionCalculated = 0;
					crewTimecardData.timecardPayrollSource = "CAPS External";
				}
			} else {
				crewTimecardData.timecardPayrollSource = me.lookupReference('timecardPayrollSource').getValue();
			}
			crewTimecardData.isForceNoFringeCalc = Helper.getCurrentClientData().isForceNoFringeCalc;
			
			// Client info
			crewTimecardData.clientId = Helper.getClientId();
			crewTimecardData.clientType = Helper.getClientType();
			// Project Info
			crewTimecardData.projectId = Helper.getProjectId();
			// Batch information
			if (headerBatchCombo != null) {
				var batchRecord = headerBatchCombo;
				crewTimecardData.batchId = batchRecord.batchId;
				crewTimecardData.batchStatus = batchRecord.batchStatus;
				crewTimecardData.batchType = Helper.getBatchType();
				crewTimecardData.isPaySheetPerTimecard=batchRecord.isPaySheetPerTimecard;
			}

			// projectLocation Info
			if (me.lookupReference('workLocationCombo').getRawValue().trim() != "") {
				var locationRecord = me.lookupReference('workLocationCombo').getSelectedRecord();
				if (locationRecord != null) {
					crewTimecardData.projectLocationId = locationRecord.get('projectLocationId');
					crewTimecardData.locationId = locationRecord.get('locationId');
					crewTimecardData.workState = locationRecord.get('locationState');
					crewTimecardData.geocode = locationRecord.get('geocode');
					crewTimecardData.locationCode = locationRecord.get('locationCode');
				}
			}

			// Union Local info
			if (me.lookupReference('unionLocalCombo').getRawValue().trim() != "") {
				var unionRecord = me.lookupReference('unionLocalCombo').getSelectedRecord();
				if (unionRecord != null) {
					crewTimecardData.unionLocalId = unionRecord.get('unionLocalId');
					crewTimecardData.unionId = unionRecord.get('unionId');
				}
			}
			if (me.crewTimecardData.unionId != crewTimecardData.unionId) {
				crewTimecardData.isAllowPayBelowScale = 0;
			} else {
				crewTimecardData.isAllowPayBelowScale = me.crewTimecardData.isAllowPayBelowScale;
			}
			if ((me.crewTimecardData.timecardHeaderId == null || me.crewTimecardData.timecardHeaderId == 0) && me.crewTimecardData.projectEmployeeId == null) {
				crewTimecardData.isAllowPayBelowScale = Helper.getCurrentProjectData().isAllowPayBelowScale;
			}
			crewTimecardData.isSickTimeAccrual = me.crewTimecardData.isSickTimeAccrual;
			crewTimecardData.hourlyOTRate = crewTimecardData.scaleOtRate;
			// timecard type
			if (me.timecardType != null) {
				crewTimecardData.timecardType = me.timecardType;
				crewTimecardData.timecardTypeId = me.getTimecardTypeId(me.timecardType);
				crewTimecardData.prevTimecardType = me.prevTimecardType;
				crewTimecardData.prevTimecardTypeId = me.getTimecardTypeId(me.prevTimecardType);
			}
			
			// logged in user info
			crewTimecardData.updateUser = Helper.getLoginUserId();
			crewTimecardData.startOfWeek = Ext.Date.format(new Date(crewTimecardData.startOfWeek), 'Y-m-d');
			crewTimecardData.notes = me.lookupReference('notesField').getValue();
			crewTimecardData.estimatedGross = me.lookupReference('estimatedGrossField').getValue();

			// send Expense list if TC computing first time
			if (me.expenseList.length > 0) {
				for (var i = 0; i < me.expenseList.length; i++ ) {
					me.expenseList[i].timecardExpenseId = 0;
					if (me.expenseList[i].isHomeState == 1) {
						crewTimecardData.isHomeStateExpense = 1;
					}
					delete me.expenseList[i].id;
				}
				crewTimecardData.expenseList = me.expenseList;
			}

			// send Deduction list if TC computing first time
			if (me.tempDeductionList.length > 0) {
				for (var i = 0; i < me.tempDeductionList.length; i++ ) {
					me.tempDeductionList[i].timecardDeductionId = 0;
					me.tempDeductionList[i].timecardHeaderId = 0;
					me.tempDeductionList[i].updateDatetime = null;
					delete me.tempDeductionList[i].id;
				}
				crewTimecardData.deductions = me.tempDeductionList;
			}

			// if Start of week is changed set as 1
			crewTimecardData.isStartOfWeekChanged = me.isStartOfWeekChanged;
			crewTimecardData.timecardHeaderAdjustedFromId = me.crewTimecardData.timecardHeaderAdjustedFromId;
			
			if (me.validateFields(timecardDayList) && me.checkNoOfDay(crewTimecardData)) {
				var timecardDayList = [];
				// Check for manual delete
				var store = me.lookupReference('crewTimecardGrid').getStore();
				for (var i = 0; i < store.getCount(); i++ ) {
					var record = store.getAt(i);
					var gridDate = record.get('gridDate');
					if (record.get('workStatusDescription') == "" && record.get('tk1Value') == "") {
						if (record.get('timecardDayId') > 0) {

							record.set('deleted', 1);
							record.set('gridDate', gridDate);
							record.set('gridDayNumber', 0);
							record.commit();
						}
					}
				}
				
				timecardDayGridStore = me.lookupReference('crewTimecardGrid').getStore();
				var toggle = this.lookupReference('crewTimeFormatToggle');
				var activeVal = toggle ? toggle.getValue() : null;
				if (Ext.isArray(activeVal)) activeVal = activeVal[0];
				for (var i = 0; i < timecardDayGridStore.getCount(); i++ ) {
					var timecardDay = timecardDayGridStore.getAt(i).getData();

					delete timecardDay['id'];

					// timecardDay.gridDate = Ext.util.Format.date(timecardDay.gridDate, 'Y-m-d');
					timecardDay.isAdditionalSpot = (timecardDay.isAdditionalSpot ? 1 : 0);
					timecardDay.isApplyGracePeriod1 = (timecardDay.isApplyGracePeriod1 ? 1 : 0);
					timecardDay.isApplyGracePeriod2 = (timecardDay.isApplyGracePeriod2 ? 1 : 0);
					timecardDay.isApplyWrapPeriod = (timecardDay.isApplyWrapPeriod ? 1 : 0);
					timecardDay.isAutoApplyWrapGrace = (timecardDay.isAutoApplyWrapGrace ? 1 : 0);
					timecardDay.isDust = (timecardDay.isDust ? 1 : 0);
					timecardDay.isHalfDay = (timecardDay.isHalfDay ? 1 : 0);
					timecardDay.isHoliday = (timecardDay.isHoliday ? 1 : 0);
					timecardDay.isContractUnionHoliday = (timecardDay.isContractUnionHoliday ? 1 : 0);
					timecardDay.isIdle = (timecardDay.isIdle ? 1 : 0);
					timecardDay.isMakeup = (timecardDay.isMakeup ? 1 : 0);
					timecardDay.isNdb = (timecardDay.isNdb ? 1 : 0);
					timecardDay.isProduction = (timecardDay.isProduction ? 1 : 0);
					timecardDay.isPhotoDouble = (timecardDay.isPhotoDouble ? 1 : 0);
					timecardDay.isSmoke = (timecardDay.isSmoke ? 1 : 0);
					timecardDay.isSnow = (timecardDay.isSnow ? 1 : 0);
					timecardDay.isTravel = (timecardDay.isTravel ? 1 : 0);
					timecardDay.isVenueMealPaid = (timecardDay.isVenueMealPaid ? 1 : 0);
					// timecardDay.isWaive150 = (timecardDay.isWaive150 ? 1 : 0);
					timecardDay.isWaiveMp1 = (timecardDay.isWaiveMp1 ? 1 : 0);
					timecardDay.isWaiveMp2 = (timecardDay.isWaiveMp2 ? 1 : 0);
					/* timecardDay.isWaiveNp = (timecardDay.isWaiveNp ? 1 : 0); */
					timecardDay.isWet = (timecardDay.isWet ? 1 : 0);
					timecardDay.isWig = (timecardDay.isWig ? 1 : 0);
					timecardDay.isWork = (timecardDay.isWork ? 1 : 0);
					timecardDay.isWalkingMeal1 = (timecardDay.isWalkingMeal1 ? 1 : 0);
					timecardDay.isWalkingMeal2 = (timecardDay.isWalkingMeal2 ? 1 : 0);

					// Convert Standard to Militery time when Standard time selected

					if (activeVal == 1) {
						if (timecardDay.timeIn != "") {
							timecardDay.timeIn = me.convertStandardTimeToMilitery(timecardDay.timeIn);
						}
						if (timecardDay.timeOut != "") {
							timecardDay.timeOut = me.convertStandardTimeToMilitery(timecardDay.timeOut);
						}
						if (timecardDay.ndbTimeOut != "") {
							timecardDay.ndbTimeOut = me.convertStandardTimeToMilitery(timecardDay.ndbTimeOut);
						}
						if (timecardDay.ndbTimeIn != "") {
							timecardDay.ndbTimeIn = me.convertStandardTimeToMilitery(timecardDay.ndbTimeIn);
						}
						if (timecardDay.meal1TimeOut != "") {
							timecardDay.meal1TimeOut = me.convertStandardTimeToMilitery(timecardDay.meal1TimeOut);
						}
						if (timecardDay.meal1TimeIn != "") {
							timecardDay.meal1TimeIn = me.convertStandardTimeToMilitery(timecardDay.meal1TimeIn);
						}
						if (timecardDay.meal2TimeOut != "") {
							timecardDay.meal2TimeOut = me.convertStandardTimeToMilitery(timecardDay.meal2TimeOut);
						}
						if (timecardDay.meal2TimeIn != "") {
							timecardDay.meal2TimeIn = me.convertStandardTimeToMilitery(timecardDay.meal2TimeIn);
						}
						if (timecardDay.unPaidTravelHoursFrom != "") {
							timecardDay.unPaidTravelHoursFrom = me.convertStandardTimeToMilitery(timecardDay.unPaidTravelHoursFrom);
						}
						if (timecardDay.travelHours != "") {
							timecardDay.travelHours = me.convertStandardTimeToMilitery(timecardDay.travelHours);
						}
						if (timecardDay.unPaidTravelHoursTo != "") {
							timecardDay.unPaidTravelHoursTo = me.convertStandardTimeToMilitery(timecardDay.unPaidTravelHoursTo);
						}
						if (timecardDay.sagMakeUpWardToIn != "") {
							timecardDay.sagMakeUpWardToIn = me.convertStandardTimeToMilitery(timecardDay.sagMakeUpWardToIn);
						}
						if (timecardDay.sagMakeUpWardToOut != "") {
							timecardDay.sagMakeUpWardToOut = me.convertStandardTimeToMilitery(timecardDay.sagMakeUpWardToOut);
						}

						if (timecardDay.sagMakeUpWardFromIn != "") {
							timecardDay.sagMakeUpWardFromIn = me.convertStandardTimeToMilitery(timecardDay.sagMakeUpWardFromIn);
						}
						if (timecardDay.sagMakeUpWardFromOut != "") {
							timecardDay.sagMakeUpWardFromOut  = me.convertStandardTimeToMilitery(timecardDay.sagMakeUpWardFromOut);
						}
						if (timecardDay.travelFromLeave != "") {
							timecardDay.travelFromLeave = me.convertStandardTimeToMilitery(timecardDay.travelFromLeave);
						}
						if (timecardDay.travelToLeave != "") {
							timecardDay.travelToLeave = me.convertStandardTimeToMilitery(timecardDay.travelToLeave);
						}
						if (timecardDay.travelFromArrive != "") {
							timecardDay.travelFromArrive = me.convertStandardTimeToMilitery(timecardDay.travelFromArrive);
						}
						if (timecardDay.travelToArrive != "") {
							timecardDay.travelToArrive = me.convertStandardTimeToMilitery(timecardDay.travelToArrive);
						}
					}

					var workStatusList = me.getStore('workStatusComboList');
					var isShowPensionGross = 0, isShowPensionUnits = 0;
					var workStatusIndex = workStatusList.findExact('workStatusDescription', timecardDay.workStatusDescription);
					if (workStatusIndex >= 0) {
						var workStatusRecord = workStatusList.getAt(workStatusIndex); 
						timecardDay.workStatus = workStatusRecord.get('workStatus');
						timecardDay.isDisallowInOutTimes = workStatusRecord.get('isDisallowInOutTimes');
						isShowPensionGross = workStatusRecord.get('isShowPensionGross');
						isShowPensionUnits = workStatusRecord.get('isShowPensionUnits');
					} else {
						timecardDay.workStatus = "";
						timecardDay.isDisallowInOutTimes = 0;
					}
					if (timecardDay.isDisallowInOutTimes) {
						timecardDay.timeIn = "";
						timecardDay.timeOut = "";
					}
					if (!isShowPensionGross) {
						timecardDay.pensionGross = "";
					}
					if (!isShowPensionUnits) {
						timecardDay.pensionUnits = "";
					}

					timecardDay.is111MpApproved = (timecardDay.is111MpApproved ? 1 : 0);

					// locationState
					var workLocationList = me.getStore('workLocationComboList');
					var workLocationIndex = workLocationList.findExact('projectLocationId', timecardDay.projectLocationId);
					if (workLocationIndex >= 0) {
						var workLocationRecord = workLocationList.getAt(workLocationIndex);
						timecardDay.workState = workLocationRecord.get('locationState');
						// timecardDay.projectLocationId = workLocationRecord.get('projectLocationId');
						timecardDay.locationId = workLocationRecord.get('locationId');
						timecardDay.geocode = workLocationRecord.get('geocode');
						timecardDay.locationCode = workLocationRecord.get('locationCode');
						if (me.crewTimecardData.employeeTypeName != 'W2' && me.crewTimecardData.employeeTypeName != 'CORP' && Helper.getEorId() == 1) {
							if (workLocationRecord.get('country') != 'US') {
								me.isForeignLocation = 'NRA Employees with Foreign Location is not allowed';
							}
						}
					} else {
						timecardDay.workState = "";
						timecardDay.projectLocationId = "";
						timecardDay.geocode = '';
						timecardDay.locationId = '';
						timecardDay.locationCode = crewTimecardData.locationCode;
					}

					// Job Title
					var jobTitleList = me.getStore('jobTitleComboList');
					var jobTitleIndex = jobTitleList.findExact('occupationCode', timecardDay.occupationCode);

					if (jobTitleIndex >= 0) {
						var jobTitleRecord = jobTitleList.getAt(jobTitleIndex);
						timecardDay.occupationCode = jobTitleRecord.get('occupationCode');
						timecardDay.occupationId = jobTitleRecord.get('occupationId');
						timecardDay.jobTitle = jobTitleRecord.get('jobTitle');
						if (me.crewTimecardData.employeeTypeName != 'W2' && me.crewTimecardData.employeeTypeName != 'CORP' && Helper.getEorId() == 1) {
							if (timecardDay.jobTitle.indexOf("FOREIGN") != -1) {
								me.isForeignTitle = 'NRA Employees with Foreign Title is not allowed';
							}
						}
					} else {
						timecardDay.occupationCode = "";
						timecardDay.occupationId = "";
						timecardDay.jobTitle = "";
						timecardDay.contractUnionScheduleOccupationId = "";
					}

					timecardDay.unionLocalId = crewTimecardData.unionLocalId;
					timecardDay.unionId = crewTimecardData.unionId;
					timecardDay.timecardHeaderId = crewTimecardData.timecardHeaderId;
					
					if (timecardDay.locationCode == " - HS" || timecardDay.locationCode == "HS - HS") {
						crewTimecardData.isHomeState = 1;
					}
					if (Ext.isNumeric(timecardDay.timeIn) && !Ext.isNumeric(timecardDay.timeOut)) {
						timecardDay.timeIn = "";
					}
					timecardDayList.push(timecardDay);
				}

				crewTimecardData.timecardDayList = timecardDayList;
                var newDayList = crewTimecardData.timecardDayList || [];
                // Find deleted records
                var deletedDates = [];
                Ext.Array.each(oldDayList, function(oldRec) {
                    var match = Ext.Array.findBy(newDayList, function(newRec) {
                        return newRec.timecardDayId === oldRec.timecardDayId;
                    });
                    // If record exists but marked deleted, or removed entirely
                    if (!match || (match && match.deleted === 1)) {
                        deletedDates.push(oldRec.gridDate);
                    }
                });
                crewTimecardData.deletedDates = deletedDates;
				if(!Ext.isEmpty(Helper.getCurrentClientData().hasPayPeriod) && Helper.getCurrentClientData().hasPayPeriod === 1
					&& !Ext.isEmpty(Helper.getCurrentClientData().payPeriodSOW) && Helper.getCurrentClientData().payPeriodSOW.toLowerCase() === 'Semi-monthly'.toLowerCase()) {
					var gridDates = timecardDayList.filter(function(p) { return p.deleted !== 1 && !Ext.isEmpty(p.workStatusDescription); }).map(function(p) { return p.gridDate; });
					if (!Ext.isEmpty(gridDates) && gridDates.length > 1) {
						gridDates.sort(function (a, b) {
								return a - b;
								});
						var inpt1= gridDates[0];
						var d1 = inpt1.split('-')[2];		
						var inpt2 = gridDates[gridDates.length - 1];
						var d2 = inpt2.split('-')[2];
						if(!((d1<=15 && d2<=15) || (d1>=16 && d2>=16) )){
							Helper.showMessage("Error", 'Work date must be within the semi-monthly pay period of either 1-15 or 16-EOM.', null, Ext.MessageBox.ERROR);
							return
						}	
					}
				}
				crewTimecardData.updateDatetime = me.crewTimecardData.updateDatetime;
				crewTimecardData.isStandardTime = activeVal;
				//console.log(timecardDayList);
				var change = false;
				for (var i = 0; i < timecardDayList.length; i++ ) {
					if (timecardDayList[i].gridConsecutiveDay != timecardDayList[i].gridConsecutiveDay) {
						change = true;
						break;
					}
				}

				if (change) {
					Ext.Msg.show({
						title : 'Confirm',
						msg : 'Are you sure you want to override day numbering?',
						buttons : Ext.Msg.YESNO,
						icon : Ext.Msg.QUESTION,
						fn : function(btn) {
							if (btn == 'yes') {
								// Override fields
								crewTimecardData.dayOverride = crewTimecardData.timecardDayList[0].gridDayNumber;// timecardDayList[i].gridDayNumber;
								crewTimecardData.isOverrideConsecutiveDay = 1;

							} else {
								crewTimecardData.dayOverride = 0;
								crewTimecardData.isOverrideConsecutiveDay = 0;
							}
							// Work start date validation
							var maxDate = new Date();
							var minDate = new Date();
							var workStartDate = new Date(me.lookupReference('startofWeekField').getValue());
							minDate.setDate(minDate.getDate() - 180);
							maxDate.setDate(maxDate.getDate() + 180);
							if (workStartDate > maxDate || workStartDate < minDate) {
								Ext.Msg.show({
									title : 'Confirm',
									msg : "Work Start Date is 6 months before/after the current date. Do you want to continue?",
									buttons : Ext.Msg.YESNO,
									icon : Ext.Msg.QUESTION,
									fn : function(btn) {
										if (btn === "yes") {
											me.saveCrewTimecard(crewTimecardData, 'crewTimecardController/saveOrUpdateCrewTimecard');
										}
									}
								});
							}
						}

					});
				} else {
					// Work start date validation
					var maxDate = new Date();
					var minDate = new Date();
					var workStartDate = new Date(me.lookupReference('startofWeekField').getValue());
					minDate.setDate(minDate.getDate() - 180);
					maxDate.setDate(maxDate.getDate() + 180);
					if (workStartDate > maxDate || workStartDate < minDate) {
						Ext.Msg.show({
							title : 'Confirm',
							msg : "Work Start Date is 6 months before/after the current date. Do you want to continue?",
							buttons : Ext.Msg.YESNO,
							icon : Ext.Msg.QUESTION,
							fn : function(btn) {
								if (btn === "yes") {
									me.saveCrewTimecard(crewTimecardData, 'crewTimecardController/saveOrUpdateCrewTimecard');
								}
							}
						});
					} else {
						me.saveCrewTimecard(crewTimecardData, 'crewTimecardController/saveOrUpdateCrewTimecard');
					}
				}
			} else {
				if (me.errorList != null && me.errorList.length > 0) {
					me.showErrors(me.errorList);
				}
				if (me.fringeStatus == 'fringeError') {
					Ext.MessageBox.hide();
					var fringeErrorWindow = Ext.create('CapsPay.view.timecard.fringe.FringeErrorWindow');
					var fringeErrorViewController = fringeErrorWindow.getController();

					var fringeErrorStore = fringeErrorViewController.getStore('fringeErrorList');
					fringeErrorStore.getProxy().setExtraParams({
						'timecardHeaderId' : hourcardDetail.timecardHeaderId
					});
					fringeErrorStore.load();
				} else {
					me.keepHourcardGrossList = null;
				}

			}
		} catch (e) {
			Ext.log.error(me.$className + ': Unhandled Exception: ', e.description || e.message);
			throw e;
		}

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

	checkNoOfDay : function(crewTimecardData) {
		var me = this;
		if (!Helper.isCommercialClient()) {
			var timecardDayList = me.getStore('timecardDayList');
			var numOfEnteredRows = 0;
			for (var i = 0; i < timecardDayList.getCount(); i++ ) {
				var record = timecardDayList.getAt(i);
				if (record.get('workStatusDescription') != null && record.get('workStatusDescription') != "") {
					numOfEnteredRows = numOfEnteredRows + 1;
				}
			}
			var allowPartail = true;
	
			if (me.lookupReference('jobTitleCombo').getSelectedRecord() != null) {
				if ((me.lookupReference('jobTitleCombo').getSelectedRecord().get('isExemptIndicator') == 0) && crewTimecardData.rateUnit == "W") {
					if (crewTimecardData.guaranteeDays > numOfEnteredRows) {
						me.lookupReference('allowPartialWorkWeekCheckBox').show();
						return true;
					} else {
						me.lookupReference('allowPartialWorkWeekCheckBox').hide();
						me.lookupReference('allowPartialWorkWeekCheckBox').setValue(false);
					}
				} else if ((me.lookupReference('jobTitleCombo').getSelectedRecord().get('isExemptIndicator') == 1) && crewTimecardData.rateUnit == "W") {
					if (crewTimecardData.guaranteeDays > numOfEnteredRows) {
						me.lookupReference('allowPartialWorkWeekCheckBox').show();
						Helper.showMessage('Error', 'Allow Partial Work should be Checked if No of days is less than Guaranteed Days', null, Ext.MessageBox.ERROR);
						allowPartail = me.checkIsAllowPartial();
						return allowPartail;
					} else {
						me.lookupReference('allowPartialWorkWeekCheckBox').hide();
						me.lookupReference('allowPartialWorkWeekCheckBox').setValue(false);
					}
				} else {
					me.lookupReference('allowPartialWorkWeekCheckBox').hide();
					me.lookupReference('allowPartialWorkWeekCheckBox').setValue(false);
				}
			}
			return allowPartail;
		} else {
			return true;
		}
	},
	
	checkIsAllowPartial : function() {
		var me = this;
		if (me.lookupReference('allowPartialWorkWeekCheckBox').getValue() != true) {
			return false;
		} else {
			return true;
		}
	},
	
	checkNoOfDayValidation : function(crewTimecardData) {
		var me = this;
		var timecardDayList = me.getStore('timecardDayList');
		var numOfEnteredRows = 0;
		for (var i = 0; i < timecardDayList.getCount(); i++ ) {
			var record = timecardDayList.getAt(i);
			if (record.get('workStatusDescription') != null && record.get('workStatusDescription') != "") {
				numOfEnteredRows = numOfEnteredRows + 1;
			}
		}
		if (me.lookupReference('jobTitleCombo').getSelectedRecord() != null) {
			if ((me.lookupReference('jobTitleCombo').getSelectedRecord().get('isExemptIndicator') == 0) && crewTimecardData.rateUnit == "W") {
				if (crewTimecardData.guaranteeDays > numOfEnteredRows) {
					if (!me.lookupReference('allowPartialWorkWeekCheckBox').getValue()) {
						me.checkAllowPartial = 1;
					}
				} 
			}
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

	saveCrewTimecard : function(crewTimecardData, url) {
		// write code here to save crewtimecard
		var me = this;
		crewTimecardData.isClientUser = Helper.isClientUser() == true ? 1 : 0;
		if(crewTimecardData.timecardHeaderId == null ||  crewTimecardData.timecardHeaderId == undefined || crewTimecardData.timecardHeaderId == 0){
			if(crewTimecardData.isClientUser ==1){
				crewTimecardData.source = 'CapsPay-Ext';
			}else{
				crewTimecardData.source = 'CapsPay-Int';
			}
		}
		Helper.showProgressWin('Computing...', 'Please wait...');
		Ext.Ajax.request({
			url : url,
			timeout : 460000, // 120 seconds
			method : 'POST',
			jsonData : crewTimecardData,
			success : function(response) {
				try {
					// reseting the modified records on save
					var errorList = [];
					me.errorList = null;
					me.requestType = null;
					var isMsgBoxHidden = false;
					var minWageMessage = 'MINIMUM WAGE RATES MAY NOT MEET GUIDELINES (SUCH RATES DIFFER BASED ON EMPLOYER SIZE AND SPECIFIC WORK LOCATION). IT IS THE COMMON LAW EMPLOYERS RESPONSIBILITY TO ENSURE APPROPRIATE MINIMUM WAGE RATES ARE PAID.' 
						+ '\n' + 'PLEASE CONTACT CAPS DIRECTLY SHOULD YOU NEED ANY MODIFICATIONS. PROCEEDING WITH THE DEFAULT RATE ASSUMES THE COMMON LAW EMPLOYERS ACKNOWLEDGEMENT AND LIABILITY.';
					var exemptWageMessage = 'THE PROVIDED RATE MAY NOT MEET REQUIREMENTS FOR EXEMPT POSITIONS (SUCH MINIMUMS DIFFER BASED ON EMPLOYER WORK LOCATION AND OTHER FACTORS). IT IS THE COMMON LAW EMPLOYERS RESPONSIBILITY TO ENSURE APPROPRIATE MINIMUM RATES ARE PAID FOR EXEMPT POSITIONS.'
						+ '\n' + 'PLEASE CONTACT CAPS DIRECTLY SHOULD YOU NEED ANY MODIFICATIONS. PROCEEDING WITH THE PROVIDED RATE ASSUMES THE COMMON LAW EMPLOYERS ACKNOWLEDGEMENT AND LIABILITY.';
					var responseObj = Ext.decode(response.responseText);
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
						if (!Helper.isCommercialClient()) {
							me.checkNoOfDayValidation(responseObj);
							if (me.checkAllowPartial == 1) {
								me.checkAllowPartial = 0;
								errorList.push('Allow Partial Work should be Checked if No of days is less than Guaranteed Days');
							}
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
						// Helper.showMessage('Error', responseObj.errorMessage, null, Ext.MessageBox.ERROR);
						if (responseObj.isRequiredHireLocation == 1) {
							me.lookupReference('hireLocationCombo').show();
						}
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
					} else {
						if (!Helper.isCommercialClient()) {
							me.checkNoOfDayValidation(responseObj);
						}
					}
					
					if (responseObj.isSucces == 1) {
						// set compute flag to auto refresh timecard screen
						Helper.setComputeFlag(true);
						me.isExternalUser = 0;
						me.expenseList = [];
						me.tempDeductionList = [];
						me.isStartOfWeekChanged = 0;
						me.crewTimecardData = responseObj;
						me.timecardHeaderId = me.crewTimecardData.timecardHeaderId;
					//	Helper.saveAPILog('SaveOrUpdateCrewTimecard', 'Success',"TimecardHeaderId: " + me.timecardHeaderId ,Helper._loginData!==undefined?Helper._loginData.userId:"");
						if (Helper.isClientUser() && Helper.isCommercialClient()) {
							me.showTotalFlag = 0;
							if (responseObj.isCalcError != 1) {
								me.onPrintBtnClick();
							}
						} else {
							me.showTotalFlag = 1;
							if(responseObj.messageList.length == 1){
								if(responseObj.messageList[0].message == "PLEASE ENTER IN/OUT TIMES FOR NON EXEMPT EMPLOYEES"){
									me.showTotalFlag = 0;
									
								}
							}
						}
						
						// load crew timecard
						if(responseObj.messageList.length == 0){
							me.loadTimecard(responseObj, "Read");
						}else if(!(responseObj.messageList[0].message == "PLEASE ENTER IN/OUT TIMES FOR NON EXEMPT EMPLOYEES"
									|| responseObj.messageList[0].message.includes("YOU MUST NOT ENTER ANY TIMES ON TRAVEL DAYS"))){
							me.loadTimecard(responseObj, "Read");
						}
						me.lookupReference('textIdReference').setValue(responseObj.textId);
						me.loadWorkLocations();  
						if (me.crewTimecardData.fringeStatus == 'fringeError') {
							Ext.MessageBox.hide();
							var fringeErrorWindow = Ext.create('CapsPay.view.timecard.fringe.FringeErrorWindow');
							var fringeErrorViewController = fringeErrorWindow.getController();

							var fringeErrorStore = fringeErrorViewController.getStore('fringeErrorList');
							fringeErrorStore.getProxy().setExtraParams({
								'timecardHeaderId' : me.crewTimecardData.timecardHeaderId
							});
							fringeErrorStore.load(function(records, operation, success) {
                                if (success) {
                                    if (fringeErrorStore.getCount() > 0) {
                                        for (var i=0; i<fringeErrorStore.data.length; i++) {
                                            if (fringeErrorStore.getAt(i).get('computeMessage').indexOf('home plan') > 0) {
                                                fringeErrorStore.splice(i,1);
                                            }
                                            if (fringeErrorStore.data.items[i].get('computeMessage').indexOf('is expired. Please select another job title') > 0) {
		                                        fringeErrorStore.data.splice(i,1);
		                                        i--;
			                                 }
                                        }
                                    }
                                }
                            });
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
	onReimbursementsBtnClick : function(btn) {
		var me = this;
		var timecardDayDataList = [];
		var workedDates = [];
		try {
			var expenseView = null;
			expenseView = Ext.create('CapsPay.view.timecard.expense.Expense');
			var expenseViewController = expenseView.getController();
			expenseViewController.crewTimecardController = me;
			expenseViewController.isClientProdJobNumSetupExists = me.isClientProdJobNumSetupExists;
			var timecardDayDataList = me.getStore('timecardDayList');
			for (var i = 0; i < timecardDayDataList.getCount(); i++ ) {
				var timecardDayRecord = timecardDayDataList.getAt(i);
				if ((timecardDayRecord.get('workStatusDescription')  && timecardDayRecord.get('workStatusDescription').length > 0)
					|| (timecardDayRecord.get('timeOut') != null && timecardDayRecord.get('timeOut') != "" && me.getFloatValue(timecardDayRecord.get('timeOut')) != 0)) {
					var gridDate =  Ext.Date.parse(timecardDayRecord.get('gridDate'), 'Y-m-d');
					var workDate = Ext.Date.format(gridDate, 'm/d/y');
					workedDates.push(workDate);
				}
			}
			expenseViewController.workDates = workedDates;
            var rawDate = me.lookupReference('startofWeekField').getValue();
            expenseViewController.startOfWeek = Ext.Date.format(rawDate, 'Y-m-d');
            //expenseViewController.startOfWeek = me.crewTimecardData.startOfWeek;
			expenseView.show();
			expenseViewController.timecardHeaderId = me.crewTimecardData.timecardHeaderId;
			expenseViewController.contractId = me.crewTimecardData.contractId;
			// expenseViewController.employeeGross = me.crewTimecardData.totalEmployeeGross
			expenseViewController.batchStatus = me.crewTimecardData.batchStatus;
			expenseViewController.isNegativeTimeCard = me.isNegativeTimeCard;
            expenseViewController.eorEmployeeId = me.crewTimecardData.eorEmployeeId;
			var expDate = me.getLastWorkedDate();
			if (expDate == null || expDate == '') {
				expDate = me.crewTimecardData.startOfWeek;
			}
			expenseViewController.defaultExpenseDate = expDate;
			// set default expense date
			expenseViewController.lookupReference('expenseDateField').setValue(expenseViewController.defaultExpenseDate);
			expenseViewController.lookupReference('locationCombo').setValue(me.crewTimecardData.projectLocationId);
			expenseViewController.lookupReference('clientProdjobNumberCombo').setValue(me.lookupReference('clientProdJobNumberCombo').getValue());
			if (Helper.getClientType() != 'COMMERCIAL') {
				var trackingkeyValue = {
					tk1Name : me.lookupReference('tk1Name').getValue(),
					tk2Name : me.lookupReference('tk2Name').getValue(),
					tk3Name : me.lookupReference('tk3Name').getValue(),
					tk4Name : me.lookupReference('tk4Name').getValue(),
					tk5Name : me.lookupReference('tk5Name').getValue(),
					tk6Name : me.lookupReference('tk6Name').getValue(),
					tk7Name : me.lookupReference('tk7Name').getValue(),
					tk8Name : me.lookupReference('tk8Name').getValue(),
					tk9Name : me.lookupReference('tk9Name').getValue(),
					tk10Name : me.lookupReference('tk10Name').getValue()
				};
				expenseViewController.setDefaultTrackingKeyValues = trackingkeyValue;
				expenseViewController.lookupReference('tk1Name').setValue(trackingkeyValue.tk1Name);
				expenseViewController.lookupReference('tk2Name').setValue(trackingkeyValue.tk2Name);
				expenseViewController.lookupReference('tk3Name').setValue(trackingkeyValue.tk3Name);
				expenseViewController.lookupReference('tk4Name').setValue(trackingkeyValue.tk4Name);
				expenseViewController.lookupReference('tk5Name').setValue(trackingkeyValue.tk5Name);
				expenseViewController.lookupReference('tk6Name').setValue(trackingkeyValue.tk6Name);
				expenseViewController.lookupReference('tk7Name').setValue(trackingkeyValue.tk7Name);
				expenseViewController.lookupReference('tk8Name').setValue(trackingkeyValue.tk8Name);
				expenseViewController.lookupReference('tk9Name').setValue(trackingkeyValue.tk9Name);
				expenseViewController.lookupReference('tk10Name').setValue(trackingkeyValue.tk10Name);
			}

			if (me.crewTimecardData.timecardHeaderId == null || me.crewTimecardData.timecardHeaderId == 0) {
				if (me.expenseList.length > 0) {
					expenseViewController.getStore('timecardExpenseList').loadData(me.expenseList);
				}
			} else if (me.crewTimecardData.timecardHeaderId > 0) {
				expenseViewController.getExpenseList(me.crewTimecardData.timecardHeaderId);
				if (me.isOpen(me.crewTimecardData.batchStatus) && Permission.isUserAuthorized("PcWorkBatch",null)) {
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
	
	setDefaultTrackingKeyValues : function() {
		var me = this;
		if (Helper.getClientType() != 'COMMERCIAL') {
			var trackingkeyValues = {
				tk1Name : me.lookupReference('tk1Name').getValue(),
				tk2Name : me.lookupReference('tk2Name').getValue(),
				tk3Name : me.lookupReference('tk3Name').getValue(),
				tk4Name : me.lookupReference('tk4Name').getValue(),
				tk5Name : me.lookupReference('tk5Name').getValue(),
				tk6Name : me.lookupReference('tk6Name').getValue(),
				tk7Name : me.lookupReference('tk7Name').getValue(),
				tk8Name : me.lookupReference('tk8Name').getValue(),
				tk9Name : me.lookupReference('tk9Name').getValue(),
				tk10Name : me.lookupReference('tk10Name').getValue()
			};
			
		}
	},
	
	getLastWorkedDate : function() {
		var me = this;
		try {
			var gridDate = '';
			var timecardDayList = me.lookupReference('crewTimecardGrid').getStore();
			for (var i = 0; i < timecardDayList.getCount(); i++ ) {
				var timecardDayRecord = timecardDayList.getAt(i);
				if ((timecardDayRecord.get('workStatusDescription') != null && timecardDayRecord.get('workStatusDescription').length > 0)
						|| (timecardDayRecord.get('timeOut') != null && timecardDayRecord.get('timeOut') != "" && me.getFloatValue(timecardDayRecord.get('timeOut')) != 0)) {
					gridDate = timecardDayRecord.get('gridDate');
				}
			}
			return gridDate;
		} catch (e) {
			Ext.log.error(me.$className + ': Unhandled Exception: ', e.description || e.message);
			throw e;
		}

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
					me.loadExistingTimecard(me.timecardHeaderId, me.timecardType, "Refresh");
				} else {
					return;
				}
			}

		});
	},
	onSaveOnlyBtnClick : function(btn) {

	},
	onTotalsBtnClick : function(btn) {
		var me = this;
		me.showTotals();
	},

	showTotals : function() {
		var me = this;
		try {
			var totalsWindow = Ext.create('CapsPay.view.timecard.total.TimecardTotal');
			// totalsWindow.setPosition(100, 200, true);
			if (me.crewTimecardData.totalList.length > 0) {
				var crewTimecardTotal = me.crewTimecardData.totalList;
				var totalsGrid = Ext.ComponentQuery.query('#totalsGrid', totalsWindow)[0];
				var totalsStore = totalsGrid.getStore();
				totalsStore.removeAll();
				for (var i = 0; i < crewTimecardTotal.length; i++ ) {
					if (crewTimecardTotal[i].valueField != null) {
						totalsStore.add({
							'keyField' : crewTimecardTotal[i].keyField,
							'valueField' : crewTimecardTotal[i].valueField
						});
					}
				}
			}
		} catch (e) {
			Ext.log.error(me.$className + ': Unhandled Exception: ', e.description || e.message);
			throw e;
		}
	},

	onDetailsBtnClick : function(btn) {
		var me = this;
		me.showDetails();
	},
	showDetails : function() {
		var me = this;
		var detailsWindow = Ext.create('CapsPay.view.timecard.detail.TimecardDetail');
		if (me.crewTimecardData != null && me.crewTimecardData.timecardHeaderId != null && me.crewTimecardData.timecardHeaderId > 0) {
			var timecardDetailController = detailsWindow.getController();
			timecardDetailController.timecardHeaderId = me.crewTimecardData.timecardHeaderId;
			timecardDetailController.getDetails(me.crewTimecardData.timecardHeaderId);
		}

	},
	onW4InfoBtnClick :function(btn) {
		var me = this;
		var eorEmployeeId = me.crewTimecardData.eorEmployeeId;
		var currentEmployee = me.crewTimecardData.lastName + ', ' + me.crewTimecardData.firstName;
		var w4InfoWindow = Ext.create('CapsPay.view.timecard.w4info.W4Info');
		if (me.crewTimecardData != null && eorEmployeeId != null) {
			var timecardW4InfoController = w4InfoWindow.getController();
			timecardW4InfoController.eorEmployeeId = eorEmployeeId;
			timecardW4InfoController.currentEmployee = currentEmployee;
			timecardW4InfoController.getW4InfoDetails(eorEmployeeId, currentEmployee);
		}
	},
	onRulesBtnClick : function(btn) {
		var me = this;
		me.showRules();
	},
	showRules : function() {
		var me = this;
		try {
			var rulesWindow = Ext.create('CapsPay.view.timecard.RulesWindow');
			if (me.crewTimecardData != null && me.crewTimecardData.timecardHeaderId != null && me.crewTimecardData.timecardHeaderId > 0) {
				var rulesGrid = Ext.ComponentQuery.query('#rulesGrid', rulesWindow)[0];
				var rulesStore = rulesGrid.getStore();
				rulesStore.removeAll();

				if (me.crewTimecardData.contractName != null && !Ext.isEmpty(me.crewTimecardData.contractName)) {
					rulesStore.add({
						'ruleName' : 'Contract - ' + me.crewTimecardData.contractName + ", Schedule - " + me.crewTimecardData.scheduleCode
					});
				} else {
					rulesStore.add({
						'ruleName' : 'Contract - None'
					});
				}

				var timecardDayList = me.getStore('timecardDayList');
				// var totalWindow = Ext.create('CapsPay.view.mainview.batch.timecards.hourtimecard.TotalWindow');
				if (timecardDayList.getCount() > 0) {
					timecardDayList.each(function(record) {
						if (record.get('cdRuleName') != null && !Ext.isEmpty(record.get('cdRuleName')) && record.get('cdRuleName').toUpperCase() != 'NONE') {
							rulesStore.add({
								'ruleName' : Ext.util.Format.date(record.get('gridDate') + ' ', 'm-d') + ' - CD Rule - ' + record.get('cdRuleName')
							});
						}
						if (record.get('otRuleName') != null && !Ext.isEmpty(record.get('otRuleName')) && record.get('otRuleName').toUpperCase() != 'NONE') {
							var dayCode = record.get('gridDayNumber');
							if (record.get('isHoliday')) {
								dayCode = 'H';
							}
							rulesStore.add({
								'ruleName' : Ext.util.Format.date(record.get('gridDate') + ' ', 'm-d') + '(' + dayCode + ') - OT Rule - ' + record.get('otRuleName')
							});
						}
						if (record.get('mpRuleName') != null && !Ext.isEmpty(record.get('mpRuleName'))) {
							rulesStore.add({
								'ruleName' : Ext.util.Format.date(record.get('gridDate') + ' ', 'm-d') + ' - MP Rule - ' + record.get('mpRuleName')
							});
						}
						if (record.get('npRuleName') != null && !Ext.isEmpty(record.get('npRuleName'))) {
							rulesStore.add({
								'ruleName' : Ext.util.Format.date(record.get('gridDate') + ' ', 'm-d') + ' - NP Rule - ' + record.get('npRuleName')
							});
						}
						if (record.get('rvRuleName') != null && !Ext.isEmpty(record.get('rvRuleName')) && record.get('rvRuleName').toUpperCase() != 'NONE' && record.get('rvRuleName').toUpperCase() != 'N/A') {
							rulesStore.add({
								'ruleName' : Ext.util.Format.date(record.get('gridDate') + ' ', 'm-d') + ' - RV Rule - ' + record.get('rvRuleName')
							});
						}
						if (record.get('codRuleName') != null && !Ext.isEmpty(record.get('codRuleName')) && record.get('codRuleName').toUpperCase() != 'NONE' && record.get('codRuleName').toUpperCase() != 'N/A') {
							rulesStore.add({
								'ruleName' : Ext.util.Format.date(record.get('gridDate') + ' ', 'm-d') + ' - COD Rule - ' + record.get('codRuleName')
							});
						}
						if (record.get('sohRuleName') != null && !Ext.isEmpty(record.get('sohRuleName')) && record.get('sohRuleName').toUpperCase() != 'NONE') {
							rulesStore.add({
								'ruleName' : Ext.util.Format.date(record.get('gridDate') + ' ', 'm-d') + ' - SOH Rule - ' + record.get('sohRuleName')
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
	onOverrideBtnClick : function(btn) {
		var me = this;
		var timecardHeaderId = me.crewTimecardData.timecardHeaderId;
		var timecardView = Ext.ComponentQuery.query('batch-timecard')[0];
		var timecardController = timecardView.getController();
		timecardController.closeTimecardScreenIfExists();
		// open hourcard view
		timecardController.openTimecard(timecardHeaderId, timecardHeaderId, Helper.getBatchId(), "HRC", "", 0);
		var hourcardView = Ext.ComponentQuery.query('batch-hourtimecard')[0];
		var hourcardController = hourcardView.getController();
		Helper.showProgressWin('Loading...', 'Please wait...');
		// hourcardController.lookupReference('revertToCrewButton').show();
		hourcardController.loadHourcardOverrideDetails(timecardHeaderId, "Open", hourcardController);
	},

	/*
	 * onSplitPercentBtnClick : function (btn) { }, onSplitUnitsBtnClick : function (btn) { },
	 */

	onFringesBtnClick : function(btn) {
		var me = this;
		if (me.crewTimecardData != null && me.crewTimecardData.timecardHeaderId != null && me.crewTimecardData.timecardHeaderId >= 0) {
			var fringeView = Ext.create('CapsPay.view.timecard.fringe.Fringe');
			fringeView.getController().timecardHeaderId = me.crewTimecardData.timecardHeaderId;
			fringeView.getController().isShowEmployeeFringes = 1;
			fringeView.getController().getFringeList(1);
		}
	},
	onRecalcFringesBtnClick : function(btn) {
		var me = this;

		var calculateAccruals = true;
		if (me.crewTimecardData.batchType != null && me.crewTimecardData.batchType.toUpperCase() == 'ACCR-PAYOUT') {
			calculateAccruals = false;
		}
		var params = {
			'batchId' : me.crewTimecardData.batchId,
			'timecardHeaderId' : me.crewTimecardData.timecardHeaderId,
			'userId' : Helper.getLoginUserId(),
			'calculateAccruals' : calculateAccruals
		};

		me.recalculateFringes('crewTimecardController/recalculateFringes', params);
	},

	recalculateFringes : function(serviceUrl, paramsObject) {
		var me = this;
		Ext.Ajax.request({
			url : serviceUrl,
			timeout : 360000, // 120 seconds
			method : 'GET',
			params : paramsObject,
			// jsonData : formValues,
			success : function(response) {
				try {
					var result = Ext.decode(response.responseText);
					if (!result.fringeSuccess || (result.errorMessage != null && result.errorMessage.length > 1)) {
						if (result.errorMessage != null && result.errorMessage.length > 1) {
							Helper.showMessage("Error", "Timecard has errored before. Please compute it again.", null, Ext.MessageBox.ERROR);
						} else if (!result.fringeSuccess) {
							var fringeErrorWindow = Ext.create('CapsPay.view.timecard.fringe.FringeErrorWindow');
							var fringeErrorViewController = fringeErrorWindow.getController();

							var fringeErrorStore = fringeErrorViewController.getStore('fringeErrorList');
							fringeErrorStore.getProxy().setExtraParams({
								'timecardHeaderId' : me.crewTimecardData.timecardHeaderId
							});
							fringeErrorStore.load();
						}
					} else {
						me.crewTimecardData.totalList = result.totalList;
						me.showTotals();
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

	onDeductionsBtnClick : function(btn) {
		var me = this;
		var deductionView = null;
		deductionView = Ext.create('CapsPay.view.timecard.deduction.Deduction');
		var deductionController = deductionView.getController();
		deductionController.timecardController = me;

		deductionController.timecardHeaderId = me.crewTimecardData.timecardHeaderId;
		deductionController.batchStatus = me.crewTimecardData.batchStatus;
		deductionController.isNegativeTimeCard = me.isNegativeTimeCard;
		var expDate = me.getLastWorkedDate();
		if (expDate == null || expDate == '') {
			expDate = me.crewTimecardData.startOfWeek;
		}
		deductionController.defaultDeductionDate = expDate;

		if (me.crewTimecardData.timecardHeaderId == null || me.crewTimecardData.timecardHeaderId == 0) {
			if (me.tempDeductionList.length > 0) {
				deductionController.getStore('timecardDeductionList').loadData(me.tempDeductionList);
			}
		} else if (me.crewTimecardData != null && me.crewTimecardData.timecardHeaderId != null && me.crewTimecardData.timecardHeaderId > 0) {
			deductionController.getDeductionList(me.crewTimecardData.timecardHeaderId);
			if (me.isOpen(me.crewTimecardData.batchStatus) && Permission.isUserAuthorized("PcWorkBatch",null)) {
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
	onAllocationsBtnClick : function(btn) {

	},
	onSickVacationBtnClick : function(btn, pressed) {
		var me = this;
		me.showHideSickVacationColumns(pressed);
	},
	showHideSickVacationColumns : function(pressed) {
		var me = this;
		me.lookupReference('sickOrVacationColumn').setHidden(!pressed);
		me.lookupReference('sickOrVacationHoursColumn').setHidden(!pressed);
	},
	onHelpBtnClick : function(btn) {

	},
	onDuplicateEmployeeToFollowingWeekBtnClick : function(btn) {
		var me = this;
		me.requestType = "NewTimesSameEmployee";
		me.getNewTimecardSameEmployeeToFollowingWeek();

	},
	
	getNewTimecardSameEmployeeToFollowingWeek : function() {
		var me = this;
		try {
			Helper.showProgressWin('Loading...', 'Please wait...');
			var eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
			var extraParams = {
				'eorId' : eorId.getValue(),
				'clientId' : Helper.getCurrentClientData().clientId,
				'projectId' : Helper.getCurrentProjectData().projectId,
				'batchId' : Helper.getBatchId(),
				'sscn' : me.lookupReference('ssnField').getValue(),// selectedRecord.get('ssn'),
				'eorEmployeeId' : me.lookupReference('eorEmployeeIdField').getValue(), //selectedRecord.get('eorEmployeeId'),
				'timecardHeaderId' : null,
				'timecardType' : Helper.getTimecardType(),
				'isExternalUser' : (Helper.isClientUser() || Helper.isExternalUser()) ? 1 : 0
			};
			var storeObject = Helper.getStoreObject("crewTimecardController/getCrewTimecardDefaultsSettingBySsn", 'CapsPay.model.timecard.CrewTimecard', extraParams, false);
			storeObject.load(function(records, operation, success) {
				if (success) {
					if (operation._response.responseText != "") {
						
						var crewTimecardData = Ext.decode(operation._response.responseText);
						me.crewTimecardData = crewTimecardData;
						var timecardHeaderData = me.lookupReference('timecardHeaderPanel').getValues();
						delete timecardHeaderData.lastName;
						delete timecardHeaderData.firstName;
						delete timecardHeaderData.ssn;
						Ext.apply(me.crewTimecardData, timecardHeaderData);
						// load crew timecard
						me.loadHeaderDetail(me.crewTimecardData, 'Read');
						me.isClientProdJobNumSetupExists  = crewTimecardData.isClientProdJobNumSetupExists;
						me.isUnionAndMpApproved(me.crewTimecardData.unionLocalId);
					}

				}
			});
		} catch (e) {
			Ext.MessageBox.hide();
			Ext.log.error(me.$className + ': Unhandled Exception: ', e.description || e.message);
			throw e;
		}
	},
	
	getFollowingStartDate: function() {
		var me = this;
		var startofWeekField = me.lookupReference('startofWeekField');
		
		if (startofWeekField) {							
			var startDate = Ext.Date.parse(startofWeekField.getRawValue(), 'm/d/Y');
			startDate = Ext.isDate(startDate) ? startDate : Ext.Date.parse(me.crewTimecardData.startOfWeek, 'Y-m-d');				
			if (Ext.isDate(startDate)) {	
				startDate = Ext.Date.add(startDate, Ext.Date.DAY, 7);
				return startDate;
			} else {
				Ext.Msg.show({
					title : 'Invalid Start of Week',
					msg : "Invalid start of week, please enter a valid date to continue ",
					buttons : Ext.Msg.OK,
					icon : Ext.Msg.WARNING,
					fn : function(btn) {
						if (btn == 'ok' && startofWeekField) {
							startofWeekField.focus(true);							
						}
					}
				});
			} 
		}		
	},
	
	onInputNextTimecardBtnClick : function(btn) {
		var me = this;
		me.lookupReference('timecardHeaderPanel').reset();
		me.lookupReference('textIdReference').setValue(null);
		if (me.crewTimecardData) {
			me.crewTimecardData.timecardHeaderId = null;			
		}
		if (Helper.getClientType() == "COMMERCIAL") {
			me.lookupReference('jobTitleCombo').getStore().removeAll();
		}
		me.timecardHeaderId = null;
		me.inputNextTimecard = 1;
		me.showEmployeeSearchWindow();
		me.requestType = "NewTimesNewEmployee";

		/** *Time Card Grid default column setting Start** */
		/*
		 * if (Helper.getClientType() == "COMMERCIAL") {
		 *//** *default setting for Commercials client ** */
		/*
		 * me.initializeDefaultColumns(true, false, false); } else { if (Helper.isVenue(Helper.getClientType(), Helper.getTimecardType())) {
		 *//** *default setting for Venue client and venue timecard type ** */
		/*
		 * me.initializeDefaultColumns(false, true, false); } else {
		 *//** *default setting for others ** */
		/*
		 * me.initializeDefaultColumns(false, false, true); } }
		 */
		/** *end of Time Card Grid default column setting Start ** */
		me.setTrackingKeysColumn();
	},
	
	onDuplicateEmployeeAndTimesToFollowingWeekBtnClick : function(btn) {
		var me = this;
		me.timecardHeaderId = null;
		me.lookupReference('timecardHeaderId').setValue(null);
		me.lookupReference('textIdReference').setValue(null);
		if (me.crewTimecardData) {
			me.crewTimecardData.timecardHeaderId = null;
		}
		
		me.requestType = "CopyTimesSameEmployee";		
		
		// Increment Start Date by 1 Week
		var startOfWeekField = me.lookupReference('startofWeekField');
		var followingStartDate = me.getFollowingStartDate();
			
		if (Ext.isDate(followingStartDate)) {
			startOfWeekField.setValue(followingStartDate);
			me.setGridDates(startOfWeekField);
			var timecardDayListStore = me.getStore('timecardDayList');
			for (var i = 0; i < timecardDayListStore.getCount(); i++ ) {
				var record = timecardDayListStore.getAt(i);
				record.set('timecardDayId', 0);
				record.commit();
			}
			me.lookupReference('notesField').setValue('');
			me.lookupReference('estimatedGrossField').setValue('0.00');
			me.lookupReference('employeeGrossField').setValue('0.00');
			me.lookupReference('computedByInfoLbl').setValue('');
			me.lookupReference('createdByInfoLbl').setValue('');
			me.lookupReference('createdTabSeperator').hide();
		}
		
	},
	
	onRetainTimesForNextTimecardBtnClick : function(btn) {
		var me = this;
		me.timecardHeaderId = null;
		me.retainTimesForNextTimecard = 1;
		me.lookupReference('textIdReference').setValue(null);
		// Clearing out these fields, as it was retained for the new employee.
		var lastNameTextField = me.lookupReference('lastNameTextField');
		var firstNameTextField = me.lookupReference('firstNameTextField');
		if (lastNameTextField && !Ext.isEmpty(lastNameTextField.value)) {
			lastNameTextField.setValue('');		
		}
		if (firstNameTextField && !Ext.isEmpty(firstNameTextField.value)) {
			firstNameTextField.setValue('');		
		}
		if (me.crewTimecardData) {
			me.crewTimecardData.timecardHeaderId = null;
		}
		me.showEmployeeSearchWindow();
		me.requestType = "CopyTimesNewEmployee";
	},

	showEmployeeSearchWindow : function(requestType) {
		var me = this;
		var eorEmployeeSearchView = Ext.create('CapsPay.view.common.eoremployeesearch.EorEmployeeSearch');
		eorEmployeeSearchView.getController().parentViewController = me;
		eorEmployeeSearchView.getController().lookupReference('empSearchCombo').setValue('SSN');
		eorEmployeeSearchView.getController().lookupReference('txtSSN').focus();
		if (Helper.isClientUser()) {
			eorEmployeeSearchView.getController().lookupReference('empSearchCombo').hide();
			eorEmployeeSearchView.getController().lookupReference('txtSSN').focus();
		}
		// Removing the existing records
		var eorEmployeeExternalSearchStore = me.getStore('eorEmpolyeeExternalSearchList');
		if (eorEmployeeExternalSearchStore.getCount() != 0) {
			eorEmployeeExternalSearchStore.removeAll();
		}
		
		
	},

	renderPunchTimes : function(value, metaData, record) {
		var me = this;
		var dataIndex = metaData.column.dataIndex;
		var toggle = this.lookupReference('crewTimeFormatToggle');
		var activeVal = toggle ? toggle.getValue() : null;
		if (Ext.isArray(activeVal)) activeVal = activeVal[0];
		try {
			if (Helper.getClientType() == 'VENUE' || (Helper.getCurrentClientData().isAllowEmployeePunch != null ? Helper.getCurrentClientData().isAllowEmployeePunch : 0) == 1) {
				var color = 0;

				if (value != null) {
					var punchTimeIn = (record.get('punchTimeIn') != null && record.get('punchTimeIn') != '') ? record.get('punchTimeIn') : 0;
					var punchTimeOut = (record.get('punchTimeOut') != null && record.get('punchTimeOut') != '') ? record.get('punchTimeOut') : 0;
					/*
					 * var timeIn = (record.get('timeIn') != null && record.get('timeIn') != '') ? record.get('timeIn') : 0 ; var timeOut = (record.get('timeOut') != null && record.get('timeOut') != '') ? record.get('timeOut') : 0 ; var meal1TimeIn = (record.get('meal1TimeIn') !=
					 * null && record.get('meal1TimeIn') != '') ? record.get('meal1TimeIn') : 0 ; var meal1TimeOut = (record.get('meal1TimeOut') != null && record.get('meal1TimeOut') != '') ? record.get('meal1TimeOut') : 0 ;
					 */
					var punchTimeMeal1In = (record.get('punchTimeMeal1In') != null && record.get('punchTimeMeal1In') != '') ? record.get('punchTimeMeal1In') : 0;
					var punchTimeMeal1Out = (record.get('punchTimeMeal1Out') != null && record.get('punchTimeMeal1Out') != '') ? record.get('punchTimeMeal1Out') : 0;

					if ((dataIndex == "timeIn" && value == punchTimeIn && (punchTimeIn > 0 || punchTimeOut > 0)) || (dataIndex == "timeOut" && value == punchTimeOut) || (dataIndex == "meal1TimeOut" && value == punchTimeMeal1Out)
						|| (dataIndex == "meal1TimeIn" && value == punchTimeMeal1In)) {
						color = 1;
					} else {
						if ((dataIndex == "timeIn") || (dataIndex == "timeOut") || (dataIndex == "meal1TimeOut") || (dataIndex == "meal1TimeIn")) {
							color = 2;
						} else {
							if ((dataIndex == "timeIn" && value != punchTimeIn && punchTimeIn > 0) || (dataIndex == "timeOut" && value != punchTimeOut && punchTimeOut > 0) || (dataIndex == "meal1TimeOut" && value != punchTimeMeal1In && punchTimeMeal1In > 0)
								|| (dataIndex == "meal1TimeIn" && value != punchTimeMeal1In && punchTimeMeal1In > 0)) {
								color = 2;
							}
						}
					}

					if (color == 1) {
						return "<b style=\"font-weight: bold; color: blue;\">" + me.formatAsClock(value) + "</b>";
					} else {
						if (color == 2) {
							return "<b style=\"font-weight: bold; color: red;\">" + value + "</b>";

						} else {
							return value;
						}
					}
				} else {
					return "";
				}
			} else {
				if (activeVal == 1) {
					return me.formatAsClock(value);
				} else {
					return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
				}
			}
		} catch (e) {
			Ext.log.error(me.$className + ': Unhandled Exception: ', e.description || e.message);
			throw e;
		}
	},

	renderPunchTimesNDB : function(value, metaData, record) {
		var me = this;
		var dataIndex = metaData.column.dataIndex;
		var toggle = this.lookupReference('crewTimeFormatToggle');
		var activeVal = toggle ? toggle.getValue() : null;
		if (Ext.isArray(activeVal)) activeVal = activeVal[0];
		try {
			if (activeVal == 1) {
				return me.formatAsClock(value);
			} else {
				return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
			}
		} catch (e) {
			Ext.log.error(me.$className + ': Unhandled Exception: ', e.description || e.message);
			throw e;
		}
	},

	// timecard day grid code
	beforeTimecardDayEdit : function(editor, context, eOpts) {
		var me = this;
		var isFinalized = Helper.getInvoiceGroupFinalizeStatusByBatchId(Helper.getBatchId());
		var field = context.field;
		if (!me.isEditable) {
			// dont allow user to edit if batch is not open state
			if (Permission.getIsMasterAdmin() || Permission.isUserAuthorized('CcEditSaveCostCodes_RW', null)){
				if((field =="tk1Value" || field =="tk2Value" || field =="tk3Value" || field =="tk4Value" || field =="tk5Value" 
					|| field =="tk6Value" || field =="tk7Value" || field =="tk8Value" || field =="tk9Value" || field =="tk10Value") 
						&& Helper.isInternalUser && isFinalized == 1){
					return true;
				}else{
					return false;
				}
			}else{
				return false;
			}
			
			
		}
		/*
		 * else { if (Helper.getClientType() == "COMMERCIAL" && me.crewTimecardData != null && me.crewTimecardData.isUnlockCommOccPayRates == 0) { var dataIndex = context.column.dataIndex; if (dataIndex == 'payRate' || dataIndex == 'scaleOTRate' || dataIndex == 'guaranteeHours') {
		 * var jobTitle = context.get('occupationCode'); var index = me.lookupReference('jobTitleCombo').getStore().findExact('occupationCode', jobTitle); //if ((jobTitle != null || me.crewTimecardData.contractUnionScheduleOccupationId == jobTitle) && (index < 0 ||
		 * me.crewTimecardData.isOvertimeExempt != 0 || me.crewTimecardData.negotiationRate == 0) && ) } } }
		 */

		return true;
	},
	onContextMenuClick : function(gridView, record, item, index, e, eOpts) {
		var me = this;
		e.stopEvent();
		Ext.create('Ext.menu.Menu', {
			width : 150,
			height : 150,
			margin : '0 0 10 0',
			items : [{
				text : 'Delete Entries',
				handler : function(item, event, eOpts) {
					me.deleteEntries(index);
				}
			}, {
				text : 'Copy',
				handler : function(item, event, eOpts) {
					me.copyEntries(index);
				}
			}, {
				text : 'Paste',
				handler : function(item, event, eOpts) {
					me.pasteEntries(index);
				}
			}, {
				text : 'Resize',
				handler : function(item, event, eOpts) {
					me.resizeRow(index);
				}
			}]
		}).showAt(e.getXY());
	},

	deleteEntry : function(gridView, record, item, index, e, eOpts) {
		var me = this;
		me.deleteEntries(item);
	},

	deleteEntries : function(rowIndex) {
		var me = this;
		var store = me.lookupReference('crewTimecardGrid').getStore();
		var record = store.getAt(rowIndex);
		var gridDate = record.get('gridDate');
		var timecardId = record.get('timecardDayId');

		if (timecardId != 0) {
			record.set('deleted', 1);
			var timecardDay1 = Ext.create('CapsPay.model.timecard.TimecardDay');
			Ext.apply(timecardDay1.data, record.data);
			me.deleteTimecardData.push(timecardDay1.data);
		}
		
		var timecardDay = Ext.create('CapsPay.model.timecard.TimecardDay');
		Ext.apply(record.data, timecardDay.data);
		record.set('gridDate', gridDate);
		record.set('gridDayNumber', 0);
		record.set('timecardDayId', timecardId);
		record.commit();
	},
	copyEntries : function(rowIndex) {
		var me = this;
		var store = me.lookupReference('crewTimecardGrid').getStore();
		copyRow = store.getAt(rowIndex);
	},
	pasteEntries : function(rowIndex) {
		var me = this;
		var store = me.lookupReference('crewTimecardGrid').getStore();
		var record = store.getAt(rowIndex);
		var gridDate = record.get('gridDate');
		var gridIndex = record.get('gridIndex');
		var dayId = record.get('id');
		var timecardDayId = record.get('timecardDayId');
		var timecardDay = Ext.create('CapsPay.model.timecard.TimecardDay');
		Ext.apply(timecardDay.data, copyRow.data);
		Ext.apply(record.data, timecardDay.data);
		record.set('timecardDayId', timecardDayId);
		record.set('gridDate', gridDate);
		record.set('gridIndex', gridIndex);
		record.set('isHoliday', false);
		record.commit();
	},
	
	resizeRow : function(rowIndex) {

	},
	getTimecardFromBatch : function(type) {
		var me = this;
		try {
			// load crewtimecard from timecard List screen
			var timecardsView = Ext.ComponentQuery.query('batch-timecard')[0];
			var timecardController = timecardsView.getController();
			var timecardsGrid = timecardController.lookupReference('timecardGrid');
			var timecardListStore = timecardsGrid.getStore();
			var selectedTimecard = me.crewTimecardData.timecardHeaderId != null ? timecardListStore.findRecord('timecardHeaderId', me.crewTimecardData.timecardHeaderId) : timecardsGrid.getSelection()[0];
			// create store for filters hourcard list
			var storeDataOfCurrentPage = timecardListStore; //Ext.create('Ext.data.Store');
			//Ext.apply(storeDataOfCurrentPage.data, timecardListStore.data);
			// storeDataOfCurrentPage.filter('timecardType', 'HRC');
			/*storeDataOfCurrentPage.filterBy(function(record) {
				if (type == 'prevFlagged' || type == 'nextFlagged') {
					return record.get('timecardType') != 'HRC' && record.get('isFlagged') == 1;
				} else if (type == 'prevNoTc' || type == 'nextNoTc') {
					return record.get('timecardType') != 'HRC' && (record.get('timecardHeaderId') == -1 || record.get('timecardHeaderId') == 0 || record.get('timecardHeaderId') == null);
				} else {
					return record.get('timecardType') != 'HRC';
				}

			});*/
			
			if (selectedTimecard != undefined) {
				for (var i = 0; i < storeDataOfCurrentPage.data.length; i++ ) {
					var record = storeDataOfCurrentPage.data.items[i];
					if (type == 'prevFlagged' || type == 'nextFlagged') {
						if (record.get('timecardType') == 'HRC' && record.get('isFlagged') != 1) {
							storeDataOfCurrentPage.data.splice(i,1);
							i--;
						} else if (record.get('timecardType') != 'HRC' && record.get('isFlagged') != 1) {
							storeDataOfCurrentPage.data.splice(i,1);
							i--;
						}
					} else if (type == 'prevNoTc' || type == 'nextNoTc') {
						if (record.get('timecardType') == 'HRC' && (record.get('timecardHeaderId') != -1 || record.get('timecardHeaderId') != 0 || record.get('timecardHeaderId') != null)) {
							storeDataOfCurrentPage.data.splice(i,1);
							i--;
						}
					} else {
						if (record.get('timecardType') == 'HRC') {
							storeDataOfCurrentPage.data.splice(i,1);
							i--;
						}
					}
				}
				timecardListStore.reload();
			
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
				} else if (type == 'prevNoTc') {
					var prevNoTcRecord = storeDataOfCurrentPage.findRecord('timecardHeaderId', (currentTimecard != null ? currentTimecard.get('timecardHeaderId') : null));
					if (prevNoTcRecord != null) {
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
				} else if (type == 'nextNoTc') {
					var nextNoTcRecord = storeDataOfCurrentPage.findRecord('timecardHeaderId', (currentTimecard != null ? currentTimecard.get('timecardHeaderId') : null));
					if (nextNoTcRecord != null) {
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
			// load crewcard detail
			if (me.timecardHeaderId != null) {
				Helper.showProgressWin('Loading...', 'Please wait...');
				me.loadExistingTimecard(currentTimecard.get('timecardHeaderId'), currentTimecard.get('timecardType'), 'Read');
			}
		} catch (e) {
			Ext.log.error(me.$className + ': Unhandled Exception: ', e.description || e.message);
			throw e;
		}

	},

	onRateUnitSelect : function(combo, record) {
		var me = this;
		if (Helper.getClientType() == 'COMMERCIAL') {
			if (record.get('rateUnit') == 'D' || record.get('rateUnit') == 'H') {
				me.checkAndHideOrShowOtPrem(record);
			} else {
				me.hideOtPrem();
			}
			if (record.get('rateUnit') == 'W') {
				me.lookupReference('guaranteedDaysField').show();
				me.lookupReference('guaranteedDaysField').setValue(0);
			} else {
				me.lookupReference('guaranteedDaysField').hide();
			}
		} else {
			me.hideOtPrem();
		}

		if ((sessionStorage.getItem("tc_timecardType") == 'CREW2' || sessionStorage.getItem("tc_timecardType") == 'C2') && record.get('rateUnit') == 'W') {
			me.lookupReference('allowPartialWorkWeekCheckBox').show();
			me.lookupReference('allowPartialWorkWeekCheckBox').setValue((me.crewTimecardData.isAllowPartialWorkWeek == null ? 0 : 1));
		} else {
			me.lookupReference('allowPartialWorkWeekCheckBox').hide();
			me.lookupReference('allowPartialWorkWeekCheckBox').setValue(0);
		}
	},

	validateFields : function(timecardDayList) {
		var me = this;
		try {
			me.timecardType = Helper.getTimecardType();
			var isValid = true;
			var errorList = [];
			me.errorList = null;
			if (me.lookupReference('ssnField').getRawValue().length != 9) {
				Helper.showMessage('Error', 'SSN must be 9 numeric characters', null, Ext.MessageBox.ERROR);
				return false;
			}
			if (me.lookupReference('startofWeekField').getRawValue().length == 0) {
				Helper.showMessage('Error', 'You must enter a Start Date for the week', null, Ext.MessageBox.ERROR);
				return false;
			}
			if (me.lookupReference('workLocationCombo').getRawValue().length < 2) {
				Helper.showMessage('Error', 'You must enter a Work Location', null, Ext.MessageBox.ERROR);
				return false;
			}

			if (Helper.getClientType() == 'COMMERCIAL') {
				if (me.lookupReference('unionLocalCombo').getRawValue().length < 1) {
					Helper.showMessage('Error', 'You must enter a Local Union', null, Ext.MessageBox.ERROR);
					return false;
				}
				if (me.lookupReference('unionLocalCombo').getRawValue().toUpperCase() != 'NONE') {
					if (me.lookupReference('jobTitleCombo').getRawValue() != "" && me.lookupReference('jobTitleCombo').getSelectedRecord() != null) {
						if (me.lookupReference('jobTitleCombo').getSelectedRecord()) {
							var occupationCode = me.lookupReference('jobTitleCombo').getSelectedRecord().get('occupationCode');
							if (occupationCode.length < 2) {
								Helper.showMessage('Error', 'You must select a Job Title', null, Ext.MessageBox.ERROR);
								return false;
							}
						}

					} else {
						Helper.showMessage('Error', 'You must select a Job Title', null, Ext.MessageBox.ERROR);
						return false;
					}

				}
			}

			if (Helper.getClientType() == 'COMMERCIAL') {
				if (me.lookupReference('negotiatedRateField').getValue() <= 0) {
					Helper.showMessage('Error', 'You must enter a Negotiated Rate', null, Ext.MessageBox.ERROR);
					return false;
				}
				if (me.lookupReference('rateUnitCombo').getRawValue().length < 1) {
					Helper.showMessage('Error', 'You must enter a Rate Unit', null, Ext.MessageBox.ERROR);
					return false;
				} else {
					if ((me.lookupReference('rateUnitCombo').getRawValue().localeCompare("") <= 0) || (me.lookupReference('rateUnitCombo').getRawValue() == 'Hour')) {
						me.lookupReference('rateUnitCombo').setValue('H');
					} else {
						if (me.lookupReference('rateUnitCombo').getRawValue() == 'Day') {
							me.lookupReference('rateUnitCombo').setValue('D');
						} else {
							me.lookupReference('rateUnitCombo').setValue('W');
						}
					}
				}
				if (me.lookupReference('payPremiumOTCheckBox').getValue() && me.getFloatValue(me.lookupReference('scaleOTRateField').getValue()) > 0) {
					Helper.showMessage('Error', 'You cannot specify both Premium Pay and Scale OT Rate, either uncheck the Premium OT option or clear the Scale OT Rate', null, Ext.MessageBox.ERROR);
					return false;
				}
				/*
				 * if (me.lookupReference('rateUnitCombo').getRawValue() != "" && me.lookupReference('rateUnitCombo').getValue() == "D") { if (me.lookupReference('guaranteedHoursField').getValue() == null) { Helper.showMessage('Error', 'Guaranteed Hours must be entered for a Day Rate
				 * Unit', null, Ext.MessageBox.ERROR); return false; } }
				 */
				if (me.lookupReference('rateUnitCombo').getRawValue() != "" && me.lookupReference('rateUnitCombo').getValue() == "D") {
					if ((me.getFloatValue(me.lookupReference('guaranteedHoursField').getValue()) <= 0 || me.getFloatValue(me.lookupReference('guaranteedHoursField').getValue()) > 24)) {
						Helper.showMessage('Error', 'Guaranteed Hours of 24 or less must be specified for a Day Rate Unit', null, Ext.MessageBox.ERROR);
						return false;
					}

				} else {
					if (me.lookupReference('rateUnitCombo').getRawValue() != "" && me.lookupReference('rateUnitCombo').getValue() == "W") {
						if ((me.getFloatValue(me.lookupReference('guaranteedHoursField').getValue()) < 24) && (me.lookupReference('jobTitleCombo').getSelectedRecord().get('isExemptIndicator') == 0)) {
							Helper.showMessage('Error', 'Guaranteed Hours less than 24 are invalid for a Week Rate Unit', null, Ext.MessageBox.ERROR);
							return false;
						}
					}
				}

				if (me.lookupReference('payPremiumOTCheckBox').getValue() && Helper.isClientUser()) {
					if ((me.getFloatValue(me.lookupReference('guaranteedHoursField').getValue()) != 10) && (me.getFloatValue(me.lookupReference('guaranteedHoursField').getValue()) != 12)) {
						Helper.showMessage('Error', "You can only specify 'Pay Premium OT' when Guaranteed Hours are 10 or 12. Either uncheck 'Pay Premium OT' or change the 'Guar. Hours'", null, Ext.MessageBox.ERROR);
						return false;
					}
				}

			}

			if (Helper.getClientType() == 'COMMERCIAL') {
				if (me.lookupReference('rateUnitCombo').getRawValue() != "" && me.lookupReference('rateUnitCombo').getValue() == "W") {
					if (me.lookupReference('guaranteedDaysField').getRawValue().trim() != "" && parseInt(me.lookupReference('guaranteedDaysField').getRawValue()) == 0) {
						Helper.showMessage('Error', "Guaranteed Days must be entered for a Week Rate Unit", null, Ext.MessageBox.ERROR);
						return false;
					} else {
						if (me.lookupReference('guaranteedDaysField').getRawValue().trim() != "" && parseInt(me.lookupReference('guaranteedDaysField').getRawValue()) > 7) {
							Helper.showMessage('Error', "Guaranteed Days cannot be more than 7 for a Week Rate Unit", null, Ext.MessageBox.ERROR);
							return false;
						}
					}
				}
			}

			if (Helper.getClientType() != 'COMMERCIAL') {
				var trackingKeydData = Helper.getCurrentProjectData();
				if (trackingKeydData != undefined) {
					if (trackingKeydData.tk1Allow == 1 && trackingKeydData.tk1Req == 1 && !me.lookupReference('tk1Name').isHidden() && Ext.isEmpty(me.lookupReference('tk1Name').getValue())) {
						Helper.showMessage("Error", trackingKeydData.tk1Name + " is required", me.getView(), Ext.MessageBox.ERROR);
						me.lookupReference('tk1Name').focus();
						return false;
					}
					if (trackingKeydData.tk2Allow == 1 && trackingKeydData.tk2Req == 1 && !me.lookupReference('tk2Name').isHidden() && Ext.isEmpty(me.lookupReference('tk2Name').getValue())) {
						Helper.showMessage("Error", trackingKeydData.tk2Name + " is required", me.getView(), Ext.MessageBox.ERROR);
						me.lookupReference('tk2Name').focus();
						return false;
					}
					if (trackingKeydData.tk3Allow == 1 && trackingKeydData.tk3Req == 1 && !me.lookupReference('tk3Name').isHidden() && Ext.isEmpty(me.lookupReference('tk3Name').getValue())) {
						Helper.showMessage("Error", trackingKeydData.tk3Name + " is required", me.getView(), Ext.MessageBox.ERROR);
						me.lookupReference('tk3Name').focus();
						return false;
					}
					if (trackingKeydData.tk4Allow == 1 && trackingKeydData.tk4Req == 1 && !me.lookupReference('tk4Name').isHidden() && Ext.isEmpty(me.lookupReference('tk4Name').getValue())) {
						Helper.showMessage("Error", trackingKeydData.tk4Name + " is required", me.getView(), Ext.MessageBox.ERROR);
						me.lookupReference('tk4Name').focus();
						return false;
					}
					if (trackingKeydData.tk5Allow == 1 && trackingKeydData.tk5Req == 1 && !me.lookupReference('tk5Name').isHidden() && Ext.isEmpty(me.lookupReference('tk5Name').getValue())) {
						Helper.showMessage("Error", trackingKeydData.tk5Name + " is required", me.getView(), Ext.MessageBox.ERROR);
						me.lookupReference('tk5Name').focus();
						return false;
					}
					if (trackingKeydData.tk6Allow == 1 && trackingKeydData.tk6Req == 1 && !me.lookupReference('tk6Name').isHidden() && Ext.isEmpty(me.lookupReference('tk6Name').getValue())) {
						Helper.showMessage("Error", trackingKeydData.tk6Name + " is required", me.getView(), Ext.MessageBox.ERROR);
						me.lookupReference('tk6Name').focus();
						return false;
					}
					if (trackingKeydData.tk7Allow == 1 && trackingKeydData.tk7Req == 1 && !me.lookupReference('tk7Name').isHidden() && Ext.isEmpty(me.lookupReference('tk7Name').getValue())) {
						Helper.showMessage("Error", trackingKeydData.tk7Name + " is required", me.getView(), Ext.MessageBox.ERROR);
						me.lookupReference('tk7Name').focus();
						return false;
					}
					if (trackingKeydData.tk8Allow == 1 && trackingKeydData.tk8Req == 1 && !me.lookupReference('tk8Name').isHidden() && Ext.isEmpty(me.lookupReference('tk8Name').getValue())) {
						Helper.showMessage("Error", trackingKeydData.tk8Name + " is required", me.getView(), Ext.MessageBox.ERROR);
						me.lookupReference('tk8Name').focus();
						return false;
					}
					if (trackingKeydData.tk9Allow == 1 && trackingKeydData.tk9Req == 1 && !me.lookupReference('tk9Name').isHidden() && Ext.isEmpty(me.lookupReference('tk9Name').getValue())) {
						Helper.showMessage("Error", trackingKeydData.tk9Name + " is required", me.getView(), Ext.MessageBox.ERROR);
						me.lookupReference('tk9Name').focus();
						return false;
					}
					if (trackingKeydData.tk10Allow == 1 && trackingKeydData.tk10Req == 1 && !me.lookupReference('tk10Name').isHidden() && Ext.isEmpty(me.lookupReference('tk10Name').getValue())) {
						Helper.showMessage("Error", trackingKeydData.tk10Name + " is required", me.getView(), Ext.MessageBox.ERROR);
						me.lookupReference('tk10Name').focus();
						return false;
					}
				}
			}
			
			if (me.crewTimecardData.employeeTypeName != 'W2' && me.crewTimecardData.employeeTypeName != 'CORP' && Helper.getEorId() == 1) {
				var jobDescription = me.lookupReference('jobTitleCombo').getRawValue();
				if (me.lookupReference('workLocationCombo').getSelectedRecord().get('country') != 'US') {
					me.isForeignLocation = 'NRA Employees with Foreign Location is not allowed';
				}
				if ((jobDescription != null && jobDescription.indexOf("FOREIGN") != -1)) {
					me.isForeignTitle = 'NRA Employees with Foreign Title is not allowed';
				}
			}

			var timecardDayList = me.getStore('timecardDayList');
			var numOfEnteredRows = 0;
			for (var i = 0; i < timecardDayList.getCount(); i++ ) {
				var workStatus = "";
				var isDisallowInOutTimes = 0;
				var isTimecardDayValid = true;
				var record = timecardDayList.getAt(i);
				var gridDateVal = record.get('gridDate').replace(/-/g, "/");
				var dayOfWeek = Ext.Date.format(new Date(gridDateVal), 'D');
				var gridDate = Ext.Date.format(new Date(gridDateVal), 'm/d/y');
				var gridJobTitle = record.get('jobTitle').trim().toUpperCase();
				var headerJobTitle = me.lookupReference('jobTitleCombo').getRawValue().toUpperCase();
				var isExempt = (gridJobTitle != null && !Ext.isEmpty(gridJobTitle)) ? (gridJobTitle.indexOf('EXEMPT') != -1) : (headerJobTitle.indexOf('EXEMPT') != -1);

				var timeOutVal=record.get('timeOut');
				if (record.get('workStatusDescription') == null || record.get('workStatusDescription') == ""
						|| (Helper.getClientType() == "VENUE" && record.get('workStatusDescription').toUpperCase() == "HOLIDAY" && timeOutVal != undefined && me.getFloatValue(timeOutVal) != 0)) {

					if (me.getFloatValue(timeOutVal) != 0) {
						var workStatusList = me.getStore('workStatusComboList');
						var workStatusRecord = workStatusList.findRecord('workStatus', 'Work');
						if (workStatusRecord != null) {
							record.set('workStatusDescription', workStatusRecord.get('workStatusDescription'));
							record.commit();
							workStatus = "Work";
							isDisallowInOutTimes = workStatusRecord.get('isDisallowInOutTimes');
						}
					} else {

						if (record.get('isHoliday')) {
							var workStatusList = me.getStore('workStatusComboList');
							var workStatusRecord = workStatusList.findRecord('workStatus', 'HOL');
							/*
							 * if (workStatusRecord != null) { record.set('workStatusDescription', workStatusRecord.get('workStatusDescription')); record.commit(); workStatus = "HOL"; }
							 */
						}

					}

				} else {
					// workStatus = "";
					var workStatusList = me.getStore('workStatusComboList');
					var workStatusRecord = workStatusList.findRecord('workStatusDescription', record.get('workStatusDescription'));
					if (workStatusRecord == null || workStatusRecord == "") {
						errorList.push("Invalid Work Status on day " + dayOfWeek + " " + gridDate);
						isTimecardDayValid = false;
					} else {
						workStatus = workStatusRecord.get('workStatus');
						isDisallowInOutTimes = workStatusRecord.get('isDisallowInOutTimes');
						if (workStatus == null || workStatus == "") {
							errorList.push("Invalid Work Status on day " + dayOfWeek + " " + gridDate);
							isTimecardDayValid = false;
						}
					} 
				}

				if (Helper.getClientType() == "COMMERCIAL" || Helper.isVenue(Helper.getClientType(), Helper.getTimecardType())) {
					if (!Helper.isInternalUser()) {
						if (record.get('workStatusDescription') != null
								&& record.get('workStatusDescription') != ""
								&& (record.get('workStatusDescription').toUpperCase() == "IDLE" || record.get('workStatusDescription').toUpperCase() == "DOWN" || record.get('workStatusDescription').toUpperCase() == "HNW"
										|| record.get('workStatusDescription').toUpperCase() == "PAID IDLE" || record.get('workStatusDescription').toUpperCase() == "TRAVEL")) {
							record.set("isNdb", 0);
							record.set("ndbTimeOut", "");
							record.set("ndbTimeIn", "");
							record.set("isApplyGracePeriod1", 0);
							record.set("isApplyGracePeriod2", 0);
							record.set("isApplyWrapPeriod", 0);
							record.set("isWalkingMeal1", 0);
							record.set("isWalkingMeal2", 0);
							record.commit();
						}
					}
				}

				if (Helper.getClientType() == "COMMERCIAL") {
					if (record.get('workStatusDescription') != null && record.get('workStatusDescription') != "" && record.get('workStatusDescription').toUpperCase() == "SHOOT") {
						record.set("isProduction", 1);
						record.commit();
					}
				} else {

					if (workStatus != null || workStatus != "") {
						if (me.lookupReference('rateUnitCombo').getRawValue() != "Week") {
							if (record.get('workZone') != null && record.get('workZone').toUpperCase() == "DISTANT") {
								if (me.getFloatValue(me.lookupReference('negotiatedRateField').getValue()) == 0 && me.getFloatValue(me.lookupReference('distantNegotiateRateField').getValue()) == 0) {
									errorList.push("Distant Rate required, update Project Employee and refresh  " + dayOfWeek + " " + gridDate);
									isTimecardDayValid = false;
								}
								if (me.lookupReference('rateUnitCombo').getRawValue() == "Day" && me.getFloatValue(me.lookupReference('guaranteedHoursField').getValue()) == 0 && me.getFloatValue(me.lookupReference('distantGuaranteeHoursField').getValue()) == 0) {
									errorList.push("Distant Hours required, update Project Employee and refresh  " + dayOfWeek + " " + gridDate);
									isTimecardDayValid = false;
								}
							} else {
								if (me.getFloatValue(me.lookupReference('negotiatedRateField').getValue()) == 0) {
									errorList.push("Studio Rate required, update Project Employee and refresh  " + dayOfWeek + " " + gridDate);
									isTimecardDayValid = false;
								}
								if (me.lookupReference('rateUnitCombo').getRawValue() == "Day" && me.getFloatValue(me.lookupReference('guaranteedHoursField').getValue()) == 0) {
									errorList.push("Studio Hours required, update Project Employee and refresh  " + dayOfWeek + " " + gridDate);
									isTimecardDayValid = false;
								}
							}
						} else {
							if (record.get('workZone') != null && record.get('workZone').toUpperCase() == "DISTANT") {
								if (me.getFloatValue(me.lookupReference('guaranteedDaysField').getValue()) == 0 && me.getFloatValue(me.lookupReference('distantGuaranteeDaysField').getValue()) == 0) {
									errorList.push("Distant Days required, update Project Employee and refresh  " + dayOfWeek + " " + gridDate);
									isTimecardDayValid = false;
								}
							} else {
								if (me.getFloatValue(me.lookupReference('guaranteedDaysField').getValue()) == 0) {
									errorList.push("Studio Days required, update Project Employee and refresh  " + dayOfWeek + " " + gridDate);
									isTimecardDayValid = false;
								}
							}
						}
					}
				}

				if (me.getFloatValue(record.get('timeSetDismissal')) > 0 && me.getFloatValue(timeOutVal) == 0) {
					record.set('timeOut', record.get('timeSetDismissal'));
				}

				var timeInVal=record.get('timeIn');
				if (me.lookupReference('unionLocalCombo').getRawValue() == "NON") {
					if (record.get('sickOrVacation') == null) {
						record.set('sickOrVacation', "");
					}
					if (me.getFloatValue(record.get('sickOrVacationHours')) > 0 && record.get('sickOrVacation').trim().length <= 0) {
						errorList.push("Please fix the type Vacation " + dayOfWeek + " " + gridDate);
						isTimecardDayValid = false;
					} else {
						if (record.get('sickOrVacation').trim().length > 0 && me.getFloatValue(record.get('sickOrVacationHours')) <= 0) {
							errorList.push("Please enter valid sick/vacation hours " + dayOfWeek + " " + gridDate);
							isTimecardDayValid = false;
						} else if (record.get('sickOrVacation') != 'SB' && record.get('sickOrVacation') != 'B' && me.getFloatValue(record.get('sickOrVacationHours')) > 0
								&& (me.getFloatValue(record.get('sickOrVacationHours')) + (me.getFloatValue(timeOutVal) - me.getFloatValue(timeInVal)) - ((me.getFloatValue(record.get('meal2TimeIn')) - me.getFloatValue(record.get('meal2TimeOut'))) + (me
										.getFloatValue(record.get('meal1TimeIn')) - me.getFloatValue(record.get('meal1TimeOut'))))) > 8) {
							errorList.push("Sum Of hours cannot be greater than 8 if it has sicktime/vacation " + dayOfWeek + " " + gridDate);
							isTimecardDayValid = false;
						}else if (record.get('sickOrVacation') == 'SB' && me.getFloatValue(record.get('sickOrVacationHours')) > 0
								&& (me.getFloatValue(record.get('sickOrVacationHours')) + (me.getFloatValue(timeOutVal) - me.getFloatValue(timeInVal)) - ((me.getFloatValue(record.get('meal2TimeIn')) - me.getFloatValue(record.get('meal2TimeOut'))) + (me
										.getFloatValue(record.get('meal1TimeIn')) - me.getFloatValue(record.get('meal1TimeOut'))))) > 24) {
							errorList.push("Sum Of hours cannot be greater than 24 if it has stand by " + dayOfWeek + " " + gridDate);
							isTimecardDayValid = false;
						}
					}
					// For BEREAVEMENT
					if (record.get('sickOrVacation') == 'B' && !isExempt) {
						if (me.getFloatValue(timeOutVal) == 0 && me.getFloatValue(timeInVal) == 0 && workStatus) {
							record.set('timeIn', '08');
							record.set('timeOut', '16');
						} else {
							if (me.getFloatValue(timeOutVal) - me.getFloatValue(timeInVal) > 8) {
								errorList.push("Sum Of hours cannot be greater than 8 if it has BEREAVEMENT " + dayOfWeek + " " + gridDate);
							}
						}
					}
				}

				if ((me.getFloatValue(timeInVal) > 0 && me.getFloatValue(timeOutVal) == 0) 
						|| (timeInVal && timeInVal.length > 0 && timeOutVal && timeOutVal.length == 0) 
						|| (timeInVal && timeInVal.length == 0 && timeOutVal && timeOutVal.length > 0)
						|| (me.getFloatValue(timeInVal) > me.getFloatValue(timeOutVal)) 
						|| (me.getFloatValue(timeInVal) > 0 && me.getFloatValue(timeInVal) == me.getFloatValue(timeOutVal))
				) {
					errorList.push("Invalid In/Out times on day " + dayOfWeek + " " + gridDate);
					isTimecardDayValid = false;
				}

				if (me.getFloatValue(record.get('timeSetDismissal')) > me.getFloatValue(timeOutVal)) {
					errorList.push("Invalid Set Dismissal on day " + dayOfWeek + " " + gridDate);
					isTimecardDayValid = false;
				}

				var trackingKeydData = Helper.getCurrentProjectData();
				if (isTimecardDayValid) {
					if (Helper.getClientType() == "COMMERCIAL") {
						if (me.getFloatValue(timeOutVal) == 0 && workStatus != "HOL" && workStatus != "HOLNOPAY" && workStatus != "HOLPAY" && trackingKeydData.tk1Allow == 1 && trackingKeydData.tk1Req == 1 && (record.get('tk1Value') == "" || record.get('tk1Value') == null)) {
							if (workStatus.toUpperCase() == "WORK" && record.get('workStatusDescription').toUpperCase() != "SHOOT") {
								// must have AICP code if status is work ignore 'shoot' because of batch defaults
								errorList.push("Enter " + trackingKeydData.tk1Name + " value or remove work status on day  " + dayOfWeek + " " + gridDate);
								isTimecardDayValid = false;
							} else {
								// Clear Time Punches on Lines without AICP or Out times
								workStatus = "";
								record.set("workStatusDescription", "");
								record.set("workZone", "");
								record.set("travelToLeave", "");
								record.set("travelToArrive", "");
								record.set("sagMakeUpWardToIn", "");
								record.set("sagMakeUpWardToOut", "");
								record.set("sagMakeUpWardFromIn", "");
								record.set("sagMakeUpWardFromOut", "");
								record.set("travelFromLeave", "");
								record.set("travelFromArrive", "");
								record.set("meal1TimeOut", "");
								record.set("meal1TimeIn", "");
								record.set("meal2TimeOut", "");
								record.set("meal2TimeIn", "");
								record.set("ndbTimeOut", "");
								record.set("ndbTimeIn", "");
								record.set("tk1Value", "");
								record.set("tk2Value", "");
								record.set("tk3Value", "");
								record.set("tk4Value", "");
								record.set("tk5Value", "");
								record.set("tk6Value", "");
								record.set("tk7Value", "");
								record.set("tk8Value", "");
								record.set("tk9Value", "");
								record.set("tk10Value", "");
								record.set("clientProductionJobNumberId", "");
								// record.set("productionJobNumberDescription", "");
								record.set("isApplyGracePeriod1", 0);
								record.set("isApplyGracePeriod2", 0);
								record.set("isApplyWrapPeriod", 0);
								record.set("isNdb", 0);
								record.set("isWalkingMeal1", 0);
								record.set("isWalkingMeal2", 0);
								record.set("unPaidTravelHoursTo", "");
								record.set("unPaidTravelHoursFrom", "");
								record.set("timeSetDismissal", "");
								record.commit();
							}
						}
					} else {
						if ((me.getFloatValue(timeInVal) == 0 && me.getFloatValue(timeOutVal) == 0)
								&& (record.get('workStatusDescription') == null || record.get('workStatusDescription') == "")
								&& (me.getFloatValue(record.get('travelToLeave')) > 0 || me.getFloatValue(record.get('travelToArrive')) > 0 || me.getFloatValue(record.get('sagMakeUpWardToIn')) > 0 || me.getFloatValue(record.get('sagMakeUpWardToOut')) > 0
										|| me.getFloatValue(record.get('sagMakeUpWardFromIn')) > 0 || me.getFloatValue(record.get('sagMakeUpWardFromOut')) > 0 || me.getFloatValue(record.get('travelFromArrive')) > 0 || me.getFloatValue(record.get('travelFromLeave')) > 0
										|| me.getFloatValue(record.get('meal1TimeIn')) > 0 || me.getFloatValue(record.get('meal1TimeOut')) > 0 || me.getFloatValue(record.get('meal2TimeIn')) > 0 || me.getFloatValue(record.get('meal2TimeOut')) > 0
										|| me.getFloatValue(record.get('ndbTimeIn')) > 0 || me.getFloatValue(record.get('ndbTimeOut')) > 0)) {
							// Clear Tme Punches on Lines without In or Out times
							record.set("travelToLeave", "");
							record.set("travelToArrive", "");
							record.set("sagMakeUpWardToIn", "");
							record.set("sagMakeUpWardToOut", "");
							record.set("sagMakeUpWardFromIn", "");
							record.set("sagMakeUpWardFromOut", "");
							record.set("travelFromLeave", "");
							record.set("travelFromArrive", "");
							record.set("meal1TimeOut", "");
							record.set("meal1TimeIn", "");
							record.set("meal2TimeOut", "");
							record.set("meal2TimeIn", "");
							record.set("ndbTimeOut", "");
							record.set("ndbTimeIn", "");
							record.set("isApplyGracePeriod1", 0);
							record.set("isApplyGracePeriod2", 0);
							record.set("isApplyWrapPeriod", 0);
							record.set("isNdb", 0);
							record.set("isWalkingMeal1", 0);
							record.set("isWalkingMeal2", 0);
							record.set("unPaidTravelHoursTo", "");
							record.set("unPaidTravelHoursFrom", "");
							record.set("timeSetDismissal", "");
							record.commit();
						}
					}
				}

				// starts from here

				if ((me.getFloatValue(record.get('ndbTimeOut')) > 0 && me.getFloatValue(record.get('ndbTimeIn')) == 0) || (me.getFloatValue(record.get('ndbTimeOut')) > me.getFloatValue(record.get('ndbTimeIn')))
						|| ((me.getFloatValue(record.get('ndbTimeOut')) < me.getFloatValue(timeInVal)) && me.getFloatValue(record.get('ndbTimeOut')) != 0 && me.getFloatValue(record.get('sagMakeUpWardToIn')) == 0)
						|| ((me.getFloatValue(record.get('ndbTimeOut')) < me.getFloatValue(record.get('sagMakeUpWardToIn'))) && me.getFloatValue(record.get('ndbTimeOut')) != 0 && me.getFloatValue(record.get('sagMakeUpWardToIn')) != 0)) {
					if (me.getFloatValue(record.get('ndbTimeOut')) < me.getFloatValue(timeInVal)) {
						// Employee starting work after NDB - Ignore
					} else {
						// NDB Mismatched In and Out Times
						errorList.push("Invalid NDB Out(" + record.get('ndbTimeOut') + ")/In(" + record.get('ndbTimeIn') + ") times on day" + dayOfWeek + " " + gridDate);
						isTimecardDayValid = false;
					}
				}

				if ((me.getFloatValue(record.get('meal1TimeOut')) > 0 && me.getFloatValue(record.get('meal1TimeIn')) == 0) || (me.getFloatValue(record.get('meal1TimeOut')) == 0 && me.getFloatValue(record.get('meal1TimeIn')) > 0)
						|| (me.getFloatValue(record.get('meal1TimeOut')) > me.getFloatValue(record.get('meal1TimeIn')))) {
					// Meal 1 Mismatched In and Out Times
					errorList.push("Invalid Meal 1 Out/In times on day " + dayOfWeek + " " + gridDate);
					isTimecardDayValid = false;
				} else {
					if (me.getFloatValue(record.get('meal1TimeOut')) < me.getFloatValue(timeInVal) && me.getFloatValue(record.get('meal1TimeOut')) != 0) {
						if ((me.timecardType == null || (me.timecardType != '7DSAG' && me.timecardType != '7S' && me.timecardType != 'CREW2' && me.timecardType != 'C2'))
								|| (record.get('sagMakeUpWardFromIn').length > 0 && me.getFloatValue(record.get('sagMakeUpWardFromIn')) < me.getFloatValue(record.get('meal1TimeOut')))
								|| (record.get('travelFromLeave').length > 0 && me.getFloatValue(record.get('travelFromLeave')) > me.getFloatValue(record.get('meal1TimeOut')))) {
							// Meal 1 Mismatched In and Out Times
							errorList.push("Invalid Meal 1 Out/In times on day " + dayOfWeek + " " + gridDate);
							isTimecardDayValid = false;
						}
					}
				}

				if ((me.getFloatValue(record.get('meal2TimeOut')) > 0 && me.getFloatValue(record.get('meal2TimeIn')) == 0) || (me.getFloatValue(record.get('meal2TimeOut')) == 0 && me.getFloatValue(record.get('meal2TimeIn')) > 0)
						|| (me.getFloatValue(record.get('meal2TimeOut')) > me.getFloatValue(record.get('meal2TimeIn'))) || (me.getFloatValue(record.get('meal2TimeOut')) > me.getFloatValue(timeOutVal))
						|| (me.getFloatValue(record.get('meal2TimeOut')) < me.getFloatValue(timeInVal) && me.getFloatValue(record.get('meal2TimeOut')) != 0)) {
					// Meal 2 Mismatched In and Out Times
					errorList.push("Invalid Meal 2 Out/In times on day " + dayOfWeek + " " + gridDate);
					isTimecardDayValid = false;
				}

				if ((me.getFloatValue(record.get('meal2TimeOut')) > 0 && me.getFloatValue(timeOutVal) == 0) || (me.getFloatValue(record.get('meal1TimeOut')) > me.getFloatValue(timeOutVal))
						|| (me.getFloatValue(record.get('meal2TimeIn')) > me.getFloatValue(timeOutVal)) || (me.getFloatValue(record.get('meal1TimeIn')) > me.getFloatValue(timeOutVal))) {
					// Meal 2 Mismatched In and Out Times
					errorList.push("Invalid Out time on day " + dayOfWeek + " " + gridDate);
					isTimecardDayValid = false;
				}

				if ((me.getFloatValue(record.get('ndbTimeIn')) > me.getFloatValue(record.get('meal1TimeOut')) && me.getFloatValue(record.get('meal1TimeOut')) > 0)
						|| (me.getFloatValue(record.get('meal1TimeOut')) > me.getFloatValue(record.get('meal2TimeOut')) && me.getFloatValue(record.get('meal2TimeOut')) > 0)) {
					// Meals out of order
					errorList.push("Meals are out of order on day " + dayOfWeek + " " + gridDate);
					isTimecardDayValid = false;
				}

				if (me.timecardType != null && (me.timecardType == "7DSAG" || me.timecardType == "7S" || me.timecardType == "CREW2" || me.timecardType == "C2")) {
					if ((me.getFloatValue(record.get('sagMakeUpWardFromIn')) > 0 && me.getFloatValue(record.get('sagMakeUpWardFromOut')) == 0) || (me.getFloatValue(record.get('sagMakeUpWardFromIn')) > me.getFloatValue(record.get('sagMakeUpWardFromOut')))
							|| (me.getFloatValue(record.get('sagMakeUpWardFromIn')) > 0 && me.getFloatValue(record.get('sagMakeUpWardFromIn')) == me.getFloatValue(record.get('sagMakeUpWardFromOut')))
							|| (me.getFloatValue(record.get('sagMakeUpWardFromIn')) > 0 && me.getFloatValue(record.get('sagMakeUpWardFromIn')) <= me.getFloatValue(timeOutVal))
							|| (me.getFloatValue(record.get('sagMakeUpWardFromOut')) > 0 && me.getFloatValue(record.get('sagMakeUpWardFromOut')) <= me.getFloatValue(timeOutVal))) {
						// Mismatched In and Out Times
						errorList.push("Invalid Makeup/Wardbrobe From In/Out times on day " + dayOfWeek + " " + gridDate);
						isTimecardDayValid = false;
					}

					if ((me.getFloatValue(record.get('travelFromLeave')) > 0 && me.getFloatValue(record.get('travelFromArrive')) == 0)
							|| (me.getFloatValue(record.get('travelFromLeave')) > me.getFloatValue(record.get('travelFromArrive')) && me.getFloatValue(record.get('travelFromArrive')) != 0)
							|| (me.getFloatValue(record.get('travelFromLeave')) > 0 && (me.getFloatValue(record.get('travelFromLeave')) == me.getFloatValue(record.get('travelFromArrive')) || me.getFloatValue(record.get('travelFromLeave')) < me.getFloatValue(timeOutVal) || me
									.getFloatValue(record.get('travelFromLeave')) < me.getFloatValue(record.get('sagMakeUpWardFromOut'))))
							|| (me.getFloatValue(record.get('travelFromArrive')) > 0 && (me.getFloatValue(record.get('travelFromArrive')) <= me.getFloatValue(timeOutVal) || me.getFloatValue(record.get('travelFromLeave')) <= me.getFloatValue(record
									.get('sagMakeUpWardFromOut'))))) {
						// Mismatched In and Out Times
						errorList.push("Invalid Travel From Leave/Arrive times on day " + dayOfWeek + " " + gridDate);
						isTimecardDayValid = false;
					}

					if ((me.getFloatValue(record.get('travelToLeave')) > 0 || me.getFloatValue(record.get('travelToArrive')) > 0 || me.getFloatValue(record.get('travelFromLeave')) > 0 || me.getFloatValue(record.get('travelFromArrive')) > 0)
							&& me.getFloatValue(record.get('timeSetDismissal')) > 0) {
						// Travel Time and Set Dismissal cannot be mixed
						errorList.push("You cannot enter a 'Set Dismissal' time on the same work day as 'Paid Travel Hours' on day " + dayOfWeek + " " + gridDate);
						isTimecardDayValid = false;
					}
				}

				if (Helper.getClientType() == "COMMERCIAL") {
					if (record.get('isWalkingMeal2') == 1 || record.get('isWalkingMeal2') == true) {
						if (me.getFloatValue(record.get('meal1TimeIn')) == 0) {
							errorList.push("Meal 1 must be entered for Walking Meals on day " + dayOfWeek + " " + gridDate);
							isTimecardDayValid = false;
						}
						if (me.getFloatValue(record.get('meal2TimeIn')) > 0) {
							errorList.push("Meal 2 must not be entered for Walking Meals on day " + dayOfWeek + " " + gridDate);
							isTimecardDayValid = false;
						}
					}
				} else if (Helper.getClientType() == "VENUE") {
					if (me.getFloatValue(timeInVal) == 0 && me.getFloatValue(timeOutVal) == 0) {
						workStatus = "";
					}
				}

				if (workStatus.toUpperCase() == 'WORK' && me.getFloatValue(timeInVal) == 0 && me.getFloatValue(timeOutVal) == 0) {
					var gridJobTitle = record.get('jobTitle').trim().toUpperCase();
					var headerJobTitle = me.lookupReference('jobTitleCombo').getRawValue().toUpperCase();
					var isExempt = (gridJobTitle != null && !Ext.isEmpty(gridJobTitle)) ? (gridJobTitle.indexOf('EXEMPT') != -1) : (headerJobTitle.indexOf('EXEMPT') != -1);
					if ((record.get('workStatusDescription').toUpperCase() == 'VACATION' || record.get('workStatusDescription').toUpperCase() == 'SICK PAY') && !isExempt) {
						record.set("timeIn", '08.00');
						record.set("timeOut", '16.00');
					} else {
						if (me.getFloatValue(me.lookupReference('guaranteedHoursField').getValue()) > 0) {

						} else {
							isTimecardDayValid = false;
							if (me.lookupReference('jobTitleCombo').getSelectedRecord().get('isExemptIndicator') == 1) {
								isTimecardDayValid = true;
							} else if (!isDisallowInOutTimes) {
								if ((Helper.getClientType() == "COMMERCIAL")) {
									errorList.push("You must specify Guaranteed Daily Hours for Work Days without punch times " + dayOfWeek + " " + gridDate);
								} else {
									errorList.push("You must enter in/out times for " + dayOfWeek + " " + gridDate);
								}
							} else {
								isTimecardDayValid = true;
							}
						}
					}

				}

				if (record.get('isHalfDay')) {
					if (me.getFloatValue(timeInVal) != 0 || me.getFloatValue(timeOutVal) != 0 || me.getFloatValue(record.get('travelToLeave')) != 0 || me.getFloatValue(record.get('travelToArrive')) != 0 || me.getFloatValue(record.get('travelFromLeave')) != 0
							|| me.getFloatValue(record.get('travelFromArrive')) != 0 || me.getFloatValue(record.get('sagMakeUpWardToIn')) != 0 || me.getFloatValue(record.get('sagMakeUpWardToOut')) != 0 || me.getFloatValue(record.get('sagMakeUpWardFromIn')) != 0
							|| me.getFloatValue(record.get('sagMakeUpWardFromOut')) != 0 || me.getFloatValue(record.get('meal1TimeIn')) != 0 || me.getFloatValue(record.get('meal1TimeOut')) != 0 || me.getFloatValue(record.get('meal2TimeIn')) != 0
							|| me.getFloatValue(record.get('meal2TimeOut')) != 0 || me.getFloatValue(record.get('ndbTimeIn')) != 0 || me.getFloatValue(record.get('ndbTimeOut')) != 0 || me.getFloatValue(record.get('unPaidTravelHoursTo')) != 0
							|| me.getFloatValue(record.get('unPaidTravelHoursFrom')) != 0 || me.getFloatValue(record.get('timeSetDismissal')) != 0) {
						isTimecardDayValid = false;
						errorList.push("You must not enter times when a Half Day is specified " + dayOfWeek + " " + gridDate);
					}

					if (Helper.getClientType() == "COMMERCIAL") {
						if (workStatus.toUpperCase() != "IDLE" && workStatus.toUpperCase() != "TRVD" && workStatus.toUpperCase() != "CANC") {
							isTimecardDayValid = false;
							errorList.push("Half day permitted on travel, Idle and Cancelled days only - " + dayOfWeek + " " + gridDate);
						}
						if (me.getFloatValue(me.lookupReference('guaranteedHoursField').getValue()) == 0 || me.getFloatValue(me.lookupReference('guaranteedHoursField').getValue()) > 24) {
							isTimecardDayValid = false;
							errorList.push("Guaranteed Hours of 24 or less must be specified for a Half Day Work " + dayOfWeek + " " + gridDate);
						}
					} else {
						if (workStatus.toUpperCase() != "WORK" && workStatus.toUpperCase() != "TRVD" && workStatus.toUpperCase() != "CANC") {
							isTimecardDayValid = false;
							errorList.push("You can only have a Work or Travel or Cancel Status when a Half Day is specified " + dayOfWeek + " " + gridDate);
						}
						if (workStatus.toUpperCase() != "WORK" && (me.getFloatValue(me.lookupReference('guaranteedHoursField').getValue()) == 0 || me.getFloatValue(me.lookupReference('guaranteedHoursField').getValue()) > 24)) {
							isTimecardDayValid = false;
							errorList.push("Guaranteed Hours of 24 or less must be specified for a Half Day Work " + dayOfWeek + " " + gridDate);
						}
					}
				}

				if (Helper.getClientType() == "COMMERCIAL") {
					var trackingKeydData = Helper.getCurrentProjectData();
					// Only need to validate for Commercials as other
					// Industries use/show time card defaults
					var regExp = /^[0-9]*$/;
					var regExp1 = null;
					if(Helper.getCurrentClientData().isAllowSpecialCharacterTKValues == null){
						Helper.getCurrentClientData().isAllowSpecialCharacterTKValues = 0;
					}
					if (Helper.getCurrentProjectData().isAllowSpecialCharacterTKValues == 0 && Helper.getCurrentClientData().isAllowSpecialCharacterTKValues == 0) {
						regExp1 = /^[a-zA-Z0-9]*$/;
					} else {
						regExp1 = /^[-a-zA-Z0-9._]*$/;
					}
					/* if ((workStatus != "" && workStatus.toUpperCase() == "HOL" && workStatus.toUpperCase() != "HOLNOPAY" && workStatus.toUpperCase() != "HOLPAY") || me.getFloatValue(record.get('timeOut')) != 0) { */
					if ((workStatus != "") || me.getFloatValue(timeOutVal) != 0) {
						
						if (trackingKeydData.tk1Allow == 1 && trackingKeydData.tk1Req == 1 
								&& (record.get('tk1Value') == null || record.get('tk1Value').trim().length <= 0)) {
							isValid = false;
							errorList.push(trackingKeydData.tk1Name + " is required on " + dayOfWeek + " " + gridDate);
						} else if (trackingKeydData.tk1Allow == 1 && !regExp1.test(record.get('tk1Value'))) {
							isValid = false;
							errorList.push("Please Enter Valid " + trackingKeydData.tk1Name + " on " + dayOfWeek + " " + gridDate);
						}

						if (trackingKeydData.tk2Allow == 1 && trackingKeydData.tk2Req == 1 && (record.get('tk2Value') == null || record.get('tk2Value').trim().length <= 0 || !regExp.test(record.get('tk2Value')))) {
							isValid = false;
							errorList.push(trackingKeydData.tk2Name + " is required on " + dayOfWeek + " " + gridDate);
						}

						if (trackingKeydData.tk3Allow == 1 && trackingKeydData.tk3Req == 1 && (record.get('tk3Value') == null || record.get('tk3Value').trim().length <= 0 || !regExp.test(record.get('tk3Value')))) {
							isValid = false;
							errorList.push(trackingKeydData.tk3Name + " is required on " + dayOfWeek + " " + gridDate);
						}

						if (trackingKeydData.tk4Allow == 1 && trackingKeydData.tk4Req == 1 && (record.get('tk4Value') == null || record.get('tk4Value').trim().length <= 0 || !regExp.test(record.get('tk4Value')))) {
							isValid = false;
							errorList.push(trackingKeydData.tk4Name + " is required on " + dayOfWeek + " " + gridDate);
						}

						if (trackingKeydData.tk5Allow == 1 && trackingKeydData.tk5Req == 1 && (record.get('tk5Value') == null || record.get('tk5Value').trim().length <= 0 || !regExp.test(record.get('tk5Value')))) {
							isValid = false;
							errorList.push(trackingKeydData.tk5Name + " is required on " + dayOfWeek + " " + gridDate);
						}

						if (trackingKeydData.tk6Allow == 1 && trackingKeydData.tk6Req == 1 && (record.get('tk6Value') == null || record.get('tk6Value').trim().length <= 0 || !regExp.test(record.get('tk6Value')))) {
							isValid = false;
							errorList.push(trackingKeydData.tk6Name + " is required on " + dayOfWeek + " " + gridDate);
						}

						if (trackingKeydData.tk7Allow == 1 && trackingKeydData.tk7Req == 1 && (record.get('tk7Value') == null || record.get('tk7Value').trim().length <= 0 || !regExp.test(record.get('tk7Value')))) {
							isValid = false;
							errorList.push(trackingKeydData.tk7Name + " is required on " + dayOfWeek + " " + gridDate);
						}

						if (trackingKeydData.tk8Allow == 1 && trackingKeydData.tk8Req == 1 && (record.get('tk8Value') == null || record.get('tk8Value').trim().length <= 0 || !regExp.test(record.get('tk8Value')))) {
							isValid = false;
							errorList.push(trackingKeydData.tk8Name + " is required on " + dayOfWeek + " " + gridDate);
						}

						if (trackingKeydData.tk9Allow == 1 && trackingKeydData.tk9Req == 1 && (record.get('tk9Value') == null || record.get('tk9Value').trim().length <= 0 || !regExp.test(record.get('tk9Value')))) {
							isValid = false;
							errorList.push(trackingKeydData.tk9Name + " is required on " + dayOfWeek + " " + gridDate);
						}

						if (trackingKeydData.tk10Allow == 1 && trackingKeydData.tk10Req == 1 && (record.get('tk10Value') == null || record.get('tk10Value').trim().length <= 0 || !regExp.test(record.get('tk10Value')))) {
							isValid = false;
							errorList.push(trackingKeydData.tk10Name + " is required on " + dayOfWeek + " " + gridDate);
						}
					}
				}				
				if (workStatus.toUpperCase() == "TRVD" && !(me.lookupReference('unionLocalCombo').getRawValue() == "NON")){
					if (Helper.getClientType() == "COMMERCIAL") {
						if (me.getFloatValue(timeOutVal) != 0 || me.getFloatValue(record.get('travelToLeave')) != 0 || me.getFloatValue(record.get('travelToArrive')) != 0 || me.getFloatValue(record.get('travelFromLeave')) != 0
								|| me.getFloatValue(record.get('travelFromArrive')) != 0 || me.getFloatValue(record.get('sagMakeUpWardToIn')) != 0 || me.getFloatValue(record.get('sagMakeUpWardToOut')) != 0 || me.getFloatValue(record.get('sagMakeUpWardFromIn')) != 0
								|| me.getFloatValue(record.get('sagMakeUpWardFromOut')) != 0 || me.getFloatValue(record.get('meal1TimeIn')) != 0 || me.getFloatValue(record.get('meal1TimeOut')) != 0 || me.getFloatValue(record.get('meal2TimeIn')) != 0
								|| me.getFloatValue(record.get('meal2TimeOut')) != 0 || me.getFloatValue(record.get('ndbTimeIn')) != 0 || me.getFloatValue(record.get('ndbTimeOut')) != 0) {
							isTimecardDayValid = false;
							errorList.push("You must not enter any times on Travel days " + dayOfWeek + " " + gridDate);
						}
					} else if (me.getFloatValue(record.get('travelToLeave')) != 0 || me.getFloatValue(record.get('travelToArrive')) != 0 || me.getFloatValue(record.get('travelFromLeave')) != 0 || me.getFloatValue(record.get('travelFromArrive')) != 0
							|| me.getFloatValue(record.get('sagMakeUpWardToIn')) != 0 || me.getFloatValue(record.get('sagMakeUpWardToOut')) != 0 || me.getFloatValue(record.get('sagMakeUpWardFromIn')) != 0 || me.getFloatValue(record.get('sagMakeUpWardFromOut')) != 0
							|| me.getFloatValue(record.get('meal1TimeIn')) != 0 || me.getFloatValue(record.get('meal1TimeOut')) != 0 || me.getFloatValue(record.get('meal2TimeIn')) != 0 || me.getFloatValue(record.get('meal2TimeOut')) != 0
							|| me.getFloatValue(record.get('ndbTimeIn')) != 0 || me.getFloatValue(record.get('ndbTimeOut')) != 0) {

						isTimecardDayValid = false;
						errorList.push("You must not enter any times on Travel days " + dayOfWeek + " " + gridDate);
					}
				} else if (workStatus.toUpperCase() == "CANC") {
					if (me.getFloatValue(timeOutVal) != 0 || me.getFloatValue(record.get('travelToLeave')) != 0 || me.getFloatValue(record.get('travelToArrive')) != 0 || me.getFloatValue(record.get('travelFromLeave')) != 0
							|| me.getFloatValue(record.get('travelFromArrive')) != 0 || me.getFloatValue(record.get('sagMakeUpWardToIn')) != 0 || me.getFloatValue(record.get('sagMakeUpWardToOut')) != 0 || me.getFloatValue(record.get('sagMakeUpWardFromIn')) != 0
							|| me.getFloatValue(record.get('sagMakeUpWardFromOut')) != 0 || me.getFloatValue(record.get('meal1TimeIn')) != 0 || me.getFloatValue(record.get('meal1TimeOut')) != 0 || me.getFloatValue(record.get('meal2TimeIn')) != 0
							|| me.getFloatValue(record.get('meal2TimeOut')) != 0 || me.getFloatValue(record.get('ndbTimeIn')) != 0 || me.getFloatValue(record.get('ndbTimeOut')) != 0) {
						isTimecardDayValid = false;
						errorList.push("You must not enter any times on Cancel days " + dayOfWeek + " " + gridDate);
					}
				} else if (workStatus.toUpperCase() == "IDLE") {
					if (me.getFloatValue(record.get('travelToLeave')) != 0 || me.getFloatValue(record.get('travelToArrive')) != 0 || me.getFloatValue(record.get('travelFromLeave')) != 0 || me.getFloatValue(record.get('travelFromArrive')) != 0
							|| me.getFloatValue(record.get('sagMakeUpWardToIn')) != 0 || me.getFloatValue(record.get('sagMakeUpWardToOut')) != 0 || me.getFloatValue(record.get('sagMakeUpWardFromIn')) != 0 || me.getFloatValue(record.get('sagMakeUpWardFromOut')) != 0
							|| me.getFloatValue(record.get('meal1TimeIn')) != 0 || me.getFloatValue(record.get('meal1TimeOut')) != 0 || me.getFloatValue(record.get('meal2TimeIn')) != 0 || me.getFloatValue(record.get('meal2TimeOut')) != 0
							|| me.getFloatValue(record.get('ndbTimeIn')) != 0 || me.getFloatValue(record.get('ndbTimeOut')) != 0) {
						isTimecardDayValid = false;
						errorList.push("You must not enter Meals, etc. on Idle days " + dayOfWeek + " " + gridDate);
					}
				} 

				if (me.getFloatValue(record.get('travelHours')) != 0) {
					if (workStatus.toUpperCase() != "WORK"
							&& (me.getFloatValue(timeInVal) == 0 && me.getFloatValue(timeOutVal) == 0 && me.getFloatValue(timeInVal) == 0 && me.getFloatValue(record.get('travelToLeave')) == 0 && me.getFloatValue(record.get('travelToArrive')) == 0
									&& me.getFloatValue(record.get('travelFromLeave')) == 0 && me.getFloatValue(record.get('travelFromArrive')) == 0 && me.getFloatValue(record.get('sagMakeUpWardToIn')) == 0 && me.getFloatValue(record.get('sagMakeUpWardToOut')) == 0
									&& me.getFloatValue(record.get('sagMakeUpWardFromIn')) == 0 && me.getFloatValue(record.get('sagMakeUpWardFromOut')) == 0 && me.getFloatValue(record.get('meal1TimeIn')) == 0 && me.getFloatValue(record.get('meal1TimeOut')) == 0
									&& me.getFloatValue(record.get('meal2TimeIn')) == 0 && me.getFloatValue(record.get('meal2TimeOut')) == 0 && me.getFloatValue(record.get('ndbTimeIn')) == 0 && me.getFloatValue(record.get('ndbTimeOut')) == 0)) {
						isTimecardDayValid = false;
						errorList.push("You can only enter Travel on worked days " + dayOfWeek + " " + gridDate);
					}
				}

				if (me.getFloatValue(record.get('unPaidTravelHoursTo')) != 0) {
					if (workStatus.toUpperCase() != "WORK"
							&& (me.getFloatValue(timeInVal) == 0 && me.getFloatValue(timeOutVal) == 0 && me.getFloatValue(timeInVal) == 0 && me.getFloatValue(record.get('travelToLeave')) == 0 && me.getFloatValue(record.get('travelToArrive')) == 0
									&& me.getFloatValue(record.get('travelFromLeave')) == 0 && me.getFloatValue(record.get('travelFromArrive')) == 0 && me.getFloatValue(record.get('sagMakeUpWardToIn')) == 0 && me.getFloatValue(record.get('sagMakeUpWardToOut')) == 0
									&& me.getFloatValue(record.get('sagMakeUpWardFromIn')) == 0 && me.getFloatValue(record.get('sagMakeUpWardFromOut')) == 0 && me.getFloatValue(record.get('meal1TimeIn')) == 0 && me.getFloatValue(record.get('meal1TimeOut')) == 0
									&& me.getFloatValue(record.get('meal2TimeIn')) == 0 && me.getFloatValue(record.get('meal2TimeOut')) == 0 && me.getFloatValue(record.get('ndbTimeIn')) == 0 && me.getFloatValue(record.get('ndbTimeOut')) == 0)) {
						isTimecardDayValid = false;
						errorList.push("You can only enter Hotel to Set Time on worked days " + dayOfWeek + " " + gridDate);
					}
				}

				if (me.getFloatValue(record.get('unPaidTravelHoursTo')) != 0) {
					if (workStatus.toUpperCase() != "WORK"
							&& (me.getFloatValue(timeInVal) == 0 && me.getFloatValue(timeOutVal) == 0 && me.getFloatValue(timeInVal) == 0 && me.getFloatValue(record.get('travelToLeave')) == 0 && me.getFloatValue(record.get('travelToArrive')) == 0
									&& me.getFloatValue(record.get('travelFromLeave')) == 0 && me.getFloatValue(record.get('travelFromArrive')) == 0 && me.getFloatValue(record.get('sagMakeUpWardToIn')) == 0 && me.getFloatValue(record.get('sagMakeUpWardToOut')) == 0
									&& me.getFloatValue(record.get('sagMakeUpWardFromIn')) == 0 && me.getFloatValue(record.get('sagMakeUpWardFromOut')) == 0 && me.getFloatValue(record.get('meal1TimeIn')) == 0 && me.getFloatValue(record.get('meal1TimeOut')) == 0
									&& me.getFloatValue(record.get('meal2TimeIn')) == 0 && me.getFloatValue(record.get('meal2TimeOut')) == 0 && me.getFloatValue(record.get('ndbTimeIn')) == 0 && me.getFloatValue(record.get('ndbTimeOut')) == 0)) {
						isTimecardDayValid = false;
						errorList.push("You can only enter Hotel to Set Time on worked days " + dayOfWeek + " " + gridDate);
					}
				}

				if (me.getFloatValue(record.get('unPaidTravelHoursFrom')) != 0) {
					if (workStatus.toUpperCase() != "WORK"
							&& (me.getFloatValue(timeInVal) == 0 && me.getFloatValue(timeOutVal) == 0 && me.getFloatValue(timeInVal) == 0 && me.getFloatValue(record.get('travelToLeave')) == 0 && me.getFloatValue(record.get('travelToArrive')) == 0
									&& me.getFloatValue(record.get('travelFromLeave')) == 0 && me.getFloatValue(record.get('travelFromArrive')) == 0 && me.getFloatValue(record.get('sagMakeUpWardToIn')) == 0 && me.getFloatValue(record.get('sagMakeUpWardToOut')) == 0
									&& me.getFloatValue(record.get('sagMakeUpWardFromIn')) == 0 && me.getFloatValue(record.get('sagMakeUpWardFromOut')) == 0 && me.getFloatValue(record.get('meal1TimeIn')) == 0 && me.getFloatValue(record.get('meal1TimeOut')) == 0
									&& me.getFloatValue(record.get('meal2TimeIn')) == 0 && me.getFloatValue(record.get('meal2TimeOut')) == 0 && me.getFloatValue(record.get('ndbTimeIn')) == 0 && me.getFloatValue(record.get('ndbTimeOut')) == 0)) {
						isTimecardDayValid = false;
						errorList.push("You can only enter Set to Hotel Time on worked days " + dayOfWeek + " " + gridDate);
					}
				}

				if (me.getFloatValue(record.get('timeSetDismissal')) != 0) {
					if (workStatus.toUpperCase() != "WORK"
							&& (me.getFloatValue(timeInVal) == 0 && me.getFloatValue(timeOutVal) == 0 && me.getFloatValue(timeInVal) == 0 && me.getFloatValue(record.get('travelToLeave')) == 0 && me.getFloatValue(record.get('travelToArrive')) == 0
									&& me.getFloatValue(record.get('travelFromLeave')) == 0 && me.getFloatValue(record.get('travelFromArrive')) == 0 && me.getFloatValue(record.get('sagMakeUpWardToIn')) == 0 && me.getFloatValue(record.get('sagMakeUpWardToOut')) == 0
									&& me.getFloatValue(record.get('sagMakeUpWardFromIn')) == 0 && me.getFloatValue(record.get('sagMakeUpWardFromOut')) == 0 && me.getFloatValue(record.get('meal1TimeIn')) == 0 && me.getFloatValue(record.get('meal1TimeOut')) == 0
									&& me.getFloatValue(record.get('meal2TimeIn')) == 0 && me.getFloatValue(record.get('meal2TimeOut')) == 0 && me.getFloatValue(record.get('ndbTimeIn')) == 0 && me.getFloatValue(record.get('ndbTimeOut')) == 0)) {

						isTimecardDayValid = false;
						errorList.push("You can only enter Set Dismissal on worked days " + dayOfWeek + " " + gridDate);
					}
				}

				if ((me.getFloatValue(record.get('unPaidTravelHoursTo')) != 0 || me.getFloatValue(record.get('unPaidTravelHoursFrom')) != 0) && (record.get('workZone').toUpperCase() == "" || record.get('workZone').toUpperCase() != "DISTANT")) {
					if (me.getFloatValue(record.get('unPaidTravelHoursTo')) != 0) {
						isTimecardDayValid = false;
						errorList.push("Work Zone must equal 'Distant' to use 'Unpaid Travel' field(s)  " + dayOfWeek + " " + gridDate);
					} else {
						isTimecardDayValid = false;
						errorList.push("Work Zone must equal 'Distant' to use 'Unpaid Travel' field(s) " + dayOfWeek + " " + gridDate);
					}
				}

				if ((me.getFloatValue(record.get('unPaidTravelHoursTo')) != 0 || me.getFloatValue(record.get('unPaidTravelHoursFrom')) != 0) && (me.getFloatValue(record.get('travelHours')) != 0)) {
					isTimecardDayValid = false;
					errorList.push("You cannot enter 'Drive Time' on the same work date as 'Unpaid Travel'. Please remove one " + dayOfWeek + " " + gridDate);
				}

				if (me.getFloatValue(record.get('unPaidTravelHoursFrom')) != 0 && (me.getFloatValue(record.get('timeSetDismissal')) != 0)) {
					isTimecardDayValid = false;
					errorList.push("You cannot enter a 'Set Dismissal' time on the same work date as 'Unpaid Travel' at the end of the day. Please remove one  " + dayOfWeek + " " + gridDate);
				}

				if ((me.getFloatValue(record.get('travelToLeave')) != 0 || me.getFloatValue(record.get('travelToArrive')) != 0 || me.getFloatValue(record.get('travelFromArrive')) != 0 || me.getFloatValue(record.get('travelFromLeave')) != 0)
						&& me.getFloatValue(record.get('timeSetDismissal')) != 0) {
					isTimecardDayValid = false;
					errorList.push("You cannot enter a 'Set Dismissal' time on the same work date as 'Paid Travel Hours'  " + dayOfWeek + " " + gridDate);
				}

				if (workStatus.toUpperCase() == "HOL" || workStatus.toUpperCase() == "HOLNOPAY" || workStatus.toUpperCase() == "HOLPAY") {
					if (record.get('isHoliday') == 0 || record.get('isHoliday') == false) {
						isTimecardDayValid = false;
						errorList.push("You can only use Work Status " + record.get('workStatusDescription').toUpperCase() + "  on Holidays " + dayOfWeek + " " + gridDate);
					}

					if (me.getFloatValue(record.get('travelToLeave')) != 0 || me.getFloatValue(record.get('travelToArrive')) != 0 || me.getFloatValue(record.get('travelFromLeave')) != 0 || me.getFloatValue(record.get('travelFromArrive')) != 0
							|| me.getFloatValue(record.get('sagMakeUpWardToIn')) != 0 || me.getFloatValue(record.get('sagMakeUpWardToOut')) != 0 || me.getFloatValue(record.get('sagMakeUpWardFromIn')) != 0 || me.getFloatValue(record.get('sagMakeUpWardFromOut')) != 0
							|| me.getFloatValue(record.get('meal1TimeIn')) != 0 || me.getFloatValue(record.get('meal1TimeOut')) != 0 || me.getFloatValue(record.get('meal2TimeIn')) != 0 || me.getFloatValue(record.get('meal2TimeOut')) != 0
							|| me.getFloatValue(record.get('ndbTimeIn')) != 0 || me.getFloatValue(record.get('ndbTimeOut')) != 0) {
						isTimecardDayValid = false;
						errorList.push("You must not enter Meals, etc. on HOLPAY days  " + dayOfWeek + " " + gridDate);
					}

				}

				if (Helper.getClientType() == 'COMMERCIAL') {
					if (me.lookupReference('payPremiumOTCheckBox').getValue() == 1 && me.getFloatValue(record.get('scaleOtRate')) > 0) {
						isTimecardDayValid = false;
						errorList.push("You cannot specify both Premium Pay and Scale OT Rate, either uncheck the Premium OT option or clear the Scale OT Rate " + dayOfWeek + " " + gridDate);

					}
				} else if (Helper.getClientType() == 'VENUE') {
					var jobTitle = me.lookupReference('jobTitleCombo').getRawValue();
					if (jobTitle == record.get('jobTitle') && (me.getFloatValue(record.get('job100')) > 0 || me.getFloatValue(record.get('job150')) > 0 || me.getFloatValue(record.get('job200')) > 0)) {
						isTimecardDayValid = false;
						errorList.push("You can only specify Job hours when a different Job Title is selected " + dayOfWeek + " " + gridDate);

					}
					if (me.getFloatValue(record.get('job100')) > 0 || me.getFloatValue(record.get('job150')) > 0 || me.getFloatValue(record.get('job200')) > 0) {
						if (me.getFloatValue(record.get('venueBaseMaintenance100')) > 0 || me.getFloatValue(record.get('venueBaseMaintenance150')) > 0 || me.getFloatValue(record.get('venueBaseMaintenance200')) > 0 || me.getFloatValue(record.get('venueLoading100')) > 0
								|| me.getFloatValue(record.get('venueLoading150')) > 0 || me.getFloatValue(record.get('venueLoading200')) > 0

						) {
							isTimecardDayValid = false;
							errorList.push("You cannot mix Split Days with Base Maintenance or Truck Loading " + dayOfWeek + " " + gridDate);

						}
					}

				}

				if (isTimecardDayValid) {
					if (me.getFloatValue(timeOutVal) > 0 || (record.get('workStatusDescription')  != null && record.get('workStatusDescription')  != undefined && record.get('workStatusDescription').length > 0)) {
						numOfEnteredRows++;
					}
				}
				if (!isTimecardDayValid) {
					isValid = false;
				}

			}

			if (isValid && numOfEnteredRows == 0) {
				isValid = false;
				errorList.push("You must enter data for the week before pressing 'Compute'");
				me.errorList = errorList;

			}
			if (errorList.length > 0) {
				me.errorList = errorList;
				isValid = false;
			}
			return isValid;
		} catch (e) {
			Ext.log.error(me.$className + ': Unhandled Exception: ', e.description || e.message);
			throw e;
		}
	},

	clientProdJobNumberRenderer : function(value, metaData, record, rowIndex, colIndex, store, view) {
		var me = this;
		var clientProdJobNumberList = me.getStore('clientProductionJobNumberComboList');
		var cpjnRecord = clientProdJobNumberList.findRecord('clientProductionJobNumberId', value);
		if (cpjnRecord != null) {
			return cpjnRecord.get('productionJobNumberDescription');
		} else {
			return "";
		}
	},

	
	/*
	 * workStatusRenderer : function(value, metaData, record, rowIndex, colIndex, store, view) { var me = this; var workStatusList = me.getStore('workStatusComboList'); var workStatusRecord = workStatusList.findRecord('workStatus', value); if (workStatusRecord != null) { return
	 * workStatusRecord.get('workStatusDescription'); } else { return ""; } },
	 */ 

	workLocationRenderer : function(value, metaData, record, rowIndex, colIndex, store, view) {
		var me = this;
		var workLocationList = me.getStore('workLocationComboList');
		var workIndex = workLocationList.findExact('projectLocationId', value);
		if (workIndex >= 0) {
			return workLocationList.getAt(workIndex).get('locationCode');
		}
		return "";
	},

	jobTitleRenderer : function(value, metaData, record, rowIndex, colIndex, store, view) {
		var me = this;
		var jobTitleList = me.getStore('jobTitleComboList');
		var jobTitleIndex = jobTitleList.findExact('occupationCode', value);

		if (jobTitleIndex < 0) {
			return "";
		}
		return jobTitleList.getAt(jobTitleIndex).get('jobTitle');
	},
	
	sickOrVacationRenderer : function(value, metaData, record, rowIndex, colIndex, store, view) {
		var me = this;
		var sickOrVacationList = me.getStore('sickOrVacationComboList');
		var sickOrVacationIndex = sickOrVacationList.findExact('sickOrVacation', value);

		if (sickOrVacationIndex < 0) {
			return "";
		}
		return sickOrVacationList.getAt(sickOrVacationIndex).get('description');
	},

	comboValueRenderer : function(value, metaData, record, rowIndex, colIndex, store, view) {
		var editor = metaData.column.getEditor();
		var comboStore = editor.getStore();
		var index = comboStore.findExact(metaData.column.dataIndex, value);

		if (index < 0) {
			return "";
		}
		return comboStore.getAt(index).get(editor.displayField);
	},

	renderFloatValue : function(value, metaData, record, rowIndex, colIndex, store, view) {
		return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
	},

	getFloatValue : function(value) {
		var me = this;
		var toggle = this.lookupReference('crewTimeFormatToggle');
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
	
	onSelectWorkStatus : function(combo, record) {
		var me = this;
		if (me.isOpen()) {
			var view =  me.getView(),
			timecardGrid = view.down('#crewTimecardGridId'),
			editingPlugin = timecardGrid ? timecardGrid.editingPlugin : null,
			editingRec = editingPlugin ? editingPlugin.activeRecord : null;
			
			if(editingRec && combo.getSelectedRecord() && combo.getSelectedRecord().get('isDisallowInOutTimes')) {
				editingRec.set({
					'timeIn' : '',
					'timeOut' : ''
				});
			}
			if (editingRec && combo.getSelectedRecord() && !combo.getSelectedRecord().get('isShowPensionGross')) {
				editingRec.set({
					'pensionGross' : ''
				});
			}
			if (editingRec && combo.getSelectedRecord() && !combo.getSelectedRecord().get('isShowPensionUnits')) {
				editingRec.set({
					'pensionUnits' : ''
				});
			}
		}
	},
	
	onGridEditorBeforeEdit : function(editor, ctx, eOpts) {
		var me = this;
		me.currentRowIndex = ctx.rowIdx;
		me.currentColIndex = ctx.colIdx;
		var record = ctx.record;
		if (ctx.column.dataIndex == "pensionGross" || ctx.column.dataIndex == "pensionUnits") {
			if (record.get('workStatusDescription') == null) {
				return false;
			} else {
				var workStatusList = me.getStore('workStatusComboList');
				var workStatusIndex = workStatusList.findExact('workStatusDescription', record.get('workStatusDescription'));
				if (workStatusIndex >= 0) {
					var isShowPensionGross = workStatusList.getAt(workStatusIndex).get('isShowPensionGross');
					var isShowPensionUnits = workStatusList.getAt(workStatusIndex).get('isShowPensionUnits');
					if (isShowPensionGross == 0 && ctx.column.dataIndex == "pensionGross") {
						return false;
					} else if (isShowPensionUnits == 0 && ctx.column.dataIndex == "pensionUnits") {
						return false;
					}
				} else {
					return false;
				}
			}
		} else if ((ctx.column.dataIndex == "timeIn" || ctx.column.dataIndex == "timeOut") && !Ext.isEmpty(record.get('workStatusDescription'))) {
			var workStatusList = me.getStore('workStatusComboList');
			var workStatusIndex = workStatusList.findExact('workStatusDescription', record.get('workStatusDescription'));
			if (workStatusIndex >= 0) {
				var isDisallowInOutTimes = workStatusList.getAt(workStatusIndex).get('isDisallowInOutTimes');
				if (isDisallowInOutTimes == 1) {
					return false;
				}
			}
		}else if(ctx.column.dataIndex == "sickOrVacationHours"){
			var comboValue = record.get('sickOrVacation');
			if(comboValue == "SB"){
                ctx.column.getEditor().setMaxValue(24);
            }else{
                ctx.column.getEditor().setMaxValue(8);
            }
        }
	},
	
	onTimecardEntryBtnClick : function(btn, event, eOpts) {
		var me = this;
		var srcFile = 'resources/CapsPayHelp/CrewTimecard.pdf';
		me.showTimecardPdfFile(srcFile);
	},
	
	showTimecardPdfFile : function(srcFile) {
		var me = this;
		var win = Ext.create('Ext.window.Window', {
			title : 'Timecard Entry',
			width: '80%',
            height: '90%',
            modal   : true,
            closable : true,
			items : [{
				xtype: 'component',
	            autoEl: {
	                tag: 'iframe',
	                style: 'height: 100%; width: 100%; border: none; frameborder=0',
	                src: srcFile
	            }
			}]
		});
		win.show();
	},
	
	onAddClicked : function(btn){
		var me = this;
		var grossRoundValue=parseFloat(me.lookupReference('grossRoundValue').getValue());
		if(grossRoundValue < 0.25){
			var countValue =(grossRoundValue + 0.01).toFixed(2);
			me.lookupReference('grossRoundValue').setValue(countValue);
			me.lookupReference('subButton').enable();
			if(countValue == 0.25)me.lookupReference('addButton').disable();
		}		
	},
	
	onSubtractClicked : function(btn){
		var me = this;
		var grossRoundValue=parseFloat(me.lookupReference('grossRoundValue').getValue());
		if(grossRoundValue > -0.25){
			var countValue =(grossRoundValue - 0.01).toFixed(2);
			me.lookupReference('grossRoundValue').setValue(countValue);
			me.lookupReference('addButton').enable();
			if(countValue == -0.25)me.lookupReference('subButton').disable();
		}
	},

	onSaveCCClick : function(btn){
		var me = this;
		var timecardHeaderDetail = me.lookupReference('timecardHeaderPanel');
		var crewTimecardData = timecardHeaderDetail.getValues();
		if(!me.validateFields()){
			if (me.errorList != null && me.errorList.length > 0) {
				me.showErrors(me.errorList);
			}
			return;
		}
		var paramsObject = {
			timecardHeaderId : crewTimecardData.timecardHeaderId,

			tk1Value : crewTimecardData.tk1Value != "" ? crewTimecardData.tk1Value: null,
			tk2Value : crewTimecardData.tk1Value != "" ? crewTimecardData.tk2Value: null,
			tk3Value : crewTimecardData.tk3Value != "" ? crewTimecardData.tk3Value: null,
			tk4Value : crewTimecardData.tk4Value != "" ? crewTimecardData.tk4Value: null,
			tk5Value : crewTimecardData.tk5Value != "" ? crewTimecardData.tk5Value: null,
			tk6Value : crewTimecardData.tk6Value != "" ? crewTimecardData.tk6Value: null,
			tk7Value : crewTimecardData.tk7Value != "" ? crewTimecardData.tk7Value: null,
			tk8Value : crewTimecardData.tk8Value != "" ? crewTimecardData.tk8Value: null,
			tk9Value : crewTimecardData.tk9Value != "" ? crewTimecardData.tk9Value: null,
			tk10Value : crewTimecardData.tk10Value != "" ? crewTimecardData.tk10Value: null,

			timecardDayTrackingKeysList : me.getModifiedTimecardDayTrackingKeysList(),

			userId : Helper.getLoginUserId()
		};
		
		Ext.Ajax.request({
				url : "crewTimecardController/saveModifiedTkValues",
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
	},
	
	getModifiedTimecardDayTrackingKeysList : function(){
		var me = this;
		var timecardDayList = [];
		var timecardDayGridStore = me.lookupReference('crewTimecardGrid').getStore();
		for (var i = 0; i < timecardDayGridStore.getCount(); i++ ) {
			var timecardDay = timecardDayGridStore.getAt(i).getData();
			
			
			var details = {
				timecardDayId : (timecardDay.timecardDayId != "" ? timecardDay.timecardDayId : null),
			
				tk1Value : (timecardDay.tk1Value != "" ? timecardDay.tk1Value : null),
				tk2Value : (timecardDay.tk2Value != "" ? timecardDay.tk2Value : null),
				tk3Value : (timecardDay.tk3Value != "" ? timecardDay.tk3Value : null),
				tk4Value : (timecardDay.tk4Value != "" ? timecardDay.tk4Value : null),
				tk5Value : (timecardDay.tk5Value != "" ? timecardDay.tk5Value : null),
				tk6Value : (timecardDay.tk6Value != "" ? timecardDay.tk6Value : null),
				tk7Value : (timecardDay.tk7Value != "" ? timecardDay.tk7Value : null),
				tk8Value : (timecardDay.tk8Value != "" ? timecardDay.tk8Value : null),
				tk9Value : (timecardDay.tk9Value != "" ? timecardDay.tk9Value : null),
				tk10Value : (timecardDay.tk10Value != "" ? timecardDay.tk10Value : null)
				
			};
						
			timecardDayList.push(details);
		}
		return timecardDayList;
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

	updatePayrollSourceColor : function (timecardPayrollSource) {
		var me= this;
		var payrollSourceField = me.lookupReference('timecardPayrollSource');
		var value = timecardPayrollSource;
		if (payrollSourceField.inputEl) {
			if (value != undefined && value != 'CAPS') {
				payrollSourceField.inputEl.setStyle('color', 'brown');
			} else {
				payrollSourceField.inputEl.setStyle('color', 'black');
			}
		}
	},

	onDayJobTitleSelect : function(combo, record) {
		var me = this
		var grid = me.lookupReference('crewTimecardGrid').getSelectionModel().getSelection();
		if (grid.length > 0) {
			for (var i = 0; i < grid.length; i++) {
				if (record == null || record == '' || (combo.getSelectedRecord()!=null && grid[i].data.jobTitle != combo.getSelectedRecord().data.jobTitle )) {
					grid[i].set('scaleOtRate', "");
				}
			}
		}
	},

	validateTimeEntry : function(value, field) {
		var me = this;
	var toggle = this.lookupReference('crewTimeFormatToggle');
	if (!toggle) return true;

	var activeVal = toggle.getValue(); // 1 = Standard, 0 = Military

	// FIX ISSUE 5: Allow empty values without validation errors
	if (!value || value.trim() === '' || value === '0.00' || value === '00:00' || 
		value === '0.0' || value === '0:0' || value === '0' || value === '00' || value === '00.00') {
		return true; // Empty field is valid, no error
	}

	// Handle 3 digits: "830" → validate only (formatting happens in formatTimeEntry on blur)
	// Military Decimals 3-digit formatting is handled on blur in formatTimeEntry
	if (/^\d{3}$/.test(value) && activeVal == 1) {
		var digits = value.replace(/\D/g, "");
		var h = digits.slice(0, 1); // first digit = hour
		var m = digits.slice(-2);   // last 2 digits = minutes

		// Military Minutes: Validate minutes don't exceed 59
		if (parseInt(m, 10) > 59) {
			return "Invalid Time Format.";
		}
		// Validation only - formatting will be done in formatTimeEntry on blur
		// Removed: field.setValue() to prevent premature formatting during typing
	}
        
	// Handle 4 digits: "1145" → validate only (formatting happens in formatTimeEntry on blur)
	// Military Decimals 4-digit formatting is handled on blur in formatTimeEntry
	if (/^\d{4}$/.test(value) && activeVal == 1) {
		var digits = value.replace(/\D/g, "");
		var hh = digits.slice(0, 2);
		var mm = digits.slice(2, 4);

		// Military Minutes: Validate minutes don't exceed 59
		if (parseInt(mm, 10) > 59) {
			return "Invalid Time Format.";
		}
		// Validation only - formatting will be done in formatTimeEntry on blur
		// Removed: field.setValue() to prevent "1145" from becoming "01:145" during typing
	}

		if (activeVal == 1) { // Standard Time (Clock)
			var standardRegex =  /^$|^\d+(?:\:\d{0,2})?$/;
			if (!standardRegex.test(value)) {
				return "Invalid Time Format.";
			}
			if (value.indexOf(':') !== -1) {
				var parts = value.split(':');
				var minutes = parts[1];

				var hours =  parts[0];

				// allow incomplete typing like "12:" or "12:3"
				if (minutes === "" || minutes === undefined || minutes.length === 1) {
					return true;
				}

				// final minute check
				if (parseInt(minutes, 10) > 59) {
					return "Invalid Time Format.";
				}

				// if minutes are valid and exactly 2 digits, accept
				return true;
			}

			// If no ":" yet — validate hours only when value is 2+ digits (complete hour entry)
			return true;
		} else { // Military Time (Decimal)


			// ✅ allow any HOURS, only check format of decimal part if present

			var decimalRegex = /^$|^\d+(?:\.\d{0,2})?$/;   // allow digits or digits.oneOrTwoDigit
			if (value == "") {
				return true; // Allow empty values
			} else  if (!decimalRegex.test(value)) {
				return "Invalid Time Format.";
			}

			var allowedMinuteDecimals = [
				"00","02","03","05","07","08","10","12","13","15","17","18","20","22","23",
				"25","27","28","30","32","33","35","37","38","40","42","43","45","47","48",
				"50","52","53","55","57","58","60","62","63","65","67","68","70","72","73",
				"75","77","78","80","82","83","85","87","88","90","92","93","95","97","98"
			];

			// Validate 3-digit integers during typing (e.g. "831" -> last 2 digits "31" not in chart)
			// Skip for Drive Time (maxValue >= 100) where "999" is a valid hour prefix of "99900"
			var fieldMaxVal = field && (field.maxValue || (field.initialConfig && field.initialConfig.maxValue));
			if (/^\d{3}$/.test(value) && (!fieldMaxVal || fieldMaxVal < 100)) {
				var dp = value.slice(-2);
				if (allowedMinuteDecimals.indexOf(dp) === -1) {
					return "Invalid Time Format.";
				}
				return true;
			}

			// Validate 4-digit integers during typing (e.g. "1024" -> last 2 digits "24" not in chart)
			if (/^\d{4}$/.test(value)) {
				var dp2 = value.substr(2, 2);
				if (allowedMinuteDecimals.indexOf(dp2) === -1) {
					return "Invalid Time Format.";
				}
				return true;
			}

			var parts = value.split('.');

			// Only validate minutes if decimal part exists
			if (parts.length === 2) {
				var decimalPart = parts[1];

				// If user typed just `7.` or `12.` → do NOT show error yet
				if (decimalPart === "") {
					return true;
				}

				// Normalize 1-digit decimals to 2-digit
				if (decimalPart.length === 1) decimalPart += "0";

				// Validate ONLY minute-equivalent
				if (allowedMinuteDecimals.indexOf(decimalPart) === -1) {
					// me.showTimeConversionPopup("Invalid time entry, Please refer to the Time conversion chart");
					return "Invalid Time Format.";
				}

			}

			return true;
		}
		return true;
	},

	formatTimeEntry: function(field) {
		var val = field.getValue();

		if (val === null || val === undefined || val === 0 || val === '' || val === '0' || val === '0.00' || val === '0:00'|| val === '0.0'
			|| val === '0:0' || val === '00' || val === '00.00' || val === '00:00') {
			field.setValue('');
			return true;
		}

		val = String(val).trim();

		var toggle = this.lookupReference('crewTimeFormatToggle');
		var activeVal = toggle ? toggle.getValue() : null;
		if (Ext.isArray(activeVal)) activeVal = activeVal[0];

	if (/^\d+$/.test(val)) {
		val = String(parseInt(val, 10));
	}

	if (/^\d{3}$/.test(val)) {
		var digits = val.replace(/\D/g, "");
		var h = digits.slice(0, 1); // first digit = hour
		var m = digits.slice(-2);   // last 2 digits = minutes
		
		if (activeVal == 1) {
			// Military Minutes: Validate minutes don't exceed 59
			if (parseInt(m, 10) > 59) {
				// Invalid minutes, don't format
				field.markInvalid("Invalid Time Format.");
				return "Invalid Time Format.";
			}
			// Military Minutes: add leading zero and colon
			val = '0' + h + ':' + m;
		} else {
			// Military Decimals: "830" → "8.30" (first digit = integer hours, no leading zero)
			val = h + '.' + m;
		}
	}

	// Handle 4 digits: "0830" → "08:30" or "08.30"
	if (/^\d{4}$/.test(val)) {
		var hh = val.substr(0, 2);
		var mm = val.substr(2, 2);
		
		if (activeVal == 1) {
			// Military Minutes: Validate minutes don't exceed 59
			if (parseInt(mm, 10) > 59) {
				// Invalid minutes, blank the field
				field.setValue('');
				return true;
			}
			val = hh + ':' + mm;
		} else {
			val = hh + '.' + mm;
		}
	}

		if (activeVal == 1) {
			if (val.indexOf('.') !== -1) {
				return "Invalid Time Format.";
			}

			if (val.indexOf(':') === -1) {
				if (val.length >= 3) {
					var digits = val.replace(/\D/g, '');
					var h = digits.slice(0, digits.length - 2);
					var m = digits.slice(-2);
					val = Ext.String.leftPad(h, 2, '0') + ':' + Ext.String.leftPad(m, 2, '0');
				} else if (val.length === 2) {
					val = parseInt(val, 10) + ':00';
				} else if (val.length === 1 && val !== "") {
					// single digit -> 8 -> 08:00
					val = '0' + val + ':00';
				}
			} else {
				var parts = val.split(':');
				var h = parts[0];
				var m = parts[1] || '00';

				if (m.length === 1) {
					m = (parseInt(m, 10) * 10).toString();
				}

				h = Ext.String.leftPad(h, 2, '0');
				m = Ext.String.leftPad(m, 2, '0');

				val = h + ':' + m;
			}

			field.setValue(val);
            // update record so renderer gets correct value
            var editor = field.up('editor');
            if (editor && editor.context && editor.context.record) {
                editor.context.record.set(editor.context.field, val);
            }
			var parts = val.split(':');
			var max = field && (field.maxValue || (field.initialConfig && field.initialConfig.maxValue));

			if (max && parts.length >= 1) {
				var hourPart = parseInt(parts[0], 10);
				var minutePart = parts.length > 1 ? parseInt(parts[1], 10) : 0;

				// Check if hour exceeds max
				if (hourPart > max) {
					field.setValue('');
					if (editor && editor.context && editor.context.record) {
						editor.context.record.set(editor.context.field, '');
					}
					return "Invalid Time Format.";
				}

				// Check if minutes are valid (00–59)
				if (!isNaN(minutePart) && minutePart > 59) {
					field.setValue('');
					if (editor && editor.context && editor.context.record) {
						editor.context.record.set(editor.context.field, '');
					}
					return "Invalid Time Format.";
				}

				// If hour = max, minutes must be 00 (since 24:00 is the limit)
				if (hourPart === max && minutePart > 0) {
					field.setValue('');
					if (editor && editor.context && editor.context.record) {
						editor.context.record.set(editor.context.field, '');
					}
					return "Invalid Time Format.";
				}
			}
		} else {
			// 🔵 Military (Decimal): replace : with .
			if (val.indexOf(':') !== -1) {
				// Replace colon with dot if typed standard style
				return "Invalid Time Format.";
			}

			if (val.indexOf('.') === -1) {
				if (val.length >= 5) {
					// 5+ digits (e.g. Drive Time "99900" -> "999.00")
					var digits = val.replace(/\D/g, '');
					var h = digits.slice(0, digits.length - 2);
					var m = digits.slice(-2);
					val = h + '.' + m;
				} else if (val.length === 2) {
					val = parseInt(val, 10) + '.00';
				} else if (val.length === 1 && val !== "") {
					val = '0' + val + '.00';
				}
			} else {
                var num = parseFloat(val);

                if (!isNaN(num)) {
                    // Always keep 2 decimal places
                    var fixed = num.toFixed(2);    // "7.5" -> "7.50"

                    var parts = fixed.split('.');
                    var h = parts[0];
                    var m = parts[1];              // already 2 digits

                    // Pad hour if single digit
                    h = Ext.String.leftPad(h, 2, '0');

                    val = h + '.' + m;
                }
			}

			var editor = field.up('editor');
			var parts = val.split('.');
			var max = field && (field.maxValue || (field.initialConfig && field.initialConfig.maxValue));

			// Validate decimal part against conversion chart BEFORE updating field/record
			var allowedMinuteDecimals = [
				"00", "02", "03", "05", "07", "08", "10", "12", "13", "15", "17", "18", "20", "22", "23",
				"25", "27", "28", "30", "32", "33", "35", "37", "38", "40", "42", "43", "45", "47", "48",
				"50", "52", "53", "55", "57", "58", "60", "62", "63", "65", "67", "68", "70", "72", "73",
				"75", "77", "78", "80", "82", "83", "85", "87", "88", "90", "92", "93", "95", "97", "98"
			];

			if (parts.length === 2) {
				var minutePart = parts[1];
				// Normalize single-digit decimals to 2 digits (e.g. "5" -> "50")
				if (minutePart.length === 1) minutePart += "0";
				// Reject any decimal not in the time conversion chart
				if (allowedMinuteDecimals.indexOf(minutePart) === -1) {
					if (editor) editor.allowCommit = false;
					field.markInvalid("Invalid Time Format.");
					return "Invalid Time Format.";
				}
			}

			// Decimal is valid -- update field and record
			field.setValue(val);
			if (editor && editor.context && editor.context.record) {
				editor.context.record.set(editor.context.field, val);
			}

			if (max && parts.length >= 1) {
				var hourPart = parseInt(parts[0], 10);
				var hourMinutePart = parts.length > 1 ? parts[1] : "00";
				if (hourMinutePart.length === 1) hourMinutePart += "0";

				// Check if hour exceeds max
				if (hourPart > max) {
					field.setValue('');
					if (editor && editor.context && editor.context.record) {
						editor.context.record.set(editor.context.field, '');
					}
					return "Invalid Time Format.";
				}

				// If hour == max, ensure decimal part is "00" (e.g. 24.00)
				if (hourPart === max && hourMinutePart !== "00") {
					field.setValue('');
					if (editor && editor.context && editor.context.record) {
						editor.context.record.set(editor.context.field, '');
					}
					return "Invalid Time Format.";
				}
			}
		}
	},

	formatAsClock: function (value) {
		if (!value) return '';
		value = String(value).trim();

		// already has ":" → return as is
		if (value.indexOf(':') !== -1) {
			return value;
		}

		// fallback: if digits only, append :00
		return Ext.String.leftPad(value, 2, '0') + ':00';
	},

	onTimeFormatChanged: function() {
		var me = this;
		var grid = me.lookupReference('crewTimecardGrid');
		var store = grid.getStore();
		store.each(function(rec) {
			// FIX ISSUE 6: Clear "0.00", "00:00" values when switching formats
			// Process each time field
			var timeFields = ['timeIn', 'ndbTimeOut', 'ndbTimeIn', 'meal1TimeOut', 'meal1TimeIn', 
				'meal2TimeOut', 'meal2TimeIn', 'timeOut', 'unPaidTravelHoursFrom', 'travelHours', 
				'unPaidTravelHoursTo', 'sagMakeUpWardToIn', 'sagMakeUpWardToOut', 'sagMakeUpWardFromIn', 
				'sagMakeUpWardFromOut', 'travelFromLeave', 'travelToLeave', 'travelFromArrive', 'travelToArrive'];
			
			timeFields.forEach(function(fieldName) {
				var fieldValue = rec.get(fieldName);
				if (fieldValue && fieldValue !== "") {
					// Clear if it's a zero value
					if (fieldValue === '0.00' || fieldValue === '00:00' || fieldValue === '0.0' || 
						fieldValue === '0:0' || fieldValue === '0' || fieldValue === '00' || 
						fieldValue === '00.00' || fieldValue === '0:00') {
						rec.set(fieldName, '');
					} else {
						// Convert the time format
						var convertedValue = me.convertTimeEntry(fieldValue);
						rec.set(fieldName, convertedValue);
					}
				}
			});
		});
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
									w.updateLayout();   // ✅ recalc layout so scroll works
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
			win.updateLayout();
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

	convertTimeEntry : function(val) {
		// Don't convert empty, null, or zero-equivalent values
		if (!val || val === '' || val === '0' || val === '0.00' || val === '0:00' || 
		    val === '00' || val === '00.00' || val === '00:00' || val === '0.0' || val === '0:0') {
			return '';
		}
		
		var toggle = this.lookupReference('crewTimeFormatToggle');
		var activeVal = toggle ? toggle.getValue() : null;
		if (Ext.isArray(activeVal)) activeVal = activeVal[0];
		if (activeVal == 1) {
			// Standard (Clock)
			var convertedValue;
			if (/^\d+(\.\d+)?$/.test(val)) {
				// If user entered decimal → convert to HH:mm
				var num = parseFloat(val);
				// Skip if it's zero
				if (num === 0) return '';
				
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
			// else already looks like HH:mm → leave it alone
		} else {
			// Military (Decimal)
			var convertedMiltValue;
			if (val.indexOf(':') !== -1) {
				// Convert HH:mm to decimal
				var parts = val.split(':');
				var h = parseInt(parts[0], 10) || 0;
				var m = parseInt(parts[1], 10) || 0;
				
				// Skip if both are zero
				if (h === 0 && m === 0) return '';
				
				var decimal = h + m / 60;
				convertedMiltValue = decimal.toFixed(2).replace(/\.00$/, ''); // strip .00
			} else {
				// Normalize decimals
				var num = parseFloat(val);
				if (!isNaN(num)) {
					// Skip if zero
					if (num === 0) return '';
					convertedMiltValue = num.toFixed(2).replace(/\.00$/, '');
				}
			}
			return convertedMiltValue;
		}
	},
// ---------------------------------------------------------------------
// Retrieve the inheritance rules for MP Approved status
// ---------------------------------------------------------------------
	setMpApprovedState: function () {
		var batchId = Helper.getBatchId();
		var inheritData = Helper.getInheritMpApprovedStatus(batchId);

		if (!inheritData) {
			//console.warn("No inheritance data returned for batch:", batchId);
			return;
		}

		// Extract the data safely (works for model instances and raw JSON)
		var mpData = inheritData.data || inheritData;

		// Normalize to array
		if (!Ext.isArray(mpData)) {
			mpData = [mpData];
		}

		// Get store safely
		var store = this.getStore('inheritMpApprovedStatus');
		if (!store) {
			//console.error("Store 'inheritMpApprovedStatus' not found.");
			return;
		}

		// Load data
		store.loadData(mpData, false);
	},

// ---------------------------------------------------------------------
// Decides whether MP defaults should apply based on inheritance rules
// ---------------------------------------------------------------------
	setMpAllowedDefault: function () {
		var me = this;

		var inheritStore = me.getStore('inheritMpApprovedStatus');
		var rec = inheritStore && inheritStore.first();
		if (!rec) {
			return;
		}

		var contractInherited = rec.get('contractIs111MpApproved');
		var batchInherited    = rec.get('batchIs111MpApproved');

		var MPApprovedColumn = me.lookupReference('MPApprovedColumn');

		var defaultsApplied = me.applyMpDefaults(contractInherited, batchInherited, MPApprovedColumn);

		if (defaultsApplied){
			return;
		}

		var hasCheckBoxes = me.hasAnyMpCheckboxChecked();
		if (hasCheckBoxes) {
			if (MPApprovedColumn) {
				MPApprovedColumn.setHidden(false);
			}
			// if (!me.isOpen()) {
			// 	me.applyMpCheckboxState(false);
			// }
		} else {
			if (MPApprovedColumn) {
				MPApprovedColumn.setHidden(true);
			}
		}
	},
// ---------------------------------------------------------------------
// Ensures store is fully loaded before applying default MP values
// ---------------------------------------------------------------------
	applyMpDefaults: function (contractInherited, batchInherited, MPApprovedColumn) {
		var me = this;
		var grid = me.lookupReference('crewTimecardGrid');

		var defaultValueSet = false;
		if (!grid) {
			return defaultValueSet;
		}

		var store = grid.getStore();
		if (!store) {
			return defaultValueSet;
		}

		var hideMPApprovedColumnButton = false;

		store.each(function (rec) {
			var isNewTimecard = !rec.get('timecardHeaderId');
			var isNewRow      = !rec.get('timecardDayId');
			var needsInit     = !rec.get('_mpInitDone');

			if (isNewTimecard && isNewRow && needsInit) {
				defaultValueSet = true;
				if (contractInherited === 0) {
					hideMPApprovedColumnButton = true
					rec.set({
						is111MpApproved: 0,
						_mpInitDone: 1
					});
				} else {
					if(batchInherited === 1) {
						rec.set({
							is111MpApproved: 1,
							_mpInitDone: 1
						});
					} else {
						rec.set({
							is111MpApproved: 0,
							_mpInitDone: 1
						});
					}
				}
			}
		});

		if (hideMPApprovedColumnButton) {
			if (MPApprovedColumn) {
				MPApprovedColumn.setHidden(true);
			}
		}
		return defaultValueSet;
	},
// --------------------------------------------------------------------
// Enable or disable MP-related checkboxes based on a flag
// ---------------------------------------------------------------------
	applyMpCheckboxState: function (enabledFlag) {
		var me = this;
		var grid = me.lookupReference('crewTimecardGrid');

		if (!grid) {
			return;
		}

		// Normalize flag to boolean
		var enable = (enabledFlag === true || enabledFlag === 1);

		// List of checkbox column references to control
		var checkboxRefs = [
			'MPApprovedColumn'
		];

		Ext.Array.each(checkboxRefs, function (ref) {
			var column = me.lookupReference(ref);
			if (column) {
				column.setDisabled(!enable);
			}
		});
	},
	// --------------------------------------------------------------------
	// Returns true if any MP-related checkbox is checked in the grid
	// --------------------------------------------------------------------
	hasAnyMpCheckboxChecked: function () {
		var me = this;
		var grid = me.lookupReference('crewTimecardGrid');

		if (!grid) {
			return false;
		}

		var store = grid.getStore();
		if (!store) {
			return false;
		}

		var isChecked = false;

		store.each(function (record) {
			// is111MpApproved is the dataIndex of MPApprovedColumn
			if (record.get('is111MpApproved') === true ||
				record.get('is111MpApproved') === 1) {
				isChecked = true;
				return false; // stop iteration early
			}
		});

		return isChecked;
	},

	isUnionAndMpApproved : function(unionLocalId) {
		var me = this;
		var paramsObject = {
			unionLocalId : unionLocalId
		};

		Ext.Ajax.request({
			url : 'crewTimecardController/isUnionAndMpApproved',
			timeout : 360000,
			method : 'POST',
			params : paramsObject,
			success : function(response) {
				try {
					var data = Ext.decode(response.responseText);
					var grid = me.lookupReference('crewTimecardGrid');
					var store = grid.getStore();
					if (data == 1) {
						me.showHideMPApprovedColumns(true, true);
						if (!me.crewTimecardData.timecardHeaderId > 0) {
							var inheritStore = me.getStore('inheritMpApprovedStatus');
							var rec = inheritStore && inheritStore.first();
							if (!rec) {
								return;
							}

							var batchInherited = rec.get('batchIs111MpApproved');
							var defaultValueSet = 0;
							if (batchInherited == 1) {
								defaultValueSet = 1;
							}
							store.each(function (rec) {
								rec.set({
									is111MpApproved: defaultValueSet
								});
							});
						}
					} else {
						me.showHideMPApprovedColumns(false, true);
						var defaultValueSet = 0;
						store.each(function (rec) {
							rec.set({
								is111MpApproved: defaultValueSet
							});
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
	},



	getUniqueContractId : function(contractId) {
		var me = this;
		var paramsObject = {
			contractId : contractId
		};

		Ext.Ajax.request({
			url : 'crewTimecardController/getUniqueContractId',
			timeout : 360000,
			method : 'POST',
			params : paramsObject,
			success : function(response) {
				try {
					var data = Ext.decode(response.responseText);
					if (data == 1) {
						me.showHideMPApprovedColumns(true, true);
					} else {
						me.showHideMPApprovedColumns(false, true);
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
});	