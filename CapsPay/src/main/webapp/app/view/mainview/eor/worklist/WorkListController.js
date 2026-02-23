/**
 * view controller of WorkList view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.worklist.WorkListController', {
	extend : 'Ext.app.ViewController',
	/* this mixin provides the save/delete/update/clear/refresh functionality on respective button click */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	alias : 'controller.eor-worklist-viewctrl',
	defaultGridColumnView : null,

	initViewModel : function(viewModel) {
		var me = this;
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		me.getClientList(eorCmb.getValue(), "", 0);
		var officeStore = me.getStore('officeComboList');
		officeStore.load(function(records, operation, success) {
			if (success && records.length > 0) {
				me.getStore('officeComboList').insert(0, {
					'officeId' : 0,
					'processCenterName' : '* - ALL OFFICES'
				});
			}
		});
		me.getCoordinatorList();
		me.isPayrollCoordinator(Helper.getLoginData().securityUserId)
	//	me.getBatchesLastUpdatedByList();
		me.enableOrDisableGridColumns();
		me.getClientParentList(eorCmb.getValue());
		if (!Permission.isUserAuthorized('BatchCoverSheet', null)) {
			me.lookupReference('batchCoverSheetRef').hide();
		}
	},
	
	/**
	 * Helper function to safely encode parameter values for URL.
	 * Returns empty string for null/undefined/NaN values, otherwise returns the value.
	 */
	safeParam : function(value) {
		if (value == null || value === undefined || value === '' || (typeof value === 'number' && isNaN(value))) {
			return '';
		}
		return value;
	},
	
	/**
	 * Helper function to validate and set coordinator user ID in the form.
	 * If coordinator combo has a value, validates it and uses it or falls back to logged-in user.
	 * If coordinator combo is empty, sets securityUserId to null (search all coordinators).
	 * @param {Object} currentForm - The form object to update
	 */
	resolveCoordinatorUserId : function(currentForm) {
		var me = this;
		var coordinatorCombo = me.lookupReference('coordinator');
		
		if(!Ext.isEmpty(coordinatorCombo.getValue())) {
			var coordinatorValue = coordinatorCombo.getValue();
			currentForm.securityUserId = (coordinatorValue==null || isNaN(coordinatorValue) || coordinatorValue == '')?Helper.getLoginData().securityUserId:coordinatorValue;
		} else {
			// If coordinator is empty, set to null to allow "all coordinators" search
			currentForm.securityUserId = null;
		}
	},
	
	onGridEditorBeforeEdit : function(editor, ctx, eOpts) {
		var me = this;
		me.currentRowIndex = ctx.rowIdx;
		me.currentColIndex = ctx.colIdx;
		if (ctx.column.dataIndex == 'isMasterfiled' || ctx.column.dataIndex == 'isKeyed' || ctx.column.dataIndex == 'isQCQA') {
			return false;
		} else if (ctx.column.dataIndex == "auditSent" || ctx.column.dataIndex == "followedUp" || ctx.column.dataIndex == "clientApprovedOn") {
			if (ctx.record.get('isAuditSent') == 0 && ctx.column.dataIndex == "auditSent") {
				return false;
			} else if (ctx.record.get('isFollowedUp') == 0 && ctx.column.dataIndex == "followedUp") {
				return false;
			} else if (ctx.record.get('isClientApproved') == 0 && ctx.column.dataIndex == "clientApprovedOn") {
				return false;
			} else if (ctx.column.dataIndex == "auditSent" && !Permission.isUserAuthorized('WorkList_Audit_Sent', null)) {
				return false;
			} else if (ctx.column.dataIndex == "followedUp" && !Permission.isUserAuthorized('WorkList_Followed_Up', null)) {
				return false;
			} else if (ctx.column.dataIndex == "clientApprovedOn" && !Permission.isUserAuthorized('WorkList_Client_Approved_On', null)) {
				return false;
			}
			ctx.record.set(ctx.column.dataIndex, Ext.util.Format.date(ctx.record.get(ctx.column.dataIndex), 'Y-m-d'));
		} else if (ctx.column.dataIndex == "notes" && !Permission.isUserAuthorized('WorkList_Notes', null)) {
			return false;
		}
	},
	
	onGridEditorEdit : function(editor, ctx, eOpts) {
		var me = this;
		if (ctx.column.dataIndex == "auditSent" || ctx.column.dataIndex == "followedUp" || ctx.column.dataIndex == "clientApprovedOn") {
			if (ctx.record.get('isAuditSent') == 0 && ctx.column.dataIndex == "auditSent") {
				ctx.record.set('auditSent', '');
			} else if (ctx.record.get('isFollowedUp') == 0 && ctx.column.dataIndex == "followedUp") {
				ctx.record.set('followedUp', '');
			} else if (ctx.record.get('isClientApproved') == 0 && ctx.column.dataIndex == "clientApprovedOn") {
				ctx.record.set('clientApprovedOn', '');
			} else {
			    ctx.record.set(ctx.column.dataIndex, Ext.util.Format.date(ctx.record.get(ctx.column.dataIndex), 'Y-m-d'));
			}
		}
	},
    
	onCheckColumnMasterfiled : function (checkcolumn, rowIndex, checked, record, eOpts) {
		var me = this;
		var selectedRecord = me.getStore('workListDetails').getAt(rowIndex);
        if (checked) {
        	selectedRecord.set('masterfiledUpdatedUser', Helper.getLoginData().userId);
    		selectedRecord.set('masterfiledUpdatedBy', Helper.getLoginUserId());
        } else {
        	if (selectedRecord.get('isMasterfiledModified') == 0) {
	        	selectedRecord.set('masterfiledUpdatedUser', '');
	        	selectedRecord.set('masterfiledUpdatedBy', null);
        	} else {
        		selectedRecord.set('masterfiledUpdatedUser', Helper.getLoginData().userId);
        		selectedRecord.set('masterfiledUpdatedBy', Helper.getLoginUserId());
        	}
        }
    },
    
    onCheckColumnKeyed : function (checkcolumn, rowIndex, checked, record, eOpts) {
    	var me = this;
    	var selectedRecord = me.getStore('workListDetails').getAt(rowIndex);
        if (checked) {
        	selectedRecord.set('keyedUpdatedUser', Helper.getLoginData().userId);
        	selectedRecord.set('keyedUpdatedBy', Helper.getLoginUserId());
        } else {
        	if (selectedRecord.get('isKeyedModified') == 0) {
	        	selectedRecord.set('keyedUpdatedUser', '');
	        	selectedRecord.set('keyedUpdatedBy', null);
        	} else {
        		selectedRecord.set('keyedUpdatedUser', Helper.getLoginData().userId);
            	selectedRecord.set('keyedUpdatedBy', Helper.getLoginUserId());
        	}
        }
    },
    
    onCheckColumnQCQA : function (checkcolumn, rowIndex, checked, record, eOpts) {
    	var me = this;
    	var selectedRecord = me.getStore('workListDetails').getAt(rowIndex);
        if (checked) {
        	selectedRecord.set('qcqaUpdatedUser', Helper.getLoginData().userId);
        	selectedRecord.set('qcqaUpdatedBy', Helper.getLoginUserId());
        } else {
        	if (selectedRecord.get('isQCQAModified') == 0) {
	        	selectedRecord.set('qcqaUpdatedUser', '');
	        	selectedRecord.set('qcqaUpdatedBy', null);
        	} else {
        		selectedRecord.set('qcqaUpdatedUser', Helper.getLoginData().userId);
            	selectedRecord.set('qcqaUpdatedBy', Helper.getLoginUserId());
        	}
        }
    },
    
    onCheckColumnAuditSent : function (checkcolumn, rowIndex, checked, record, eOpts) {
    	var me = this;
    	var selectedRecord = me.getStore('workListDetails').getAt(rowIndex);
        if (checked) {
        	selectedRecord.set('auditSent', Ext.util.Format.date(new Date(), Helper.getDefaultDateFormat()));
			selectedRecord.set('auditSentTime', Ext.Date.format((Ext.Date.add(new Date(), Ext.Date.DAY, 0)), 'H:i'));
        } else {
        	selectedRecord.set('auditSent', '');
			selectedRecord.set ('auditSentTime', '');
        }
    },
    
    onCheckColumnFollowedUp : function (checkcolumn, rowIndex, checked, record, eOpts) {
    	var me = this;
    	var selectedRecord = me.getStore('workListDetails').getAt(rowIndex);
        if (checked) {
        	selectedRecord.set('followedUp', Ext.util.Format.date(new Date(), Helper.getDefaultDateFormat()));
        } else {
        	selectedRecord.set('followedUp', '');
        }
    },
    
    onCheckColumnClientApproved : function (checkcolumn, rowIndex, checked, record, eOpts) {
    	var me = this;
    	var selectedRecord = me.getStore('workListDetails').getAt(rowIndex);
        if (checked) {
        	selectedRecord.set('clientApprovedOn', Ext.util.Format.date(new Date(), Helper.getDefaultDateFormat()));
        } else {
        	selectedRecord.set('clientApprovedOn', '');
        }
    },

    getClientParentList : function(eorId) {
    	var me = this;
		var clientParentStore = me.getStore('clientParentComboList');
		clientParentStore.getProxy().setExtraParams({
			'eorId' : eorId
		});
		clientParentStore.load();
    },
    
	getClientList : function(eorId, clientName, clientId) {
		var me = this;
		var clientStore = me.getStore('clientComboList');
		clientStore.getProxy().setExtraParams({
			'eorId' : eorId,
			'clientName' : clientName,
			'clientId' : (clientId == null ? 0 : clientId)
		});
		clientStore.load(function(records, operation, success) {
			if (success) {
				if (records.length == 1) {
					var selectedRecord = clientStore.getAt(0);
					var clientCombo = me.lookupReference('clientCombo');
					clientCombo.select(selectedRecord);
					clientCombo.fireEvent('select', clientCombo, selectedRecord);
				} else if (records.length > 1 && me.clientSearch) {
					var clientCombo = me.lookupReference('clientCombo');
					clientCombo.getStore().clearFilter();
					clientCombo.expand();
				}
			}
		});
	},
	
	onClientSelect : function(cmb, record, eOpts) {
		var me = this;
		me.lookupReference('projectCombo').clearValue();
		me.lookupReference('batchCombo').clearValue();
		me.lookupReference('projectType').clearValue();
		me.getStore('batchComboList').removeAll();
		var projectComboStore = me.getStore('projectComboList');
		projectComboStore.getProxy().setExtraParams({
			'clientId' : me.lookupReference('clientCombo').getValue(),
			'projectId' : 0
		});
		projectComboStore.load();
		me.loadProjectType();
	},
	
	onClientEnter : function(field, e) {
		var me = this;
		if (e.getKey() == e.ENTER) {
			Helper.setClientId(0);
			me.refreshClientList(true);
			me.lookupReference('clientCombo').setValue(0);
		}
		me.clientSearch = true;
		me.lookupReference('projectCombo').clearValue();
		me.lookupReference('batchCombo').clearValue();
		me.getStore('batchComboList').removeAll();
		me.lookupReference('projectType').clearValue();
	},
	
	onLastUpdatedByEnter : function(field, e){
		var me = this;
	    var lastUpdatedBy = field.getValue();

		if(e.getKey() == e.ENTER && lastUpdatedBy.length >= 3){
		var store = me.getStore('batchesLastUpdatedByList');
		store.getProxy().setExtraParams({
			'updatedBy' : lastUpdatedBy
		});
		store.load(function(records, opertaion, success){
			if(success) {
				field.expand();
			}
			
		});
			
		}
		
	},
	refreshClientList : function(isEnter) {
		var me = this;
		var eorCombo = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		var clientCombo = me.lookupReference('clientCombo');
		if (Helper.getClientId() > 0) {
			// if user locked to one client, don't fetch data
			var clientStore = me.getStore('clientComboList');

			// search for client name in existing store data if not find then make remote method call to fetch client list
			var recordIndex = clientStore.findExact('clientName', clientCombo.getRawValue(), 0, true, false, false);
			if (recordIndex >= 0) {
				clientStore.sort('clientName', 'Asc');
				var record = clientStore.getAt(recordIndex);
				clientCombo.setValue(record.get('clientId'));
			} else {
				me.getClientList(eorCombo.getValue(), '', 0);
			}
		} else {
			if (Helper.getEorId() > 0) {
				if (isEnter) {
					me.getClientList(eorCombo.getValue(), clientCombo.getRawValue(), 0);
				} else {
					me.getClientList(eorCombo.getValue(), clientCombo.getRawValue(), clientCombo.getValue());
				}
			}
		}
	},
	
	onBlur : function(field) {
		var me = this;
		var clientCombo = me.lookupReference('clientCombo');
		if (!clientCombo.getRawValue() || clientCombo.getRawValue() == '') {
			me.getStore('projectComboList').removeAll();
			me.getStore('batchComboList').removeAll();
			me.getStore('projectTypeList').removeAll();
		}
	},
	
	onProjectSelect : function(combo, record, eOpts) {
		var me = this;
		me.lookupReference('batchCombo').clearValue();
		var batchComboStore = me.getStore('batchComboList');
		batchComboStore.getProxy().setExtraParams({
			'projectId' : me.lookupReference('projectCombo').getValue()
		});
		batchComboStore.load();
		me.loadProjectType();
	},
	
	onIncludeAdditionalChange : function(checkbox, newValue, oldValue, eOpts) {
		var me = this;
		var additionalCoordinatorColumn = me.lookupReference('additionalCoordinatorColumn');
		
		if (additionalCoordinatorColumn) {
			if (newValue) {
				additionalCoordinatorColumn.show();
			} else {
				additionalCoordinatorColumn.hide();
			}
		}
		
		// Refresh the grid data if it's already loaded
		var workListStore = me.getStore('workListDetails');
		if (workListStore && workListStore.getCount() > 0) {
			me.fetchWorkListDetails();
		}
	},
	
	getCoordinatorList : function() {
		var me = this;
		var coordinatorStore = me.getStore('coordinatorComboList');
		coordinatorStore.getProxy().setExtraParams({
			'eorId' : Helper.getEorId()
		});
		coordinatorStore.load();
	},

	onSearchBtnClick : function(btn) {
		var me = this;
		me.fetchWorkListDetails();
	},

	fetchWorkListDetails : function() {
		var me = this;
		var currentForm = me.lookupReference('panelWorkListSearch').getValues();
		if (me.isValidWorkList(currentForm)) {
			if (currentForm.fromDueDate == '' && currentForm.toDueDate == '') {
				//future 2 weeks from current date
				var date = new Date();
				date.setDate(date.getDate() + 4 * 7);
				currentForm.toDueDate = Ext.util.Format.date(new Date(date), Helper.getDefaultDateFormat());
				//past 6 months from current date
				var d = new Date();
				d.setMonth(d.getMonth() - 6);
				currentForm.fromDueDate = Ext.util.Format.date(new Date(d), Helper.getDefaultDateFormat());
				me.lookupReference('dspSearchMessage').setValue("<span><b> (Search result data displays information from 6 months prior to 1 month in the future of the current date)</span>");
			} else {
				me.lookupReference('dspSearchMessage').setValue();
			}
			//set coordinator id to current logged in user id if coordinator is selected but no value in coordinator combo
			me.resolveCoordinatorUserId(currentForm);
			var workListStore = me.getStore('workListDetails');
			workListStore.getProxy().setExtraParams({
				'eorId' : Helper.getEorId(),
				'clientId' : me.safeParam(currentForm.clientId),
				'projectId' : me.safeParam(currentForm.projectId),
				'batchId' : me.safeParam(currentForm.batchId),
				'clientTypeId' : me.safeParam(currentForm.clientTypeId),
				'projectTypeId' : me.safeParam(currentForm.contractTypeId),
				'officeId' : me.safeParam(currentForm.officeId),
				'coordinatorUserId' : me.safeParam(currentForm.securityUserId),
				'batchStatus' : me.safeParam(currentForm.batchStatus),
				'fromDueDate' : me.safeParam(currentForm.fromDueDate),
				'toDueDate' : me.safeParam(currentForm.toDueDate),
				'updatedBy' : me.safeParam(currentForm.updateUser),
				'clientParentId' : me.safeParam(currentForm.clientParentId),
				'checkPrintDate' : me.safeParam(currentForm.checkPrintDate),
				'isToIncludeAdditional' : me.safeParam(currentForm.isToIncludeAdditional)
			});
			workListStore.load(function(records, operation, success) {
				if (success) {
					if (workListStore.getCount() < 1) {
						me.lookupReference('dspTotalTimecards').setValue(0);
						me.lookupReference('dspTotalBatches').setValue(0);
						me.lookupReference('dspTotalGross').setValue(0.00);
						Helper.showMessage("Search completed", "No Work List Data found for these parameters.", null, Ext.MessageBox.ERROR);
					} else {
						var result = Ext.decode(operation._response.responseText);
						me.lookupReference('dspTotalTimecards').setValue(result.totalsData.numberOfTimecards);
						me.lookupReference('dspTotalBatches').setValue(result.totalsData.totalBatches);
						me.lookupReference('dspTotalGross').setValue(result.totalsData.batchTotalGross);
					}
				}
			});
		} else {
			Helper.showMessage("Error", 'Please use any of the below parameters when the batch status is selected as "Sent to GL" or "Unclaimed" or "Select All"<br><br>"Client"/"Project"/"Batch" or "From Due Date and To Due Date"', null, Ext.MessageBox.ERROR);
		}
	},
	
	isValidWorkList : function(currentForm) {
		var me = this;
		if (!Ext.isEmpty(currentForm.clientId) || !Ext.isEmpty(currentForm.projectId) || !Ext.isEmpty(currentForm.batchId) || (!Ext.isEmpty(currentForm.fromDueDate) && !Ext.isEmpty(currentForm.toDueDate))) {
			return true;
		} else {
			if ((currentForm.batchStatus.length > 0 && (currentForm.batchStatus.includes("Sent to GL") || currentForm.batchStatus.includes("Unclaimed"))) || currentForm.batchStatus.includes("All")) {
				return false;
			}
		}
		return true;
	},
	
	onClearBtnClick : function() {
		var me = this;
		var store = me.getStore('workListDetails'); 
		store.proxy.extraParams = {};
		store.removeAll();
		me.clientSearch = false;
		me.lookupReference('panelWorkListSearch').reset();
		me.lookupReference('dspSearchMessage').setValue();
		me.lookupReference('dspTotalTimecards').setValue(0);
		me.lookupReference('dspTotalBatches').setValue(0);
		me.lookupReference('dspTotalGross').setValue(0.00);
		me.getStore('projectComboList').removeAll();
		me.getStore('batchComboList').removeAll();
		me.getStore('projectTypeList').removeAll();
		me.refreshClientList(true);
	},
	
	onRefreshBtnClick : function() {
		var me = this;
		me.getCoordinatorList();
	  //me.getBatchesLastUpdatedByList();
		me.getStore('workListDetails').load(function(records, operation, success) {
			if (success) {
				if (me.getStore('workListDetails').getCount() < 1) {
					me.lookupReference('dspTotalTimecards').setValue(0);
					me.lookupReference('dspTotalBatches').setValue(0);
					me.lookupReference('dspTotalGross').setValue(0.00);
					Helper.showMessage("Search completed", "No Work List Data found for these parameters.", null, Ext.MessageBox.ERROR);
				} else {
					var result = Ext.decode(operation._response.responseText);
					me.lookupReference('dspTotalTimecards').setValue(result.totalsData.numberOfTimecards);
					me.lookupReference('dspTotalBatches').setValue(result.totalsData.totalBatches);
					me.lookupReference('dspTotalGross').setValue(result.totalsData.batchTotalGross);
				}
			}
		});
	},
	
	onSaveBtnClick : function(btn) {
		var me = this;
		var workListStore = me.getStore('workListDetails');
		if (workListStore.getModifiedRecords().length == 0) {
			Ext.MessageBox.show({
				title : 'Error',
				msg : 'No Work List Data have been changed.',
				buttons : Ext.MessageBox.OK,
				animateTarget : btn != null ? btn.el : null,
				icon : Ext.MessageBox.ERROR
			});
			return;
		}
		var workListDto = [];
		var noOfModifiedWorkList = workListStore.getModifiedRecords();
		for (var i = 0; i < noOfModifiedWorkList.length; i++ ) {
			var workList = {};
			workList.batchId = noOfModifiedWorkList[i].get('batchId');
			workList.isMasterfiled = noOfModifiedWorkList[i].get('isMasterfiled') == true ? 1 : 0;
			workList.masterfiledUpdatedBy = noOfModifiedWorkList[i].get('masterfiledUpdatedBy');
			if (noOfModifiedWorkList[i].modified.isMasterfiled != undefined || noOfModifiedWorkList[i].modified.masterfiledUpdatedBy != undefined) {
				if (noOfModifiedWorkList[i].modified.isMasterfiled != noOfModifiedWorkList[i].get('isMasterfiled') 
						|| noOfModifiedWorkList[i].modified.masterfiledUpdatedBy != noOfModifiedWorkList[i].get('masterfiledUpdatedBy')) {
					workList.isMasterfiledModified = 1;
				}
			} else {
				workList.isMasterfiledModified = 0;
			}
			workList.isKeyed = noOfModifiedWorkList[i].get('isKeyed') == true ? 1 : 0;
			workList.keyedUpdatedBy = noOfModifiedWorkList[i].get('keyedUpdatedBy');
			if (noOfModifiedWorkList[i].modified.isKeyed != undefined || noOfModifiedWorkList[i].modified.keyedUpdatedBy != undefined) {
				if (noOfModifiedWorkList[i].modified.isKeyed != noOfModifiedWorkList[i].get('isKeyed') 
						|| noOfModifiedWorkList[i].modified.keyedUpdatedBy != noOfModifiedWorkList[i].get('keyedUpdatedBy')) {
					workList.isKeyedModified = 1;
				}
			} else {
				workList.isKeyedModified = 0;
			}
			workList.isAuditSent = noOfModifiedWorkList[i].get('isAuditSent') == true ? 1 : 0;
			workList.auditSent = noOfModifiedWorkList[i].get('auditSent');
			if (noOfModifiedWorkList[i].modified.isAuditSent != undefined && noOfModifiedWorkList[i].modified.auditSent != undefined) {
				if (noOfModifiedWorkList[i].modified.auditSent != noOfModifiedWorkList[i].get('auditSent')) {
					workList.isAuditSentModified = 1;
				}
			} else {
				workList.isAuditSentModified = 0;
			}
			workList.isFollowedUp = noOfModifiedWorkList[i].get('isFollowedUp') == true ? 1 : 0;
			workList.followedUp = noOfModifiedWorkList[i].get('followedUp');
			if (noOfModifiedWorkList[i].modified.isFollowedUp != undefined && noOfModifiedWorkList[i].modified.followedUp != undefined) {
				if (noOfModifiedWorkList[i].modified.followedUp != noOfModifiedWorkList[i].get('followedUp')) {
					workList.isFollowedUpModified = 1;
				}
			} else {
				workList.isFollowedUpModified = 0;
			}
			workList.notes = noOfModifiedWorkList[i].get('notes');
			if (noOfModifiedWorkList[i].modified.notes != undefined) {
				if (noOfModifiedWorkList[i].modified.notes != noOfModifiedWorkList[i].get('notes')) {
					workList.isNotesModified = 1;
				}
			} else {
				workList.isNotesModified = 0;
			}
			workList.isQCQA = noOfModifiedWorkList[i].get('isQCQA') == true ? 1 : 0;
			workList.qcqaUpdatedBy = noOfModifiedWorkList[i].get('qcqaUpdatedBy');
			if (noOfModifiedWorkList[i].modified.isQCQA != undefined || noOfModifiedWorkList[i].modified.qcqaUpdatedBy != undefined) {
				if (noOfModifiedWorkList[i].modified.isQCQA != noOfModifiedWorkList[i].get('isQCQA')
						|| noOfModifiedWorkList[i].modified.qcqaUpdatedBy != noOfModifiedWorkList[i].get('qcqaUpdatedBy')) {
					workList.isQCQAModified = 1;
				}
			} else {
				workList.isQCQAModified = 0;
			}
			workList.isClientApproved = noOfModifiedWorkList[i].get('isClientApproved') == true ? 1 : 0;
			workList.clientApprovedOn = noOfModifiedWorkList[i].get('clientApprovedOn');
			if (noOfModifiedWorkList[i].modified.isClientApproved != undefined && noOfModifiedWorkList[i].modified.clientApprovedOn != undefined) {
				if (noOfModifiedWorkList[i].modified.clientApprovedOn != noOfModifiedWorkList[i].get('clientApprovedOn')) {
					workList.isClientApprovedModified = 1;
				}
			} else {
				workList.isClientApprovedModified = 0;
			}
			if(!Ext.isEmpty(noOfModifiedWorkList[i].get('auditSentTime'))){
				var isValid = /^([0-1]?[0-9]|2[0-3]):([0-5][0-9])?$/.test(noOfModifiedWorkList[i].get('auditSentTime'));
				if(!isValid){
				 Helper.showMessage('Error', 'Invalid audit sent time. Please follow format HH:MM', null, Ext.MessageBox.ERROR);
				//auditSentTime.focus();
				 return false;
				} else {
					workList.auditSentTime = noOfModifiedWorkList[i].get('auditSentTime');
				}
			}
			if (noOfModifiedWorkList[i].modified.auditSentTime != undefined) {
				if (noOfModifiedWorkList[i].modified.auditSentTime != noOfModifiedWorkList[i].get('auditSentTime')) {
					workList.isAuditSentTimeModified = 1;
				}
			} else {
				workList.isAuditSentTimeModified = 0;
			}
			workListDto.push(workList);
		}
		
		Ext.Ajax.request({
			url : 'workListController/updateWorkListDetailsInBatch',
			method : 'POST',
			jsonData : workListDto,
			success : function(response) {
				me.getStore('workListDetails').load();
			},
			failure : function(response) {
				//console.log('failure');
			}
		});
	},
	
	onExportExcelBtnClick : function() {
		var me = this;
		var currentForm = me.lookupReference('panelWorkListSearch').getValues();
		if (me.isValidWorkList(currentForm)) {
			if (currentForm.fromDueDate == '' && currentForm.toDueDate == '') {
				//future 2 weeks from current date
				var date = new Date();
				date.setDate(date.getDate() + 4 * 7);
				currentForm.toDueDate = Ext.util.Format.date(new Date(date), Helper.getDefaultDateFormat());
				//past 6 months from current date
				var d = new Date();
				d.setMonth(d.getMonth() - 6);
				currentForm.fromDueDate = Ext.util.Format.date(new Date(d), Helper.getDefaultDateFormat());
			}
			//set coordinator id to current logged in user id if coordinator is selected but no value in coordinator combo
			me.resolveCoordinatorUserId(currentForm);
			var workListStore = me.getStore('workListDetails');
			if (workListStore.getCount() > 0) {
				var paramsObject = {
						'eorId' : Helper.getEorId(),
						'clientId' : me.safeParam(currentForm.clientId),
						'projectId' : me.safeParam(currentForm.projectId),
						'batchId' : me.safeParam(currentForm.batchId),
						'clientTypeId' : me.safeParam(currentForm.clientTypeId),
						'projectTypeId' : me.safeParam(currentForm.contractTypeId),
						'officeId' : me.safeParam(currentForm.officeId),
						'coordinatorUserId' : me.safeParam(currentForm.securityUserId),
						'batchStatus' : me.safeParam(currentForm.batchStatus),
						'fromDueDate' : me.safeParam(currentForm.fromDueDate),
						'toDueDate' : me.safeParam(currentForm.toDueDate),
						'updatedBy' : me.safeParam(currentForm.updateUser),
						'clientParentId' : me.safeParam(currentForm.clientParentId),
						'checkPrintDate' : me.safeParam(currentForm.checkPrintDate),
						'isToIncludeAdditional' : me.safeParam(currentForm.isToIncludeAdditional)
				};
				me.sendAjaxRequestforWorkListExport('workListController/getWorkListExportExcel', paramsObject);
			} else {
				Helper.showMessage('Error', 'There are no rows to export.', null, Ext.MessageBox.ERROR);
			}
		} else {
			Helper.showMessage("Error", 'Please use any of the below parameters when the batch status is selected as "Sent to GL" or "Select All"<br><br>"Client"/"Project"/"Batch" or "From Due Date and To Due Date"', null, Ext.MessageBox.ERROR);
		}
	},
	
	sendAjaxRequestforWorkListExport : function(serviceUrl, paramsObject) {
		window.open(serviceUrl + "?eorId=" + paramsObject.eorId
				+ "&clientId=" + paramsObject.clientId + "&projectId=" + paramsObject.projectId + "&batchId=" + paramsObject.batchId + "&clientTypeId=" + paramsObject.clientTypeId + "&projectTypeId=" + paramsObject.projectTypeId
				+ "&officeId=" + paramsObject.officeId + "&coordinatorUserId=" + paramsObject.coordinatorUserId + "&batchStatus=" + paramsObject.batchStatus + "&fromDueDate=" + paramsObject.fromDueDate
				+ "&toDueDate=" + paramsObject.toDueDate + "&updatedBy=" + paramsObject.updatedBy + "&clientParentId=" + paramsObject.clientParentId  + "&checkPrintDate=" + paramsObject.checkPrintDate + "&isToIncludeAdditional=" + paramsObject.isToIncludeAdditional, "_blank");
		return;
	},
	
	enableOrDisableGridColumns : function() {
		var me = this;
		if (!Permission.isUserAuthorized('WorkList_Masterfiled', null)) {
			me.lookupReference('masterfiledColumn').disable();
		}
		if (!Permission.isUserAuthorized('WorkList_Checked_Keyed', null)) {
			me.lookupReference('checkedKeyedColumn').disable();
		}
		if (!Permission.isUserAuthorized('WorkList_QC_QA', null)) {
			me.lookupReference('qcqaColumn').disable();
		}
		if (!Permission.isUserAuthorized('WorkList_Audit_Sent', null)) {
			me.lookupReference('auditSentColumn').disable();
			me.lookupReference('auditSentOnColumn').disable();
		}
		if (!Permission.isUserAuthorized('WorkList_Followed_Up', null)) {
			me.lookupReference('followedUpColumn').disable();
			me.lookupReference('followedUpOnColumn').disable();
		}
		if (!Permission.isUserAuthorized('WorkList_Notes', null)) {
			me.lookupReference('notesColumn').disable();
		}
		if (!Permission.isUserAuthorized('WorkList_Client_Approved_On', null)) {
			me.lookupReference('clientApprovedColumn').disable();
			me.lookupReference('clientApprovedOnColumn').disable();
		}
	},
	
	openBatchTimeCardDetail : function(view, record, item, index, e, eOpts) {
		var me = this;
		if(record.data.batchStatus.toString().toLowerCase() === 'unclaimed') {
			Helper.showMessage('Information', 'Can not load \'UNCLAIMED\' batches.', null, Ext.MessageBox.INFO);
			return;
		}
		var headerBatchCombo = Ext.ComponentQuery.query('#headerBatchComboItemId')[0];
		var batchNumber = record.get('batchId');
		headerBatchCombo.setValue(batchNumber);
		localStorage.setItem('batchId', batchNumber);
		Helper.removeDependentTabItem('isBatchHeaderDependent');
		Helper.setBatchId(batchNumber);
		var headerController = Ext.ComponentQuery.query('app-header')[0].getController();
		headerController.getBatchDetailByBatchNumber(batchNumber, Helper.getEorId(), 0);
	},
	
	loadProjectType : function() {
		var me = this;
		var clientCmb = me.lookupReference('clientCombo');
		var projectCmb = me.lookupReference('projectCombo');
		var projectTypeStore = me.getStore('projectTypeList');
		if (projectCmb.getValue()) {
			projectTypeStore.getProxy().setExtraParams({
				'clientId' : clientCmb.getValue(),
				'projectId' : projectCmb.getValue()
			});
			projectTypeStore.load();
		} else {
			projectTypeStore.getProxy().setExtraParams({
				'clientId' : clientCmb.getValue()
			});
			projectTypeStore.load();
		}
	},
	
	getBatchesLastUpdatedByList : function(lastUpdatedBy) {
		var me = this;
		var store = me.getStore('batchesLastUpdatedByList');
		store.getProxy().setExtraParams({
			'updatedBy' : lastUpdatedBy
		});
		store.load();
	},
	
	onSavePageViewBtnClick : function () {
		var me = this;
		var grid = me.lookupReference('workListGrid');
		var pageViewId = me.lookupReference('userPreferencePageViewId'),
			updateCount = me.lookupReference('updateCount'),
			defaultViewBtn = me.lookupReference('defaultPageViewRef');
		var params = {};
		params.userPreferencePageViewId = me.lookupReference('userPreferencePageViewId').getValue();
		params.eorId = Helper.getEorId();
		params.updateUser = Helper.getLoginUserId();
		params.isDefault = 1;
		params.viewName = 'Work List Column Order';
		params.pageViewType = grid.getReference();
		params.pageViewColumns = me.getColumnsViewOrder();
		params.deleted = 0;
		params.updateCount = me.lookupReference('updateCount').getValue();
		
		this.showProgressWindow('Saving User Preference View, please wait...', 'Saving...');
		UserPreferencePageView.saveUserPreferenceGridColumns(pageViewId, updateCount, params, defaultViewBtn);
	},
	
	afterWorkListRender : function () {
		var me = this;
		var defaultViewBtn = me.lookupReference('defaultPageViewRef'),
			saveViewBtn = me.lookupReference('savePageViewRef'),
			grid = me.lookupReference('workListGrid');
		defaultViewBtn.disable();
		saveViewBtn.disable();
		me.defaultGridColumnView = me.getColumnsViewOrder();
		var pageViewId = me.lookupReference('userPreferencePageViewId'),
			updateCount = me.lookupReference('updateCount');
		var paramsObject = {
			eorId : Helper.getEorId(),
			updateUser :  Helper.getLoginUserId(),
			pageViewType : grid.getReference(),
			isDefault : 1
		};
		
		UserPreferencePageView.getUserPreferenceGridColumns(grid, pageViewId, updateCount, paramsObject, saveViewBtn, defaultViewBtn);
	},
	
	getColumnsViewOrder : function() {
		var me = this;
		var gridCol = me.lookupReference('workListGrid').getColumns();
        var parentColumns = [];

        for (var i = 0; i < gridCol.length; i++) {
			var colConfig = {
				dataIndex : gridCol[i].dataIndex,
				width : gridCol[i].width ? gridCol[i].width : undefined,
				text : gridCol[i].text,
				hidden : gridCol[i].hidden
			};
			parentColumns.push(colConfig);
		}
		
		var recordToInsertOrUpdate = {
            ColumnsOrder : parentColumns  
        };
		return Ext.encode(recordToInsertOrUpdate);
	},
	
	onDefaultPageViewBtnClick : function() {
		var me = this;
		var defaultViewBtn = me.lookupReference('defaultPageViewRef');
		var grid = me.lookupReference('workListGrid');
		var params = {
			'eorId' : Helper.getEorId(),
			'updateUser' : Helper.getLoginUserId(),
			'pageViewType' : grid.getReference(),
			'isDefault' : 1
		};
		UserPreferencePageView.deleteUserPreferenceGridColumns(params, defaultViewBtn);
		if (me.defaultGridColumnView != null) {
			UserPreferencePageView.loadDefaultGridView(grid.getColumns(), me.defaultGridColumnView, grid);
		}
	},
	
	onBatchCoverSheetBtnClick : function(btn) {
		var me = this;
		var selectedRecord = me.lookupReference('workListGrid').getSelection()[0];
		if (selectedRecord == undefined) {
			Helper.showMessage('Error', 'You must select a batch in order to generate batch cover sheet', null, Ext.MessageBox.ERROR);
			return false;
		}
		
		var tabPanel = Ext.ComponentQuery.query('#centerTabPanelItemId')[0];
		var batchCoverSheetTab = Ext.ComponentQuery.query('eor-batchcoversheet', tabPanel)[0];
		if (batchCoverSheetTab != undefined) {
			tabPanel.remove(batchCoverSheetTab);
		}

		Helper.showScreen("Batch Cover Sheet", "Batch Cover Sheet", '', 'eor-batchcoversheet', me, false, '');
		var batchCoverSheetView = Ext.ComponentQuery.query('eor-batchcoversheet')[0];
		var batchCoverSheetViewController = batchCoverSheetView.getController();
		
		//setting read only for existing radio group fields
		batchCoverSheetViewController.lookupReference('payrollSource').setReadOnly(true);
		batchCoverSheetViewController.lookupReference('checkDelivery').setReadOnly(true);
		batchCoverSheetViewController.lookupReference('invoiceDelivery').setReadOnly(true);
		batchCoverSheetViewController.lookupReference('isNonUnionOnly').setReadOnly(true);
		batchCoverSheetViewController.lookupReference('isUploadFiles').setReadOnly(true);
		batchCoverSheetViewController.lookupReference('isLineNumbers').setReadOnly(true);
		batchCoverSheetViewController.lookupReference('usesSoftware').setReadOnly(true);
		batchCoverSheetViewController.lookupReference('isAcceptsNonUnionGuarantees').setReadOnly(true);
		batchCoverSheetViewController.lookupReference('officeAbbreviation').setReadOnly(true);
		
		batchCoverSheetViewController.lookupReference('batchSearchField').setValue(selectedRecord.get('batchId'));
		
		batchCoverSheetViewController.batchId = selectedRecord.get('batchId');
		batchCoverSheetViewController.updatedBy = Helper.getLoginUserId();
		
		var batchCoverSheetStore = batchCoverSheetViewController.getStore('getBatchCoverSheetData');
		batchCoverSheetStore.getProxy().setExtraParams({
			'batchId' : selectedRecord.get('batchId'),
			'updatedBy' : Helper.getLoginUserId()
		});
		batchCoverSheetStore.load(function(records, operation, success) {
			if (success) {
				if (batchCoverSheetStore.getAt(0) != null) {
					batchCoverSheetViewController.lookupReference('batchCoverSheetForm').loadRecord(batchCoverSheetStore.getAt(0));
					batchCoverSheetViewController.lookupReference('batchCoverSheetSaveBtn').enable();
					batchCoverSheetViewController.lookupReference('batchCoverSheetRefreshBtn').enable();
					batchCoverSheetViewController.lookupReference('batchCoverSheetGenerateReportBtn').enable();
				}
			}
		});
	},

	isPayrollCoordinator: function (securityUserId) {
		var me = this;
		var paramsObject = {
			securityUserId: securityUserId
		};
		Ext.Ajax.request({
			url: 'workListController/isPayrollCoordinator',
			timeout: 320000,
			method: 'GET',
			params: paramsObject,
			success: function (response) {
				try {
					if (response.responseText != undefined && response.responseText != '') {
						me.lookupReference('coordinator').setValue(response.responseText);
						me.fetchWorkListDetails();
					}
				} catch (ex) {
					Ext.MessageBox.hide();
					if (ex.Message) {
						Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
					}
				}
			},
			failure: function (response) {
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				}
			}
		});
	}
});