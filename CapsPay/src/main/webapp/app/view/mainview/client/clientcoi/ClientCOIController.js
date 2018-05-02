/**
 * View Controller of Client COI
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.client.clientcoi.ClientCOIController', {
	extend : 'Ext.app.ViewController',
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	alias : 'controller.client-clientcoi-viewctrl',
	
	populateClientCoiList : function() {
		var me = this;
		var clientCoiListStore = me.getStore('clientCoiList');
		clientCoiListStore.getProxy().setExtraParams({
			'clientId' : Helper.getClientId()
		});
		clientCoiListStore.load();
	},
	
	onRefreshBtnClick : function(btn) {
		var me = this;
		me.lookupReference('clientCOIGrid').getStore().clearFilter();
		me.resetFormFields(me.lookupReference('clientCOIForm'));
		me.populateClientCoiList();
	},
	
	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('clientCOIForm');
		me.currentGrid = me.lookupReference('clientCOIGrid');
		var formFieldValues = me.currentForm.getValues();
		// Need to be Changed
		formFieldValues.clientId = Helper.getClientId();
		formFieldValues.userId = Helper.getLoginData().userId;

		// Mixin - function to save the form/update the record
		if (me.currentForm.isValid()) {
			if (formFieldValues.clientCoiId != null && formFieldValues.clientCoiId != '') {
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
			}
		}
	}

});