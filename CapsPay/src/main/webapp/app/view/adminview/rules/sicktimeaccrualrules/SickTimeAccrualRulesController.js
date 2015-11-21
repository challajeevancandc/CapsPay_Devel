/**
 * Admin's rules - Sick Time Accrual Rules view controller
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.sicktimeaccrualrules.SickTimeAccrualRulesController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.rules-sicktimeaccrualrules-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	
	onDeleteBtnClick : function(btn) {
		this.currentForm = this.lookupReference('sickTimeAccrualRulesForm');
		this.currentGrid = this.lookupReference('sickTimeAccrualRulesGrid');
		var selectedRecord  = this.currentGrid.getSelectionModel().getSelection()[0].data;
		
		this.deleteFormDetails(this.currentGrid, this.currentForm, selectedRecord);
	},
	
	 onDuplicateBtnClick : function(btn) {
		// getting value
		var copyRuleName = this.lookupReference('ruleNameCmb').getValue()+ " - Copy";
		// Getting the form Object
		var sickTimeAccrualForm = this.lookupReference('sickTimeAccrualRulesForm').getForm();
		var formValues = sickTimeAccrualForm.getValues();
		formValues.ruleName = copyRuleName;
		formValues.sickTimeAccrualRuleId = null;
		// code to copy record
		this.showConfirmation('Confirm that you want to copy this row to "'+ copyRuleName + '"?', 'Confirm?',Helper.DUPLICATE_OPERATION,
				this.lookupReference('sickTimeAccrualRulesGrid'),sickTimeAccrualForm, formValues);
	}

});
