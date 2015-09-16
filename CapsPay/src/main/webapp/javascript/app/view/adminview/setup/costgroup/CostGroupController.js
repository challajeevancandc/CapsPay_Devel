/**
 * Admin's setup - cost group detail view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.costgroup.CostGroupController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.setup-costgroup-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	
	initViewModel:function(viewModel){
		var store=viewModel.getStore('setupCostGroupList');
		var eorCmb=Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		if(eorCmb){
			store.getProxy().setExtraParams({'eorId':eorCmb.getValue()});
			store.load();
		}
		
	},
	
	//overriding save functionality
	onSaveBtnClick : function(btn) {
		this.currentForm = this.lookupReference(this.getView().formReference);
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		var formFieldValues = this.currentForm.getValues();
		formFieldValues.eorId = eorCmb.getValue();
		//Mixin - function to save the form
		if (formFieldValues.costGroupId != null && formFieldValues.costGroupId != '') { // update the record
			this.saveFormDetails(this.lookupReference(this.getView().gridReference),
					this.currentForm, formFieldValues, true);
		} else { // new record saving
			this.saveFormDetails(this.lookupReference(this.getView().gridReference),
					this.currentForm, formFieldValues, false);
		}
	}
});
