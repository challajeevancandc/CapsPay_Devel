/**
 * Admin's setup - cost code search view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.batch.timecards.eoremployeematch.EorEmployeeMatchWindowController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.batch-employeematchwindow-viewctrl',
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	
	parentViewController : null,
	
	onEorEmployeeRefreshBtnClick : function(btn) {
		var me = this;
		var isChecked = false;
		var lastName = null;
		var firstName = null;
		var ssn = null;
		
		if (me.lookupReference('cbFirstName').getValue()) {
			isChecked = me.isValidValue('tfFirstName',"First Name", btn);
			if (isChecked) {
				firstName = me.lookupReference('tfFirstName').getValue();
			}
		} 
		if (me.lookupReference('cbLastName').getValue()) {
			isChecked = me.isValidValue('tfLastName', "Last Name", btn);
			if (isChecked) {
				lastName = me.lookupReference('tfLastName').getValue();
			}
		}
		if (me.lookupReference('cbSsn').getValue()) {
			isChecked = me.isValidValue('tfSsn', "SSN", btn);
			if (isChecked) {
				ssn = me.lookupReference('tfSsn').getValue();
			}
		}
		if (!isChecked) {
			me.lookupReference('refreshBtn').enable();
			Helper.showMessage("Information", "At least one parameter must be selected and its value cannot be blank.", me, Ext.MessageBox.INFO);
			return;
		}
		
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		me.lookupReference('eorEmployeeDetail').reset();
		me.lookupReference('eorEmployeeMatchBtn').setDisabled(true);
		var eorEmployeeSearchStore = me.getStore('possibleEorEmployeeMatchList');
		eorEmployeeSearchStore.getProxy().setExtraParams({
			'firstName' : firstName,
			'lastName' : lastName,
			'ssn' : ssn,
			'eorId' : eorCmb.getValue()
		});
		eorEmployeeSearchStore.load(function(records,operation,success){
			if (success) {
				if (eorEmployeeSearchStore.getCount() == 0) {
					Helper.showMessage('EorEmployee Match Error','No matches found for this criteria.', me, Ext.MessageBox.ERROR);
				}
			}
		});
		
		me.lookupReference('refreshBtn').enable();
	},
	
	isValidValue : function(referenceName, fieldName, btn) {
		var me = this;
		var isChecked = false;
		if (me.lookupReference(referenceName).getValue().trim() != '') {
			isChecked = true;
			return isChecked;
		} else {
			Helper.showMessage("Information", fieldName+ " cannot be blank if selected", btn, Ext.MessageBox.INFO);
			return;
		}
	},
	
	onPossibleEorEmployeeSelection : function(view, selectedRecord, item, index, event) {
		var me = this;
		if (selectedRecord != undefined) {
			me.lookupReference('eorEmployeeDetail').loadRecord(selectedRecord);
			me.lookupReference('eorEmployeeMatchBtn').setDisabled(false);
		}
	},
	
	onEorEmployeeMatchBtnClick : function(btn) {
		var me = this;
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		var timecardHeaderId = me.lookupReference('tfTimecardHeaderId').getValue();
		var eorEmployeeId = me.lookupReference('eorEmployeeId').getValue();
		var clientEmployeeId = me.lookupReference('tfClientEmployeeId').getValue();
		var projectEmployeeId = me.lookupReference('tfProjectEmployeeId').getValue();
		var batchId= me.lookupReference('tfBatchId').getValue();
		var oldEorEmployeeId = me.lookupReference('tfOldEorEmployeeId').getValue();
		
		if (oldEorEmployeeId == undefined || oldEorEmployeeId == 0 || oldEorEmployeeId != eorEmployeeId) {
			var paramsObject = {
				eorId : eorCmb.getValue(),
				timecardHeaderId : timecardHeaderId,
				projectEmployeeId : projectEmployeeId,
				clientEmployeeId : clientEmployeeId,
				newEorEmployeeId : eorEmployeeId,
				batchId: batchId,
				updateUser : Helper.getLoginUserId()				
			};
			me.sendAjaxRequestForEorEmployeeMatch('timecardController/matchEorEmployee', paramsObject);
		} else {
			Ext.Msg.alert('Error', 'You cant match to same EOR employee');
		}
	},
	
	sendAjaxRequestForEorEmployeeMatch : function(serviceUrl, paramsObject) {
		var me = this;
		Ext.Ajax.request({
			url : serviceUrl,
			timeout: 360000,
			method : 'GET',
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
	}
});
