/**
 * Admin's setup - Category Type detail view controller
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.setup.categorytype.CategoryTypeDetailController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.setupcategorytypedetailctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFn' ],
	onCategoryTypeDetailSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			// Getting the form Object
			var categoryTypeForm = this.lookupReference('setupcategorytypeform');
			categoryTypeForm.loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar buttons like
			// save/delete/duplicate
			this.enableButtonsOnRecordSelection(categoryTypeForm);
		}
	},
	
	initViewModel:function(viewModel){
		var store=viewModel.getStore('setupCategoryTypeList');
		var eorCmb=Ext.ComponentQuery.query('#eorListCmbId')[0];
		if(eorCmb){
			store.getProxy().setExtraParams({'ideor':eorCmb.getValue()});
			store.load();
		}
		
	},
	
	onSaveBtnClick : function(btn) {
		var categorytypeform = this.lookupReference('setupcategorytypeform').getForm();
		var eorCmb=Ext.ComponentQuery.query('#eorListCmbId')[0];
		var formValues = categorytypeform.getValues();
		formValues.ideor = eorCmb.getValue();
		categorytypeform.setValues(formValues);
		//Mixin - function to save the form
		this.saveForm(btn);
	}
});
