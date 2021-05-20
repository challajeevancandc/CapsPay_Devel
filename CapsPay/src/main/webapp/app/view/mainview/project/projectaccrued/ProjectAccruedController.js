/**
 * view controller of ProjectAccrued view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.projectaccrued.ProjectAccruedController', {
	extend : 'Ext.app.ViewController',
	/* this mixin provides the save/delete/update/clear/refresh functionality on respective button click */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	alias : 'controller.project-projectaccrued-viewctrl',
	
	populateDefaultValuesAfterViewRender : function() {
		// Write code here to populate default values in view
		// after view render
		var me = this;
		me.getProjectAccruedList();
		if (!Permission.isUserAuthorized('TcFringeAccrualProject', null)) {
			me.lookupReference('tbPayoutBtn').hide();
		}
	},
	onPayoutBtnClick : function(btn) {
		var me = this;
		if (Helper.getBatchType().toUpperCase() != 'ACCR-PAYOUT') {
			;
			Helper.showMessage('Error', 'You must select a new payout batch in the header.', null, Ext.MessageBox.ERROR);
		} else {
			var batchCmb = Ext.ComponentQuery.query('#headerBatchComboItemId')[0];			
			Ext.Msg.show({
				title : 'Confirm',
				msg : 'Do you want to payout the selected accruals to batch ' + batchCmb.getValue() + ' ?',
				buttons : Ext.Msg.YESNO,
				icon : Ext.Msg.QUESTION,
				fn : function(btn) {
					if (btn === 'yes') {
						me.lookupReference('tbPayoutBtn').disable();
						me.getPayOut();
					}
				}
			});
		}
	},

	getPayOut : function() {
		var me = this;
		var projectCmb = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
		var batchCmb = Ext.ComponentQuery.query('#headerBatchComboItemId')[0];
		var currentForm = me.lookupReference('projectAccruedForm').getValues();
		if (projectCmb.getValue() != null) {
			var paramsObject = {
				projectId : projectCmb.getValue(),
				userId : Helper.getLoginUserId(),
				toDate : currentForm.toDate,
				fromDate : currentForm.fromDate,
				batchId : batchCmb.getValue(),
				fringeTypeId : currentForm.fringeTypeId == '' ? 0 : currentForm.fringeTypeId
			};
			me.sendAjaxRequestforPayOut(me, 'projectAccruedController/payoutBatch', paramsObject, me.lookupReference('projectAccruedForm'), me.lookupReference('projectAccruedGrid'), true,"Payout successfully completed.");
		}
	},
		sendAjaxRequestforPayOut  : function(viewController, serviceUrl, paramsObject, currentForm, currentGrid, isReloadGrid, message) {
		Ext.Ajax.setTimeout(6000000);
		Ext.Ajax.request({
			url : serviceUrl,
			timeout : 12000000, // 120 seconds
			method : 'POST',
			params : paramsObject,
			// jsonData : formValues,
			success : function(response) {
				try {					
				//viewController.lookupReference('tbPayoutBtn').enable();	
				viewController.getProjectAccruedList();			
					if (isReloadGrid)
						viewController.reloadGrid(currentGrid, currentForm);
						var timecardView = Ext.ComponentQuery.query('batch-timecard')[0];
							if (timecardView != undefined) {
								var timecardController = timecardView.getController();
								timecardController.getTimecardList();
							}
					if (message != '' && message != null) {
						Helper.showMessage('Information', message, null, Ext.MessageBox.INFO);
					}
				} catch (ex) {
					// Hide the progress bar upon success of operation
					Ext.MessageBox.hide();
					if (ex.Message) {
						Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
					}

				}
			},
			failure : function(response) {
			viewController.lookupReference('tbPayoutBtn').enable();
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				} else {
					//Ext.Msg.alert('Whoops', 'Something wrong happened!');
				}
			}
		});
	},
	onProjectAccruedBtnClick : function(btn) {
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
		var me = this;
		var projectCmb = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
		var fringeTypeCmb = me.lookupReference('fringeTypeCmb');
		var projectAccuredStore = me.getStore('projectAccruedList');
		var startOfWeekFrom = me.lookupReference('startOfWeekFrom').getValue() ? me.lookupReference('startOfWeekFrom').getValue() : null;
		var startOfWeekTo = me.lookupReference('startOfWeekTo').getValue() ? me.lookupReference('startOfWeekTo').getValue() : null;
		var showPendingBatches = me.lookupReference('cbIsShowPending').getValue() ? 1 : 0;
		var paybtn = me.lookupReference('tbPayoutBtn');		
		projectAccuredStore.getProxy().setExtraParams({
			'projectId' : projectCmb.getValue() ? projectCmb.getValue() : 0,
			'fringeTypeId' : fringeTypeCmb.getValue(),
			'startOfWeekFrom' : startOfWeekFrom,
			'startOfWeekTo' : startOfWeekTo,
			'showPendingBatches' : showPendingBatches
		});
			projectAccuredStore.load(function(records, operation, success) {
				if (success) {
					if (projectAccuredStore.getCount() < 1) {
						paybtn.disable();					
						
					}
					else {
					paybtn.enable();
					}
				}
			});

	},
	onReportBtnClick : function() {
		var me = this;
		var projectCmb = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
		var fringeTypeCmb = me.lookupReference('fringeTypeCmb');
		var projectAccuredStore = me.getStore('projectAccruedList');
		var startOfWeekFrom = me.lookupReference('startOfWeekFrom').getRawValue() ? me.lookupReference('startOfWeekFrom').getRawValue() : "";
		var startOfWeekTo = me.lookupReference('startOfWeekTo').getRawValue() ? me.lookupReference('startOfWeekTo').getRawValue() : "";
		var showPendingBatches = me.lookupReference('cbIsShowPending').getValue() ? 1 : 0;

		var paramsObject = {
				'projectId' : projectCmb.getValue() ? projectCmb.getValue() : 0,
				'fringeTypeId' : fringeTypeCmb.getValue()?fringeTypeCmb.getValue():""  ,
				'startOfWeekFrom' : startOfWeekFrom,
				'startOfWeekTo' : startOfWeekTo,
				'showPendingBatches' : showPendingBatches					
		};
		me.sendAjaxRequestforCostCodeDetails('projectAccruedController/exportProjectAccruedData', paramsObject);
	},
	sendAjaxRequestforCostCodeDetails  : function(serviceUrl, paramsObject) {
		window.open(serviceUrl + "?projectId=" + paramsObject.projectId + "&fringeTypeId=" + paramsObject.fringeTypeId + "&startOfWeekFrom=" + paramsObject.startOfWeekFrom + "&startOfWeekTo=" + paramsObject.startOfWeekTo + "&showPendingBatches=" +paramsObject.showPendingBatches);
		return;
	},
	
	// On Grid Data selection populate detail form
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
		}
	}
});
