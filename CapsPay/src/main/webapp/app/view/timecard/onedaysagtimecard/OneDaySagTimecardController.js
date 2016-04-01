/*
 * Crew Timecard  viewController
 * @author kshahu
 * */

Ext.define('CapsPay.view.timecard.onedaysagtimecard.OneDaySagTimecardController', {
					extend : 'Ext.app.ViewController',
					alias : 'controller.onedaysagtimecard-viewctrl',
					requires : ['Ext.data.Store', 'CapsPay.view.timecard.expense.Expense',
					            'CapsPay.view.timecard.RulesWindow' ,
					            'CapsPay.view.timecard.deduction.Deduction',
					            'CapsPay.view.timecard.fringe.Fringe'
					            ],
					            
					timecardController : null,
					sagTimecardData : null,
					isNonUnion : 0,
					
		            loadSagOrExtraExistingTimecard : function(timecardHeaderId, timecardType) {
		            	
		            },
		            
		            /*
					 * returns true if the passed status is 'Open'
					 */
		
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
						if(me.sagTimecardData != null) {
							status = batchInformation.get('batchStatus');
					    	isNegativeAdjustment = me.sagTimecardData.isNegativeAdjustment;
					    	isEtcBatch = batchInformation.get('isEtcBatch') == 1 ? true : false;
						} else {
							status = me.sagTimecardData.batchStatus;
						     //If the pay amount for the hourcard gross is negative
						    isNegativeAdjustment = me.sagTimecardData.isNegativeAdjustment == 1 ? true : false;
						}
						
						if((status != '') && status.length > 0 && (("open".startsWith(status.toLowerCase())) || (!Helper.isClientUser() && ((isEtcBatch == false && status.toLowerCase() == 'submitted') ||  status.toLowerCase() == 'inreview' )  )) && (!isNegativeAdjustment)) {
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
						var params = {'eorId' : eorId, 'searchType' : searchType, 'searchBy' : ''};
						if(searchType == "SSN") {
							var ssn = me.lookupReference('txtSSN').getValue();
							ssn = ssn.replace(/-/g, "");
							var regExp = /^\d{9}$/;
							if(!regExp.test(ssn)) {
								Helper.showMessage('Invalid Search', "Search must be a valid SSN with 9 digits.", null, Ext.MessageBox.INFO);
								me.lookupReference('txtSSN').focus();
								return ;
							}
							params.searchBy = ssn;
							me.getEorEmployeeList(params, ssn);
						}
					},
					getEorEmployeeList : function(params, ssn) {
						var me = this;
						var eorEmployeeSearchList = me.getStore('eorEmpolyeeSearchList');
						eorEmployeeSearchList.getProxy().setExtraParams(params);
						eorEmployeeSearchList.load(function(records,operation,success) {
							if (success) {
								Ext.MessageBox.hide();
								if (eorEmployeeSearchList.getCount() == 0) {
									Helper.showMessage('No Employee','No Employee with this SSN ' + ssn  + '.',null,Ext.MessageBox.ERROR);
									me.lookupReference('txtSSN').focus();
								} else if(eorEmployeeSearchList.getCount() == 1) {
									var selectedRecord = eorEmployeeSearchList.getAt(0);
									//populate the defaults for this employee
									me.getSagTimecardDefaultsSettingBySsn(selectedRecord);
								}
							}
							
						});
					},
					
					getSagTimecardDefaultsSettingBySsn : function(selectedRecord) {
						var me = this;
						try {
							Helper.showProgressWin('Loading...','Please wait...');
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
							var storeObject = Helper.getStoreObject("oneDaySagTimecardController/getTimecardDefaultsSettingBySsn", 'CapsPay.model.timecard.CrewTimecard', extraParams, false);
							storeObject.load(function(records, operation, success) {
								if(success) {
									Ext.MessageBox.hide();
									if(operation._response.responseText != "") {
										var sagTimecardData = Ext.decode(operation._response.responseText);
										me.sagTimecardData = sagTimecardData;
										//load crew timecard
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
					
					loadTimecard : function(sagTimecardData, request) {
						var me = this;/*
						//enable fields and button
						me.enableDisableFields(false);*/
						//load header detail
						//me.loadDependentCombo(crewTimecardData, request);
						me.loadDetail(sagTimecardData, request);
						
					},
					
					loadDetail :  function(sagTimecardData, request) {
						var me = this;
						if(me.isOpen()) {
							me.lookupReference('saveOnlyButton').enable();
							me.lookupReference('computeAndSaveButton').enable();
							me.lookupReference('inputNextTimecardButton').enable();
							me.lookupReference('retainTimesForNextTimecardButton').enable();
							if(sagTimecardData.timecardHeaderId != null && sagTimecardData.timecardHeaderId > 0) {
								me.lookupReference('duplicateEmployeeToFollowingdayButton').enable();
								me.lookupReference('duplicateEmployeeAndTimesToFollowingday').enable();
							} else {
								me.lookupReference('duplicateEmployeeToFollowingdayButton').disable();
								me.lookupReference('duplicateEmployeeAndTimesToFollowingday').disable();
							}
						} else {
							//Don't allow any changes if Batch not in "Open" Status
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
						if(Helper.getCurrentClientData().isForceNoFringeCalc == 1) {
							me.lookupReference('fringesButton').disable();
						}
						
						//load combos
						me.loadCombos(sagTimecardData);
						// load form
						var  oneDaySagRecord = Ext.create('Ext.data.Model');
						Ext.apply(oneDaySagRecord.data, sagTimecardData);
						me.lookupReference('oneDaySagVoucherForm').loadRecord(oneDaySagRecord);
						
						//load detail
						me.lookupReference('workLocationField').setValue(Ext.util.Format.ellipsis( oneDaySagRecord.get('workLocation'), 30));
						var unionLocalStore = me.getStore('unionLocalComboList');
						var unionLocalRecord = unionLocalStore.findRecord('unionId', oneDaySagRecord.get('unionId'));
						if(unionLocalRecord != null) {
							if(unionLocalRecord.get('isNonUnion') == 1) {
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
						if( oneDaySagRecord.get('clientType').toUpperCase() == "COMMERCIAL") {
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
					
					loadCombos : function(sagTimecardData) {
						var me = this;
						//load union local Combos
						if(sagTimecardData.unionLocalList.length > 0) {
							me.lookupReference('unionLocalCombo').getStore().loadData(sagTimecardData.unionLocalList);
						}
						//load occupation Combos
						if(sagTimecardData.workStatusList.length > 0) {
							me.lookupReference('workStatusCombo').getStore().loadData(sagTimecardData.workStatusList);
						}
						//load work status Combos
						if(sagTimecardData.occupationList.length > 0) {
							me.lookupReference('jobTitleCombo').getStore().loadData(sagTimecardData.occupationList);
						}
					},
					
					onUnionLocalSelect : function(combo, record) {
						var me = this;
						if(record.get('isNonUnion') == 1) {
							me.isNonUnion = 1;
							me.lookupReference('dailyPayField').setFieldLabel('Hourly Pay');
							me.lookupReference('guaranteeHoursField').hide();
						} else {
							me.isNonUnion = 0;
							me.lookupReference('dailyPayField').setFieldLabel('Daily Pay');
							me.lookupReference('guaranteeHoursField').show();
						}
						
						//load job Titles
						me.loadJobTitles(me.sagTimecardData.locationId, record.get('unionId'));
						
					},
/*					
					loadDependentCombo : function(crewTimecardData, request) {
						var me = this;
						try {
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
													// this line is used to set the Job title if schedule occupation is does not match
													var jobTitleExists = jobTitleStore.findRecord('occupationCode', crewTimecardData.occupationCode);
													if(jobTitleExists == null) {
														var jobTitleExists = jobTitleStore.findRecord('description', crewTimecardData.jobTitle);
														if(jobTitleExists != null) {
															crewTimecardData.occupationCode = jobTitleExists.get('occupationCode');
														} else {
															var jobTitleExists = jobTitleStore.findRecord('occupationCode', crewTimecardData.occupationCode);
															if(jobTitleExists != null) {
																crewTimecardData.occupationCode = jobTitleExists.get('occupationCode');
															}
														}
													}
													
													//me.loadHeaderDetail(crewTimecardData, request);
													
												}
											});
											
											//load work status
											me.loadWorkStatus(crewTimecardData.unionId);
											
											
											
										} else {
											//me.loadHeaderDetail(crewTimecardData, request);
										}
									}
								});
							} else {
								//me.loadHeaderDetail(crewTimecardData, request);
							}
						} catch (e) {
						 Ext.log.error(me.$className + ': Unhandled Exception: ', e.description || e.message);
						 throw e;
						}
						
						
					},*/
					
					loadUnionLocals : function(locationId) {
						var me = this;
						if(me.lookupReference('unionLocalCombo')) {
							me.lookupReference('unionLocalCombo').reset();
						}
						if(me.lookupReference('jobTitleCombo')) {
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
						if(me.lookupReference('jobTitleCombo')) {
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
							'unionId' :  unionId
						});
						workStatusStore.load();
					},
					
					isValidContent : function() {
						if(me.lookupReference('startOfWeekField').getRawValue().length < 1 ) {
							Helper.showMessage('Error', "You must enter a work date", null, Ext.MessageBox.ERROR);
							me.lookupReference('startOfWeekField').focus();
							return false;
						}
						if(me.lookupReference('unionLocalCombo').getRawValue().length < 1 ) {
							Helper.showMessage('Error', "You must select a Local Union", null, Ext.MessageBox.ERROR);
							me.lookupReference('unionLocalCombo').focus();
							return false;
						}
						if(Ext.isEmpty(me.lookupReference('jobTitleCombo').getRawValue()) || me.lookupReference('jobTitleCombo').getRawValue().length < 2 ) {
							Helper.showMessage('Error', "You must select a Job Title", null, Ext.MessageBox.ERROR);
							me.lookupReference('jobTitleCombo').focus();
							return false;
						}
						if(me.lookupReference('dailyPayField').getRawValue().length < 1 ) {
							Helper.showMessage('Error', "You must enter the daily pay rate", null, Ext.MessageBox.ERROR);
							me.lookupReference('dailyPayField').focus();
							return false;
						}
						if(me.isNonUnion == 0 && me.getFloatValue(me.lookupReference('guaranteeHoursField').getValue()) <= 0 ) {
							Helper.showMessage('Error', "You must enter the guaranteed hours", null, Ext.MessageBox.ERROR);
							me.lookupReference('guaranteeHoursField').focus();
							return false;
						}
												
						var workStatusRecord = me.lookupReference('workStatusCombo').getSelectedRecord();
						if(workStatusRecord != null) {
							if("Work" == workStatusRecord.get('workStatus') || "HOA" == workStatusRecord.get('workStatus')) {
								if(me.lookupReference('workStartingTimeField').getRawValue().length < 1 ) {
									Helper.showMessage("Error", "You must enter a starting time", null, Ext.MessageBox.ERROR);
									me.lookupReference('workStartingTimeField').focus();
									return false;
								}
								if(me.lookupReference('workEndTimeField').getRawValue().length < 1 ) {
									Helper.showMessage("Error", "You must enter a dismissal time", null, Ext.MessageBox.ERROR);
									me.lookupReference('workEndTimeField').focus();
									return false;
								}
								if(me.getFloatValue(me.lookupReference('workEndTimeField').getValue()) <=  me.getFloatValue(me.lookupReference('workStartingTimeField').getValue()) ) {
									Helper.showMessage("Error", "The dismissal time must be after the starting time", null, Ext.MessageBox.ERROR);
									me.lookupReference('workStartingTimeField').focus();
									return false;
								}
							}
							
							if("HOL" == workStatusRecord.get('workStatus') || "HOLNOPAY" == workStatusRecord.get('workStatus') || "HOLPAY" == workStatusRecord.get('workStatus')) {
								if(!me.lookupReference('holidayField').getValue()) {
									Helper.showMessage("Error", "You can only use Work Status "+workStatusRecord.get('workStatusDescription')+ " on Holidays", null, Ext.MessageBox.ERROR);
									me.lookupReference('workStatusCombo').focus();
									return false;
								}
							}
							
							if("HOL" == workStatusRecord.get('workStatus') || "HOLNOPAY" == workStatusRecord.get('workStatus') || "HOLPAY" == workStatusRecord.get('workStatus')) {
								if(me.getFloatValue(me.lookupReference('workStartingTimeField').getValue()) > 0
									|| me.getFloatValue(me.lookupReference('travelStartBeforeWorkField').getValue()) > 0
									|| me.getFloatValue(me.lookupReference('travelFinishBeforeWorkField').getValue()) > 0
									|| me.getFloatValue(me.lookupReference('travelStartAfterWorkField').getValue()) > 0
									|| me.getFloatValue(me.lookupReference('travelFinishAfterWorkField').getValue()) > 0
									|| me.getFloatValue(me.lookupReference('ndbStartField').getValue()) > 0
									|| me.getFloatValue(me.lookupReference('ndbEndField').getValue()) > 0
									|| me.getFloatValue(me.lookupReference('meal1StartField').getValue()) > 0
									|| me.getFloatValue(me.lookupReference('meal1FinishField').getValue()) > 0
									|| me.getFloatValue(me.lookupReference('meal2StartField').getValue()) > 0
									|| me.getFloatValue(me.lookupReference('meal2FinishField').getValue()) > 0
									|| me.getFloatValue(me.lookupReference('workEndTimeField').getValue()) > 0
								) {
									Helper.showMessage("Error", "You must not enter any times for unworked holidays", null, Ext.MessageBox.ERROR);
									me.lookupReference('workStartingTimeField').focus();
									return false;
								}
							}
							
						}
						
						if(me.lookupReference('meal1StartField').getRawValue().length > 0 || me.lookupReference('meal1FinishField').getRawValue().length > 0) {
							if(me.lookupReference('meal1StartField').getRawValue().length < 1) {
								Helper.showMessage("Error", "You must enter a meal 1 start time", null, Ext.MessageBox.ERROR);
								me.lookupReference('meal1StartField').focus();
								return false;
							}
							if(me.lookupReference('meal1FinishField').getRawValue().length < 1) {
								Helper.showMessage("Error", "You must enter a meal 1 end time", null, Ext.MessageBox.ERROR);
								me.lookupReference('meal1FinishField').focus();
								return false;
							}
							if(me.getFloatValue(me.lookupReference('meal1FinishField').getValue()) <= me.getFloatValue(me.lookupReference('meal1StartField').getValue())) {
								Helper.showMessage("Error", "The meal 1 end time must be after the meal 1 start time", null, Ext.MessageBox.ERROR);
								me.lookupReference('meal1FinishField').focus();
								return false;
							}
							if(me.getFloatValue(me.lookupReference('meal1StartField').getValue()) > 0 && me.getFloatValue(me.lookupReference('meal1StartField').getValue()) < me.getFloatValue(me.lookupReference('workStartingTimeField').getValue())) {
								Helper.showMessage("Error", "The meal 1 start time must be after the work start time", null, Ext.MessageBox.ERROR);
								me.lookupReference('meal1StartField').focus();
								return false;
							}
							if(me.getFloatValue(me.lookupReference('meal1FinishField').getValue()) > me.getFloatValue(me.lookupReference('workEndTimeField').getValue())) {
								Helper.showMessage("Error", "The meal 1 end time must be before the work end time", null, Ext.MessageBox.ERROR);
								me.lookupReference('meal1FinishField').focus();
								return false;
							}
						}
						
						if(me.lookupReference('meal2StartField').getRawValue().length > 0 || me.lookupReference('meal2FinishField').getRawValue().length > 0) {
							if(me.getFloatValue(me.lookupReference('meal1StartField').getValue()) == 0 || me.getFloatValue(me.lookupReference('meal1FinishField').getValue()) == 0) {
								Helper.showMessage("Error", "You must enter a meal 1 if a meal 2 is present", null, Ext.MessageBox.ERROR);
								me.lookupReference('meal1StartField').focus();
								return false;
							}
							if(me.lookupReference('meal2StartField').getRawValue().length < 1) {
								Helper.showMessage("Error", "You must enter a meal 2 start time", null, Ext.MessageBox.ERROR);
								me.lookupReference('meal2StartField').focus();
								return false;
							}
							if(me.lookupReference('meal2FinishField').getRawValue().length < 1) {
								Helper.showMessage("Error", "You must enter a meal 2 end time", null, Ext.MessageBox.ERROR);
								me.lookupReference('meal2FinishField').focus();
								return false;
							}
							if(me.getFloatValue(me.lookupReference('meal2FinishField').getValue()) <= me.getFloatValue(me.lookupReference('meal2StartField').getValue())) {
								Helper.showMessage("Error", "The meal 2 end time must be after the meal 2 start time", null, Ext.MessageBox.ERROR);
								me.lookupReference('meal2FinishField').focus();
								return false;
							}
							if(me.getFloatValue(me.lookupReference('meal2StartField').getValue()) > 0 && me.getFloatValue(me.lookupReference('meal2StartField').getValue()) <= me.getFloatValue(me.lookupReference('meal1FinishField').getValue())) {
								Helper.showMessage("Error", "The meal 2 start time must be after the Meal 1 end time", null, Ext.MessageBox.ERROR);
								me.lookupReference('meal2StartField').focus();
								return false;
							}
							if(me.getFloatValue(me.lookupReference('meal2StartField').getValue()) > 0 && me.getFloatValue(me.lookupReference('meal2StartField').getValue()) < me.getFloatValue(me.lookupReference('workStartingTimeField').getValue())) {
								Helper.showMessage("Error", "The meal 2 start time must be after the work start time", null, Ext.MessageBox.ERROR);
								me.lookupReference('meal2StartField').focus();
								return false;
							}
							if(me.getFloatValue(me.lookupReference('meal2FinishField').getValue()) > me.getFloatValue(me.lookupReference('workEndTimeField').getValue())) {
								Helper.showMessage("Error", "The meal 2 end time must be before the work end time", null, Ext.MessageBox.ERROR);
								me.lookupReference('meal2FinishField').focus();
								return false;
							}
						}
						
						if(me.lookupReference('ndbStartField').getRawValue().length > 0 || me.lookupReference('ndbEndField').getRawValue().length > 0) {
							if(me.lookupReference('ndbStartField').getRawValue().length < 1) {
								Helper.showMessage("Error", "You must enter an NDB start time", null, Ext.MessageBox.ERROR);
								me.lookupReference('ndbStartField').focus();
								return false;
							}
							if(me.lookupReference('ndbEndField').getRawValue().length < 1) {
								Helper.showMessage("Error", "You must enter an NDB end time", null, Ext.MessageBox.ERROR);
								me.lookupReference('ndbEndField').focus();
								return false;
							}
							if(me.getFloatValue(me.lookupReference('ndbEndField').getValue()) <= me.getFloatValue(me.lookupReference('ndbStartField').getValue())) {
								Helper.showMessage("Error", "The NDB end time must be after the NDB start time", null, Ext.MessageBox.ERROR);
								me.lookupReference('ndbEndField').focus();
								return false;
							}
						}
						
						if(me.lookupReference('travelStartBeforeWorkField').getRawValue().length > 0 || me.lookupReference('travelFinishBeforeWorkField').getRawValue().length > 0) {
							if(me.lookupReference('travelStartBeforeWorkField').getRawValue().length < 1) {
								Helper.showMessage("Error", "You must enter a 'travel before work' start time", null, Ext.MessageBox.ERROR);
								me.lookupReference('travelStartBeforeWorkField').focus();
								return false;
							}
							if(me.getFloatValue(me.lookupReference('travelFinishBeforeWorkField').getValue()) > 0 && me.getFloatValue(me.lookupReference('travelFinishBeforeWorkField').getValue()) <= me.getFloatValue(me.lookupReference('travelStartBeforeWorkField').getValue())) {
								Helper.showMessage("Error", "The 'travel before work' end time must be after the 'travel before work' start time", null, Ext.MessageBox.ERROR);
								me.lookupReference('travelFinishBeforeWorkField').focus();
								return false;
							}
							if(me.getFloatValue(me.lookupReference('travelStartBeforeWorkField').getValue()) > 0 && me.getFloatValue(me.lookupReference('workStartingTimeField').getValue()) <= me.getFloatValue(me.lookupReference('travelStartBeforeWorkField').getValue())) {
								Helper.showMessage("Error", "The 'travel before work' start time must be before the work start time", null, Ext.MessageBox.ERROR);
								me.lookupReference('travelStartBeforeWorkField').focus();
								return false;
							}
							if(me.getFloatValue(me.lookupReference('travelFinishBeforeWorkField').getValue()) > 0 && me.getFloatValue(me.lookupReference('workStartingTimeField').getValue()) < me.getFloatValue(me.lookupReference('travelFinishBeforeWorkField').getValue())) {
								Helper.showMessage("Error", "The 'travel before work' end time must be before or equal to the work start time", null, Ext.MessageBox.ERROR);
								me.lookupReference('travelFinishBeforeWorkField').focus();
								return false;
							}
						}
						
						if(me.lookupReference('travelStartAfterWorkField').getRawValue().length > 0 || me.lookupReference('travelFinishAfterWorkField').getRawValue().length > 0) {
							if(me.lookupReference('travelFinishAfterWorkField').getRawValue().length < 1) {
								Helper.showMessage("Error", "You must enter a 'travel after work' end time", null, Ext.MessageBox.ERROR);
								me.lookupReference('travelFinishAfterWorkField').focus();
								return false;
							}
							if(me.getFloatValue(me.lookupReference('travelStartAfterWorkField').getValue()) > 0 && me.getFloatValue(me.lookupReference('travelFinishAfterWorkField').getValue()) <= me.getFloatValue(me.lookupReference('travelStartAfterWorkField').getValue())) {
								Helper.showMessage("Error", "The 'travel after work' start time must be before the 'travel after work' end time", null, Ext.MessageBox.ERROR);
								me.lookupReference('travelStartAfterWorkField').focus();
								return false;
							}
							if(me.getFloatValue(me.lookupReference('travelStartAfterWorkField').getValue()) > 0 && me.getFloatValue(me.lookupReference('travelStartAfterWorkField').getValue()) < me.getFloatValue(me.lookupReference('workEndTimeField').getValue())) {
								Helper.showMessage("Error", "The 'travel after work' start time must be after or equal to the work dismissal time", null, Ext.MessageBox.ERROR);
								me.lookupReference('travelStartAfterWorkField').focus();
								return false;
							}
							if(me.getFloatValue(me.lookupReference('travelFinishAfterWorkField').getValue()) > 0 && me.getFloatValue(me.lookupReference('travelFinishAfterWorkField').getValue()) <= me.getFloatValue(me.lookupReference('workEndTimeField').getValue())) {
								Helper.showMessage("Error", "The 'travel after work' end time must be after the work dismissal time", null, Ext.MessageBox.ERROR);
								me.lookupReference('travelStartAfterWorkField').focus();
								return false;
							}
						}
						
						return true;
					},
					
					getFloatValue : function(value) {
						if(Ext.isEmpty(value)) {
							return 0;
						} else {
							return parseFloat(value);
						}
						
					}
					
					
				});
