/**
 *Eor - Bank Account detail ViewController.
 *@author kshahu
 */

Ext.define('CapsPay.view.adminview.eor.bankaccount.BankAccountController', {
	extend : 'Ext.app.ViewController',
	/*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.eor-bankaccount-viewctrl',
	initViewModel:function(viewModel){
		var store = viewModel.getStore('bankAccountList');
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		if(eorCmb){
			store.getProxy().setExtraParams({'eorId' : eorCmb.getValue()});
			store.load();
		}
		
	},
	
	// Saving/Updating the form
	onSaveBtnClick : function(btn) {
		this.currentForm = this.lookupReference('bankAccountForm');
		this.currentGrid = this.lookupReference('bankAccountGrid');
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		var formFieldValues = this.currentForm.getValues();
		formFieldValues.eorId = eorCmb.getValue();
		if(this.currentForm.isValid()){
			if (formFieldValues.bankAccountId != null && formFieldValues.bankAccountId != '') { // update the record
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
			} else { // new record saving
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
			}
		}
	}
});
