/**
 * Admin's setup - cost code search view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.batch.timecards.eoremployeematch.EorEmployeeMatchWindowController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.batch-employeematchwindow-viewctrl',
	mixins : ['CapsPay.util.CommonToolbarFunction'],

	parentViewController : null,
	
	initEorEmployeeMatchWindow: function() {
		var controller = this,
			me = controller.getView();
		var alternateIdField = '';
		var clientIdField = 0;
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		var eorEmployeeSearchStore = controller.getStore('possibleEorEmployeeMatchList');
		var unmatchedEorEmployeeMatchStore = controller.getStore('unmatchedEorEmployeeMatchList');
		var isClientUser = Helper.isClientUser() == true ? 1 : 0;
		if(isClientUser == 1){
			me.lookupReference('employeeTypeRef').hide();
		} else {
			me.lookupReference('employeeTypeRef').show();
		}
		var firstNameField = controller.lookupReference('tfFirstName');
		var lastNameField = controller.lookupReference('tfLastName');
		var ssnField = controller.lookupReference('tfSsn');
		var batchIdField = controller.lookupReference('tfBatchId');
		clientIdField = controller.lookupReference('tfClientId');
		if (controller.lookupReference('tfAlternateEmployeeId') != undefined && controller.lookupReference('tfAlternateEmployeeId') != 0) {
			alternateIdField = controller.lookupReference('tfAlternateEmployeeId');
		}
		var unmatchedEmployeeList = controller.lookupReference('unmatchedEmployeeList');
		var possibleEorEmployeeMatchGrid = controller.lookupReference('possibleEorEmployeeMatchGrid');
		var eorEmployeeId = controller.lookupReference('tfOldEorEmployeeId');
		if (eorEmployeeSearchStore) {
			eorEmployeeSearchStore.getProxy().setExtraParams({
				'firstName' : firstNameField.getValue(),
				'lastName' : lastNameField.getValue(),
				'sscn' : ssnField.getValue(),
				'eorId' : eorCmb.getValue(),
				'clientId' : clientIdField.getValue(),
				'alternateEmployeeId' : alternateIdField.getValue()
			});	
			
			/*eorEmployeeSearchStore.load(function(records, operation, success) {
				if (success) {
					possibleEorEmployeeMatchGrid.updateLayout();					
					if (eorEmployeeSearchStore.getCount() == 0) {
						Helper.showMessage('Error', 'No Employee found for this criteria.', me, Ext.MessageBox.ERROR);
					}
				}
			});*/
		}
			
		if (unmatchedEorEmployeeMatchStore) {
			unmatchedEorEmployeeMatchStore.getProxy().setExtraParams({
				batchId : batchIdField.getValue(),				
				isClientUser: 0, 
				eorEmployeeId: eorEmployeeId.getValue(),
				page:1,
				startIndex:0,
				pageSize:100
			});	
			
			unmatchedEorEmployeeMatchStore.load(function(records, op, success) {
				if (success) {					
					unmatchedEmployeeList.updateLayout();
				}
			});
		}
	},
	
	onUnmatchedEmployeeSelection: function(view, selectedRecord, item, index, event) {
		var controller = this,
			me = controller.getView();
		
		if (selectedRecord) {
			var firstNameField = controller.lookupReference('tfFirstName');
			var lastNameField = controller.lookupReference('tfLastName');
			var ssnField = controller.lookupReference('tfSsn');
			var refreshBtn = controller.lookupReference('refreshBtn');
			
			if (firstNameField) firstNameField.setValue(selectedRecord.data.firstName);
			if (lastNameField) lastNameField.setValue(selectedRecord.data.lastName);
			if (ssnField) ssnField.setValue(selectedRecord.data.ssn);	
			
			var eorEmployeeDetail = me.lookupReference('eorEmployeeDetail');
			if (eorEmployeeDetail) {
				eorEmployeeDetail.reset();
			}
					
			controller.onEorEmployeeRefreshBtnClick(refreshBtn);			
		}
	},

	onEorEmployeeRefreshBtnClick : function(btn) {
		var me = this;
		var isChecked = false;
		var lastName = null;
		var firstName = null;
		var ssn = null;
		var alternateId = null;
		var clientId = 0;

		if (me.lookupReference('cbFirstName').getValue()) {
			isChecked = me.isValidValue('tfFirstName', "First Name", btn);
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
		if (me.lookupReference('cbAlternateEmployeeId').getValue()) {
			isChecked = me.isValidValue('tfAlternateEmployeeId', "Alternate ID", btn);
			if (isChecked) {
				alternateId = me.lookupReference('tfAlternateEmployeeId').getValue();
			}
		}
		clientId = me.lookupReference('tfClientId').getValue();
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
			'sscn' : ssn,
			'eorId' : eorCmb.getValue(),
			'alternateEmployeeId' : alternateId,
			'clientId' : clientId
		});
		eorEmployeeSearchStore.load(function(records, operation, success) {
			if (success) {
				if (eorEmployeeSearchStore.getCount() == 0) {
					Helper.showMessage('EorEmployee Match Error', 'No matches found for this criteria.', me, Ext.MessageBox.ERROR);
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
			Helper.showMessage("Information", fieldName + " cannot be blank if selected", btn, Ext.MessageBox.INFO);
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
		var batchId = me.lookupReference('tfBatchId').getValue();
		var oldEorEmployeeId = me.lookupReference('tfOldEorEmployeeId').getValue();
		var clientId = me.lookupReference('tfClientId').getValue();

		if (oldEorEmployeeId == undefined || oldEorEmployeeId == 0 || oldEorEmployeeId != eorEmployeeId) {
			var paramsObject = {
				eorId : eorCmb.getValue(),
				timecardHeaderId : timecardHeaderId,
				projectEmployeeId : projectEmployeeId,
				clientEmployeeId : clientEmployeeId,
				newEorEmployeeId : eorEmployeeId,
				batchId : batchId,
				updateUser : Helper.getLoginUserId(),
				clientId : clientId
			};
			me.sendAjaxRequestForEorEmployeeMatch('timecardController/matchEorEmployee', paramsObject);
		} else {
			Ext.Msg.alert('Error', 'You cant match to same EOR employee');
		}
		var crewTimecardView = Ext.ComponentQuery.query('crewtimecard')[0];
		if (crewTimecardView != undefined) {
			crewTimecardView.destroy();
		}
	},

	sendAjaxRequestForEorEmployeeMatch : function(serviceUrl, paramsObject) {
		var me = this;
		var ssn = me.lookupReference('dfSSN').getValue();
		var timecardHeaderId = me.lookupReference('tfTimecardHeaderId').getValue();
		Ext.Ajax.request({
			url : serviceUrl,
			timeout : 360000,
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
                    var hourtimecardView =  Ext.ComponentQuery.query('batch-hourtimecard')[0];
                    if (hourtimecardView != undefined) {
                        var hourtimecardController = hourtimecardView.getController();
						if (timecardHeaderId != undefined && timecardHeaderId != null && timecardHeaderId != 0) {
							hourtimecardController.loadHourcard(timecardHeaderId, "Open", hourtimecardView.getController())
						}
                    }

					var eorEmployeeDetail = me.lookupReference('eorEmployeeDetail');
					if (eorEmployeeDetail) {
						eorEmployeeDetail.reset();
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
	}
});
