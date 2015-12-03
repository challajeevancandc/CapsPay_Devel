/**
 * view controller of ClientEmployee view
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.client.clientemployee.ClientEmployeeController',
				{
					extend : 'Ext.app.ViewController',
					mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
					alias : 'controller.client-clientemployee-viewctrl',
					
					populateClientEmployeeListBasedUponClient : function() {
						var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
						var clientEmployeeListStore = this.getStore('clientEmployeeList');
						// load cost group combo based on eor selection header combo
						Helper.getStoreRecordsBasedUponId(clientEmployeeListStore, clientCmb);
					},
					
					onSaveBtnClick : function(btn) {
						var me = this;
						me.currentForm = me.lookupReference('clientEmployeeForm');
						me.currentGrid = me.lookupReference('clientEmployeeGrid');
						var clientHeaderCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
						var formFieldValues = me.currentForm.getValues();
						formFieldValues.clientId = clientHeaderCmb.getValue();
						
						
						// Mixin - function to save the form/update the record
						if (formFieldValues.clientEmployeeId != null && formFieldValues.clientEmployeeId != '') {
							me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
						} else { // new record saving
							me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
						}
					}
				});
