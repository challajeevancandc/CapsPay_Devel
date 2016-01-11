/**
 * Main -> EOR - consolidate detail viewcontroller.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.eor.consolidate.ConsolidateController',
				{
					extend : 'Ext.app.ViewController',
					/*
					 * this mixin provides the save/delete/update/clear/refresh
					 * functionality on respective button click
					 */
					mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
					alias : 'controller.main-eor-consolidate-viewctrl',
					requires : [
							'CapsPay.view.mainview.batch.timecards.NoteWin',
							'CapsPay.model.eor.Consolidate' ],

					checkPreviledgeBeforeViewRender : function() {
						// Write code here to enable /hide any button based upon
						// priviledge
					},
					populateDefaultValuesAfterViewRender : function() {
						// Write code here to populate default values in view
						// after view render
						var me = this;
						var invoiceOfficeStore = this.getViewModel().getStore(
								'consolidateOfficeComboList');
						invoiceOfficeStore.load(function(records, operation,
								success) {
							if (success && records.length > 0) {
								// set Default value for office combo
								me.lookupReference('cmbInvoiceOffice')
										.setValue(records[0].data.id);
							}
						});
					},
					onConsolidateBatchesSelection : function(selModel,
							selected, eOpts) {
						if (selected.length > 0) {
							this.lookupReference('btnGenerateInvoice').enable();
						} else {
							this.lookupReference('btnGenerateInvoice')
									.disable();
						}
					},
					onConsolidateOfficeSelect : function(combo, record, eOpts) {
						// write code here on office selection
						this.fetchConsolidateList();
					},
					onConsolidateAllUsersSelect : function(field, newValue,
							oldValue, eOpts) {
						// write code here on all user check box select
					},
					onConsolidateAllClientsSelect : function(field, newValue,
							oldValue, eOpts) {
						// write code here on all client check box select
					},
					onConsolidateAllProjectsSelect : function(field, newValue,
							oldValue, eOpts) {
						// write code here on all Projects check box select
					},
					onConsolidateBillingPoolSelect : function(combo, record,
							eOpts) {
						// write code here on BillingPool select
					},
					onConsolidateClientParentSelect : function(combo, record,
							eOpts) {
						// write code here on ClientParent select
					},
					onNotesBtnClick : function(btn) {
						// Open Notes window
						Ext
								.create('CapsPay.view.mainview.batch.timecards.NoteWin');
					},
					onConsolidateSearchBtnClick : function(btn) {
						// Add search button click code
					},
					onGenerateInvoiceBtnClick : function(btn) {
						// Add code here for generating invoice
						if (this.lookupReference('consolidateForm').isValid()) {
							// Disable the generate button
							btn.disable();
							// Disbale bottom toolbar
							this.lookupReference('consolidateBottomToolbar')
									.disable();
						}
					},
					renderBatchStatus : function(value, metaData, record,
							rowIndex, colIndex, store, view) {
						// renderer for batch status
						var notes = "";
						var status = "";
						if (value != null && value != undefined
								&& Helper.isOpen(value)) {
							var note =  record.get('note');
							if (note != null
									&& note != undefined
									&& note.length > 0) {
								notes = " *";
							}
						}
						return (status + notes);
					},
					/*isOpen : function(status) {
						if (status != null
								&& status != undefined
								&& status.length > 0
								&& (status.toLowerCase().indexOf('open') != -1 || (!Helper
										.isClientUser() && (status
										.toLowerCase().indexOf('submitted') != -1 || status
										.toLowerCase().indexOf(
												"InReview".toLowerCase()) != -1)))) {
							return true;
						}

						return false;
					},*/
					fetchConsolidateList : function() {
						var me = this;
						var currentForm = me.lookupReference('panelInvoiceSearch').getValues();
						var eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0].getValue();
						var clientId = Ext.ComponentQuery.query('#headerClientComboItemId')[0].getValue();
						var projectId = Ext.ComponentQuery.query('#headerProjectComboItemId')[0].getValue();
						
						if (eorId > 0/* && ((clientId != null && clientId > 0) || currentForm.isFromAllClients) && ((projectId != null && projectId > 0) || currentForm.isFromAllProjects)*/) {
							var consolidateBatchStore = me.getStore('consolidateBatchList');
							consolidateBatchStore.getProxy().jsonData = true;
							consolidateBatchStore.getProxy().setExtraParams(
									{
										'eorId' : eorId,
										'invoiceGroupId' : currentForm.invoiceGroupId > 0 ? currentForm.invoiceGroupId : null,
										'invoiceNumber' : currentForm.invoiceNumber,
										'batchId' : currentForm.batchId > 0 ? currentForm.batchId : null,
										'officeId' : currentForm.officeId, // need to add static data - all offices
 										'clientId' : currentForm.isFromAllClients ? null : clientId,
										'projectId' : currentForm.isFromAllProjects ? null :projectId,
										'showActive'	: currentForm.showActive ? 0 : currentForm.showActive,
										'loginUserId' : null,
										'searchStartDate' : currentForm.fromPayDate,
										'searchEndDate' : currentForm.toPayDate
									});
							consolidateBatchStore.load();
						} 
					}
				});
