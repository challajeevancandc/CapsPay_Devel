/**
 * Admin's rules - Client Sick Time Accrual Rules view controller
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.client.clientsicktimeaccrualrules.ClientSickTimeAccrualRulesController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.client-clientsicktimeaccrualrules-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on respective button click
	 */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	
	initViewModel : function(viewModel) {
		var me = this;
		var clientSickTimeAccrualRulesListStore = me.getStore('clientSickTimeAccrualRulesList');
		var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		// Populate client list in grid
		clientSickTimeAccrualRulesListStore.getProxy().setExtraParams({
			'clientId' : clientCmb.getValue()
		});
		clientSickTimeAccrualRulesListStore.load();
	},
	
	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('clientSickTimeAccrualRulesForm');
		me.currentGrid = me.lookupReference('clientSickTimeAccrualRulesGrid');
		var clientHeaderCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.ruleName = me.lookupReference('sickTimeAccrualRuleName').getRawValue();
		formFieldValues.clientId = clientHeaderCmb.getValue();
		formFieldValues.userId = Helper.getLoginData().userId;
		if (me.currentForm.isValid()) {
			if (formFieldValues.clientSickTimeAccrualRuleId != null && formFieldValues.clientSickTimeAccrualRuleId != '') { // update the record
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
			}
		}
	}

});
