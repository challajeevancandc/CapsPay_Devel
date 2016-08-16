/*
 * Crew Timecard  viewController
 * @author kshahu
 * */

Ext
		.define(
				'CapsPay.view.timecard.crewtimecard.CrewTimecardController',
				{
					extend : 'Ext.app.ViewController',
					alias : 'controller.crewtimecard-viewctrl',
					requires : ['Ext.data.Store', 'CapsPay.model.timecard.CrewTimecard', 'CapsPay.view.timecard.expense.Expense', 'CapsPay.view.timecard.RulesWindow', 'CapsPay.view.timecard.detail.TimecardDetail', 'CapsPay.model.timecard.Detail', 'CapsPay.view.timecard.deduction.Deduction',
							'CapsPay.view.timecard.fringe.Fringe', 'CapsPay.view.timecard.total.TimecardTotal', 'CapsPay.view.timecard.ClientValidationWindow', 'CapsPay.view.common.eoremployeesearch.EorEmployeeSearch'],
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

					loadEorEmployeeList : function() {
						var me = this;
						var eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0].getValue();
						var employeeSearchCombo = me.lookupReference('empSearchCombo');
						var searchType = employeeSearchCombo.getValue();
						var params = {
							'eorId' : eorId,
							'searchType' : searchType,
							'searchBy' : ''
						};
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
							if (!Helper.isClientUser()) {
								me.getEorEmployeeList(params);
							} else {
								me.getExternalEorEmployee(params);
							}

						} else if (searchType == "SSN4LastName") {
							var ssn = me.lookupReference('txtEmployee').getValue();
							var lastName = me.lookupReference('txtEmployee1').getValue();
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
							params.searchBy = lastName + '#' + firstName;
							me.getEorEmployeeList(params);
						}
					},

					getExternalEorEmployee : function(params) {
						var me = this;
						var ssn = me.lookupReference('txtSSN').getValue();
						var eorEmployeeExternalSearchStore = me.getStore('eorEmpolyeeExternalSearchList');
						eorEmployeeExternalSearchStore.getProxy().setExtraParams({
							'eorId' : Ext.ComponentQuery.query('#headerEorComboItemId')[0].getValue(),
							'clientId' : Helper.getClientId(),
							'SSN' : ssn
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
									me.getCrewTimecardDefaultsSettingByExternalSsn(ssn, null);
								} else if (eorEmployeeExternalSearchStore.getCount() == 1) {
									var selectedRecord = eorEmployeeExternalSearchStore.getAt(0);
									me.isExternalUser = 0;
									me.lookupReference('txtSSN').setValue(selectedRecord.get('ssn'));
									// populate the defaults for this employee
									me.getCrewTimecardDefaultsSettingBySsn(selectedRecord, null);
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
								if (eorEmployeeCheckSearchStore.getCount() == 0) {
									hourCardEmployeeSearchWindow.destroy();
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
									} else if (params.searchType == "Phone" || params.searchType == "Corp" || params.searchType == "CorpFedId") {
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
							crewTimecardGrid.getView().setHeight(170);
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
						} else {
							me.lookupReference('taxFrequencyCombo').hide();
						}

						if ((Helper.getClientType() != "COMMERCIAL" && Helper.getClientType() != "VENUE")) {
							me.lookupReference('studioDspField').show();
							me.lookupReference('distantFieldSet').show();
						} else {
							me.lookupReference('studioDspField').hide();
							me.lookupReference('distantFieldSet').hide();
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
							me.lookupReference('trackingKeysFieldSet').hide();
						} else {
							me.lookupReference('trackingKeysFieldSet').show();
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
							me.lookupReference('arrowNext').hide();
							me.lookupReference('arrowPrev').hide();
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
						if (Helper.getClientType() == "COMMERCIAL" && !Helper.isInternalUser()) {
							me.lookupReference('ndbTimeOutColumn').setHidden(true);
							me.lookupReference('ndbTimeInColumn').setHidden(true);
						} else {
							me.lookupReference('ndbTimeOutColumn').setHidden(!isCommercial);
							me.lookupReference('ndbTimeInColumn').setHidden(!isCommercial);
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

						// show/hide grid buttons
						if (!Helper.isVenue(Helper.getClientType(), Helper.getTimecardType())) {
							me
									.lookupReference('gridButtons')
									.add(
											[
													{
														xtype : 'button',
														text : 'Halfday',
														reference : 'halfdayButton',
														enableToggle : true,
														tooltip : "Click this button to pay a half day.  *Please note that for the majority of commercial union contracts half days are not permitted and 8 hours at scale is the minimum that can be paid.",
														listeners : {
															toggle : function() {
																me.showHideHalfdayColumns(false);
															}
														}
													},
													{
														xtype : 'button',
														text : 'Ded 2nd Meal',
														reference : 'meal2DeductionButton',
														enableToggle : true,
														tooltip : "Click this button to add 2nd Meal in and out times that are to be DEDUCTED from hours paid.",
														listeners : {
															toggle : function() {
																me.showHideMeal2Columns(false);
															}
														}
													},
													{
														xtype : 'button',
														text : 'Drive Time',
														enableToggle : true,
														hidden : true,
														tooltip : "Click this button to add drive time that is to be paid at STRAIGHT TIME (usually used when a job is 'out of the zone').  The value for this field should be the  TOTAL drive time for the day to be paid at straight time.  *Please note this field should NOT be used when a location is considered to be distant/overnight.",
														reference : 'hideDriveTimeButton',
														listeners : {
															toggle : function() {
																me.showHideTravelColumns(false);
															}
														}
													}]);

							if (Helper.getClientType() == "COMMERCIAL") {
								me
										.lookupReference('gridButtons')
										.add(
												{
													xtype : 'button',
													text : 'Unpaid Travel',
													reference : 'unpaidTravelButton',
													tooltip : "Click this button to indicate the amount of time to be deducted for travel to/from hotel to/from set on a DISTANT location under the CPA.  *Please note the maximum deductible travel time is 1 hour total per day.  If you enter more than I hour on any given day, the maximum that will be deducted is 1 hour starting from the 1st part of the day.  Use hotel departure and arrival for your 'Time In' and 'Out'.  You must enter time both at the beginning and end of the day.",
													enableToggle : true,
													listeners : {
														toggle : function() {
															me.showHideUnpaidTravelColumns(false);
														}
													}
												});
								if (Helper.getTimecardType() == null || Helper.getTimecardType() == "C" || Helper.getTimecardType() == "CREW") {
									me.lookupReference('unpaidTravelButton').show();
								} else {
									me.lookupReference('unpaidTravelButton').hide();
								}

							}

							me.lookupReference('gridButtons').add({
								xtype : 'button',
								text : "Add'l Job Title",
								reference : 'jobTitleButton',
								tooltip : "Click this button to change an employee's job title within the same union and/or rate for the day.  To change an employee's job title AND union, open a separate   *Please note two different unions for the same employee cannot be paid on the same",
								enableToggle : true,
								listeners : {
									toggle : function() {
										me.showHideOccupationColumns(false);
									}
								}
							});

							if (Helper.getTimecardType() == null || Helper.getTimecardType() == "C" || Helper.getTimecardType() == "CREW" || Ext.isEmpty(me.lookupReference('rateUnitCombo').getValue()) || (me.lookupReference('rateUnitCombo').getRawValue() == "Week")) {
								me.lookupReference('jobTitleButton').show();
							} else {
								me.lookupReference('jobTitleButton').hide();
							}
							me
									.lookupReference('gridButtons')
									.add(
											{
												xtype : 'button',
												text : "Add'l Work Locs",
												reference : 'addWorkLocationButton',
												tooltip : "Click this button to change the location on any given day for an employee.  If a location is not indicated on a day, the day's location will default from the timecard header.  *Please note the only locations that will be available for selection will be those that have been indicated as locations for the project by the production company administrator of CAPSPay.  If you require an additional location to be added please speak to the company administrator.",
												enableToggle : true,
												listeners : {
													toggle : function() {
														me.showHideLocationColumns(false);
													}
												}
											});

							if (Helper.isInternalUser() || Helper.getClientType() != "COMMERCIAL") {
								me.lookupReference('gridButtons').add([{
									xtype : 'button',
									text : 'Status',
									enableToggle : true,
									// pressed : true,
									reference : 'workStatusButton',
									listeners : {
										toggle : function() {
											me.showHideStatusColumns(false);
										}
									}
								}, {
									xtype : 'button',
									text : 'On Prod',
									reference : 'onProdButton',
									enableToggle : true,
									listeners : {
										toggle : function() {
											me.showHideOnProdColumns(false);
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
											me.showHideWorkZoneColumns(false);
										}
									}
								}, {
									xtype : 'button',
									text : 'NDB',
									reference : 'ndbButton',
									enableToggle : true,
									listeners : {
										toggle : function() {
											me.showHideNDBColumns(false);
										}
									}
								}, {
									xtype : 'button',
									text : 'Grace',
									reference : 'graceButton',
									tooltip : "Click this button if you would like to indicate 'grace' was called for the first meal or at wrap for any given day.",
									enableToggle : true,
									listeners : {
										toggle : function() {
											me.showHideMeal1GraceColumns(false);
										}
									}
								}, {
									xtype : 'button',
									text : 'Walking',
									reference : 'walkingButton',
									tooltip : 'Click this button to indicate when a walking meal was provided to an employee for any given day.',
									enableToggle : true,
									listeners : {
										toggle : function() {
											me.showHideMeal1WalkingColumn(false);
										}
									}
								}]);

							}

							if (Helper.isInternalUser() || Helper.getClientType() != "COMMERCIAL") {
								if (Helper.getCurrentProjectData().isOptionToWaiveMP == 1) {
									me.lookupReference('gridButtons').add({
										xtype : 'button',
										text : 'MP',
										enableToggle : true,
										reference : 'mealPenaltyButton',
										listeners : {
											toggle : function() {
												me.showHideMPColumns(false);
											}
										}
									});
								}

								if (Helper.getClientType() != "COMMERCIAL") {
									me.lookupReference('gridButtons').add({
										xtype : 'button',
										text : 'Travel Times',
										reference : 'travelTimeButton',
										enableToggle : true,
										listeners : {
											toggle : function() {
												me.showHideTravelTimeColumns(false);
											}
										}
									});
								}

								me.lookupReference('gridButtons').add([{
									xtype : 'button',
									text : 'Keys',
									enableToggle : true,
									reference : 'trackingKeysButton',
									listeners : {
										toggle : function() {
											me.showHideTrackingKeysColumns(false);
										}
									}
								}, {
									xtype : 'button',
									text : 'Days',
									reference : 'consecutiveDaysButton',
									enableToggle : true,
									listeners : {
										toggle : function() {
											me.showHideConsecdayColumns(false);
										}
									}
								}]);

								if (Helper.isInternalUser()) {
									me.lookupReference('gridButtons').add({
										xtype : 'button',
										text : 'Make Up',
										reference : 'makeUpButton',
										enableToggle : true,
										listeners : {
											toggle : function() {
												me.showHideMakeUpColumns(false);
											}
										}
									});
								}

								me.lookupReference('gridButtons').add({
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

							if ((Helper.getClientType() == "COMMERCIAL" || Helper.getClientType() == "VENUE") && Helper.isInternalUser()) {
								me.lookupReference('gridButtons').add({
									xtype : 'button',
									text : 'CPJN',
									reference : 'cpjnButton',
									enableToggle : true,
									listeners : {
										toggle : function(btn, pressed) {
											me.showHideClientProdJobNumColumns(btn, pressed, true);
										}
									}
								});
							}

						} else {

							if (Helper.getCurrentClientData().isUseShowMaint == 1) {
								me.lookupReference('gridButtons').add({
									xtype : 'button',
									text : 'Maintenance',
									reference : 'venueMaintenanceButton',
									tooltip : 'Click this button to show/hide Maintenance fields.',
									enableToggle : true,
									listeners : {
										toggle : 'onMaintenanceBtnClick'
									}
								});
							} else {
								me.lookupReference('gridButtons').add({
									xtype : 'button',
									text : 'Keys',
									enableToggle : true,
									reference : 'trackingKeysButton',
									listeners : {
										toggle : function() {
											me.showHideTrackingKeysColumns(false);
										}
									}
								});
							}

							me
									.lookupReference('gridButtons')
									.add(
											[
													{
														xtype : 'button',
														text : 'Truck Loading',
														reference : 'venueLoadingButton',
														enableToggle : true,
														listeners : {
															toggle : function() {
																me.showHideVenueLoadingColumns(false);
															}
														}
													},
													{
														xtype : 'button',
														text : 'Job Title',
														reference : 'jobTitleButton',
														tooltip : "Click this button to change an employee's job title within the same union and/or rate for the day.  To change an employee's job title AND union, open a separate   *Please note two different unions for the same employee cannot be paid on the same",
														enableToggle : true,
														listeners : {
															toggle : function() {
																me.showHideOccupationColumns(false);
															}
														}
													},
													{
														xtype : 'button',
														text : 'Day Split',
														reference : 'daySplitButton',
														enableToggle : true,
														tooltip : "Click this button to split hours between the employee's regular job and temporary position.",
														listeners : {
															toggle : function() {
																me.showHideDaySplitColumns(false);
															}
														}
													},
													{
														xtype : 'button',
														text : "Add'l Work Locs",
														reference : 'addWorkLocationButton',// 'additionalWorkLocationButton',
														enableToggle : true,
														tooltip : "Multiple locations can now be paid on one   Click this button to change the location on any given day for an employee.  If a location is not indicated on a day, the day's location will default from the timecard header.  *Please note the only locations that will be available for selection will be those that have been indicated as locations for the project by the production company administrator of CAPSPay.  If you require an additional location to be added please speak to the company administrator.",
														listeners : {
															toggle : function() {
																me.showHideLocationColumns(false);
															}
														}
													}]);

							me.lookupReference('gridButtons').add({
								xtype : 'button',
								text : 'Ded 2nd Meal',
								reference : 'meal2DeductionButton',
								enableToggle : true,
								tooltip : "Click this button to add 2nd Meal in and out times that are to be DEDUCTED from hours paid.",
								listeners : {
									toggle : function() {
										me.showHideMeal2Columns(false);
									}
								}
							});

							if (Helper.getClientType() == "VENUE") {
								me.lookupReference('meal2DeductionButton').setText("2nd Meal");
							} else {
								me.lookupReference('meal2DeductionButton').setText("Ded 2nd Meal");
							}
							if (Helper.isInternalUser()) {
								me.lookupReference('gridButtons').add({
									xtype : 'button',
									text : 'Days',
									reference : 'consecutiveDaysButton',
									enableToggle : true,
									listeners : {
										toggle : function() {
											me.showHideConsecdayColumns(false);
										}
									}
								});

								if ((Helper.getClientType() == "COMMERCIAL" || Helper.getClientType() == "VENUE") && Helper.isInternalUser()) {
									me.lookupReference('gridButtons').add({
										xtype : 'button',
										text : 'CPJN',
										reference : 'cpjnButton',
										enableToggle : true,
										listeners : {
											toggle : function(btn, pressed) {
												me.showHideClientProdJobNumColumns(btn, pressed, true);
											}
										}
									});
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
							'unionId' : unionId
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

						if (me.lookupReference('unionLocalCombo')) {
							me.lookupReference('unionLocalCombo').reset();
							me.lookupReference('unionLocalComboDspField').reset();
						}
						if (me.lookupReference('jobTitleCombo')) {
							me.lookupReference('jobTitleCombo').reset();
							me.lookupReference('jobTitleComboDspField').reset();
						}
						/*
						 * if (me.lookupReference('hireLocationCombo')) { me.lookupReference('hireLocationCombo').reset(); }
						 */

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
									/*
									 * if (me.crewTimecardData.clientType == "COMMERCIAL") { var workIndex = jobTitleStore.findExact('occupationCode', occupationCode); if (workIndex >= 0) { var selectedRecord = jobTitleStore.getAt(workIndex); var jobTitleCombo = me.lookupReference('jobTitleCombo');
									 * jobTitleCombo.select(selectedRecord); jobTitleCombo.fireEvent('select',jobTitleCombo,selectedRecord); me.lookupReference('jobTitleComboDspField').setValue(me.lookupReference('jobTitleCombo').getRawValue()); } } else { var workIndex =
									 * jobTitleStore.findExact('jobTitle', me.crewTimecardData.jobTitle); if (workIndex >= 0) { var selectedRecord = jobTitleStore.getAt(workIndex); var jobTitleCombo = me.lookupReference('jobTitleCombo'); jobTitleCombo.select(selectedRecord);
									 * jobTitleCombo.fireEvent('select',jobTitleCombo,selectedRecord); me.lookupReference('jobTitleComboDspField').setValue(me.lookupReference('jobTitleCombo').getRawValue()); } }
									 */

								}
							}
						});
					},

					loadJobTitles : function(locationId, unionId) {
						var me = this;
						if (me.lookupReference('jobTitleCombo')) {
							me.lookupReference('jobTitleCombo').reset();
							me.lookupReference('jobTitleComboDspField').reset();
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
					setGridDates : function(dateField, newValue, oldValue) {
						var me = this;
						var isDateSet = true;
						try {
							if (dateField.isValid()) {
								if (me.lookupReference('startofWeekField').getRawValue() != '' && me.lookupReference('startofWeekField').getRawValue().length > 0) {
									/*
									 * var startOfWeek = Ext.util.Format.date(me.lookupReference('startofWeekField').getRawValue(),'m/d/Y'); if (startOfWeek == Ext.util.Format.date(me.crewTimecardData.startOfWeek,'m/d/Y') && startOfWeek ==
									 * Ext.util.Format.date(me.getStore('timecardDayList').getAt(0).get('gridDate'),'m/d/Y')) { return false; }
									 */
									var startOfWeek = Ext.util.Format.date(me.lookupReference('startofWeekField').getRawValue(), 'Y-m-d');
									if (startOfWeek == me.crewTimecardData.startOfWeek && startOfWeek == me.getStore('timecardDayList').getAt(0).get('gridDate')) {
										return false;
									}
									var startDate = Ext.Date.parse(me.lookupReference('startofWeekField').getRawValue(), 'm/d/Y');
									if (me.crewTimecardData.timecardSOW == "SUNPRIOR") {
										// backdate start of week to Sunday prior
										var dow = startDate.getDay();
										if (dow != 0) {
											startDate = Ext.Date.subtract(new Date(me.lookupReference('startofWeekField').getValue()), Ext.Date.DAY, dow);
											me.lookupReference('startofWeekField').setValue(startDate);
										}
									}
									if (newValue != null && oldValue != null && newValue != oldValue) {
										var timecardDayList = me.getStore('timecardDayList');
										for (var j = 0; j < timecardDayList.getCount(); j++ ) {
											var record = timecardDayList.getAt(j);
											// record.set('gridDate', startDate);
											record.set('gridDate', Ext.util.Format.date(startDate, 'Y-m-d'));
											// record.set('gridDayOfWeek', startDate.getDay());
											record.commit();
											startDate = Ext.Date.add(startDate, Ext.Date.DAY, 1);
										}
										me.crewTimecardData.endOfWeek = Ext.Date.add(new Date(me.lookupReference('startofWeekField').getValue()), Ext.Date.DAY, 7);
										me.lookupReference('holidayColumn').hide();
										me.isStartOfWeekChanged = 1;
										/* me.hideHolidayColumn(); */
									} else {
										isDateSet = false;
									}

								}
								return isDateSet;
							} else {
								return false;
							}
						} catch (e) {
							Ext.log.error(me.$className + ': Unhandled Exception: ', e.description || e.message);
							throw e;
						}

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
									// load crew timecard
									me.loadTimecard(crewTimecardDetail, request);
									me.lookupReference('textIdReference').setValue(crewTimecardDetail.textId);
								}
							}
						});
					},

					getCrewTimecardDefaultsSettingBySsn : function(selectedRecord, eorEmployeeSearchWindow) {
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
						} catch (e) {
							Ext.MessageBox.hide();
							Ext.log.error(me.$className + ': Unhandled Exception: ', e.description || e.message);
							throw e;
						}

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
								'ssn' : ssn,
								'eorEmployeeId' : null,
								'timecardHeaderId' : null,
								'timecardType' : Helper.getTimecardType()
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
						// load header detail
						me.loadDependentCombo(crewTimecardData, request);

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

					copyTimes : function(record, dayToCopy) {
						if (record.get('gridDate') != dayToCopy.get('gridDate')) {
							// if (record)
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

					loadHeaderDetail : function(crewTimecardData, request) {
						var me = this;
						try {
							Ext.MessageBox.hide();
							// to clear expense list
							me.expenseList = [];
							// to clear deduction list
							me.tempDeductionList = [];
							me.isStartOfWeekChanged = 0;

							// setting totals
							if (me.showTotalFlag == 1) {
								me.showTotalFlag = 0;
								me.showTotals();
							}
							// load timecard day data
							if (request != 'Refresh') {
								if (me.requestType == 'CopyTimesNewEmployee') {
									var noOfDaysForCopyTimes = Ext.create('Ext.data.Store');
									Ext.apply(noOfDaysForCopyTimes.data, me.lookupReference('crewTimecardGrid').getStore().data);

									/*
									 * noOfDaysForCopyTimes.filterBy(function(record){ if (record.get('timecardDayId') != null && record.get('timecardDayId') != 0) return true; }); var temp = noOfDaysForCopyTimes.data; var temp1 = me.lookupReference('crewTimecardGrid').getStore().data; if
									 * (temp1.length != 7) { me.lookupReference('crewTimecardGrid').getStore().data = temp; noOfDaysForCopyTimes.data = temp1; }
									 */

									for (var i = 0; i < crewTimecardData.timecardDayList.length; i++ ) {
										var record = crewTimecardData.timecardDayList[i];

										var dayCopyTimes = noOfDaysForCopyTimes.findRecord('gridIndex', record.gridIndex);
										if (dayCopyTimes != null) {
											var gridDate = record.gridDate;
											var isContractUnionHoliday = record.isContractUnionHoliday;
											var isHoliday = record.isHoliday;
											dayCopyTimes = dayCopyTimes.copy(null);
											Ext.apply(crewTimecardData.timecardDayList[i], dayCopyTimes.data);
											crewTimecardData.timecardDayList[i].gridDate = gridDate;
											crewTimecardData.timecardDayList[i].isContractUnionHoliday = isContractUnionHoliday;
											crewTimecardData.timecardDayList[i].isHoliday = isHoliday;
											crewTimecardData.timecardDayList[i].timecardDayId = null;
											crewTimecardData.timecardDayList[i].occupationId = null;
											crewTimecardData.timecardDayList[i].contractUnionScheduleOccupationId = null;
											crewTimecardData.timecardDayList[i].locationId = null;
											crewTimecardData.timecardDayList[i].locationCode = null;
											crewTimecardData.timecardDayList[i].occupationCode = null;
											crewTimecardData.timecardDayList[i].jobTitle = null;
											crewTimecardData.timecardDayList[i].projectLocationId = null;
											crewTimecardData.timecardDayList[i].hourlyPayRate = null;
											crewTimecardData.timecardDayList[i].otPremiumBasedOn = '';
											crewTimecardData.timecardDayList[i].unionId = "";
											crewTimecardData.timecardDayList[i].unionLocalId = "";
											crewTimecardData.timecardDayList[i].hourlyScaleRate = null;
											crewTimecardData.timecardDayList[i].scaleRate = null;
											crewTimecardData.timecardDayList[i].payRate = null;
											// crewTimecardData.timecardDayList[i].scaleOTRate = null;
											crewTimecardData.timecardDayList[i].guaranteeHours = null;
											crewTimecardData.timecardDayList[i].hourlyOtRate = null;
											crewTimecardData.timecardDayList[i].cdRuleId = null;
											crewTimecardData.timecardDayList[i].cdRuleName = null;
											crewTimecardData.timecardDayList[i].codRuleId = null;
											crewTimecardData.timecardDayList[i].codRuleName = null;
											crewTimecardData.timecardDayList[i].mpRuleId = null;
											crewTimecardData.timecardDayList[i].mpRuleName = null;
											crewTimecardData.timecardDayList[i].npRuleId = null;
											crewTimecardData.timecardDayList[i].npRuleName = null;
											crewTimecardData.timecardDayList[i].otRuleId = null;
											crewTimecardData.timecardDayList[i].otRuleName = null;

										}
									}
									noOfDaysForCopyTimes = null;
									me.getStore('timecardDayList').loadData(crewTimecardData.timecardDayList);

								} else {
									// set default work status as 'HOL' if holidayColumn is checked
									/*
									 * for(var i = 0 ; i < crewTimecardData.timecardDayList.length; i++) { var record = crewTimecardData.timecardDayList[i]; if (record.timecardDayId == null) { if (record.isContractUnionHoliday == 1 && record.isHoliday == 1) {
									 * crewTimecardData.timecardDayList[i].workStatus = 'HOL'; crewTimecardData.timecardDayList[i].workStatusDescription = 'HOL'; } } }
									 */
									me.getStore('timecardDayList').loadData(crewTimecardData.timecardDayList);
									for (var i = 0; i < me.getStore('timecardDayList').getCount(); i++ ) {
										var record = me.getStore('timecardDayList').getAt(i);
										record.commit();
									}
								}

							} else {
								me.getStore('timecardDayList').loadData(crewTimecardData.timecardDayList);
								var timecardDayStore = me.getStore('timecardDayList');
								for (var i = 0; i < timecardDayStore.getCount(); i++ ) {
									var record = me.getStore('timecardDayList').getAt(i);
									if ((record.get('workStatusDescription') != null && record.get('workStatusDescription') != "")
											|| ((record.get('timeIn') != '' && record.get('timeIn') != null && me.getFloatValue(record.get('timeIn')) > 0) || (record.get('timeOut') != '' && record.get('timeOut') != null && me.getFloatValue(record.get('timeOut')) > 0))) {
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
										if (record.get('payRate') != null && record.get('payRate') > 0 && record.get('payRate') == crewTimecardData.payRate) {
											record.set('payRate', '');
										}

										if (record.get('guaranteeHours') > 0) {
											if (record.get('workZone') != null && record.get('workZone').toUpperCase() != "DISTANT" && crewTimecardData.distantGuaranteeHours != null && crewTimecardData.distantGuaranteeHours > 0) {
												if (record.get('guaranteeHours') == crewTimecardData.distantGuaranteeHours && record.get('guaranteeHours') == crewTimecardData.guaranteeHours) {
													record.set('guaranteeHours', '');
												}

											} else {
												if (record.get('guaranteeHours') == crewTimecardData.guaranteeHours) {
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
							// setting totals
							/*
							 * if (me.showTotalFlag == 1) { me.showTotalFlag = 0; me.showTotals(); }
							 */
							// setting timecard type
							me.timecardType = crewTimecardData.timecardType;
							me.prevTimecardType = crewTimecardData.prevTimecardType;
							// end of timecard type
							var timecardHeaderRecord = Ext.create('Ext.data.Model');
							Ext.apply(timecardHeaderRecord.data, crewTimecardData);
							var externalSsn = null;
							if (me.isExternalUser == 1) {
								externalSsn = me.lookupReference('ssnField').getValue();
							}
							// load header detail
							me.lookupReference('timecardHeaderPanel').loadRecord(timecardHeaderRecord);
							if (me.isExternalUser == 1) {
								me.lookupReference('ssnField').setValue(externalSsn);
								me.lookupReference('lastNameTextField').focus();
							} else {
								me.lookupReference('lastNameField').show();
								me.lookupReference('lastNameTextField').hide();
								me.lookupReference('firstNameField').show();
								me.lookupReference('firstNameTextField').hide();
							}
							if (Helper.getClientType() == "COMMERCIAL") {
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
								}
							}
							// check for workLocation exist or not
							if (crewTimecardData.locationId != null && crewTimecardData.locationId != "") {
								var workLocationStore = me.getStore('workLocationComboList');
								var workLocationRecord = workLocationStore.findRecord('projectLocationId', crewTimecardData.projectLocationId);
								if (workLocationRecord == null) {
									// if (workLocationStore.getCount() == 1) {
									if (workLocationStore.getCount() > 0) {
										var selectedRecord = workLocationStore.getAt(0);
										var workLocationCombo = me.lookupReference('workLocationCombo');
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
								me.lookupReference('ssnField').setValue(timecardHeaderRecord.get('ssn'));
							}
							if (timecardHeaderRecord.get('timecardSOW') == "SUNONLY") {
								me.lookupReference('startofWeekField').setDisabledDays([1, 2, 3, 4, 5, 6]);
								// me.lookupReference('startofWeekField').setDisabledDaysText("The work-week must start on a Sunday");
							} else {
								if (timecardHeaderRecord.get('timecardSOW') == "SUNPRIOR") {
									me.lookupReference('startofWeekField').setDisabledDays([]);
									// me.lookupReference('startofWeekField').setDisabledDaysText("The work-week will start on the Sunday prior to the day you choose");
								} else {
									me.lookupReference('startofWeekField').setDisabledDays([]);
									// me.lookupReference('startofWeekField').setDisabledDaysText("The work-week may start on any day");
								}
							}

							if (Helper.isAccrualPayoutBatch(timecardHeaderRecord.get('batchType')) || !me.isOpen()) {
								me.isEditable = false;
							} else {
								me.isEditable = true;
							}

							if (me.isOpen()) {
								if (!Helper.isAccrualPayoutBatch(timecardHeaderRecord.get('batchType'))) {
									me.lookupReference('computeAndSaveButton').enable();
								}
								me.lookupReference('overrideButton').enable();
								if (timecardHeaderRecord.get('timecardHeaderId') > 0) {
									me.lookupReference('printButton').enable();
									me.lookupReference('refreshButton').enable();

									me.lookupReference('duplicateEmployeeToFollowingWeekButton').enable();
									me.lookupReference('inputNextTimecardButton').enable();
									me.lookupReference('duplicateEmployeeAndTimesToFollowingWeek').enable();
									me.lookupReference('retainTimesForNextTimecardButton').enable();
									if (timecardHeaderRecord.get('clientType') != "COMMERCIAL") {
										me.lookupReference('saveOnlyButton').enable();
									}
								} else {
									me.lookupReference('printButton').disable();
									me.lookupReference('refreshButton').disable();
									me.lookupReference('duplicateEmployeeToFollowingWeekButton').disable();
									me.lookupReference('inputNextTimecardButton').enable();
									me.lookupReference('duplicateEmployeeAndTimesToFollowingWeek').disable();
									me.lookupReference('retainTimesForNextTimecardButton').disable();
									if (timecardHeaderRecord.get('clientType') != "COMMERCIAL") {
										me.lookupReference('saveOnlyButton').disable();
									}
								}

							} else {
								// Don't allow any changes if Batch not in "Open" Status
								me.lookupReference('refreshButton').disable();
								me.lookupReference('duplicateEmployeeToFollowingWeekButton').disable();
								me.lookupReference('inputNextTimecardButton').disable();
								me.lookupReference('duplicateEmployeeAndTimesToFollowingWeek').disable();
								me.lookupReference('retainTimesForNextTimecardButton').disable();
								if (timecardHeaderRecord.get('clientType') != "COMMERCIAL") {
									me.lookupReference('saveOnlyButton').disable();
								}
								me.lookupReference('computeAndSaveButton').disable();
								me.lookupReference('overrideButton').disable();
								me.lookupReference('recalculateFringeButton').disable();

							}
							if (timecardHeaderRecord.get('ssn') != null && (timecardHeaderRecord.get('ssn').length >= 9 || timecardHeaderRecord.get('timecardHeaderId') > 0)) {
								// set project info
								var headerProjectCombo = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
								me.lookupReference('projectInfoLbl').setValue("Project: " + headerProjectCombo.getRawValue() + "  Batch: " + timecardHeaderRecord.get('batchId'));
								if (timecardHeaderRecord.get('userId') == null) {
									me.lookupReference('computedByInfoLbl').setValue("");
								} else {
									me.lookupReference('computedByInfoLbl').setValue("Last Computed By: " + timecardHeaderRecord.get('userId') + " On  : " + timecardHeaderRecord.get('updateDatetime'));
								}
							}

							// show/hide holidaycolumns
							me.showHideHolidayCols(timecardHeaderRecord);
							if (timecardHeaderRecord.get('clientType') == "VENUE") {
								me.lookupReference('startofWeekField').hide();
								me.lookupReference('startofWeekField').setReadOnly(true);// .hide();
								me.lookupReference('startofWeekDspField').show();
								me.lookupReference('startofWeekDspField').setValue(me.lookupReference('startofWeekField').getRawValue());
								/* me.lookupReference('workLocationCombo').show(); */
								me.lookupReference('workLocationCombo').hide();
								me.lookupReference('workLocationCombo').setReadOnly(true);// .hide();
								me.lookupReference('workLocationComboDspField').show();
								me.lookupReference('workLocationComboDspField').setValue(me.lookupReference('workLocationCombo').getRawValue());
							} else {
								me.lookupReference('startofWeekField').show();
								me.lookupReference('startofWeekField').setReadOnly(false);// .show();
								me.lookupReference('startofWeekDspField').hide();
								me.lookupReference('workLocationCombo').show();
								me.lookupReference('workLocationCombo').setReadOnly(false);
								me.lookupReference('workLocationComboDspField').hide();
							}

							if (timecardHeaderRecord.get('clientProductionJobNumberId') > 0) {
								me.lookupReference('clientProdJobNumberCombo').setValue(timecardHeaderRecord.get('clientProductionJobNumberId'));
							}

							if (timecardHeaderRecord.get('clientType') == "COMMERCIAL") {
								me.lookupReference('unionLocalCombo').show();
								me.lookupReference('unionLocalCombo').setReadOnly(false);// show();
								if (timecardHeaderRecord.get('unionId') == "DGA") {
									me.lookupReference('hideDriveTimeButton').hide();
								} else {
									if (timecardHeaderRecord.get('isHideDriveTime') > 0) {
										me.lookupReference('hideDriveTimeButton').hide();
									} else {
										me.lookupReference('hideDriveTimeButton').show();
									}
								}
								me.lookupReference('jobTitleCombo').show();
								me.lookupReference('jobTitleCombo').setReadOnly(false);// .show();
							} else {
								/* me.lookupReference('jobTitleCombo').show(); */
								me.lookupReference('jobTitleCombo').hide();
								me.lookupReference('jobTitleCombo').setReadOnly(true);// .hide();
								me.lookupReference('jobTitleComboDspField').show();
								me.lookupReference('jobTitleComboDspField').setValue(me.lookupReference('jobTitleCombo').getRawValue());
								/* me.lookupReference('unionLocalCombo').show(); */
								me.lookupReference('unionLocalCombo').hide();
								me.lookupReference('unionLocalCombo').setReadOnly(true);// show();
								me.lookupReference('unionLocalComboDspField').show();
								me.lookupReference('unionLocalComboDspField').setValue(me.lookupReference('unionLocalCombo').getRawValue());
							}
							/*
							 * if (timecardHeaderRecord.get('unionId') > 0) { me.lookupReference('unionLocalCombo').setValue(timecardHeaderRecord.get('unionId')); } if (timecardHeaderRecord.get('occupationId') > 0) {
							 * me.lookupReference('jobTitleCombo').setValue(timecardHeaderRecord.get('occupationId')); }
							 */

							if (timecardHeaderRecord.get('distantPayRate') != null && timecardHeaderRecord.get('distantPayRate') != 0) {
								me.lookupReference('distantNegotiateRateField').setValue(Ext.util.Format.number(timecardHeaderRecord.get('distantPayRate'), '0.0000'));
							} else {
								me.lookupReference('distantNegotiateRateField').setValue("");
							}
							if (timecardHeaderRecord.get('distantGuaranteeHours') != null && timecardHeaderRecord.get('distantGuaranteeHours') != 0) {
								me.lookupReference('distantGuaranteeHoursField').setValue(Ext.util.Format.number(timecardHeaderRecord.get('distantGuaranteeHours'), '0.00'));
							} else {
								me.lookupReference('distantGuaranteeHoursField').setValue("");
							}
							if (timecardHeaderRecord.get('distantHourlyPayRate') != null && timecardHeaderRecord.get('distantHourlyPayRate') != 0) {
								me.lookupReference('distantHourlyRateField').setValue(Ext.util.Format.number(timecardHeaderRecord.get('distantHourlyPayRate'), '0.00'));
							} else {
								me.lookupReference('distantHourlyRateField').setValue("");
							}
							if (timecardHeaderRecord.get('distantGuaranteeDays') != null && timecardHeaderRecord.get('distantGuaranteeDays') != 0) {
								me.lookupReference('distantGuaranteeDaysField').setValue(timecardHeaderRecord.get('distantGuaranteeDays'));
							} else {
								me.lookupReference('distantGuaranteeDaysField').setValue("");
							}
							if (timecardHeaderRecord.get('distantHourlyOtRate') != null && timecardHeaderRecord.get('distantHourlyOtRate') != 0) {
								me.lookupReference('distantScaleOtRateField').setValue(Ext.util.Format.number(timecardHeaderRecord.get('distantHourlyOtRate'), '0.00'));
							} else {
								me.lookupReference('distantScaleOtRateField').setValue("");
							}

							me.lookupReference('negotiatedRateField').setValue(timecardHeaderRecord.get('negotiationRate'));
							me.lookupReference('hourlyRateField').setValue(timecardHeaderRecord.get('hourlyPayRate'));

							// hide or show isCfwtExempt
							if (timecardHeaderRecord.get('isCfwtExempt') == 1) {
								me.lookupReference('isCwftExemptCheckBox').show();
								me.lookupReference('isCwftExemptCheckBox').setValue(timecardHeaderRecord.get('isCfwtExempt') == 1 ? 1 : 0);
							} else {
								if (timecardHeaderRecord.get('isCfwtExemptForBatch') == 1) {
									me.lookupReference('isCwftExemptCheckBox').show();
									me.lookupReference('isCwftExemptCheckBox').setValue(timecardHeaderRecord.get('isCfwtExempt') == 1 ? 1 : 0);
								} else {
									me.lookupReference('isCwftExemptCheckBox').hide();
									me.lookupReference('isCwftExemptCheckBox').setValue(0);
								}
							}
							// hide or show sick time accrual
							if (timecardHeaderRecord.get('isSickTimeAccrual') == 1) {
								me.lookupReference('sickTimeAccrualCheckBox').setHidden(Permission.getIsMasterAdmin() ? false : true);// .show();
								me.lookupReference('sickTimeAccrualCheckBox').setValue(timecardHeaderRecord.get('isSickTimeAccrual') == 1 ? 1 : 0);
							} else {
								if (timecardHeaderRecord.get('isSickTimeAccrualForProject') == 1) {
									me.lookupReference('sickTimeAccrualCheckBox').setHidden(Permission.getIsMasterAdmin() ? false : true);
									me.lookupReference('sickTimeAccrualCheckBox').setValue(timecardHeaderRecord.get('isSickTimeAccrual') == 1 ? 1 : 0);
								} else {
									me.lookupReference('sickTimeAccrualCheckBox').hide();
									me.lookupReference('sickTimeAccrualCheckBox').setValue(0);
								}
							}
							/*
							 * if (me.getFloatValue(timecardHeaderRecord.get('guaranteeHours')) > 0 && me.getFloatValue(timecardHeaderRecord.get('guaranteeHours')) <= 24) { me.lookupReference('guaranteedHoursField').setValue(timecardHeaderRecord.get('guaranteeHours')); } else { if
							 * (timecardHeaderRecord.get('guaranteeHours') > 0 && timecardHeaderRecord.get('guaranteeHours') > 24) { me.lookupReference('guaranteedHoursField').setValue(timecardHeaderRecord.get('guaranteeHours')); } }
							 */

							// if unlockCommercialOccPayRates based on client ischecked then negotiatedRate, rate unit, guaranteed hours field are ready only
							if (Helper.getCurrentClientData().unlockCommercialOccPayRates == 0) {
								me.lookupReference('negotiatedRateField').setReadOnly(true);
								me.lookupReference('rateUnitCombo').setReadOnly(true);
								me.lookupReference('guaranteedHoursField').setReadOnly(true);

								// showing Display field for neg rate
								/* me.lookupReference('negotiatedRateField').show(); */
								me.lookupReference('negotiatedRateField').hide();
								me.lookupReference('negotiatedRateDspField').show();
								me.lookupReference('negotiatedRateDspField').setValue(me.lookupReference('negotiatedRateField').getValue());
								// showing Display field for rate unit
								/* me.lookupReference('rateUnitCombo').show(); */
								me.lookupReference('rateUnitCombo').hide();
								me.lookupReference('rateUnitComboDspField').show();
								me.lookupReference('rateUnitComboDspField').setValue(me.lookupReference('rateUnitCombo').getRawValue());
								// showing Display field for gty hours
								/* me.lookupReference('guaranteedHoursField').show(); */
								me.lookupReference('guaranteedHoursField').hide();
								me.lookupReference('guaranteedHoursDspField').show();
								me.lookupReference('guaranteedHoursDspField').setValue(me.lookupReference('guaranteedHoursField').getValue());
							}
							if (timecardHeaderRecord.get('clientType') == "COMMERCIAL") {
								// load pay line info for commercials
								me.setPayLineInfoForCommercial(timecardHeaderRecord);
							} else {
								me.lookupReference('negotiatedRateField').setValue(timecardHeaderRecord.get('negotiationRate'));
								if (timecardHeaderRecord.get('rateUnit') == "W") {
									me.lookupReference('rateUnitCombo').setValue(timecardHeaderRecord.get('rateUnit'));
									me.lookupReference('hourlyRateField').show();
									me.lookupReference('hourlyRateField').enable();
								} else {
									if (timecardHeaderRecord.get('rateUnit') == "D") {
										me.lookupReference('rateUnitCombo').setValue(timecardHeaderRecord.get('rateUnit'));
										me.lookupReference('rateUnitCombo').show();
										me.lookupReference('rateUnitCombo').setReadOnly(true);
									} else {
										me.lookupReference('rateUnitCombo').setValue(timecardHeaderRecord.get('rateUnit'));
										me.lookupReference('rateUnitCombo').show();
										me.lookupReference('rateUnitCombo').setReadOnly(true);
									}
								}
								me.lookupReference('guaranteedHoursField').setValue(timecardHeaderRecord.get('guaranteeHours'));
								me.lookupReference('hourlyRateField').setValue(timecardHeaderRecord.get('hourlyPayRate'));
								me.lookupReference('guaranteedDaysField').setValue(timecardHeaderRecord.get('guaranteeDays'));
								// showing Display field for neg rate
								/* me.lookupReference('negotiatedRateField').show(); */
								me.lookupReference('negotiatedRateField').hide();
								me.lookupReference('negotiatedRateField').setReadOnly(true);// .hide();
								me.lookupReference('negotiatedRateDspField').show();
								me.lookupReference('negotiatedRateDspField').setValue(me.lookupReference('negotiatedRateField').getValue());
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
								// me.lookupReference('hourlyRateField').disable();
								// me.lookupReference('guaranteedDaysField').disable();
								// me.lookupReference('scaleOTRateField').show();
								me.lookupReference('scaleOTRateField').hide();
								me.lookupReference('scaleOTRateField').setReadOnly(true);
								me.lookupReference('scaleOTRateDspField').hide();
								me.lookupReference('scaleOTRateDspField').setValue(me.lookupReference('scaleOTRateField').getValue());
								if (timecardHeaderRecord.get('isHideGuaranteedHours') == 1) {
									me.lookupReference('guaranteedHoursField').hide();
									me.lookupReference('guaranteedHoursDspField').hide();
									me.lookupReference('hourlyRateField').hide();
									me.lookupReference('guaranteedDaysField').hide();
									me.lookupReference('scaleOTRateField').hide();
									me.lookupReference('scaleOTRateDspField').hide();
									// distant field
									me.lookupReference('distantHourlyRateField').hide();
									me.lookupReference('distantGuaranteeDaysField').hide();
									me.lookupReference('distantGuaranteeHoursField').hide();
									me.lookupReference('distantScaleOtRateField').hide();
									// me.lookupReference('distantHourlyRateField').hide();

								} else {
									if (timecardHeaderRecord.get('rateUnit') == "W") {
										/* me.lookupReference('guaranteedHoursField').show(); */
										me.lookupReference('guaranteedHoursField').hide();
										me.lookupReference('guaranteedHoursField').setReadOnly(true);// .hide();
										me.lookupReference('guaranteedHoursDspField').show();
										me.lookupReference('guaranteedHoursDspField').setValue(me.lookupReference('guaranteedHoursField').getValue());
										/* me.lookupReference('guaranteedDaysField').show(); */
										me.lookupReference('guaranteedDaysField').hide();
										me.lookupReference('guaranteedDaysField').setReadOnly(true);// .hide();
										me.lookupReference('guaranteedDaysDspField').show();
										me.lookupReference('guaranteedDaysDspField').setValue(me.lookupReference('guaranteedDaysField').getValue());
										me.lookupReference('distantGuaranteeDaysField').show();
										me.lookupReference('distantGuaranteeHoursField').show();
									} else {
										me.lookupReference('guaranteedHoursField').hide();
										// me.lookupReference('guaranteedHoursDspField').hide();
										me.lookupReference('guaranteedDaysField').hide();
										me.lookupReference('distantGuaranteeDaysField').hide();
										me.lookupReference('distantGuaranteeHoursField').hide();
									}

									if (timecardHeaderRecord.get('rateUnit') != "H" && timecardHeaderRecord.get('distantHourlyPayRate') != null && timecardHeaderRecord.get('distantHourlyPayRate') > 0) {
										me.lookupReference('distantHourlyRateField').show();
										/* me.lookupReference('hourlyRateField').show(); */
										me.lookupReference('hourlyRateField').hide();
										me.lookupReference('hourlyRateField').setReadOnly(true);// .hide();
										me.lookupReference('hourlyRateDspField').show();
										me.lookupReference('hourlyRateDspField').setValue(me.lookupReference('hourlyRateField').getValue());
									} else {
										me.lookupReference('distantHourlyRateField').hide();
										me.lookupReference('hourlyRateField').hide();
									}
									// me.lookupReference('hourlyRateField').hide();
									// me.lookupReference('guaranteedHoursField').hide();
									// me.lookupReference('guaranteedDaysField').hide();
								}
								me.hideOtPrem();
							}

							me.lookupReference('guaranteedHoursField').setValue(timecardHeaderRecord.get('guaranteeHours'));
							me.lookupReference('guaranteedDaysField').setValue(timecardHeaderRecord.get('guaranteeDays'));
							var noofdays = 0;
							for (var i = 0; i < crewTimecardData.timecardDayList.length; i++ ) {
								if (crewTimecardData.timecardDayList[i].timecardDayId != 0) {
									noofdays = noofdays + 1;
								}
							}
							if (timecardHeaderRecord.get('timecardType') == "CREW2" && timecardHeaderRecord.get('rateUnit') == "W") {
								if (timecardHeaderRecord.get('guaranteeDays') > noofdays) {
									me.lookupReference('allowPartialWorkWeekCheckBox').show();
									me.lookupReference('allowPartialWorkWeekCheckBox').setValue(timecardHeaderRecord.get('isAllowPartialWorkWeek'));
								} else {
									me.lookupReference('allowPartialWorkWeekCheckBox').hide();
									me.lookupReference('allowPartialWorkWeekCheckBox').setValue(false);
								}
							} else if (me.lookupReference('jobTitleCombo').getSelectedRecord() != null) {
								if ((me.lookupReference('jobTitleCombo').getSelectedRecord().get('isExemptIndicator') == 1) && timecardHeaderRecord.get('rateUnit') == "W") {
									if (timecardHeaderRecord.get('guaranteeDays') > noofdays) {
										me.lookupReference('allowPartialWorkWeekCheckBox').show();
										me.lookupReference('allowPartialWorkWeekCheckBox').setValue(true);
										// me.lookupReference('allowPartialWorkWeekCheckBox').setValue(timecardHeaderRecord.get('isAllowPartialWorkWeek'));
									} else {
										me.lookupReference('allowPartialWorkWeekCheckBox').hide();
										me.lookupReference('allowPartialWorkWeekCheckBox').setValue(false);
									}
								} else {
									me.lookupReference('allowPartialWorkWeekCheckBox').hide();
									me.lookupReference('allowPartialWorkWeekCheckBox').setValue(false);
								}
							} else {
								me.lookupReference('allowPartialWorkWeekCheckBox').hide();
								me.lookupReference('allowPartialWorkWeekCheckBox').setValue(false);
							}
							if (timecardHeaderRecord.get('isScaleOT') == 1) {
								if (timecardHeaderRecord.get('clientType') == "COMMERCIAL") {
									me.lookupReference('scaleOTRateField').show();
									me.lookupReference('scaleOTRateField').setValue(timecardHeaderRecord.get('hourlyOTRate'));
								} else {
									me.lookupReference('scaleOTRateField').setValue(timecardHeaderRecord.get('hourlyOTRate'));
									// me.lookupReference('scaleOTRateField').show();
									// me.lookupReference('scaleOTRateField').hide();
									me.lookupReference('scaleOTRateField').setReadOnly(true);
									// me.lookupReference('scaleOTRateDspField').hide();
									me.lookupReference('scaleOTRateDspField').setValue(timecardHeaderRecord.get('hourlyOTRate'));
									me.lookupReference('distantScaleOtRateField').show();
									me.lookupReference('distantScaleOtRateField').setValue(timecardHeaderRecord.get('distantHourlyOtRate'));
								}
								me.lookupReference('payPremiumOTCheckBox').hide();
								me.lookupReference('payPremiumOTCheckBox').setValue(false);

							} else {
								me.lookupReference('scaleOTRateField').hide();
								me.lookupReference('distantScaleOtRateField').hide();
							}
							// if current Batch - Ignore Ot Premium is checked
							if (timecardHeaderRecord.get('isForcePremOtBased10') == 1) {
								me.lookupReference('payPremiumOTCheckBox').setValue(true);
							} else if (timecardHeaderRecord.get('isAllowPremiumOT') == 1 && Helper.getCurrentBatchData().isIgnorePremiumOT != 1) {
								me.lookupReference('payPremiumOTCheckBox').show();
								// me.lookupReference('payPremiumOTCheckBox').setValue(false);
							} else if (timecardHeaderRecord.get('isAllowPremiumOT') == 1 && Helper.getCurrentBatchData().isIgnorePremiumOT == 1) {
								me.lookupReference('payPremiumOTCheckBox').hide();
								me.lookupReference('payPremiumOTCheckBox').setValue(false);
							} else if (timecardHeaderRecord.get('isAllowPremiumOT') != 1) {
								me.lookupReference('payPremiumOTCheckBox').hide();
								me.lookupReference('payPremiumOTCheckBox').setValue(false);
							}

							me.lookupReference('taxFrequencyCombo').setValue(timecardHeaderRecord.get('taxFrequency'));

							if (timecardHeaderRecord.get('clientType') != "COMMERCIAL" || timecardHeaderRecord.get('hireLocationId') == null || timecardHeaderRecord.get('isRequiredHireLocation') == 1) {
								me.lookupReference('hireLocationCombo').hide();
							} else {
								if (timecardHeaderRecord.get('hireLocationId') != 0 && timecardHeaderRecord.get('isRequiredHireLocation') == 0) {
									me.lookupReference('hireLocationCombo').show();
								} else {
									me.lookupReference('hireLocationCombo').hide();
								}

							}
							if (timecardHeaderRecord.get('hireLocationId') > 0) {
								me.lookupReference('hireLocationCombo').setValue(timecardHeaderRecord.get('hireLocationId'));
							}
							// setting tracking key fields for non commercial and venue card
							me.setTrackingKeysFields(timecardHeaderRecord);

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
							me.lookupReference('flaggedCheckBox').setValue(timecardHeaderRecord.get('isFlagged'));
							me.lookupReference('notesField').setValue(timecardHeaderRecord.get('notes'));
							me.checkAndSetRateUnits();
							if (timecardHeaderRecord.get('rateUnit') == "W") {
								me.lookupReference('jobTitleButton').hide();
							} else {
								me.lookupReference('jobTitleButton').show();
							}

							if (timecardHeaderRecord.get('clientType') == "VENUE") {
								if (timecardHeaderRecord.get('isVenueMaintCostcodeTime') == 1) {
									me.lookupReference('venueMaintenanceButton').setText(timecardHeaderRecord.get('venueMaintCostcodeValue'));
									me.lookupReference('venueHighMaintenanceColumn').setText("High " + timecardHeaderRecord.get('venueMaintCostcodeValue') + " Hours");
									me.lookupReference('venueConstructMaintenanceColumn').setText("Construction " + timecardHeaderRecord.get('venueMaintCostcodeValue'));
									me.lookupReference('venueRiggingMaintenanceColumn').setText("Rigging " + timecardHeaderRecord.get('venueMaintCostcodeValue'));
									me.lookupReference('venueBaseMaintenance100Column').setText("Base " + timecardHeaderRecord.get('venueMaintCostcodeValue') + "1X Hours");
									me.lookupReference('venueBaseMaintenance150Column').setText("Base " + timecardHeaderRecord.get('venueMaintCostcodeValue') + "1.5X Hours");
									me.lookupReference('venueBaseMaintenance200Column').setText("Base " + timecardHeaderRecord.get('venueMaintCostcodeValue') + "2X Hours");
									if (Helper.getCurrentClientData().isUseShowMaint == 1) {
										me.lookupReference('venueMaintenanceButton').show();
									}

								} else {
									if (Helper.getCurrentClientData().isUseShowMaint == 1) {
										me.lookupReference('venueMaintenanceButton').hide();
									}
								}

								if (timecardHeaderRecord.get('isVenueLoadingTime') == 1) {
									me.lookupReference('venueLoadingButton').show();

								} else {
									me.lookupReference('venueLoadingButton').hide();
								}

								if (timecardHeaderRecord.get('isVenueJobTitleDaySplit') == 1) {
									me.lookupReference('daySplitButton').show();
								} else {
									me.lookupReference('daySplitButton').hide();
								}

							}
							// check halfday allowed or not
							if (!Helper.isVenue(Helper.getClientType(), Helper.getTimecardType())) {
								if (timecardHeaderRecord.get('isHalfDayAllowed') == 1) {
									me.lookupReference('halfdayButton').show();
								} else {
									me.lookupReference('halfdayButton').hide();
								}
							}

							if (request != "Refresh") {
								// kamal add code here to hide/show the Grid buttons/columns
								if (Helper.getTimecardType() != null && (Helper.getTimecardType() == "7DSAG" || Helper.getTimecardType() == "CREW2")) {
									me.lookupReference('hideDriveTimeButton').hide();

									if (Helper.getTimecardType() == "7DSAG") {
										me.lookupReference('sagCheckBoxButton').hide();
										if (timecardHeaderRecord.get('isMakeupFound') == 1) {
											me.showHideMakeUpColumns(true);
										}
									} else {
										me.lookupReference('sagCheckBoxButton').hide();
										me.lookupReference('makeUpButton').hide();
									}

									// If Option To Waive MP is set on, then un-hide columns
									if (timecardHeaderRecord.get('isOptionToWaiveMp') == 1) {
										if (me.lookupReference('mealPenaltyButton'))
											me.lookupReference('mealPenaltyButton').show();
									} else {
										if (me.lookupReference('mealPenaltyButton'))
											me.lookupReference('mealPenaltyButton').hide();
									}
									if (timecardHeaderRecord.get('isWaiveMPFound') == 1) {
										me.showHideMPColumns(true);
									}

									if (Helper.getTimecardType() != "CREW2") {
										me.showHideSAGColumns(false);
									}
									if (timecardHeaderRecord.get('isTravelTimesFound') == 1) {
										me.showHideTravelTimeColumns(true);
									} else {
										me.showHideTravelTimeColumns(false);
									}

									if (timecardHeaderRecord.get('sumToTotal') != "W") {
										// me.lookupReference('trackingKeysButton').enable();
										me.lookupReference('trackingKeysButton').show();
									} else {
										// me.lookupReference('trackingKeysButton').disable();
										me.lookupReference('trackingKeysButton').hide();
									}

								} else {

									me.hideSagColumns();
									if (timecardHeaderRecord.get('isTravelTimesFound') == 1) {
										me.showHideTravelTimeColumns(true);
									}
									if (Helper.getTimecardType() == null || Helper.getTimecardType() == "CREW" || Helper.getTimecardType() == "C") {
										// This is the Commercial single column Travel in hours (not a time)
										// If any Travel found in Grid, then un-hide columns
										if (timecardHeaderRecord.get('unionId') != null && timecardHeaderRecord.get('unionId').indexOf('DGA') >= 0) {
											if (me.lookupReference('hideDriveTimeButton')) {
												me.lookupReference('hideDriveTimeButton').hide();
											}
											timecardHeaderRecord.set('isTravelHoursFound', 0);
										} else {
											if (timecardHeaderRecord.get('isHideDriveTime') == 1) {
												if (me.lookupReference('hideDriveTimeButton')) {
													me.lookupReference('hideDriveTimeButton').hide();
												}
												timecardHeaderRecord.set('isTravelHoursFound', 0);
											} else {
												if (me.lookupReference('hideDriveTimeButton'))
													me.lookupReference('hideDriveTimeButton').show();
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
										if (timecardHeaderRecord.get('isUnpaidTravelHoursFound') == 1) {
											if (me.lookupReference('unPaidTravelHoursFromColumn').isHidden() || me.lookupReference('unPaidTravelHoursToColumn').isHidden()) {
												me.showHideUnpaidTravelColumns(true);
												// me.showHideUnpaidTravelColumns(null, false);
											}
										} else {
											if (!me.lookupReference('unPaidTravelHoursFromColumn').isHidden() || !me.lookupReference('unPaidTravelHoursToColumn').isHidden()) {
												me.showHideUnpaidTravelColumns(false);
												// me.showHideUnpaidTravelColumns(null, true);
											}
										}
										if (timecardHeaderRecord.get('isSetDismissalFound') == 1) {
											if (me.lookupReference('setDismissalColumn').isHidden()) {
												me.lookupReference('setDismissalColumn').setHidden(false);
											}
										} else {
											if (!me.lookupReference('setDismissalColumn').isHidden()) {
												me.lookupReference('setDismissalColumn').setHidden(true);
											}
										}
									} else {
										if (me.lookupReference('hideDriveTimeButton'))
											me.lookupReference('hideDriveTimeButton').hide();
										if (me.lookupReference('unpaidTravelButton'))
											me.lookupReference('unpaidTravelButton').hide();
									}
									if (me.lookupReference('trackingKeysButton'))
										me.lookupReference('trackingKeysButton').enable();

									/*
									 * if (!Helper.isVenue(Helper.getClientType(), Helper.getTimecardType())) {
									 * 
									 * me.hideSagColumns(); if (timecardHeaderRecord.get('isTravelTimesFound') == 1) { me.showHideTravelTimeColumns(true); } if (Helper.getTimecardType() == null || Helper.getTimecardType() == "CREW" || Helper.getTimecardType() == "C") { //This is the Commercial
									 * single column Travel in hours (not a time) //If any Travel found in Grid, then un-hide columns if (timecardHeaderRecord.get('unionId') != null && timecardHeaderRecord.get('unionId').indexOf('DGA') >= 0) { me.lookupReference('hideDriveTimeButton').hide();
									 * timecardHeaderRecord.set('isTravelHoursFound', 0); } else { if (timecardHeaderRecord.get('isHideDriveTime') == 1) { me.lookupReference('hideDriveTimeButton').hide(); timecardHeaderRecord.set('isTravelHoursFound', 0); } else {
									 * me.lookupReference('hideDriveTimeButton').show(); //me.showHideTravelColumns(null, false); } }
									 * 
									 * if (timecardHeaderRecord.get('isTravelHoursFound') == 1) { if (me.lookupReference('driveTimeColumn').isHidden()) { //me.showHideTravelColumns(null, false); me.showHideTravelColumns(true); } } else { if (!me.lookupReference('driveTimeColumn').isHidden()) {
									 * //me.showHideTravelColumns(null, true); me.lookupReference('hideDriveTimeButton').toggle(false); //me.lookupReference('hideDriveTimeButton').setPressed(true); } } if (timecardHeaderRecord.get('isUnpaidTravelHoursFound') == 1) { if
									 * (me.lookupReference('unPaidTravelHoursFromColumn').isHidden() || me.lookupReference('unPaidTravelHoursToColumn').isHidden()) { me.showHideUnpaidTravelColumns(true); //me.showHideUnpaidTravelColumns(null, false); } } else { if
									 * (!me.lookupReference('unPaidTravelHoursFromColumn').isHidden() || !me.lookupReference('unPaidTravelHoursToColumn').isHidden()) { me.showHideUnpaidTravelColumns(false); //me.showHideUnpaidTravelColumns(null, true); } } if
									 * (timecardHeaderRecord.get('isSetDismissalFound') == 1) { if (me.lookupReference('setDismissalColumn').isHidden()) { me.lookupReference('setDismissalColumn').setHidden(false); } } else { if (!me.lookupReference('setDismissalColumn').isHidden()) {
									 * me.lookupReference('setDismissalColumn').setHidden(true); } } } else { me.lookupReference('hideDriveTimeButton').hide(); me.lookupReference('unpaidTravelButton').hide(); } } me.lookupReference('trackingKeysButton').enable();
									 */
								}

								/*
								 * //If any Holidays found in Grid, then un-hide columns if (timecardHeaderRecord.get('isHolidayFound') == 1) { if (me.lookupReference('holidayColumn').isHidden()) { me.lookupReference('holidayColumn').setHidden(false); } } else { if
								 * (!me.lookupReference('holidayColumn').isHidden()) { me.lookupReference('holidayColumn').setHidden(true); } }
								 */

								// Never show Work Status for Venues
								if (Helper.isVenue(Helper.getClientType(), Helper.getTimecardType())) {
									if (!me.lookupReference('workStatusColumn').isHidden()) {
										me.showHideStatusColumns(false);
									}
								} else {
									// If any Work Status details found in Grid, then un-hide columns
									if (timecardHeaderRecord.get('isWorkStatusFound') == 1) {
										if (me.lookupReference('workStatusColumn').isHidden()) {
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
								} else {
									/*
									 * if (!me.lookupReference('onProductionColumn').isHidden()) { me.showHideOnProdColumns(null, true); //me.lookupReference('onProdButton').setPressed(true); }
									 */
								}

								// Never show Work Zone for Venues
								if (Helper.isVenue(Helper.getClientType(), Helper.getTimecardType())) {
									if (!me.lookupReference('workZoneColumn').isHidden()) {
										me.showHideWorkZoneColumns(false);
									}
								} else {
									// If any Work Zone (Locale) details found in Grid, then un-hide columns
									if (timecardHeaderRecord.get('isWorkZoneFound') == 1) {
										if (me.lookupReference('workZoneColumn').isHidden()) {
											me.showHideWorkZoneColumns(true);
										}
									}
									/*
									 * else { if (!me.lookupReference('workZoneColumn').isHidden()) { me.lookupReference('workZoneButton').setPressed(true); } }
									 */
								}

								// Never show NDB Details for Venues
								if (Helper.isVenue(Helper.getClientType(), Helper.getTimecardType())) {
									if (!me.lookupReference('ndbColumn').isHidden()) {
										me.showHideNDBColumns(false);
									}
								} else {
									// If any NDB details found in Grid, then un-hide columns
									if (timecardHeaderRecord.get('isNdbFound') == 1) {
										if (me.lookupReference('ndbColumn').isHidden()) {
											me.showHideNDBColumns(true);
										}
									} else {
										if (Helper.getClientType() != "COMMERCIAL" && !me.lookupReference('ndbColumn').isHidden()) {
											me.showHideNDBColumns(false);
										}
									}
								}

								// If any Meal 2 details found in Grid, then un-hide columns
								if (timecardHeaderRecord.get('isMeal2Found') == 1) {
									if (me.lookupReference('meal2TimeOutColumn').isHidden() || me.lookupReference('meal2TimeInColumn').isHidden()) {
										// me.showHideMeal2Columns(null, false);
										me.showHideMeal2Columns(true);
									}
								} else {
									if (!me.lookupReference('meal2TimeOutColumn').isHidden() || !me.lookupReference('meal2TimeInColumn').isHidden()) {
										// me.showHideMeal2Columns(null, true);
										me.showHideMeal2Columns(false);
									}
								}

								// If any Grace Meal details found in Grid, then un-hide columns
								if (timecardHeaderRecord.get('isGraceFound') == 1) {
									if (me.lookupReference('meal1GraceColumn').isHidden() || me.lookupReference('wrapGraceColumn').isHidden()) {
										me.lookupReference('meal1GraceColumn').setHidden(false);
										me.lookupReference('wrapGraceColumn').setHidden(false);
										if (!me.lookupReference('meal2GraceColumn').isHidden()) {
											me.showHideMeal2Columns(false);
											// me.showHideMeal2Columns(null, false);
										}

										// me.lookupReference('meal2DeductionButton').setPressed(false);
									}
								} else {
									if (!me.lookupReference('meal1GraceColumn').isHidden() || !me.lookupReference('wrapGraceColumn').isHidden()) {
										me.lookupReference('meal1GraceColumn').setHidden(true);
										me.lookupReference('wrapGraceColumn').setHidden(true);
										if (!me.lookupReference('meal2GraceColumn').isHidden()) {
											me.showHideMeal2Columns(false);
											// me.showHideMeal2Columns(null, true);
										}

									}
								}

								// check walking meal allow or not
								if (!Helper.isVenue(Helper.getClientType(), Helper.getTimecardType())) {
									if (timecardHeaderRecord.get('isAllowWalkingMeals') == 1) {
										if (me.lookupReference('walkingButton'))
											me.lookupReference('walkingButton').show();

									} else {
										if (me.lookupReference('walkingButton'))
											me.lookupReference('walkingButton').hide();
									}
								}

								// If any Walking Meal details found in Grid, then un-hide columns
								if (timecardHeaderRecord.get('isWalkingFound') == 1) {
									if (Helper.getClientType() == "COMMERCIAL") {
										if (me.lookupReference('meal2WalkingColumn').isHidden()) {
											me.lookupReference('meal2WalkingColumn').setHidden(false);
										}
									} else {
										if (me.lookupReference('walkingMeal1Column').isHidden()) {
											me.showHideMeal1WalkingColumn(true);
											if (!me.lookupReference('meal2TimeOutColumn').isHidden() || !me.lookupReference('meal2TimeInColumn').isHidden()) {
												me.lookupReference('meal2WalkingColumn').setHidden(true);
											}
										}
									}

								} else {
									if (timecardHeaderRecord.get('isAllowWalkingMeals') != 1 && (!me.lookupReference('walkingMeal1Column').isHidden() || !me.lookupReference('meal2WalkingColumn').isHidden())) {
										me.showHideMeal1WalkingColumn(false);
										if (!me.lookupReference('meal2TimeOutColumn').isHidden() || !me.lookupReference('meal2TimeInColumn').isHidden()) {
											me.lookupReference('meal2WalkingColumn').setHidden(true);
										}
									}
								}

								// If Option To Waive MP is set on, then un-hide columns
								if (timecardHeaderRecord.get('isOptionToWaiveMp') == 1) {
									if (me.lookupReference('waiveMp1Column').isHidden() || me.lookupReference('waiveMp2Column').isHidden()) {
										me.showHideMPColumns(true);

									}
								} else {
									if (timecardHeaderRecord.get('isWaiveMPFound') == 1) {
										if (me.lookupReference('waiveMp1Column').isHidden() || me.lookupReference('waiveMp2Column').isHidden()) {
											me.lookupReference('waiveMp1Column').setHidden(false);
										}
									} else {
										if (!me.lookupReference('waiveMp1Column').isHidden() || !me.lookupReference('waiveMp2Column').isHidden()) {
											me.showHideMPColumns(false);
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
								if (timecardHeaderRecord.get('isForceHoursFound') == 1) {
									if (me.lookupReference('forceHoursColumn').isHidden()) {
										me.lookupReference('forceHoursColumn').setHidden(false);
									}
									if (!me.lookupReference('forceColumn').isHidden()) {
										me.lookupReference('forceColumn').setHidden(true);
									}
								} else {
									if (!me.lookupReference('forceHoursColumn').isHidden()) {
										me.lookupReference('forceHoursColumn').setHidden(true);
									}
									if (timecardHeaderRecord.get('isForceFound') == 1) {
										if (me.lookupReference('forceColumn').isHidden()) {
											me.lookupReference('forceColumn').setHidden(false);
										}
									} else {
										if (!me.lookupReference('forceColumn').isHidden()) {
											me.lookupReference('forceColumn').setHidden(true);
										}
									}
								}

								if (me.lookupReference('trackingKeysButton') && me.lookupReference('trackingKeysButton').isHidden()) {
									// Don't show Tracking Keys in Grid
									me.showHideTrackingKeysColumns(false);
								} else {
									if (timecardHeaderRecord.get('isTrackingKeyFound') == 1) {
										me.showHideTrackingKeysColumns(true);
									} else {

									}
								}
								if (Helper.isVenue(Helper.getClientType(), Helper.getTimecardType())) {
									// Helper.getCurrentClientData().isUseShowMaint
									// add code here to show/hide tracking keys
									if (timecardHeaderRecord.get('isVenueHighTime') == 0) {
										if (!me.lookupReference('venueHighHoursColumn').isHidden()) {
											me.lookupReference('venueHighHoursColumn').setHidden(true);
										}
									}
									if (timecardHeaderRecord.get('isVenueConstructTime') == 0) {
										if (!me.lookupReference('venueConstructHoursColumn').isHidden()) {
											me.lookupReference('venueConstructHoursColumn').setHidden(true);
										}
									}
									if (timecardHeaderRecord.get('isVenueRiggingTime') == 0) {
										if (!me.lookupReference('venueRiggingHoursColumn').isHidden()) {
											me.lookupReference('venueRiggingHoursColumn').setHidden(true);
										}
									}

									if (Helper.getClientType() == "VENUE") {
										if (timecardHeaderRecord.get('isVenueHighTime') == 1) {
											if (me.lookupReference('venueHighHoursColumn').isHidden()) {
												me.lookupReference('venueHighHoursColumn').setHidden(false);
											}
										} else {
											if (!me.lookupReference('venueHighHoursColumn').isHidden()) {
												me.lookupReference('venueHighHoursColumn').setHidden(true);
											}
										}
										if (timecardHeaderRecord.get('isVenueConstructTime') == 1) {
											if (me.lookupReference('venueConstructHoursColumn').isHidden()) {
												me.lookupReference('venueConstructHoursColumn').setHidden(false);
											}
										} else {
											if (!me.lookupReference('venueConstructHoursColumn').isHidden()) {
												me.lookupReference('venueConstructHoursColumn').setHidden(true);
											}
										}
										if (timecardHeaderRecord.get('isVenueRiggingTime') == 1) {
											if (me.lookupReference('venueRiggingHoursColumn').isHidden()) {
												me.lookupReference('venueRiggingHoursColumn').setHidden(false);
											}
										} else {
											if (!me.lookupReference('venueRiggingHoursColumn').isHidden()) {
												me.lookupReference('venueRiggingHoursColumn').setHidden(true);
											}
										}
									}

									if (timecardHeaderRecord.get('isMaintFound') == 1) {
										if (timecardHeaderRecord.get('isVenueHighTime') == 1 && me.lookupReference('venueHighMaintenanceColumn').isHidden()) {
											me.lookupReference('venueHighMaintenanceColumn').setHidden(false);
										}
										if (timecardHeaderRecord.get('isVenueConstructTime') == 1 && me.lookupReference('venueConstructMaintenanceColumn').isHidden()) {
											me.lookupReference('venueConstructMaintenanceColumn').setHidden(false);
										}
										if (timecardHeaderRecord.get('isVenueRiggingTime') == 1 && me.lookupReference('venueRiggingMaintenanceColumn').isHidden()) {
											me.lookupReference('venueRiggingMaintenanceColumn').setHidden(false);
										}
										if (me.lookupReference('venueBaseMaintenance100Column').isHidden() && me.lookupReference('venueBaseMaintenance150Column').isHidden() && me.lookupReference('venueBaseMaintenance200Column').isHidden()) {
											me.showHideVenueMaintCols(null, false);
										}

									} else {
										if (timecardHeaderRecord.get('isVenueHighTime') == 0 && !me.lookupReference('venueHighMaintenanceColumn').isHidden()) {
											me.lookupReference('venueHighMaintenanceColumn').setHidden(true);
										}
										if (timecardHeaderRecord.get('isVenueConstructTime') == 0 && !me.lookupReference('venueConstructMaintenanceColumn').isHidden()) {
											me.lookupReference('venueConstructMaintenanceColumn').setHidden(true);
										}
										if (timecardHeaderRecord.get('isVenueRiggingTime') == 0 && !me.lookupReference('venueRiggingMaintenanceColumn').isHidden()) {
											me.lookupReference('venueRiggingMaintenanceColumn').setHidden(true);
										}
										if (!me.lookupReference('venueBaseMaintenance100Column').isHidden() && !me.lookupReference('venueBaseMaintenance150Column').isHidden() && !me.lookupReference('venueBaseMaintenance200Column').isHidden()) {
											me.showHideVenueMaintCols(null, true);
										}
									}

									// check loading found or not
									if (timecardHeaderRecord.get('isLoadingFound') == 1) {
										if (me.lookupReference('venueLoading100Column').isHidden() && me.lookupReference('venueLoading150Column').isHidden() && me.lookupReference('venueLoading200Column').isHidden()) {
											me.showHideVenueLoadingColumns(true);
											// me.showHideVenueLoadingColumns(null, false);
										}
									} else {
										if (!me.lookupReference('venueLoading100Column').isHidden() && !me.lookupReference('venueLoading150Column').isHidden() && !me.lookupReference('venueLoading200Column').isHidden()) {
											me.showHideVenueLoadingColumns(false);
											// me.showHideVenueLoadingColumns(null, true);
										}
									}

									// check day split found or not
									if (timecardHeaderRecord.get('isDaySplitFound') == 1) {
										if (me.lookupReference('job100Column').isHidden() && me.lookupReference('job150Column').isHidden() && me.lookupReference('job200Column').isHidden()) {

											me.showHideDaySplitColumns(true);
											// me.showHideDaySplitColumns(null, true);
										}
										if (me.lookupReference('scaleRateColumn').isHidden() && me.lookupReference('jobTitleColumn').isHidden() && me.lookupReference('negotiateRateColumn').isHidden() && me.lookupReference('guaranteeHoursColumn').isHidden()) {

											me.showHideOccupationColumns(true);
											// me.showHideOccupationColumns(null, true);
										}

									} else {
										if (!me.lookupReference('job100Column').isHidden() && !me.lookupReference('job150Column').isHidden() && !me.lookupReference('job200Column').isHidden()) {
											me.showHideDaySplitColumns(false);
											// me.showHideDaySplitColumns(null, true);
										}
									}

								}

								// If any Half Days found in Grid, then un-hide columns
								if (timecardHeaderRecord.get('isHalfDayFound') == 1) {
									if (me.lookupReference('halfDayColumn').isHidden()) {
										// me.showHideHalfdayColumns(null, false);
										me.showHideHalfdayColumns(true);
									}

								} else {
									if (timecardHeaderRecord.get('isHalfDayAllowed') == 0 && !me.lookupReference('halfDayColumn').isHidden()) {
										// me.showHideHalfdayColumns(null, true);
										me.showHideHalfdayColumns(false);
									}
								}

								// If any Day overrides, then un-hide columns
								if (timecardHeaderRecord.get('isOverrideConsecutiveDay') == 1 || (timecardHeaderRecord.get('dayOverride') != null && timecardHeaderRecord.get('dayOverride') > 0)) {
									if (me.lookupReference('consecutiveDayNumberColumn').isHidden() && me.lookupReference('consecutiveColumn').isHidden()) {
										me.showHideConsecdayColumns(true);
										// me.showHideConsecdayColumns(null, true);
									}

								} else {
									if (!me.lookupReference('consecutiveDayNumberColumn').isHidden() && !me.lookupReference('consecutiveColumn').isHidden()) {
										me.showHideConsecdayColumns(false);
									}
								}

								// If any Location overrides, then un-hide columns
								if (timecardHeaderRecord.get('isLocationFound') == 1) {
									if (me.lookupReference('workLocationColumn').isHidden()) {
										// me.showHideLocationColumns(null, true);
										me.showHideLocationColumns(true);
									}

								} else {
									if (!me.lookupReference('workLocationColumn').isHidden()) {
										// me.showHideLocationColumns(null, false);
										me.showHideLocationColumns(false);
									}
								}

								// If any Occupation overrides, then un-hide columns
								if (timecardHeaderRecord.get('isOccFound') == 1) {
									if (me.lookupReference('scaleRateColumn').isHidden() && me.lookupReference('jobTitleColumn').isHidden() && me.lookupReference('negotiateRateColumn').isHidden() && me.lookupReference('guaranteeHoursColumn').isHidden()) {
										// me.showHideOccupationColumns(null, true);
										me.showHideOccupationColumns(true);
									}

								} else {
									if (me.lookupReference('scaleRateColumn').isHidden() && !me.lookupReference('jobTitleColumn').isHidden() && !me.lookupReference('negotiateRateColumn').isHidden() && !me.lookupReference('guaranteeHoursColumn').isHidden()) {
										// me.showHideOccupationColumns(null, false);
										me.showHideOccupationColumns(false);
									}
								}

								if (Helper.isCommercialClient()) {
									if (timecardHeaderRecord.get('isHideDriveTime') == 1) {
										me.lookupReference('hideDriveTimeButton').hide();
									} else {
										me.lookupReference('hideDriveTimeButton').show();
									}
								}

								// hide client production job number button/column
								me.showHideClientProdJobNumColumns(me.lookupReference('cpjnButton'), false, false);
								// me.lookupReference('cpjnButton').toggle(false);//.setPressed(false);
								// Enf of Day Grid buttons
							}

							if (Helper.isInternalUser()) {
								if (Helper.getCurrentClientData().isForceNoFringeCalc == 1) {
									me.lookupReference('fringesButton').hide();
									me.lookupReference('recalculateFringeButton').hide();
								} else {
									me.lookupReference('fringesButton').show();
									me.lookupReference('recalculateFringeButton').show();
								}
							} else {
								if (Helper.getClientType() == "COMMERCIAL") {
									me.lookupReference('fringesButton').hide();
								}
								me.lookupReference('recalculateFringeButton').hide();
							}

							// features button
							if (Helper.isInternalUser()) {
								if (timecardHeaderRecord.get('unionId') == "NON") {
									me.lookupReference('sickVacationButton').show();
								} else {
									me.lookupReference('sickVacationButton').hide();
								}
							}
							me.lookupReference('estimatedGrossField').setValue(timecardHeaderRecord.get('estimatedGross') != null ? timecardHeaderRecord.get('estimatedGross') : '0.00');
							me.lookupReference('employeeGrossField').setValue(timecardHeaderRecord.get('totalEmployeeGross') != null ? timecardHeaderRecord.get('totalEmployeeGross') : '0.00');
							if (me.lookupReference('employeeGrossField').getValue() < 0) {
								me.isNegativeTimeCard = true;
								me.lookupReference('computeAndSaveButton').disable();
								me.lookupReference('recalculateFringeButton').disable();
								me.lookupReference('overrideButton').disable();
							}
							if (timecardHeaderRecord.get('estimatedGross') > 0) {
								if ((timecardHeaderRecord.get('estimatedGross') > timecardHeaderRecord.get('totalEmployeeGross')) || (timecardHeaderRecord.get('estimatedGross') < timecardHeaderRecord.get('totalEmployeeGross'))) {
									me.lookupReference('flaggedCheckBox').setValue(true);
									me.lookupReference('flaggedCheckBox').setDisabled(true);
								} else {
									me.lookupReference('flaggedCheckBox').setValue(false);
									me.lookupReference('flaggedCheckBox').setDisabled(true);
								}
							} else {
								me.lookupReference('flaggedCheckBox').setValue(false);
								me.lookupReference('flaggedCheckBox').setDisabled(true);
							}

							Ext.MessageBox.hide();
						} catch (e) {
							Ext.log.error(me.$className + ': Unhandled Exception: ', e.description || e.message);
							throw e;
						}

					},

					hideSagColumns : function() {
						var me = this;
						if (me.lookupReference('makeUpButton'))
							me.lookupReference('makeUpButton').hide();
						if (me.lookupReference('sagCheckBoxButton'))
							me.lookupReference('sagCheckBoxButton').hide();
						/*
						 * if (!Helper.isVenue(Helper.getClientType(), Helper.getTimecardType())) { me.lookupReference('makeUpButton').hide(); me.lookupReference('sagCheckBoxButton').hide(); }
						 */
					},

					showHideSAGColumns : function(isHide) {
						var me = this;
						me.lookupReference('travelFromLeaveColumn').setHidden(isHide);
						me.lookupReference('travelFromArriveColumn').setHidden(isHide);
						if (Helper.getTimecardType() == "CREW2" || Helper.getTimecardType() == "C2") {
							me.lookupReference('sagMakeUpWardFromInColumn').setHidden(true);
							me.lookupReference('sagMakeUpWardFromOutColumn').setHidden(true);
							me.lookupReference('sagMakeUpWardToInColumn').setHidden(true);
							me.lookupReference('sagMakeUpWardToOutColumn').setHidden(true);
						} else {
							me.lookupReference('sagMakeUpWardFromInColumn').setHidden(isHide);
							me.lookupReference('sagMakeUpWardFromOutColumn').setHidden(isHide);
							me.lookupReference('sagMakeUpWardToInColumn').setHidden(isHide);
							me.lookupReference('sagMakeUpWardToOutColumn').setHidden(isHide);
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

							} else {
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
						var me = this;
						var isOpen = false;
						try {
							var headerBatchCombo = Ext.ComponentQuery.query('#headerBatchComboItemId')[0];
							var batchInformation = null;
							if (headerBatchCombo != undefined) {
								batchInformation = headerBatchCombo.getSelectedRecord();
							}
							if ((Permission.isUserAuthorized("PcWorkBatch", null) ? "1" : "0") == "0") {
								return false;
							}
							var status = "";
							var isNegativeAdjustment = false;
							var isEtcBatch = false;
							if (me.crewTimecardData != null) {
								status = batchInformation.get('batchStatus');
								// isNegativeAdjustment = me.hourcardHeaderDetail.isNegativeAdjustment;
								isEtcBatch = batchInformation.get('isEtcBatch') == 1 ? true : false;
							} else {
								status = me.crewTimecardData.batchStatus;
								// If the pay amount for the hourcard gross is negative
								isNegativeAdjustment = me.crewTimecardData.isNegativeAdjustment == 1 ? true : false;
							}

							if ((status != '') && status.length > 0 && (("open".startsWith(status.toLowerCase())) || (!Helper.isClientUser() && ((isEtcBatch == false && status.toLowerCase() == 'submitted') || status.toLowerCase() == 'inreview'))) && (!isNegativeAdjustment)) {
								isOpen = true;
							}
							return isOpen;
						} catch (e) {
							Ext.log.error(me.$className + ': Unhandled Exception: ', e.description || e.message);
							throw e;
						}
						return isOpen;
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
										if (occupation.get('isHideDriveTime') == 1) {
											me.lookupReference('hideDriveTimeButton').hide();
											/*
											 * if (!travelColsHidden) { me.lookupReference('driveTimeColumn').show(); }
											 */
										} else {
											me.lookupReference('hideDriveTimeButton').show();
										}
									}
								}

							}

							me.checkAndSetRateUnits();
							/*
							 * if (me.crewTimecardData.timecardHeaderId < 1) { me.crewTimecardData.isRequiredHireLocation = 1; } else { if (me.crewTimecardData.isRequiredHireLocation != 1) { me.loadHirelocations(me.crewTimecardData.locationId, me.crewTimecardData.unionId); } }
							 */

							// load job titles
							me.loadJobTitles(me.lookupReference('workLocationCombo').getSelectedRecord().get('locationId'), me.lookupReference('unionLocalCombo').getRawValue());
							me.loadGridJobTitles(me.lookupReference('workLocationCombo').getSelectedRecord().get('locationId'), me.lookupReference('unionLocalCombo').getRawValue(), me.lookupReference('projectEmployeeField').getValue());
							// load hirelocation
							me.loadHirelocations(me.lookupReference('workLocationCombo').getSelectedRecord().get('locationId'), me.lookupReference('unionLocalCombo').getRawValue());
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
						} catch (e) {
							Ext.log.error(me.$className + ': Unhandled Exception: ', e.description || e.message);
							throw e;
						}
					},

					checkAndSetRateUnits : function() {
						var me = this;
						try {
							var unionRecord = me.lookupReference('unionLocalCombo').getSelectedRecord();
							if (me.crewTimecardData != null && me.crewTimecardData.clientType == "COMMERCIAL") {
								if (unionRecord != null && unionRecord.get('isNonUnion') == 1) {
									me.lookupReference('halfdayButton').hide();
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
									me.lookupReference('halfdayButton').show();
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
							if (me.crewTimecardData != null && me.crewTimecardData.clientType == "COMMERCIAL" && me.crewTimecardData.isIgnorePremiumOT == 0 && (!Helper.isClientUser() || (Helper.isClientUser() && Helper.getCurrentClientData().ignorePremiumOt == 2))) {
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

							me.lookupReference('negotiatedRateDspField').setValue(me.crewTimecardData.negotiationRate);
							me.lookupReference('rateUnitComboDspField').setValue(me.crewTimecardData.rateUnit);
							me.lookupReference('guaranteedHoursDspField').setValue(me.crewTimecardData.guaranteeHours);
						} else {
							if (me.crewTimecardData.clientType == "COMMERCIAL") {
								me.lookupReference('negotiatedRateField').setValue();
								me.lookupReference('rateUnitCombo').setValue();
								me.lookupReference('guaranteedHoursField').setValue();

								me.lookupReference('negotiatedRateDspField').setValue();
								me.lookupReference('rateUnitComboDspField').setValue();
								me.lookupReference('guaranteedHoursDspField').setValue();
							}
						}

						if (Helper.isCommercialClient()) {
							if (record.get('isHideDriveTime') == 1) {
								me.lookupReference('hideDriveTimeButton').hide();
								/*
								 * if (!travelColsHidden) { me.lookupReference('driveTimeColumn').show(); }
								 */
							} else {
								me.lookupReference('hideDriveTimeButton').show();
							}
						}
					},

					showHideHalfdayColumns : function(showHalfDay) {
						var me = this;
						if (showHalfDay) {
							me.lookupReference('halfDayColumn').setHidden(false);
						} else {
							if (me.lookupReference('halfDayColumn').isHidden()) {
								me.lookupReference('halfDayColumn').setHidden(false);
							} else {
								me.lookupReference('halfDayColumn').setHidden(true);
							}
						}
					},

					showHideMeal2Columns : function(showDed2ndMeal) {
						/*
						 * var me = this; me.lookupReference('meal2TimeOutColumn').setHidden(!pressed); me.lookupReference('meal2TimeInColumn').setHidden(!pressed); if (me.lookupReference('meal1GraceColumn').isHidden() && me.lookupReference('wrapGraceColumn').isHidden()) {
						 * me.lookupReference('meal2GraceColumn').setHidden(true); } else { me.lookupReference('meal2GraceColumn').setHidden(!pressed); } if (me.crewTimecardData.clientType != "COMMERCIAL" ) { if (me.crewTimecardData.isAllowWalkingMeals == 1) {
						 * me.lookupReference('meal2WalkingColumn').setHidden(false); } else { me.lookupReference('meal2WalkingColumn').setHidden(true); } }
						 */

						var me = this;
						if (showDed2ndMeal) {
							me.lookupReference('meal2TimeOutColumn').setHidden(false);
							me.lookupReference('meal2TimeInColumn').setHidden(false);
							if (me.lookupReference('meal1GraceColumn').isHidden() && me.lookupReference('wrapGraceColumn').isHidden()) {
								me.lookupReference('meal2GraceColumn').setHidden(true);
							} else {
								me.lookupReference('meal2GraceColumn').setHidden(false);
							}
						} else {
							if (me.lookupReference('meal2TimeOutColumn').isHidden() || me.lookupReference('meal2TimeInColumn').isHidden()) {
								me.lookupReference('meal2TimeOutColumn').setHidden(false);
								me.lookupReference('meal2TimeInColumn').setHidden(false);
								if (me.lookupReference('meal1GraceColumn').isHidden() && me.lookupReference('wrapGraceColumn').isHidden()) {
									me.lookupReference('meal2GraceColumn').setHidden(true);
								} else {
									me.lookupReference('meal2GraceColumn').setHidden(false);
								}
							} else {
								me.lookupReference('meal2TimeOutColumn').setHidden(true);
								me.lookupReference('meal2TimeInColumn').setHidden(true);
								if (me.lookupReference('meal1GraceColumn').isHidden() && me.lookupReference('wrapGraceColumn').isHidden()) {
									me.lookupReference('meal2GraceColumn').setHidden(true);
								} else {
									me.lookupReference('meal2GraceColumn').setHidden(true);
								}
							}
						}
					},

					showHideTravelColumns : function(showTravel) {
						var me = this;
						if (showTravel) {
							me.lookupReference('driveTimeColumn').setHidden(false);
						} else {
							if (me.lookupReference('driveTimeColumn').isHidden()) {
								me.lookupReference('driveTimeColumn').setHidden(false);
							} else {
								me.lookupReference('driveTimeColumn').setHidden(true);
							}
						}
					},

					showHideUnpaidTravelColumns : function(showUnpaidTravels) {
						var me = this;
						if (showUnpaidTravels) {
							me.lookupReference('unPaidTravelHoursFromColumn').setHidden(false);
							me.lookupReference('unPaidTravelHoursToColumn').setHidden(false);
						} else {
							if (me.lookupReference('unPaidTravelHoursFromColumn').isHidden() || me.lookupReference('unPaidTravelHoursToColumn').isHidden()) {
								me.lookupReference('unPaidTravelHoursFromColumn').setHidden(false);
								me.lookupReference('unPaidTravelHoursToColumn').setHidden(false);
							} else {
								me.lookupReference('unPaidTravelHoursFromColumn').setHidden(true);
								me.lookupReference('unPaidTravelHoursToColumn').setHidden(true);
							}
						}
					},

					showHideOccupationColumns : function(btn, pressed, showOccupation) {
						/*
						 * var me = this; me.lookupReference('scaleRateColumn').hide(); me.lookupReference('jobTitleColumn').setHidden(!pressed); me.lookupReference('negotiateRateColumn').setHidden(!pressed); if (me.crewTimecardData.isScaleOT == 1) { me.lookupReference('scaleOTRateColumn').show(); }
						 * else{ me.lookupReference('scaleOTRateColumn').hide(); } me.lookupReference('guaranteeHoursColumn').setHidden(!pressed); if (me.crewTimecardData.clientType == "VENUE" ) { me.lookupReference('negotiateRateColumn').hide(); me.lookupReference('scaleOTRateColumn').hide();
						 * me.lookupReference('guaranteeHoursColumn').hide(); }
						 */

						var me = this;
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
						} else {
							me.lookupReference('scaleOTRateColumn').hide();
						}
						if (me.crewTimecardData.clientType == "VENUE") {
							me.lookupReference('negotiateRateColumn').hide();
							me.lookupReference('scaleOTRateColumn').hide();
							me.lookupReference('guaranteeHoursColumn').hide();
						}

					},

					showHideLocationColumns : function(showLocation) {
						var me = this;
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
					showHideStatusColumns : function(showStatus) {
						var me = this;
						if (showStatus) {
							me.lookupReference('workStatusColumn').setHidden(false);
						} else {
							if (me.lookupReference('workStatusColumn').isHidden()) {
								me.lookupReference('workStatusColumn').setHidden(false);
							} else {
								me.lookupReference('workStatusColumn').setHidden(true);
							}
						}

					},
					showHideOnProdColumns : function(showProd) {
						var me = this;
						if (showProd) {
							me.lookupReference('onProductionColumn').setHidden(false);
						} else {
							if (me.lookupReference('onProductionColumn').isHidden()) {
								me.lookupReference('onProductionColumn').setHidden(false);
							} else {
								me.lookupReference('onProductionColumn').setHidden(true);
							}
						}
					},
					showHideWorkZoneColumns : function(showWorkZone) {
						var me = this;
						if (showWorkZone) {
							me.lookupReference('workZoneColumn').setHidden(false);
						} else {
							if (me.lookupReference('workZoneColumn').isHidden()) {
								me.lookupReference('workZoneColumn').setHidden(false);
							} else {
								me.lookupReference('workZoneColumn').setHidden(true);
							}
						}
					},
					showHideNDBColumns : function(showNdb) {
						var me = this;
						if (showNdb) {
							me.lookupReference('ndbColumn').setHidden(false);
							if (me.crewTimecardData.clientType != "COMMERCIAL" || Helper.isInternalUser()) {
								me.lookupReference('ndbTimeOutColumn').setHidden(false);
								me.lookupReference('ndbTimeInColumn').setHidden(false);
							}
						} else {
							if (me.lookupReference('ndbColumn').isHidden()) {
								me.lookupReference('ndbColumn').setHidden(false);
								if (me.crewTimecardData.clientType != "COMMERCIAL" || Helper.isInternalUser()) {
									me.lookupReference('ndbTimeOutColumn').setHidden(false);
									me.lookupReference('ndbTimeInColumn').setHidden(false);
								}
							} else {
								me.lookupReference('ndbColumn').setHidden(true);
								if (me.crewTimecardData.clientType != "COMMERCIAL" || Helper.isInternalUser()) {
									me.lookupReference('ndbTimeOutColumn').setHidden(true);
									me.lookupReference('ndbTimeInColumn').setHidden(true);
								}
							}
						}
					},
					showHideMeal1GraceColumns : function(showGrace) {
						var me = this;
						if (showGrace) {
							me.lookupReference('meal1GraceColumn').setHidden(false);
							me.lookupReference('wrapGraceColumn').setHidden(false);
							if (me.lookupReference('meal2TimeOutColumn').isHidden() && me.lookupReference('meal2TimeInColumn').isHidden()) {
								me.lookupReference('meal2GraceColumn').setHidden(true);
							} else {
								me.lookupReference('meal2GraceColumn').setHidden(false);
							}
						} else {
							if (me.lookupReference('meal1GraceColumn').isHidden() || me.lookupReference('wrapGraceColumn').isHidden()) {
								me.lookupReference('meal1GraceColumn').setHidden(false);
								me.lookupReference('wrapGraceColumn').setHidden(false);
								if (me.lookupReference('meal2TimeOutColumn').isHidden() && me.lookupReference('meal2TimeInColumn').isHidden()) {
									me.lookupReference('meal2GraceColumn').setHidden(true);
								} else {
									me.lookupReference('meal2GraceColumn').setHidden(false);
								}
							} else {
								me.lookupReference('meal1GraceColumn').setHidden(true);
								me.lookupReference('wrapGraceColumn').setHidden(true);
								if (me.lookupReference('meal2TimeOutColumn').isHidden() && me.lookupReference('meal2TimeInColumn').isHidden()) {
									me.lookupReference('meal2GraceColumn').setHidden(true);
								} else {
									me.lookupReference('meal2GraceColumn').setHidden(true);
								}
							}
						}

					},
					/*
					 * showHideMeal2GraceColumns : function(btn, pressed) { var me = this; me.lookupReference('meal2GraceColumn').setHidden(!pressed); },
					 */
					showHideMeal1WalkingColumn : function(showMeal1Walking) {
						var me = this;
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

					showHideMPColumns : function(showMp) {
						var me = this;
						if (showMp) {
							me.lookupReference('waiveMp1Column').setHidden(false);
							me.lookupReference('waiveMp2Column').setHidden(false);
						} else {
							if (me.lookupReference('waiveMp1Column').isHidden() || me.lookupReference('waiveMp2Column').isHidden()) {
								me.lookupReference('waiveMp1Column').setHidden(false);
								me.lookupReference('waiveMp2Column').setHidden(false);
							} else {
								me.lookupReference('waiveMp1Column').setHidden(true);
								me.lookupReference('waiveMp2Column').setHidden(true);
							}
						}
					},

					showHideTravelTimeColumns : function(showTravelTimes) {
						var me = this;
						if (showTravelTimes) {
							me.lookupReference('travelToLeaveColumn').setHidden(false);
							me.lookupReference('travelToArriveColumn').setHidden(false);
							me.lookupReference('travelFromLeaveColumn').setHidden(false);
							me.lookupReference('travelFromArriveColumn').setHidden(false);
						} else {
							if (me.lookupReference('travelToLeaveColumn').isHidden() || me.lookupReference('travelToArriveColumn').isHidden() || me.lookupReference('travelFromLeaveColumn').isHidden() || me.lookupReference('travelFromArriveColumn').isHidden()) {
								me.lookupReference('travelToLeaveColumn').setHidden(false);
								me.lookupReference('travelToArriveColumn').setHidden(false);
								me.lookupReference('travelFromLeaveColumn').setHidden(false);
								me.lookupReference('travelFromArriveColumn').setHidden(false);
							} else {
								me.lookupReference('travelToLeaveColumn').setHidden(true);
								me.lookupReference('travelToArriveColumn').setHidden(true);
								me.lookupReference('travelFromLeaveColumn').setHidden(true);
								me.lookupReference('travelFromArriveColumn').setHidden(true);
							}
						}

					},
					showHideMakeUpColumns : function(showMakeUp) {
						var me = this;
						if (showMakeUp) {
							me.lookupReference('sagMakeUpWardFromInColumn').setHidden(false);
							me.lookupReference('sagMakeUpWardFromOutColumn').setHidden(false);
							me.lookupReference('sagMakeUpWardToInColumn').setHidden(false);
							me.lookupReference('sagMakeUpWardToOutColumn').setHidden(false);
						} else {
							if (me.lookupReference('sagMakeUpWardFromInColumn').isHidden() || me.lookupReference('sagMakeUpWardFromOutColumn').isHidden() || me.lookupReference('sagMakeUpWardToInColumn').isHidden() || me.lookupReference('sagMakeUpWardToOutColumn').isHidden()) {
								me.lookupReference('sagMakeUpWardFromInColumn').setHidden(false);
								me.lookupReference('sagMakeUpWardFromOutColumn').setHidden(false);
								me.lookupReference('sagMakeUpWardToInColumn').setHidden(false);
								me.lookupReference('sagMakeUpWardToOutColumn').setHidden(false);
							} else {
								me.lookupReference('sagMakeUpWardFromInColumn').setHidden(true);
								me.lookupReference('sagMakeUpWardFromOutColumn').setHidden(true);
								me.lookupReference('sagMakeUpWardToInColumn').setHidden(true);
								me.lookupReference('sagMakeUpWardToOutColumn').setHidden(true);
							}
						}
					},

					showHideClientProdJobNumColumns : function(btn, pressed, isToggleBtnClick) {
						var me = this;
						// Always hidden for External Users
						if (!Helper.isInternalUser()) {
							return;
						}

						if (!isToggleBtnClick) {
							// no cpjns in the client
							if (me.crewTimecardData.isCpjnAvailable == 1) {
								me.lookupReference('cpjnButton').show();
								me.lookupReference('clientProdJobNumberCombo').show();
								me.lookupReference('cpjnColumn').setHidden(false);
							} else {
								if (me.lookupReference('cpjnButton'))
									me.lookupReference('cpjnButton').hide();
								me.lookupReference('clientProdJobNumberCombo').hide();
								me.lookupReference('cpjnColumn').setHidden(true);
							}
						} else {
							me.lookupReference('cpjnColumn').setHidden(!pressed);
						}

						// me.lookupReference('cpjnColumn').setHidden(pressed);
					},

					showHideSagCheckBoxes : function(btn, pressed) {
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
						me.lookupReference('venueBaseMaintenance100Column').setHidden(!pressed);
						me.lookupReference('venueBaseMaintenance150Column').setHidden(!pressed);
						me.lookupReference('venueBaseMaintenance200Column').setHidden(!pressed);
					},
					showHideVenueLoadingColumns : function(showVenueLoading) {
						var me = this;
						if (showVenueLoading) {
							me.lookupReference('venueLoading100Column').setHidden(false);
							me.lookupReference('venueLoading150Column').setHidden(false);
							me.lookupReference('venueLoading200Column').setHidden(false);
						} else {
							if (me.lookupReference('venueLoading100Column').isHidden() || me.lookupReference('venueLoading150Column').isHidden() || me.lookupReference('venueLoading200Column').isHidden()) {
								me.lookupReference('venueLoading100Column').setHidden(false);
								me.lookupReference('venueLoading150Column').setHidden(false);
								me.lookupReference('venueLoading200Column').setHidden(false);
							} else {
								me.lookupReference('venueLoading100Column').setHidden(true);
								me.lookupReference('venueLoading150Column').setHidden(true);
								me.lookupReference('venueLoading200Column').setHidden(true);
							}

						}

					},

					showHideDaySplitColumns : function(showDaySplit) {
						var me = this;
						if (showDaySplit) {
							me.lookupReference('job100Column').setHidden(false);
							me.lookupReference('job150Column').setHidden(false);
							me.lookupReference('job200Column').setHidden(false);
						} else {
							if (me.lookupReference('job100Column').isHidden() || me.lookupReference('job100Column').isHidden() || me.lookupReference('job100Column').isHidden()) {
								me.lookupReference('job100Column').setHidden(false);
								me.lookupReference('job150Column').setHidden(false);
								me.lookupReference('job200Column').setHidden(false);
							} else {
								me.lookupReference('job100Column').setHidden(true);
								me.lookupReference('job150Column').setHidden(true);
								me.lookupReference('job200Column').setHidden(true);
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

					showHideTrackingKeysColumns : function(showTrackingKey) {
						var me = this;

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
					showHideConsecdayColumns : function(showConsecutive) {
						var me = this;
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

					},

					// feature buttons handler
					onPrintBtnClick : function(btn) {
						var me = this;
						var batchInformation = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getSelectedRecord();
						if (batchInformation != null) {
							var batchType = batchInformation.get('batchType');
							var reportName = "caps_tc_batch";
							var timecardHeaderId = null;
							var hideGross = Helper.isHideGross() ? 1 : 0;

							if (me.crewTimecardData != undefined && me.crewTimecardData.timecardHeaderId != 0) {
								timecardHeaderId = me.crewTimecardData.timecardHeaderId;
							}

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
									Ext.Msg.alert('Whoops', 'Something wrong happened!');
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

					onComputeAndSaveClick : function(btn) {
						// write code here to save the crew timecard
						var me = this;
						try {
							var headerBatchCombo = Ext.ComponentQuery.query('#headerBatchComboItemId')[0];
							// var batchInformation = null;
							if (headerBatchCombo != undefined) {
								var batchInformation = headerBatchCombo.getSelectedRecord();
								var status = batchInformation.get('batchStatus');
								var isOpen = false;
								if ((status != '') && status.length > 0 && (("open".startsWith(status.toLowerCase())) || (!Helper.isExternalUser() && (status.toLowerCase() == 'submitted') || status.toLowerCase() == 'inreview'))) {
									isOpen = true;
								}
								if (!isOpen) {
									Helper.showMessage("Error", Ext.Date.format(new Date(), 'm/d/y h:m:s') + " - The Batch is not in an 'Open' Status - No changes allowed.", null, Ext.MessageBox.ERROR);
									return;
								}
							}

							var timecardHeaderDetail = me.lookupReference('timecardHeaderPanel');
							var timecardDayGridStore = me.lookupReference('crewTimecardGrid').getStore();
							var crewTimecardData = timecardHeaderDetail.getValues();
							crewTimecardData.ssn = me.lookupReference('ssnField').getValue();
							if (me.isExternalUser == 0) {
								crewTimecardData.lastName = me.lookupReference('lastNameField').getValue();
								crewTimecardData.firstName = me.lookupReference('firstNameField').getValue();
							}
							crewTimecardData.textId = me.lookupReference('textIdReference').getValue();
							if (Helper.isInternalUser()) {
								crewTimecardData.isDeductionCalculated = 1;
							} else {
								crewTimecardData.isDeductionCalculated = 0;
							}
							crewTimecardData.isForceNoFringeCalc = Helper.getCurrentClientData().isForceNoFringeCalc;
							// Client info
							crewTimecardData.clientId = Helper.getClientId();
							crewTimecardData.clientType = Helper.getClientType();
							// Project Info
							crewTimecardData.projectId = Helper.getProjectId();
							// Batch information
							if (headerBatchCombo.getRawValue().trim() != '') {
								var batchRecord = headerBatchCombo.getSelectedRecord();
								crewTimecardData.batchId = batchRecord.get('batchId');
								crewTimecardData.batchStatus = batchRecord.get('batchStatus');
								crewTimecardData.batchType = Helper.getBatchType();
							}

							// projectLocation Info
							if (me.lookupReference('workLocationCombo').getRawValue().trim() != "") {
								var locationRecord = me.lookupReference('workLocationCombo').getSelectedRecord();
								if (locationRecord != null) {
									crewTimecardData.projectLocationId = locationRecord.get('projectLocationId');
									crewTimecardData.locationId = locationRecord.get('locationId');
									crewTimecardData.workState = locationRecord.get('locationState');
									crewTimecardData.geocode = locationRecord.get('geocode');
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
											var deleteTimecardDay = Ext.create('CapsPay.model.timecard.TimecardDay');
											Ext.apply(deleteTimecardDay.data, record.data);
											me.deleteTimecardData.push(deleteTimecardDay.data);

											var newTimecardDay = Ext.create('CapsPay.model.timecard.TimecardDay');
											Ext.apply(record.data, newTimecardDay.data);
											record.set('gridDate', gridDate);
											record.set('gridDayNumber', 0);
											record.commit();
										}
									}
								}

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
									var workStatusList = me.getStore('workStatusComboList');
									var workStatusRecord = workStatusList.findRecord('workStatusDescription', timecardDay.workStatusDescription);
									if (workStatusRecord != null) {
										timecardDay.workStatus = workStatusRecord.get('workStatus');
									} else {
										timecardDay.workStatus = "";
									}

									// locationState
									var workLocationList = me.getStore('workLocationComboList');
									var workLocationIndex = workLocationList.findExact('projectLocationId', timecardDay.projectLocationId);
									if (workLocationIndex >= 0) {
										var workLocationRecord = workLocationList.getAt(workLocationIndex);
										timecardDay.workState = workLocationRecord.get('locationState');
										// timecardDay.projectLocationId = workLocationRecord.get('projectLocationId');
										timecardDay.locationId = workLocationRecord.get('locationId');
										timecardDay.geocode = workLocationRecord.get('geocode');
									} else {
										timecardDay.workState = "";
										timecardDay.projectLocationId = "";
										timecardDay.geocode = '';
										timecardDay.locationId = '';
									}

									// Job Title
									var jobTitleList = me.getStore('jobTitleComboList');
									var jobTitleIndex = jobTitleList.findExact('occupationCode', timecardDay.occupationCode);

									if (jobTitleIndex >= 0) {
										var jobTitleRecord = jobTitleList.getAt(jobTitleIndex);
										timecardDay.occupationCode = jobTitleRecord.get('occupationCode');
										timecardDay.occupationId = jobTitleRecord.get('occupationId');
										timecardDay.jobTitle = jobTitleRecord.get('jobTitle');
									} else {
										timecardDay.occupationCode = "";
										timecardDay.occupationId = "";
										timecardDay.jobTitle = "";
									}

									timecardDay.unionLocalId = crewTimecardData.unionLocalId;
									timecardDay.unionId = crewTimecardData.unionId;
									timecardDay.timecardHeaderId = crewTimecardData.timecardHeaderId;
									// timecardDay.clientProductionJobNumberId

									timecardDayList.push(timecardDay);
								}

								if (me.deleteTimecardData.length > 0) {
									for (var i = 0; i < me.deleteTimecardData.length; i++ ) {
										var deleteTimecardDay = me.deleteTimecardData[i];
										delete deleteTimecardDay['id'];
										// timecardDay.gridDate = Ext.util.Format.date(timecardDay.gridDate, 'Y-m-d');
										deleteTimecardDay.isAdditionalSpot = (deleteTimecardDay.isAdditionalSpot ? 1 : 0);
										deleteTimecardDay.isApplyGracePeriod1 = (deleteTimecardDay.isApplyGracePeriod1 ? 1 : 0);
										deleteTimecardDay.isApplyGracePeriod2 = (deleteTimecardDay.isApplyGracePeriod2 ? 1 : 0);
										deleteTimecardDay.isApplyWrapPeriod = (deleteTimecardDay.isApplyWrapPeriod ? 1 : 0);
										deleteTimecardDay.isAutoApplyWrapGrace = (deleteTimecardDay.isAutoApplyWrapGrace ? 1 : 0);
										deleteTimecardDay.isDust = (deleteTimecardDay.isDust ? 1 : 0);
										deleteTimecardDay.isHalfDay = (deleteTimecardDay.isHalfDay ? 1 : 0);
										deleteTimecardDay.isHoliday = (deleteTimecardDay.isHoliday ? 1 : 0);
										deleteTimecardDay.isIdle = (deleteTimecardDay.isIdle ? 1 : 0);
										deleteTimecardDay.isMakeup = (deleteTimecardDay.isMakeup ? 1 : 0);
										deleteTimecardDay.isNdb = (deleteTimecardDay.isNdb ? 1 : 0);
										deleteTimecardDay.isProduction = (deleteTimecardDay.isProduction ? 1 : 0);
										deleteTimecardDay.isPhotoDouble = (deleteTimecardDay.isPhotoDouble ? 1 : 0);
										deleteTimecardDay.isSmoke = (deleteTimecardDay.isSmoke ? 1 : 0);
										deleteTimecardDay.isSnow = (deleteTimecardDay.isSnow ? 1 : 0);
										deleteTimecardDay.isTravel = (deleteTimecardDay.isTravel ? 1 : 0);
										deleteTimecardDay.isVenueMealPaid = (deleteTimecardDay.isVenueMealPaid ? 1 : 0);
										// deleteTimecardDay.isWaive150 = (deleteTimecardDay.isWaive150 ? 1 : 0);
										deleteTimecardDay.isWaiveMp1 = (deleteTimecardDay.isWaiveMp1 ? 1 : 0);
										deleteTimecardDay.isWaiveMp2 = (deleteTimecardDay.isWaiveMp2 ? 1 : 0);
										/* deleteTimecardDay.isWaiveNp = (deleteTimecardDay.isWaiveNp ? 1 : 0); */
										deleteTimecardDay.isWet = (deleteTimecardDay.isWet ? 1 : 0);
										deleteTimecardDay.isWig = (deleteTimecardDay.isWig ? 1 : 0);
										deleteTimecardDay.isWork = (deleteTimecardDay.isWork ? 1 : 0);
										deleteTimecardDay.isWalkingMeal1 = (deleteTimecardDay.isWalkingMeal1 ? 1 : 0);
										deleteTimecardDay.isWalkingMeal2 = (deleteTimecardDay.isWalkingMeal2 ? 1 : 0);
										var workStatusList = me.getStore('workStatusComboList');
										var workStatusRecord = workStatusList.findRecord('workStatusDescription', deleteTimecardDay.workStatusDescription);
										if (workStatusRecord != null) {
											deleteTimecardDay.workStatus = workStatusRecord.get('workStatus');
										} else {
											deleteTimecardDay.workStatus = "";
										}

										// locationState
										var workLocationList = me.getStore('workLocationComboList');
										var workLocationIndex = workLocationList.findExact('projectLocationId', deleteTimecardDay.projectLocationId);
										if (workLocationIndex >= 0) {
											var workLocationRecord = workLocationList.getAt(workLocationIndex);
											deleteTimecardDay.workState = workLocationRecord.get('locationState');
											// deleteTimecardDay.projectLocationId = workLocationRecord.get('projectLocationId');
											deleteTimecardDay.locationId = workLocationRecord.get('locationId');
											deleteTimecardDay.geocode = workLocationRecord.get('geocode');
										} else {
											deleteTimecardDay.workState = "";
											deleteTimecardDay.projectLocationId = "";
											deleteTimecardDay.geocode = '';
										}

										// Job Title
										var jobTitleList = me.getStore('jobTitleComboList');
										var jobTitleRecord = jobTitleList.findRecord('occupationCode', deleteTimecardDay.occupationCode);
										if (jobTitleRecord != null) {
											deleteTimecardDay.occupationCode = jobTitleRecord.get('occupationCode');
											deleteTimecardDay.occupationId = jobTitleRecord.get('occupationId');
											deleteTimecardDay.jobTitle = jobTitleRecord.get('jobTitle');
										} else {
											deleteTimecardDay.occupationCode = "";
											deleteTimecardDay.occupationId = "";
											deleteTimecardDay.jobTitle = "";
										}

										deleteTimecardDay.unionLocalId = crewTimecardData.unionLocalId;
										deleteTimecardDay.unionId = crewTimecardData.unionId;
										deleteTimecardDay.timecardHeaderId = crewTimecardData.timecardHeaderId;
										// deleteTimecardDay.clientProductionJobNumberId
										timecardDayList.push(deleteTimecardDay);
									}
								}

								crewTimecardData.timecardDayList = timecardDayList;
								var change = false;
								for (var i = 0; i < timecardDayList.length; i++ ) {
									// if (timecardDayList[i].gridDayNumber != timecardDayList[i].gridConsecutiveDay) {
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
											// if (crewTimecardData.timecardHeaderId == null || crewTimecardData.timecardHeaderId == 0) {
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
											// }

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

						var timecardDayList = me.getStore('timecardDayList');
						var numOfEnteredRows = 0;

						for (var i = 0; i < timecardDayList.getCount(); i++ ) {
							var record = timecardDayList.getAt(i);
							if (record.get('workStatusDescription') != null && record.get('workStatusDescription') != "") {
								numOfEnteredRows = numOfEnteredRows + 1;
							}
						}
						var allowPartail = true;

						if (crewTimecardData.timecardType == "CREW2" && crewTimecardData.rateUnit == "W") {
							if (crewTimecardData.guaranteeDays > numOfEnteredRows) {
								me.lookupReference('allowPartialWorkWeekCheckBox').show();
								Helper.showMessage('Error', 'Allow Partial Work should be Checked if No of days is less than Guaranteed Days', null, Ext.MessageBox.ERROR);
								allowPartail = me.checkIsPllowPartial();
								return allowPartail;
							} else {
								me.lookupReference('allowPartialWorkWeekCheckBox').hide();
								me.lookupReference('allowPartialWorkWeekCheckBox').setValue(false);
							}
						} else if (me.lookupReference('jobTitleCombo').getSelectedRecord() != null) {
							if ((me.lookupReference('jobTitleCombo').getSelectedRecord().get('isExemptIndicator') == 1) && crewTimecardData.rateUnit == "W") {
								if (crewTimecardData.guaranteeDays > numOfEnteredRows) {
									me.lookupReference('allowPartialWorkWeekCheckBox').show();
									Helper.showMessage('Error', 'Allow Partial Work should be Checked if No of days is less than Guaranteed Days', null, Ext.MessageBox.ERROR);
									allowPartail = me.checkIsPllowPartial();
									return allowPartail;
									// me.lookupReference('allowPartialWorkWeekCheckBox').setValue(timecardHeaderRecord.get('isAllowPartialWorkWeek'));
								} else {
									me.lookupReference('allowPartialWorkWeekCheckBox').hide();
									me.lookupReference('allowPartialWorkWeekCheckBox').setValue(false);
								}
							} else {
								me.lookupReference('allowPartialWorkWeekCheckBox').hide();
								me.lookupReference('allowPartialWorkWeekCheckBox').setValue(false);
							}
						} else {
							me.lookupReference('allowPartialWorkWeekCheckBox').hide();
							me.lookupReference('allowPartialWorkWeekCheckBox').setValue(false);
						}
						return allowPartail;
					},

					checkIsPllowPartial : function() {
						var me = this;
						if (me.lookupReference('allowPartialWorkWeekCheckBox').getValue() != true) {
							return false;
						} else {
							return true;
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
									var responseObj = Ext.decode(response.responseText);
									if (responseObj.messageList != "" && responseObj.messageList != null) {
										Ext.MessageBox.hide();
										isMsgBoxHidden = true;
										for (var i = 0; i < responseObj.messageList.length; i++ ) {
											errorList.push(responseObj.messageList[i].message);
										}
										me.errorList = errorList;
										me.showErrors(errorList);
										// Helper.showMessage('Error', responseObj.errorMessage, null, Ext.MessageBox.ERROR);
										if (responseObj.isRequiredHireLocation == 1) {
											me.lookupReference('hireLocationCombo').show();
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
										if (!Helper.isInternalUser()) {
											me.showTotalFlag = 0;
											me.onPrintBtnClick();
										} else {
											me.showTotalFlag = 1;
										}
										// load crew timecard
										me.loadTimecard(responseObj, "Read");
										me.lookupReference('textIdReference').setValue(responseObj.textId);

										if (me.crewTimecardData.fringeStatus == 'fringeError') {
											Ext.MessageBox.hide();
											var fringeErrorWindow = Ext.create('CapsPay.view.timecard.fringe.FringeErrorWindow');
											var fringeErrorViewController = fringeErrorWindow.getController();

											var fringeErrorStore = fringeErrorViewController.getStore('fringeErrorList');
											fringeErrorStore.getProxy().setExtraParams({
												'timecardHeaderId' : me.crewTimecardData.timecardHeaderId
											});
											fringeErrorStore.load();
										}

										// me.loadExistingTimecard(responseObj.timecardHeaderId, responseObj.timecardType, 'Read');
										/*
										 * me.lookupReference('timecardHeaderId').setValue(responseObj.timecardHeaderId); me.lookupReference('employeeGrossField').setValue(responseObj.totalEmployeeGross); me.lookupReference('estimatedGrossField').setValue(responseObj.estimatedGross);
										 * me.getStore('timecardDayList').loadData(responseObj.timecardDayList); for(var i = 0 ; i < me.getStore('timecardDayList').getCount(); i++) { var record = me.getStore('timecardDayList').getAt(i); var gridDate = record.get('gridDate'); if
										 * (record.get('deleted') == 1) { var timecardDay = Ext.create('CapsPay.model.timecard.TimecardDay'); Ext.apply(record.data, timecardDay.data); record.set('gridDate', gridDate); record.set('gridDayNumber', 0); record.commit(); } else { record.commit(); } }
										 * Ext.MessageBox.hide();
										 */
										// var timecardView = Ext.ComponentQuery.query('batch-timecard')[0];
										// var timecardViewController = timecardView.getController();
										// timecardViewController.onRefreshBtnClick();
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
					onReimbursementsBtnClick : function(btn) {
						var me = this;
						try {
							var expenseView = null;
							expenseView = Ext.create('CapsPay.view.timecard.expense.Expense');
							var expenseViewController = expenseView.getController();
							expenseViewController.crewTimecardController = me;
							expenseViewController.timecardHeaderId = me.crewTimecardData.timecardHeaderId;
							expenseViewController.contractId = me.crewTimecardData.contractId;
							// expenseViewController.employeeGross = me.crewTimecardData.totalEmployeeGross
							expenseViewController.batchStatus = me.crewTimecardData.batchStatus;
							expenseViewController.isNegativeTimeCard = me.isNegativeTimeCard;

							var expDate = me.getLastWorkedDate();
							if (expDate == null || expDate == '') {
								expDate = me.crewTimecardData.startOfWeek;
							}
							expenseViewController.defaultExpenseDate = expDate;
							// set default expense date
							expenseViewController.lookupReference('expenseDateField').setValue(expenseViewController.defaultExpenseDate);
							expenseViewController.lookupReference('locationCombo').setValue(me.crewTimecardData.projectLocationId);

							if (me.crewTimecardData.timecardHeaderId == null || me.crewTimecardData.timecardHeaderId == 0) {
								if (me.expenseList.length > 0) {
									expenseViewController.getStore('timecardExpenseList').loadData(me.expenseList);
								}
							} else if (me.crewTimecardData.timecardHeaderId > 0) {
								expenseViewController.getExpenseList(me.crewTimecardData.timecardHeaderId);
								if (me.isOpen(me.crewTimecardData.batchStatus)) {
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
						} catch (e) {
							Ext.log.error(me.$className + ': Unhandled Exception: ', e.description || e.message);
							throw e;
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
					 * onSplitPercentBtnClick : function (btn) {
					 *  }, onSplitUnitsBtnClick : function (btn) {
					 *  },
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
						me.checkRecalculateFringesIsErrored();
					},
					checkRecalculateFringesIsErrored : function() {
						// write code here to recalculate fringes
						var me = this;
						try {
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

							var paramsObject = {
								'timecardHeaderId' : me.crewTimecardData.timecardHeaderId
							};

							Ext.Ajax.request({
								url : 'fringeController/checkTimecardIsErrored',
								timeout : 360000, // 120 seconds
								method : 'GET',
								params : paramsObject,
								// jsonData : formValues,
								success : function(response) {
									try {
										var result = Ext.decode(response.responseText);
										if (result == 0) {
											me.recalculateFringes('crewTimecardController/recalculateFringes', params);
										} else {
											Helper.showMessage("Error", "Timecard has errored before. Please compute it again.", null, Ext.MessageBox.ERROR);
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
										Ext.Msg.alert('Whoops', 'Something wrong happened!');
									}
								}
							});
							/*
							 * var storeObject = Helper.getStoreObject('crewTimecardController/recalculateFringes' , 'CapsPay.model.timecard.CrewTimecard', params, false); storeObject.load(function(records, operation, success) { if (success) { var crewTimecardDetail =
							 * Ext.decode(operation._response.responseText); if ( crewTimecardDetail.message != '' || crewTimecardDetail.message == null) { Helper.showMessage('Error', crewTimecardDetail.message , null, Ext.MessageBox.ERROR); } else { // load crewtimecard list
							 *  } // code to show fringe errors window if (crewTimecardDetail.status == 'FRINGE ERROR') { // WRITE CODE HER TO SHOW THE FRINGE ERROR WINDOW } } });
							 */
						} catch (e) {
							Ext.log.error(me.$className + ': Unhandled Exception: ', e.description || e.message);
							throw e;
						}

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
									Ext.Msg.alert('Whoops', 'Something wrong happened!');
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
							if (me.isOpen(me.crewTimecardData.batchStatus)) {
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
						me.timecardHeaderId = null;
						me.lookupReference('timecardHeaderId').setValue(null);
						me.requestType = "NewTimesSameEmployee";
						// Increment Start Date by 1 Week
						me.lookupReference('startofWeekField').getRawValue();
						var startDate = Ext.Date.parse(me.lookupReference('startofWeekField').getRawValue(), 'm/d/Y');
						startDate = Ext.Date.add(startDate, Ext.Date.DAY, 7);
						me.lookupReference('startofWeekField').setValue(startDate);
						me.clearGrid();
						me.lookupReference('notesField').setValue('');
						me.lookupReference('estimatedGrossField').setValue('0.00');
						me.lookupReference('employeeGrossField').setValue('0.00');
						me.lookupReference('computedByInfoLbl').setValue('');
					},
					onInputNextTimecardBtnClick : function(btn) {
						var me = this;
						me.lookupReference('timecardHeaderPanel').reset();
						if (Helper.getClientType() == "COMMERCIAL") {
							me.lookupReference('jobTitleCombo').getStore().removeAll();
						}
						me.timecardHeaderId = null;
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
						me.requestType = "CopyTimesSameEmployee";
						// Increment Start Date by 1 Week
						me.lookupReference('startofWeekField').getRawValue();
						var startDate = Ext.Date.parse(me.lookupReference('startofWeekField').getRawValue(), 'm/d/Y');
						startDate = Ext.Date.add(startDate, Ext.Date.DAY, 7);
						me.lookupReference('startofWeekField').setValue(startDate);
						var timecardDayListStore = me.getStore('timecardDayList');
						for (var i = 0; i < timecardDayListStore.getCount(); i++ ) {
							var record = timecardDayListStore.getAt(i);
							record.set('timecardDayId', null);
							record.commit();
						}
						me.lookupReference('notesField').setValue('');
						me.lookupReference('estimatedGrossField').setValue('0.00');
						me.lookupReference('employeeGrossField').setValue('0.00');
						me.lookupReference('computedByInfoLbl').setValue('');
					},
					onRetainTimesForNextTimecardBtnClick : function(btn) {
						var me = this;
						me.timecardHeaderId = null;
						me.showEmployeeSearchWindow();
						me.requestType = "CopyTimesNewEmployee";
					},

					showEmployeeSearchWindow : function(requestType) {
						var me = this;
						var eorEmployeeSearchView = Ext.create('CapsPay.view.common.eoremployeesearch.EorEmployeeSearch');
						eorEmployeeSearchView.getController().parentViewController = me;
						eorEmployeeSearchView.getController().lookupReference('empSearchCombo').setValue('SSN');
						if (Helper.isClientUser()) {
							eorEmployeeSearchView.getController().lookupReference('empSearchCombo').hide();
							eorEmployeeSearchView.getController().lookupReference('txtSSN').focus();
						}
					},

					renderPunchTimes : function(value, metaData, record, recordIndex, colIndex) {
						var me = this;
						try {
							if (Helper.getClientType() == 'VENUE' || (Helper.getCurrentClientData().isAllowEmployeePunch != null ? Helper.getCurrentClientData().isAllowEmployeePunch : 0) == 1) {
								var color = 0;
								var dataIndex = metaData.column.dataIndex;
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
										return "<b style=\"font-weight: bold; color: blue;\">" + value + "</b>";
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
								return value;
							}
						} catch (e) {
							Ext.log.error(me.$className + ': Unhandled Exception: ', e.description || e.message);
							throw e;
						}

					},

					// timecard day grid code
					beforeTimecardDayEdit : function(editor, context, eOpts) {
						var me = this;
						if (!me.isEditable) {
							// dont allow user to edit if batch is not open state
							return false;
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
						var timecardDay = Ext.create('CapsPay.model.timecard.TimecardDay');
						Ext.apply(timecardDay.data, copyRow.data);
						Ext.apply(record.data, timecardDay.data);
						record.data.timecardDayId = 0;
						record.data.gridDate = gridDate;
						record.data.gridIndex = gridIndex;
						record.commit();
						// record.set('gridDate', gridDate);
						// record.set('id', dayId);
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
							var storeDataOfCurrentPage = Ext.create('Ext.data.Store');
							Ext.apply(storeDataOfCurrentPage.data, timecardListStore.data);
							// storeDataOfCurrentPage.filter('timecardType', 'HRC');
							storeDataOfCurrentPage.filterBy(function(record) {
								if (type == 'prevFlagged' || type == 'nextFlagged') {
									return record.get('timecardType') != 'HRC' && record.get('isFlagged') == 1;
								} else if (type == 'prevNoTc' || type == 'nextNoTc') {
									return record.get('timecardType') != 'HRC' && (record.get('timecardHeaderId') == -1 || record.get('timecardHeaderId') == 0 || record.get('timecardHeaderId') == null);
								} else {
									return record.get('timecardType') != 'HRC';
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

							var timecardDayList = me.getStore('timecardDayList');
							var numOfEnteredRows = 0;
							for (var i = 0; i < timecardDayList.getCount(); i++ ) {
								var workStatus = "";
								var isTimecardDayValid = true;
								var record = timecardDayList.getAt(i);
								var dayOfWeek = Ext.Date.format(new Date(record.get('gridDate') + ' '), 'D');
								var gridDate = Ext.Date.format(new Date(record.get('gridDate') + ' '), 'm/d/y');

								if (record.get('workStatusDescription') == null || record.get('workStatusDescription') == ""
										|| (Helper.getClientType() == "VENUE" && record.get('workStatusDescription').toUpperCase() == "HOLIDAY" && record.get('timeOut') != undefined && me.getFloatValue(record.get('timeOut')) != 0)) {

									if (me.getFloatValue(record.get('timeOut')) != 0) {
										var workStatusList = me.getStore('workStatusComboList');
										var workStatusRecord = workStatusList.findRecord('workStatus', 'Work');
										if (workStatusRecord != null) {
											record.set('workStatusDescription', workStatusRecord.get('workStatusDescription'));
											record.commit();
											workStatus = "Work";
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
									workStatus = workStatusRecord.get('workStatus');
									if (workStatus == null || workStatus == "") {
										errorList.push("Invalid Work Status on day " + dayOfWeek + " " + gridDate);
										isTimecardDayValid = false;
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

								/*
								 * if (me.timecardType != null && (me.timecardType == '7S' || me.timecardType == '7DSAG' || me.timecardType == 'C2' || me.timecardType == 'CREW2')) { if ((me.getFloatValue(record.get('travelToLeave')) == 0 && me.getFloatValue(record.get('travelToArrive')) > 0) ||
								 * (me.getFloatValue(record.get('travelToLeave')) > me.getFloatValue(record.get('travelToArrive')) && me.getFloatValue(record.get('travelToArrive')) != 0 ) || (me.getFloatValue(record.get('travelToLeave')) > 0 && me.getFloatValue(record.get('travelToLeave')) ==
								 * me.getFloatValue(record.get('travelToArrive')) ) || (me.getFloatValue(record.get('travelToLeave')) > 0 && me.getFloatValue(record.get('travelToLeave')) >= me.getFloatValue(record.get('timeIn')) ) || (me.getFloatValue(record.get('travelToArrive')) > 0 &&
								 * me.getFloatValue(record.get('travelToArrive')) > me.getFloatValue(record.get('timeIn')) )
								 *  ) { errorList.push("Invalid Travel To Leave/Arrive times on day "+ dayOfWeek + " " + gridDate); isTimecardDayValid = false; } }
								 */

								/*
								 * if (me.timecardType != null && me.timecardType == '7DSAG') { if ((me.getFloatValue(record.get('sagMakeUpWardToIn')) == 0 && me.getFloatValue(record.get('sagMakeUpWardToOut')) > 0) || (me.getFloatValue(record.get('sagMakeUpWardToIn')) >
								 * me.getFloatValue(record.get('sagMakeUpWardToOut')) && me.getFloatValue(record.get('sagMakeUpWardToOut')) != 0 ) || (me.getFloatValue(record.get('sagMakeUpWardToIn')) > 0 && me.getFloatValue(record.get('sagMakeUpWardToIn')) ==
								 * me.getFloatValue(record.get('sagMakeUpWardToOut')) ) || (me.getFloatValue(record.get('sagMakeUpWardToIn')) > 0 && me.getFloatValue(record.get('sagMakeUpWardToIn')) <= me.getFloatValue(record.get('travelToLeave')) ) ||
								 * (me.getFloatValue(record.get('sagMakeUpWardToIn')) > 0 && me.getFloatValue(record.get('sagMakeUpWardToIn')) <= me.getFloatValue(record.get('travelToArrive')) ) || (me.getFloatValue(record.get('sagMakeUpWardToOut')) > 0 &&
								 * me.getFloatValue(record.get('sagMakeUpWardToOut')) <= me.getFloatValue(record.get('travelToLeave')) ) || (me.getFloatValue(record.get('sagMakeUpWardToOut')) > 0 && me.getFloatValue(record.get('sagMakeUpWardToOut')) <= me.getFloatValue(record.get('travelToArrive')) ) ||
								 * (me.getFloatValue(record.get('sagMakeUpWardToIn')) > 0 && me.getFloatValue(record.get('sagMakeUpWardToIn')) >= me.getFloatValue(record.get('timeIn')) ) || (me.getFloatValue(record.get('sagMakeUpWardToOut')) > 0 && me.getFloatValue(record.get('sagMakeUpWardToOut')) >
								 * me.getFloatValue(record.get('timeIn')) )
								 *  ) { errorList.push("Invalid Makeup/Wardbrobe In/Out times on day "+ dayOfWeek + " " + gridDate); isTimecardDayValid = false; } }
								 */

								if (me.getFloatValue(record.get('timeSetDismissal')) > 0 && me.getFloatValue(record.get('timeOut')) == 0) {
									record.set('timeOut', record.get('timeSetDismissal'));
								}

								if (me.lookupReference('unionLocalCombo').getRawValue() == "NON") {
									if (me.getFloatValue(record.get('sickOrVacationHours')) > 0 && record.get('sickOrVacation').trim().length <= 0) {
										errorList.push("Please fix the type Vacation " + dayOfWeek + " " + gridDate);
										isTimecardDayValid = false;
									} else {
										if (record.get('sickOrVacation').trim().length > 0 && me.getFloatValue(record.get('sickOrVacationHours')) <= 0) {
											errorList.push("Please enter valid sick/vacation hours " + dayOfWeek + " " + gridDate);
											isTimecardDayValid = false;
										} else if (record.get('sickOrVacationHours').trim().length > 0
												&& (me.getFloatValue(record.get('sickOrVacationHours')) + (me.getFloatValue(record.get('timeOut')) - me.getFloatValue(record.get('timeIn'))) - ((me.getFloatValue(record.get('meal2TimeIn')) - me.getFloatValue(record.get('meal2TimeOut'))) + (me
														.getFloatValue(record.get('meal1TimeIn')) - me.getFloatValue(record.get('meal1TimeOut'))))) > 8) {
											errorList.push("Sum Of hours cannot be greater than 8 if it has sicktime/vacation " + dayOfWeek + " " + gridDate);
											isTimecardDayValid = false;
										}
									}
								}

								if ((me.getFloatValue(record.get('timeIn')) > 0 && me.getFloatValue(record.get('timeOut')) == 0) || (record.get('timeIn').length > 0 && record.get('timeOut').length == 0) || (record.get('timeIn').length == 0 && record.get('timeOut').length > 0)
										|| (me.getFloatValue(record.get('timeIn')) > me.getFloatValue(record.get('timeOut'))) || (me.getFloatValue(record.get('timeIn')) > 0 && me.getFloatValue(record.get('timeIn')) == me.getFloatValue(record.get('timeOut')))

								) {
									errorList.push("Invalid In/Out times on day " + dayOfWeek + " " + gridDate);
									isTimecardDayValid = false;
								}

								if (me.getFloatValue(record.get('timeSetDismissal')) > me.getFloatValue(record.get('timeOut'))) {
									errorList.push("Invalid Set Dismissal on day " + dayOfWeek + " " + gridDate);
									isTimecardDayValid = false;
								}

								var trackingKeydData = Helper.getCurrentProjectData();
								if (isTimecardDayValid) {
									if (Helper.getClientType() == "COMMERCIAL") {
										if (me.getFloatValue(record.get('timeOut')) == 0 && workStatus != "HOL" && workStatus != "HOLNOPAY" && workStatus != "HOLPAY" && trackingKeydData.tk1Allow == 1 && trackingKeydData.tk1Req == 1 && (record.get('tk1Value') == "" || record.get('tk1Value') == null)) {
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
										if ((me.getFloatValue(record.get('timeIn')) == 0 && me.getFloatValue(record.get('timeOut')) == 0)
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
										|| ((me.getFloatValue(record.get('ndbTimeOut')) < me.getFloatValue(record.get('timeIn'))) && me.getFloatValue(record.get('ndbTimeOut')) != 0 && me.getFloatValue(record.get('sagMakeUpWardToIn')) == 0)
										|| ((me.getFloatValue(record.get('ndbTimeOut')) < me.getFloatValue(record.get('sagMakeUpWardToIn'))) && me.getFloatValue(record.get('ndbTimeOut')) != 0 && me.getFloatValue(record.get('sagMakeUpWardToIn')) != 0)) {
									if (me.getFloatValue(record.get('ndbTimeOut')) < me.getFloatValue(record.get('timeIn'))) {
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
									if (me.getFloatValue(record.get('meal1TimeOut')) < me.getFloatValue(record.get('timeIn')) && me.getFloatValue(record.get('meal1TimeOut')) != 0) {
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
										|| (me.getFloatValue(record.get('meal2TimeOut')) > me.getFloatValue(record.get('meal2TimeIn'))) || (me.getFloatValue(record.get('meal2TimeOut')) > me.getFloatValue(record.get('timeOut')))
										|| (me.getFloatValue(record.get('meal2TimeOut')) < me.getFloatValue(record.get('timeIn')) && me.getFloatValue(record.get('meal2TimeOut')) != 0)) {
									// Meal 2 Mismatched In and Out Times
									errorList.push("Invalid Meal 2 Out/In times on day " + dayOfWeek + " " + gridDate);
									isTimecardDayValid = false;
								}

								if ((me.getFloatValue(record.get('meal2TimeOut')) > 0 && me.getFloatValue(record.get('timeOut')) == 0) || (me.getFloatValue(record.get('meal1TimeOut')) > me.getFloatValue(record.get('timeOut')))
										|| (me.getFloatValue(record.get('meal2TimeIn')) > me.getFloatValue(record.get('timeOut'))) || (me.getFloatValue(record.get('meal1TimeIn')) > me.getFloatValue(record.get('timeOut')))) {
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
									if ((record.get('sagMakeUpWardFromIn').length > 0 && record.get('sagMakeUpWardFromOut').length == 0) || (me.getFloatValue(record.get('sagMakeUpWardFromIn')) > me.getFloatValue(record.get('sagMakeUpWardFromOut')))
											|| (me.getFloatValue(record.get('sagMakeUpWardFromIn')) > 0 && me.getFloatValue(record.get('sagMakeUpWardFromIn')) == me.getFloatValue(record.get('sagMakeUpWardFromOut')))
											|| (me.getFloatValue(record.get('sagMakeUpWardFromIn')) > 0 && me.getFloatValue(record.get('sagMakeUpWardFromIn')) <= me.getFloatValue(record.get('timeOut')))
											|| (me.getFloatValue(record.get('sagMakeUpWardFromOut')) > 0 && me.getFloatValue(record.get('sagMakeUpWardFromOut')) <= me.getFloatValue(record.get('timeOut')))) {
										// Mismatched In and Out Times
										errorList.push("Invalid Makeup/Wardbrobe From In/Out times on day " + dayOfWeek + " " + gridDate);
										isTimecardDayValid = false;
									}

									if ((record.get('travelFromLeave').length > 0 && record.get('travelFromArrive').length == 0)
											|| (me.getFloatValue(record.get('travelFromLeave')) > me.getFloatValue(record.get('travelFromArrive')) && me.getFloatValue(record.get('travelFromArrive')) != 0)
											|| (me.getFloatValue(record.get('travelFromLeave')) > 0 && (me.getFloatValue(record.get('travelFromLeave')) == me.getFloatValue(record.get('travelFromArrive')) || me.getFloatValue(record.get('travelFromLeave')) < me.getFloatValue(record.get('timeOut')) || me
													.getFloatValue(record.get('travelFromLeave')) < me.getFloatValue(record.get('sagMakeUpWardFromOut'))))
											|| (me.getFloatValue(record.get('travelFromArrive')) > 0 && (me.getFloatValue(record.get('travelFromArrive')) <= me.getFloatValue(record.get('timeOut')) || me.getFloatValue(record.get('travelFromLeave')) <= me.getFloatValue(record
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
								}

								if (Helper.getClientType() == "VENUE") {
									if (me.getFloatValue(record.get('timeIn')) == 0 && me.getFloatValue(record.get('timeOut')) == 0) {
										workStatus = "";
									}
								}

								if (workStatus.toUpperCase() == 'WORK' && me.getFloatValue(record.get('timeIn')) == 0 && me.getFloatValue(record.get('timeOut')) == 0) {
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
											} else {
												if ((Helper.getClientType() == "COMMERCIAL")) {
													errorList.push("You must specify Guaranteed Daily Hours for Work Days without punch times " + dayOfWeek + " " + gridDate);
												} else {
													errorList.push("You must enter in/out times for " + dayOfWeek + " " + gridDate);
												}
											}
										}
									}

								}

								if (record.get('isHalfDay')) {
									if (me.getFloatValue(record.get('timeIn')) != 0 || me.getFloatValue(record.get('timeOut')) != 0 || me.getFloatValue(record.get('travelToLeave')) != 0 || me.getFloatValue(record.get('travelToArrive')) != 0 || me.getFloatValue(record.get('travelFromLeave')) != 0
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
									/* if ((workStatus != "" && workStatus.toUpperCase() == "HOL" && workStatus.toUpperCase() != "HOLNOPAY" && workStatus.toUpperCase() != "HOLPAY") || me.getFloatValue(record.get('timeOut')) != 0) { */
									if ((workStatus != "") || me.getFloatValue(record.get('timeOut')) != 0) {
										if (trackingKeydData.tk1Name.startsWith('AICP')) {
											if (trackingKeydData.tk1Allow == 1 && trackingKeydData.tk1Req == 1 && (record.get('tk1Value') == null || record.get('tk1Value').trim().length <= 0 || parseInt(record.get('tk1Value')) <= 0 || !regExp.test(record.get('tk1Value')))) {
												isValid = false;
												errorList.push("Numeric " + trackingKeydData.tk1Name + " is required on " + dayOfWeek + " " + gridDate);
											}
										} else {
											if (trackingKeydData.tk1Allow == 1 && trackingKeydData.tk1Req == 1 && (record.get('tk1Value') == null || record.get('tk1Value').trim().length <= 0 || !regExp.test(record.get('tk1Value')))) {
												isValid = false;
												errorList.push(trackingKeydData.tk1Name + " is required on " + dayOfWeek + " " + gridDate);
											}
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

								if (workStatus.toUpperCase() == "TRVD") {
									if (Helper.getClientType() == "COMMERCIAL") {
										if (me.getFloatValue(record.get('timeOut')) != 0 || me.getFloatValue(record.get('travelToLeave')) != 0 || me.getFloatValue(record.get('travelToArrive')) != 0 || me.getFloatValue(record.get('travelFromLeave')) != 0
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
								}

								if (workStatus.toUpperCase() == "CANC") {
									if (me.getFloatValue(record.get('timeOut')) != 0 || me.getFloatValue(record.get('travelToLeave')) != 0 || me.getFloatValue(record.get('travelToArrive')) != 0 || me.getFloatValue(record.get('travelFromLeave')) != 0
											|| me.getFloatValue(record.get('travelFromArrive')) != 0 || me.getFloatValue(record.get('sagMakeUpWardToIn')) != 0 || me.getFloatValue(record.get('sagMakeUpWardToOut')) != 0 || me.getFloatValue(record.get('sagMakeUpWardFromIn')) != 0
											|| me.getFloatValue(record.get('sagMakeUpWardFromOut')) != 0 || me.getFloatValue(record.get('meal1TimeIn')) != 0 || me.getFloatValue(record.get('meal1TimeOut')) != 0 || me.getFloatValue(record.get('meal2TimeIn')) != 0
											|| me.getFloatValue(record.get('meal2TimeOut')) != 0 || me.getFloatValue(record.get('ndbTimeIn')) != 0 || me.getFloatValue(record.get('ndbTimeOut')) != 0) {
										isTimecardDayValid = false;
										errorList.push("You must not enter any times on Cancel days " + dayOfWeek + " " + gridDate);
									}
								}

								if (workStatus.toUpperCase() == "IDLE") {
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
											&& (me.getFloatValue(record.get('timeIn')) == 0 && me.getFloatValue(record.get('timeOut')) == 0 && me.getFloatValue(record.get('timeIn')) == 0 && me.getFloatValue(record.get('travelToLeave')) == 0 && me.getFloatValue(record.get('travelToArrive')) == 0
													&& me.getFloatValue(record.get('travelFromLeave')) == 0 && me.getFloatValue(record.get('travelFromArrive')) == 0 && me.getFloatValue(record.get('sagMakeUpWardToIn')) == 0 && me.getFloatValue(record.get('sagMakeUpWardToOut')) == 0
													&& me.getFloatValue(record.get('sagMakeUpWardFromIn')) == 0 && me.getFloatValue(record.get('sagMakeUpWardFromOut')) == 0 && me.getFloatValue(record.get('meal1TimeIn')) == 0 && me.getFloatValue(record.get('meal1TimeOut')) == 0
													&& me.getFloatValue(record.get('meal2TimeIn')) == 0 && me.getFloatValue(record.get('meal2TimeOut')) == 0 && me.getFloatValue(record.get('ndbTimeIn')) == 0 && me.getFloatValue(record.get('ndbTimeOut')) == 0)) {
										isTimecardDayValid = false;
										errorList.push("You can only enter Travel on worked days " + dayOfWeek + " " + gridDate);
									}
								}

								if (me.getFloatValue(record.get('unPaidTravelHoursTo')) != 0) {
									if (workStatus.toUpperCase() != "WORK"
											&& (me.getFloatValue(record.get('timeIn')) == 0 && me.getFloatValue(record.get('timeOut')) == 0 && me.getFloatValue(record.get('timeIn')) == 0 && me.getFloatValue(record.get('travelToLeave')) == 0 && me.getFloatValue(record.get('travelToArrive')) == 0
													&& me.getFloatValue(record.get('travelFromLeave')) == 0 && me.getFloatValue(record.get('travelFromArrive')) == 0 && me.getFloatValue(record.get('sagMakeUpWardToIn')) == 0 && me.getFloatValue(record.get('sagMakeUpWardToOut')) == 0
													&& me.getFloatValue(record.get('sagMakeUpWardFromIn')) == 0 && me.getFloatValue(record.get('sagMakeUpWardFromOut')) == 0 && me.getFloatValue(record.get('meal1TimeIn')) == 0 && me.getFloatValue(record.get('meal1TimeOut')) == 0
													&& me.getFloatValue(record.get('meal2TimeIn')) == 0 && me.getFloatValue(record.get('meal2TimeOut')) == 0 && me.getFloatValue(record.get('ndbTimeIn')) == 0 && me.getFloatValue(record.get('ndbTimeOut')) == 0)) {
										isTimecardDayValid = false;
										errorList.push("You can only enter Hotel to Set Time on worked days " + dayOfWeek + " " + gridDate);
									}
								}

								if (me.getFloatValue(record.get('unPaidTravelHoursTo')) != 0) {
									if (workStatus.toUpperCase() != "WORK"
											&& (me.getFloatValue(record.get('timeIn')) == 0 && me.getFloatValue(record.get('timeOut')) == 0 && me.getFloatValue(record.get('timeIn')) == 0 && me.getFloatValue(record.get('travelToLeave')) == 0 && me.getFloatValue(record.get('travelToArrive')) == 0
													&& me.getFloatValue(record.get('travelFromLeave')) == 0 && me.getFloatValue(record.get('travelFromArrive')) == 0 && me.getFloatValue(record.get('sagMakeUpWardToIn')) == 0 && me.getFloatValue(record.get('sagMakeUpWardToOut')) == 0
													&& me.getFloatValue(record.get('sagMakeUpWardFromIn')) == 0 && me.getFloatValue(record.get('sagMakeUpWardFromOut')) == 0 && me.getFloatValue(record.get('meal1TimeIn')) == 0 && me.getFloatValue(record.get('meal1TimeOut')) == 0
													&& me.getFloatValue(record.get('meal2TimeIn')) == 0 && me.getFloatValue(record.get('meal2TimeOut')) == 0 && me.getFloatValue(record.get('ndbTimeIn')) == 0 && me.getFloatValue(record.get('ndbTimeOut')) == 0)) {
										isTimecardDayValid = false;
										errorList.push("You can only enter Hotel to Set Time on worked days " + dayOfWeek + " " + gridDate);
									}
								}

								if (me.getFloatValue(record.get('unPaidTravelHoursFrom')) != 0) {
									if (workStatus.toUpperCase() != "WORK"
											&& (me.getFloatValue(record.get('timeIn')) == 0 && me.getFloatValue(record.get('timeOut')) == 0 && me.getFloatValue(record.get('timeIn')) == 0 && me.getFloatValue(record.get('travelToLeave')) == 0 && me.getFloatValue(record.get('travelToArrive')) == 0
													&& me.getFloatValue(record.get('travelFromLeave')) == 0 && me.getFloatValue(record.get('travelFromArrive')) == 0 && me.getFloatValue(record.get('sagMakeUpWardToIn')) == 0 && me.getFloatValue(record.get('sagMakeUpWardToOut')) == 0
													&& me.getFloatValue(record.get('sagMakeUpWardFromIn')) == 0 && me.getFloatValue(record.get('sagMakeUpWardFromOut')) == 0 && me.getFloatValue(record.get('meal1TimeIn')) == 0 && me.getFloatValue(record.get('meal1TimeOut')) == 0
													&& me.getFloatValue(record.get('meal2TimeIn')) == 0 && me.getFloatValue(record.get('meal2TimeOut')) == 0 && me.getFloatValue(record.get('ndbTimeIn')) == 0 && me.getFloatValue(record.get('ndbTimeOut')) == 0)) {
										isTimecardDayValid = false;
										errorList.push("You can only enter Set to Hotel Time on worked days " + dayOfWeek + " " + gridDate);
									}
								}

								if (me.getFloatValue(record.get('timeSetDismissal')) != 0) {
									if (workStatus.toUpperCase() != "WORK"
											&& (me.getFloatValue(record.get('timeIn')) == 0 && me.getFloatValue(record.get('timeOut')) == 0 && me.getFloatValue(record.get('timeIn')) == 0 && me.getFloatValue(record.get('travelToLeave')) == 0 && me.getFloatValue(record.get('travelToArrive')) == 0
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
								}

								if (Helper.getClientType() == 'VENUE') {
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
									if (me.getFloatValue(record.get('timeOut')) > 0 || record.get('workStatusDescription').length > 0) {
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
						if (Ext.isEmpty(value)) {
							return 0;
						} else {
							return parseFloat(value);
						}
					}
				});
