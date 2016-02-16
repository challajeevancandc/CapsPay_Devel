/**
* view controller of ProjectAccrued view
* @author svangara
*/

Ext.define('CapsPay.view.mainview.project.projectaccrued.ProjectAccruedController', {
    extend: 'Ext.app.ViewController',
    /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
    mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
    alias: 'controller.project-projectaccrued-viewctrl',
	populateDefaultValuesAfterViewRender : function() {
		// Write code here to populate default values in view
		// after view render
		var me = this;
		me.getProjectAccruedList();
		
	},
    onPayoutBtnClick : function(btn) {
		// write code for Copy TimeCards
		var me = this;
		Helper.showConfirmation(
				'You must select a new payout batch in the header.',
				'Error', me.getPayOut());
	},
	
	getPayOut : function(){
		debugger;
		var me = this;
		var projectCmb = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
		var batchCmb = Ext.ComponentQuery.query('#headerBatchComboItemId')[0];
		var selectedRecord  = me.lookupReference('projectAccruedGrid').getSelectionModel().getSelection()[0].data;
		if (selectedRecord.projectId != null) {
			var paramsObject = {
					projectId : projectCmb.getValue(),
					updateUser : Helper.getLoginUserId(),
					toDate : selectedRecord.toDate,
					fromDate : selectedRecord.fromDate,
					batchId : batchCmb.getValue(),
					fringeTypeId : selectedRecord.fringeTypeId
			};
			Helper.sendAjaxRequest(me, 'projectAccruedController/payoutBatch', paramsObject, me.lookupReference('projectAccruedForm'), me.lookupReference('projectAccruedGrid'),true);
		}
	},
	onProjectAccruedBtnClick : function(btn) {
		debugger;
		var me = this;
		me.getProjectAccruedList();
	},
	
	onRefreshBtnClick : function(btn) {
		var me = this;
		me.getProjectAccruedList();
	},
	
	onShowPendingChecked : function(checkbox, newValue, oldValue, eOpts) {
		var me = this;
		me.getProjectAccruedList();
	},
	
	  getProjectAccruedList : function() {
		debugger;
		var me = this;
		var projectCmb = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
		var fringeTypeCmb = me.lookupReference('fringeTypeCmb');
		var projectAccuredStore = me.getStore('projectAccruedList');
		var startOfWeekFrom = me.lookupReference('startOfWeekFrom').getValue() ? me.lookupReference('startOfWeekFrom').getValue() : null;
		var startOfWeekTo = me.lookupReference('startOfWeekTo').getValue() ? me.lookupReference('startOfWeekTo').getValue() : null;
		var showPendingBatches = me.lookupReference('cbIsShowPending').getValue() ? 1 : 0;
		projectAccuredStore.getProxy().setExtraParams({
			'projectId' : projectCmb.getValue() ? projectCmb.getValue() : 0,
			'fringeTypeId' : fringeTypeCmb.getValue(),
			'startOfWeekFrom' : startOfWeekFrom,
			'startOfWeekTo' : startOfWeekTo,
			'showPendingBatches' : showPendingBatches
		});
		projectAccuredStore.load();

}
});
