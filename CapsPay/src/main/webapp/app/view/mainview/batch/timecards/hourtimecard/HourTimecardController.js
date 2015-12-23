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
						alert('onFirstBtnClick');
					},
					onPrevBtnClick : function() {
						alert('onPrevBtnClick');
					},
					onNextBtnClick : function() {
						alert('onNextBtnClick');
					},
					onLastBtnClick : function() {
						alert('onLastBtnClick');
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
						me.lookupReference('updateButton').disable();
						me.lookupReference('deleteButton').disable();
					},
					onSaveHourCardBtnClick : function() {
						alert('onSaveHourCardBtnClick');
					},
					onViewFringesBtnClick : function() {
						Ext.create('CapsPay.view.mainview.batch.timecards.hourtimecard.Fringe');
					},
					onRecalcFringesBtnClick : function() {
						alert('onRecalcFringesBtnClick');
					},
					onViewDeductionsBtnClick : function() {
						Ext.create('CapsPay.view.mainview.batch.timecards.hourtimecard.Deduction');
					},
					onCloseBtnClick : function() {
						window.close();
					},
					onFringeCloseBtnClick : function() {
						alert('onFringeCloseBtnClick');
					},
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
					}
				});
