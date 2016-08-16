/**
 * Eor - Bank Account detail ViewController.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.eor.bankaccount.BankAccountController', {
	extend : 'Ext.app.ViewController',
	/* this mixin provides the save/delete/update/clear/refresh functionality on respective button click */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	alias : 'controller.eor-bankaccount-viewctrl',
	initViewModel : function(viewModel) {
		var store = viewModel.getStore('bankAccountList');
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		if (eorCmb) {
			store.getProxy().setExtraParams({
				'eorId' : eorCmb.getValue()
			});
			store.load();
		}
		viewModel.getStore('stateComboList').filter('iso', 'US');
	},

	// Saving/Updating the form
	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('bankAccountForm');
		me.currentGrid = me.lookupReference('bankAccountGrid');
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.eorId = eorCmb.getValue();
		if (me.currentForm.isValid()) {
			if (formFieldValues.bankAccountId != null && formFieldValues.bankAccountId != '') { // update the record
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
			}
		}
	}
});
