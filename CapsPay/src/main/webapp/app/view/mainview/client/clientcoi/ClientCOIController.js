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
		if (me.currentForm.isValid() && me.isValidateExpirationDates()) {
			if (formFieldValues.clientCoiId != null && formFieldValues.clientCoiId != '') {
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
			}
		}
	},
	
	isValidateExpirationDates : function() {
		var me = this;
		var glExpirationStartDateField = me.lookupReference('glExpirationStartDateField').getValue();
		var glExpirationEndDateField = me.lookupReference('glExpirationEndDateField').getValue();
		var autoExpirationStartDateField = me.lookupReference('autoExpirationStartDateField').getValue();
		var autoExpirationEndDateField = me.lookupReference('autoExpirationEndDateField').getValue();
		var umbrellaExpirationStartDateField = me.lookupReference('umbrellaExpirationStartDateField').getValue();
		var umbrellaExpirationEndDateField = me.lookupReference('umbrellaExpirationEndDateField').getValue();
		var wCompExpirationStartDateField = me.lookupReference('wCompExpirationStartDateField').getValue();
		var wCompExpirationEndDateField = me.lookupReference('wCompExpirationEndDateField').getValue();
		
		if (!Ext.isEmpty(glExpirationStartDateField) && !Ext.isEmpty(glExpirationEndDateField)) {
			if (glExpirationStartDateField > glExpirationEndDateField) {
				Helper.showMessage('Error', 'GL Expiration Start Date should be before End Date', null, Ext.MessageBox.ERROR);
				return false;
			}
		}
		if (!Ext.isEmpty(autoExpirationStartDateField) && !Ext.isEmpty(autoExpirationEndDateField)) {
			if (autoExpirationStartDateField > autoExpirationEndDateField) {
				Helper.showMessage('Error', 'Auto Expiration Start Date should be before End Date', null, Ext.MessageBox.ERROR);
				return false;
			}
		}
		
		if (!Ext.isEmpty(umbrellaExpirationStartDateField) && !Ext.isEmpty(umbrellaExpirationEndDateField)) {
			if (umbrellaExpirationStartDateField > umbrellaExpirationEndDateField) {
				Helper.showMessage('Error', 'Umbrella Expiration Start Date should be before End Date', null, Ext.MessageBox.ERROR);
				return false;
			}
		}
		
		if (!Ext.isEmpty(wCompExpirationStartDateField) && !Ext.isEmpty(wCompExpirationEndDateField)) {
			if (wCompExpirationStartDateField > wCompExpirationEndDateField) {
				Helper.showMessage('Error', 'WComp Expiration Start Date should be before End Date', null, Ext.MessageBox.ERROR);
				return false;
			}
		}
		return true;
	}

});