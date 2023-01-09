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
		var officeId = 0;
		if (me.lookupReference('clientCoordinatorCmb').getSelectedRecord() != null) {
			formFieldValues.clientCoordinatorName = me.lookupReference('clientCoordinatorCmb').getSelectedRecord().get('lastName');
			officeId = me.lookupReference('clientCoordinatorCmb').getSelectedRecord().get('officeId');
		}
		formFieldValues.clientName = clientHeaderCmb.getRawValue();
		formFieldValues.coordinatorType = me.lookupReference('coordinatorTypeCmb').getValue();

		if (!(me.isValidContent(formFieldValues.clientCoordinatorId, me.lookupReference('coordinatorTypeCmb').getValue(), officeId))) {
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
	
	isValidContent : function(clientCoordinatorId, coordinatorType, officeId) {
		var me = this;
		if (coordinatorType == 'M') {
			var gridListStore = me.lookupReference('clientCoordinatorGrid').getStore();
			var recordCount = gridListStore.getCount();
			for (var i = 0; i < recordCount; i++ ) {
				var record = gridListStore.data.items[i];
				if (("M" == record.get('coordinatorType')) && (clientCoordinatorId != record.get('clientCoordinatorId'))
						&& (officeId == record.get('officeId'))) {
					Helper.showMessage('Error', 'Only one Office with Main Coordinator type can exist.', null, Ext.MessageBox.ERROR);
					return true;
				}
			}
		}
		return false;
	},
	
	submitFormDetails : function(operation, currentGrid, currentForm, formValues, isGridListRefresh) {
		// add login user id
		formValues.updateUser = Helper.getLoginUserId();
		formValues.isAddCoordToStudioPlus = 0;
		var me = this;
		// Validating form data
		if (!currentForm.isValid()) {
			return;
		}
		Ext.Ajax.setTimeout(6000000);
		Ext.Ajax.request({
			url : currentForm.url,
			timeout : 6000000, // 120 seconds
			method : 'POST',
			jsonData : formValues,
			success : function(response) {
				try {
					var record = Ext.decode(response.responseText);
					if (record != undefined) {
						// me.showPageSpecificMessageBasedUponUpdateCount(record);
						if (me.showPageSpecificMessageBasedUponUpdateCount(record)) {
							if (currentGrid.modelName != undefined) {
								// reset the form
								currentForm.reset();
								// Disabling the buttons like delete and duplicate when list reload
								me.disableButtonsOnListReload(currentForm);
								// reload grid data if isGridListRefresh = true
								me.reloadGrid(currentGrid, currentForm);
								me.giveCoordinatorPremissionTOStudioPlusProject(formValues);
							}
						}
					}
				} catch (ex) {
					Ext.MessageBox.hide();
					if (ex.Message) {
						Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
					}
				}
			},
			failure : function(response) {
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				}
			}
		});
	},
	
	giveCoordinatorPremissionTOStudioPlusProject : function(formValues){
		var me = this;
		formValues.isAddCoordToStudioPlus = 1;
		Ext.Ajax.setTimeout(6000000);
		Ext.Ajax.request({
			url : 'clientCoordinatorController/saveOrUpdateClientCoordinator',
			timeout : 6000000, // 120 seconds
			method : 'POST',
			jsonData : formValues,
			success : function(response) {
				try {
					var record = Ext.decode(response.responseText);
					if (record != undefined) {
						
					}
				} catch (ex) {
					Ext.MessageBox.hide();
					if (ex.Message) {
						Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
					}
				}
			},
			failure : function(response) {
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				}
			}
		
	});
}
	
});
