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
						workLocationStore.load();
						// load client production job number combo
						var clientProdJobNumberStore = me.getStore('clientProductionJobNumberComboList');
						clientProdJobNumberStore.getProxy().setExtraParams({
							'clientId' : Helper.getClientId(),
							'projectId' :  Helper.getProjectId(),
							'batchId' : Helper.getBatchId()
						});
						clientProdJobNumberStore.load();
						
						//load union local combo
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
						hireLocationStore.load();
						
					},
					
					onEmployeeSelect : function(view, selectedRecord, item, index, event) {
						var me = this;
						//this.lookupReference('eorEmployeeSearchList').setValue(selectedRecord.get('firstName'));
						/*var me = this;
						me.lookupReference('employeePanel').loadRecord(selectedRecord);*/
						me.getCrewTimecardDefaultsSettingBySsn(selectedRecord);
					},
					
					getCrewTimecardDefaultsSettingBySsn : function(selectedRecord) {
						/*var me = this;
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
						me.hourcardHeaderDetail.set('corporationName', selectedRecord.get('corporationName'));*/
						//me.loadEmployeeSearchData(me.hourcardHeaderDetail);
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
									//Ext.apply(me.hourcardHeaderDetail.data, hourcardHeader);
									//me.loadHourcardDetailFromSSN(hourcardHeader);
									me.loadCrewTimecard(crewTimecardData);
								}
								
							}
						});
					},
					
					loadCrewTimecard : function(crewTimecardData) {
						//timecardHeaderPanel
						var me = this;
						//load timecard day data
						me.getStore('timecardDayList').loadData(crewTimecardData.timecardDayList);
					},
					
					/*loadEmployeeSearchData : function(hourcardHeader) {
						var me = this;
						me.getEmployeeDetailsBySsn(hourcardHeader.get('eorId'), hourcardHeader.get('clientId'),hourcardHeader.get('projectId'),hourcardHeader.get('batchId'),hourcardHeader.get('ssn'),hourcardHeader.get('eorEmployeeId'),hourcardHeader.get('timecardHeaderId'));
					},
					getEmployeeDetailsBySsn : function(eorId, clientId, projectId, batchId, ssn, eorEmployeeId, timecardHeaderId) {
						var me = this;
						var extraParams = {
								'eorId' : eorId,
								'clientId' : clientId,
								'projectId' : projectId,
								'batchId' : batchId,
								'ssn' : ssn,
								'eorEmployeeId' : eorEmployeeId,
								'timecardHeaderId' : timecardHeaderId
						};
						var storeObject = Helper.getStoreObject("hourTimecardController/getEmployeeDetailsBySSN", 'CapsPay.model.timecard.HourTimecard', extraParams, false);
						storeObject.load(function(records, operation, success) {
							if(success) {
								if(operation._response.responseText != "") {
									var hourcardHeader = Ext.decode(operation._response.responseText);
									Ext.apply(me.hourcardHeaderDetail.data, hourcardHeader);
									//me.loadHourcardDetailFromSSN(hourcardHeader);
								}
								
							}
						});
					},*/
					
					onUnionLocalSelect : function(combo, record) {
						
					},
					onJobTitleSelect : function(combo, record) {
						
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
