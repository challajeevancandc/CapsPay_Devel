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
						debugger;
						var store = this.getStore('clientFringeMappingList');
						var fringeLineStore = this.getStore('fringeLineComboList');
						var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
						var fringeRuleId = this.lookupReference('fringeRuleCombo').getValue();
						// load fringe line mapping list based upon fringe rule
						// selection
						if (fringeRuleId) {
							store.getProxy().setExtraParams({
								'clientId' : clientCmb.getValue(),
								'fringeRuleId' : fringeRuleId
							});
							store.load();
							
							fringeLineStore.getProxy().setExtraParams({
								'fringeRuleId' : fringeRuleId
							});
							fringeLineStore.load();
						
						// Searching the save button
						var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', cmb.up('tabpanel').getActiveTab())[0];
						if (saveBtn) {
							// enabling save button
							saveBtn.setDisabled(false);
						}
						}
					},
					onDayKeySelect : function(cmb, rec, eOpts) {
						if (cmb.getValue() == 'All') {
							this.lookupReference('fromRange').setDisabled(true);
							this.lookupReference('toRange').setDisabled(true);
						} else {
							this.lookupReference('fromRange').setDisabled(false);
							this.lookupReference('toRange').setDisabled(false);
						}
					},
					onMapTypeSelect : function(cmb, rec, eOpts) {
						if (cmb.getValue() == 'Mask') {
							this.lookupReference('maskInfoDspField').show();
						} else {
							this.lookupReference('maskInfoDspField').hide();
						}
					},
					
					isValidFringeMap : function(mapTypeCombo) {
//						var mapType = this.lookupReference('cmbMapType').getValue();
						if (mapTypeCombo.getValue() == 'Mask') {
							if(!this.valuesContainMaskChars()) {
								Helper.showMessage('Error','You must use mask characters # or $ in tracking key values with mask',null,Ext.MessageBox.ERROR);
								return false;
							}
						} else {
							if(this.valuesContainMaskChars()) {
								Helper.showMessage('Error','You must not use mask characters # or $ in tracking key values with mask',null,Ext.MessageBox.ERROR);
								return false;
							}
						}
					},
					
					valuesContainMaskChars : function() {
//						var regExp = "/^\d{5}$/";
						var regExp1 = " /[a-z0-9_\$\-#\+]/i";
						var textTk1Val = this.lookupReference('txtTk1Val').getValue().toString();
						if ((textTk1Val.trim().length > 0) && (regExp1.test(textTk1Val.trim())) ) {
							textTk1Val.focus();
							return true;
						}
					},
					
					onSaveBtnClick : function(btn) {
						debugger;
						this.currentForm = this.lookupReference('clientFringeMappingForm');
						this.currentGrid = this.lookupReference('clientFringeMappingGrid');
						var clientHeaderCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
						var fringeRuleId = this.lookupReference('fringeRuleCombo').getValue();
						var formFieldValues = this.currentForm.getValues();
						formFieldValues.clientId = clientHeaderCmb.getValue();
						formFieldValues.fringeRuleId = fringeRuleId;
//						if(this.currentForm.isValid() && this.isValidFringeMap(this.lookupReference('cmbMapType'))) {
						if(this.currentForm.isValid()) {
							if (formFieldValues.clientFringeMappingId != null && formFieldValues.clientFringeMappingId != '') { // update the record
								this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
							} else { // new record saving
								this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
							}
						}
					},
					
					onClearBtnClick : function(btn) {
						this.resetFormFields(this.lookupReference('clientFringeMappingForm'));
						this.lookupReference('maskInfoDspField').hide();
						this.lookupReference('fromAicpNumberField').setDisabled(false);
						this.lookupReference('toAicpNumberField').setDisabled(false);
					},
					// used this viewmodel initialization function to disable
					// the save
					// button when
					// viewmodel is
					// initializing
					initViewModel : function(viewModel) {
						var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', this.getView())[0];
						if (saveBtn != undefined)
							saveBtn.setDisabled(true);
					}
				});
