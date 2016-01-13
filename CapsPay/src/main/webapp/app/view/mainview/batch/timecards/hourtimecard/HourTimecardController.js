/*
 * Hour Timecard  viewController
 * @author kshahu
 * */

Ext.define('CapsPay.view.mainview.batch.timecards.hourtimecard.HourTimecardController',{
					extend : 'Ext.app.ViewController',
					alias : 'controller.batch-hourtimecard-viewctrl',
					requires : ['CapsPay.view.mainview.batch.timecards.hourtimecard.EorEmployeeSearch',
					            'CapsPay.view.mainview.batch.timecards.hourtimecard.Fringe',
					            'CapsPay.view.mainview.batch.timecards.hourtimecard.Deduction',
					            'CapsPay.view.mainview.batch.timecards.hourtimecard.PayTypeSearchWindow'
					            ],
					currentClientData : null,
					currentProjectData : null,
					loginData : null,
					currentPaycard : null,
					onFirstBtnClick : function() {
						var me = this;
						me.fetchHourTimecardFromBatch("first");
					},
					
					fetchHourTimecardFromBatch : function(type) {
						Helper.showProgressWin('Loading...','Please wait...');
						var me = this;
						var hourcardList = me.getStore('hourTimecardList');
						hourcardList.getProxy().setExtraParams({
							'userId' : sessionStorage.getItem("tc_userId"),
							//'securedToken' : localStorage.getItem('securedToken'),
							'batchNumber' : sessionStorage.getItem("tc_batchNumber"),
							'paycardId' : sessionStorage.getItem("tc_payCardId"),
							'lastName' : "",
							'firstName' : "",
							'ssn' : "",
							'startOfWeek' : "",
							'type' : type
						});
						hourcardList.load(function(records, operation, success){
							if(success) {
								Ext.MessageBox.hide();
							}
						});
					},
					onPrevBtnClick : function() {
						var me = this;
						me.fetchHourTimecardFromBatch("prev");
					},
					onNextBtnClick : function() {
						var me = this;
						me.fetchHourTimecardFromBatch("next");
					},
					onLastBtnClick : function() {
						var me = this;
						me.fetchHourTimecardFromBatch("last");
					},
					onHourCardRetainBtnClick : function() {
						// write code  here to retain the hour timecard
						var me = this;
						me.showEmployeeSearchWindow(true);
					},
					onHourCardRemoveBtnClick : function() {
						// write code  here to remove the hour timecard
						var me = this;
						me.showEmployeeSearchWindow(true);
					},
					onContractNameSelect : function() {
					},
					onUnionLocalSelect : function() {
					},
					onScheduleSelect : function() {
					},
					onJobTitleSelect : function() {
					},
					loadComboStore : function() {
						
					},
					onHideRateChange : function() {
						//alert('onHideRateChange');
					},
					onOverrideSickTimeHoursChange : function() {
						//alert('onOverrideSickTimeHoursChange');
					},
					onFindPayTypeBtnClick : function() {
						var me = this;
						me.showPayTypeSearchWindow();
					},
					onOverrideAmountChange : function() {
						//alert('onOverrideAmountChange');
					},
					onSaveAsNewBtnClick : function() {
						//alert('onSaveAsNewBtnClick');
						var me = this;
						me.saveAsNewHourcardGross();
					},
					saveAsNewHourcardGross : function() {
						var me = this;
						var form = me.lookupReference('hourcardForm');
						if(me.isValidContent() && form.isValid()) {
							var hourcradGross = Ext.create('CapsPay.model.timecard.HourTimecard');
							 if(me.lookupReference('workLocationCombo').getSelectedRecord()) {
								 hourcradGross.set('geocode' , me.lookupReference('workLocationCombo').getSelectedRecord().get('geocode'));
								 hourcradGross.set('workLocation' , me.lookupReference('workLocationCombo').getSelectedRecord().get('locationCode'));
							 }
							 if(me.lookupReference('contractCombo').getSelectedRecord()) {
								 hourcradGross.set('contractName' , me.lookupReference('contractCombo').getSelectedRecord().get('contractName'));
								 hourcradGross.set('contractType' , me.lookupReference('contractCombo').getSelectedRecord().get('contractType'));
							 }
							 if(me.lookupReference('unoinLocalCombo').getSelectedRecord()) {
								 hourcradGross.set('unionId' , me.lookupReference('unoinLocalCombo').getSelectedRecord().get('unionId'));
							 }
							 if(me.lookupReference('jobTitleCombo').getSelectedRecord()) {
								 hourcradGross.set('occupationDescription' , me.lookupReference('jobTitleCombo').getSelectedRecord().get('description'));
								 hourcradGross.set('occupationCode' , me.lookupReference('jobTitleCombo').getSelectedRecord().get('occupationCode'));
							 }
							 if(me.lookupReference('clientProdJobNumberCombo').getSelectedRecord()) {
								 hourcradGross.set('productionJobNumber' , me.lookupReference('clientProdJobNumberCombo').getSelectedRecord().get('productionJobNumber'));
							 }
							 if(me.lookupReference('workZoneCombo').getSelectedRecord()) {
								 hourcradGross.set('workZone' , me.lookupReference('workZoneCombo').getSelectedRecord().get('workZone'));
							 }
							 if(me.lookupReference('workStatusCombo').getSelectedRecord()) {
								 hourcradGross.set('workStatus' , me.lookupReference('workStatusCombo').getSelectedRecord().get('workStatus'));
							 }
							
							Ext.apply(hourcradGross.data, form.getValues());
							me.lookupReference('hourcardGrid').getStore().add(hourcradGross);
						}
					},
					isValidContent : function() {
						var me = this;
						/*if(me.currentPaycard.tk1Req != null && me.currentPaycard.tk1Req == 1 && Ext.isEmpty(me.lookupReference('tk1').getValue())) {
							return me.checkRequiredTrackingKey(me.currentPaycard.tk1Name, me.lookupReference('tk1'));
						}
						if(me.currentPaycard.tk2Req != null && me.currentPaycard.tk2Req == 1 && Ext.isEmpty(me.lookupReference('tk2').getValue())) {
							return me.checkRequiredTrackingKey(me.currentPaycard.tk2Name, me.lookupReference('tk2'));
						}
						if(me.currentPaycard.tk3Req != null && me.currentPaycard.tk3Req == 1 && Ext.isEmpty(me.lookupReference('tk3').getValue())) {
							return me.checkRequiredTrackingKey(me.currentPaycard.tk3Name, me.lookupReference('tk3'));
						}
						if(me.currentPaycard.tk4Req != null && me.currentPaycard.tk4Req == 1 && Ext.isEmpty(me.lookupReference('tk4').getValue())) {
							return me.checkRequiredTrackingKey(me.currentPaycard.tk4Name, me.lookupReference('tk4'));
						}
						if(me.currentPaycard.tk5Req != null && me.currentPaycard.tk5Req == 1 && Ext.isEmpty(me.lookupReference('tk5').getValue())) {
							return me.checkRequiredTrackingKey(me.currentPaycard.tk2Name, me.lookupReference('tk5'));
						}
						if(me.currentPaycard.tk6Req != null && me.currentPaycard.tk6Req == 1 && Ext.isEmpty(me.lookupReference('tk6').getValue())) {
							return me.checkRequiredTrackingKey(me.currentPaycard.tk6Name, me.lookupReference('tk6'));
						}
						if(me.currentPaycard.tk7Req != null && me.currentPaycard.tk7Req == 1 && Ext.isEmpty(me.lookupReference('tk7').getValue())) {
							return me.checkRequiredTrackingKey(me.currentPaycard.tk7Name, me.lookupReference('tk7'));
						}
						if(me.currentPaycard.tk8Req != null && me.currentPaycard.tk8Req == 1 && Ext.isEmpty(me.lookupReference('tk8').getValue())) {
							return me.checkRequiredTrackingKey(me.currentPaycard.tk8Name, me.lookupReference('tk8'));
						}
						if(me.currentPaycard.tk9Req != null && me.currentPaycard.tk9Req == 1 && Ext.isEmpty(me.lookupReference('tk9').getValue())) {
							return me.checkRequiredTrackingKey(me.currentPaycard.tk9Name, me.lookupReference('tk9'));
						}
						if(me.currentPaycard.tk10Req != null && me.currentPaycard.tk10Req == 1 && Ext.isEmpty(me.lookupReference('tk10').getValue())) {
							return me.checkRequiredTrackingKey(me.currentPaycard.tk10Name, me.lookupReference('tk10'));
						}*/
						
						return true;
					},
					
					checkRequiredTrackingKey : function(trackingKeyName, fieldReference) {
						Helper.showMessage("Error", "Tracking key "+trackingKeyName+" must not be empty!", null , Ext.MessageBox.ERROR);
						fieldReference.focus();
						return false;
					},
					onUpdateBtnClick : function() {
						alert('onUpdateBtnClick');
					},
					onDeleteBtnClick : function() {
						alert('onDeleteBtnClick');
					},
					onClearBtnClick : function() {
						alert('onClearBtnClick');
						var me = this;
						me.lookupReference('hourcardForm').reset();
						me.lookupReference('updateButton').disable();
						me.lookupReference('deleteButton').disable();
						me.setDefaultValues();
					},
					setDefaultValues : function() {
						// write code here to populate the default values
						
					},
					onSaveHourCardBtnClick : function() {
						var me = this ;
						var hourTimecardDto = {};
						hourTimecardDto.eorId = Helper.getEorId();
						hourTimecardDto.clientId = Helper.getCurrentClientData().clientId;
						hourTimecardDto.projectId = Helper.getProjectId();
						hourTimecardDto.batchId = Helper.getBatchId();
						hourTimecardDto.batchType = Helper.getBatchType();
						var wComp = "";
						if( (Helper.getCurrentClientData() != null) && (Helper.getCurrentClientData().wcompTypeCode != null) ) {
							wComp = Helper.getCurrentClientData().wcompTypeCode;
						}
						if( (Helper.getCurrentProjectData() != null) && (Helper.getCurrentProjectData().workersCompensationTypeCode != null) && (Helper.getCurrentProjectData().workersCompensationTypeCode.length > 0) ) {
							wComp = Helper.getCurrentProjectData().workersCompensationTypeCode;
						}
						hourTimecardDto.wcompTypeCode = wComp;
						hourTimecardDto.paycardId = -1;
						hourTimecardDto.timecardHeaderId = -1;
						hourTimecardDto.contractType = Helper.getCurrentProjectData().contractType;
						var hourcardGrossList = [];
						var count = me.lookupReference('hourcardGrid').getStore().getCount();
						for(var i = 0 ; i < count; i++) {
							var hourcardGross = me.lookupReference('hourcardGrid').getStore().getAt(i).getData();
							delete hourcardGross['id'];
							hourcardGrossList.push(hourcardGross);
						}
						hourTimecardDto.hourTimecardGrossList = hourcardGrossList;
						me.saveHourTimecard(hourTimecardDto, "hourTimecardController/saveOrUpdateHourTimecard");
					},
					saveHourTimecard : function(formValues, url) {
						// write code here to save hour card
						Ext.Ajax.request({
							url : url,
							timeout: 120000, //120 seconds
							method : 'POST',
							jsonData : formValues,
							success : function(response) {
								try {
								} catch (ex) {
									//Hide the progress bar upon success of operation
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
					onViewFringesBtnClick : function() {
						Ext.create('CapsPay.view.mainview.batch.timecards.hourtimecard.Fringe');
					},
					onRecalcFringesBtnClick : function() {
						alert('onRecalcFringesBtnClick');
						var me = this ;
						me.recalculateFringes();
					},
					recalculateFringes : function() {
						// write code here to recalculate fringes
					},
					onViewDeductionsBtnClick : function() {
						Ext.create('CapsPay.view.mainview.batch.timecards.hourtimecard.Deduction');
					},
					onCloseBtnClick : function() {
						window.close();
					},
					/*onFringeCloseBtnClick : function() {
						alert('onFringeCloseBtnClick');
					},*/
					onEnableFringesBtnClick : function() {
						alert('onEnableFringesBtnClick');
					},
					onTotalsBtnClick : function() {
						var me = this;
						me.showTotals();
					},
					showTotals : function() {
						// write code here to show totals
						var totalWindow = Ext.create('CapsPay.view.mainview.batch.timecards.hourtimecard.TotalWindow');
						var totalGrid = Ext.ComponentQuery.query('#totalsGrid', totalWindow)[0];
						var totalsStore = me.getStore('totalsList');
					},
					fetchHourTimecard : function() {
						// write code here to fetch the existing hour card details
						alert('fetchHourTimecard existing');
					},
					showEmployeeSearchWindow : function(isClosable) {
						var me = this;
						var eorEmployeeSearchView = Ext.create('CapsPay.view.mainview.batch.timecards.hourtimecard.EorEmployeeSearch',{closable : isClosable});
						eorEmployeeSearchView.getController().hourcardController = me;
					},
					
					showPayTypeSearchWindow : function() {
						var me = this;
						var payTypeSearchView = Ext.create('CapsPay.view.mainview.batch.timecards.hourtimecard.PayTypeSearchWindow');
						payTypeSearchViewController = payTypeSearchView.getController();
						// pass parent controller to pop up window
						payTypeSearchViewController.hourcardController = me;
						var payTypeSearchValue = me.lookupReference('payTypeTextField').getValue().trim();
						if(payTypeSearchValue != "") {
							payTypeSearchViewController.lookupReference("payTypeTextField").setValue(payTypeSearchValue);
							var payTypeSearchStore = payTypeSearchViewController.getStore('payTypeSearchList');
							payTypeSearchStore.getProxy().setExtraParams({
								'payType' : payTypeSearchValue,
								'description' : payTypeSearchValue
							});
							payTypeSearchStore.load(function(records,operation,success) {
								if(success) {
									if(payTypeSearchStore.getCount() == 0) {
										Helper.showMessage('Error','This Pay Type cannot be found or is an Employee Fringe Type. Please enter a valid Pay Type.',null,Ext.MessageBox.ERROR);
									}
								}
							});
						}
					},
					
					setProjectInfo : function(projectName, batchId, userId, updateDatetime) {
						var me = this;
						//var projectData = me.currentProjectData;
						var projectInfo = "Project: "+projectName+"  Batch: "+batchId;
						me.lookupReference('projectInfoLbl').setText(projectInfo);
						if(userId == null && userId == null){
							me.lookupReference('computedByInfoLbl').setText("");
						} else {
							projectInfo = "Last Computed"+(userId == null ? "" : " By: "+userId)+"  On: "+updateDatetime;
							me.lookupReference('computedByInfoLbl').setText(projectInfo);
						}
					},
					
					onEmployeeSelect : function(view, selectedRecord, item, index, event) {
						//this.lookupReference('eorEmployeeSearchList').setValue(selectedRecord.get('firstName'));
						var me = this;
						me.lookupReference('employeePanel').loadRecord(selectedRecord);
					},
					
					onHourTimecardSelect : function(view, selectedRecord, item, index, event) {
						if(selectedRecord != undefined) {
							var me = this;
							var data = selectedRecord;
							data.set('workStartDate',Ext.util.Format.date(selectedRecord.get('workStartDate'), 'm/d/Y'));
							data.set('workEndDate',Ext.util.Format.date(selectedRecord.get('workEndDate'), 'm/d/Y'));
							me.lookupReference('hourcardForm').loadRecord(data);
						}
					},
					
					initViewModel : function(viewModel) {
						var clientId = '10816';
						var projectId = '32642';
						var batchId = '236444';
						var contractType = 'COMMERCIAL';
						var contractId = '474';
						var contractUnionId = '1187';
						var contractUnionScheduleId = '3513';
						var unionId = '600';
						
						var me = this;
						var workLocationStore = me.getStore('workLocationComboList');
						workLocationStore.getProxy().setExtraParams({
							'projectId' : projectId,//Helper.getProjectId(),
							'isExternalUser' : 0 // that is based upon external user
						});
						workLocationStore.load();
						
						var contractStore = me.getStore('contractComboList');
							contractStore.getProxy().setExtraParams({
								'clientId' : clientId,//Helper.getClientId(),
								'projectId' :  projectId,//Helper.getProjectId(),
								'contractType' : contractType//Helper.getContractType()
							});
						contractStore.load();
						
						var unionStore = me.getStore('unionLocalComboList');
						unionStore.getProxy().setExtraParams({
							'contractId' : contractId//Helper.getContractId()
						});
						unionStore.load();
						
						var scheduleStore = me.getStore('scheduleComboList');
						scheduleStore.getProxy().setExtraParams({
							'contractUnionId' : contractUnionId//Helper.getUnionId()
						});
						scheduleStore.load();
						
						var occupationStore = me.getStore('jobTitleComboList');
						occupationStore.getProxy().setExtraParams({
							'contractUnionScheduleId' : contractUnionScheduleId//Helper.getScheduleId()
						});
						occupationStore.load();
						
						var clientProdJobNumberStore = me.getStore('clientProductionJobNumberComboList');
						clientProdJobNumberStore.getProxy().setExtraParams({
							'clientId' : clientId,
							'projectId' :  projectId,
							'batchId' : batchId
						});
						clientProdJobNumberStore.load();
						
						var workZoneStore = me.getStore('workZoneComboList');
						workZoneStore.getProxy().setExtraParams({
							'contractType' : contractType,//Helper.getContractType(),
							'unionId' :  unionId
						});
						workZoneStore.load();
						
						var workStatusStore = me.getStore('workStatusComboList');
						workStatusStore.getProxy().setExtraParams({
							'contractType' : contractType,//Helper.getContractType(),
							'unionId' :  unionId
						});
						workStatusStore.load();
					}
					
				});
