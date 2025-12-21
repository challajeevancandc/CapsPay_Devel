/**
 * Main -> EOR - PreInvoice/audit detail viewcontroller.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.eor.preinvoiceaudit.PreInvoiceAuditController', {
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on respective button click
	 */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	alias : 'controller.main-eor-preinvoiceaudit-viewctrl',
	requires : ['CapsPay.view.common.note.NoteWindow', 'CapsPay.view.mainview.eor.errorwin.ErrorWin', 'CapsPay.model.eor.GtnMessage','CapsPay.view.mainview.eor.preinvoiceaudit.exportreport.ExportReportWindow'],
    defaultGridColumnView : null,
	
	checkPreviledgeBeforeViewRender : function() {
		// Write code here to enable /hide any button based upon
		// priviledge
		var me = this;
		if (!Permission.isUserAuthorized("PreInvAudit",null)) {
			me.lookupReference('btnUpdateDueDate').hide();
			me.lookupReference('btnUnConsolidate').hide();
			me.lookupReference('btnReRunInvoicing').hide();
			me.lookupReference('btnRegenerateReports').hide();
			me.lookupReference('btnFinalize').hide();
		}
		if (Permission.isUserAuthorized("InvoiceFinalize",null)) {
			me.lookupReference('btnFinalize').show();
		} else {
			me.lookupReference('btnFinalize').hide();
		}
		if (!Permission.isUserAuthorized("SaveAutoFinalize",null)) {
			me.lookupReference('btnSaveAuto').hide();			
		}
        me.loadSavedPageView();
	},

    loadSavedPageView : function() {
        var me = this;
        var grid = me.lookupReference('preInvoiceAuditListGrid');
        var saveViewBtn = me.lookupReference('savePageViewRef');
        var defaultViewBtn = me.lookupReference('defaultPageViewRef');
        var pageViewId = me.lookupReference('userPreferencePageViewId');
        var updateCount = me.lookupReference('updateCount');

        // Store default column configuration on first load only
        if (me.defaultGridColumnView == null) {
            me.defaultGridColumnView = me.getColumnsViewOrder();
        }

        // Initially disable buttons
        saveViewBtn.disable();
        defaultViewBtn.disable();

        var params = {
            'eorId' : Helper.getEorId(),
            'updateUser' : Helper.getLoginUserId(),
            'pageViewType' : grid.getReference(),
            'isDefault' : 1
        };

        UserPreferencePageView.getUserPreferenceGridColumns(
            grid,
            pageViewId,
            updateCount,
            params,
            saveViewBtn,
            defaultViewBtn
        );
    },

	populateDefaultValuesAfterViewRender : function() {
		// Write code here to populate default values in view
		// after view render
		var me = this;
		var preInvoiceOfficeStore = me.getStore('preInvoiceOfficeComboList');
		preInvoiceOfficeStore.load(function(records, operation, success) {
			if (success && records.length > 0) {
				me.getStore('preInvoiceOfficeComboList').insert(0, {
					'officeId' : 0,
					'processCenterName' : '* - ALL OFFICES'
				});
				// set Default value for office combo
				me.lookupReference('cmbPreInvoiceOffice').setValue(Helper.getLoginData().officeId);
				me.fetchPreInvoiceGroupList();
			}
		});
		// disable the buttons
		me.enableDisablebuttons(null);
		if(Helper.getLoginData() && Helper.getLoginData().queueEnabled == true){
			me.checkInvoicesProcessed();
		}
		me.updatePreInvoiceRecord();
        me.loadSavedPageView();
	},
	onPreInvoiceGroupSelection : function(selModel, selected, eOpts) {
		var me = this;
		me.lookupReference('invoiceDate').setValue(new Date());
		// to enable buttons on record selection
		var count = me.lookupReference('preInvoiceAuditListGrid').getSelection().length;
		if(count >= 1) {
			me.enableDisablebuttons(me.lookupReference('preInvoiceAuditListGrid').getSelection()[0]);
			
			var selectedRecord = me.lookupReference('preInvoiceAuditListGrid').getSelectionModel().getSelection();
			for (var i = 0; i < selectedRecord.length; i++ ) {
				if(selectedRecord[i].get('isAutoMode') == 'Y'){
					me.lookupReference('btnFinalize').disable();
				}
			}
		} else {
			me.enableDisablebuttons(null);
		}

		var selection = me.lookupReference('preInvoiceAuditListGrid').getSelection();
		if (!selection || selection.length === 0) {
			return;
		}
		var selectedRecord = selection[0].getData();
		var achDebitBtn = me.lookupReference('achDebitBtn');
		var achDebitBtnUnclick = me.lookupReference('achDebitBtnUnclick');
		var achDebitApprovedBtn = me.lookupReference('achDebitApprovedBtn');
		var achDebitNoteBtn = me.lookupReference('achDebitNoteBtn');
		var approvedUserId = me.lookupReference('approvedUserId');
		var approvedDate = me.lookupReference('approvedDate');
		var isAchDebitAuth = Permission.isUserAuthorized("ACHDebit",null);
		var isAchDebitApprovedAuth = Permission.isUserAuthorized("ACHDebitApproval",null);
		if (isAchDebitAuth && selectedRecord.isCodAchClient == 1 && selectedRecord.isAchDebit != 1 && selectedRecord.invoiceGroupStatus.toUpperCase() != 'ERRORED') {
			achDebitBtn.enable();
		} else {
			achDebitBtn.disable();
		}
		var checkPrintDate = selectedRecord.checkPrintDate;
		me.lookupReference('checkPrintDate').setValue(checkPrintDate);
		
		if(Permission.getIsMasterAdmin() 
				&& selectedRecord.isAchDebit == 1 
				&& selectedRecord.invoiceGroupStatus != 'Sent to GL'
				&& selectedRecord.isInvoiceLockedForACHDebit == 0
				&& Helper.checkTimeBefore430(selectedRecord.achDebitDate) == true ) {
			achDebitBtnUnclick.enable();
		} else {
			if(!Permission.getIsMasterAdmin()){
				achDebitBtnUnclick.hide();
			} else {
				achDebitBtnUnclick.disable();
			}
		}
		
		
		
		if (isAchDebitApprovedAuth && selectedRecord.isCodAchClient == 1 && selectedRecord.isAchDebit == 1 && selectedRecord.isAchDebitApproved != 1) {
			achDebitApprovedBtn.enable();
		} else {
			achDebitApprovedBtn.disable();
		}
		
		if (isAchDebitAuth && selectedRecord.isCodAchClient == 1 && selectedRecord.invoiceGroupStatus.toUpperCase() != 'ERRORED') {
			achDebitNoteBtn.enable();
		} else if (isAchDebitApprovedAuth && selectedRecord.isCodAchClient == 1 && selectedRecord.isAchDebit == 1 && selectedRecord.invoiceGroupStatus.toUpperCase() != 'ERRORED'){
			achDebitNoteBtn.enable();
		} else {
			achDebitNoteBtn.disable();
		}
		
		if (selectedRecord.isAchDebitApproved == 1) {
			approvedUserId.setValue(selectedRecord.achDebitApprovedByUser);
			approvedDate.setValue(Ext.util.Format.date(new Date(selectedRecord.achDebitApprovedDate), Helper.getDefaultDateTimeFormat()));
			approvedUserId.show();
			approvedDate.show();
		} else {
			approvedUserId.setValue('');
			approvedDate.setValue('');
			approvedUserId.hide();
			approvedDate.hide();
		}
		
		if (!Permission.getIsMasterAdmin() && selectedRecord.isInvoiceLockedForACHDebit == 1 && selectedRecord.invoiceGroupStatus.toUpperCase() == 'PROCESSED') {
			me.lookupReference('btnUnConsolidate').disable();
		} else {
			me.lookupReference('btnUnConsolidate').enable();
		}
		var selectedData = me.lookupReference('preInvoiceAuditListGrid').getSelectionModel().getSelection();
		if(selectedData && selectedData.length > 1) {
			me.enableDisablebuttons(null);
			me.lookupReference('btnUploadPreInvoice').enable();
			me.lookupReference('btnUploadCBEA').enable();
			me.lookupReference('btnUploadTcr').enable();
			me.lookupReference('btnExportReports').enable();
			me.lookupReference('btnSaveAuto').enable();
		}
		if (selectedRecord.invoiceGroupStatus.toUpperCase().indexOf("ERRORED") !== -1) {
			me.lookupReference('btnUploadCBEA').disable();
			me.lookupReference('btnUploadPreInvoice').disable();
			me.lookupReference('btnUploadTcr').disable();
			me.lookupReference('btnRegenerateReports').disable();
			me.lookupReference('btnPreInvoiceDisplayReports').disable();
			me.lookupReference('btnSaveAuto').disable();
		}
		if (selectedRecord.invoiceGroupStatus.toUpperCase() == "RUNNING" || selectedRecord.invoiceGroupStatus.toUpperCase() == "QUEUE") {
			me.lookupReference('btnUploadCBEA').disable();
			me.lookupReference('btnUploadPreInvoice').disable();
			me.lookupReference('btnUploadTcr').disable();
			me.lookupReference('btnSaveAuto').disable();
		}
	},
	
	enableButtonsAfterTriggerFinish : function(){
		var me = this;
		me.lookupReference('invoiceDate').setValue(new Date());
		// to enable buttons on record selection
		var count = me.lookupReference('preInvoiceAuditListGrid').getSelection().length;
		if(count >= 1) {
			me.enableDisablebuttons(me.lookupReference('preInvoiceAuditListGrid').getSelection()[0]);
		} else {
			me.enableDisablebuttons(null);
			return;
		}
		
		var selectedRecord = me.lookupReference('preInvoiceAuditListGrid').getSelection()[0].getData();
		var achDebitBtn = me.lookupReference('achDebitBtn');
		var achDebitBtnUnclick = me.lookupReference('achDebitBtnUnclick');
		var achDebitApprovedBtn = me.lookupReference('achDebitApprovedBtn');
		var achDebitNoteBtn = me.lookupReference('achDebitNoteBtn');
		var approvedUserId = me.lookupReference('approvedUserId');
		var approvedDate = me.lookupReference('approvedDate');
		var isAchDebitAuth = Permission.isUserAuthorized("ACHDebit",null);
		var isAchDebitApprovedAuth = Permission.isUserAuthorized("ACHDebitApproval",null);
		if (isAchDebitAuth && selectedRecord.isCodAchClient == 1 && selectedRecord.isAchDebit != 1 && selectedRecord.invoiceGroupStatus.toUpperCase() != 'ERRORED') {
			achDebitBtn.enable();
		} else {
			achDebitBtn.disable();
		}
		
		if(Permission.getIsMasterAdmin() 
				&& selectedRecord.isAchDebit == 1 
				&& selectedRecord.invoiceGroupStatus != 'Sent to GL'
				&& selectedRecord.isInvoiceLockedForACHDebit == 0
				&& Helper.checkTimeBefore430(selectedRecord.achDebitDate) == true ) {
			achDebitBtnUnclick.enable();
		} else {
			if(!Permission.getIsMasterAdmin()){
				achDebitBtnUnclick.hide();
			} else {
				achDebitBtnUnclick.disable();
			}
		}
		
		
		
		if (isAchDebitApprovedAuth && selectedRecord.isCodAchClient == 1 && selectedRecord.isAchDebit == 1 && selectedRecord.isAchDebitApproved != 1) {
			achDebitApprovedBtn.enable();
		} else {
			achDebitApprovedBtn.disable();
		}
		
		if (isAchDebitAuth && selectedRecord.isCodAchClient == 1 && selectedRecord.invoiceGroupStatus.toUpperCase() != 'ERRORED') {
			achDebitNoteBtn.enable();
		} else if (isAchDebitApprovedAuth && selectedRecord.isCodAchClient == 1 && selectedRecord.isAchDebit == 1 && selectedRecord.invoiceGroupStatus.toUpperCase() != 'ERRORED'){
			achDebitNoteBtn.enable();
		} else {
			achDebitNoteBtn.disable();
		}
		
		if (selectedRecord.isAchDebitApproved == 1) {
			approvedUserId.setValue(selectedRecord.achDebitApprovedByUser);
			approvedDate.setValue(Ext.util.Format.date(new Date(selectedRecord.achDebitApprovedDate), Helper.getDefaultDateTimeFormat()));
			approvedUserId.show();
			approvedDate.show();
		} else {
			approvedUserId.setValue('');
			approvedDate.setValue('');
			approvedUserId.hide();
			approvedDate.hide();
		}
		
		if (!Permission.getIsMasterAdmin() && selectedRecord.isInvoiceLockedForACHDebit == 1 && selectedRecord.invoiceGroupStatus.toUpperCase() == 'PROCESSED') {
			me.lookupReference('btnUnConsolidate').disable();
		} else {
			me.lookupReference('btnUnConsolidate').enable();
		}
		var selectedData = me.lookupReference('preInvoiceAuditListGrid').getSelectionModel().getSelection();
		if(selectedData && selectedData.length > 1) {
			me.enableDisablebuttons(null);
			if (selectedRecord.invoiceGroupStatus.toUpperCase() != 'ERRORED'){
				me.lookupReference('btnExportReports').enable();
			}
		}
		
		if (selectedRecord.invoiceGroupStatus.toUpperCase().indexOf("ERRORED") !== -1) {
			me.lookupReference('btnUploadCBEA').disable();
			me.lookupReference('btnUploadPreInvoice').disable();
			me.lookupReference('btnUploadTcr').disable();
		}
	},
	
	
	enableDisablebuttons : function(selected) {
		var me = this;
		if (selected != null) {
			me.lookupReference('btnShowErrorWarnings').enable();
			me.lookupReference('btnUpdateDueDate').enable();
			me.lookupReference('btnUnConsolidate').enable();
			me.lookupReference('btnReRunInvoicing').enable();
			me.lookupReference('btnRegenerateReports').enable();
			me.lookupReference('btnPreInvoiceDisplayReports').enable();
			me.lookupReference('btnFinalize').enable();
			me.lookupReference('btnNotes').enable();
			me.lookupReference('btnBatchAuditEntryReport').enable();
			me.lookupReference('btnClientBatchAuditEntryReport').enable();
			me.lookupReference('btnExportReports').enable();
			me.lookupReference('btnUploadCBEA').enable();
			me.lookupReference('btnUploadPreInvoice').enable();
			me.lookupReference('btnUploadTcr').enable();
			me.lookupReference('btnSaveAuto').enable();
			me.lookupReference('btnHotBudget').enable();

		} else {
			me.lookupReference('btnShowErrorWarnings').disable();
			me.lookupReference('btnUpdateDueDate').disable();
			me.lookupReference('btnUnConsolidate').disable();
			me.lookupReference('btnReRunInvoicing').disable();
			me.lookupReference('btnRegenerateReports').disable();
			me.lookupReference('btnPreInvoiceDisplayReports').disable();
			me.lookupReference('btnFinalize').disable();
			me.lookupReference('btnNotes').disable();
			me.lookupReference('btnBatchAuditEntryReport').disable();
			me.lookupReference('btnClientBatchAuditEntryReport').disable();
			me.lookupReference('achDebitBtn').disable();
			me.lookupReference('achDebitApprovedBtn').disable();
			me.lookupReference('achDebitNoteBtn').disable();
			me.lookupReference('approvedUserId').hide();
			me.lookupReference('approvedDate').hide();
			me.lookupReference('btnExportReports').disable();
			me.lookupReference('btnUploadCBEA').disable();
			me.lookupReference('btnUploadPreInvoice').disable();
			me.lookupReference('btnUploadTcr').disable();
			me.lookupReference('btnSaveAuto').disable();	
			if(!Permission.getIsMasterAdmin()){
				me.lookupReference('achDebitBtnUnclick').hide();
			} else {
				me.lookupReference('achDebitBtnUnclick').disable();
			}
			me.lookupReference('btnHotBudget').disable();
		}
	},
	
	onACHDebitBtnClick : function() {
		var me = this;
		var selectedRecord = me.lookupReference('preInvoiceAuditListGrid').getSelection()[0].getData();
		var invoiceGroupId = selectedRecord.invoiceGroupId;
		if(selectedRecord.invoiceGroupStatus.toUpperCase().startsWith("ERRORED")
				|| selectedRecord.invoiceGroupStatus.toUpperCase().startsWith("QUEUE")
				|| selectedRecord.invoiceGroupStatus.toUpperCase().startsWith("RUNNING")){
			Helper.showMessage('Error', "Invoice Group status is " +selectedRecord.invoiceGroupStatus+ " and unable to update.", null, Ext.MessageBox.ERROR);
			return;
		}
		var paramsObject = {
			invoiceGroupId : invoiceGroupId
		};
		Ext.Msg.show({
			title : 'Confirm',
			msg : 'Are you sure you want to select ACH Debit?',
			buttons : Ext.Msg.YESNO,
			icon : Ext.Msg.QUESTION,
			fn : function(btn) {
				if (btn === 'yes') {
					me.updateACHDebit('invoiceController/updateAchDebit', paramsObject);
					me.lookupReference('achDebitBtn').disable();
					me.lookupReference('achDebitNoteBtn').disable();
				} else {
					return;
				}
			}
		});
	},
	onACHDebitBtnUnClick : function() {
		var me = this;
		
		var selectedRecord = me.lookupReference('preInvoiceAuditListGrid').getSelection()[0].getData();
		if(selectedRecord.invoiceGroupStatus.toUpperCase().startsWith("ERRORED")
				|| selectedRecord.invoiceGroupStatus.toUpperCase().startsWith("QUEUE")
				|| selectedRecord.invoiceGroupStatus.toUpperCase().startsWith("RUNNING")){
			Helper.showMessage('Error', "Invoice Group status is " +selectedRecord.invoiceGroupStatus+ " and unable to update.", null, Ext.MessageBox.ERROR);
			return;
		}
		var invoiceGroupId = selectedRecord.invoiceGroupId;
		var invoiceGroupData = selectedRecord;
		if(Helper.checkTimeBefore430(invoiceGroupData.achDebitDate) == false 
				|| invoiceGroupData.invoiceGroupStatus == 'Sent to GL'
				|| invoiceGroupData.isInvoiceLockedForACHDebit == 1) {
			Ext.Msg.show({
				title : 'Error',
				msg : 'Unclick COD not allowed',
				icon : Ext.Msg.INFO,
				buttons : Ext.Msg.OK
			});
			return;
		}
		var paramsObject = {
			invoiceGroupId : invoiceGroupId
		};
		Ext.Msg.show({
			title : 'Confirm',
			msg : 'Are you sure you want to Unclick ACH Debit?',
			buttons : Ext.Msg.YESNO,
			icon : Ext.Msg.QUESTION,
			fn : function(btn) {
				if (btn === 'yes') {
					me.updateACHDebit('invoiceController/updateAchDebitUnclick', paramsObject);
					me.lookupReference('achDebitBtn').enable();
					me.lookupReference('achDebitNoteBtn').enable();
				} else {
					return;
				}
			}
		});
	},
	onACHDebitApprovedBtnClick : function() {
		var me = this;
		var selectedRecord = me.lookupReference('preInvoiceAuditListGrid').getSelection()[0].getData();
		var eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0].getValue();
		var invoiceGroupId = selectedRecord.invoiceGroupId;
		var isFinalized = 0;
		if(selectedRecord.invoiceGroupStatus.toUpperCase().startsWith("ERRORED")
				|| selectedRecord.invoiceGroupStatus.toUpperCase().startsWith("QUEUE")
				|| selectedRecord.invoiceGroupStatus.toUpperCase().startsWith("RUNNING")){
			Helper.showMessage('Error', "Invoice Group status is " +selectedRecord.invoiceGroupStatus+ " and unable to update.", null, Ext.MessageBox.ERROR);
			return;
		}
		var paramsObject = {
			invoiceGroupId : invoiceGroupId,
			updateUser : Helper.getLoginUserId(),
			eorId      : eorId,
			isFinalized  : isFinalized
		};
		me.updateACHDebit('gtnController/achDebitApprove', paramsObject);
		me.lookupReference('achDebitApprovedBtn').disable();
		me.lookupReference('achDebitNoteBtn').disable();
	},
	
	updateACHDebit : function(serviceUrl, paramsObject) {
		var me = this;
		Ext.Ajax.request({
			url : serviceUrl,
			timeout : 6000000,
			method : 'POST',
			params : paramsObject,
			success : function(response) {
				try {
					me.onRefreshBtnClick();
				} catch (ex) {
					// Hide the progress bar upon success of operation
					Ext.MessageBox.hide();
					if (ex.Message) {
						Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
					}
				}
			},
			failure : function(response) {
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				} else {
					// Ext.Msg.alert('Whoops', 'Something wrong happened!');
				}
			}
		});
	},
	
	onACHDebitNoteBtnClick : function(btn) {
		var me = this;
		var achDebitNoteWindow = Ext.create('CapsPay.view.common.note.NoteWindow');
		var achDebitNoteController = achDebitNoteWindow.getController();

		var parentKey = me.lookupReference('preInvoiceAuditListGrid').getSelection()[0].get('invoiceGroupId');
		var parentTable = 'ACHINVG';
		
		achDebitNoteController.lookupReference('txtParentKey').setValue(parentKey);
		achDebitNoteController.lookupReference('txtParentTable').setValue(parentTable);

		achDebitNoteController.lookupReference('isShowOnInvoiceColumn').hide();
		achDebitNoteController.lookupReference('isShowOnInvoiceCb').hide();
		

		var noteStore = achDebitNoteController.getStore('noteWindowList');
		noteStore.getProxy().setExtraParams({
			'parentKey' : parentKey,
			'parentTable' : parentTable
		});
		noteStore.load();
		
		// pass parent controller to pop up window
		achDebitNoteController.parentViewController = me;
	},
	
	onPreInvoiceOfficeSelect : function(combo, record, eOpts) {
		var me = this;
		me.fetchPreInvoiceGroupList();
	},
	onPreInvoiceAllUsersSelect : function(field, newValue, oldValue, eOpts) {
		var me = this;
		me.fetchPreInvoiceGroupList();
	},
	onPreInvoiceAllClientsSelect : function(field, newValue, oldValue, eOpts) {
		var me = this;
		if (newValue) {
			me.lookupReference('cbPreInvoiceAllProjects').setValue(true);
		}
		me.fetchPreInvoiceGroupList();
	},
	onPreInvoiceAllProjectsSelect : function(field, newValue, oldValue, eOpts) {

		var me = this;
		// write code here on all Projects check box select
		me.fetchPreInvoiceGroupList();
	},

	onClearBtnClick : function(btn) {
		var me = this;
		me.lookupReference('invoiceDate').setValue(new Date());
		me.enableDisablebuttons(null);
	},
	onEnterClick : function(button, e, options) {
		var me = this;
		if (e.getKey() == e.ENTER) {
			me.fetchPreInvoiceGroupList();
		}
	},
	onRefreshBtnClick : function(btn) {
		var me = this;
		me.lookupReference('batch').reset();
		me.lookupReference('batchType').clearValue();
		me.lookupReference('invoiceNumber').reset();
		me.lookupReference('statusCombo').clearValue();
		me.lookupReference('invoiceGroup').reset();
		me.lookupReference('fromPayDate').reset();
		me.lookupReference('toPayDate').reset();
		me.lookupReference('invoiceDate').setValue(new Date());
		// me.lookupReference('preInvoiceAuditListGrid').getStore().removeAll();
		// preInvoiceGroupListStore.getProxy()
		me.getStore('preInvoiceGroupList').removeAll();
		me.getStore('preInvoiceGroupList').currentPage = 1;
		// me.getStore('preInvoiceGroupList').getProxy().setExtraParam('page', 1);
		me.fetchPreInvoiceGroupList();
		me.enableDisablebuttons(null);
		// me.lookupReference('preInvoiceAuditListGrid').getStore().loadPage(1);

		/* me.lookupReference('preInvoiceAuditForm').reset(); */
	},
	/*
	 * onNotesBtnClick : function(btn) { // Open Notes window Ext.create('CapsPay.view.mainview.batch.timecards.NoteWin'); },
	 */
	onUpdateDueDateBtnClick : function(btn) {
		var me = this;
		if (me.lookupReference('invoiceDate').getRawValue() == '') {
			Helper.showMessage('Error', 'You must enter a due date for the invoice(s) as MM/DD/YYYY', null, Ext.MessageBox.ERROR);
			me.lookupReference('invoiceDate').focus();
		} else {
			var selectedRecord = me.lookupReference('preInvoiceAuditListGrid').getSelectionModel().getSelection()[0].data;
			
			if(selectedRecord.invoiceGroupStatus.toUpperCase().startsWith("ERRORED")
					|| selectedRecord.invoiceGroupStatus.toUpperCase().startsWith("QUEUE")
					|| selectedRecord.invoiceGroupStatus.toUpperCase().startsWith("RUNNING")){
				Helper.showMessage('Error', "Invoice Group status is " +selectedRecord.invoiceGroupStatus+ " and unable to update.", null, Ext.MessageBox.ERROR);
				return;
			}
			
			if (selectedRecord.invoiceGroupId != null) {
				var paramsObject = {
					payDate : me.lookupReference('invoiceDate').getRawValue(),
					updateUser : Helper.getLoginUserId(),
					invoiceGroupId : selectedRecord.invoiceGroupId
				};
				// update the due date
				Helper.sendAjaxRequest(me, 'preInvoiceAuditController/updateDueDateOfInvoiceGroup', paramsObject, me.lookupReference('preInvoiceAuditForm'), me.lookupReference('preInvoiceAuditListGrid'), true, '');
			}
		}

	},

	onUnConsolidateBtnClick : function(btn) {
		var me = this;
		var selectedRecord = me.lookupReference('preInvoiceAuditListGrid').getSelectionModel().getSelection()[0].data;
		if (selectedRecord.invoiceGroupStatus.toUpperCase() == "RUNNING" || selectedRecord.invoiceGroupStatus.toUpperCase() == "QUEUE") {
			Helper.showMessage('', "Invoice Group status is " +selectedRecord.invoiceGroupStatus+ " and unable to unconsolidate.", btn, Ext.Msg.ALERT);
			return;
		} else {
			// Helper.showConfirmation('Are you sure you want to unconsolidate this row?', 'Confirm', me.consolidateInvoice);
			Ext.Msg.show({
				title : 'Confirm',
				msg : 'Are you sure you want to unconsolidate this row?',
				buttons : Ext.Msg.YESNO,
				icon : Ext.Msg.QUESTION,
				fn : function(btn) {
					if (btn === 'yes') {
						// progress code
						// consolidate invoice
						me.unConsolidateInvoiceGroup(me);
						me.enableDisablebuttons(null);
					} else {
						return;
					}
				}

			});
		}

	},
	unConsolidateInvoiceGroup : function(me) {
		var selectedRecord = me.lookupReference('preInvoiceAuditListGrid').getSelectionModel().getSelection()[0].data;
		if (selectedRecord.invoiceGroupId != null) {
			var paramsObject = {
				invoiceGroupId : selectedRecord.invoiceGroupId,
				updateUser : Helper.getLoginUserId(),
				procedureReturnCode : 0,
				process : 'unConsolidate',
				isAdmin : Permission.getIsMasterAdmin()
			};

			Ext.Ajax.setTimeout(6000000);
			Ext.Ajax.request({
				url : 'preInvoiceAuditController/unconsolidateInvoiceGroup',
				timeout : 6000000,
				method : 'POST',
				params : paramsObject,
				success : function(response) {
					try {
						var result = Ext.decode(response.responseText);
						var batchId = Helper.getBatchId();
						if (result.isFinalized == -2) {
							msg = "Batch " + batchId + " is already Finalized, Cannot be Unconsolidated";
							Ext.Msg.show({
								title : 'Warning',
								msg : msg,
								buttons : Ext.Msg.OK,
								icon : null,
								fn : function(btn) {
									if (btn === 'ok') {
										me.onRefreshBtnClick();
										me.finalizePreInvoiceComplete(paramsObject.invoiceGroupId, null);
									} else {
										return;
									}
								}
							});
						} else if (result.errorMessage != null) {
							Ext.Msg.show({
								title : 'Error',
								msg : result.errorMessage,
								buttons : Ext.Msg.OK,
								icon : null,
								fn : function(btn) {
									if (btn === 'ok') {
										me.onRefreshBtnClick();
									} else {
										return;
									}
								}
							});
						} else {
							var invoiceGroupId = me.lookupReference('preInvoiceAuditListGrid').getSelectionModel().getSelection()[0].data.invoiceGroupId;
							var msg = "Invoice Group " + invoiceGroupId + " has been unconsolidated";
							Ext.Msg.show({
								title : 'Info',
								msg : msg,
								buttons : Ext.Msg.OK,
								icon : null,
								fn : function(btn) {
									if (btn === 'ok') {
										me.onRefreshBtnClick();
										var timecardView = Ext.ComponentQuery.query('batch-timecard')[0];
	
										if (timecardView != undefined) {
											var timecardController = timecardView.getController();
											timecardController.getTimecardList();
											Ext.MessageBox.hide();
											timecardController.setButtonsDisabled();
										}
										var batchesView = Ext.ComponentQuery.query('project-batches')[0];
										if (batchesView != undefined) {
											var batchesController = batchesView.getController();
											Ext.MessageBox.hide();
											batchesController.refreshGrid();
										}
									} else {
										return;
									}
								}
							});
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
					if (response.responseText) {
						Ext.Msg.alert('Error', response.responseText);
					} else {
						//Ext.Msg.alert('Whoops', 'Something wrong happened!');
					}
				}
			});
		}
	},
	
	reloadGrid : function(grid, form) {
		grid.getStore().load();
	},

onSelectAutoMode : function() {
	var me = this;
	var isAutoMode = me.lookupReference('isAutoMode').getValue();
	if (isAutoMode == 1){
		me.lookupReference('checkPrintDate').enable();
		me.lookupReference('cmbApprovalStatus').enable();
	} else{
		me.lookupReference('checkPrintDate').setValue('');
		me.lookupReference('cmbApprovalStatus').reset();
		me.lookupReference('checkPrintDate').disable();
		me.lookupReference('cmbApprovalStatus').disable();
	}
},

onSaveAutoClick : function() {
        var me = this;
        var selectedRecord = me.lookupReference('preInvoiceAuditListGrid').getSelectionModel().getSelection();
        var selectedInvoiceGrp = me.lookupReference('preInvoiceAuditListGrid').getSelectionModel().getSelection()[0].data;        
        var result = me.getInvoicedataByParams();
        if(result == 0){
	       return;
        }
        var checkPrintDate = me.lookupReference('checkPrintDate').getValue();
		var approvalStatus = me.lookupReference('cmbApprovalStatus').getValue();
		var isAutoMode = me.lookupReference('isAutoMode').getValue();
		var store = me.getStore('preInvoiceGroupList');
		var index;
		var approvalStatusDesc;
		var checkPrintDateF;
		var isAutoModeFlag;
		var eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0].getValue();
		var payDate = selectedInvoiceGrp.payDate;
        var invoiceGroups = "";
        var invoiceGroupList = [];
        var status;
        var message=[];
        var today = new Date();
        var lastDayOfMonth = new Date(today.getFullYear(), today.getMonth(),today.getDate()+30, 0);
        var currentDay = new Date(today.getFullYear(), today.getMonth(),today.getDate(), 0);
        var eorId = Helper.getEorId();
        
        if (isAutoMode != null && isAutoMode == true){
        	if (checkPrintDate == null || checkPrintDate == "" || approvalStatus == null || approvalStatus == ""){
        		if ((checkPrintDate == null || checkPrintDate == "") && (approvalStatus== 1  || approvalStatus == 2)){
        			Ext.Msg.alert('Error', "Please Enter Check Print Date");
        			return;
        		}
        		if (approvalStatus == null || approvalStatus == ""){
        			Ext.Msg.alert('Error', "Please Enter Approval Status");
        			return;
        		}
        	}

        	if (checkPrintDate != null && (Helper.checkTimeBefore5pm(checkPrintDate)==true || checkPrintDate > lastDayOfMonth || checkPrintDate < currentDay)){
        		Ext.Msg.alert('Error', 'Check Print Date is Invalid, Please select a valid Check Print Date and Save.');
        		return;
        	}
        }

        	if (approvalStatus !=null){
        		if(approvalStatus == 1){
        			approvalStatusDesc = 'Client Approved';
        		}
        		else if (approvalStatus == 2){
        			approvalStatusDesc = 'No Approval Required';
        		}
        		else if (approvalStatus == 3){
        			approvalStatusDesc = 'Invoice Only';
        		}
        		else{
        			approvalStatusDesc = ""
        		}
        	}
        	if (checkPrintDate !=null){
        		checkPrintDateF = Ext.Date.format(checkPrintDate, 'Y-m-d');			
        	}
        
		if (isAutoMode !=null){
			isAutoModeFlag = isAutoMode == 1 ? 'Y' : 'N';
		}
		
		 for (var i = 0; i < selectedRecord.length; i++ ) {
	        	var jobs = {};
	        	var currentForm = me.lookupReference('preInvoiceAuditForm').getValues();
	        	var creditTerms= selectedRecord[i].get('creditTerms').toUpperCase();
	        	var bankId = Helper.getBankId(selectedRecord[i].get('officeId'), eorId, selectedRecord[i].get('invoiceGroupId'));
	        	var isAchDebitApproved = selectedRecord[i].get('isAchDebitApproved');
	        	var isAchDebit = selectedRecord[i].get('isAchDebit');
	        /*	var isInvoiceTotalMismatch = selectedRecord[i].get('isInvoiceTotalMismatch');
	        	var isNetCalcError = selectedRecord[i].get('isNetCalcError');
	        	var errors = selectedRecord[i].get('errors');
	        	if(errors > 0){	        	

		           if(isInvoiceTotalMismatch == 1){
			          message.push("Batch "+ selectedRecord[i].get('batchList')+" has Invoice Total Mismatch error and cannot be finalized.");
		           }
		           if(isNetCalcError == 1){
			          message.push("Batch "+ selectedRecord[i].get('batchList') +" has net calc error(s) and cannot be finalized.");
		           } 
	            }*/

	        	if(isAutoModeFlag =='Y' && ( bankId==null || bankId == '') ){
	        		message.push(selectedRecord[i].get('invoiceGroupId') + " - Bank is not mapped to selected record's office location");
	        	}
	        	
	            if(isAutoModeFlag =='Y' && (((creditTerms == 'COD CK' || creditTerms == 'COD EFT' ) && isAchDebitApproved==0) || (creditTerms=='COD ACH' && isAchDebit==0)) && approvalStatus != 3 ){
	            	status='Error';
					message.push(selectedRecord[i].get('invoiceGroupId') + " - Invalid approval status for COD credit terms batches");
	            	
				} 
	            if(isAutoModeFlag =='Y' && (creditTerms == 'COD CK' || creditTerms == 'COD ACH' || creditTerms == 'COD EFT' ) && isAchDebitApproved ==  1 && approvalStatus == 3 ){
	            	status='Error';
					message.push(selectedRecord[i].get('invoiceGroupId') + " - Funds are received, 'Client Approved' or 'No Approval Required' Approval Status are allowed to save");
	            	
				}else {
					
					if (selectedRecord[i].get('invoiceGroupStatus').toUpperCase() != 'ERRORED' && selectedRecord[i].get('invoiceGroupStatus').toUpperCase() != 'RUNNING'
	    	            && selectedRecord[i].get('invoiceGroupStatus').toUpperCase() != 'QUEUE'){
	    		            if (invoiceGroups.length > 1){
	    	                    invoiceGroups += ',';
	    	                }
	    		            invoiceGroups += selectedRecord[i].get('invoiceGroupId');
	    		          
	    				}
	    				else{
	    				 Ext.Msg.alert('Error', 'Cannot perform Save auto as few invoices having Errored/Running/Queue Status');
    					 return;
	    				}
				}    
	        }
		 if(message.length > 0){
	         	var conslodatedMsg='';
	         	var index;
	         	for (var i = 0; i < message.length; i++ ) {
	         		conslodatedMsg += message[i]+'</br>';
	         		index = invoiceGroupList.indexOf(message[i].split('-')[0].trim());
	         		if(index > 0){
	         			invoiceGroupList.splice(index, 1);
	         		}         		
	         	}
	         	Ext.Msg.alert('Error',  conslodatedMsg);
				return;
	         }
			for (var i = 0; i < selectedRecord.length; i++ ) {
	        	var jobs = {};
	        	var currentForm = me.lookupReference('preInvoiceAuditForm').getValues();
	        	var creditTerms= selectedRecord[i].get('creditTerms').toUpperCase();
	        	var bankId = Helper.getBankId(selectedRecord[i].get('officeId'), eorId, selectedRecord[i].get('invoiceGroupId'));
	        	var isAchDebitApproved = selectedRecord[i].get('isAchDebitApproved');
				index = store.findExact('invoiceGroupId', selectedRecord[i].get('invoiceGroupId'));
	 			if(index >= 0) {
	 				store.getAt(index).set('approvalStatus',approvalStatusDesc);
	 				store.getAt(index).set('checkPrintDate',checkPrintDateF);
	 				store.getAt(index).set('isAutoMode',isAutoModeFlag);
	 				store.getAt(index).commit();
	 			}
	    	       jobs = currentForm;
	    	    jobs.eorId = eorId;
	    	    jobs.clientId = selectedRecord[i].get('clientId');
	    	    jobs.invoiceGroupId = selectedRecord[i].get('invoiceGroupId');
	    	    jobs.updateUser = Helper.getLoginUserId();
	    	    jobs.payDate = selectedRecord[i].get('payDate');
	    	    jobs.checkPrintDate = checkPrintDateF;
	    	    jobs.approvalStatus = approvalStatus;
	    	    jobs.invoiceGroups = invoiceGroups;
	    	    jobs.isAutoMode = isAutoMode==1 ? 'Y' : 'N';
	    	    jobs.officeId = selectedRecord[i].get('officeId'); //me.lookupReference('cmbPreInvoiceOffice').getValue();
	    	    jobs.creditTerms = creditTerms;
	    	    jobs.isAchDebitApproved = selectedRecord[i].get('isAchDebitApproved');
	    	    jobs.isAchDebit = selectedRecord[i].get('isAchDebit');
	    	    jobs.batchList = selectedRecord[i].get('batchList');
	    	    invoiceGroupList.push(jobs);
			}
		 
		if(invoiceGroupList.length>0){
			Helper.showProgressWin('Saving...', 'Please wait...');
	        Ext.Ajax.setTimeout(6000000);
	        Ext.Ajax.request({
	            url : 'gtnController/savePreinvoiceAutoFields',
	            method : 'POST',
	            jsonData: invoiceGroupList,
	            success : function(response) {
	                Ext.Msg.alert('Message', 'Auto fields updated successfully!');
	                me.onRefreshBtnClick();
	                me.lookupReference('btnSaveAuto').disable();
	                me.lookupReference('checkPrintDate').setValue('');
					me.lookupReference('cmbApprovalStatus').reset();
	                Ext.MessageBox.hide();
					//call trigger with invoice group id 
					//updatePreInvoiceRecord(response.invoiceGroupId);
	                //view.destroy();
	            },
	            failure : function(response) {
	                if (response.responseText) {
	                    Ext.Msg.alert('Error', response.responseText);
	                    me.onRefreshBtnClick();
	                }else{
	                	Ext.Msg.alert('Error', 'Failed to save Auto fields.');
	                }
	            }
	        });
			
		}
    },
	
	updatePreInvoiceRecord : function(){
		var me = this;
		var invoiceGroupId;
		var isFinalized=0;
		try {
			var invoiceListStore = me.getStore('preInvoiceGroupList');
			if (invoiceListStore!='undefined' && invoiceListStore != null){
				if (invoiceListStore!='undefined' && invoiceListStore.data.length > 0){
					for (index = 0; index < invoiceListStore.data.length; index++){
						var selectRecord = invoiceListStore.getAt(index);
						invoiceGroupId = selectRecord.get('invoiceGroupId');
						isAutoMode = selectRecord.get('isAutoMode');
						checkPrintDate = selectRecord.get('checkPrintDate');
						var today = new Date();
						var currentDay = today.getFullYear() + '-' + ((today.getMonth() + 1) < 10 ? '0' + (today.getMonth() + 1) : (today.getMonth() + 1)) + '-' + (today.getDate() < 10 ? '0' + today.getDate() : today.getDate());
						var status = selectRecord.get('invoiceGroupStatus').toUpperCase();
						if ((status != 'ERRORED') && (checkPrintDate == '' || checkPrintDate == currentDay ) && isAutoMode == 'Y'  && invoiceGroupId != null){
							//isFinalized = Helper.getInvoiceGroupFinalizeStatus(invoiceGroupId);
							isFinalized = 0;
							if (isFinalized == 1){
								//var record = me.lookupReference('preInvoiceAuditListGrid').getSelectionModel().getSelection()[0];
								selectRecord = invoiceListStore.getAt(index);
								if (invoiceGroupId == selectRecord.get('invoiceGroupId')){
									me.lookupReference('preInvoiceAuditListGrid').getStore().remove(selectRecord);	
								
									var invoiceView = Ext.ComponentQuery.query('main-eor-invoice')[0];
									if(invoiceView != undefined){
										var invoicingGrid = Ext.ComponentQuery.query('gridpanel#invoiceGroupListGridItemId')[0];
										var invoicingListStore = invoicingGrid.getStore();
										invoicingListStore.reload();
									}
								}									
							}
						}
					}			
				}
    		}
    	} catch (e) {
				console.clear();
				//console.log("Error occurred while running inv trigger "+invoiceGrpId);
				//console.log(e.message);
    		}
		if(Helper.getLoginData() && Helper.getLoginData().queueEnabled == true){
			setTimeout(function() {
				me.updatePreInvoiceRecord();
			}, 10000);
		}
	},

	onReRunInvoiceBtnClick : function(btn) {
		var me = this;
		var selectedInvoiceGrp = me.lookupReference('preInvoiceAuditListGrid').getSelectionModel().getSelection();

		if (selectedInvoiceGrp.length > 0) {
			if (selectedInvoiceGrp[0].data.invoiceGroupStatus.toUpperCase() == "RUNNING" 
				|| selectedInvoiceGrp[0].data.invoiceGroupStatus.toUpperCase() == "QUEUE") {
				Helper.showMessage('ERROR', "Invoice Group status is "+selectedInvoiceGrp[0].data.invoiceGroupStatus+" and unable to re-run.", btn, Ext.Msg.ERROR);
			} else {
				Helper.showMessage(' ', "Invoice Group " + selectedInvoiceGrp[0].data.invoiceGroupId + " has been submitted for processing. When the status has updated to 'Processed' the report can be viewed from Display Report.", btn, Ext.Msg.ALERT);
				me.reRunInvoiceGrp(btn);
				me.enableDisablebuttons(null);
			}
		}
	},

	reRunInvoiceGrp : function(btn) {
		var me = this;
		var selectedInvoiceGrp = me.lookupReference('preInvoiceAuditListGrid').getSelectionModel().getSelection()[0].data;
		var eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0].getValue();

		if (me.lookupReference('invoiceDate').isValid()) {
			var payDate = me.lookupReference('invoiceDate').getRawValue();

			var paramsObject = {
				clientId : selectedInvoiceGrp.clientId,
				invoiceGroupId : selectedInvoiceGrp.invoiceGroupId,
				isAdjustment : selectedInvoiceGrp.isAdjustment,
				eorId : eorId,
				updateUser : Helper.getLoginUserId(),
				date : payDate,
				batchList : selectedInvoiceGrp.batchList,
				invoiceList : selectedInvoiceGrp.invoiceList
			};
			var selectionIndex = me.lookupReference('preInvoiceAuditListGrid').getSelectionModel().selectionStartIdx;
			var preInvoiceStore = me.getStore('preInvoiceGroupList').getAt(selectionIndex);
			me.getStore('preInvoiceGroupList').getAt(selectionIndex).set('invoiceGroupStatus', 'QUEUE');
			me.getStore('preInvoiceGroupList').getAt(selectionIndex).commit();

			// me.sendAjaxRequest('preInvoiceAuditController/rerunInvoiceGroup', paramsObject, preInvoiceStore);
			Ext.Ajax.setTimeout(6000000);
			Ext.Ajax.request({
				url : 'gtnController/rerunInvoiceGroup',
				timeout : 6000000,
				method : 'POST',
				jsonData : paramsObject,
				success : function(response) {
					try {
						var result = Ext.decode(response.responseText);
						var batchId = Helper.getBatchId();
						if (result) {
							var status = result.status.toUpperCase();
							preInvoiceStore.set("invoiceGroupStatus", status);
							preInvoiceStore.commit();
							
							var msg = '';
							if (result.status == "Errored") {
								msg = " GTN has failed for Invoice Group " + result.invoiceGroupId + ". Click Show Errors to display failures.";
								Ext.Msg.show({
									title : 'Info',
									msg : msg,
									buttons : Ext.Msg.OK,
									icon : null,
									fn : function(btn) {
										if (btn === 'ok') {
											// Ext.MessageBox.hide();
											var batchesView = Ext.ComponentQuery.query('project-batches')[0];
											if (batchesView != undefined) {
												var batchesController = batchesView.getController();
												Ext.MessageBox.hide();
												batchesController.refreshGrid();
											}
										} else {
											return;
										}
									}
								});
							} else if (result.status == "Finalized" || result.status == "Unconsolidate") {
								if (result.status == "Finalized") {
									msg = "Batch " + batchId + " is already Finalized, Cannot be Re-Run Invoicing";
								} else if (result.status == "Unconsolidate") {
									msg = "Batch " + batchId + " is not in Pre-Invoice state, Cannot be Re-Run Invoicing";
								}
								Ext.Msg.show({
									title : 'Warning',
									msg : msg,
									buttons : Ext.Msg.OK,
									icon : null,
									fn : function(btn) {
										if (btn === 'ok') {
											me.onRefreshBtnClick();
											me.finalizePreInvoiceComplete(result.invoiceGroupId, null);
										} else {
											return;
										}
									}
								});
							}
						}
					} catch (ex) {
						// Hide the progress bar upon success of operation
						Ext.MessageBox.hide();
						if (ex.Message) {
							Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
							me.onRefreshBtnClick();
						}
					}
				},
				failure : function(response) {
					if (response.responseText) {
						Ext.Msg.alert('Error', response.responseText);
						me.onRefreshBtnClick();
					} else {
						//Ext.Msg.alert('Whoops', 'Something wrong happened!');
					}
				}
			});
		} else {
			Helper.showMessage('ERROR', 'You must fix invalid fields before saving', null, Ext.MessageBox.ERROR);
			return false;
		}
	},

	processInvoiceGrp : function(btn) {
		var me = this;
		var selectedInvoiceGrp = me.lookupReference('preInvoiceAuditListGrid').getSelectionModel().getSelection()[0].data;
		var eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0].getValue();
		var payDate = selectedInvoiceGrp.payDate;

		var paramsObject = {
			clientId : selectedInvoiceGrp.clientId,
			invoiceGroupId : selectedInvoiceGrp.invoiceGroupId,
			eorId : eorId,
			updateUser : Helper.getLoginUserId(),
			date : payDate
		/*
		 * , isConsolidate : 1
		 */
		};

		var selectionIndex = me.lookupReference('preInvoiceAuditListGrid').getSelectionModel().selectionStartIdx;
		var preInvoiceStore = me.getStore('preInvoiceGroupList').getAt(selectionIndex);
		me.getStore('preInvoiceGroupList').getAt(selectionIndex).set('invoiceGroupStatus', 'RUNNING');
		me.getStore('preInvoiceGroupList').getAt(selectionIndex).commit();
		me.sendAjaxRequest('gtnController/generateReports', paramsObject, preInvoiceStore);
	},

	onRegenerateReportBtnClick : function(btn) {
		var me = this;
		var selectedRecord = me.lookupReference('preInvoiceAuditListGrid').getSelectionModel().getSelection()[0].data;
		if (selectedRecord.invoiceGroupStatus == "Running" || selectedRecord.invoiceGroupStatus.toUpperCase() == "QUEUE") {
			Helper.showMessage('', "Invoice Group status is "+ selectedRecord.invoiceGroupStatus +" and unable to generate reports.", btn, Ext.Msg.ALERT);
		} else {
			var paramsObject = {
				invoiceGroupId : selectedRecord.invoiceGroupId,
				invoiceGroupStatus : selectedRecord.invoiceGroupStatus,
				projectId : selectedRecord.projectId,
				isCheckReissue : selectedRecord.isCheckReissue,
				userId : Helper.getLoginUserId()
			/*
			 * , isConsolidate : 1
			 */
			};
			var selectionIndex = me.lookupReference('preInvoiceAuditListGrid').getSelectionModel().selectionStartIdx;
			var preInvoiceStore = me.getStore('preInvoiceGroupList').getAt(selectionIndex);
			me.getStore('preInvoiceGroupList').getAt(selectionIndex).set('invoiceGroupStatus', 'QUEUE');
			me.getStore('preInvoiceGroupList').getAt(selectionIndex).commit();
			var selectedRecord = me.lookupReference('preInvoiceAuditListGrid').getSelectionModel().getSelection()[0].data;
			Helper.showMessage('', "Invoice Group " + selectedRecord.invoiceGroupId + " has been submitted for processing. When the status has updated to 'Processed' the report can be viewed from Display Report.", btn, Ext.Msg.ALERT);
			me.enableDisablebuttons(null);
			paramsObject.clientName=preInvoiceStore.data.clientName;
			paramsObject.invoiceList=preInvoiceStore.data.invoiceList;
			paramsObject.batchList=preInvoiceStore.data.batchList;
			me.sendAjaxRequestForRegenerateReport('gtnController/generateReports', paramsObject, preInvoiceStore);
		}
		/*
		 * if (selectedRecord.length > 0) { if (selectedRecord.invoiceGroupStatus == "Running") { Helper.showMessage('ERROR', "Invoice Group status is Running and unable to generate reports.", btn, Ext.Msg.ERROR); } else { Helper.showMessage(' ', "Invoice Group" + selectedRecord.invoiceGroupId + "
		 * has been submitted for processing. When the status has updated to 'Processed' the report can be viewed from Display Report.", btn, Ext.Msg.INFO); me.processInvoiceGrp(btn); } }
		 */
	},

	sendAjaxRequestForRegenerateReport : function(serviceUrl, paramsObject, preInvoiceStore) {
		var me = this;
		Ext.Ajax.setTimeout(6000000);
		Ext.Ajax.request({
			url : serviceUrl,
			timeout : 6000000, // 120 seconds
			method : 'POST',
			jsonData : paramsObject,
			// jsonData : formValues,
			success : function(response) {
				try {
					var result = Ext.decode(response.responseText);
					if (result) {
						if(Helper.getLoginData() && Helper.getLoginData().queueEnabled == false){
							me.onRefreshBtnClick();
						}
						preInvoiceStore.set("invoiceGroupStatus", result.invoiceGroupStatus);
						preInvoiceStore.commit();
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
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				} else {
					//Ext.Msg.alert('Whoops', 'Something wrong happened!');
				}
			}
		});
	},

	onBatchEntryAuditReportBtnClick : function(btn) {
		var me = this;
		var selectedRecord = me.lookupReference('preInvoiceAuditListGrid').getSelectionModel().getSelection()[0].data;
		var invGroupId =  selectedRecord.invoiceGroupId;
		var message=[];			
		var data =Helper.getInvoicesStatus(invGroupId);
		var store = me.getStore('preInvoiceGroupList');		
		var invoiceGrpId = data[0].invoiceGroupId;		
		var index = store.findExact('invoiceGroupId', invoiceGrpId);		
		var isInvoiceTotalMismatch = data[0].isInvoiceTotalMismatch;
		var errors = data[0].errors;					
		if(index >= 0) {
			//var selectRecord = store.getAt(index);			
			store.getAt(index).set('isInvoiceTotalMismatch', isInvoiceTotalMismatch);
			store.getAt(index).set('errors', errors);
			store.getAt(index).commit();			
		}
					
    	if(errors > 0 && isInvoiceTotalMismatch == 1){       
            message.push("Invoice Group "+invoiceGrpId+" has Invoice Total Mismatch error. Please check.");
            Ext.Msg.show({
			title : 'Warning',
			msg : message,
			buttons : Ext.Msg.OK,
			icon : null,
			fn : function(btn) {
				if (btn === 'ok') {
					me.displayBatchEntryReport(btn);										
				} else {
					me.displayBatchEntryReport(btn);
				}
			}
		});
        }else{
          me.displayBatchEntryReport(btn);
        }
	},
	displayBatchEntryReport : function(btn){
		var me = this;
		var selectedRecord = me.lookupReference('preInvoiceAuditListGrid').getSelectionModel().getSelection()[0].data;
		var reportNameValue = "";
		if(btn.text == "Batch Entry Audit" && selectedRecord.batchEntryRptName != null){
			reportNameValue = selectedRecord.batchEntryRptName;
		}else if(btn.text == "Client Batch Entry Audit" && selectedRecord.clientBatchEntryRptName != null){
			reportNameValue = selectedRecord.clientBatchEntryRptName;
		}else{
			reportNameValue = btn.text;
		}
		if (selectedRecord.invoiceGroupStatus.toUpperCase() == "RUNNING"
			|| selectedRecord.invoiceGroupStatus.toUpperCase() == "QUEUE"
			|| selectedRecord.invoiceGroupStatus.toUpperCase() == "ERRORED"	) {
			Helper.showMessage('', "Invoice Group status is "+ selectedRecord.invoiceGroupStatus +" and unable to generate reports.", btn, Ext.Msg.ALERT);
			return;
		}
		var paramsObject = {
			invoiceGroupId : selectedRecord.invoiceGroupId,
			reportName : reportNameValue,
			invoiceNumber : selectedRecord.invoiceList
		};

		me.sendAjaxRequestForReportAuditId('gtnController/getBatchEntryAuditIdByFuzzyName', paramsObject);
	},
	
	sendAjaxRequest : function(serviceUrl, paramsObject, preInvoiceStore) {
		Ext.Ajax.setTimeout(6000000);
		Ext.Ajax.request({
			url : serviceUrl,
			timeout : 6000000, // 120 seconds
			method : 'POST',
			jsonData : paramsObject,
			// jsonData : formValues,
			success : function(response) {
				try {
					var result = Ext.decode(response.responseText);
					if (result) {
						var status = result.invoiceGroupStatus;
						preInvoiceStore.set("invoiceGroupStatus", status);
						preInvoiceStore.commit();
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
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				} else {
					//Ext.Msg.alert('Whoops', 'Something wrong happened!');
				}
			}
		});
	},

	onDisplayReportBtnClick : function(btn) {
		// write code here to display report
		var me = this;
		var selectedRecord = me.lookupReference('preInvoiceAuditListGrid').getSelectionModel().getSelection()[0].data;
		var invGroupId =  selectedRecord.invoiceGroupId;
		var message=[];			
		var data =Helper.getInvoicesStatus(invGroupId);
		var store = me.getStore('preInvoiceGroupList');		
		var invoiceGrpId = data[0].invoiceGroupId;		
		var index = store.findExact('invoiceGroupId', invoiceGrpId);		
		var isInvoiceTotalMismatch = data[0].isInvoiceTotalMismatch;
		var errors = data[0].errors;					
		if(index >= 0) {
			//var selectRecord = store.getAt(index);			
			store.getAt(index).set('isInvoiceTotalMismatch', isInvoiceTotalMismatch);
			store.getAt(index).set('errors', errors);
			store.getAt(index).commit();			
		}
					
    	if(errors > 0 && isInvoiceTotalMismatch == 1){       
            message.push("Invoice Group "+invoiceGrpId+" has Invoice Total Mismatch error. Please check.");
            Ext.Msg.show({
			title : 'Warning',
			msg : message,
			buttons : Ext.Msg.OK,
			icon : null,
			fn : function(btn) {
				if (btn === 'ok') {
					me.displayReport();										
				} else {
					me.displayReport();
				}
			}
		});
        }else{
          me.displayReport();
        }	
	         	
	},
	displayReport : function(){
		var me = this;
		var selectedRecord = me.lookupReference('preInvoiceAuditListGrid').getSelectionModel().getSelection()[0].data;
		if (selectedRecord.invoiceGroupStatus.toUpperCase() == "RUNNING" || selectedRecord.invoiceGroupStatus.toUpperCase() == "QUEUE") {
			Helper.showMessage('', "Invoice Group status is "+ selectedRecord.invoiceGroupStatus +" and unable to generate reports.", btn, Ext.Msg.ALERT);
			return;
		}
		var reportNameValue = "";
		if(selectedRecord.invoiceRptName != null){
			reportNameValue = selectedRecord.invoiceRptName;
		}else{
			reportNameValue = "Pre Invoice Audit";
		}
		var paramsObject = {
			invoiceGroupId : selectedRecord.invoiceGroupId,
			invoiceNumber :  selectedRecord.invoiceList,
			batchNumber : selectedRecord.batchList,
			isFinalized : 0,
			reportName : reportNameValue
		};

		me.sendAjaxRequestForReportAuditId('gtnController/getReportAuditIdByFuzzyName', paramsObject);
	},
	sendAjaxRequestForReportAuditId : function(serviceUrl, paramsObject) {
		var me = this;
		Ext.Ajax.setTimeout(6000000);
		//this.showProgressWindow('Report is in Progress, please wait...', 'Loading...'); 
		Ext.Ajax.request({
			url : serviceUrl,
			timeout : 6000000, // 120 seconds
			method : 'GET',
			params : paramsObject,
			// jsonData : formValues,
			success : function(response) {
				try {
					var json = Ext.util.JSON.decode(response.responseText)
					var reportStrName = json.REPORT_NAME;
					if (reportStrName) {
						if(json.REPORT_LENGTH_EXCEEDED != null && json.REPORT_LENGTH_EXCEEDED == 'TRUE') {
							Ext.Msg.alert('Status', 'File name has exceeded the maximum character limit');
						}
						var param = {
							userId : Helper.getLoginUserId(),
							reportName : json.REPORT_NAME
						};
						me.sendAjaxRequestforDisplayReport('gtnController/displayReport', param);
					} else {
						Helper.showMessage('', "The report could not be found in the database. Please confirm the report was processed and resubmit.", Ext.Msg.ALERT);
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
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				} else {
					//Ext.Msg.alert('Whoops', 'Something wrong happened!');
				}
			}
		});
	},
	PostToTarget : function(data, target, url) {
		// / <summary>Posts the data to the url and the response in displayed in the Iframe with id or specified target.</summary>
		// / <param name="data" type="JSON Object">The data to post to the server. Should be in key value pairs</param>
		// / <param name="target" type="String">Can be any of the following: _parent, _top, _child, _self, _blank or the frameID</param>
		// Reuse the Form also
		try {
			var pForm = $('#formPost');
			pForm.remove();
			pForm = $('<Form />').attr('id', 'formPost');
			$('body').append(pForm);

			pForm.attr('action', url).attr('method', 'GET').attr('target', target);
			if (data.batches)
				pForm.batches = JSON.stringify(data.batches);
			for ( var key in data ) {
				var hdnVar = $('<input />').attr('name', key).attr('value', data[key]).attr('type', 'hidden');
				pForm.append(hdnVar);

			}

			setTimeout(function() {
				pForm[0].submit();
			}, 100);
		} catch (err) {
			//console.log(err);
		}
	},

	sendAjaxRequestforDisplayReport : function(serviceUrl, paramsObject) {
		var me = this;
		//Ext.MessageBox.hide(); 
		window.open(serviceUrl + "?auditReportId=" + paramsObject.auditReportId + "&userId=" + paramsObject.userId+"&reportName=" + paramsObject.reportName, "_blank");
		
		return;
		
		var win = Ext.create('Ext.window.Window', {
			title : 'Reports',
			items : [{
				xtype : 'panel',
				layout : 'fit',
				id : 'reportPanel',
				height : '100%',
				width : '100%',
				html : '<iframe id="pdfiframe" name="pdfiframe" height="100%" width="100%" frameborder="0"/></iframe>'
			}]
		});
		win.show();
		me.PostToTarget(paramsObject, "pdfiframe", serviceUrl);
		return;
	},
	onFinalizeBtnClick: function(btn) {
		var me = this;
		var msg=[];
		var selectedRecord = me.lookupReference('preInvoiceAuditListGrid').getSelectionModel().getSelection()[0].data;
		var result = me.getInvoicedataByParams();
        if(result == 0){
	       return;
        }
		if (selectedRecord.invoiceGroupId != null) {
			if (selectedRecord.invoiceGroupStatus.toUpperCase() == 'ERRORED'
				|| selectedRecord.invoiceGroupStatus.toUpperCase().startsWith('QUEUE')
				|| selectedRecord.invoiceGroupStatus.toUpperCase().startsWith('RUNNING')) {
				Helper.showMessage('', 'Invoice Group status is ' + selectedRecord.invoiceGroupStatus + ', Finalize request rejected');
				return;
			}
			if (selectedRecord.isFinalized == 1) {
				Helper.showMessage('', 'Invoice Group ' + selectedRecord.invoiceGroupId + ' is already Finalized');
				return;
			}
			else if (selectedRecord.warnings > 0) {
				// Helper.showConfirmation('Invoice Group has Warnings - Are you sure you want to finalize ' +selectedRecord.invoiceGroupId+' ?', 'Confirm', me.finalizeInvoice);
				Ext.Msg.show({
					title: 'Confirm',
					msg: 'Invoice Group has Warnings - Are you sure you want to finalize ' + selectedRecord.invoiceGroupId + ' ?',
					buttons: Ext.Msg.YESNO,
					icon: Ext.Msg.QUESTION,
					fn: function(btn) {
						if (btn === 'yes') {
							Helper.showMessage('', 'Invoice Group ' + selectedRecord.invoiceGroupId + ' has been submitted for finalization. When the process is completed the Invoice Group will appear in Invoicing.');
							me.finalizeInvoice();
							me.enableDisablebuttons(null);
						} else {
							return;
						}
					}
				});
			} else {
				// Helper.showConfirmation('Are you sure you want to finalize Invoice Group ' +selectedRecord.invoiceGroupId+' ?', 'Confirm', me.finalizeInvoice);
				Ext.Msg.show({
					title: 'Confirm',
					msg: 'Are you sure you want to finalize Invoice Group ' + selectedRecord.invoiceGroupId + ' ?',
					buttons: Ext.Msg.YESNO,
					icon: Ext.Msg.QUESTION,
					fn: function(btn) {
						if (btn === 'yes') {							 
								Helper.showMessage('', 'Invoice Group ' + selectedRecord.invoiceGroupId + ' has been submitted for finalization. When the process is completed the Invoice Group will appear in Invoicing.');
								me.finalizeInvoice();
								me.enableDisablebuttons(null);							
						} else {
							return;
						}
					}
				});
			}
		}
	},
	finalizeInvoice : function() {
		var me = this;
		var selectedInvoiceGrp = me.lookupReference('preInvoiceAuditListGrid').getSelectionModel().getSelection()[0].data;
		var eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0].getValue();
		var payDate = selectedInvoiceGrp.payDate;
		var paramsObject = {
			clientId : selectedInvoiceGrp.clientId,
			invoiceGroupId : selectedInvoiceGrp.invoiceGroupId,
			isAdjustment : selectedInvoiceGrp.isAdjustment,
			eorId : eorId,
			updateUser : Helper.getLoginUserId(),
			date : payDate,				
			batchList : selectedInvoiceGrp.batchList
		};
		var rec = me.lookupReference('preInvoiceAuditListGrid').getSelectionModel().getSelection()[0];
		me.lookupReference('preInvoiceAuditListGrid').getStore().remove(rec);

		Ext.Ajax.setTimeout(6000000);
		Ext.Ajax.request({
			url : 'gtnController/finalizeInvoiceGroup',
			timeout : 6000000, // 10 min
			method : 'POST',
			jsonData : paramsObject,
			// jsonData : formValues,
			success : function(response) {
				try {
					var result = Ext.decode(response.responseText);
					var batchId = Helper.getBatchId();
					var msg = '';
					if (result.status == "Errored") {
						msg = "Batch(es) " + batchId + " are now Invoice Group " + result.invoiceGroupId + '.<br/>' + '<br/>' + " GTN has failed for Invoice Group " + result.invoiceGroupId + ". Click Show Errors to display failures.";
						Ext.Msg.show({
							title : 'Info',
							msg : msg,
							buttons : Ext.Msg.OK,
							icon : null,
							fn : function(btn) {
								if (btn === 'ok') {
									me.onRefreshBtnClick();
									me.finalizePreInvoiceComplete(result.invoiceGroupId, selectedInvoiceGrp.batchList);
								} else {
									return;
								}
							}
						});
					} else if (result.status == "Finalized" || result.status == "Unconsolidate" || result.status == "Running") {
						if (result.status == "Finalized") {
							msg = "Batch " + batchId + " is already Finalized with Invoice Group " + result.invoiceGroupId;
						} else if (result.status == "Unconsolidate") {
							msg = "Batch " + batchId + " is not in Pre-Invoice state, Cannot be Finalize";
						} else {
							msg = "Batch " + batchId + " is in Running state, Cannot be Finalize";	
						}
						Ext.Msg.show({
							title : 'Warning',
							msg : msg,
							buttons : Ext.Msg.OK,
							icon : null,
							fn : function(btn) {
								if (btn === 'ok') {
									me.onRefreshBtnClick();
									me.finalizePreInvoiceComplete(result.invoiceGroupId, selectedInvoiceGrp.batchList);
								} else {
									return;
								}
							}
						});
					}else {
						me.finalizePreInvoiceComplete(result.invoiceGroupId, selectedInvoiceGrp.batchList);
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
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				} else {
					//Ext.Msg.alert('Whoops', 'Something wrong happened!');
				}
			}
		});
	},
	
	finalizePreInvoiceComplete : function(invoiceGroupId, batchId) {
		var me = this;
		var invoiceGroups = '';
		var invoiceView = Ext.ComponentQuery.query('main-eor-invoice')[0];
		if (invoiceView == undefined && Helper.getLoginData().queueEnabled == true) {
			Helper.showScreen("Invoicing", "Invoicing", "table-icon", 'main-eor-invoice', me, false, invoiceGroupId);
			invoiceView = Ext.ComponentQuery.query('main-eor-invoice')[0];
			var invoiceController = invoiceView.getController();
			 invoiceController.fetchInvoiceList(1);
		}
		if (invoiceView != undefined && Helper.getLoginData().queueEnabled == true) {
			var invoiceController = invoiceView.getController();
			invoiceGroups = invoiceGroups + invoiceGroupId;
            invoiceController.fetchInvoiceList(1);
            invoiceController.updateInvoiceProcessStatus(invoiceGroups,0);
		}
		if (invoiceView != undefined && Helper.getLoginData().queueEnabled == false) {
			var invoiceController = invoiceView.getController();
			invoiceController.onRefreshBtnClick();
		}
		var timecardView = Ext.ComponentQuery.query('batch-timecard')[0];
		if (timecardView != undefined) {
			var timecardController = timecardView.getController();
			timecardController.getTimecardList();
			timecardController.setButtonsDisabled();
			var batchCombo = Ext.ComponentQuery.query('#headerBatchComboItemId')[0];
			if(batchId && batchId.includes(",")) {
				var batchArray = batchId.split(",");
				for(var i=0; i < batchArray.length;i++ ){
					batchId = batchArray[i];
					if(batchId && batchCombo &&  batchId == batchCombo.getValue()){
						timecardController.checkBatchProcessed(invoiceGroupId,batchCombo.getValue());
					}
				}

			} else {
				if(batchId && batchCombo &&  batchId == batchCombo.getValue()){
					timecardController.checkBatchProcessed(invoiceGroupId,batchCombo.getValue());
				}
			}
		}
		var batchesView = Ext.ComponentQuery.query('project-batches')[0];
		if (batchesView != undefined) {
			var batchesController = batchesView.getController();
			//Ext.MessageBox.hide();
			batchesController.refreshGrid();
		}
		
	},

	onPreInvoiceSearchBtnClick : function(btn) {
		var me = this;
		me.fetchPreInvoiceGroupList();
	},
	onShowErrorWarningsBtnClick : function(btn) {
		var me = this;
		var selectedRecord = me.lookupReference('preInvoiceAuditListGrid').getSelectionModel().getSelection()[0].data;
		var errorStore = Helper.getStoreObject('preInvoiceAuditController/getMessagesOrWarnings', 'CapsPay.model.eor.GtnMessage', {
			invoiceGroupId : selectedRecord.invoiceGroupId
		}, false);
		errorStore.load(function(records, operation, success) {
			if (success) {
				var errorGrid = Ext.create('CapsPay.view.mainview.eor.errorwin.ErrorWin');
				var data = Ext.decode(operation._response.responseText);
				errorGrid.down('grid').getStore().loadData(data);
			}
		});
	},

	onNotesBtnClick : function(btn) {
		var me = this;
		var selectedRecord = me.lookupReference('preInvoiceAuditListGrid').getSelectionModel().getSelection()[0].data;
		// var preInvoiceNotesStore = me.getStore('timecardNoteList');
		if (selectedRecord.invoiceGroupId > 0) {

			var preInvoiceNoteWindow = Ext.create('CapsPay.view.common.note.NoteWindow');
			var preInvoiceNoteController = preInvoiceNoteWindow.getController();
			preInvoiceNoteController.lookupReference('txtParentKey').setValue(selectedRecord.invoiceGroupId);
			preInvoiceNoteController.lookupReference('txtParentTable').setValue('INVG');

			preInvoiceNoteController.lookupReference('isShowOnInvoiceColumn').hide();
			preInvoiceNoteController.lookupReference('isShowOnInvoiceCb').hide();

			var parentKey = selectedRecord.invoiceGroupId;
			var parentTable = 'INVG';
			var noteStore = preInvoiceNoteController.getStore('noteWindowList');
			noteStore.getProxy().setExtraParams({
				'parentKey' : parentKey,
				'parentTable' : parentTable
			});
			noteStore.load();
			preInvoiceNoteController.parentViewController = me;
		}
	},

	renderInvoiceGroupStatus : function(value, metaData, record, rowIndex, colIndex, store, view) {
		// renderer for batch status
		var notes = "";
		var status = value;
		if (value != null && value != undefined && (value == 'Open')) {
			var note = record.get('notes');
			if (note != null && note != undefined && note.length > 0) {
				notes = " *";
			}
		}
		return (status + notes);
	},

	fetchPreInvoiceGroupList : function() {
		var me = this;
		var currentForm = me.lookupReference('panelPreInvoiceSearch').getValues();
		var eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0].getValue();
		var clienHeaderId = Ext.ComponentQuery.query('#headerClientComboItemId')[0].getValue();
		var projectHeaderId = Ext.ComponentQuery.query('#headerProjectComboItemId')[0].getValue();
		me.lookupReference('achDebitBtn').disable();
		me.lookupReference('achDebitApprovedBtn').disable();
		me.lookupReference('approvedUserId').hide();
		me.lookupReference('approvedDate').hide();
		me.getStore('preInvoiceGroupList').currentPage = 1;
		var preInvoiceGroupListStore = me.getStore('preInvoiceGroupList');
		if (me.lookupReference('panelPreInvoiceSearch').isValid()) {
			if (eorId > 0 && ((clienHeaderId != null && clienHeaderId > 0) || currentForm.isFromAllClients) && ((projectHeaderId != null && projectHeaderId > 0) || currentForm.isFromAllProjects)) {

				// preInvoiceGroupListStore.getProxy().jsonData = true;
				preInvoiceGroupListStore.getProxy().setExtraParams({
					'eorId' : eorId,
					'invoiceGroupId' : currentForm.invoiceGroupId > 0 ? currentForm.invoiceGroupId : null,
					'invoiceNumber' : currentForm.invoiceNumber > 0 ? currentForm.invoiceNumber : null,
					'batchId' : currentForm.batchId > 0 ? currentForm.batchId : null,
					'officeId' : currentForm.officeId == 0 ? null : currentForm.officeId,
					'showAutoMode' : currentForm.showAutoMode,
					'clientId' : currentForm.isFromAllClients ? null : clienHeaderId,
					'projectId' : currentForm.isFromAllProjects ? null : projectHeaderId,
					'loginUserId' : currentForm.isFromAllUsers == null || currentForm.isFromAllUsers == 0 ? Helper.getLoginUserId() : null,
					'batchType' : currentForm.batchType ? currentForm.batchType : null,
					'status' : currentForm.status ? currentForm.status : null,
					'searchStartDate' : currentForm.fromPayDate,
					'searchEndDate' : currentForm.toPayDate
				});
				preInvoiceGroupListStore.load();
			} else {
				preInvoiceGroupListStore.removeAll();
			}
		}
	},
	
	checkInvoicesProcessed : function(){
		var me = this;
		try {
			var preInvoiceStore = me.getStore('preInvoiceGroupList');
			var preInvoiceAuditList ="";
			if(preInvoiceStore) {
				for (var i = 0; i < preInvoiceStore.getCount(); i++ ) {
					var invoiceStatus = preInvoiceStore.getAt(i).get('invoiceGroupStatus');
					if(invoiceStatus.toUpperCase().indexOf("RUNNING") !== -1 ||invoiceStatus.toUpperCase() == 'RUNNING' || invoiceStatus.toUpperCase() == 'QUEUE'){
						if(preInvoiceAuditList == ""){
							preInvoiceAuditList = preInvoiceAuditList+ preInvoiceStore.getAt(i).get('invoiceGroupId');
						} else {
							preInvoiceAuditList = preInvoiceAuditList + ","+ preInvoiceStore.getAt(i).get('invoiceGroupId');
						}
					}
				}
			}
			
			if(preInvoiceAuditList && preInvoiceAuditList.length > 0){
				var data =Helper.getInvoicesStatus(preInvoiceAuditList);
				var store = me.getStore('preInvoiceGroupList');
				for(var j=0; j < data.length; j++) {
					var invoiceStatus = data[j].status;
					var invoiceGrpId = data[j].invoiceGroupId;
					var invoiceRptName = data[j].invoiceRptName;
					var clientBatchEntryRptName = data[j].clientBatchEntryRptName;
					var batchEntryRptName = data[j].batchEntryRptName;
					var index = store.findExact('invoiceGroupId', invoiceGrpId);
					var invoiceTotal = data[j].invoiceTotal;
					var isNetCalcError = data[j].isNetCalcError;
					var isInvoiceTotalMismatch = data[j].isInvoiceTotalMismatch;
					var errors = data[j].errors;
					var userId = data[j].userId;
					var payDate = data[j].payDate;
					var creditTerms = data[j].creditTerms;
					var warnings = data[j].warnings;
					if(index >= 0) {
						//var selectRecord = store.getAt(index);
						store.getAt(index).set('invoiceGroupStatus', invoiceStatus);
						store.getAt(index).set('invoiceRptName', invoiceRptName);
						store.getAt(index).set('clientBatchEntryRptName', clientBatchEntryRptName);
						store.getAt(index).set('batchEntryRptName', batchEntryRptName);
						store.getAt(index).set('invoiceTotal', invoiceTotal);
						store.getAt(index).set('isNetCalcError', isNetCalcError);
						store.getAt(index).set('isInvoiceTotalMismatch', isInvoiceTotalMismatch);
						store.getAt(index).set('errors', errors);
						store.getAt(index).set('userId', userId);
						store.getAt(index).set('payDate', payDate);
						store.getAt(index).set('creditTerms', creditTerms);
						store.getAt(index).set('warnings', warnings);
						store.getAt(index).commit();
						if(invoiceStatus.toUpperCase().indexOf('PROCESSED') !== -1 || 
								invoiceStatus.toUpperCase() == 'ERRORED' ) {
							me.enableButtonsAfterTriggerFinish();
							if(Helper.getBatchType() == 'Reissue-Checks' || Helper.getBatchType() == 'Adjustment' ){
								me.onRefreshBtnClick();
							}
						}
					}
				}
			}
		} catch (e) {
			//console.log("Error occurred while running preinv trigger");
		}
		
		setTimeout(function() {
			me.checkInvoicesProcessed();
		}, 10000);

	},
	onSelectPreInvoiceGridRow : function(model, record, index, eOpts) {
		/* Ext.Msg.alert('', "You've clicked " + index.toString()); */
	},
	onSelectedCheckBox : function(ct, column, e, t, eOpts) {
		var me = this;
        var isChecked = column.el.hasCls(Ext.baseCSSPrefix + 'grid-hd-checker-on');
        if (isChecked) {
            me.lookupReference('btnExportReports').disable();
        } else {
            me.lookupReference('btnExportReports').enable();
        }
	},
	onExportReportsBtnClick : function(btn) {
		// write export report code here
		var me = this;
		var selectedRecord = me.lookupReference('preInvoiceAuditListGrid').getSelectionModel().getSelection();
		for (var i = 0; i < selectedRecord.length; i++ ) {
			if ((selectedRecord[i].get('invoiceGroupStatus').toUpperCase().indexOf('RUNNING') !== -1)
					||(selectedRecord[i].get('invoiceGroupStatus').toUpperCase().startsWith('ERRORED'))
					|| (selectedRecord[i].get('invoiceGroupStatus').toUpperCase().startsWith('QUEUE'))) {
				Helper.showMessage('Alert', 'Invoice Group status is ' + selectedRecord[i].get('invoiceGroupStatus') + ' and unable to Export reports.', null, Ext.MessageBox.ALERT);
				return;
			}
		}
		var exportReportWindow = Ext.create('CapsPay.view.mainview.eor.preinvoiceaudit.exportreport.ExportReportWindow');
		var exportReportController = exportReportWindow.getController();
		exportReportController.parentViewController = me;
	},
	
	onUploadReportBtnClick : function(btn) {
		var me = this;
		var selectedRecord = me.lookupReference('preInvoiceAuditListGrid').getSelectionModel().getSelection();
		var eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0].getValue();
		var type = btn.reference;
		var showActive = 1;
		if(type == 'btnUploadPreInvoice'){
			type = 'PREINVOICE';
		} else if(type == 'btnUploadInvoice'){
			type = 'INVOICE';
		} else if(type == 'btnUploadCBEA'){
			type = 'CLIENTBEA'
		}else{
			type = 'TCRPT';
		}
		var invoiceGroupIds="";
		var invoiceGroupList = [];
		var message=[];
		
		if(selectedRecord.length <= 10){
			Ext.Msg.alert('Info', 'File upload to Studio+ initiated and scheduled to upload in sometime');
			
			for(var i=0; i<selectedRecord.length; i++){
				
				if(selectedRecord[i].get('invoiceGroupStatus').toUpperCase()== "PROCESSED"){
					var uploadDto = "";
					uploadDto = selectedRecord[i].get('invoiceGroupId');
					var batches = selectedRecord[i].get('batchList');
					if(batches.search(/,/)>1){
						batches=batches.replace(/,/gi, "-");
					}
					uploadDto=uploadDto+"~"+batches
					if(type == 'TCRPT'){
						var batchType = selectedRecord[i].get('batchListType');
						var reportName = "caps_tc_batch";

						if (batchType.toUpperCase() == "Extras".toUpperCase()) {
							reportName = "caps_tc_1day";
						} else {
							if (!Helper.isCommercialClient()) {
								if (Helper.isVenueClient()) {
									reportName = "caps_tc_batch_venue";
								} else {
									reportName = "caps_tc_batch_crew";
								}
							}
						}	
					}
					uploadDto = uploadDto+"~"+reportName;
					invoiceGroupList.push(uploadDto);
				}else{
					message.push(selectedRecord[i].get('invoiceGroupId')+" - Cannot process this record. File upload can only be performed on 'Processed' records.");
				}
			}
			if(message.length > 0){
	         	var conslodatedMsg='';
	         	var index;
	         	for (var i = 0; i < message.length; i++ ) {
	         		conslodatedMsg += message[i]+'</br>';         		
	         	}
	         	Ext.Msg.alert('Error',  conslodatedMsg);
				return;
	         }
			var paramsObject = {
				invoiceGroupList : invoiceGroupList,
				eorId          : eorId,
				type		   : type,
				showActive     : showActive
			};
			me.uploadFile('gtnController/uploadFile', paramsObject);
		}else{
			Ext.Msg.alert('Error Uploading File', 'Cannot process more than 10 Invoices at a time');
			return;
		}
		
	},
	
	uploadFile : function(serviceUrl, paramsObject) {
		var me = this;
		Ext.Ajax.request({
			url : serviceUrl,
			timeout : 6000000,
			method : 'POST',
			params : paramsObject,
			success : function(response) {
				
				try {
					var obj = Ext.decode(response.responseText);
					if(obj.msg!=null){
						Ext.Msg.alert(obj.status, obj.msg);
						if(obj.status=='Success'){
						function hide_message() {
						    Ext.defer(function() {
						        Ext.MessageBox.hide();
						    }, 10000);
						}
						hide_message();
					}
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
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				}
			}
			
		});
		
	},
			
	onDateAfterRender: function(field, eOpts){
		var today = new Date();
		var lastDayOfMonth = new Date(today.getFullYear(), today.getMonth(),today.getDate()+30, 0);
		field.setMaxValue(lastDayOfMonth);
	},
	getInvoicedataByParams: function(){
		var me = this;
		var selectedRecord = me.lookupReference('preInvoiceAuditListGrid').getSelectionModel().getSelection();
		var message=[];
		var invoiceGroupList = [];
		var preInvoiceAuditList ="";
		for (var i = 0; i < selectedRecord.length; i++ ) {
			if(preInvoiceAuditList == "") {
				preInvoiceAuditList = preInvoiceAuditList+ selectedRecord[i].get('invoiceGroupId');
			} else {
				preInvoiceAuditList = preInvoiceAuditList + ","+ selectedRecord[i].get('invoiceGroupId');
			}
		}
		if(preInvoiceAuditList && preInvoiceAuditList.length > 0) {
			var data =Helper.getInvoicesStatus(preInvoiceAuditList);
			var store = me.getStore('preInvoiceGroupList');
			for(var j=0; j < data.length; j++) {
				var invoiceStatus = data[j].status;
				var invoiceGrpId = data[j].invoiceGroupId;
				var invoiceRptName = data[j].invoiceRptName;
				var clientBatchEntryRptName = data[j].clientBatchEntryRptName;
				var batchEntryRptName = data[j].batchEntryRptName;
				var index = store.findExact('invoiceGroupId', invoiceGrpId);
				var invoiceTotal = data[j].invoiceTotal;
				var isNetCalcError = data[j].isNetCalcError;
				var isInvoiceTotalMismatch = data[j].isInvoiceTotalMismatch;
				var errors = data[j].errors;
				var batchId = data[j].batchId;
				var isFinalized = data[j].isFinalized;
				if(index >= 0) {
					//var selectRecord = store.getAt(index);
					store.getAt(index).set('invoiceGroupStatus', invoiceStatus);
					store.getAt(index).set('invoiceRptName', invoiceRptName);
					store.getAt(index).set('clientBatchEntryRptName', clientBatchEntryRptName);
					store.getAt(index).set('batchEntryRptName', batchEntryRptName);
					store.getAt(index).set('invoiceTotal', invoiceTotal);
					store.getAt(index).set('isNetCalcError', isNetCalcError);
					store.getAt(index).set('isInvoiceTotalMismatch', isInvoiceTotalMismatch);
					store.getAt(index).set('errors', errors);
					store.getAt(index).set('isFinalized', isFinalized);
					store.getAt(index).commit();
					if (isFinalized == 1) {
						store.removeAt(index);
					}
				}
				if(errors > 0) {
				   if(isInvoiceTotalMismatch == 1) {
					  message.push("Batch "+batchId+" has Invoice Total Mismatch error and cannot be finalized.");
				   }
				   if(isNetCalcError == 1) {
					  message.push("Batch "+batchId+"  has net calc error(s) and cannot be finalized.");
				   }
				}
			}
		}
		if(message.length > 0) {
			var conslodatedMsg='';
			var index;
			for (var i = 0; i < message.length; i++ ) {
				conslodatedMsg += message[i]+'</br>';
				index = invoiceGroupList.indexOf(message[i].split('-')[0].trim());
				if(index > 0){
					invoiceGroupList.splice(index, 1);
				}
			}
			Ext.Msg.alert('Error',  conslodatedMsg);
			return 0;
		}
	},

	onHotBudgettBtnClick: function(btn){
		var me = this;
		var selectedRecord = me.lookupReference('preInvoiceAuditListGrid').getSelectionModel().getSelection()[0].data;
		if (selectedRecord.invoiceGroupStatus.toUpperCase() == "RUNNING" || selectedRecord.invoiceGroupStatus.toUpperCase() == "QUEUE") {
			Helper.showMessage('', "Invoice Group status is " +selectedRecord.invoiceGroupStatus+ " and unable to get Hot Budget Report.", btn, Ext.Msg.ALERT);
			return;
		} else {
			var batchId = selectedRecord.batchList;
			var invoiceGroupId = selectedRecord.invoiceGroupId;
			var invoiceNumber = selectedRecord.invoiceList;
			var paramsObject = {
				batchId : batchId == null || batchId == undefined || batchId == '' || batchId.includes(',') ? 0 : String(batchId).replace(/\D+/g, ""),
				invoiceGroupId : invoiceGroupId == null || invoiceGroupId == undefined || invoiceGroupId == ''? 0 : invoiceGroupId,
				invoiceNumber : invoiceNumber == null || invoiceNumber == undefined || invoiceNumber == '' || invoiceNumber.includes(',')? 0 : invoiceNumber,
				isTcRequest : 0
			};
			me.sendAjaxRequestForHotBudget('preInvoiceAuditController/hotBudgetReport', paramsObject);
		}
	},

	sendAjaxRequestForHotBudget : function(serviceUrl, paramsObject) {
		window.open(serviceUrl + "?batchId=" + paramsObject.batchId+"&invoiceGroupId="+paramsObject.invoiceGroupId+"&invoiceNumber="+paramsObject.invoiceNumber+"&isTcRequest="+paramsObject.isTcRequest ,"_blank");
		return;
	},

    getColumnsViewOrder : function() {
        var me = this;
        var gridCol = me.lookupReference('preInvoiceAuditListGrid').getColumns();
        var parentColumns = [];

        for (var i = 0; i < gridCol.length; i++) {
            // Skip checkbox/selection columns (they don't have a dataIndex)
            if (!gridCol[i].dataIndex || gridCol[i].dataIndex === '' ||
                gridCol[i].isCheckerHd || gridCol[i].xtype === 'checkcolumn' ||
                gridCol[i].xtype === 'rownumberer') {
                continue;
            }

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
        var params = {
            'eorId' : Helper.getEorId(),
            'updateUser' : Helper.getLoginUserId(),
            'pageViewType' : me.lookupReference('preInvoiceAuditListGrid').getReference(),
            'isDefault' : 1
        };
        UserPreferencePageView.deleteUserPreferenceGridColumns(params, defaultViewBtn);
        if (me.defaultGridColumnView != null) {
            var grid = me.lookupReference('preInvoiceAuditListGrid');
            UserPreferencePageView.loadDefaultGridView(grid.getColumns(), me.defaultGridColumnView, grid);
        }
    },
    onSavePageViewBtnClick : function(btn) {
        var me = this;
        var grid = me.lookupReference('preInvoiceAuditListGrid');
        var pageViewId = me.lookupReference('userPreferencePageViewId'),
            updateCount = me.lookupReference('updateCount'),
            defaultViewBtn = me.lookupReference('defaultPageViewRef');
        var params = {};
        params.userPreferencePageViewId = me.lookupReference('userPreferencePageViewId').getValue();
        params.eorId = Helper.getEorId();
        params.updateUser = Helper.getLoginUserId();
        params.isDefault = 1;
        params.viewName = 'Pre-Invoice Audit Column Order';
        params.pageViewType = grid.getReference();
        params.pageViewColumns = me.getColumnsViewOrder();
        params.deleted = 0;
        params.updateCount = me.lookupReference('updateCount').getValue();

        Helper.showProgressWin('Saving User Preference View, please wait...', 'Saving...');
        UserPreferencePageView.saveUserPreferenceGridColumns(pageViewId, updateCount, params, defaultViewBtn);
    }

});
