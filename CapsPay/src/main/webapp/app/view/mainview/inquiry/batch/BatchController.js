/**
 * view controller of Batch view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.inquiry.batch.BatchController', {
	extend : 'Ext.app.ViewController',
	/* this mixin provides the save/delete/update/clear/refresh functionality on respective button click */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	alias : 'controller.inquiry-batch-viewctrl',
	/*
	 * requires : [ 'CapsPay.view.mainview.batch.timecards.NoteWin', 'CapsPay.view.mainview.eor.errorwin.ErrorWin', 'CapsPay.model.eor.GtnMessage' ],
	 */

	checkPreviledgeBeforeViewRender : function() {
		// Write code here to enable /hide any button based upon priviledge
	},
	onBatchInquiryViewRender : function() {
		// Write code here to populate default values in view after view render
		var me = this;
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		me.getClientList(eorCmb.getValue(), "", 0);
		// load office list
		var batchInquiryOfficeStore = me.getStore('OfficeComboList');
		batchInquiryOfficeStore.load(function(records, operation, success) {
			if (success && records.length > 0) {
				me.getStore('OfficeComboList').insert(0, {
					'officeId' : 0,
					'processCenterName' : '* - ALL OFFICES'
				});
				// set Default value for office combo
				me.lookupReference('batchInquiryOfficeCombo').setValue(0);
			}
		});
	},

	onClientEnter : function(field, e) {
		var me = this;
		if (e.getKey() == e.ENTER) {

			Helper.setClientId(0);
			me.refreshClientList(true);
			me.lookupReference('clientCombo').setValue(0);
		}
		me.lookupReference('projectCombo').clearValue();
	},
	onEnterClick : function(button, e, options) {
		var me = this;
		if (e.getKey() == e.ENTER) {
			me.fetchBatchInquiryList(true);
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
		}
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
				}
			}

		});
	},
	openTimeCardDetail : function(view, record, item, index, e, eOpts) {
		var me = this;
		// To Open timecard Detail window
		var headerBatchCombo = Ext.ComponentQuery.query('#headerBatchComboItemId')[0];
		var eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0].getValue();
		var selectedRecord = me.lookupReference('batchGrid').getSelectionModel().getSelection()[0].data;
		var batchNumber = selectedRecord.batchId;
		headerBatchCombo.setValue(batchNumber);
		localStorage.setItem('batchId', batchNumber);
		Helper.removeDependentTabItem('isBatchHeaderDependent');
		Helper.setBatchId(batchNumber);
		var headerController = Ext.ComponentQuery.query('app-header')[0].getController();
		headerController.getBatchDetailByBatchNumber(batchNumber, eorId, 0);
	},

	onClientSelect : function(cmb, record, eOpts) {
		var me = this;
		me.lookupReference('projectCombo').clearValue();
		var projectComboStore = me.getStore('projectComboList');
		projectComboStore.getProxy().setExtraParams({
			'clientId' : me.lookupReference('clientCombo').getValue(),
			'projectId' : 0
		});
		projectComboStore.load(function(records, operation, success) {
			if (success) {
				/*
				 * if (records.length > 0) me.lookupReference('headerProjectCombo').setValue(projectComboStore.first().data.projectId);
				 */
			}
		});
	},
	onOfficeSelect : function(combo, record, eOpts) {
		// write code here on office selection
		var me = this;
		me.fetchBatchInquiryList();
	},
	onStatusSelect : function(combo, record, eOpts) {
		// write code here on office selection
		var me = this;
		me.fetchBatchInquiryList();
	},
	onProjectSelect : function(combo, record, eOpts) {
		// write code here on office selection
		var me = this;
		me.fetchBatchInquiryList();
	},
	onInvoiceChange : function(field, newVal, oldVal, eOpts) {
		var me = this;
		me.enableDateField(field, 'fromInvoiceDate', 'toInvoiceDate');
	},
	onBatchCreatedChange : function(field, newVal, oldVal, eOpts) {
		var me = this;
		me.enableDateField(field, 'fromBatchCreatedDate', 'toBatchCreatedDate');
	},
	onDueChange : function(field, newVal, oldVal, eOpts) {
		var me = this;
		me.enableDateField(field, 'fromDueDate', 'toDueDate');
	},
	enableDateField : function(field, fromRef, toRef) {
		var me = this;
		if (!field.getValue()) {
			me.lookupReference(fromRef).setValue(new Date());
			me.lookupReference(toRef).setValue(new Date());
		} else {
			me.lookupReference(fromRef).setValue('');
			me.lookupReference(toRef).setValue('');
		}
	},

	onGridRecordSelect : function() {

	},
	onClearBtnClick : function(btn) {
		var me = this;
		me.lookupReference('batchsearchForm').reset();
		me.lookupReference('clientCombo').clearValue();
		me.lookupReference('projectCombo').clearValue();
		me.lookupReference('projectCombo').getStore().removeAll();
		me.getStore('batchInquiryList').removeAll();
		me.lookupReference('batchInquiryOfficeCombo').setValue(0);
		me.lookupReference('dspTotalPayroll').setValue(0.00);
		me.lookupReference('dspTotalInvoice').setValue(0.00);
		me.lookupReference('dspTotalPaid').setValue(0.00);
		// code to reset the paging toolbar
		var pagingToolbar = Ext.ComponentQuery.query('pagingtoolbar', me.getView())[0];
		me.getStore('batchInquiryList').totalCount = me.getStore('batchInquiryList').count(); // update the totalCount property of Store
		pagingToolbar.onLoad();
		pagingToolbar.updateInfo();
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		me.getClientList(eorCmb.getValue(), "", 0);
	},
	onSearchBtnClick : function(btn) {
		var me = this;
		me.getStore('batchInquiryList').currentPage = 1;
		me.fetchBatchInquiryList();

	},
	fetchBatchInquiryList : function() {
		var me = this;
		var currentForm = me.lookupReference('batchsearchForm').getValues();
		var eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0].getValue();
		me.getStore('batchInquiryList').currentPage = 1;
		var batchInquiryListStore = me.getStore('batchInquiryList');
		if (eorId > 0) {

			batchInquiryListStore.getProxy().setExtraParams({
				'batchId' : currentForm.batchId > 0 ? currentForm.batchId : null,
				'clientId' : currentForm.clientId ? currentForm.clientId : null,
				'projectId' : currentForm.projectId ? currentForm.projectId : null,
				'batchStatus' : currentForm.batchStatus ? currentForm.batchStatus : null,
				'invoiceNumber' : currentForm.invoiceNumber > 0 ? currentForm.invoiceNumber : null,
				'officeId' : currentForm.officeId == 0 ? null : currentForm.officeId,
				'allInvoice' : currentForm.allInvoice == 0 ? null : currentForm.allInvoice,
				'allTrans' : currentForm.allTrans == 0 ? null : currentForm.allTrans,
				'allDue' : currentForm.allDue == 0 ? null : currentForm.allDue,
				'invoiceDateFrom' : currentForm.invoiceDateFrom,
				'invoiceDateTo' : currentForm.invoiceDateTo,
				'transactionDateFrom' : currentForm.transDateFrom,
				'transactionDateTo' : currentForm.transDateTo,
				'dueDateFrom' : currentForm.dueDateFrom,
				'dueDateTo' : currentForm.dueDateTo
			});
			batchInquiryListStore.load(function(records, operation, success) {
				if (success) {
					var result = Ext.decode(operation._response.responseText);
					me.lookupReference('dspTotalPayroll').setValue(Ext.util.Format.number(result.totalsData.prTotal, '00,000.00'));
					me.lookupReference('dspTotalInvoice').setValue(Ext.util.Format.number(result.totalsData.invoiceTotal, '00,000.00'));
					me.lookupReference('dspTotalPaid').setValue(Ext.util.Format.number(result.totalsData.invoiceTotal, '00,000.00'));
				}
			});
		} else {
			batchInquiryListStore.removeAll();
		}
	},
	onCSVBtnClick : function(btn) {
		var me = this;
		var currentForm = me.lookupReference('batchsearchForm').getValues();
		var eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0].getValue();
		if (eorId > 0) {
			if (me.lookupReference('batchGrid').getStore().data.length > 0) {
				var paramsObject = {
					batchId : currentForm.batchId,
					clientId : currentForm.clientId,
					projectId : currentForm.projectId,
					batchStatus : currentForm.batchStatus ? currentForm.batchStatus : '',
					invoiceNumber : currentForm.invoiceNumber,
					officeId : currentForm.officeId,
					allInvoice : currentForm.allInvoice == 0 ? null : currentForm.allInvoice,
					allTrans : currentForm.allTrans == 0 ? null : currentForm.allTrans,
					allDue : currentForm.allDue == 0 ? null : currentForm.allDue,
					invoiceDateFrom : currentForm.invoiceDateFrom == undefined ? '' : currentForm.invoiceDateFrom,
					invoiceDateTo : currentForm.invoiceDateTo == undefined ? '' : currentForm.invoiceDateTo,
					transactionDateFrom : currentForm.transDateFrom == undefined ? '' : currentForm.transDateFrom,
					transactionDateTo : currentForm.transDateTo == undefined ? '' : currentForm.transDateTo,
					dueDateFrom : currentForm.dueDateFrom == undefined ? '' : currentForm.dueDateFrom,
					dueDateTo : currentForm.dueDateTo == undefined ? '' : currentForm.dueDateTo,
					sortOrder : 'DESC',
					sortColumn : 'batchId'
				};
				me.sendAjaxRequestforBatchInquiry('batchInquiryController/getBatchInquiryListCsv', paramsObject);
			} else {
				Helper.showMessage('Error', 'There are no rows to export.', null, Ext.MessageBox.ERROR);
			}
		}
	},
	
	sendAjaxRequestforBatchInquiry : function(serviceUrl, paramsObject) {
		window.open(serviceUrl + "?batchId=" + paramsObject.batchId + "&clientId=" + paramsObject.clientId + "&projectId=" + paramsObject.projectId
				+ "&batchStatus=" + paramsObject.batchStatus + "&invoiceNumber=" + paramsObject.invoiceNumber + "&officeId=" + paramsObject.officeId 
				+ "&allInvoice=" + paramsObject.allInvoice + "&allTrans=" + paramsObject.allTrans + "&allDue=" + paramsObject.allDue + "&invoiceDateFrom=" 
				+ paramsObject.invoiceDateFrom + "&invoiceDateTo=" + paramsObject.invoiceDateTo + "&transactionDateFrom=" + paramsObject.transactionDateFrom
				 + "&transactionDateTo=" + paramsObject.transactionDateTo + "&dueDateFrom=" + paramsObject.dueDateFrom + "&dueDateTo=" + paramsObject.dueDateTo + 
				 "&startIndex=" + 0 + "&sortColumn=" + paramsObject.sortColumn + "&sortDirection=" + paramsObject.sortOrder + "&pageSize=" + 10000
				 , "_blank");
		return;
	}
});
