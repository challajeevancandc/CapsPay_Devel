/**
 * Client - Client Coordinator detail ViewController.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientcoordinators.ClientCoordinatorController', {
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on respective button click
	 */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	alias : 'controller.client-clientcoordinator-viewctrl',

	populateClientCoordinatorListBasedUponClient : function() {
		var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var clientCoordinatorListStore = this.getStore('clientCoordinatorList');
		// load cost group combo based on eor selection header combo
		Helper.getStoreRecordsBasedUponId(clientCoordinatorListStore, clientCmb);
	},

	initViewModel : function(viewModel) {
		var me = this;
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', me.getView())[0];
		var deleteBtn = Ext.ComponentQuery.query('button[text="Delete"]', me.getView())[0];
		if (Helper.getIsAdminApp() == false) {
			if (saveBtn != undefined)
				saveBtn.setDisabled(true);
			if (deleteBtn != undefined)
				deleteBtn.setDisabled(true);
		}
	},

	// Saving/Updating the form
	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('clientCoordinatorForm');
		me.currentGrid = me.lookupReference('clientCoordinatorGrid');
		var clientHeaderCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.clientId = clientHeaderCmb.getValue();
		if (me.lookupReference('clientCoordinatorCmb').getSelectedRecord() != null) {
			formFieldValues.clientCoordinatorName = me.lookupReference('clientCoordinatorCmb').getSelectedRecord().get('lastName');
		}
		formFieldValues.clientName = clientHeaderCmb.getRawValue();
		formFieldValues.coordinatorType = me.lookupReference('coordinatorTypeCmb').getValue();

		if (!(me.isValidContent(formFieldValues.clientCoordinatorId, me.lookupReference('coordinatorTypeCmb').getValue()))) {
			if (me.currentForm.isValid()) {
				if (formFieldValues.clientCoordinatorId != null && formFieldValues.clientCoordinatorId != '') { // update the record
					me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
				} else { // new record saving
					me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
				}
			} else {
				Helper.showMessage('Warning', "Changes will not be saved until all the required fields are completed", null, Ext.MessageBox.ALERT);
			}
		}
	},
	
	isValidContent : function(clientCoordinatorId, coordinatorType) {
		var me = this;
		if (coordinatorType == 'M') {
			var gridListStore = me.lookupReference('clientCoordinatorGrid').getStore();
			var recordCount = gridListStore.getCount();
			for (var i = 0; i < recordCount; i++ ) {
				var record = gridListStore.data.items[i];
				if (("M" == record.get('coordinatorType')) && (clientCoordinatorId != record.get('clientCoordinatorId'))) {
					Helper.showMessage('Error', 'Only one Main Coordinator type can exist.', null, Ext.MessageBox.ERROR);
					return true;
				}
			}
		}
		return false;
	}
});
