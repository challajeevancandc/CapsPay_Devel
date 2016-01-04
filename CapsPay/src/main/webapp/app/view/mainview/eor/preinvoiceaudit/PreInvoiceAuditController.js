/**
 * Main -> EOR - PreInvoice/audit detail viewcontroller.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.eor.preinvoiceaudit.PreInvoiceAuditController',
				{
					extend : 'Ext.app.ViewController',
					/*
					 * this mixin provides the save/delete/update/clear/refresh
					 * functionality on respective button click
					 */
					mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
					alias : 'controller.main-eor-preinvoiceaudit-viewctrl',
					requires : [
							'CapsPay.view.mainview.batch.timecards.NoteWin',
							'CapsPay.view.mainview.eor.errorwin.ErrorWin',
							'CapsPay.model.eor.GtnMessage' ],

					checkPreviledgeBeforeViewRender : function() {
						// Write code here to enable /hide any button based upon
						// priviledge
					},
					populateDefaultValuesAfterViewRender : function() {
						// Write code here to populate default values in view after view render
						var me = this;
						var preInvoiceOfficeStore = me.getStore('preInvoiceOfficeComboList');
						preInvoiceOfficeStore.load(function(records, operation, success) {
							if (success && records.length > 0) {
								me.getStore('preInvoiceOfficeComboList').insert(0,{'officeId' : 0, 'processCenterName' : '* - ALL OFFICES'});
								// set Default value for office combo
								me.lookupReference('cmbPreInvoiceOffice').setValue(me.getStore('preInvoiceOfficeComboList').first().data.officeId);
								
							}
						});
					},
					onPreInvoiceGroupSelection : function(selModel, selected, eOpts) {
						if (selected.length > 0) {
							this.lookupReference('btnShowErrorWarnings').enable();
						} else {
							this.lookupReference('btnShowErrorWarnings').disable();
						}
					},
					onPreInvoiceOfficeSelect : function(combo, record, eOpts) {
						// write code here on office selection
						this.fetchPreInvoiceGroupList();
					},
					onPreInvoiceAllUsersSelect : function(field, newValue, oldValue, eOpts) {
						// write code here on all user check box select
						this.fetchPreInvoiceGroupList();
					},
					onPreInvoiceAllClientsSelect : function(field, newValue, oldValue, eOpts) {
						// write code here on all client check box select
						if (newValue) {
							this.lookupReference('cbPreInvoiceAllProjects').setValue(true);
						} else {
							this.lookupReference('cbPreInvoiceAllProjects').setValue(false);
						}
					},
					onPreInvoiceAllProjectsSelect : function(field, newValue, oldValue, eOpts) {
						// write code here on all Projects check box select
						this.fetchPreInvoiceGroupList();
					},
					onNotesBtnClick : function(btn) {
						// Open Notes window
						Ext.create('CapsPay.view.mainview.batch.timecards.NoteWin');
					},
					onUpdateDueDateBtnClick : function(btn) {
						// write code here to update the due date
					},
					onUnConsolidateBtnClick : function(btn) {
						// write code here to unconsolidate
						this.showConfirmation('Are you sure you want to unconsolidate this row?', 'Confirm', this.unconsolidateInvoiceGrp);
					},
					unconsolidateInvoiceGrp : function(btn) {
						if (btn === 'yes') {
							// Showing the progress bar
							Helper.showProgressWin('Updating, please wait...', 'Updating...');

							// Hide the progress bar upon success of operation
							Ext.MessageBox.hide();
						} else {
							return;
						}
					},
					onReRunInvoiceBtnClick : function(btn) {
						// write code here to rerun invoice
						this.processInvoiceGrp(btn);
					},
					onRegenerateReportBtnClick : function(btn) {
						// write code here to regenerate report
						this.processInvoiceGrp(btn);
					},
					processInvoiceGrp : function(btn) {
						var selectedInvoiceGrp = this.lookupReference('preInvoiceAuditListGrid').getSelectionModel().getSelection();
						if (selectedInvoiceGrp.length > 0) {
							Helper.showMessage('', "Invoice Group" + selectedInvoiceGrp[0].data.invoiceGroupId + " has been submitted for processing. When the status has updated to 'Processed' the report can be viewed from Display Report.", btn, Ext.Msg.INFO);
						}
					},
					onDisplayReportBtnClick : function(btn) {
						// write code here to display report
					},
					onFinalizeBtnClick : function(btn) {
						// write code here to finalize
						var selectedInvoiceGrp = this.lookupReference('preInvoiceAuditListGrid').getSelectionModel().getSelection();
						if (selectedInvoiceGrp.length > 0) {
							var invoiceGroupId = selectedInvoiceGrp[0].data.invoiceGroupId;
							this.showConfirmation('Are you sure you want to finalize Invoice Group ' + invoiceGroupId + '?', 'Confirm', this.finalizeInvoiceGrp(invoiceGroupId));
						}
					},
					finalizeInvoiceGrp : function(invoiceGroupId) {
						Helper.showMessage('', "Invoice Group" + invoiceGroupId + " has been submitted for finalization. When the process is completed the Invoice Group will appear in Invoicing.", btn, Ext.Msg.INFO);
					},
					onPreInvoiceSearchBtnClick : function(btn) {
						this.fetchPreInvoiceGroupList();
					},
					onShowErrorWarningsBtnClick : function(btn) {
						// Add code here for showing the error and warnings
						// Get the error store and pass that into error window
						var errorStore = Helper.getStoreObject('PreInvoiceAuditController/getPreInvoiceErrors', 'CapsPay.model.eor.GtnMessage', null, true);
						Ext.create(
								'CapsPay.view.mainview.eor.errorwin.ErrorWin',
								{
									dynamicStore : errorStore
								});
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
					renderRowColor : function(record, rowIndex, rowParams, store) {
						if (record.get('isAdjustment') === '1')
							return 'bw-grid-adjustment';
						else
							return 'bw-grid-open';
					},
					fetchPreInvoiceGroupList : function() {
						var me = this;
						var currentForm = me.lookupReference('panelPreInvoiceSearch').getValues();
						var eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0].getValue();
						var clientId = Ext.ComponentQuery.query('#headerClientComboItemId')[0].getValue();
						var projectId = Ext.ComponentQuery.query('#headerProjectComboItemId')[0].getValue();
						var batchId = Ext.ComponentQuery.query('#headerProjectComboItemId')[0].getValue();
						
						if (eorId > 0 && ((clientId != null && clientId > 0) || currentForm.isFromAllClients) && ((projectId != null && projectId > 0) || currentForm.isFromAllProjects)) {
							var preInvoiceGroupListStore = me.getStore('preInvoiceGroupList');
							preInvoiceGroupListStore.getProxy().jsonData = true;
							preInvoiceGroupListStore.getProxy().setExtraParams(
									{
										'eorId' : eorId,
										'invoiceGroupId' : currentForm.invoiceGroupId > 0 ? currentForm.invoiceGroupId : null,
										'invoiceNumber' : currentForm.invoiceNumber,
										'batchId' : batchId > 0 ? batchId : null,
										'officeId' : currentForm.officeId == 0 ? null : currentForm.officeId, 
 										'clientId' : currentForm.isFromAllClients ? null : clientId,
										'projectId' : currentForm.isFromAllProjects ? null :projectId,
										'loginUserId' : currentForm.isFromAllUsers == null || currentForm.isFromAllUsers == 0 ? Helper.getLoginUserId() : null,
										'searchStartDate' : currentForm.fromPayDate ,
										'searchEndDate' : currentForm.toPayDate
									});
							preInvoiceGroupListStore.load();
						} 
					}
				});
