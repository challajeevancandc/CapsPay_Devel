/**
 * View Controller of Client Rebates
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.client.clientprotocols.ClientProtocolsController', {
	extend : 'Ext.app.ViewController',
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	alias : 'controller.client-clientprotocols-viewctrl',

	populateClientProtocolsList : function() {
		var me = this;
		
		if (!Permission.getIsMasterAdmin() && !Permission.isUserAuthorized('ClProctocolFrFollowUpHour_RW', null)) {
			me.lookupReference('frFirstFollowUpHours').disable();
			me.lookupReference('frFollowUpHours').disable();
		}
		
		if (!Permission.getIsMasterAdmin() && Permission.isUserAuthorized('ClClientProtocols_RO', null)) {
			me.lookupReference('clientProtocolSavebtn').hide();
		}
		var clientProtocolsListStore = me.getStore('clientProtocolsList');
		clientProtocolsListStore.getProxy().setExtraParams({
			'clientId' : Helper.getClientId()
		});
		clientProtocolsListStore.load(function(records, operation, success) {
			if (success) {
				if (clientProtocolsListStore.getAt(0) != null) {
					me.lookupReference('clientProtocolsForm').reset();
					me.lookupReference('clientProtocolsForm').loadRecord(clientProtocolsListStore.getAt(0));
				}
			}
		});
	},
	
	onClearBtnClick : function(btn) {
		var me = this;
		var clientProtocolId = me.lookupReference('clientProtocolId').getValue();
		var updateCount = me.lookupReference('updateCount').getValue(); 
		me.lookupReference('clientProtocolsForm').reset();
		me.lookupReference('clientProtocolId').setValue(clientProtocolId);
		me.lookupReference('updateCount').setValue(updateCount);
	},

	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('clientProtocolsForm');
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.clientId = Helper.getClientId();
		formFieldValues.userId = Helper.getLoginData().userId;
		formFieldValues.frFirstFollowUpHours = me.lookupReference('frFirstFollowUpHours').getValue();
		formFieldValues.frFollowUpHours = me.lookupReference('frFollowUpHours').getValue();

		// Mixin - function to save the form/update the record
		if (me.currentForm.isValid()) {
			if (formFieldValues.clientProtocolId != null && formFieldValues.clientProtocolId != '') {
				me.saveFormDetails(me.currentForm, formFieldValues);
			} else { // new record saving
				me.saveFormDetails(me.currentForm, formFieldValues);
			}
		} else {
			Helper.showMessage('Warning', "Invalid Client Protocol!", null, Ext.MessageBox.ALERT);
		}
	},
	
	saveFormDetails : function(currentForm, formValues){
		// add login user id
		formValues.updateUser = Helper.getLoginUserId();
		var me = this;
		// Validating form data
		if (!currentForm.isValid()) {
			return;
		}
		Ext.Ajax.request({
			url : currentForm.url,
			timeout : 360000,
			method : 'POST',
			jsonData : formValues,
			success : function(response) {
				try {
					var record = Ext.decode(response.responseText);
					if (record != undefined) {
						Helper.showMessage('Info', 'Client protocol data has been updated successfully.', null, Ext.MessageBox.INFO);
						me.populateClientProtocolsList();
					}
				} catch (ex) {
					// Hide the progress bar upon success of operation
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