/**
* view controller of Batches view
* @author svangara
*/

Ext.define('CapsPay.view.mainview.project.batches.BatchesController', {
    extend: 'Ext.app.ViewController',
    /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
    mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
    alias: 'controller.project-batches-viewctrl',
    requires : ['CapsPay.view.mainview.project.batches.SignatorySearchWin',
                'CapsPay.view.mainview.project.batches.NoteWin',
                'CapsPay.view.mainview.project.batches.CopyTimeCardsWin'],
    
    onFindSignatoryBtnClick : function(btn){
    	//open tax type search window
    	Ext.create('CapsPay.view.mainview.project.batches.SignatorySearchWin');
    },
    onNotesBtnClick : function(btn) {
		// write code for notes
		Ext.create('CapsPay.view.mainview.project.batches.NoteWin');
	},
	onWorkBatchBtnClick : function(btn){
		//Write code here for Work Batch 
		Helper.showScreen("Timecards","Timecards", "timecards-icon",'batch-timecard',this);
	},
	onCopyTimeCardsBtnClick : function(btn) {
		// write code for Copy TimeCards
		var me = this;
		Helper.showConfirmation(
				'Are you sure you want to copy timecards from batch to batch?',
				'Confirm', me.copyTimeCards);
	},
	onCopyToDiffProjectsBtnClick : function(btn) {
		// write code for move cards
		Ext.create('CapsPay.view.mainview.project.batches.CopyTimeCardsWin');
	},
});
