/**
 * Client - Client Benefit Group detail ViewController.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientbenefitgroup.ClientBenefitGroupController',
		{
			extend : 'Ext.app.ViewController',
			/*
			 * this mixin provides the save/delete/update/clear/refresh
			 * functionality on respective button click
			 */
			mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
			alias : 'controller.client-clientbenefitgroup-viewctrl',
			populateClientBenefitGroupListBasedUponClient : function() {
				var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
				var clientBenefitGroupListStore = this.getStore('clientBenefitGroupList');
				// load cost group combo based on eor selection header combo
				Helper.getStoreRecordsBasedUponId(clientBenefitGroupListStore, clientCmb);
			},
            
			getClientProdJobNummberListByClientId : function() {
				var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
				var clientBenefitGroupListStore = this.getStore('clientBenefitGroupList');
				// load cost group combo based on eor selection header combo
				Helper.getStoreRecordsBasedUponId(clientBenefitGroupListStore, clientCmb);
			},
			// Saving/Updating the form
			onSaveBtnClick : function(btn) {
				this.currentForm = this.lookupReference('clientBenefitGroupForm');
				this.currentGrid = this.lookupReference('clientBenefitGroupGrid');
				var clientHeaderCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
				var formFieldValues = this.currentForm.getValues();
				formFieldValues.clientId = clientHeaderCmb.getValue();
				if(this.currentForm.isValid()){
					if (formFieldValues.lookupId != null && formFieldValues.lookupId != '') { // update the record
						this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
					} else { // new record saving
						this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
					}
				}
			}
		});
