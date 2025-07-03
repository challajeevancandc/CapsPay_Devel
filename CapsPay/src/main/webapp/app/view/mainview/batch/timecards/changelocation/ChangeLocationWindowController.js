/**
 * Admin's setup - cost code search view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.batch.timecards.changelocation.ChangeLocationWindowController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.batch-changelocationwindow-viewctrl',
	mixins : ['CapsPay.util.CommonToolbarFunction'],

	timecardController : null,
	timecardHeaderIds : null,

	onChangeLocationBtnClick : function(btn) {
		var me = this;
		//var batchCmb = Ext.ComponentQuery.query('#headerBatchComboItemId')[0];
		var targetLocationCombo = me.lookupReference('targetLocationCombo');
		if (targetLocationCombo && targetLocationCombo.getSelection()) {
			var selection = targetLocationCombo.getSelection();
			var targetLocationId = selection.data.locationId;
			var targetProjectLocationId = selection.data.projectLocationId;
			var targetWorkState = selection.data.locationState;

			if (targetLocationId == null) {
				Helper.showMessage("Error", 'You must select a project location to set on the cards', btn, Ext.MessageBox.ALERT);
				me.lookupReference('targetLocationCombo').focus();
				return;
			}
			var paramsObject = {
				timecardHeaderIds : me.timecardHeaderIds,
				targetLocationId : targetLocationId,
				targetProjectLocationId : targetProjectLocationId,
				targetWorkState : targetWorkState,
				updateUser : Helper.getLoginUserId()
			};
			me.sendAjaxRequestForEorEmployeeMatch('timecardController/changeLocation', paramsObject);
		}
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
					me.getView().destroy();
					var timecardView = Ext.ComponentQuery.query('batch-timecard')[0];
					if (timecardView != undefined) {
						var timecardController = timecardView.getController();
						timecardController.onRefreshBtnClick();
					}
				} catch (ex) {
					// Hide the progress bar upon success of operation
					Ext.MessageBox.hide();
					Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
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

	onChangeLocationCancelBtnClick : function(btn) {
		var me = this;
		me.getView().destroy();
	}
});
