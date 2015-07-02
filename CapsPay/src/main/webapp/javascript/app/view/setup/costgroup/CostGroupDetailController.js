/**
 * Admin's setup - cost group detail view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.costgroup.CostGroupDetailController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.setupcostgroupdetailctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
//	mixins : [ 'CapsPay.util.CommonToolbarFn' ],
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	
	initViewModel:function(viewModel){
		var store=viewModel.getStore('setupCostGroupList');
		var eorCmb=Ext.ComponentQuery.query('#eorListCmbId')[0];
		if(eorCmb){
			store.getProxy().setExtraParams({'ideor':eorCmb.getValue()});
			store.load();
		}
		
	},
	
	//overriding save functionality
	onSaveBtnClick : function(btn) {
		debugger;
		this.currentForm = this.lookupReference(this.getView().formReference);
		var eorCmb = Ext.ComponentQuery.query('#eorListCmbId')[0];
		var formFieldValues = this.currentForm.getValues();
		formFieldValues.ideor = eorCmb.getValue();
		//Mixin - function to save the form
		if (formFieldValues.id != null && formFieldValues.id != '') { // update the record
			this.saveFormDetails(this.lookupReference(this.getView().gridReference),
					this.currentForm, formFieldValues, true);
		} else { // new record saving
			this.saveFormDetails(this.lookupReference(this.getView().gridReference),
					this.currentForm, formFieldValues, false);
		}
	}
});
