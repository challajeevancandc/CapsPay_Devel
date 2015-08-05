/**
 * Client - Client Fringe Mapping detail ViewController.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientfringemapping.ClientFringeMappingDetailController',
				{
					extend : 'Ext.app.ViewController',
					/*
					 * this mixin provides the save/delete/update/clear/refresh
					 * functionality on respective button click
					 */
					mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
					alias : 'controller.client-clientfringemappingdetail-viewctrl',

					onFringeRuleSelect : function(cmb, rec, eOpts) {
						var store = this.getStore('clientFringeMappingList');
						// load fringe line mapping list based upon fringe rule
						// selection
						Helper.getStoreRecordsBasedUponId(store, cmb);
						// Searching the save button
						var saveBtn = Ext.ComponentQuery.query(
								'button[text="Save"]', this.getView())[0];
						if (saveBtn) {
							// enabling save button
							saveBtn.setDisabled(false);
						}
					},
					onDayKeySelect : function(cmb, rec, eOpts) {
						if (cmb.getValue() != 'Range') {
							this.lookupReference('fromAicpNumberField')
									.setDisabled(true);
							this.lookupReference('toAicpNumberField')
									.setDisabled(true);
						} else {
							this.lookupReference('fromAicpNumberField')
									.setDisabled(false);
							this.lookupReference('toAicpNumberField')
									.setDisabled(false);
						}
					},
					onMapTypeSelect : function(cmb, rec, eOpts) {
						if (cmb.getValue() == 'Mask') {
							this.lookupReference('maskInfoDspField').show();
						} else {
							this.lookupReference('maskInfoDspField').hide();
						}
					},
					onClearBtnClick : function(btn) {
						this.resetFormFields(this
								.lookupReference('clientFringeMappingForm'));
						this.lookupReference('maskInfoDspField').hide();
						this.lookupReference('fromAicpNumberField')
								.setDisabled(false);
						this.lookupReference('toAicpNumberField').setDisabled(
								false);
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
