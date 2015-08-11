/**
 * Client - Client Truck Loading Date detail ViewController.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clienttruckloadingdates.ClientTruckLoadingDateDetailController',
				{
					extend : 'Ext.app.ViewController',
					/*
					 * this mixin provides the save/delete/update/clear/refresh
					 * functionality on respective button click
					 */
					mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
					alias : 'controller.client-clienttruckloadingdatedetail-viewctrl',

					// For year combo store
					populateYearCombo : function() {
						var eorCmb = Ext.ComponentQuery.query('#cmbHeaderEorListId')[0];
						var store = this.getStore('yearList');
						// load year combo
						Helper.getStoreRecordsBasedUponId(store, eorCmb);
					},

					onYearSelect : function(cmb, rec, eOpts) {
						// reload eor sui list based upon year
						var store = this.getStore('clientTruckLoadingDateList');
						var eorCmb = Ext.ComponentQuery.query('#cmbHeaderEorListId')[0];
						if (eorCmb) {
							store.getProxy().setExtraParams({
								'ideor' : eorCmb.getValue(),
								'year' : cmb.getValue()
							});
							store.load();
						}
						// reload eor sui list based upon year
						// Helper.getStoreRecordsBasedUponId(store, cmb);
						// Searching the save button
						var saveBtn = Ext.ComponentQuery.query(
								'button[text="Save"]', this.getView())[0];
						if (saveBtn) {
							// enabling save button
							saveBtn.setDisabled(false);
						}
					},

					/*
					 * used this viewmodel initialization function to disable
					 * the save button when viewmodel is initializing
					 */
					initViewModel : function(viewModel) {
						var saveBtn = Ext.ComponentQuery.query(
								'button[text="Save"]', this.getView())[0];
						if (saveBtn != undefined)
							saveBtn.setDisabled(true);
					}
				});
