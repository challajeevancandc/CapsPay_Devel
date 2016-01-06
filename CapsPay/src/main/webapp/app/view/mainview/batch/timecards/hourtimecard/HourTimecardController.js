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
						alert('onContractNameSelect');
					},
					onUnionLocalSelect : function() {
						alert('onUnionLocalSelect');
					},
					onScheduleSelect : function() {
						alert('onScheduleSelect');
					},
					onJobTitleSelect : function() {
						alert('onJobTitleSelect');
					},
					loadComboStore : function() {
						
					},
					onHideRateChange : function() {
						alert('onHideRateChange');
					},
					onOverrideSickTimeHoursChange : function() {
						alert('onOverrideSickTimeHoursChange');
					},
					onFindPayTypeBtnClick : function() {
						var me = this;
						me.showPayTypeSearchWindow();
					},
					onOverrideAmountChange : function() {
						alert('onOverrideAmountChange');
					},
					onSaveAsNewBtnClick : function() {
						alert('onSaveAsNewBtnClick');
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
						alert('onSaveHourCardBtnClick');
						var me = this ;
						me.saveHourTimecard();
					},
					saveHourTimecard : function() {
						// write code here to save hour card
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
					onHourTimecardSelect : function(view, selectedRecord, item, index, event) {
						if(selectedRecord != undefined) {
							
						}
					}
				});
