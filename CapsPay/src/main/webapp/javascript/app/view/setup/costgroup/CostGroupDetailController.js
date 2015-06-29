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
	mixins : [ 'CapsPay.util.CommonToolbarFn' ],
	onCostGroupSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			// Getting the form Object
			var costGroupForm = this.lookupReference('setupcostgroupform');
			costGroupForm.loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar buttons like
			// save/delete/duplicate
			this.enableButtonsOnRecordSelection(costGroupForm);
		}
	},
	
	initViewModel:function(viewModel){
		var store=viewModel.getStore('setupCostGroupList');
		var eorCmb=Ext.ComponentQuery.query('#eorListCmbId')[0];
		if(eorCmb){
			store.getProxy().setExtraParams({'ideor':eorCmb.getValue()});
			store.load();
		}
		
	},
	
	onSaveBtnClick : function(btn) {
		var costgroupform = this.lookupReference('setupcostgroupform').getForm();
		var eorCmb=Ext.ComponentQuery.query('#eorListCmbId')[0];
		var formValues = costgroupform.getValues();
		formValues.ideor = eorCmb.getValue();
		costgroupform.setValues(formValues);
		//Mixin - function to save the form
		this.saveForm(btn);
	}
});
