Ext.define('CapsPay.view.mainview.eor.invoicing.InvoiceController', {
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on respective button click
	 */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	alias : 'controller.main-eor-invoice-viewctrl',
	requires : ['CapsPay.view.common.note.NoteWindow', 'CapsPay.view.mainview.eor.errorwin.ErrorWin', 'CapsPay.model.eor.GtnMessage', 'CapsPay.view.mainview.eor.invoicing.RegenerateReportWindow', 'CapsPay.view.mainview.eor.invoicing.CheckNumberWindow',
			'CapsPay.view.mainview.eor.invoicing.exportreport.ExportReportWindow', 'CapsPay.view.mainview.eor.invoicing.printreport.PrintReportWindow'],

	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			var me = this;
			var count = me.lookupReference('invoiceGroupListGrid').getSelection().length;
			var isRemapFringeAuth = Permission.isUserAuthorized("RemapFringes", null);
			if (selectedRecord.getData().isOnHold == 1) {
				me.lookupReference('holdFromGLBtn').setText('Release Hold');
			} else {
				me.lookupReference('holdFromGLBtn').setText('Hold from GL');
			}
			if (count == 1) {
				// to enable buttons on record selection
				me.enableDisablebuttons(me.lookupReference('invoiceGroupListGrid').getSelection()[0]);
				var invoiceGroupStatus = me.lookupReference('invoiceGroupListGrid').getSelection()[0].getData().invoiceGroupStatus;
				if (invoiceGroupStatus == 'Sent to GL') {
					me.lookupReference('btnUnFinalize').disable();
					me.lookupReference('btnAujustTaxes').disable();
					me.lookupReference('btnAdjustBilling').disable();
					me.lookupReference('btnNotes').enable();
					me.lookupReference('holdFromGLBtn').disable();
				}
				if (invoiceGroupStatus.toUpperCase() == 'RUNNING') {
					me.enableDisablebuttons(null);
				}

				if (invoiceGroupStatus == 'Processed-cp(H)' || invoiceGroupStatus == 'Processed-cp') {
					me.lookupReference('holdFromGLBtn').enable();
				} else {
					me.lookupReference('holdFromGLBtn').disable();
				}
				var officeId = me.lookupReference('invoiceGroupListGrid').getSelection()[0].getData().officeId;
				var checkPrinterStore = me.getStore('checkPrinterList');
				checkPrinterStore.getProxy().setExtraParams({
					'officeId' : officeId,
					'printerType' : 'checkPrinter'
				});
				checkPrinterStore.load();

				var reportPrinterStore = me.getStore('reportPrinterList');
				reportPrinterStore.getProxy().setExtraParams({
					'officeId' : officeId,
					'printerType' : 'reportPrinter'
				});
				reportPrinterStore.load();

				var invoiceGroupData = me.lookupReference('invoiceGroupListGrid').getSelection()[0].getData();
				var achDebitBtn = me.lookupReference('achDebitBtn');
				var achDebitApprovedBtn = me.lookupReference('achDebitApprovedBtn');
				var achDebitNoteBtn = me.lookupReference('achDebitNoteBtn');
				var approvedUserId = me.lookupReference('approvedUserId');
				var approvedDate = me.lookupReference('approvedDate');
				var isAchDebitAuth = Permission.isUserAuthorized("ACHDebit", null);
				var isAchDebitApprovedAuth = Permission.isUserAuthorized("ACHDebitApproval", null);
				if (isAchDebitAuth && invoiceGroupData.isCodAchClient == 1 && invoiceGroupData.isAchDebit != 1 && invoiceGroupStatus.toUpperCase() != 'ERRORED' && invoiceGroupStatus != 'Sent to GL') {
					achDebitBtn.enable();
				} else {
					achDebitBtn.disable();
				}

				if (isAchDebitApprovedAuth && invoiceGroupData.isCodAchClient == 1 && invoiceGroupData.isAchDebit == 1 && invoiceGroupData.isAchDebitApproved != 1) {
					achDebitApprovedBtn.enable();
				} else {
					achDebitApprovedBtn.disable();
				}

				if (isAchDebitAuth && invoiceGroupData.isCodAchClient == 1 && invoiceGroupStatus.toUpperCase() != 'ERRORED' && invoiceGroupStatus != 'Sent to GL') {
					achDebitNoteBtn.enable();
				} else if (isAchDebitApprovedAuth && invoiceGroupData.isCodAchClient == 1 && invoiceGroupData.isAchDebit == 1 && invoiceGroupStatus.toUpperCase() != 'ERRORED' && invoiceGroupStatus != 'Sent to GL') {
					achDebitNoteBtn.enable();
				} else {
					achDebitNoteBtn.disable();
				}

				if (invoiceGroupData.isAchDebitApproved == 1) {
					approvedUserId.setValue(invoiceGroupData.achDebitApprovedByUser);
					approvedDate.setValue(Ext.util.Format.date(new Date(invoiceGroupData.achDebitApprovedDate), Helper.getDefaultDateTimeFormat()));
					approvedUserId.show();
					approvedDate.show();
				} else {
					approvedUserId.setValue('');
					approvedDate.setValue('');
					approvedUserId.hide();
					approvedDate.hide();
				}
			} else if (count == 0) {
				me.enableDisablebuttons(null);
			} else {
				var invoiceGroupStatus = me.lookupReference('invoiceGroupListGrid').getSelection()[0].getData().invoiceGroupStatus;

				if (invoiceGroupStatus == 'Sent to GL') {
					me.lookupReference('btnUnFinalize').disable();
				} else {
					me.lookupReference('btnUnFinalize').enable();
				}
				me.lookupReference('btnRegenerateReports').enable();
				if (isRemapFringeAuth) {
					me.lookupReference('btnRemapFringes').enable();
				}
				me.lookupReference('btnAujustTaxes').disable();
				me.lookupReference('btnAdjustBilling').disable();
				me.lookupReference('btnInvoiceDisplayReports').disable();
				me.lookupReference('btnPrintChecks').enable();
				me.lookupReference('btnPrintReports').enable();
				me.lookupReference('btnExportReports').enable();
				me.lookupReference('btnNotes').disable();
				// me.lookupReference('holdFromGLBtn').disable();
				me.lookupReference('btnShowErrorWarnings').disable();
				me.lookupReference('achDebitBtn').disable();
				me.lookupReference('achDebitApprovedBtn').disable();
				me.lookupReference('achDebitNoteBtn').disable();
				me.lookupReference('btnRemapFringes').disable();
			}

			if (!Permission.isUserAuthorized("InvoiceAllowOutstandingAmountCheckPrinting", null)) {
				var selectedRecord = me.lookupReference('invoiceGroupListGrid').getSelectionModel().getSelection();
				for (var i = 0; i < selectedRecord.length; i++ ) {
					if (selectedRecord[i].get('hasOutstandingBalance') == 1) {
						me.lookupReference('btnPrintChecks').disable();
					}
				}
			}

		}
	},

	onSelectInvoiceGridRow : function(model, record, index, eOpts) {
		/* Ext.Msg.alert('', "You've clicked " + index.toString()); */
	},

	onSelectedCheckBox : function(ct, column, e, t, eOpts) {
		var me = this;
		var isChecked = column.el.hasCls(Ext.baseCSSPrefix + 'grid-hd-checker-on');
		var selectedRecord = me.lookupReference('invoiceGroupListGrid').getStore();
		var isRemapFringeAuth = Permission.isUserAuthorized("RemapFringes", null);
		var holdGL = false;
		var releaseGL = false;
		for (var i = 0; i < selectedRecord.getCount(); i++ ) {
			if (selectedRecord.getAt(i).get('invoiceGroupStatus').toUpperCase() == 'PROCESSED-CP(H)') {
				releaseGL = true;
			} else if (selectedRecord.getAt(i).get('invoiceGroupStatus').toUpperCase() == 'PROCESSED-CP') {
				holdGL = true;
			} else {
				holdGL = false;
				break;
			}
		}
		if (!isChecked) {
			if (releaseGL) {
				me.lookupReference('holdFromGLBtn').setText('Release Hold');
				me.lookupReference('holdFromGLBtn').enable();
				me.lookupReference('btnUnFinalize').enable();
				me.lookupReference('btnRegenerateReports').enable();
				if (isRemapFringeAuth) {
					me.lookupReference('btnRemapFringes').enable();
				}
				me.lookupReference('btnAujustTaxes').disable();
				me.lookupReference('btnAdjustBilling').disable();
				me.lookupReference('btnInvoiceDisplayReports').disable();
				me.lookupReference('btnPrintChecks').enable();
				me.lookupReference('btnPrintReports').enable();
				me.lookupReference('btnExportReports').enable();
				me.lookupReference('btnNotes').disable();
			} else if (holdGL) {
				me.lookupReference('holdFromGLBtn').setText('Hold from GL');
				me.lookupReference('holdFromGLBtn').enable();
				me.lookupReference('btnUnFinalize').enable();
				me.lookupReference('btnRegenerateReports').enable();
				if (isRemapFringeAuth) {
					me.lookupReference('btnRemapFringes').enable();
				}
				me.lookupReference('btnAujustTaxes').disable();
				me.lookupReference('btnAdjustBilling').disable();
				me.lookupReference('btnInvoiceDisplayReports').disable();
				me.lookupReference('btnPrintChecks').enable();
				me.lookupReference('btnPrintReports').enable();
				me.lookupReference('btnExportReports').enable();
				me.lookupReference('btnNotes').disable();
			} else {
				me.lookupReference('btnUnFinalize').enable();
				me.lookupReference('btnRegenerateReports').enable();
				if (isRemapFringeAuth) {
					me.lookupReference('btnRemapFringes').enable();
				}
				me.lookupReference('btnAujustTaxes').disable();
				me.lookupReference('btnAdjustBilling').disable();
				me.lookupReference('btnInvoiceDisplayReports').disable();
				me.lookupReference('btnPrintChecks').enable();
				me.lookupReference('btnPrintReports').enable();
				me.lookupReference('btnExportReports').enable();
				me.lookupReference('btnNotes').disable();
				me.lookupReference('holdFromGLBtn').disable();
			}
		} else {
			me.enableDisablebuttons(null);
		}
	},

	checkPreviledgeBeforeViewRender : function() {
		// Write code here to enable /hide any button based upon
		// priviledge
		var me = this;
		if (!Permission.isUserAuthorized("InvoiceUnFinalize", null)) {
			me.lookupReference('btnUnFinalize').hide();
		}
		if (!Permission.isUserAuthorized("InvoiceAdjustTaxes", null)) {
			me.lookupReference('btnAujustTaxes').hide();
		}
		if (!Permission.isUserAuthorized("InvoiceAdjustBilling", null)) {
			me.lookupReference('btnAdjustBilling').hide();
		}
		if (!Permission.isUserAuthorized("InvoicePrintChecks", null)) {
			me.lookupReference('btnPrintChecks').hide();
		}
		if (!Permission.isUserAuthorized("InvoiceHoldFromGL", null)) {
			me.lookupReference('holdFromGLBtn').hide();
		}
	},
	populateDefaultValuesAfterViewRender : function() {
		// Write code here to populate default values in view after view render
		var me = this;
		me.populateBankAccount();
		// populate office combo
		var invoiceOfficeStore = this.getViewModel().getStore('invoiceOfficeComboList');
		invoiceOfficeStore.load(function(records, operation, success) {
			if (success && records.length > 0) {
				// set Default value for office combo
				me.getStore('invoiceOfficeComboList').insert(0, {
					'officeId' : null,
					'processCenterName' : '* - ALL OFFICES'
				});
				me.lookupReference('cmbInvoiceOffice').setValue(Helper.getLoginData().officeId);
				me.fetchInvoiceList();
			}
			// disable the buttons
			me.enableDisablebuttons(null);
		});

	},

	populateCheckPrinter : function() {
		var me = this;
		// var officeId = me.lookupReference('cmbInvoiceOffice').getValue();
		var checkPrinterStore = me.getStore('checkPrinterList');
		checkPrinterStore.getProxy().setExtraParams({
			'officeId' : officeId,
			'printerType' : 'checkPrinter'
		});
		checkPrinterStore.load();
	},

	populateReportPrinter : function() {
		var me = this;
		// var officeId = me.lookupReference('cmbInvoiceOffice').getValue();
		var reportPrinterStore = me.getStore('reportPrinterList');
		reportPrinterStore.getProxy().setExtraParams({
			'officeId' : officeId,
			'printerType' : 'reportPrinter'
		});
		reportPrinterStore.load();
	},
	populateBankAccount : function() {
		var me = this;
		var eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0].getValue();
		var bankAccountStore = me.getStore('bankAccountList');
		bankAccountStore.getProxy().setExtraParams({
			'eorId' : eorId
		});
		bankAccountStore.load();
	},

	/*
	 * onInvoiceGroupSelection : function(selModel, selected, eOpts) { var me = this; // to enable buttons on record selection me.enableDisablebuttons(selected); },
	 */
	enableDisablebuttons : function(selected) {
		var me = this;
		var isRemapFringeAuth = Permission.isUserAuthorized("RemapFringes", null);
		if (selected != null) {
			me.lookupReference('btnUnFinalize').enable();
			me.lookupReference('btnRegenerateReports').enable();
			if (isRemapFringeAuth) {
				me.lookupReference('btnRemapFringes').enable();
			}
			me.lookupReference('btnAujustTaxes').enable();
			me.lookupReference('btnAdjustBilling').enable();
			me.lookupReference('btnInvoiceDisplayReports').enable();
			me.lookupReference('btnPrintChecks').enable();
			me.lookupReference('btnPrintReports').enable();
			me.lookupReference('btnExportReports').enable();
			me.lookupReference('btnNotes').enable();
			me.lookupReference('holdFromGLBtn').enable();
			me.lookupReference('btnShowErrorWarnings').enable();
		} else {
			me.lookupReference('btnUnFinalize').disable();
			me.lookupReference('btnRegenerateReports').disable();
			me.lookupReference('btnRemapFringes').disable();
			me.lookupReference('btnAujustTaxes').disable();
			me.lookupReference('btnAdjustBilling').disable();
			me.lookupReference('btnInvoiceDisplayReports').disable();
			me.lookupReference('btnPrintChecks').disable();
			me.lookupReference('btnPrintReports').disable();
			me.lookupReference('btnExportReports').disable();
			me.lookupReference('btnNotes').disable();
			me.lookupReference('holdFromGLBtn').disable();
			me.lookupReference('btnShowErrorWarnings').disable();
			me.lookupReference('achDebitBtn').disable();
			me.lookupReference('achDebitApprovedBtn').disable();
			me.lookupReference('achDebitNoteBtn').disable();
			me.lookupReference('approvedUserId').hide();
			me.lookupReference('approvedDate').hide();
		}
	},
	onInvoiceOfficeSelect : function(combo, record, eOpts) {
		// write code here on office selection
		var me = this;
		me.lookupReference('officeNameColumn').show();
		//this.fetchInvoiceList();
	},
	/*onInvoiceActiveSelect : function(field, newValue, oldValue, eOpts) {
		// Write code here on Active select
		this.fetchInvoiceList();
	},*/
	/*onInvoiceAllUsersSelect : function(field, newValue, oldValue, eOpts) {
		// write code here on all user check box select
		this.fetchInvoiceList();
	},*/
	onInvoiceAllClientsSelect : function(field, newValue, oldValue, eOpts) {
		var me = this;
		if (newValue) {
			me.lookupReference('cbInvoiceAllProjects').setValue(true);
			me.lookupReference('clientNameColumn').show();
			me.lookupReference('projectNameColumn').show();
		} else {
			me.lookupReference('clientNameColumn').hide();
		}
		//me.fetchInvoiceList();
	},
	onInvoiceAllProjectsSelect : function(field, newValue, oldValue, eOpts) {
		var me = this;
		// write code here on all Projects check box select
		if (newValue) {
			me.lookupReference('projectNameColumn').show();
		} else {
			me.lookupReference('projectNameColumn').hide();
		}
		//me.fetchInvoiceList();
	},
	onClearBtnClick : function(btn) {
		var me = this;
		me.enableDisablebuttons(null);
	},

	onACHDebitBtnClick : function() {
		var me = this;
		var invoiceGroupId = me.lookupReference('invoiceGroupListGrid').getSelection()[0].getData().invoiceGroupId;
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

	onACHDebitApprovedBtnClick : function() {
		var me = this;
		var invoiceGroupId = me.lookupReference('invoiceGroupListGrid').getSelection()[0].getData().invoiceGroupId;
		var paramsObject = {
			invoiceGroupId : invoiceGroupId,
			updateUser : Helper.getLoginUserId()
		};
		me.updateACHDebit('invoiceController/achDebitApprove', paramsObject);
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

		var parentKey = me.lookupReference('invoiceGroupListGrid').getSelection()[0].get('invoiceGroupId');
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
	/*
	 * onUnFinalizeBtnClick : function(btn){ // write unfinalize code here var me = this; var selectedRecord = me.lookupReference('invoiceGroupListGrid').getSelectionModel().getSelection()[0].data; if (selectedRecord.isChecksPrinted > 0) { Helper.showConfirmation('WARNING: Checks have been printed
	 * for Invoice Group ' +selectedRecord.invoiceGroupId+ ' Are you sure you want to unfinalize this invoice group'+' ?', 'Confirm', me.unFinalizeInvoice(me)); } else{ me.unFinalizeInvoice(me); } if (selectedRecord.isSentToAccounting > 0) { Helper.showMessage('Invoice Group
	 * '+selectedRecord.invoiceGroupId+' has been sent to accounting and cannot be unfinalized.'); me.unFinalizeInvoice; } else { return; } },
	 */
	onUnFinalizeBtnClick : function(btn) {
		var me = this;
		// var selectedRecord = me.lookupReference('invoiceGroupListGrid').getSelectionModel().getSelection()[0].data;
		var selectedRecord = me.lookupReference('invoiceGroupListGrid').getSelectionModel().getSelection();
		var unfinalizeInvoiceList = [];
		for (var i = 0; i < selectedRecord.length; i++ ) {
			var unfinalizeList = {};
			unfinalizeList.invoiceGroupId = selectedRecord[i].get('invoiceGroupId');
			unfinalizeList.userId = Helper.getLoginUserId();
			unfinalizeList.isExecutivePay = selectedRecord[i].get('isExecutivePay');
			unfinalizeInvoiceList.push(unfinalizeList);
		}
		var msg = null;
		if (selectedRecord.length == 1) {
			msg = 'Are you sure you want to unFinalize this Invoice Groups';
		} else {
			msg = 'Are you sure you want to unFinalize these Invoice Groups';
		}
		Ext.Msg.show({
			title : 'Confirm',
			msg : msg,
			buttons : Ext.Msg.YESNO,
			icon : Ext.Msg.QUESTION,
			fn : function(btn) {
				if (btn === 'yes') {
					me.unFinalizeInvoice(unfinalizeInvoiceList);
					me.enableDisablebuttons(null);
				} else {
					return;
				}
			}
		});
		/*
		 * if (selectedRecord.invoiceGroupId != null) { if (selectedRecord.errors > 0) { Helper.showMessage('', 'Invoice Group status is Errored, UnFinalize request rejected'); } else if (selectedRecord.warnings > 0) { Helper.showConfirmation('Invoice Group has Warnings - Are you sure you want to
		 * unFinalize ' + selectedRecord.invoiceGroupId + ' ?', 'Confirm', me.unFinalizeInvoice); Ext.Msg.show({ title : 'Confirm', msg : 'Invoice Group has Warnings - Are you sure you want to unFinalize ' + selectedRecord.invoiceGroupId + ' ?', buttons : Ext.Msg.YESNO, icon : Ext.Msg.QUESTION, fn :
		 * function(btn) { if (btn === 'yes') { Helper.showMessage('', 'Invoice Group '+selectedRecord.invoiceGroupId+' has been submitted for unFinalization. When the process is completed the Invoice Group will appear in PreInvoicing.'); me.unFinalizeInvoice(me); me.enableDisablebuttons(null); }
		 * else { return; } } }); } else if (selectedRecord.isChecksPrinted > 0) { Helper.showConfirmation('WARNING: Checks have been printed for Invoice Group ' + selectedRecord.invoiceGroupId + ' Are you sure you want to unfinalize this invoice group' + ' ?', 'Confirm', me.unFinalizeInvoice);
		 * Ext.Msg.show({ title : 'Confirm', msg : 'WARNING: Checks have been printed for Invoice Group ' + selectedRecord.invoiceGroupId + ' Are you sure you want to unfinalize this invoice group' + ' ?', buttons : Ext.Msg.YESNO, icon : Ext.Msg.QUESTION, fn : function(btn) { if (btn === 'yes') {
		 * me.unFinalizeInvoice(me); me.enableDisablebuttons(null); } else { return; } } }); } else { Helper.showConfirmation('Are you sure you want to unFinalize Invoice Group ' + selectedRecord.invoiceGroupId + ' ?', 'Confirm', me.unFinalizeInvoice); Ext.Msg.show({ title : 'Confirm', msg : 'Are
		 * you sure you want to unFinalize Invoice Group ' + selectedRecord.invoiceGroupId + ' ?', buttons : Ext.Msg.YESNO, icon : Ext.Msg.QUESTION, fn : function(btn) { if (btn === 'yes') { Helper.showMessage('', 'Invoice Group '+selectedRecord.invoiceGroupId+' has been submitted for
		 * unFinalization. When the process is completed the Invoice Group will appear in Invoicing.'); me.unFinalizeInvoice(me); me.enableDisablebuttons(null); } else { return; } } }); } }
		 */
	},
	unFinalizeInvoice : function(unfinalizeInvoiceList) {
		var me = this;
		// var selectedRecord = me.lookupReference('invoiceGroupListGrid').getSelectionModel().getSelection()[0].data;
		// if (selectedRecord.invoiceGroupId != null) {
		// var paramsObject = {
		// isExecutivePay : selectedRecord.isExecutivePay,
		// userId : Helper.getLoginUserId(),
		// procedureReturnCode : 0,
		// invoiceGroupId : selectedRecord.invoiceGroupId
		// };
		// update the due date
		Ext.Ajax.setTimeout(6000000);
		Ext.Ajax.request({
			url : 'invoiceController/unFinalizeInvoice',
			timeout : 6000000,
			method : 'POST',
			headers : {
				"Accept" : "application/json"
			},
			jsonData : unfinalizeInvoiceList,
			success : function(response) {
				try {
					var result = Ext.decode(response.responseText);
					if (result < 0) {
						var msg = '';
						if (result == -2) {
							msg = 'Cannot be Unfinalized, Some Invoices were already SENT TO GL';
						} else {
							msg = 'Cannot be Unfinalized, Some Invoices were already Unfinalized';
						}						
						Ext.Msg.show({
							title : 'Warning',
							msg : msg,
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
						me.onRefreshBtnClick();
						// preInvoice will Refresh
						var preInvoiceView = Ext.ComponentQuery.query('main-eor-preinvoiceaudit')[0];
						if (preInvoiceView != undefined) {
							var preInvoiceController = preInvoiceView.getController();
							preInvoiceController.onRefreshBtnClick();
						}
						// timeCard will Refresh
						var timecardView = Ext.ComponentQuery.query('batch-timecard')[0];
						if (timecardView != undefined) {
							var timecardController = timecardView.getController();
							timecardController.getTimecardList();
							Ext.MessageBox.hide();
							timecardController.setButtonsDisabled();
						}
					}
				} catch (ex) {
					// Hide the progress bar upon
					// success of operation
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

	onRemapFringesBtnClick : function(btn) {
		var me = this;
		var selectedRecord = me.lookupReference('invoiceGroupListGrid').getSelectionModel().getSelection()[0];
		
		var selectionIndex = me.lookupReference('invoiceGroupListGrid').getStore().indexOf(selectedRecord);
		var invoiceStore = me.getStore('invoiceList').getAt(selectionIndex);

		if (selectedRecord) {
			var paramsObject = {
				invoiceGroupId : selectedRecord.get('invoiceGroupId'),
				updateUser : Helper.getLoginUserId()
			};

			Ext.Msg.show({
				title : 'Confirm',
				msg : 'Are you sure you want to Remap Fringes',
				buttons : Ext.Msg.YESNO,
				icon : Ext.Msg.QUESTION,
				fn : function(btn) {
					if (btn === 'yes') {
						invoiceStore.set('invoiceGroupStatus', 'RUNNING');
						invoiceStore.commit();
						me.sendAjaxRequestForRemapFringes('invoiceController/remapFringes', paramsObject);
						me.enableDisablebuttons(null);
					} else {
						return;
					}
				}
			});
		}
	},

	sendAjaxRequestForRemapFringes : function(serviceUrl, paramsObject) {
		var me = this;
		Ext.Ajax.setTimeout(6000000);
		Ext.Ajax.request({
			url : serviceUrl,
			timeout : 6000000,
			method : 'POST',
			params : paramsObject,
			success : function(response) {
				try {
					var result = Ext.decode(response.responseText);
					if (result.procedureReturnCode < 0) {
						Ext.Msg.alert('Error', result.errorMessage);
					} else {
						me.onRefreshBtnClick();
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

	onAdjustTaxesBtnClick : function(btn) {
		var me = this;
		// write Adjust tax code here

		var tabPanel = Ext.ComponentQuery.query('#centerTabPanelItemId')[0];
		var eorTaxesTab = Ext.ComponentQuery.query('main-eor-invoice-adjusttaxes-eortaxes', tabPanel)[0];
		if (eorTaxesTab != undefined) {
			tabPanel.remove(eorTaxesTab);
		}
		var selectedRecord = me.lookupReference('invoiceGroupListGrid').getSelectionModel().getSelection()[0].data;

		Helper.showScreen("EOR Taxes", "EOR Taxes", '', 'main-eor-invoice-adjusttaxes-eortaxes', me, '');
		var eorTaxesView = Ext.ComponentQuery.query('main-eor-invoice-adjusttaxes-eortaxes')[0];
		var eorTaxesViewController = eorTaxesView.getController();
		eorTaxesViewController.lookupReference('eorTaxesInvoiceGroup').setValue(selectedRecord.invoiceGroupId);
		eorTaxesViewController.isAdjustmentBatch = selectedRecord.isAdjustment;
		eorTaxesViewController.resetNetTotal('0.00', '0.00', selectedRecord.isAdjustment);

		var eorTaxesStore = eorTaxesViewController.getStore('eorTaxEmployeeComboList');
		eorTaxesStore.getProxy().setExtraParams({
			'invoiceGroupId' : selectedRecord.invoiceGroupId
		});
		eorTaxesStore.load();

	},

	onAdjustBillingBtnClick : function(btn) {
		var me = this;
		var selectedRecord = me.lookupReference('invoiceGroupListGrid').getSelectionModel().getSelection()[0].data;
		var adjustBillingExistView = Ext.ComponentQuery.query('main-eor-invoice-adjustBilling')[0];
		if (adjustBillingExistView != undefined) {
			adjustBillingExistView.destroy();
		}
		Helper.showScreen("AdjustBilling", "Billing Adjustment", '', 'main-eor-invoice-adjustBilling', me, '');
		var adjustBillingView = Ext.ComponentQuery.query('main-eor-invoice-adjustBilling')[0];
		var adjustBillingViewController = adjustBillingView.getController();
		adjustBillingViewController.lookupReference('eorBillingInvoiceGroup').setValue(selectedRecord.invoiceGroupId);
		adjustBillingViewController.clientId = selectedRecord.clientId;
		var employeeListStore = adjustBillingViewController.getStore('employeeList');
		employeeListStore.getProxy().setExtraParams({
			'invoiceGroupId' : selectedRecord.invoiceGroupId
		});
		employeeListStore.load();

		var adjustBillingTypeStore = adjustBillingViewController.getStore('billingTypeComboList');
		adjustBillingTypeStore.getProxy().setExtraParams({
			'invoiceGroupId' : selectedRecord.invoiceGroupId
		});
		adjustBillingTypeStore.load();
		// employeeInquiryViewController.loadEorEmployeeList();
		/*
		 * // Open Billing AdjustMent var me = this; Helper.showScreen("AdjustBilling", "AdjustBilling", '', 'main-eor-invoice-adjustBilling', me, '');
		 */
	},

	onPrintChecksBtnClick : function(btn) {
		// write Print checks code here
		var me = this;
		var officeId = me.lookupReference('cmbInvoiceOffice').getValue();
		var currentForm = me.lookupReference('invoiceGroupForm').getValues();
		currentForm.userId = Helper.getLoginUserId();
		currentForm.officeId = officeId;
		delete currentForm.reportPrinterId;
		delete currentForm.printerId;

		var printer = me.lookupReference('invoiceGroupForm').getValues();
		printer.printerName = me.lookupReference('cmbCheckPrinter').getRawValue();
		delete printer.checkSortOrder;
		delete printer.payDate;
		delete printer.bankId;
		delete printer.reportPrinterId;

		currentForm.printer = printer;
		var printJobs = [];

		if (me.lookupReference('cmbCheckPrinter').getValue() == null) {
			Helper.showMessage('Alert', 'A Check Printer must be selected.', null, Ext.MessageBox.ALERT);
			me.lookupReference('cmbCheckPrinter').focus();
			return;
		}
		if (me.lookupReference('cmbBankName').getValue() == null) {
			Helper.showMessage('Alert', 'A Bank Account must be selected.', null, Ext.MessageBox.ALERT);
			me.lookupReference('cmbBankName').focus();
			return;
		}
		var reprintChecks = false;
		var selectedRecord = me.lookupReference('invoiceGroupListGrid').getSelectionModel().getSelection();
		var count = selectedRecord.length;

		for (var i = 0; i < selectedRecord.length; i++ ) {

			var currentForm = me.lookupReference('invoiceGroupForm').getValues();
			currentForm.userId = Helper.getLoginUserId();
			currentForm.officeId = officeId;
			var printer = {
				printerId : currentForm.printerId,
				printerName : me.lookupReference('cmbCheckPrinter').getRawValue()
			};
			delete currentForm.reportPrinterId;
			delete currentForm.printerId;

			currentForm.printer = printer;

			var jobs = {};
			jobs = currentForm;
			jobs.eorId = Helper.getEorId();
			jobs.clientId = selectedRecord[i].get('clientId');
			jobs.projectId = selectedRecord[i].get('projectId');
			jobs.invoiceGroupId = selectedRecord[i].get('invoiceGroupId');
			jobs.batchType = selectedRecord[i].get('batchType');
			printJobs.push(jobs);

			if ((!selectedRecord[i].get('invoiceGroupStatus').toUpperCase().startsWith('PROCESSED')) && (selectedRecord[i].get('invoiceGroupStatus').toUpperCase() != 'SENT TO GL')) {
				Helper.showMessage('Alert', 'Invoice Group status is ' + selectedRecord[i].get('invoiceGroupStatus') + ' and unable to Print checks.', null, Ext.MessageBox.ALERT);
				return;
			}
			if (selectedRecord[i].get('isChecksPrinted') == '1') {
				if (!Permission.isUserAuthorized("InvoiceReprintChecks", null)) {
					Helper.showMessage('Alert', 'Checks have already been printed for Invoice Group ' + selectedRecord[i].get('invoiceGroupId') + ' and you are not authorized to re-print checks.', null, Ext.MessageBox.ALERT);
					return;
				} else {
					if (count > 1) {
						Helper.showMessage('Alert', 'To re-print checks, you must select only one invoice group.', null, Ext.MessageBox.ALERT);
						return;
					} else {
						reprintChecks = true;
					}
				}
			}
		}

		if (!reprintChecks) { // get sort order if first-time
			if ((me.lookupReference('cmbCheckSortOrder').getValue() == null) || (Ext.isEmpty(me.lookupReference('cmbCheckSortOrder').getValue()))) {
				Helper.showMessage('Alert', 'A Check sort order must be selected.', null, Ext.MessageBox.ALERT);
				me.lookupReference('cmbCheckSortOrder').focus();
				return;
			}
		}
		if (reprintChecks) { // only one IG if reprinting checks
			// me.lookupReference('cmbBankName').setValue(selectedRecord[0].get('bankId'));
			Ext.Msg.show({
				title : 'Confirm',
				msg : 'Checks have already been printed for Invoice Group ' + selectedRecord[0].get('invoiceGroupId') + '.  Are you sure you want to re-print checks?.',
				buttons : Ext.Msg.YESNO,
				icon : Ext.Msg.QUESTION,
				fn : function(btn) {
					if (btn === 'yes') {
						me.showCheckNumWin(printJobs, selectedRecord, me.lookupReference('cmbCheckSortOrder').getValue());
					} else {
						return;
					}
				}

			});
		} else {
			var selectionRecord = me.lookupReference('invoiceGroupListGrid').getSelectionModel().getSelection();
			/*
			 * for(var i = 0; i <selectionRecord.length ;i++) { currentForm.invoiceGroupId = selectionRecord[i].get('invoiceGroupId'); printJobs.push(currentForm); }
			 */
			// for update status to RUNNING
			for (var i = 0; i < selectionRecord.length; i++ ) {
				var selectionIndex = me.lookupReference('invoiceGroupListGrid').getStore().indexOf(selectionRecord[i]);
				var invoiceStore = me.getStore('invoiceList').getAt(selectionIndex);
				invoiceStore.set('invoiceGroupStatus', 'RUNNING');
				invoiceStore.commit();
			}

			Helper.showMessage('Info', 'These Checks have been submitted for printing.', null, Ext.MessageBox.ALERT);
			me.enableDisablebuttons(null);
			Ext.Ajax.request({
				url : 'gtnController/printChecks',
				timeout : 1500000,
				method : 'POST',
				headers : {
					"Accept" : "application/json"
				},
				jsonData : printJobs,
				success : function(response) {
					try {
						var result = Ext.decode(response.responseText);
						var count = 0;
						var copies = 0;
						var msg = "";
						var lastCheck = null;
						var firstCheck = null;
						var totalNetAmount = null;
						var len1 = result.length - 1;
						for (var i = 0; i < result.length; i++ ) {
							if (result[i].errorMessage == null) {
								msg += 'Check Print has been submitted for ' + result[i].countOfChecks + ' Check(s): ' + result[i].firstCheckNumber + ' through ' + result[i].lastCheckNumber + ' for Invoice Group #' + result[i].invoiceGroupId + '.<br/>';
								count += result[i].countOfChecks;
								copies += result[i].copies;
								totalNetAmount = result[i].totalNetAmount;
								firstCheck = result[0].firstCheckNumber;
								lastCheck = result[len1].lastCheckNumber;
							}
						}
						msg += 'A total of ' + count + ' Checks have been printed for ' + copies + ' Invoice Groups, check numbers ' + firstCheck + ' through ' + lastCheck + ' for a total value of ' + totalNetAmount;
						if (result.length == 1) {
							if (result[0].errorMessage != null) {
								msg = 'Check Print has been submitted for ' + result[0].countOfChecks + ' Check(s). for Invoice Group #' + result[0].invoiceGroupId + '';
							}
						}
						Ext.Msg.show({
							title : 'Printing',
							msg : msg,
							buttons : Ext.Msg.OK,
							// icon : Ext.Msg.QUESTION,
							fn : function(btn) {
								if (btn === 'ok') {
									// timeCard will Refresh
									me.onRefreshBtnClick();
									var timecardView = Ext.ComponentQuery.query('batch-timecard')[0];
									if (timecardView != undefined) {
										var timecardController = timecardView.getController();
										timecardController.getTimecardList();
										Ext.MessageBox.hide();
										timecardController.setButtonsDisabled();
									}
								} else {
									return;
								}
							}

						});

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
		}
	},

	showCheckNumWin : function(printJobs, selectedRecord, cmbCheckSortOrder) {
		var me = this;
		var checkNumberWindow = Ext.create('CapsPay.view.mainview.eor.invoicing.CheckNumberWindow');
		var checkNumberController = checkNumberWindow.getController();
		checkNumberController.printJobs = printJobs;
		checkNumberController.selectedRecord = selectedRecord;
		checkNumberController.cmbCheckSortOrder = cmbCheckSortOrder;

		checkNumberController.parentViewController = me;
	},

	onPrintReportsBtnClick : function(btn) {
		// write print report code here
		var me = this;
		var selectedRecord = me.lookupReference('invoiceGroupListGrid').getSelectionModel().getSelection();
		var selectedId = '';
		var officeId = me.lookupReference('cmbInvoiceOffice').getValue();
		var printJobs = [];
		if (me.lookupReference('cmbReportPrinter').getValue() == null) {
			Helper.showMessage('Alert', 'A Report Printer must be selected.', null, Ext.MessageBox.ALERT);
			me.lookupReference('cmbReportPrinter').focus();
			return;
		}
		for (var i = 0; i < selectedRecord.length; i++ ) {
			if ((selectedRecord[i].get('invoiceGroupStatus').toUpperCase().startsWith('RUNNING'))) {
				Helper.showMessage('Alert', 'Invoice Group status is ' + selectedRecord[i].get('invoiceGroupStatus') + ' and unable to Print reports.', null, Ext.MessageBox.ALERT);
				return;
			}
			if (selectedRecord[i].get('isCheckNumbersAssigned') == '0') {
				if (selectedRecord[i].get('invoiceGroupId')) {
					if (selectedId.length > 0)
						selectedId += ',';
					selectedId += selectedRecord[i].get('invoiceGroupId');
				}
			}

			var currentForm = me.lookupReference('invoiceGroupForm').getValues();
			currentForm.userId = Helper.getLoginUserId();
			currentForm.officeId = officeId;
			var printCmb = me.lookupReference('cmbReportPrinter');
			var printer = {
				printerId : printCmb.getValue(),
				printerName : printCmb.getRawValue()
			};
			delete currentForm.reportPrinterId;
			delete currentForm.printerId;

			currentForm.printer = printer;

			var jobs = {};
			jobs = currentForm;
			jobs.eorId = Helper.getEorId();
			jobs.clientId = selectedRecord[i].get('clientId');
			jobs.projectId = selectedRecord[i].get('projectId');
			jobs.invoiceGroupId = selectedRecord[i].get('invoiceGroupId');
			jobs.batchType = selectedRecord[i].get('batchType');
			printJobs.push(jobs);
		}

		if (selectedId.length > 0) {
			var msg = "Check Numbers for Invoice Groups " + selectedId + " have not been created. Press 'Yes' to continue printing or 'No' to stop.";
			Ext.Msg.show({
				title : 'Warn',
				msg : msg,
				buttons : Ext.Msg.YESNO,
				icon : Ext.Msg.QUESTION,
				fn : function(btn) {
					if (btn === 'yes') {
						/* me.onPrintBtnClick(); */
						me.printReportWindow(printJobs);
					} else {
						return;
					}
				}

			});
		} else {
			/* me.onPrintBtnClick(); */
			me.printReportWindow(printJobs);
		}
	},
	printReportWindow : function(printJobs) {
		var me = this;
		var printReportWindow = Ext.create('CapsPay.view.mainview.eor.invoicing.printreport.PrintReportWindow');
		var printReportController = printReportWindow.getController();
		printReportController.printJobs = printJobs;
		printReportController.parentViewController = me;
	},
	/*
	 * onPrintBtnClick : function() { var me = this; var selectedRecord = me.lookupReference('invoiceGroupListGrid').getSelectionModel().getSelection(); var officeId = me.lookupReference('cmbInvoiceOffice').getValue(); var printJobs = [];
	 * 
	 * for (var i = 0; i < selectedRecord.length; i++ ) { var currentForm = me.lookupReference('invoiceGroupForm').getValues(); currentForm.userId = Helper.getLoginUserId(); currentForm.officeId = officeId; var printCmb = me.lookupReference('cmbReportPrinter'); var printer = { printerId :
	 * printCmb.getValue(), printerName : printCmb.getRawValue() }; delete currentForm.reportPrinterId; delete currentForm.printerId;
	 * 
	 * currentForm.printer = printer;
	 * 
	 * var jobs = {}; jobs = currentForm; jobs.eorId = Helper.getEorId(); jobs.clientId = selectedRecord[i].get('clientId'); jobs.projectId = selectedRecord[i].get('projectId'); jobs.invoiceGroupId = selectedRecord[i].get('invoiceGroupId'); jobs.batchType = selectedRecord[i].get('batchType');
	 * printJobs.push(jobs); } me.sendAjaxRequestPrintReports('gtnController/printReports', printJobs); },
	 * 
	 * sendAjaxRequestPrintReports : function(serviceUrl, printJobs) { var me = this; Ext.Ajax.setTimeout(600000); Ext.Ajax.request({ url : serviceUrl, timeout : 6000000, method : 'POST', headers : { "Accept" : "application/json" }, jsonData : printJobs, success : function(response) { try { // var
	 * result = Ext.decode(response.responseText); if (response.responseText == 'success') { me.onRefreshBtnClick(); // Helper.showMessage('INFO', 'The following reports have been exported to user directory "'+ Helper.getLoginData().userId +'" in CAPS', null, Ext.MessageBox.ALERT); } } catch (ex) { //
	 * Hide the progress bar upon success of operation Ext.MessageBox.hide(); if (ex.Message) { Ext.Msg.alert('Status', 'Exception: ' + ex.Message); } } }, failure : function(response) { if (response.responseText) { Ext.Msg.alert('Error', response.responseText); } else { //Ext.Msg.alert('Whoops',
	 * 'Something wrong happened!'); } } }); },
	 */
	onExportReportsBtnClick : function(btn) {
		// write export report code here
		var me = this;
		var selectedRecord = me.lookupReference('invoiceGroupListGrid').getSelectionModel().getSelection();
		for (var i = 0; i < selectedRecord.length; i++ ) {
			if ((selectedRecord[i].get('invoiceGroupStatus').toUpperCase().startsWith('RUNNING'))) {
				Helper.showMessage('Alert', 'Invoice Group status is ' + selectedRecord[i].get('invoiceGroupStatus') + ' and unable to Export reports.', null, Ext.MessageBox.ALERT);
				return;
			}
		}
		var exportReportWindow = Ext.create('CapsPay.view.mainview.eor.invoicing.exportreport.ExportReportWindow');
		var exportReportController = exportReportWindow.getController();

		exportReportController.parentViewController = me;
	},
	onHoldfromGLBtnClick : function(btn) {
		// write hold from gl code here
		// write unfinalize code here
		var me = this;
		var isOnHold = 0;
		// var selectedRecord = me.lookupReference('invoiceGroupListGrid').getSelectionModel().getSelection()[0].data;
		var selectedRecord = me.lookupReference('invoiceGroupListGrid').getSelectionModel().getSelection();
		var countInvoiceGroupsInSet = 0;
		var invoiceGroups = '';
		for (var i = 0; i < selectedRecord.length; i++ ) {
			invoiceGroups = invoiceGroups + (countInvoiceGroupsInSet > 0 ? "," : "") + selectedRecord[i].get('invoiceGroupId');
			countInvoiceGroupsInSet++;
		}
		if (invoiceGroups.length > 0) {
			if (me.lookupReference('holdFromGLBtn').getText() == 'Release Hold') {
				isOnHold = 0;
			} else {
				isOnHold = 1;
			}
			var paramsObject = {
				isOnHold : isOnHold,
				invoiceGroupIds : invoiceGroups
			};
			// update the due date
			me.sendAjaxRequest(me, 'invoiceController/updateInvoiceGroupOnHold', paramsObject, me.lookupReference('invoiceGroupForm'), me.lookupReference('invoiceGroupListGrid'), true, '', true);
			me.enableDisablebuttons(null);
		}
	},
	sendAjaxRequest : function(viewController, serviceUrl, paramsObject, currentForm, currentGrid, isReloadGrid, message, isHoldBtnClick) {
		var me = this;
		Ext.Ajax.setTimeout(6000000);
		Ext.Ajax.request({
			url : serviceUrl,
			timeout : 6000000,
			method : 'POST',
			params : paramsObject,
			// jsonData : formValues,
			success : function(response) {
				try {
					if (isReloadGrid) {
						viewController.reloadGrid(currentGrid, currentForm);
						me.getStore('invoiceOfficeComboList').insert(0, {
							'officeId' : null,
							'processCenterName' : '* - ALL OFFICES'
						});
						me.lookupReference('cmbInvoiceOffice').setValue(Helper.getLoginData().officeId);
					}
					if (message != '' && message != null) {
						Helper.showMessage('Information', message, null, Ext.MessageBox.INFO);
					}
					if (isHoldBtnClick) {
						if (viewController.lookupReference('holdFromGLBtn').getText() == "Hold from GL")
							viewController.lookupReference('holdFromGLBtn').setText('Release Hold');
						if (viewController.lookupReference('holdFromGLBtn').getText() == "Release Hold")
							viewController.lookupReference('holdFromGLBtn').setText('Hold from GL');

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
					// Ext.Msg.alert('Whoops', 'Something wrong happened!');
				}
			}
		});
	},
	onNotesBtnClick : function(btn) {
		var me = this;
		var invoicingNoteWindow = Ext.create('CapsPay.view.common.note.NoteWindow');
		var invoicingNoteController = invoicingNoteWindow.getController();

		var parentKey = me.lookupReference('invoiceGroupListGrid').getSelection()[0].get('invoiceGroupId');
		var parentTable = 'INVG';

		invoicingNoteController.lookupReference('txtParentKey').setValue(parentKey);
		invoicingNoteController.lookupReference('txtParentTable').setValue(parentTable);

		invoicingNoteController.lookupReference('isShowOnInvoiceColumn').hide();
		invoicingNoteController.lookupReference('isShowOnInvoiceCb').hide();

		var noteStore = invoicingNoteController.getStore('noteWindowList');
		noteStore.getProxy().setExtraParams({
			'parentKey' : parentKey,
			'parentTable' : parentTable
		});
		noteStore.load();

		// pass parent controller to pop up window
		invoicingNoteController.parentViewController = me;
	},

	onRegenerateReportBtnClick : function(btn) {
		var me = this;
		var selectedRecord = me.lookupReference('invoiceGroupListGrid').getSelectionModel().getSelection();
		for (var i = 0; i < selectedRecord.length; i++ ) {
			if (selectedRecord[i].get('invoiceGroupStatus').toUpperCase() == "RUNNING") {
				Helper.showMessage('', "Invoice Group status is Running and unable to generate reports.", btn, Ext.Msg.ALERT);
				return;
			}
		}
		var regenerateReportWindow = Ext.create('CapsPay.view.mainview.eor.invoicing.RegenerateReportWindow');
		var regenerateReportController = regenerateReportWindow.getController();
		regenerateReportController.lookupReference('reportGroupCmb').setValue(selectedRecord[0].get('reportGroupId'));

		regenerateReportController.parentViewController = me;
		// write code here to regenerate report
		// this.processInvoiceGrp(btn);

	},
	processInvoiceGrp : function(btn) {
		var selectedInvoiceGrp = this.lookupReference('invoiceGroupListGrid').getSelectionModel().getSelection();
		if (selectedInvoiceGrp.length > 0) {
			Helper.showMessage('', "Invoice Group" + selectedInvoiceGrp[0].data.idInvoiceGroup + " has been submitted for processing. When the status has updated to " + "'Processed' the report can be viewed from Display Report.", btn, Ext.Msg.INFO);
		}
	},
	onDisplayReportBtnClick : function(btn) {
		// write code here to display report
		var me = this;
		var selectedRecord = me.lookupReference('invoiceGroupListGrid').getSelectionModel().getSelection()[0].data;
		var paramsObject = {
			invoiceGroupId : selectedRecord.invoiceGroupId
		};

		me.sendAjaxRequestForReportAuditId('submitReportController/getReportAuditIdByFuzzyName', paramsObject);
	},
	sendAjaxRequestForReportAuditId : function(serviceUrl, paramsObject) {
		var me = this;
		Ext.Ajax.setTimeout(6000000);
		Ext.Ajax.request({
			url : serviceUrl,
			timeout : 6000000, // 120 seconds
			method : 'GET',
			params : paramsObject,
			// jsonData : formValues,
			success : function(response) {
				try {
					var result = response.responseText;
					if (result) {
						var param = {
							auditReportId : result,
							userId : Helper.getLoginUserId()
						};
						me.sendAjaxRequestforDisplayReport('gtnController/displayReport', param);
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
					// Ext.Msg.alert('Whoops', 'Something wrong happened!');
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
			console.log(err);
		}
	},

	sendAjaxRequestforDisplayReport : function(serviceUrl, paramsObject) {
		var me = this;
		window.open(serviceUrl + "?auditReportId=" + paramsObject.auditReportId + "&userId=" + paramsObject.userId, "_blank");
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

	/*
	 * onFinalizeBtnClick : function(btn) { // write code here to finalize var selectedInvoiceGrp = this.lookupReference( 'invoiceGroupListGrid').getSelectionModel() .getSelection(); if (selectedInvoiceGrp.length > 0) { var invoiceGrpId = selectedInvoiceGrp[0].data.idInvoiceGroup;
	 * this.showConfirmation( 'Are you sure you want to finalize Invoice Group ' + invoiceGrpId + '?', 'Confirm?', this.finalizeInvoiceGrp(invoiceGrpId)); } },
	 */
	/*
	 * finalizeInvoiceGrp : function(invoiceGrpId) { Helper .showMessage( '', "Invoice Group" + invoiceGrpId + " has been submitted for finalization." + " When the process is completed" + " the Invoice Group will appear in Invoicing.", btn, Ext.Msg.INFO); },
	 */
	onInvoiceSearchBtnClick : function(btn) {
		// Add search button click code
		this.fetchInvoiceList();
	},

	onShowErrorWarningsBtnClick : function(btn) {
		var me = this;
		var selectedRecord = me.lookupReference('invoiceGroupListGrid').getSelectionModel().getSelection()[0].data;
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

		// Add code here for showing the error and warnings
		// Get the error store and pass that into error window
		/*
		 * var errorStore = Helper.getStoreObject( 'invoiceController/getInvoiceErrors', 'CapsPay.model.eor.GtnMessage', null, true); Ext.create( 'CapsPay.view.mainview.eor.errorwin.ErrorWin', { dynamicStore : errorStore });
		 */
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
	onEnterClick : function(button, e, options) {
		var me = this;
		if (e.getKey() == e.ENTER) {
			me.fetchInvoiceList();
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
		me.fetchInvoiceList();
	},

	fetchInvoiceList : function() {
		var me = this;
		me.enableDisablebuttons(null);
		var currentForm = me.lookupReference('panelInvoiceSearch').getValues();
		var eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0].getValue();
		var clienHeaderId = Ext.ComponentQuery.query('#headerClientComboItemId')[0].getValue();
		var projectHeaderId = Ext.ComponentQuery.query('#headerProjectComboItemId')[0].getValue();
		var invoiceListStore = me.getStore('invoiceList');

		if (eorId > 0 && ((clienHeaderId != null && clienHeaderId > 0) || currentForm.isFromAllClients) && ((projectHeaderId != null && projectHeaderId > 0) || currentForm.isFromAllProjects)) {
			// invoiceListStore.getProxy().jsonData = true;
			invoiceListStore.getProxy().setExtraParams({
				'eorId' : eorId,
				'invoiceGroupId' : currentForm.invoiceGroupId > 0 ? currentForm.invoiceGroupId : null,
				'invoiceNumber' : currentForm.invoiceNumber,
				'batchId' : currentForm.batchId > 0 ? currentForm.batchId : null,
				'officeId' : currentForm.officeId == 0 ? null : currentForm.officeId,// need to add static data - all offices
				'clientId' : currentForm.isFromAllClients ? null : clienHeaderId,
				'projectId' : currentForm.isFromAllProjects ? null : projectHeaderId,
				'batchType' : currentForm.batchType ? currentForm.batchType : null,
				'status' : currentForm.status ? currentForm.status : null,
				'showActive' : currentForm.showActive,
				'loginUserId' : currentForm.isFromAllUsers == null || currentForm.isFromAllUsers == 0 ? Helper.getLoginUserId() : null,
				'searchStartDate' : currentForm.fromPayDate,
				'searchEndDate' : currentForm.toPayDate
			});
			invoiceListStore.load();
		} else {
			invoiceListStore.removeAll();
		}
	}
});
