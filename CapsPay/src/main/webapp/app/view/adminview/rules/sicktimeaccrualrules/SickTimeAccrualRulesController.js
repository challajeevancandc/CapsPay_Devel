/**
 * Admin's rules - Sick Time Accrual Rules view controller
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.sicktimeaccrualrules.SickTimeAccrualRulesController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.rules-sicktimeaccrualrules-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on respective button click
	 */
	mixins : ['CapsPay.util.CommonToolbarFunction'],

	onDuplicateBtnClick : function(btn) {
		var me = this;
		// getting value
		var copyRuleName = me.lookupReference('ruleNameCmb').getValue() + " - Copy";
		// Getting the form Object
		var sickTimeAccrualForm = me.lookupReference('sickTimeAccrualRulesForm').getForm();
		var formValues = sickTimeAccrualForm.getValues();
		formValues.ruleName = copyRuleName;
		formValues.sickTimeAccrualRuleId = null;
		formValues.balanceCarryOverCap = me.lookupReference('balanceCarryOverCapField').getValue();
		// code to copy record
		if (me.lookupReference('sickTimeAccrualRulesForm').isValid()) {
			me.showConfirmation('Confirm that you want to copy this row to "' + copyRuleName + '"?', 'Confirm', Helper.DUPLICATE_OPERATION, me.lookupReference('sickTimeAccrualRulesGrid'), sickTimeAccrualForm, formValues);
		}

	},
	
	// overriding save functionality
	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('sickTimeAccrualRulesForm');
		me.currentGrid = me.lookupReference('sickTimeAccrualRulesGrid');
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.balanceCarryOverCap = me.lookupReference('balanceCarryOverCapField').getValue();
		if (formFieldValues.sickTimeAccrualRuleId != null && formFieldValues.sickTimeAccrualRuleId != '') { // update the record
			me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
		} else { // new record saving
			me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
		}
	}

});
