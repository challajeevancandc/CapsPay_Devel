/*
 * Crew Timecard  viewController
 * @author kshahu
 * */

Ext.define('CapsPay.view.timecard.crewtimecard.CrewTimecardController',{
					extend : 'Ext.app.ViewController',
					alias : 'controller.crewtimecard-viewctrl',
					requires : ['Ext.data.Store', 'CapsPay.model.timecard.CrewTimecard'],          
					currentClientData : null,
					currentProjectData : null,
					loginData : null,
					hourcardHeaderDetail : null,
					modifiedRecords : [],
					isNew : false,
					isEnableFringes : false,
					payTypeInformation : null,
					timecardHeaderId : null,
					
					crewTimecardData : null,
					protectEntireGrid : false,
					
					initViewModel : function(viewModel) {
						var me = this;
						/*var consecutiveDayColumns = true;
						// check to display client prod job number based upon client type and user 
						if((Helper.getClientType() == "COMMERCIAL" || Helper.getClientType() == "VENUE") && Helper.isInternalUser()) {
							me.lookupReference('clientProdJobNumberCombo').show();
						} else {
							me.lookupReference('clientProdJobNumberCombo').hide();
						}
						
						//show sicktime accrual based upon adminpermission
						if(Permission.getIsMasterAdmin()) {
							me.lookupReference('sickTimeAccrualCheckBox').show();
						} else {
							me.lookupReference('sickTimeAccrualCheckBox').hide();
						}
						//Check User to show frequency
						if(Helper.isInternalUser()) {
							me.lookupReference('taxFrequencyCombo').show();
						} else {
							me.lookupReference('taxFrequencyCombo').hide();
						}
						
						if((Helper.getClientType() != "COMMERCIAL" && Helper.getClientType() != "VENUE")) {
							me.lookupReference('studioDspField').show();
						} else {
							me.lookupReference('studioDspField').hide();
						}
						
						//show/hide hourly rate based upon client type and unit combo
						if(Helper.getClientType() == "COMMERCIAL"  || Ext.isEmpty(me.lookupReference('rateUnitCombo').getValue()) || (me.lookupReference('rateUnitCombo').getRawValue() == "Hour")) {
							me.lookupReference('hourlyRateField').hide();
						} else {
							me.lookupReference('hourlyRateField').show();
						}
												
						if(Helper.isInternalUser()) {
							if(!consecutiveDayColumns){
								me.lookupReference('dayOverrideField').show();
							} else {
								me.lookupReference('dayOverrideField').hide();
							}
						} else {
							me.lookupReference('dayOverrideField').hide();
						}
						
						if ((Helper.getClientType() == "COMMERCIAL") || (Helper.getClientType() == "VENUE")) {
							me.lookupReference('trackingKeysSetField').hide();
						} else {
							me.lookupReference('trackingKeysSetField').show();
						}
						//hide columns
						if(Helper.getClientType() == "COMMERCIAL" && !Helper.isInternalUser()) {
							me.lookupReference('ndbTimeOutColumn').hide();
							me.lookupReference('ndbTimeInColumn').hide();
						} else {
							me.lookupReference('ndbTimeOutColumn').show();
							me.lookupReference('ndbTimeInColumn').show();
						}
						if(Helper.getClientType() == "COMMERCIAL" ) {
							me.lookupReference('walkingMeal1Column').hide();
							me.lookupReference('hireLocationCombo').hide();
							me.lookupReference('jobTitleCombo').show();
						} else {
							me.lookupReference('walkingMeal1Column').show();
							me.lookupReference('hireLocationCombo').show();
							me.lookupReference('jobTitleCombo').hide();
						}
						if(Helper.getClientType() == 'VENUE') {
							me.lookupReference('meal2TimeOutColumn').setText("Meal 2<BR>Out Time");
							me.lookupReference('meal2TimeInColumn').setText("Meal 2<BR>In Time");
							me.lookupReference('timeOutColumn').setText("Out Time");
						} else {
							me.lookupReference('meal2TimeOutColumn').setText("Meal2 Out");
							me.lookupReference('meal2TimeInColumn').setText("Meal2 In");
							me.lookupReference('timeOutColumn').setText("Out");
						}*/
						
						
						//load default combos
						Helper.setClientId(Helper.getCurrentClientData().clientId);
						//load work location combo
						var workLocationStore = me.getStore('workLocationComboList');
						workLocationStore.getProxy().setExtraParams({
							'projectId' : Helper.getProjectId(),//Helper.getProjectId(),
							'isExternalUser' : (Helper.isClientUser() || Helper.isExternalUser()) ? 1 : 0 // that is based upon external user
						});
						workLocationStore.load(function(records, operation, success){
							if(success) {
								if(workLocationStore.getCount() == 1) {
									var selectedRecord = workLocationStore.getAt(0);
									var workLocationCombo = me.lookupReference('workLocationCombo');
									workLocationCombo.select(selectedRecord);
									workLocationCombo.fireEvent('select',workLocationCombo,selectedRecord);
								}
							}
						});
						// load client production job number combo
						var clientProdJobNumberStore = me.getStore('clientProductionJobNumberComboList');
						clientProdJobNumberStore.getProxy().setExtraParams({
							'clientId' : Helper.getClientId(),
							'projectId' :  Helper.getProjectId(),
							'batchId' : Helper.getBatchId()
						});
						clientProdJobNumberStore.load();
						
						/*//load union local combo
						var unionLocalStore = me.getStore('unionLocalComboList');
						unionLocalStore.getProxy().setExtraParams({
							'clientId' : Helper.getClientId(),
							'projectId' : Helper.getProjectId(),
							'locationId' : 69, // batch location id,
							'contractType' : Helper.getCurrentProjectData().contractType, // based upon batch,
							'isHRCSchedules' : 0
						});
						unionLocalStore.load();
						
						//load job titles
						var jobTitleStore = me.getStore('jobTitleComboList');
						jobTitleStore.getProxy().setExtraParams({
							'clientId' : Helper.getClientId(),
							'projectId' : Helper.getProjectId(),
							'locationId' : 69, // batch location id,
							'contractType' : Helper.getCurrentProjectData().contractType, // based upon batch,
							'unionId' : '600',// get union id based upon
							'isHRCSchedules' : 0
						});
						jobTitleStore.load();
						
						
						//load hirelocation combo
						var hireLocationStore = me.getStore('hireLocationComboList');
						hireLocationStore.getProxy().setExtraParams({
							'clientId' : Helper.getClientId(),
							'projectId' : Helper.getProjectId(),
							'locationId' : 69, // batch location id,
							'unionId' : '600'// get union id based upon
						});
						hireLocationStore.load();*/
						
					},
					loadWorkZones : function(unionId) {
						var me = this;
						var workZoneStore = me.getStore('workZoneComboList');
						workZoneStore.getProxy().setExtraParams({
							'contractType' : Helper.getCurrentProjectData().contractType,
							'unionId' :  unionId
						});
						workZoneStore.load();
					},
					loadWorkStatus : function(unionId) {
						var me = this;
						var workStatusStore = me.getStore('workStatusComboList');
						workStatusStore.getProxy().setExtraParams({
							'contractType' : Helper.getCurrentProjectData().contractType,
							'unionId' :  unionId
						});
						workStatusStore.load();
					},
					loadWorkLocations : function() {
						var me = this;
						var workLocationStore = me.getStore('workLocationComboList');
						workLocationStore.getProxy().setExtraParams({
							'projectId' : Helper.getProjectId(),//Helper.getProjectId(),
							'isExternalUser' : (Helper.isClientUser() || Helper.isExternalUser()) ? 1 : 0 // that is based upon external user
						});
						workLocationStore.load();
					},
					
					loadClientProdJobNumbers : function () {
						var me = this;
						var clientProdJobNumberStore = me.getStore('clientProductionJobNumberComboList');
						clientProdJobNumberStore.getProxy().setExtraParams({
							'clientId' : Helper.getClientId(),
							'projectId' :  Helper.getProjectId(),
							'batchId' : Helper.getBatchId()
						});
						clientProdJobNumberStore.load();
					},
					
					loadUnionLocals : function(locationId) {
						var me = this;
						var unionLocalStore = me.getStore('unionLocalComboList');
						unionLocalStore.getProxy().setExtraParams({
							'clientId' : Helper.getClientId(),
							'projectId' : Helper.getProjectId(),
							'locationId' : locationId, // batch location id,
							'contractType' : Helper.getCurrentProjectData().contractType, // based upon batch,
							'isHRCSchedules' : 0
						});
						unionLocalStore.load(function(records, operation, success){
							if(success) {
								if(unionLocalStore.getCount() == 1) {
									var selectedRecord = unionLocalStore.getAt(0);
									var unionLocalCombo = me.lookupReference('unionLocalCombo');
									unionLocalCombo.select(selectedRecord);
									unionLocalCombo.fireEvent('select',unionLocalCombo,selectedRecord);
								}
							}
						});
					},
					
					loadJobTitles : function(locationId, unionId) {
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
						jobTitleStore.load();
					},
					
					loadHirelocations : function(locationId, unionId) {
						var me = this;
						var hireLocationStore = me.getStore('hireLocationComboList');
						hireLocationStore.getProxy().setExtraParams({
							'clientId' : Helper.getClientId(),
							'projectId' : Helper.getProjectId(),
							'locationId' : locationId, // batch location id,
							'unionId' : unionId// get union id based upon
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
						if(dateField.isValid()) {
							if(me.lookupReference('startofWeekField').getRawValue() != '' && me.lookupReference('startofWeekField').getRawValue().length > 0) {
								var startOfWeek = Ext.util.Format.date(me.lookupReference('startofWeekField').getRawValue(),'m/d/Y');
								if(startOfWeek == Ext.util.Format.date(me.crewTimecardData.startOfWeek,'m/d/Y') && startOfWeek == Ext.util.Format.date(me.getStore('timecardDayList').getAt(0).get('gridDate'),'m/d/Y')) {
									return false;
								}
								var startDate = Ext.Date.parse(me.lookupReference('startofWeekField').getRawValue(), 'm/d/Y');
								if(me.crewTimecardData.timecardSOW == "SUNPRIOR") {
									// backdate start of week to Sunday prior
									var dow = startDate.getDay();
									if (dow != 0) {
										startDate = Ext.Date.subtract(new Date(me.lookupReference('startofWeekField').getValue()), Ext.Date.DAY, dow);
										me.lookupReference('startofWeekField').setValue(startDate);
									}
								}
								if(newValue != null && oldValue != null && newValue != oldValue) {
									var timecardDayList = me.getStore('timecardDayList');
									for(var j = 0; j < timecardDayList.getCount(); j++) {
										var record = timecardDayList.getAt(j);
										record.set('gridDate', startDate);
										record.set('gridDayOfWeek', startDate.getDay());
										record.commit();
										startDate = Ext.Date.add(startDate, Ext.Date.DAY, 1);
									}
									me.crewTimecardData.endOfWeek = Ext.Date.add(new Date(me.lookupReference('startofWeekField').getValue()), Ext.Date.DAY, 7);
								} else {
									isDateSet = false;
								}
							}
							return isDateSet;
						} else {
							return false;
						}
					},
					
					onEmployeeSelect : function(view, selectedRecord, item, index, event) {
						var me = this;
						//this.lookupReference('eorEmployeeSearchList').setValue(selectedRecord.get('firstName'));
						/*var me = this;
						me.lookupReference('employeePanel').loadRecord(selectedRecord);*/
						me.getCrewTimecardDefaultsSettingBySsn(selectedRecord);
					},
					
					getCrewTimecardDefaultsSettingBySsn : function(selectedRecord) {
						var me = this;
						var extraParams = {
								'eorId' : selectedRecord.get('eorId'),
								'clientId' : Helper.getCurrentClientData().clientId,
								'projectId' : Helper.getCurrentProjectData().projectId,
								'batchId' : Helper.getBatchId(),
								'ssn' : selectedRecord.get('ssn'),
								'eorEmployeeId' : selectedRecord.get('eorEmployeeId'),
								'timecardHeaderId' : null
						};
						var storeObject = Helper.getStoreObject("crewTimecardController/getCrewTimecardDefaultsSettingBySsn", 'CapsPay.model.timecard.CrewTimecard', extraParams, false);
						storeObject.load(function(records, operation, success) {
							if(success) {
								if(operation._response.responseText != "") {
									var crewTimecardData = Ext.decode(operation._response.responseText);
									me.crewTimecardData = crewTimecardData;
									//Ext.apply(me.hourcardHeaderDetail.data, hourcardHeader);
									//me.loadHourcardDetailFromSSN(hourcardHeader);
									me.loadCrewTimecard(crewTimecardData);
								}
								
							}
						});
					},
					
					loadCrewTimecard : function(crewTimecardData) {
						var me = this;
						//load header detail
						me.loadDependentCombo(crewTimecardData);
						//load timecard day data
						me.getStore('timecardDayList').loadData(crewTimecardData.timecardDayList);
					},
					
					loadHeaderDetail : function(crewTimecardData) {
						var me = this;
						var  timecardHeaderRecord = Ext.create('Ext.data.Model');
						Ext.apply(timecardHeaderRecord.data, crewTimecardData);
						me.lookupReference('timecardHeaderPanel').loadRecord(timecardHeaderRecord);
						/*debugger;
						//setting employee information
						me.lookupReference('ssnField').setValue(crewTimecardData.ssn);
						me.lookupReference('lastNameField').setValue(crewTimecardData.lastName);
						me.lookupReference('firstNameField').setValue(crewTimecardData.firstName);
						me.lookupReference('employeeTypeField').setValue(crewTimecardData.employeeTypeName);
						me.lookupReference('addressField').setValue(crewTimecardData.fullAddress);
						me.lookupReference('corporationNameField').setValue(crewTimecardData.corporationName != null ? crewTimecardData.corporationName : "");
						//setting timecard header information
						me.lookupReference('startofWeekField').setValue(crewTimecardData.startOfWeek);
						me.lookupReference('workLocationCombo').setValue(crewTimecardData.locationId);
						me.lookupReference('isCwftExemptCheckBox').setValue(crewTimecardData.isCfwtExempt);
						me.lookupReference('sickTimeAccrualCheckBox').setValue(crewTimecardData.isSickTimeAccrual);
						me.lookupReference('unionLocalCombo').setValue(crewTimecardData.contractUnionId);
						me.lookupReference('jobTitleCombo').setValue(crewTimecardData.occupationId);
						me.lookupReference('taxFrequencyCombo').setValue(crewTimecardData.taxFrequency != null ? crewTimecardData.taxFrequency : "");
						me.lookupReference('clientProdJobNumberCombo').setValue(crewTimecardData.clientProductionJobNumberId != null ? crewTimecardData.clientProductionJobNumberId : "");
						me.lookupReference('negotiatedRateField').setValue(crewTimecardData.negotiationRate);
						me.lookupReference('rateUnitCombo').setValue(crewTimecardData.rateUnit);
						me.lookupReference('guaranteedHoursField').setValue(crewTimecardData.guaranteeHours);
						me.lookupReference('hourlyRateField').setValue(crewTimecardData.hourlyPayRate != null ? crewTimecardData.hourlyPayRate : "0.00");
						me.lookupReference('payPremiumOTCheckBox').setValue(crewTimecardData.isPayPremiumOt);
						me.lookupReference('scaleOTRateField').setValue(crewTimecardData.scaleOtRate != null ? crewTimecardData.scaleOtRate : "0.00");
						me.lookupReference('guaranteedDaysField').setValue(crewTimecardData.guaranteeDays);
						me.lookupReference('allowPartialWorkWeekCheckBox').setValue(crewTimecardData.isAllowPartialWorkWeek);
						me.lookupReference('hireLocationCombo').setValue(crewTimecardData.hireLocationId != null ? crewTimecardData.hireLocationId : "");
						me.lookupReference('dayOverrideField').setValue(crewTimecardData.dayOverride != null ? crewTimecardData.dayOverride : "");
						//tracking key information
						me.lookupReference('tk1Name').setValue(crewTimecardData.tk1Value != null ? crewTimecardData.tk1Value : "");
						me.lookupReference('tk2Name').setValue(crewTimecardData.tk2Value != null ? crewTimecardData.tk2Value : "");
						me.lookupReference('tk3Name').setValue(crewTimecardData.tk3Value != null ? crewTimecardData.tk3Value : "");
						me.lookupReference('tk4Name').setValue(crewTimecardData.tk4Value != null ? crewTimecardData.tk4Value : "");
						me.lookupReference('tk5Name').setValue(crewTimecardData.tk5Value != null ? crewTimecardData.tk5Value : "");
						me.lookupReference('tk6Name').setValue(crewTimecardData.tk6Value != null ? crewTimecardData.tk6Value : "");
						me.lookupReference('tk7Name').setValue(crewTimecardData.tk7Value != null ? crewTimecardData.tk7Value : "");
						me.lookupReference('tk8Name').setValue(crewTimecardData.tk8Value != null ? crewTimecardData.tk8Value : "");
						me.lookupReference('tk9Name').setValue(crewTimecardData.tk9Value != null ? crewTimecardData.tk9Value : "");
						me.lookupReference('tk10Name').setValue(crewTimecardData.tk10Value != null ? crewTimecardData.tk10Value : "");*/
						
						
						if(timecardHeaderRecord.get('timecardSOW') == "SUNONLY") {
							me.lookupReference('startofWeekField').setDisabledDays([1,2,3,4,5,6]);
							//me.lookupReference('startofWeekField').setDisabledDaysText("The work-week must start on a Sunday");
						} else {
							if(timecardHeaderRecord.get('timecardSOW') == "SUNPRIOR") {
								me.lookupReference('startofWeekField').setDisabledDays([]);
								//me.lookupReference('startofWeekField').setDisabledDaysText("The work-week will start on the Sunday prior to the day you choose");
							} else {
								me.lookupReference('startofWeekField').setDisabledDays([]);
								//me.lookupReference('startofWeekField').setDisabledDaysText("The work-week may start on any day");
							}
						}
						
						if(Helper.isAccrualPayoutBatch(timecardHeaderRecord.get('batchType')) || !me.isOpen()) {
							me.protectEntireGrid = true;
						} else {
							me.protectEntireGrid = false;
						}
						
						if(me.isOpen()) {
							if(!Helper.isAccrualPayoutBatch(timecardHeaderRecord.get('batchType'))) {
								me.lookupReference('computeAndSaveButton').enable();
							}
							me.lookupReference('overrideButton').enable();
							if(timecardHeaderRecord.get('timecardHeaderId') > 0) {
								me.lookupReference('printButton').enable();
								me.lookupReference('refreshButton').enable();
								if(timecardHeaderRecord.get('clientType') != "COMMERCIAL") {
									me.lookupReference('saveOnlyButton').enable();
								}
							} else {
								me.lookupReference('printButton').disable();
								me.lookupReference('refreshButton').disable();
								if(timecardHeaderRecord.get('clientType') != "COMMERCIAL") {
									me.lookupReference('saveOnlyButton').disable();
								}
							}
							
						} else {
							//Don't allow any changes if Batch not in "Open" Status
							me.lookupReference('refreshButton').disable();
							if(timecardHeaderRecord.get('clientType') != "COMMERCIAL") {
								me.lookupReference('saveOnlyButton').disable();
							}
							me.lookupReference('computeAndSaveButton').disable();
							me.lookupReference('overrideButton').disable();
							me.lookupReference('recalculateFringeButton').disable();
							
						}
						
						//show holiday
						me.showHideHolidayCols(timecardHeaderRecord);
						//set project info
						var headerProjectCombo = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
						me.lookupReference('projectInfoLbl').setText("Project: "+headerProjectCombo.getRawValue() + "  Batch: "+ timecardHeaderRecord.get('batchId'));
						
						if(timecardHeaderRecord.get('clientType') == "VENUE") {
							me.lookupReference('startofWeekField').hide();
							me.lookupReference('workLocationCombo').hide();
						} else {
							me.lookupReference('startofWeekField').show();
							me.lookupReference('workLocationCombo').show();
						}
						
						if(timecardHeaderRecord.get('clientProductionJobNumberId') > 0) {
							me.lookupReference('clientProdJobNumberCombo').setValue(timecardHeaderRecord.get('clientProductionJobNumberId'));
						}
						
						if(timecardHeaderRecord.get('clientType') == "COMMERCIAL") {
							me.lookupReference('unionLocalCombo').show();
							if(timecardHeaderRecord.get('unionId') == "DGA") {
								me.lookupReference('hideDriveTimeButton').hide();
							} else {
								if(timecardHeaderRecord.get('isHideDriveTime') > 0) {
									me.lookupReference('hideDriveTimeButton').hide();
								} else {
									me.lookupReference('hideDriveTimeButton').show();
								}
							}
							me.lookupReference('jobTitleCombo').show();
						} else {
							me.lookupReference('jobTitleCombo').hide();
							me.lookupReference('unionLocalCombo').hide();
						}
						if(timecardHeaderRecord.get('unionId') > 0) {
							me.lookupReference('unionLocalCombo').setValue(timecardHeaderRecord.get('unionId'));
						}
						if(timecardHeaderRecord.get('occupationId') > 0) {
							me.lookupReference('jobTitleCombo').setValue(timecardHeaderRecord.get('occupationId'));
						}
						me.lookupReference('negotiatedRateField').setValue(timecardHeaderRecord.get('negotiatedRate'));
						me.lookupReference('hourlyRateField').setValue(timecardHeaderRecord.get('hourlyPayRate'));
						
						// hide or show isCfwtExempt
						if(timecardHeaderRecord.get('isCfwtExempt') == 1) {
							me.lookupReference('isCwftExemptCheckBox').show();
							me.lookupReference('isCwftExemptCheckBox').setValue(1);
						} else {
							me.lookupReference('isCwftExemptCheckBox').hide();
							me.lookupReference('isCwftExemptCheckBox').setValue(0);
						}
						// hide or show sick time accrual
						if(timecardHeaderRecord.get('isSickTimeAccrual') == 1) {
							me.lookupReference('sickTimeAccrualCheckBox').show();
							me.lookupReference('sickTimeAccrualCheckBox').setValue(1);
						} else {
							me.lookupReference('sickTimeAccrualCheckBox').hide();
							me.lookupReference('sickTimeAccrualCheckBox').setValue(0);
						}
						
						if(timecardHeaderRecord.get('guaranteeHours') > 0 && timecardHeaderRecord.get('guaranteeHours') <= 24) {
							me.lookupReference('guaranteedHoursField').setValue(timecardHeaderRecord.get('guaranteeHours'));
						} else {
							if(timecardHeaderRecord.get('guaranteeHours') > 0 && timecardHeaderRecord.get('guaranteeHours') > 24) {
								me.lookupReference('guaranteedHoursField').setValue(timecardHeaderRecord.get('guaranteeHours'));
							}
						}
						if(timecardHeaderRecord.get('clientType') == "COMMERCIAL") {
							me.setPayLineInfoForCommercial(timecardHeaderRecord);
						} else {
							me.lookupReference('negotiatedRateField').setValue(timecardHeaderRecord.get('negotiatedRate'));
							if(timecardHeaderRecord.get('rateUnit') == "WEEK") {
								me.lookupReference('rateUnitCombo').setValue(timecardHeaderRecord.get('rateUnit'));
								me.lookupReference('hourlyRateField').show();
							} else {
								if(timecardHeaderRecord.get('rateUnit') == "DAY") {
									me.lookupReference('rateUnitCombo').setValue(timecardHeaderRecord.get('rateUnit'));
									me.lookupReference('rateUnitCombo').setReadOnly(true);
								} else {
									me.lookupReference('rateUnitCombo').setValue(timecardHeaderRecord.get('rateUnit'));
									me.lookupReference('rateUnitCombo').setReadOnly(true);
								}
							}
							
							me.lookupReference('guaranteedHoursField').setValue(timecardHeaderRecord.get('guaranteeHours'));
							me.lookupReference('hourlyRateField').setValue(timecardHeaderRecord.get('hourlyPayRate'));
							me.lookupReference('guaranteedDaysField').setValue(timecardHeaderRecord.get('guaranteedDays'));
							me.lookupReference('negotiatedRateField').hide();
							me.lookupReference('rateUnitCombo').hide();
							me.lookupReference('guaranteedHoursField').hide();
							me.lookupReference('hourlyRateField').disable();
							me.lookupReference('guaranteedDaysField').disable();
							me.lookupReference('scaleOTRateField').show();
							me.lookupReference('scaleOTRateField').setReadOnly(true);
							
							if(timecardHeaderRecord.get('isHideGuaranteedHours') == 1) {
								me.lookupReference('guaranteedHoursField').hide();
								me.lookupReference('hourlyRateField').hide();
								me.lookupReference('guaranteedDaysField').hide();
								me.lookupReference('scaleOTRateField').hide();
							} else {
								if(timecardHeaderRecord.get('rateUnit') == "WEEK") {
									me.lookupReference('guaranteedHoursField').show();
									me.lookupReference('guaranteedDaysField').show();
								} else {
									me.lookupReference('guaranteedHoursField').hide();
									me.lookupReference('guaranteedDaysField').hide();
								}
								me.lookupReference('hourlyRateField').hide();
								me.lookupReference('guaranteedHoursField').hide();
								me.lookupReference('guaranteedDaysField').hide();
							}
							
							me.hideOtPrem();
						}
						
						me.lookupReference('guaranteedHoursField').setValue(timecardHeaderRecord.get('guaranteeHours'));
						me.lookupReference('guaranteedDaysField').setValue(timecardHeaderRecord.get('guaranteedDays'));
						if(timecardHeaderRecord.get('timecardType') == "CREW2" && timecardHeaderRecord.get('rateUnit') == "WEEK") {
							me.lookupReference('allowPartialWorkWeekCheckBox').show();
							me.lookupReference('allowPartialWorkWeekCheckBox').setValue(timecardHeaderRecord.get('isAllowPartialWorkWeek'));
						} else {
							me.lookupReference('allowPartialWorkWeekCheckBox').hide();
							me.lookupReference('allowPartialWorkWeekCheckBox').setValue(false);
						}
						
						if(timecardHeaderRecord.get('isScaleOT') == 1) {
							if(timecardHeaderRecord.get('clientType') == "COMMERCIAL") {
								me.lookupReference('scaleOTRateField').show();
								me.lookupReference('scaleOTRateField').setValue(timecardHeaderRecord.get('hourlyOTRate'));
							} else {
								me.lookupReference('scaleOTRateField').hide();
								me.lookupReference('scaleOTRateField').setValue(timecardHeaderRecord.get('hourlyOTRate'));
							}
							me.lookupReference('payPremiumOTCheckBox').hide();
							me.lookupReference('payPremiumOTCheckBox').setValue(false);
							
						} else {
							me.lookupReference('scaleOTRateField').hide();
							me.lookupReference('scaleOTRateField').setValue(0.00);
						}
						
						me.lookupReference('taxFrequencyCombo').setValue(timecardHeaderRecord.get('taxFrequency'));
						
						if(timecardHeaderRecord.get('clientType') != "COMMERCIAL" || timecardHeaderRecord.get('hireLocationId') < 1 || timecardHeaderRecord.get('isRequiredHireLocation') == 1) {
							me.lookupReference('hireLocationCombo').hide();
						} else {
							me.lookupReference('hireLocationCombo').show();
						}
						if(timecardHeaderRecord.get('hireLocationId') > 0) {
							me.lookupReference('hireLocationCombo').setValue(timecardHeaderRecord.get('hireLocationId'));
						}
						
						if(timecardHeaderRecord.get('clientType') != "COMMERCIAL" || timecardHeaderRecord.get('clientType') != "VENUE") {
							if (timecardHeaderRecord.get('tk1Allow') == 1 ) {
								me.lookupReference('tk1Name').setFieldLabel(timecardHeaderRecord.get('tk1Name'));
								me.lookupReference('tk1Name').setValue(timecardHeaderRecord.get('tk1Value'));
								me.lookupReference('tk1Name').show();
							} else {
								me.lookupReference('tk1Name').hide();
							}
							if (timecardHeaderRecord.get('tk2Allow') == 1 ) {
								me.lookupReference('tk2Name').setFieldLabel(timecardHeaderRecord.get('tk2Name'));
								me.lookupReference('tk2Name').setValue(timecardHeaderRecord.get('tk2Value'));
								me.lookupReference('tk2Name').show();
							} else {
								me.lookupReference('tk2Name').hide();
							}
							if (timecardHeaderRecord.get('tk3Allow') == 1 ) {
								me.lookupReference('tk3Name').setFieldLabel(timecardHeaderRecord.get('tk3Name'));
								me.lookupReference('tk3Name').setValue(timecardHeaderRecord.get('tk3Value'));
								me.lookupReference('tk3Name').show();
							} else {
								me.lookupReference('tk3Name').hide();
							}
							if (timecardHeaderRecord.get('tk4Allow') == 1 ) {
								me.lookupReference('tk4Name').setFieldLabel(timecardHeaderRecord.get('tk4Name'));
								me.lookupReference('tk4Name').setValue(timecardHeaderRecord.get('tk4Value'));
								me.lookupReference('tk4Name').show();
							} else {
								me.lookupReference('tk4Name').hide();
							}
							if (timecardHeaderRecord.get('tk5Allow') == 1 ) {
								me.lookupReference('tk5Name').setFieldLabel(timecardHeaderRecord.get('tk5Name'));
								me.lookupReference('tk5Name').setValue(timecardHeaderRecord.get('tk5Value'));
								me.lookupReference('tk5Name').show();
							} else {
								me.lookupReference('tk5Name').hide();
							}
							if (timecardHeaderRecord.get('tk6Allow') == 1 ) {
								me.lookupReference('tk6Name').setFieldLabel(timecardHeaderRecord.get('tk6Name'));
								me.lookupReference('tk6Name').setValue(timecardHeaderRecord.get('tk6Value'));
								me.lookupReference('tk6Name').show();
							} else {
								me.lookupReference('tk6Name').hide();
							}
							if (timecardHeaderRecord.get('tk7Allow') == 1 ) {
								me.lookupReference('tk7Name').setFieldLabel(timecardHeaderRecord.get('tk7Name'));
								me.lookupReference('tk7Name').setValue(timecardHeaderRecord.get('tk7Value'));
								me.lookupReference('tk7Name').show();
							} else {
								me.lookupReference('tk7Name').hide();
							}
							if (timecardHeaderRecord.get('tk8Allow') == 1 ) {
								me.lookupReference('tk1Name').setFieldLabel(timecardHeaderRecord.get('tk8Name'));
								me.lookupReference('tk8Name').setValue(timecardHeaderRecord.get('tk8Value'));
								me.lookupReference('tk8Name').show();
							} else {
								me.lookupReference('tk8Name').hide();
							}
							if (timecardHeaderRecord.get('tk9Allow') == 1 ) {
								me.lookupReference('tk9Name').setFieldLabel(timecardHeaderRecord.get('tk9Name'));
								me.lookupReference('tk9Name').setValue(timecardHeaderRecord.get('tk9Value'));
								me.lookupReference('tk9Name').show();
							} else {
								me.lookupReference('tk9Name').hide();
							}
							if (timecardHeaderRecord.get('tk10Allow') == 1 ) {
								me.lookupReference('tk10Name').setFieldLabel(timecardHeaderRecord.get('tk10Name'));
								me.lookupReference('tk10Name').setValue(timecardHeaderRecord.get('tk10Value'));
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
						me.lookupReference('flaggedCheckBox').setValue(timecardHeaderRecord.get('isFlagged'));
						me.lookupReference('notesField').setValue(timecardHeaderRecord.get('notes'));
						me.checkAndSetRateUnits();
						if(timecardHeaderRecord.get('rateUnit') == "WEEK") {
							me.lookupReference('addJobTitleButton').hide();
						} else {
							me.lookupReference('addJobTitleButton').show();
						}
						
						///kamal start from here 
						
						if(timecardHeaderRecord.get('clientType') == "VENUE") {
							if(timecardHeaderRecord.get('isVenueMaintCostcodeTime') == 1) {
								me.lookupReference('venueMaintenanceButton').setText(timecardHeaderRecord.get('venueMaintCostcodeValue'));
								me.lookupReference('venueHighMaintenanceColumn').setHeader("High " + timecardHeaderRecord.get('venueMaintCostcodeValue') + " Hours");
								me.lookupReference('venueConstructMaintenanceColumn').setHeader("Construction " + timecardHeaderRecord.get('venueMaintCostcodeValue'));
								me.lookupReference('venueRiggingMaintenanceColumn').setHeader("Rigging " + timecardHeaderRecord.get('venueMaintCostcodeValue'));
								me.lookupReference('venueBaseMaintenance100Column').setHeader("Base " + timecardHeaderRecord.get('venueMaintCostcodeValue') + "1X Hours");
								me.lookupReference('venueBaseMaintenance150Column').setHeader("Base " + timecardHeaderRecord.get('venueMaintCostcodeValue') + "1.5X Hours");
								me.lookupReference('venueBaseMaintenance200Column').setHeader("Base " + timecardHeaderRecord.get('venueMaintCostcodeValue')+ "2X Hours");
								me.lookupReference('venueMaintenanceButton').show();
							} else {
								me.lookupReference('venueMaintenanceButton').hide();
							}
							
							if(timecardHeaderRecord.get('isVenueLoadingTime') == 1) {
								me.lookupReference('venueLoadingButton').show();
								
							} else {
								me.lookupReference('venueLoadingButton').hide();
							}
							
							if(timecardHeaderRecord.get('isVenueJobTitleDaySplit') == 1) {
								me.lookupReference('daySplitButton').show();
							} else {
								me.lookupReference('daySplitButton').hide();
							}
							
						}
						
						if(timecardHeaderRecord.get('isHalfDayAllowed') == 1) {
							me.lookupReference('halfdayButton').show();
						} else {
							me.lookupReference('halfdayButton').hide();
						}
						
						//Day Grid buttons
						 	var statusFound = false;
					        var prodFound = false;
					        var workZoneFound = false;
					        var m2Found = false;
					    	var waiveMPFound = false;
					        var keyFound = false;
					        var halfFound = false;
					        var travelHoursFound = false;
					        var unpaidTravelHoursFound = false;
					        var setDismissalFound = false;
					        var travelTimesFound = false;
					        var mkupFound = false;
					        var ndbFound = false;
					        var locationFound = false;
					        var forceFound = false;
					        var forceHoursFound = false;
					        var walkingFound = false;
					        var graceFound = false;
					    	var waive150Found = false;
					    	var waiveNPFound = false;
					        var holidayFound = false;
					        var occFound = false;
					        var maintFound = false;
					        var loadingFound = false;
					        var daySplitFound = false;
					        var timecardDayList = timecardHeaderRecord.get('timecardDayList');
					        for (var i = 0; i < timecardDayList.length; i++) {
					        	 if(timecardHeaderRecord.get('isHalfDayAllowed') == 1) {
							        	holidayFound = true;
							        }
							        if(timecardHeaderRecord.get('isNonUnion') == 1) {
							        } else {
							        	//Only Unions can have half days 
							        	if(timecardHeaderRecord.get('isHalfDayAllowed') == 1) {
							        		if(timecardDayList[i].isHalfDay == 1) {
							        			halfFound = true;
							        		}
							        		
								        }
							        }
							        
							        if(timecardDayList[i].workStatus != null && timecardDayList[i].workStatus != "") {
							        	statusFound = true;
							        }
							        
					        }
					       
						
					},
					
					setPayLineInfoForCommercial : function (timecardHeaderRecord) {
						
					},
					
					showHideHolidayCols : function(timecardHeaderRecord) {
						var me = this;
						var holidayFound = false;
						var timecardDayList = timecardHeaderRecord.get('timecardDayList');
						for(var i= 0 ; i < timecardDayList.length; i++) {
							if(timecardDayList[i].isHoliday == 1) {
								holidayFound = true;
								break;
							}
						}
						 //If any Holidays found in Grid, then un-hide columns
				        if (holidayFound) {
				        	me.lookupReference('holidayColumn').show();
				        }
				        else {
				        	me.lookupReference('holidayColumn').hide();
				        }
					},
					
					getDayOfWeek : function (index) {
						var dayNames = ["","Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"];
						return dayNames[index];
					},
					
					isOpen : function() {
						var me = this;
						var headerBatchCombo = Ext.ComponentQuery.query('#headerBatchComboItemId')[0];
						var batchInformation = null;
						if(headerBatchCombo != undefined) {
							batchInformation = headerBatchCombo.getSelectedRecord();
						}
						if ((Permission.isUserAuthorized("PcWorkBatch" , null) ? "1" : "0") == "0") {
							return false;
						}
						
						var isOpen = false;
						var status = "";
						var isNegativeAdjustment = false;
						var isEtcBatch = false;
						if(me.crewTimecardData != null) {
							status = batchInformation.get('batchStatus');
					    	//isNegativeAdjustment = me.hourcardHeaderDetail.isNegativeAdjustment;
					    	isEtcBatch = batchInformation.get('isEtcBatch') == 1 ? true : false;
						} else {
							status = me.crewTimecardData.batchStatus;
						     //If the pay amount for the hourcard gross is negative
						    isNegativeAdjustment = me.crewTimecardData.isNegativeAdjustment == 1 ? true : false;
						}
						
						if((status != '') && status.length > 0 && (("open".startsWith(status.toLowerCase())) || (!Helper.isClientUser() && ((isEtcBatch == false && status.toLowerCase() == 'submitted') ||  status.toLowerCase() == 'inreview' )  )) && (!isNegativeAdjustment)) {
							 isOpen = true;
						}
						return isOpen;
					},
					
					loadDependentCombo : function(crewTimecardData) {
						var me = this;
						if(crewTimecardData.locationId != null) {
							var unionLocalStore = me.getStore('unionLocalComboList');
							unionLocalStore.getProxy().setExtraParams({
								'clientId' : Helper.getClientId(),
								'projectId' : Helper.getProjectId(),
								'locationId' : crewTimecardData.locationId != null ? crewTimecardData.locationId : 0, // batch location id,
								'contractType' : Helper.getCurrentProjectData().contractType, // based upon batch,
								'isHRCSchedules' : 0
							});
							unionLocalStore.load(function(records, operation, success) {
								if(success) {
									if(crewTimecardData.unionId !=  null) {
										var jobTitleStore = me.getStore('jobTitleComboList');
										jobTitleStore.getProxy().setExtraParams({
											'clientId' : Helper.getClientId(),
											'projectId' : Helper.getProjectId(),
											'locationId' : crewTimecardData.locationId, // batch location id,
											'contractType' : Helper.getCurrentProjectData().contractType, // based upon batch,
											'unionId' : crewTimecardData.unionId,// get union id based upon
											'isHRCSchedules' : 0
										});
										jobTitleStore.load(function(records, operation, success) {
											if(success) {
												if(crewTimecardData.hireLocationId !=  null) {
													var hireLocationStore = me.getStore('hireLocationComboList');
													hireLocationStore.getProxy().setExtraParams({
														'clientId' : Helper.getClientId(),
														'projectId' : Helper.getProjectId(),
														'locationId' : crewTimecardData.locationId, // batch location id,
														'unionId' : crewTimecardData.unionId// get union id based upon
													});
													hireLocationStore.load();
												} else {
													me.loadHeaderDetail(crewTimecardData);
												}
											}
										});
										//load work zones
										me.loadWorkZones(crewTimecardData.unionId);
										//load work status
										me.loadWorkStatus(crewTimecardData.unionId);
									} else {
										me.loadHeaderDetail(crewTimecardData);
									}
								}
							});
						} else {
							me.loadHeaderDetail(crewTimecardData);
						}
					},
					
					onWorkLocationSelect : function(combo, record) {
						var me = this;
						//load union locals
						me.loadUnionLocals(record.get('locationId'));
					},
					onUnionLocalSelect : function(combo, record) {
						var me = this;
						if(record.get('unionLocalId') > 0) {
							if(record.get('unionId') == "NON") {
								me.lookupReference('sickVacationButton').show();
							} else {
								me.lookupReference('sickVacationButton').hide();
								//hide the sick/vacation column and sick/vacation hours column
								me.lookupReference('sickOrVacationColumn').hide();
								me.lookupReference('sickOrVacationHoursColumn').hide();
							}
							
							if(record.get('isAllowOtPremium') == 1) {
								if(me.crewTimecardData.isUnlockCommOccPayRates != 0 
										&& me.crewTimecardData.unionId == record.get('unionId')
										&& me.crewTimecardData.occupationId == (me.lookupReference('jobTitleCombo').getSelectedRecord() != undefined ? me.lookupReference('jobTitleCombo').getSelectedRecord().get('contractUnionScheduleOccupationId') : '')
										&& parseFloat(me.crewTimecardData.negotiatedRate) > 0
								) {
									me.showOtPremReadOnly();
								} else {
									me.checkAndHideOrShowOtPrem(record);
								}
							} else {
								me.checkAndHideOrShowOtPrem(record);
							}
							
							if(Helper.isCommercialClient()) {
								var occupation = me.lookupReference('jobTitleCombo').getSelectedRecord();
								if(occupation) {
									if(occupation.get('isHideDriveTime') == 1) {
										me.lookupReference('hideDriveTimeButton').hide();
										if(!travelColsHidden) {
											me.lookupReference('driveTimeColumn').show();
										}
									} else {
										me.lookupReference('hideDriveTimeButton').show();
									}
								}
							}
							
						}
						
						me.checkAndSetRateUnits();
						/*if(me.crewTimecardData.timecardHeaderId < 1) {
							me.crewTimecardData.isRequiredHireLocation = 1;
						} else {
							if(me.crewTimecardData.isRequiredHireLocation != 1) {
								me.loadHirelocations(me.crewTimecardData.locationId, me.crewTimecardData.unionId);
							}
						}*/
						
						//load job titles
						me.loadJobTitles(me.lookupReference('workLocationCombo').getValue(), me.lookupReference('unionLocalCombo').getRawValue());
						//load hirelocation
						me.loadHirelocations(me.lookupReference('workLocationCombo').getValue(), me.lookupReference('unionLocalCombo').getRawValue());
						//load work zone combo
						me.loadWorkZones(me.lookupReference('unionLocalCombo').getRawValue());
						//load work status combo
						me.loadWorkStatus(me.lookupReference('unionLocalCombo').getRawValue());
					},
					
					checkAndSetRateUnits : function() {
						var me = this;
						if(me.crewTimecardData.clientType == "COMMERCIAL") {
							if(me.lookupReference('unionLocalCombo').getRawValue() == 'NON') {
								me.lookupReference('halfdayButton').hide();
								me.getStore('rateUnitComboList').filter('rateUnit', 'HOUR');
								if(me.lookupReference('rateUnitCombo').getValue() != "HOUR") {
									me.lookupReference('negotiatedRateField').show();
								}
								me.lookupReference('rateUnitCombo').setValue('HOUR');
								me.lookupReference('rateUnitCombo').hide();
								me.lookupReference('guaranteedHoursField').setValue('0.00');
								me.lookupReference('guaranteedHoursField').hide();
								me.hideOtPrem();
								
							} else {
								me.lookupReference('halfdayButton').show();
							}
						}
					},
					
					/**
					 * Show ot prem read only.
					 */
					showOtPremReadOnly : function() {
						var me = this;
						me.lookupReference('payPremiumOTCheckBox').setReadOnly(true);
						me.lookupReference('payPremiumOTCheckBox').disable();
						if(me.crewTimecardData.isPayPremiumOt == 1) {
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
					checkAndHideOrShowOtPrem : function (record) {
						var me = this;
						if(me.crewTimecardData.clientType == "COMMERCIAL"
						&& 	me.crewTimecardData.isIgnorePremiumOT == 0
						&& (!Helper.isClientUser() || (Helper.isClientUser() && Helper.getCurrentClientData().ignorePremiumOt == 2)) ) {
							if(me.lookupReference('unionLocalCombo').getSelectedRecord()) {
								if(me.lookupReference('unionLocalCombo').getSelectedRecord().get('isAllowOtPremium') == 1) {
									if(me.isUnlockCommOccPayRates != 0&& me.crewTimecardData.unionId == record.get('unionId')
											&& me.crewTimecardData.occupationId == (me.lookupReference('jobTitleCombo').getSelectedRecord() != undefined ? me.lookupReference('jobTitleCombo').getSelectedRecord().get('contractUnionScheduleOccupationId') : '')
											&& parseFloat(me.crewTimecardData.negotiatedRate) > 0) {
										me.showOtPremReadOnly();
									} else {
										me.lookupReference('payPremiumOTCheckBox').show();
										me.lookupReference('payPremiumOTCheckBox').setValue(1);
									}
								} else {
									me.hideOtPrem();
								}
							}
						} else {
							me.hideOtPrem();
						}
					},
					onJobTitleSelect : function(combo, record) {
						var me = this;
						if(record.get('isHideDriveTime') == 1) {
							me.lookupReference('hideDriveTimeButton').hide();
							if(!travelColsHidden) {
								me.lookupReference('driveTimeColumn').show();
							}
						} else {
							me.lookupReference('hideDriveTimeButton').show();
						}
					},
					onHalfdayBtnClick : function (btn, pressed) {
						
					},
					onDed2ndMealBtnClick : function (btn, pressed) {
											
					},
					onDriveTimeBtnClick : function (btn, pressed) {
											
					},
					onUnpaidTravelBtnClick : function (btn, pressed) {
											
					},
					onAdditionalJobTitleBtnClick : function (btn, pressed) {
											
					},
					onAdditionalWorkLocationBtnClick : function (btn, pressed) {
											
					},
					onStatusBtnClick : function (btn, pressed) {
											
					},
					onProdBtnClick : function (btn, pressed) {
											
					},
					onWorkZoneBtnClick : function (btn, pressed) {
											
					},
					onNDBBtnClick : function (btn, pressed) {
											
					},
					onGraceBtnClick : function (btn, pressed) {
											
					},
					onWalkingBtnClick : function (btn, pressed) {
											
					},
					onMealPenaltyBtnClick : function (btn, pressed) {
											
					},
					onTravelTimesBtnClick : function (btn, pressed) {
											
					},
					onKeysBtnClick : function (btn, pressed) {
											
					},
					onDaysBtnClick : function (btn, pressed) {
											
					},
					onMakeUpBtnClick : function (btn, pressed) {
											
					},
					onSagBtnClick : function (btn, pressed) {
						
					},
					onCPJNBtnClick : function (btn, pressed) {
											
					},
					onMaintenanceBtnClick : function (btn, pressed) {
											
					},
					onTruckLoadingBtnClick : function (btn, pressed) {
											
					},
					onJobTitleBtnClick : function (btn, pressed) {
											
					},
					onDaySplitBtnClick : function (btn, pressed) {
						
					},
					onAdditionalWorkLocationBtnClick : function (btn, pressed) {
											
					},
					
					//Navigation buttons handler
					onFirstBtnClick : function (btn) {
						
					},
					onPrevBtnClick : function (btn) {
						
					},
					onFlaggedBtnClick : function (btn) {
						
					},
					onNoTimecardBtnClick : function (btn) {
						
					},
					onNextBtnClick : function (btn) {
						
					},
					onLastBtnClick : function (btn) {
						
					},
					onSaveTkBtnClick : function (btn) {
						
					},
					onAllocationPrintBtnClick : function (btn) {
						
					},
					//feature buttons handler
					onPrintBtnClick : function (btn) {
						
					},
					onComputeAndSaveClick : function (btn) {
						
					},
					onReimbursementsBtnClick : function (btn) {
						
					},
					onRefreshBtnClick : function (btn) {
						
					},
					onSaveOnlyBtnClick : function (btn) {
						
					},
					onTotalsBtnClick : function (btn) {
						
					},
					onDetailsBtnClick : function (btn) {
						
					},
					onRulesBtnClick : function (btn) {
						
					},
					onOverrideBtnClick : function (btn) {
						
					},
					onSplitPercentBtnClick : function (btn) {
						
					},
					onSplitUnitsBtnClick : function (btn) {
						
					},
					onFringesBtnClick : function (btn) {
						
					},
					onRecalcFringesBtnClick : function (btn) {
						
					},
					onDeductionsBtnClick : function (btn) {
						
					},
					onAllocationsBtnClick : function (btn) {
						
					},
					onSickVacationBtnClick : function (btn) {
						
					},
					onHelpBtnClick : function (btn) {
						
					},
					onDuplicateEmployeeToFollowingWeekBtnClick : function (btn) {
						
					},
					onInputNextTimecardBtnClick : function (btn) {
						
					},
					onDuplicateEmployeeAndTimesToFollowingWeekBtnClick : function (btn) {
						
					},
					onRetainTimesForNextTimecardBtnClick : function (btn) {
						
					}
					
					
					
				});
