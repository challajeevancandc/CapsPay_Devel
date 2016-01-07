/**
 * Main -> EOR - Invoice detail viewcontroller.
 * 
 * @author kshahu
 */

Ext
		.define(
				'CapsPay.view.mainview.eor.invoicing.InvoiceController',
				{
					extend : 'Ext.app.ViewController',
					/*
					 * this mixin provides the save/delete/update/clear/refresh
					 * functionality on respective button click
					 */
					mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
					alias : 'controller.main-eor-invoice-viewctrl',
					requires : [
							'CapsPay.view.mainview.batch.timecards.NoteWin',
							'CapsPay.view.mainview.eor.errorwin.ErrorWin',
							'CapsPay.model.eor.GtnMessage' ],

					checkPreviledgeBeforeViewRender : function() {
						// Write code here to enable /hide any button based upon
						// priviledge
					},
					populateDefaultValuesAfterViewRender : function() {
						debugger;
						// Write code here to populate default values in view
						// after view render
						var me = this;
						// populate office combo
						var invoiceOfficeStore = this.getViewModel().getStore(
								'invoiceOfficeComboList');
						invoiceOfficeStore.load(function(records, operation,
								success) {
							if (success && records.length > 0) {
								// set Default value for office combo
								me.getStore('invoiceOfficeComboList').insert(0,{'officeId' : null, 'processCenterName' : '* - ALL OFFICES'});
								me.lookupReference('cmbInvoiceOffice').setValue(me.getStore('invoiceOfficeComboList').first().data.officeId);
								/*me.lookupReference('cmbInvoiceOffice')
										.setValue(records[0].data.id);*/
							}
						});
						// set default value of check order
						/*var checkOrderStore = this
								.getStore('checkSortOrderList');
						checkOrderStore
								.load(function(records, operation, success) {
									if (success && records.length > 0) {
										// set Default value for office combo
										me.lookupReference('cmbCheckSortOrder')
												.setValue(
														records[0].data.checkSortOrder);
									}
								});*/
					},
 
				onInvoiceAllClientsSelect : function(field, newValue, oldValue, eOpts) {
												var me = this;
												if (newValue) {
													me.lookupReference('cbInvoiceAllProjects').setValue(true);
												} else {
													me.lookupReference('cbInvoiceAllProjects').setValue(false);
												}
											}, 

				onInvoiceGroupSelection : function(selModel, selected,
							eOpts) {
					/*		if (selected.length > 0) {
							this.lookupReference('btnShowErrorWarnings')
									.enable();
							// populate report printer combo
							var reportPrinterStore = this.getViewModel()
									.getStore('reportPrinterList');
							reportPrinterStore.getProxy().setExtraParams({
								idOffice : selected[0].data.idOffice
							});
							reportPrinterStore.load();
							// populate check printer combo
							var reportPrinterStore = this.getViewModel()
									.getStore('reportPrinterList');
							reportPrinterStore.load();
						} else {
							this.lookupReference('btnShowErrorWarnings')
									.disable();
						}*/
					},
					onInvoiceOfficeSelect : function(combo, record, eOpts) {
						// write code here on office selection
						this.fetchInvoiceList();
					},
					onInvoiceActiveSelect : function(field, newValue, oldValue,
							eOpts) {
						// Write code here on Active select
						this.fetchInvoiceList();
					},
					onInvoiceAllUsersSelect : function(field, newValue,
							oldValue, eOpts) {
						// write code here on all user check box select
						this.fetchInvoiceList();
					},
					onInvoiceAllClientsSelect : function(field, newValue,
							oldValue, eOpts) {
						// write code here on all client check box select
						this.fetchInvoiceList();
					},
					onInvoiceAllProjectsSelect : function(field, newValue,
							oldValue, eOpts) {
						// write code here on all Projects check box select
						this.fetchInvoiceList();
					},
					onUnFinalizeBtnClick : function(btn){
						// write unfinalize code here 
						var me = this;
						
						 var selectedRecord  = me.lookupReference('invoiceGroupListGrid').getSelectionModel().getSelection()[0].data;
	                        if (selectedRecord.invoiceGroupId != null) {
	                               var paramsObject = {
	                            		   		 isExecutivePay : selectedRecord.isExecutivePay,
	                                             userId : Helper.getLoginUserId(),
	                                             procedureReturnCode : 0,
	                                             invoiceGroupId : selectedRecord.invoiceGroupId
	                               };
	                               // update the due date
	                               me.sendAjaxRequest(me, 'invoiceController/unFinalizeInvoice', paramsObject, me.lookupReference('invoiceGroupForm'), me.lookupReference('invoiceGroupListGrid'),true, '', false);
	                        }

						
						
					},
					sendAjaxRequest : function(viewController, serviceUrl, paramsObject, currentForm , currentGrid , isReloadGrid , message, isHoldBtnClick ){
						Ext.Ajax.setTimeout(120000);
						Ext.Ajax.request({
							url : serviceUrl,
							timeout: 120000, //120 seconds
							method : 'POST',
							params : paramsObject,
							//jsonData : formValues,
							success : function(response) {
								try {
									if(isReloadGrid)
										viewController.reloadGrid(currentGrid,	currentForm);
									if(message != '' && message != null){
										Helper.showMessage('Information', message, null, Ext.MessageBox.INFO);
									}
									
									if(isHoldBtnClick) {
										if(viewController.lookupReference('holdFromGLBtn').getText() == "Hold from GL")
											viewController.lookupReference('holdFromGLBtn').setText('Release Hold');
										if(viewController.lookupReference('holdFromGLBtn').getText() == "Release Hold")
											viewController.lookupReference('holdFromGLBtn').setText('Hold from GL');
										
									}
								} catch (ex) {
									//Hide the progress bar upon success of operation
									Ext.MessageBox.hide();
									Ext.Msg.alert('Status', 'Exception: ' + ex.Message);

								}
							},
							failure : function(response) {
								if (response.responseText) {
									Ext.Msg.alert('Error', response.responseText);
								} else {
									Ext.Msg.alert('Whoops', 'Something wrong happened!');
								}
							}
						});
					},
					
					onUpdateDueDateBtnClick : function(btn) {
                        var me = this;
                        var selectedRecord  = me.lookupReference('preInvoiceAuditListGrid').getSelectionModel().getSelection()[0].data;
                        if (selectedRecord.invoiceGroupId != null) {
                               var paramsObject = {
                                             payDate : me.lookupReference('invoiceDate').getRawValue(),
                                             updatedBy : Helper.getLoginUserId(),
                                             invoiceGroupId : selectedRecord.invoiceGroupId
                               };
                               // update the due date
                               Helper.sendAjaxRequest(me, 'preInvoiceAuditController/updateDueDateOfInvoiceGroup', paramsObject, me.lookupReference('preInvoiceAuditForm'), me.lookupReference('preInvoiceAuditListGrid'),true, '', false);
                        }
                        
                 },

					onRecalcFeesBtnClick : function(btn){
						// write recal fees code here 
					},
					onAdjustTaxesBtnClick : function(btn){
						// write Adjust tax code here 
					},
					onAdjustBillingBtnClick : function(btn){
						// write Adjust Billing code here 
					},
					onPrintChecksBtnClick : function(btn){
						// write Print checks code here 
					},
					onPrintReportsBtnClick : function(btn){
						// write print report code here 
					},
					onExportReportsBtnClick : function(btn){
						// write export report code here 
					},
					onHoldfromGLBtnClick : function(btn){
						// write hold from gl code here 
						// write unfinalize code here 
						var me = this;
						
						// var selectedRecord  = me.lookupReference('invoiceGroupListGrid').getSelectionModel().getSelection()[0].data;
						 var selectedRecord = me.lookupReference('invoiceGroupListGrid').getSelectionModel().getSelection();
						 var countInvoiceGroupsInSet = 0;
						 var invoiceGroups = '';
						 for(var i = 0; i <selectedRecord.length  ;i++) {
							 invoiceGroups = invoiceGroups + (countInvoiceGroupsInSet > 0 ? "," : "") + selectedRecord[i].get('invoiceGroupId');
         					countInvoiceGroupsInSet++;
						 }
						 debugger;
						 if(invoiceGroups.length > 0){
							 var paramsObject = {
                     		   		isOnHold : 1,
                     		   		invoiceGroupIds : invoiceGroups
	                        };
	                        // update the due date
	                        me.sendAjaxRequest(me, 'invoiceController/updateInvoiceGroupOnHold', paramsObject, me.lookupReference('invoiceGroupForm'), me.lookupReference('invoiceGroupListGrid'),true, '', true);
						 }
	                       /* if (selectedRecord.invoiceGroupId != null) {
	                        	var invoiceGroups = "";
	            				var countInvoiceGroupsInSet = 0;
	            				for(i=0; i<selectedRecord.invoiceGroupId; i++){
	            					//if (dmodel.getChecksPrinted(i).equals("1") && dmodel.getSentToAccounting(i).equals("0")) {
	            					invoiceGroups = invoiceGroups + (countInvoiceGroupsInSet > 0 ? "," : "") + dmodel.getIdInvoiceGroup(i);
	            					countInvoiceGroupsInSet++;
	                              
	            				}
	                        }

						
						*/
					},
					sendAjaxRequest : function(viewController, serviceUrl, paramsObject, currentForm , currentGrid , isReloadGrid , message){
						Ext.Ajax.setTimeout(120000);
						Ext.Ajax.request({
							url : serviceUrl,
							timeout: 120000, //120 seconds
							method : 'POST',
							params : paramsObject,
							//jsonData : formValues,
							success : function(response) {
								try {
									if(isReloadGrid)
										viewController.reloadGrid(currentGrid,	currentForm);
									if(message != '' && message != null){
										Helper.showMessage('Information', message, null, Ext.MessageBox.INFO);
									}
								} catch (ex) {
									//Hide the progress bar upon success of operation
									Ext.MessageBox.hide();
									Ext.Msg.alert('Status', 'Exception: ' + ex.Message);

								}
							},
							failure : function(response) {
								if (response.responseText) {
									Ext.Msg.alert('Error', response.responseText);
								} else {
									Ext.Msg.alert('Whoops', 'Something wrong happened!');
								}
							}
						});
					},
					onNotesBtnClick : function(btn) {
						// Open Notes window
						Ext
								.create('CapsPay.view.mainview.batch.timecards.NoteWin');
					},
					
					/*onUnConsolidateBtnClick : function(btn) {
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
					},*/
				
					onRegenerateReportBtnClick : function(btn) {
						// write code here to regenerate report
						this.processInvoiceGrp(btn);
					},
					processInvoiceGrp : function(btn) {
						var selectedInvoiceGrp = this.lookupReference(
								'invoiceGroupListGrid').getSelectionModel()
								.getSelection();
						if (selectedInvoiceGrp.length > 0) {
							Helper.showMessage('', "Invoice Group"
									+ selectedInvoiceGrp[0].data.idInvoiceGroup
									+ " has been submitted for processing."
									+ " When the status has updated to "
									+ "'Processed' the report can be "
									+ "viewed from Display Report.", btn,
									Ext.Msg.INFO);
						}
					},
					onDisplayReportBtnClick : function(btn) {
						// write code here to display report
					},
					/*onFinalizeBtnClick : function(btn) {
						// write code here to finalize
						var selectedInvoiceGrp = this.lookupReference(
								'invoiceGroupListGrid').getSelectionModel()
								.getSelection();
						if (selectedInvoiceGrp.length > 0) {
							var invoiceGrpId = selectedInvoiceGrp[0].data.idInvoiceGroup;
							this.showConfirmation(
									'Are you sure you want to finalize Invoice Group '
											+ invoiceGrpId + '?', 'Confirm?',
									this.finalizeInvoiceGrp(invoiceGrpId));
						}
					},*/
					/*finalizeInvoiceGrp : function(invoiceGrpId) {
						Helper
								.showMessage(
										'',
										"Invoice Group"
												+ invoiceGrpId
												+ " has been submitted for finalization."
												+ " When the process is completed"
												+ " the Invoice Group will appear in Invoicing.",
										btn, Ext.Msg.INFO);
					},*/
					onInvoiceSearchBtnClick : function(btn) {
						// Add search button click code
						this.fetchInvoiceList();
					},
					onShowErrorWarningsBtnClick : function(btn) {
						// Add code here for showing the error and warnings
						// Get the error store and pass that into error window
						var errorStore = Helper.getStoreObject(
								'invoiceController/getInvoiceErrors',
								'CapsPay.model.eor.GtnMessage', null, true);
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
							{
							if(record.get('checksPrinted') === '1'){
								if(record.get('onHold') === '1'){
									return 'bw-grid-adjustment-cpoh';
								}else{
									return 'bw-grid-adjustment-cp';
								}
							}else{
								return 'bw-grid-adjustment';
							}
							}
						else{
							if(record.get('checksPrinted') === '1'){
								if(record.get('onHold') === '1'){
									return 'bw-grid-cpoh';
								}else{
									return 'bw-grid-cp';
								}
							}else{
								return 'bw-grid-open';
							}
						}
					},
					/*fetchInvoiceList : function() {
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
										'officeId' : currentForm.officeId, // need to add static value - all offices
 										'clientId' : currentForm.isFromAllClients ? null : clientId,
										'projectId' : currentForm.isFromAllProjects ? null :projectId,
										'loginUserId' : currentForm.isFromAllUsers = 1 ? null : Helper.getLoginUserId(),
										'searchStartDate' : currentForm.fromPayDate = '' ? null : currentForm.fromPayDate ,
										'searchEndDate' : currentForm.toPayDate = '' ? null : currentForm.toPayDate
									});
							preInvoiceGroupListStore.load();
						} 
					},*/
					fetchInvoiceList : function() {
						var me = this;
						var currentForm = me.lookupReference('panelInvoiceSearch').getValues();
						var eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0].getValue();
						var clientId = Ext.ComponentQuery.query('#headerClientComboItemId')[0].getValue();
						var projectId = Ext.ComponentQuery.query('#headerProjectComboItemId')[0].getValue();
						
						if (eorId > 0/* && ((clientId != null && clientId > 0) || currentForm.isFromAllClients) && ((projectId != null && projectId > 0) || currentForm.isFromAllProjects)*/) {
							var invoiceListStore = me.getStore('invoiceList');
							invoiceListStore.getProxy().jsonData = true;
							invoiceListStore.getProxy().setExtraParams(
									{
										'eorId' : eorId,
										'invoiceGroupId' : currentForm.invoiceGroupId > 0 ? currentForm.invoiceGroupId : null,
										'invoiceNumber' : currentForm.invoiceNumber,
										'batchId' : currentForm.batchId > 0 ? currentForm.batchId : null,
										'officeId' : currentForm.officeId, // need to add static data - all offices
 										'clientId' : currentForm.isFromAllClients ? null : clientId,
										'projectId' : currentForm.isFromAllProjects ? null :projectId,
										'showActive'	: currentForm.showActive ? 0 : currentForm.showActive,
										'batchType'     : currentForm.batchType ? null : currentForm.batchType,
										'statusName'    : currentForm.statusName ? null : currentForm.statusName,
										'loginUserId' : null,
										'searchStartDate' : currentForm.fromPayDate,
										'searchEndDate' : currentForm.toPayDate
									});
							invoiceListStore.load();
						} 
					}
				});
