/**
 * Client - Client Salesperson detail ViewController.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientsalesperson.ClientSalespersonController',
				{
					extend : 'Ext.app.ViewController',
					/*
					 * this mixin provides the save/delete/update/clear/refresh
					 * functionality on respective button click
					 */
					mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
					alias : 'controller.client-clientsalesperson-viewctrl',
					
					populateClientSalespersonListBasedUponClient : function() {
						var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
						var clientSalespersonListStore = this.getStore('clientSalespersonList');
						// load cost group combo based on eor selection header combo
						Helper.getStoreRecordsBasedUponId(clientSalespersonListStore, clientCmb);
					},
					
					// For  salesperson combo store
					onSalespersonSelect : function(field, newValue, oldValue) {
						this.lookupReference('txtSalespersonCode').setValue(field.getSelectedRecord().get('salespersonCode'));
					},
					
					// Saving/Updating the form
					onSaveBtnClick : function(btn) {
						debugger;
						this.currentForm = this.lookupReference('clientSalespersonForm');
						this.currentGrid = this.lookupReference('clientSalespersonGrid');
						var clientHeaderCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
						var formFieldValues = this.currentForm.getValues();
						formFieldValues.clientId = clientHeaderCmb.getValue();
						if(this.currentForm.isValid()){
							if (formFieldValues.clientSalespersonId != null && formFieldValues.clientSalespersonId != '') { // update the record
								this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
							} else { // new record saving
								this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
							}
						}
					}
				});
