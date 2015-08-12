/**
 * Main -> EOR - PreInvoice/audit detail viewcontroller.
 * 
 * @author kshahu
 */

Ext
		.define(
				'CapsPay.view.mainview.eor.preinvoiceaudit.PreInvoiceAuditController',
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
						// Write code here to populate default values in view
						// after view render
						var me = this;
						var preInvoiceOfficeStore = this.getViewModel()
								.getStore('preInvoiceOfficeComboList');
						preInvoiceOfficeStore.load(function(records, operation,
								success) {
							if (success && records.length > 0) {
								// set Default value for office combo
								me.lookupReference('cmbPreInvoiceOffice')
										.setValue(records[0].data.id);
							}
						});
					},
					onPreInvoiceGroupSelection : function(selModel, selected,
							eOpts) {
						if (selected.length > 0) {
							this.lookupReference('btnShowErrorWarnings')
									.enable();
						} else {
							this.lookupReference('btnShowErrorWarnings')
									.disable();
						}
					},
					onPreInvoiceOfficeSelect : function(combo, record, eOpts) {
						// write code here on office selection
						this.fetchPreInvoiceGroupList();
					},
					onPreInvoiceAllUsersSelect : function(field, newValue,
							oldValue, eOpts) {
						// write code here on all user check box select
					},
					onPreInvoiceAllClientsSelect : function(field, newValue,
							oldValue, eOpts) {
						// write code here on all client check box select
					},
					onPreInvoiceAllProjectsSelect : function(field, newValue,
							oldValue, eOpts) {
						// write code here on all Projects check box select
					},
					onNotesBtnClick : function(btn) {
						// Open Notes window
						Ext
								.create('CapsPay.view.mainview.batch.timecards.NoteWin');
					},
					onUpdateDueDateBtnClick : function(btn) {
						// write code here to update the due date
					},
					onUnConsolidateBtnClick : function(btn) {
						// write code here to unconsolidate
						this
								.showConfirmation(
										'Are you sure you want to unconsolidate this row?',
										'Confirm?',
										this.unconsolidateInvoiceGrp);
					},
					unconsolidateInvoiceGrp : function(btn) {
						if (btn === 'yes') {
							// Showing the progress bar
							Helper.showProgressWin('Updating, please wait...',
									'Updating...');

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
						var selectedInvoiceGrp = this.lookupReference(
								'preInvoiceAuditListGrid').getSelectionModel()
								.getSelection();
						if (selectedInvoiceGrp.length > 0) {
							Helper
									.showMsg(
											'',
											"Invoice Group"
													+ selectedInvoiceGrp[0].data.idInvoiceGroup
													+ " has been submitted for processing. When the status has updated to 'Processed' the report can be viewed from Display Report.",
											btn, Ext.Msg.INFO);
						}
					},
					onDisplayReportBtnClick : function(btn) {
						// write code here to display report
					},
					onFinalizeBtnClick : function(btn) {
						// write code here to finalize
						var selectedInvoiceGrp = this.lookupReference(
								'preInvoiceAuditListGrid').getSelectionModel()
								.getSelection();
						if (selectedInvoiceGrp.length > 0) {
							var invoiceGrpId = selectedInvoiceGrp[0].data.idInvoiceGroup;
							this.showConfirmation(
									'Are you sure you want to finalize Invoice Group '
											+ invoiceGrpId + '?', 'Confirm?',
									this.finalizeInvoiceGrp(invoiceGrpId));
						}
					},
					finalizeInvoiceGrp : function(invoiceGrpId) {
						Helper
								.showMsg(
										'',
										"Invoice Group"
												+ invoiceGrpId
												+ " has been submitted for finalization. When the process is completed the Invoice Group will appear in Invoicing.",
										btn, Ext.Msg.INFO);
					},
					onPreInvoiceClearFilterBtnClick : function(btn) {
						// Add clear filter button click code
						Helper.removeFilters(this
								.lookupReference('preInvoiceAuditListGrid'));
					},
					onPreInvoiceSearchBtnClick : function(btn) {
						// Add search button click code
					},
					onShowErrorWarningsBtnClick : function(btn) {
						// Add code here for showing the error and warnings
						// Get the error store and pass that into error window
						var errorStore = Helper
								.getStoreObject(
										'PreInvoiceAuditController/getPreInvoiceErrors',
										'CapsPay.model.eor.GtnMessage', null,
										true);
						Ext.create(
								'CapsPay.view.mainview.eor.errorwin.ErrorWin',
								{
									dynamicStore : errorStore
								});
					},
					renderInvoiceGroupStatus : function(value, metaData,
							record, rowIndex, colIndex, store, view) {
						// renderer for batch status
						var notes = "";
						var status = value;
						if (value != null && value != undefined
								&& (value == 'Open')) {
							var note = record.get('notes');
							if (note != null && note != undefined
									&& note.length > 0) {
								notes = " *";
							}
						}
						return (status + notes);
					},
					renderRowColor : function(record, rowIndex, rowParams,
							store) {
						if (record.get('adjustment') === '1')
							return 'bw-grid-adjustment';
						else
							return 'bw-grid-open';
					},
					fetchPreInvoiceGroupList : function() {
						var me = this;
						var idEor = Ext.ComponentQuery
								.query('#cmbHeaderEorListId')[0].getValue();
						var idOffice = me
								.lookupReference('cmbPreInvoiceOffice')
								.getValue();
						var idClient = Ext.ComponentQuery
								.query('#cmbHeaderClientListId')[0].getValue();
						var isAllClients = me.lookupReference(
								'cbPreInvoiceAllClients').getValue();
						var idProject = Ext.ComponentQuery
								.query('#cmbHeaderProjectListId')[0].getValue();
						var isAllProjects = me.lookupReference(
								'cbPreInvoiceAllProjects').getValue();
						if (idEor > 0 && idOffice > 0
								&& (idClient > 0 || isAllClients)
								&& (idProject > 0 || isAllProjects)) {
							var fieldValues = me.lookupReference(
									'panelPreInvoiceSearch').getValues();
							var preInvoiceGroupListStore = me.getViewModel()
									.getStore('preInvoiceGroupList');
							preInvoiceGroupListStore.getProxy().setExtraParams(
									{
										request : fieldValues
									});
							preInvoiceGroupListStore.load();
						}
					}
				});
