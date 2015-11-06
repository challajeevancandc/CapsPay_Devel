/**
 * Client - Client Billing Contact detail ViewController.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientbillingcontact.ClientBillingContactDetailController', {
			extend : 'Ext.app.ViewController',
			/*
			 * this mixin provides the save/delete/update/clear/refresh
			 * functionality on respective button click
			 */
			mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
			alias : 'controller.client-clientbillingcontactdetail-viewctrl',
			
			populateClientBillingContactListBasedUponClient : function() {
				var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
				var clientBillingContactListStore = this.getStore('clientBillingContactList');
				// load cost group combo based on eor selection header combo
				Helper.getStoreRecordsBasedUponId(clientBillingContactListStore, clientCmb);
			},
			
			//overriding save functionality
			onSaveBtnClick : function(btn) {
				this.currentForm = this.lookupReference('clientBillingContactForm');
				this.currentGrid = this.lookupReference('clientBillingContactGrid');
				var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
				var formFieldValues = this.currentForm.getValues();
				formFieldValues.clientId = clientCmb.getValue();
				//Mixin - function to save the form
				if(this.currentForm.isValid() && !(this.isValidContent()) && Validation.isValidZipCode(this.lookupReference('cmbCountry'),this.lookupReference('cmbState'),this.lookupReference('txtZip'))){
				if (formFieldValues.clientBillingContactId != null && formFieldValues.clientBillingContactId != '') { // update the record
					this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
				} else { // new record saving
					this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
				}
				}
			},
			
			isValidContent : function() {
				var gridListStore = this.lookupReference('clientBillingContactGrid').getStore();
				var recordCount = gridListStore.getCount();
				var  contactType = this.lookupReference('contactTypeCmb').getValue();
				var isMainType = false;
				for(var i = 0; i < recordCount; i++ ) {
					if(contactType == gridListStore.get('addressType')) {
						Helper.showMessage('Error','Only one Main contact type can exist.',null,Ext.MessageBox.ERROR);
						return true;
					}
				}
				
				return false;
			}
		});
