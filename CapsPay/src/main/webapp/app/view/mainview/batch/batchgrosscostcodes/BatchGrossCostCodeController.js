/**
 * Batch - Batch Gross Cost Code detail ViewController.
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.batch.batchgrosscostcodes.BatchGrossCostCodeController',
				{
					extend : 'Ext.app.ViewController',
					/*
					 * this mixin provides the save/delete/update/clear/refresh
					 * functionality on respective button click
					 */
					mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
					alias : 'controller.batch-batchgrosscostcode-viewctrl',
					populateBatchtGrossCostCodeListBasedUponBatch : function() {
						var me = this;
						var batchCmb = Ext.ComponentQuery.query('#headerBatchComboItemId')[0];
						var batchGrossCostCodeListStore = this.getStore('batchGrossCostCodeMappingList');
						// load cost group combo based on eor selection header combo
						Helper.getStoreRecordsBasedUponId(batchGrossCostCodeListStore, batchCmb);
						Helper.setTrackingKeys(me);
					},
					onContractSelect : function(cmb, rec, eOpts) {
						var me = this;
						me.clearComboStore(true, true, true);
						var contractNameCmb = me.lookupReference('contractNameCmb');
						var unionLocalStore = me.getStore('contractUnionComboListByContractId');
						
						if (contractNameCmb.getValue()) {
							// To populate Union Local Combo based on contractID
							unionLocalStore.getProxy().setExtraParams({
								'contractId' : contractNameCmb.getValue()
							});
							unionLocalStore.load(function(records,operation,success){
								if(success){
									if(unionLocalStore.getCount() == 1){
										//me.lookupReference('contractUnoinLocalCmb').select(unionLocalStore.getAt(0));
										var selectedRecord = unionLocalStore.getAt(0);
										var unionCombo = me.lookupReference('contractUnoinLocalCmb');
										unionCombo.select(selectedRecord);
										unionCombo.fireEvent('select',unionCombo,selectedRecord);
									}
								}
							});
							
						}
					},
					
					// On Grid Data selection populate detail form
					onGridRecordSelect : function(view, selectedRecord, item, index, event) {
						if (selectedRecord != undefined) {
							Helper.showProgressWin('Loading...','Please wait...');
							this.selectedGridRecord = selectedRecord;
							//Getting the current form object
							this.currentForm = this.lookupReference(this.getView().formReference);
							// load dependent combo and record in form
							//this.currentForm.loadRecord(selectedRecord);
							this.loadDependentComboStore(selectedRecord);
							// calling this mixin function to enable the toolbar
							// buttons like save/delete/duplicate
							this.enableButtonsOnRecordSelection(this.currentForm);
						}
					},
					
					loadDependentComboStore : function(selectedRecord){
						var me = this;
						var unionLocalStore = me.getStore('contractUnionComboListByContractId');
						if(selectedRecord.get('contractId')) {
						unionLocalStore.getProxy().setExtraParams({'contractId' : selectedRecord.get('contractId')});
						unionLocalStore.load(function(records,operation,success){
							if(success){
								if(selectedRecord.get('contractUnionId')){
									var contractUnionScheduleStore = me.getStore('contractUnionScheduleComboListByUnionId');
									contractUnionScheduleStore.getProxy().setExtraParams({'contractUnionId' : selectedRecord.get('contractUnionId')});
									contractUnionScheduleStore.load(function(records,operation,success){
										if(success){
											if(selectedRecord.get('contractUnionScheduleId')){
												var contractUnionScheduleOccStore = me.getStore('contractUnionScheduleOccupationComboListByScheduleId');
												contractUnionScheduleOccStore.getProxy().setExtraParams({'contractUnionScheduleId' : selectedRecord.get('contractUnionScheduleId')});
												contractUnionScheduleOccStore.load( function(records,operation,success){
													if(success){
														// load form data
														me.lookupReference('batchGrossCostCodeForm').loadRecord(selectedRecord);
														Ext.MessageBox.hide();
													}
												});
											
											} else {
												// load form data
												me.lookupReference('batchGrossCostCodeForm').loadRecord(selectedRecord);
												Ext.MessageBox.hide();
											}
										}
									});
								} else {
									// load form data
									me.lookupReference('batchGrossCostCodeForm').loadRecord(selectedRecord);
									Ext.MessageBox.hide();
								}
							}  
						});
						} else {
							// load form data
							me.lookupReference('batchGrossCostCodeForm').loadRecord(selectedRecord);
							Ext.MessageBox.hide();
						}
					},
					
					onContractUnionLocalSelect : function(cmb, rec, eOpts) {
						var me = this;
						me.clearComboStore(false, true, true);
						var contractUnionCmb = me.lookupReference('contractUnoinLocalCmb');
						var contractUnionScheduleStore = me.getStore('contractUnionScheduleComboListByUnionId');
						
						if (contractUnionCmb.getValue()) {
							// To populate Contract Union Schedule List based on UnionLocalId
							contractUnionScheduleStore.getProxy().setExtraParams({
								'contractUnionId' : contractUnionCmb.getValue()
							});
							contractUnionScheduleStore.load(function(records,operation,success){
								if(success){
									if(contractUnionScheduleStore.getCount() == 1){
										var selectedRecord = contractUnionScheduleStore.getAt(0);
										var scheduleCombo = me.lookupReference('contractUnoinScheduleCmb');
										scheduleCombo.select(selectedRecord);
										scheduleCombo.fireEvent('select',scheduleCombo,selectedRecord);
									}
								}
							}
							);
						}
					},
					onContractUnionLocalScheduleSelect : function(cmb, rec,eOpts) {
						var me = this;
						me.clearComboStore(false, false, true);
						var contractUnionScheduleCmb = me.lookupReference('contractUnoinScheduleCmb');
						var contractUnionScheduleOccStore = me.getStore('contractUnionScheduleOccupationComboListByScheduleId');
						
						if (contractUnionScheduleCmb.getValue()) {
							// To populate Contract Union Schedule Occupation List based on scheduleId
							contractUnionScheduleOccStore.getProxy().setExtraParams({
								'contractUnionScheduleId' : contractUnionScheduleCmb.getValue()
							});
							contractUnionScheduleOccStore.load( function(records,operation,success){
								if(success){
									if(contractUnionScheduleOccStore.getCount() == 1){
										var selectedRecord = contractUnionScheduleOccStore.getAt(0);
										var occupationCombo = me.lookupReference('contractUnoinScheduleOccupationCmb');
										occupationCombo.select(selectedRecord);
										occupationCombo.fireEvent('select',occupationCombo,selectedRecord);
									}
								}
							});
						}
					},
					
					clearComboStore : function(isUnion, isSchedule, isOccCode) {
						var me = this;
						if(isUnion){
							var unionLocalStore = me.getStore('contractUnionComboListByContractId');
							unionLocalStore.removeAll();
							me.lookupReference('contractUnoinLocalCmb').clearValue();
						}
						if(isSchedule){
							var contractUnionScheduleStore = me.getStore('contractUnionScheduleComboListByUnionId');
							contractUnionScheduleStore.removeAll();
							me.lookupReference('contractUnoinScheduleCmb').clearValue();
						}
						if(isOccCode){
							var contractUnionScheduleOccStore = me.getStore('contractUnionScheduleOccupationComboListByScheduleId');
							contractUnionScheduleOccStore.removeAll();
							me.lookupReference('contractUnoinScheduleOccupationCmb').clearValue();
						}
					},
					
					// Refreshing the grid data
					onRefreshBtnClick : function(btn) {
						this.clearComboStore(true, true, true);
						this.reloadGrid(this.lookupReference('batchGrossCostCodeGrid'), this.lookupReference('batchGrossCostCodeForm'));
					},
					
					// Deleting the form
					onDeleteBtnClick : function(btn) {
						this.clearComboStore(true, true, true);
						this.currentForm = this.lookupReference('batchGrossCostCodeForm');
						this.currentGrid = this.lookupReference('batchGrossCostCodeGrid');
						var selectedRecord  = this.currentGrid.getSelectionModel().getSelection()[0].data;
						selectedRecord.updateDatetime = null;
						this.deleteFormDetails(this.currentGrid, this.currentForm, selectedRecord);
					},
					
					// Reseting the form
					onClearBtnClick : function(btn) {
						this.clearComboStore(true, true, true);
						this.resetFormFields(this.lookupReference('batchGrossCostCodeForm'));
					},
					
					onSaveBtnClick : function(btn) {
						var me = this;
						me.selectedGridRecord = null;
						me.currentForm = me.lookupReference('batchGrossCostCodeForm');
						me.currentGrid = me.lookupReference('batchGrossCostCodeGrid');
						var batchHeaderCmb = Ext.ComponentQuery.query('#headerBatchComboItemId')[0];
						var formFieldValues = me.currentForm.getValues();
						formFieldValues.batchId = batchHeaderCmb.getValue();
						
						formFieldValues.contractName = me.lookupReference('contractNameCmb').getRawValue();
						formFieldValues.unionId = me.lookupReference('contractUnoinLocalCmb').getRawValue();
						if (this.lookupReference('contractUnoinScheduleCmb').getSelectedRecord()) {
							formFieldValues.scheduleName = this.lookupReference('contractUnoinScheduleCmb').getSelectedRecord().get('scheduleName');
						}
						formFieldValues.occupationCode = me.lookupReference('contractUnoinScheduleOccupationCmb').getRawValue();
						
						if(me.currentForm.isValid() && this.isValidContent()) {
							if (formFieldValues.batchGrossCostCodeId != null && formFieldValues.batchGrossCostCodeId != '') { // update the record
								me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
							} else { // new record saving
								me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
							}
							this.clearComboStore(true, true, true);
						}
					},
					
					isValidContent : function() {
						if (this.lookupReference('contractUnoinScheduleOccupationCmb').getRawValue().trim().length > 0) {
							if ((this.lookupReference('contractUnoinLocalCmb').getRawValue().length < 0) || (this.lookupReference('contractUnoinScheduleCmb').getRawValue().length < 0)) {
								Helper.showMessage('Error','If you select an occ code, you must select both the union and schedule before saving.',null,Ext.MessageBox.ERROR);
								return false;
							}
						}
						return true;
					}
				});
