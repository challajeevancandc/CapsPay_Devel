/**
 * Batch - Batch deduction detail view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.batch.batchdeductions.BatchDeductionController',
				{
					extend : 'Ext.app.ViewController',
					alias : 'controller.batch-batchdeduction-viewctrl',
					/*
					 * this mixin provides the save/delete/update/clear/refresh
					 * functionality on respective button click
					 */
					mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
					requires : [ 'CapsPay.view.mainview.batch.batchdeductions.BatchVendorSearchWindow' ],
					populateDeductionListBasedOnBatchId : function() {
						var me = this;
						var batchCmb = Ext.ComponentQuery.query('#headerBatchComboItemId')[0];
						var batchDeductionListStore = me.getStore('batchDeductionList');
						if (batchCmb.getValue()) {
							batchDeductionListStore.getProxy().setExtraParams({
								'batchId' : batchCmb.getValue()
							});
							batchDeductionListStore.load();
							me.getBatchStatus();
						}
						Helper.setTrackingKeys(me);
					},
					onGridRecordSelect : function(view, selectedRecord, item, index, event) {
						var me = this;
						if (selectedRecord != undefined) {
							me.currentForm = me.lookupReference(me.getView().formReference);
							me.currentForm.loadRecord(selectedRecord);
							me.getBatchStatus();
						}
					},
					onDeductionTypeSelect : function(field, record, eOpts) {
						if (field.getSelectedRecord()) {
							this.lookupReference('descriptionDisplayField').setValue(field.getSelectedRecord().get('description'));
						}
						this.setDefaultValue(record);
					},
					setDefaultValue :  function(record) {
						if (record.get('calculateBy') != undefined && record.get('calculateBy').toString().length > 0) {
							this.lookupReference('calculateByField').setValue(record.get('calculateBy'));
						}
						if (record.get('calculateRate') != undefined && record.get('calculateRate').toString().length > 0) {
							this.lookupReference('calculateRateField').setValue(record.get('calculateRate'));
						}
					},
					/*onFindVendorBtnClick : function(btn) {
						//To Open the vendor search window
						var me = this ; 
						var vendorSearchWindow = Ext.create('CapsPay.view.mainview.batch.batchdeductions.BatchVendorSearchWindow');
						var vendorSearchViewController = vendorSearchWindow.getController();
						var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
						if (me.lookupReference('txtVendorNumber').getValue()) {
							if (me.lookupReference('txtVendorNumber').getValue().trim() != '') {
								vendorSearchViewController.lookupReference('txtVendorNumber').setValue(me.lookupReference('txtVendorNumber').getValue());
								var vendorSearchStore = vendorSearchViewController.getStore('vendorSearchList');
								vendorSearchStore.getProxy().setExtraParams({
									'eorId' : eorCmb.getValue(),
									'vendorNumber' : me.lookupReference('txtVendorNumber').getValue().trim()
								});
								vendorSearchStore.load(function(records,operation,success) {
									if (success) {
										if (vendorSearchStore.getCount() == 0) {
											Helper.showMessage('Error','No Vendors found for this criteria.',null,Ext.MessageBox.ERROR);
										}
									}
								});
							}
						}
				    	// pass parent controller to pop up window
						vendorSearchViewController.parentViewController = me;
					},*/
					
					// Saving/Updating the form
					onSaveBtnClick : function(btn) {
						var me = this;
						me.currentForm = me.lookupReference('batchDeductionForm');
						me.currentGrid = me.lookupReference('batchDeductionGrid');
						var batchHeaderCmb = Ext.ComponentQuery.query('#headerBatchComboItemId')[0];
						var formFieldValues = me.currentForm.getValues();
						formFieldValues.batchId = batchHeaderCmb.getValue();
						formFieldValues.vendorName = this.lookupReference('txtVendorName').getValue();
						if (me.lookupReference('deductionTypeCmb')) {
							formFieldValues.deductionType = me.lookupReference('deductionTypeCmb').getRawValue();
							formFieldValues.description = me.lookupReference('deductionTypeCmb').getSelectedRecord().get('description');
							formFieldValues.isBillableDeduction = me.lookupReference('deductionTypeCmb').getSelectedRecord().get('isBillableDeduction');
						}
						if (me.currentForm.isValid()) {
							// update the record
							if (formFieldValues.batchDeductionId != null && formFieldValues.batchDeductionId != '') {
								me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
							} else { // new record saving
								me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
							}
						}
					},
					onVendorNumberEnterClick : function(button, e, options) {
						var me = this;
				    	if(e.getKey() == e.ENTER) { 
				    		me.fetchVendorList();
				    	}
				    },
					onVendorNumberChange : function(field, newValue, oldValue) {
						var me = this;
						if (newValue.length <= 0) {
							me.lookupReference('txtVendorName').setValue('');
							me.lookupReference('txtVendorId').setValue('');
							me.lookupReference('txtVendorNumber').setValue('');
						}
					},
					onFindVendorBtnClick : function(btn) {
						//To Open the vendor search window and populate vendor list
						var me = this;
						me.fetchVendorList();
					},	
					
					onVendorNumberEnterClick : function(button, e, options) {
						var me = this;
				    	if(e.getKey() == e.ENTER) { 
				    		me.fetchVendorList();
				    	}
				    },
				    
				    fetchVendorList : function() {
						var me = this ; 
						var deleteBtn = Ext.ComponentQuery.query('button[text="Delete"]', me.getView())[0];
						var vendorSearchWindow = Ext.create('CapsPay.view.mainview.batch.batchdeductions.BatchVendorSearchWindow');
						var vendorSearchViewController = vendorSearchWindow.getController();
						var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
						if (me.lookupReference('txtVendorNumber').getValue()) {
							if (me.lookupReference('txtVendorNumber').getValue().trim() != '') {
								vendorSearchViewController.lookupReference('txtVendorNumber').setValue(me.lookupReference('txtVendorNumber').getValue());
								var vendorSearchStore = vendorSearchViewController.getStore('vendorSearchList');
								vendorSearchStore.getProxy().setExtraParams({
									'eorId' : eorCmb.getValue(),
									'vendorNumber' : me.lookupReference('txtVendorNumber').getValue().trim()
								});
								vendorSearchStore.load(function(records,operation,success) {
									if (success) {
										if (vendorSearchStore.getCount() == 0) {
											Helper.showMessage('Error','No Vendors found for this criteria.',null,Ext.MessageBox.ERROR);
										}
									}
								});
							}
						}
						vendorSearchViewController.parentViewController = me;
						deleteBtn.setDisabled(true);
					},
					getBatchStatus : function() {
						var me = this;
						var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', me.getView())[0];
						var deleteBtn = Ext.ComponentQuery.query('button[text="Delete"]', me.getView())[0];
						var batchCmb = Ext.ComponentQuery.query('#headerBatchComboItemId')[0];
						
						Ext.Ajax.request({
							url : 'batchDeductionController/getBatchStatusById',
							timeout: 120000, //120 seconds
							method : 'GET',
							params : {
								'batchId' : batchCmb.getValue()
							},
							//jsonData : formValues,
							success : function(response) {
								try {
									if (response.responseText.length > 0) {
										if (response.responseText == 'Open') {
											saveBtn.setDisabled(false);
											deleteBtn.setDisabled(false);
										} else {
											saveBtn.setDisabled(true);
											deleteBtn.setDisabled(true);
										}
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
						
					}
				});
