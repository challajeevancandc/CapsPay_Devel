/**
 * Timecard Expense view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.batch.timecards.movetimecards.MoveTimecardWindowController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.batch-movetimecardwindow-viewctrl',
	mixins : ['CapsPay.util.CommonToolbarFunction'],

	timecardController : null,
	timecardHeaderIds : null,

	onMoveTCBtnClick : function(btn) {
		var me = this;
		var batchCmb = Ext.ComponentQuery.query('#headerBatchComboItemId')[0];
		var batchId = batchCmb.getValue();
		var targetBatchId = me.lookupReference('targetBatchCombo').getValue();
		if (targetBatchId == null) {
			Helper.showMessage("Error", 'You must select a target batch before moving', btn, Ext.MessageBox.ALERT);
			me.lookupReference('targetBatchCombo').focus();
			return;
		}

		var paramsObject = {
			timecardHeaderIds : me.timecardHeaderIds,
			sourceBatchId : batchId,
			targetBatchId : targetBatchId,
			updateUser : Helper.getLoginUserId()
		};
		me.sendAjaxRequestForEorEmployeeMatch('timecardController/moveTimecardsToOtherBatch', paramsObject);
	},

	sendAjaxRequestForEorEmployeeMatch : function(serviceUrl, paramsObject) {
		var me = this;
		Ext.Ajax.request({
			url : serviceUrl,
			timeout : 360000,
			method : 'POST',
			params : paramsObject,
			success : function(response) {
				try {
					if (response.responseText == '') {
						me.getView().destroy();
						var timecardView = Ext.ComponentQuery.query('batch-timecard')[0];
						if (timecardView != undefined) {
							var timecardController = timecardView.getController();
							timecardController.onRefreshBtnClick();
						}
					} else {
						Helper.showMessage("Error", response.responseText, btn, Ext.MessageBox.ERROR);
					}

				} catch (ex) {
					// Hide the progress bar upon success of operation
					Ext.MessageBox.hide();
					Ext.Msg.alert('Status', 'Exception: ' + response.responseText);

				}
			},
			failure : function(response) {
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				} else {
					//Ext.Msg.alert('Whoops', 'Something wrong happened!');
				}
			}
		});
	},

	onMoveTCCancelBtnClick : function(btn) {
		var me = this;
		me.getView().destroy();
	}
});