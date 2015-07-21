/**
 * Admin's setup - Contract Union Schedule Occupation scale detail viewcontroller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.contractunionscheduleoccupationscale.ContractUnionScheduleOccupationScaleDetailController',
				{
					extend : 'Ext.app.ViewController',
					/*
					 * this mixin provides the save/delete/update/clear/refresh
					 * functionality on respective button click
					 */
					mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
					alias : 'controller.setup-contractunionscheduleoccupationscale-viewctrl',
					onContractSelect : function(cmb, rec, eOpts) {
						var store = this.getStore('setupContractUnionLocalList');
						// populate union locals combo based upon contract id
						Helper.getStoreRecordsBasedUponId(store, cmb);
					},
					onContractUnionLocalSelect : function(cmb, rec, eOpts) {
						var store = this.getStore('setupContractUnionLocalScheduleList');
						// populate union local schedules combo based upon union local
						Helper.getStoreRecordsBasedUponId(store, cmb);
					},
					onContractUnionLocalScheduleSelect : function(cmb, rec,eOpts) {
						var store = this.getStore('setupContractUnionLocalScheduleOccCodeList');
						// populate union local schedule occs code combo based upon schedule selection
						Helper.getStoreRecordsBasedUponId(store, cmb);
					},
					onContractUnionLocalScheduleOccCodeSelect : function(cmb, rec,eOpts) {
						var store = this.getStore('setupContractUnionScheduleOccupationScaleList');
						// populate Contract Union Schedule Occupation Scale list based upon Occ Code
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
					}
				});
