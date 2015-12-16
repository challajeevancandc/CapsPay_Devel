/**
 * Client - Client Coordinator detail ViewController.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientcoordinators.ClientCoordinatorController',
{
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh
	 * functionality on respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.client-clientcoordinator-viewctrl',
	
	populateClientCoordinatorListBasedUponClient : function() {
		var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var clientCoordinatorListStore = this.getStore('clientCoordinatorList');
		// load cost group combo based on eor selection header combo
		Helper.getStoreRecordsBasedUponId(clientCoordinatorListStore, clientCmb);
	},
    
	// Saving/Updating the form
	onSaveBtnClick : function(btn) {
		this.currentForm = this.lookupReference('clientCoordinatorForm');
		this.currentGrid = this.lookupReference('clientCoordinatorGrid');
		var clientHeaderCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var formFieldValues = this.currentForm.getValues();
		formFieldValues.clientId = clientHeaderCmb.getValue();
		formFieldValues.clientCoordinatorName = this.lookupReference('clientCoordinatorCmb').getSelectedRecord().get('lastName');
		formFieldValues.clientName = clientHeaderCmb.getRawValue();
		
		if(this.currentForm.isValid()){
			if (formFieldValues.clientCoordinatorId != null && formFieldValues.clientCoordinatorId != '') { // update the record
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
			} else { // new record saving
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
			}
		}
	}
});
