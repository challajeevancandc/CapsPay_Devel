/**
 * View Controller of Client Rebates
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.client.clientrebates.ClientRebatesController', {
	extend : 'Ext.app.ViewController',
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	alias : 'controller.client-clientrebates-viewctrl',
	
	populateClientRebatesList : function() {
		var me = this;
		var clientRebatesListStore = me.getStore('clientRebatesList');
		clientRebatesListStore.getProxy().setExtraParams({
			'clientId' : Helper.getClientId()
		});
		clientRebatesListStore.load();
	},
	
	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('clientRebatesForm');
		me.currentGrid = me.lookupReference('clientRebatesGrid');
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.clientId = Helper.getClientId();
		formFieldValues.userId = Helper.getLoginData().userId;

		// Mixin - function to save the form/update the record
		if (me.currentForm.isValid() && !(me.isValidContent(formFieldValues.clientRebatesId, formFieldValues.effectiveDate, formFieldValues.rebateType))) {
			if (formFieldValues.clientRebatesId != null && formFieldValues.clientRebatesId != '') {
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
			}
		}
	},
	
	isValidContent : function(clientRebatesId, effectiveDate, rebateType) {
		var me = this;
		var gridListStore = me.lookupReference('clientRebatesGrid').getStore();
		var recordCount = gridListStore.getCount();
		for (var i = 0; i < recordCount; i++ ) {
			var record = gridListStore.data.items[i];
			if ((effectiveDate == record.get('effectiveDate')) && (clientRebatesId != record.get('clientRebatesId')) 
					&& (rebateType == record.get('rebateType'))) {
				Helper.showMessage('Error', 'Record can not be saved with the same effective date', null, Ext.MessageBox.ERROR);
				return true;
			}
		}
		return false;
	}

});