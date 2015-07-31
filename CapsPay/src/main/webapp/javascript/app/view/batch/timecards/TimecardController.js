/*
 * Batch - Timecards detail viewcontroller
 * @author kshahu
 * */
Ext.define('CapsPay.view.batch.timecards.TimecardController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.batch-timecard-viewctrl',
	//mixins : [ 'CapsPay.util.CommonToolbarFunction' ]
	requires:['CapsPay.view.batch.timecards.EorEmployeeMatchWin'],
	onSaveBtnClick:function(btn){
		
	},
	onClearBtnClick:function(btn){
		this.lookupReference('timecardForm').reset();
	},
	onEmployeeBtnClick:function(btn){
		
	},
	onEorEmployeeBtnClick:function(btn){
		
	},
	onMatchBtnClick:function(btn){
		debugger;
		Ext.create('CapsPay.view.batch.timecards.EorEmployeeMatchWin');
	},
	onComputeBatchBtnClick:function(btn){
		
	},
	onCalcBillingBtnClick:function(btn){
		
	},
	onTCReportBtnClick:function(btn){
		
	},
	onAuditReportBtnClick:function(btn){
		
	},
	onPointZeroBtnClick:function(btn){
		
	},
	onPreInvoiceBtnClick:function(btn){
		
	},
	onApproveBatchBtnClick:function(btn){
		
	},
	onRejectBatchBtnClick:function(btn){
		
	},
	onReOpenBatchBtnClick:function(btn){
		
	},
	onReceivedByCapsBtnClick:function(btn){
		
	},
	onLookupEmployeeBtnClick:function(btn){
		//write code for look up employee 
	},
	onTimecardSaveBtnClick:function(btn){
		
	},
	onShowErrorsBtnClick:function(btn){
		//write code for show errors
	},
	onNewTimecardBtnClick:function(btn){
		//write code for new timecard
	},
	onNewHourcardBtnClick:function(btn){
		//write code for new hour card
	},
	onEditTimecardBtnClick:function(btn){
		//write code for edit timecard
	},
	onDeleteTimecardBtnClick:function(btn){
		//write code for delete time card
	},
	onNotesBtnClick:function(btn){
		//write code for notes
	},
	onMoveCardsBtnClick:function(btn){
		//write code for move cards
	},
	onChangeLocationBtnClick:function(btn){
		//write code for change location
	},
	onSearchBtnClick:function(btn){
		//write code for search button click
	}
});
