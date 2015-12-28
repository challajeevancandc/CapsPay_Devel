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
						this.setClientName();
					},
					
					// Refreshing the grid data
					onRefreshBtnClick : function(btn) {
						if(this.lookupReference('otBasedOnHrsCombo').getRawValue().trim() == "") {
							var gridStore = this.lookupReference('clientOtPremiumMultiplierGrid').getStore();
							gridStore.getProxy().setExtraParams({});
						}
						this.reloadGrid(this.lookupReference('clientOtPremiumMultiplierGrid'),	this.lookupReference('clientOtPremiumMultiplierForm'));
						this.setClientName();
					},
					
					// Reseting the form
					onClearBtnClick : function(btn) {
						this.resetFormFields(this.lookupReference('clientOtPremiumMultiplierForm'));
						this.setClientName();
					},
					
					setClientName : function(){
						var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
						if(clientCmb.getSelectedRecord()) {
							this.lookupReference('clientNameDispField').setValue(clientCmb.getSelectedRecord().get('clientName'));
						}
					},

					onOtBasedOnHoursSelect : function(cmb, rec, eOpts) {
						var me = this;
						me.resetFormFields(me.lookupReference('clientOtPremiumMultiplierForm'));
						// load ot premium multipliers  list based upon ot based on (hours)
						var store = me.getStore('clientOtPremiumMultiplierList');
						var cbIsShowSystemDefault = me.lookupReference('cbIsShowSystemDefault');
						var otPremiumBasedOn = me.lookupReference('otBasedOnHrsCombo');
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

					onStoreDataChanged : function(){
						this.setClientName();
					},
					
					//overriding save functionality
					onSaveBtnClick : function(btn) {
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
						if(this.isValidContent() && this.currentForm.isValid()) {
							if (formFieldValues.clientOtPremiumMultiplierId != null && formFieldValues.clientOtPremiumMultiplierId != '') { // update the record
								this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
							} else { // new record saving
								this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
							}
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
					},
					
					isValidContent : function() {
						var me = this ;
						var otBasedCombo = me.lookupReference('otBasedOnHrsCombo');
						var htgMultiplier = me.lookupReference('htgMultiplierField');
						var otPremiumMultiplierField = me.lookupReference('otPremiumMultiplierField');
						var otPremiumMultiplierDecimalField = me.lookupReference('otPremiumMultiplierDecimalField');
						if(otBasedCombo.getValue().length <= 0){
							Helper.showMessage('Error', 'You must select an OT based-on value', null, Ext.MessageBox.ERROR);
							otBasedCombo.focus();
							return false;
						}
						
						if((htgMultiplier.getRawValue() == '') || (htgMultiplier.getRawValue().length < 3) || (htgMultiplier.getValue() <= 100) || (htgMultiplier.getValue() > 2000))
						{
							Helper.showMessage('Error', 'You must enter an HTG Mult > 100, where 150 = 1.5x', null, Ext.MessageBox.ERROR);
							htgMultiplier.focus();
							return false;
						}
						
						if((otPremiumMultiplierField.getRawValue() == '') || (otPremiumMultiplierField.getRawValue().length < 3) || (otPremiumMultiplierField.getValue() <= 100) || (otPremiumMultiplierField.getValue() > 2000))
						{
							Helper.showMessage('Error', 'You must enter an OT Prem Mult > 100, where 150 = 1.5x', null, Ext.MessageBox.ERROR);
							otPremiumMultiplierField.focus();
							return false;
						}
						
						if((otPremiumMultiplierDecimalField.getRawValue() == '') || (otPremiumMultiplierDecimalField.getRawValue().length < 3) || (parseFloat(otPremiumMultiplierDecimalField.getValue()) <= 1.5) || (parseFloat(otPremiumMultiplierDecimalField.getValue()) > 20))
						{
							Helper.showMessage('Error', 'You must enter an OT Prem Mult Decimal > 1.5, where 1.65 = 1.65x', null, Ext.MessageBox.ERROR);
							otPremiumMultiplierDecimalField.focus();
							return false;
						}
						return true;
					}
				});
