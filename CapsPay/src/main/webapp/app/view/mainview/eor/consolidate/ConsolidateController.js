/**
 * Main -> EOR - consolidate detail viewcontroller.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.eor.consolidate.ConsolidateController', {
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on respective button click
	 */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	alias : 'controller.main-eor-consolidate-viewctrl',
	requires : ['CapsPay.view.common.note.NoteWindow', 'CapsPay.model.eor.Consolidate'],

	checkPreviledgeBeforeViewRender : function() {
		// Write code here to enable /hide any button based upon priviledge
		var me = this;
		if (!Permission.isUserAuthorized("Consolidate",null)) {
			me.lookupReference('btnGenerateInvoice').hide();
		}
	},
	
	populateDefaultValuesAfterViewRender : function() {
		// Write code here to populate default values in view
		// after view render
		var me = this;
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		var clientBillingPoolComboStore = me.getStore('consolidateBillingPoolComboList');
		var clientParentComboStore = me.getStore('consolidateClientParentComboList');
		me.lookupReference('notes').disable();
		var invoiceOfficeStore = me.getViewModel().getStore('consolidateOfficeComboList');
		invoiceOfficeStore.load(function(records, operation, success) {
			if (success && records.length > 0) {
				me.lookupReference('cmbInvoiceOffice').setValue(1);
			}
		});
		// populate client billing pool combo list
		clientBillingPoolComboStore.getProxy().setExtraParams({
			'eorId' : eorCmb.getValue()
		});
		clientBillingPoolComboStore.load();

		// populate cost group combo list
		clientParentComboStore.getProxy().setExtraParams({
			'eorId' : eorCmb.getValue()
		});
		clientParentComboStore.load();
	},
	onConsolidateAllClientsSelect : function(field, newValue, oldValue, eOpts) {
		var me = this;
		if (newValue) {
			me.lookupReference('cbAllProjects').setValue(true);
		}
		me.fetchConsolidateList();
	},
	onConsolidateAllProjectsSelect : function(field, newValue, oldValue, eOpts) {

		var me = this;
		// write code here on all Projects check box select
		me.fetchConsolidateList();
	},
	onConsolidateOfficeSelect : function(combo, record, eOpts) {
		// write code here on office selection
		this.fetchConsolidateList();
	},
	onConsolidateAllUsersSelect : function(field, newValue, oldValue, eOpts) {
		// write code here on all user check box select
		this.fetchConsolidateList();
	},
	onConsolidateBatchesSelection : function(selModel, selected, eOpts) {
		var me = this;
		me.lookupReference('invoiceDate').setValue(new Date());
		// to enable buttons on record selection
		me.enableDisablebuttons(selected);
	},
	enableDisablebuttons : function(selected) {
		var me = this;
		if (selected != null) {
			me.lookupReference('btnGenerateInvoice').enable();
			me.lookupReference('clearBtn').enable();
			me.lookupReference('notes').enable();
			me.lookupReference('refreshBtn').enable();

		} else {
			me.lookupReference('btnGenerateInvoice').disable();
			me.lookupReference('clearBtn').disable();
			me.lookupReference('notes').disable();
			me.lookupReference('refreshBtn').disable();
		}
	},

	onConsolidateBillingPoolSelect : function(combo, record, eOpts) {
		this.fetchConsolidateList();
		// write code here on BillingPool select
	},
	onConsolidateClientParentSelect : function(combo, record, eOpts) {
		this.fetchConsolidateList();
		// write code here on ClientParent select
	},
	onNotesBtnClick : function(btn) {
		var me = this;
		var consolidateNoteWindow = Ext.create('CapsPay.view.common.note.NoteWindow');
		var consolidateNoteController = consolidateNoteWindow.getController();

		var parentKey = this.lookupReference('consolidateListGrid').getSelection()[0].get('batchId');
		var parentTable = 'BAT';

		consolidateNoteController.lookupReference('txtParentKey').setValue(parentKey);
		consolidateNoteController.lookupReference('txtParentTable').setValue(parentTable);

		consolidateNoteController.lookupReference('isShowOnInvoiceColumn').hide();
		consolidateNoteController.lookupReference('isShowOnInvoiceCb').hide();

		var noteStore = consolidateNoteController.getStore('noteWindowList');
		noteStore.getProxy().setExtraParams({
			'parentKey' : parentKey,
			'parentTable' : parentTable
		});
		noteStore.load();
		// pass parent controller to pop up window
		consolidateNoteController.parentViewController = me;
	},
	onConsolidateSearchBtnClick : function(btn) {
		var me = this;
		me.fetchConsolidateList();
	},

	onRefreshBtnClick : function(btn) {
		var me = this;
		me.lookupReference('clientBillingPoolCmb').clearValue();
		me.lookupReference('clientParentCmb').clearValue();
		me.lookupReference('toDate').reset();
		me.lookupReference('fromDate').reset();
		me.lookupReference('consolidateForm').reset();
		me.getStore('consolidateBatchList').removeAll();
		me.getStore('consolidateBatchList').currentPage = 1;
		me.fetchConsolidateList();
		me.lookupReference('btnGenerateInvoice').disable();
		me.lookupReference('notes').disable();
	},

	onGenerateInvoiceBtnClick : function(btn) {
		var me = this;

		var numOfBatches = me.lookupReference('consolidateListGrid').getSelection().length;
		var uniqueDates = [];
		var batchIds = [];
		if (numOfBatches > 0 && numOfBatches <= 50) {
			var firstRecord = me.lookupReference('consolidateListGrid').getSelection()[0];
			if (Array.from(new Set(me.lookupReference('consolidateListGrid').getSelection().map(function (data) {return data.get('isPaySheetPerTimecard')}))).length > 1) {
				Helper.showMessage('Error', "All batches must have the same check per timecard", null, Ext.MessageBox.ERROR);
				return;
			}
			for (var i = 1; i < numOfBatches; i++ ) {
				if (me.lookupReference('consolidateListGrid').getSelection()[i].get('officeName') != firstRecord.get('officeName') || me.lookupReference('consolidateListGrid').getSelection()[i].get('clientParentId') != firstRecord.get('clientParentId')
						|| me.lookupReference('consolidateListGrid').getSelection()[i].get('billingPoolName') != firstRecord.get('billingPoolName')) {
					Helper.showMessage('Error', "All the batches selected must be from the same Processing Office, Parent Client and Billing Pool", null, Ext.MessageBox.ERROR);
					return;
				}
				
				if(me.lookupReference('consolidateListGrid').getSelection()[i].get('reportGroupId') != firstRecord.get('reportGroupId')){
					Helper.showMessage('Error', "All batches must have the same report group", null, Ext.MessageBox.ERROR);
					return;
				}

				if(me.lookupReference('consolidateListGrid').getSelection()[i].get('projectType') != firstRecord.get('projectType')){
					Helper.showMessage('Error', "All batches must have the same Project Type", null, Ext.MessageBox.ERROR);
					return;
				}
			}
			var selection = me.lookupReference('consolidateListGrid').getSelection();
			var nonNullDateCount = 0;
			var commonDate = null;
			for (var i = 0; i < selection.length; i++) {
				var record = selection[i];
				var dateKey = me.normalizeDate(record.get('batchCheckPrintDate'));
				if (dateKey != "" && uniqueDates.indexOf(dateKey) === -1) {
					uniqueDates.push(dateKey);
				}
				batchIds.push(record.get('batchId'));
				if (dateKey != "" && commonDate != dateKey) {
					nonNullDateCount++;
					commonDate = dateKey;
				}
			}
			if (uniqueDates.length > 1) {
				var dateData = [];
				for (var i = 0; i < uniqueDates.length; i++) {
					dateData.push({ date: uniqueDates[i] });
				}

				var dateStore = Ext.create('Ext.data.Store', {
					fields: ['date'],
					data: dateData
				});
				var dateWindow = Ext.create('Ext.window.Window', {
					title: 'Multiple Check Print Dates detected. Please select one Check Print Date.',
					modal: true,
					layout: 'vbox',
					padding: 10,
					width: 475,
					height: 200,
					layout: {
						type: 'vbox',
						align: 'center', // ✅ center items horizontally
						pack: 'center'   // ✅ center items vertically
					},
					bodyPadding: 20,
					items: [
						{
							xtype: 'combobox',
							fieldLabel: 'Check Print Date',
							store: dateStore,
							displayField: 'date',
							valueField: 'date',
							queryMode: 'local',
							editable: false,
							name: 'checkPrintDate',
							itemId: 'dateCombo',
							margin: '10 10 10 10',
							width: 260
						},
						{
							xtype: 'button',
							text: 'Submit',
							margin: '10 10 10 10',
							width: 100,
							handler: function () {
								var combo = dateWindow.down('#dateCombo');
								var selectedDate = combo.getValue();

								if (!selectedDate) {
									Ext.Msg.alert('Warning', 'Please select a date.');
									return;
								}
								var paramsObject = {
									checkPrintDate : selectedDate,
									batchIds : batchIds
								};
								// Perform Ajax POST to your API
								Ext.Ajax.request({
									url: 'consolidateController/updateCheckPrintDates', // <-- Update to your backend
									method: 'POST',
									timeout : 360000,
									jsonData: {
										checkPrintDate: selectedDate,
										batchIds: batchIds
									},
									success: function (response) {
										if (me.lookupReference('consolidateForm').isValid()) {
											Helper.showMessage("Success", "Pre-invoice run submitted - check Pre-Invoice screen.", btn, Ext.MessageBox.ALERT);
											btn.disable();
											me.lookupReference('consolidateBottomToolbar').disable();
											me.generateInvoiceForSelectedBatches();
										}
										dateWindow.close();
									},
									failure: function (response) {
										Ext.Msg.alert('Error', 'Failed to update date.');
									}
								});
							}
						}
					]
				});
				dateWindow.show();
			} else if(nonNullDateCount == 1 && batchIds.length > 1) {
				Ext.Ajax.request({
					url: 'consolidateController/updateCheckPrintDates',
					method: 'POST',
					timeout : 360000,
					jsonData: {
						checkPrintDate: commonDate,
						batchIds: batchIds
					},
					success: function (response) {
						if (me.lookupReference('consolidateForm').isValid()) {
							Helper.showMessage("Success", "Pre-invoice run submitted - check Pre-Invoice screen.", btn, Ext.MessageBox.ALERT);
							btn.disable();
							me.lookupReference('consolidateBottomToolbar').disable();
							me.generateInvoiceForSelectedBatches();
						}
					},
					failure: function (response) {
						Ext.Msg.alert('Error', 'Failed to update date.');
					}
				});
			} else {
				if (me.lookupReference('consolidateForm').isValid()) {
					Helper.showMessage("Success", "Pre-invoice run submitted - check Pre-Invoice screen.", btn, Ext.MessageBox.ALERT);
					btn.disable();
					me.lookupReference('consolidateBottomToolbar').disable();
					me.generateInvoiceForSelectedBatches();
				}
			}

		} else if (numOfBatches > 50) {
			Helper.showMessage('Error', "You cannot select more than 50 batches for an invoice", null, Ext.MessageBox.ERROR);
			return;
		}
	},

	normalizeDate : function(dateStr) {
		var date = Ext.Date.parse(dateStr, 'Y-m-d');
		return Ext.Date.format(date, 'Y-m-d');
	},

	generateInvoiceForSelectedBatches : function(btn) {
		var me = this;
		var batches = me.lookupReference('consolidateListGrid');
		var isOneInvoicePerBatch = me.lookupReference('cbOneInvoicePerBatch').getValue() ? 1 : 0;
		var invoiceDate = Ext.util.Format.date(new Date(me.lookupReference('invoiceDate').getValue()), Helper.getDefaultDateFormat());
		var json = [];
		var selectedId = "";

		for (var i = 0; i < batches.getSelection().length; i++ ) {
			if (batches.getSelection()[i].get('batchId')) {
				if (selectedId.length > 0)
					selectedId += ',';
				selectedId += batches.getSelection()[i].get('batchId');
				json[i] = batches.getSelection()[i].get('batchId');
			}
		}
		var selectedRecords = batches.getSelection();
		for (var i = 0; i < selectedRecords.length; i++ ) {
			batches.getStore().remove(selectedRecords[i]);
		}
		if (selectedId != null && selectedId != "") {
			var paramsObject = {
				batchIds : selectedId,
				invoiceDate : invoiceDate,
				isOneInvoicePerBatch : isOneInvoicePerBatch,
				updateUser : Helper.getLoginUserId()
			};
			me.performConsolidateGtnProcess(me, paramsObject, me.lookupReference('consolidateForm'), me.lookupReference('consolidateListGrid'));
		}
	},

	performConsolidateGtnProcess : function(viewController, paramsObject, currentForm, currentGrid) {
		var me = this;
		Ext.Ajax.setTimeout(6000000);
		Ext.Ajax.request({
			url : 'gtnController/performConsolidateGtnProcess',
			timeout : 6000000, // 120 seconds
			method : 'POST',
			params : paramsObject,
			success : function(response) {
				try {
					var result = Ext.decode(response.responseText);
					if (me.lookupReference('consolidateListGrid')) {
						me.reloadGrid(me.lookupReference('consolidateListGrid'), me.lookupReference('consolidateForm'));
					}
					Helper.showMessage('Info', "Batch(es) " + result.batchList + " are now Invoice Group " + result.invoiceGroupId, null, Ext.MessageBox.ALERT);
				} catch (ex) {
					// Hide the progress bar upon success of operation
					Ext.MessageBox.hide();
					Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
				}
			},
			failure : function(response) {
				if (response.responseText) {
					if (me.lookupReference('consolidateListGrid')) {
						me.reloadGrid(me.lookupReference('consolidateListGrid'), me.lookupReference('consolidateForm'));
					}
					Ext.Msg.alert('Error', response.responseText);
				} else {
					//Ext.Msg.alert('Whoops', 'Something wrong happened!');
				}
			}
		});
	},

	renderBatchStatus : function(value, metaData, record, rowIndex, colIndex, store, view) {
		// renderer for batch status
		var notes = "";
		var status = "";
		if (value != null && value != undefined && Helper.isOpen(value)) {
			var note = record.get('note');
			if (note != null && note != undefined && note.length > 0) {
				notes = " *";
			}
		}
		return (status + notes);
	},

	fetchConsolidateList : function() {
		var me = this;
		var currentForm = me.lookupReference('panelConsolidateSearch').getValues();
		var eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0].getValue();
		var clienHeaderId = Ext.ComponentQuery.query('#headerClientComboItemId')[0].getValue();
		var projectHeaderId = Ext.ComponentQuery.query('#headerProjectComboItemId')[0].getValue();
		var consolidateBatchStore = me.getStore('consolidateBatchList');

		if (eorId > 0 && ((clienHeaderId != null && clienHeaderId > 0) || currentForm.isFromAllClients) && ((projectHeaderId != null && projectHeaderId > 0) || currentForm.isFromAllProjects)) {

			consolidateBatchStore.getProxy().setExtraParams({
				'eorId' : eorId,
				'officeId' : currentForm.officeId == 0 ? null : currentForm.officeId,// need to add static data - all offices
				'clientId' : currentForm.isFromAllClients ? null : clienHeaderId,
				'projectId' : currentForm.isFromAllProjects ? null : projectHeaderId,
				'clientParentId' : currentForm.clientId ? currentForm.clientId : null,
				'billingPoolId' : currentForm.clientBillingPoolId ? currentForm.clientBillingPoolId : null,
				'userId' : currentForm.isFromAllUsers == null || currentForm.isFromAllUsers == 0 ? Helper.getLoginUserId() : null,
				'batchDueDateFrom' : currentForm.fromDate,
				'batchDueDateTo' : currentForm.toDate
			});
			consolidateBatchStore.load();
		} else {
			consolidateBatchStore.removeAll();
		}
	}
});
