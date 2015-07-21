/**
 * Admin's setup - Contract Union Schedule Occupation detail viewcontroller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.contractunionscheduleoccupations.ContractUnionScheduleOccupationDetailController',
				{
					extend : 'Ext.app.ViewController',
					/*
					 * this mixin provides the save/delete/update/clear/refresh
					 * functionality on respective button click
					 */
					mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
					requires : [ 'CapsPay.view.setup.contractunionscheduleoccupations.CostCodeSearchWin' ],
					alias : 'controller.setup-contractunionscheduleoccupation-viewctrl',
					onContractSelect : function(cmb, rec, eOpts) {
						var store = this
								.getStore('setupContractUnionLocalList');
						// populate union locals combo based upon contract id
						Helper.getStoreRecordsBasedUponId(store, cmb);
					},
					onContractUnionLocalSelect : function(cmb, rec, eOpts) {
						var store = this
								.getStore('setupContractUnionLocalScheduleList');
						// populate union locals combo based upon contract id
						Helper.getStoreRecordsBasedUponId(store, cmb);
					},
					onContractUnionLocalScheduleSelect : function(cmb, rec,
							eOpts) {
						var store = this
								.getStore('setupContractUnionScheduleOccupationList');
						// populate union locals combo based upon contract id
						Helper.getStoreRecordsBasedUponId(store, cmb);
						// Searching the save button
						var saveBtn = Ext.ComponentQuery.query(
								'button[text="Save"]', cmb.up('tabpanel')
										.getActiveTab())[0];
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
					},
					openCostCodeSearchWin : function(btn) {
						// open cost code search window
						Ext
								.create('CapsPay.view.setup.contractunionscheduleoccupations.CostCodeSearchWin');
					}
				});
