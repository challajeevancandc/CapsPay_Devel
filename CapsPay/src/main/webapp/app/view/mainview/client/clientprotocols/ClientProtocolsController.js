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
		var clientProtocolsListStore = me.getStore('clientProtocolsList');
		clientProtocolsListStore.getProxy().setExtraParams({
			'clientId' : Helper.getClientId()
		});
		clientProtocolsListStore.load();
	},
	
	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('clientProtocolsForm');
		me.currentGrid = me.lookupReference('clientProtocolsGrid');
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.clientId = Helper.getClientId();
		formFieldValues.userId = Helper.getLoginData().userId;

		// Mixin - function to save the form/update the record
		if (me.currentForm.isValid()) {
			if (formFieldValues.clientProtocolId != null && formFieldValues.clientProtocolId != '') {
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
			}
		}
	}
});