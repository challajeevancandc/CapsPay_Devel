/**
 * Client - Client Prod Job Number detail ViewController.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientprodjobnumber.ClientProdJobNumberController',
{
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh
	 * functionality on respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.client-clientprodjobnumber-viewctrl',
	
	getClientProdJobNummberListByClientId : function() {
		var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var clientProdJobNumberListStore = this.getStore('clientProdJobNumberList');
		// load cost group combo based on eor selection header combo
		Helper.getStoreRecordsBasedUponId(clientProdJobNumberListStore, clientCmb);
	},
	// Saving/Updating the form
	onSaveBtnClick : function(btn) {
		this.currentForm = this.lookupReference('clientProdJobNumberForm');
		this.currentGrid = this.lookupReference('clientProdJobNumberGrid');
		var clientHeaderCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var formFieldValues = this.currentForm.getValues();
		formFieldValues.clientId = clientHeaderCmb.getValue();
		if(this.currentForm.isValid() && this.isValidContent()){
			if (formFieldValues.lookupId != null && formFieldValues.lookupId != '') { // update the record
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
			} else { // new record saving
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
			}
		}
	},
	
	isValidContent : function() { 
		if(this.lookupReference('clientProdJobNumberGrid').getStore().getCount() > 0){
			var recordIndex = this.getStore('clientProdJobNumberList').findExact('productionJobNumber', this.lookupReference('txtProductionJobNumber').getValue());  
			if (recordIndex >= 0) {
				Helper.showMessage('Information', 'This Prod Job Num already exists!', null, Ext.MessageBox.INFO);
				return false;
			}
		}
		return true;
	}
});
