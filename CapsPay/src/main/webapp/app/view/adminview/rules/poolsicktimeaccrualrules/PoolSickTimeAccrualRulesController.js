<<<<<<< HEAD
/**
 * Admin's rules - Pool Sick Time Accrual Rules view controller
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.poolsicktimeaccrualrules.PoolSickTimeAccrualRulesController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.rules-poolsicktimeaccrualrules-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on respective button click
	 */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	
	initViewModel : function(viewModel) {
		var me = this;
		var clientSickTimePoolListStore = me.getStore('clientSickTimePoolComboList');
		// Populate client list in grid
		clientSickTimePoolListStore.getProxy().setExtraParams({
			'eorId' : Helper.getEorId()
		});
		clientSickTimePoolListStore.load();
		
		var poolSickTimeAccrualRulesListStore = me.getStore('poolSickTimeAccrualRulesList');
		// Populate client list in grid
		poolSickTimeAccrualRulesListStore.getProxy().setExtraParams({
			'eorId' : Helper.getEorId()
		});
		poolSickTimeAccrualRulesListStore.load();
	},
	
	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('poolSickTimeAccrualRulesForm');
		me.currentGrid = me.lookupReference('poolSickTimeAccrualRulesGrid');
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.ruleName = me.lookupReference('sickTimeAccrualRuleName').getRawValue();
		formFieldValues.poolName = me.lookupReference('clientSickTimePoolName').getRawValue();
		formFieldValues.userId = Helper.getLoginData().userId;
		formFieldValues.eorId = Helper.getEorId();
		formFieldValues.balanceCarryOverCap = me.lookupReference('balanceCarryOverCapField').getValue();
		if (me.currentForm.isValid()) {
			if (formFieldValues.poolSickTimeAccrualRuleId != null && formFieldValues.poolSickTimeAccrualRuleId != '') { // update the record
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
			}
		}
	}
});
||||||| merged common ancestors
=======
/**
 * Admin's rules - Pool Sick Time Accrual Rules view controller
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.poolsicktimeaccrualrules.PoolSickTimeAccrualRulesController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.rules-poolsicktimeaccrualrules-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on respective button click
	 */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	
	initViewModel : function(viewModel) {
		var me = this;
		var clientSickTimePoolListStore = me.getStore('clientSickTimePoolComboList');
		// Populate client list in grid
		clientSickTimePoolListStore.getProxy().setExtraParams({
			'eorId' : Helper.getEorId()
		});
		clientSickTimePoolListStore.load();
	},
	
	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('poolSickTimeAccrualRulesForm');
		me.currentGrid = me.lookupReference('poolSickTimeAccrualRulesGrid');
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.ruleName = me.lookupReference('sickTimeAccrualRuleName').getRawValue();
		formFieldValues.poolName = me.lookupReference('clientSickTimePoolName').getRawValue();
		formFieldValues.userId = Helper.getLoginData().userId;
		formFieldValues.balanceCarryOverCap = me.lookupReference('balanceCarryOverCapField').getValue();
		if (me.currentForm.isValid()) {
			if (formFieldValues.poolSickTimeAccrualRuleId != null && formFieldValues.poolSickTimeAccrualRuleId != '') { // update the record
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
			}
		}
	}
});
>>>>>>> dbcc228aa0f9476b480b6d40958dfd3f5541773e
