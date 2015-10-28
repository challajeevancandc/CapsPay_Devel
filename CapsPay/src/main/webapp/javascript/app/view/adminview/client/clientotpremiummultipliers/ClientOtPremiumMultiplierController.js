/**
 * Client - Client OT Premium multiplier detail ViewController.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientotpremiummultipliers.ClientOtPremiumMultiplierController',
				{
					extend : 'Ext.app.ViewController',
					/*
					 * this mixin provides the save/delete/update/clear/refresh
					 * functionality on respective button click
					 */
					mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
					alias : 'controller.client-clientotpremiummultiplier-viewctrl',

					// For  ot based on hours combo store
					populateOtBasedOnHours : function() {
						var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
						if(clientCmb.getSelectedRecord()) {
							this.lookupReference('clientNameDispField').setValue(clientCmb.getSelectedRecord().get('clientName'));
						}
					},

					onOtBasedOnHoursSelect : function(cmb, rec, eOpts) {
						// load ot premium multipliers  list based upon ot based on (hours)
						var store = this.getStore('clientOtPremiumMultiplierList');
						var cbIsShowSystemDefault = this.lookupReference('cbIsShowSystemDefault');
						var otPremiumBasedOn = this.lookupReference('otBasedOnHrsCombo');
						var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
						if (cbIsShowSystemDefault.getValue() == false) {
							store.getProxy().setExtraParams({
								'clientId' : clientCmb.getValue(),
								'otPremiumBasedOn' : otPremiumBasedOn.getValue()
							});
							store.load();
						}
						else {
							store.getProxy().setExtraParams({
								'clientId' : 0,
								'otPremiumBasedOn' : otPremiumBasedOn.getValue()
							});
							store.load();
						}
						// Searching the save button
						var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', this.getView())[0];
						if (saveBtn) {
							// enabling save button
							saveBtn.setDisabled(false);
						}
					},

					//overriding save functionality
					onSaveBtnClick : function(btn) {
						debugger;
						this.currentForm = this.lookupReference('clientOtPremiumMultiplierForm');
						this.currentGrid = this.lookupReference('clientOtPremiumMultiplierGrid');
						var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
						var otPremiumBasedOn = this.lookupReference('otBasedOnHrsCombo');
						var cbIsShowSystemDefault = this.lookupReference('cbIsShowSystemDefault');
						var formFieldValues = this.currentForm.getValues();
						if (cbIsShowSystemDefault.getValue() == false) {
							formFieldValues.clientId = clientCmb.getValue();
						}
						else {
							formFieldValues.clientId = 0;
						}
						formFieldValues.otPremiumBasedOn = otPremiumBasedOn.getValue();
						//Mixin - function to save the form
						if (formFieldValues.clientOtPremiumMultiplierId != null && formFieldValues.clientOtPremiumMultiplierId != '') { // update the record
							this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
						} else { // new record saving
							this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
						}
					},
					
					/*
					 * used this viewmodel initialization function to disable
					 * the save button when viewmodel is initializing
					 */
					initViewModel : function(viewModel) {
						var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', this.getView())[0];
						if (saveBtn != undefined)
							saveBtn.setDisabled(true);
					}
				});
