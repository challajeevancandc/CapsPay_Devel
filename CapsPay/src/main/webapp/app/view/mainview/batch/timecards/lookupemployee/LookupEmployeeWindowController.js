/**
 * TC's setup - Lookup Employee viewctrl
 * 
 * @author svangara
 * 
 */

Ext.define('CapsPay.view.mainview.batch.timecards.lookupemployee.LookupEmployeeWindowController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.batch-lookupemployee-viewctrl',
	parentViewController : null,

	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		var me = this;
		if (selectedRecord != undefined) {
			var batchId = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getValue();
			var paramsObject = {
				batchId : batchId,
				updateUser : Helper.getLoginUserId(),
				contractId : selectedRecord.get('contractId'),
				projectEmployeeId : selectedRecord.get('projectEmployeeId'),
				occupationId : selectedRecord.get('occupationId'),
				unionLocalId : selectedRecord.get('unionLocalId'),
				eorEmployeeId : selectedRecord.get('eorEmployeeId'),
				timecardTypeId : selectedRecord.get('timecardTypeId'),
				isSickTimeAccrual : selectedRecord.get('isSickTimeAccrual'),
				timecardHeaderId : null,
				checkMemo : ''
			};

			// close the window
			me.getView().destroy();
			me.saveTCLookupEmployeeAjaxRequest(paramsObject);
		}
	},

	onEnterClick : function(button, e, options) {
		if (e.getKey() == e.ENTER) {
			this.onSearchLookupBtnClick(button, e, options);
		}
	},

	saveTCLookupEmployeeAjaxRequest : function(paramsObject) {
		var me = this;
		Ext.Ajax.setTimeout(360000);
		Ext.Ajax.request({
			url : 'timecardController/saveOrUpdateLookupEmployeeDetails',
			timeout : 360000,
			method : 'POST',
			params : paramsObject,
			success : function(response) {
				try {
					// var result = Ext.decode(response.responseText);
					me.parentViewController.getTimecardList();
					Ext.MessageBox.hide();
					me.parentViewController.setButtonsDisabled();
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
					Ext.Msg.alert('Whoops', 'Something wrong happened!');
				}
			}
		});
	},

	onSearchLookupBtnClick : function(btn) {
		var me = this;
		var txtLastName = me.lookupReference('txtLastName').getValue();
		var txtFirstName = me.lookupReference('txtFirstName').getValue();
		var txtSSN = me.lookupReference('txtSSN').getValue();
		var projectCmb = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
		var lookupEmployeeSearchStore = me.getStore('lookupEmployeeList');

		if (txtSSN != null && txtSSN != '') {
			txtSSN = txtSSN.replace(/-/g, "");
		}
		if (projectCmb.getValue()) {
			lookupEmployeeSearchStore.getProxy().setExtraParams({
				'projectId' : projectCmb.getValue(),
				'lastName' : txtLastName,
				'firstName' : txtFirstName,
				'ssn' : txtSSN,
				'isVenue' : Helper.isVenue(Helper.getClientType(), 'CREW') ? 1 : 0
			});
			lookupEmployeeSearchStore.load(function(records, operation, success) {
				if (success) {
					if (lookupEmployeeSearchStore.getCount() == 1) {
						var selectedRecord = lookupEmployeeSearchStore.getAt(0);
						if (selectedRecord.get('isDifferentProject') == 0) {
							var batchId = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getValue();
							var paramsObject = {
								batchId : batchId,
								updateUser : Helper.getLoginUserId(),
								contractId : selectedRecord.get('contractId'),
								projectEmployeeId : selectedRecord.get('projectEmployeeId'),
								occupationId : selectedRecord.get('occupationId'),
								unionLocalId : selectedRecord.get('unionLocalId'),
								eorEmployeeId : selectedRecord.get('eorEmployeeId'),
								timecardTypeId : selectedRecord.get('timecardTypeId'),
								isSickTimeAccrual : selectedRecord.get('isSickTimeAccrual'),
								timecardHeaderId : null,
								checkMemo : ''
							};

							// close the window
							me.getView().destroy();
							me.saveTCLookupEmployeeAjaxRequest(paramsObject);
						} else {
							var tabPanel = Ext.ComponentQuery.query('#centerTabPanelItemId')[0];
							var projectEmployeeTab = Ext.ComponentQuery.query('project-projectemployee', tabPanel)[0];
							if (projectEmployeeTab != undefined) {
								tabPanel.remove(projectEmployeeTab);
							}

							Helper.showScreen("Project Employees ", "Project Employees ", "table-icon", 'project-projectemployee', me, true);
							var projectEmployeeView = Ext.ComponentQuery.query('project-projectemployee')[0];
							if (projectEmployeeView != undefined) {
								var projectEmployeeViewController = projectEmployeeView.getController();
								projectEmployeeViewController.lookupReference('projectEmployeeForm').loadRecord(selectedRecord);
								projectEmployeeViewController.loadAllDependentComboStore(selectedRecord, me.getView());
							}
						}
					} else if (lookupEmployeeSearchStore.getCount() == 0) {
						me.getView().destroy();
						Helper.showMessage('', 'No matches found - please try again.', null, Ext.MessageBox.ALERT);
					}
				}
			});
		}
	}
});
