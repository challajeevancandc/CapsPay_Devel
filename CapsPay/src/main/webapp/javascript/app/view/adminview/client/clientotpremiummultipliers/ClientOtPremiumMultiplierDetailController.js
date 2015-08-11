/**
 * Client - Client OT Premium multiplier detail ViewController.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientotpremiummultipliers.ClientOtPremiumMultiplierDetailController',
				{
					extend : 'Ext.app.ViewController',
					/*
					 * this mixin provides the save/delete/update/clear/refresh
					 * functionality on respective button click
					 */
					mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
					alias : 'controller.client-clientotpremiummultiplierdetail-viewctrl',

					// For  ot based on hours combo store
					populateOtBasedOnHours : function() {
						var eorCmb = Ext.ComponentQuery.query('#cmbHeaderEorListId')[0];
						var store = this.getStore('clientOtBasedOnHoursList');
						// load ot based on hours combo 
						Helper.getStoreRecordsBasedUponId(store, eorCmb);
					},

					onOtBasedOnHoursSelect : function(cmb, rec, eOpts) {
						// load ot premium multipliers  list based upon ot based on (hours)
						var store = this
								.getStore('clientOtPremiumMultiplierList');
						var eorCmb = Ext.ComponentQuery.query('#cmbHeaderEorListId')[0];
						if (eorCmb) {
							store.getProxy().setExtraParams({
								'ideor' : eorCmb.getValue(),
								'otBasedOnHours' : cmb.getValue()
							});
							store.load();
						}
						// Searching the save button
						var saveBtn = Ext.ComponentQuery.query(
								'button[text="Save"]', this.getView())[0];
						if (saveBtn) {
							// enabling save button
							saveBtn.setDisabled(false);
						}
					},

					showDefaultOtPremiumMultipliers : function() {
						// add code here after show system default check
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
