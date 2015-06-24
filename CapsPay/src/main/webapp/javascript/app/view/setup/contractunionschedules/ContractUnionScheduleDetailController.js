/**
 * view controller of setup's contract-union-schedule detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.contractunionschedules.ContractUnionScheduleDetailController',
				{
					extend : 'Ext.app.ViewController',
					/*
					 * this mixin provides the save/delete/update/clear/refresh
					 * functionality on respective button click
					 */
					mixins : [ 'CapsPay.util.CommonToolbarFn' ],
					alias : 'controller.setupcontractunionscheduleviewctrl',
					onContractUnionScheduleSelect : function(view,
							selectedRecord, item, index, event) {
						if (selectedRecord != undefined) {
							// Getting the form Object
							var contractUnionScheduleForm = this
									.lookupReference('contractunionscheduleform');
							contractUnionScheduleForm.loadRecord(selectedRecord);
							// calling this mixin function to enable the toolbar
							// buttons like
							// save/delete/duplicate
							this.enableButtonsOnRecordSelection(contractUnionScheduleForm);
						}
					},
					onContractSelect : function(cmb, rec, eOpts) {
						var store = this.getStore('setupContractUnionLocals');
						// reload records based upon id selection
						Helper.getStoreRecordsBasedUponId(store, cmb);
						var selectedContractId = this.lookupReference(
								'gridContractUnionScheduleCmb').getValue();
						// this.lookupReference('relatedContractId').setValue(selectedContractId);
						// Searching the save button
						var saveBtn = Ext.ComponentQuery.query(
								'button[text="Save"]', cmb.up('tabpanel')
										.getActiveTab())[0];
						if (saveBtn) {
							// enabling save button
							saveBtn.setDisabled(false);
						}
					},
					// used this viewmodel initialization function to disable the save
					// button when
					// viewmodel is
					// initializing
					initViewModel : function(viewModel) { 
						var saveBtn = Ext.ComponentQuery.query(
								'button[text="Save"]', this.getView())[0];
						if (saveBtn != undefined)
							saveBtn.setDisabled(true);
					}
				});
