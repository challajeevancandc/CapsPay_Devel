/*
 * Hour Timecard  viewController
 * @author kshahu
 * */

Ext.define('CapsPay.view.mainview.batch.timecards.hourtimecard.HourTimecardController',{
					extend : 'Ext.app.ViewController',
					alias : 'controller.batch-hourtimecard-viewctrl',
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
						alert('onHourCardRetainBtnClick');
					},
					onHourCardRemoveBtnClick : function() {
						alert('onHourCardRemoveBtnClick');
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
						alert('onFindPayTypeBtnClick');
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
					},
					onSaveHourCardBtnClick : function() {
						alert('onSaveHourCardBtnClick');
					},
					onViewFringesBtnClick : function() {
						alert('onViewFringesBtnClick');
					},
					onRecalcFringesBtnClick : function() {
						alert('onRecalcFringesBtnClick');
					},
					onViewDeductionsBtnClick : function() {
						alert('onViewDeductionsBtnClick');
					},
					onCloseBtnClick : function() {
						alert('onCloseBtnClick');
					},
					onEnableFringesBtnClick : function() {
						alert('onEnableFringesBtnClick');
					},
					onTotalsBtnClick : function() {
						alert('onTotalsBtnClick');
					}
				});
