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
						var me = this;
						var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
						var clientSalespersonListStore = me.getStore('clientSalespersonList');
						// load cost group combo based on eor selection header combo
						Helper.getStoreRecordsBasedUponId(clientSalespersonListStore, clientCmb);
					},
					
					// For  salesperson combo store
					onSalespersonSelect : function(field, newValue, oldValue) {
						var me = this;
						me.lookupReference('txtSalespersonCode').setValue(field.getSelectedRecord().get('salespersonCode'));
					},
					
					// Saving/Updating the form
					onSaveBtnClick : function(btn) {
						var me = this;
						me.currentForm = me.lookupReference('clientSalespersonForm');
						me.currentGrid = me.lookupReference('clientSalespersonGrid');
						var clientHeaderCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
						var formFieldValues = me.currentForm.getValues();
						formFieldValues.salespersonName = me.lookupReference('salesPersonCmb').getRawValue(); 
						formFieldValues.clientId = clientHeaderCmb.getValue();
						if(me.currentForm.isValid()){
							if (formFieldValues.clientSalespersonId != null && formFieldValues.clientSalespersonId != '') { // update the record
								me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
							} else { // new record saving
								me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
							}
						}
					}
				});
