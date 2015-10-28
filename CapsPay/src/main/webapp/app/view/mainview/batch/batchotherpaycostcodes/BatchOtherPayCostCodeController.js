/**
 * Batch - Batch Other Pay Cost Code detail ViewController.
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.batch.batchotherpaycostcodes.BatchOtherPayCostCodeController',
				{
					extend : 'Ext.app.ViewController',
					/*
					 * this mixin provides the save/delete/update/clear/refresh
					 * functionality on respective button click
					 */
					mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
					alias : 'controller.batch-batchotherpaycostcode-viewctrl',

					onContractSelect : function(cmb, rec, eOpts) {
						var store = this
								.getStore('batchOtherPayCostCodeMappingList');
						// reload records based upon id selection
						Helper.getStoreRecordsBasedUponId(store, cmb);
						// Searching the save button
						var saveBtn = Ext.ComponentQuery.query(
								'button[text="Save"]', this.getView())[0];
						if (saveBtn) {
							// enabling save button
							saveBtn.setDisabled(false);
						}
					},
					// used this viewmodel initialization function to disable
					// the save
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
