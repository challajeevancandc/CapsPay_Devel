/**
 * view controller of setup's SignatoryMaintenance detail view
 * @author svangara
 */

Ext.define('CapsPay.view.setup.signatorymaintenance.SignatoryMaintenanceDetailController', {
	extend : 'Ext.app.ViewController',
	/*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
	mixins : [ 'CapsPay.util.CommonToolbarFn' ],
	alias : 'controller.setupsignatorymaintenanceviewctrl',
	onSignatoryMaintenanceSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			//Getting the form Object
			var signatorymaintenanceForm = this.lookupReference('signatorymaintenanceform');
			signatorymaintenanceForm.loadRecord(selectedRecord);
			//calling this mixin function to enable the toolbar buttons like save/delete/duplicate
			this.enableButtonsOnRecordSelection(signatorymaintenanceForm);
		}
	},
	initViewModel:function(viewModel){
		var store=viewModel.getStore('setupSignatoryMaintenance');
		var eorCmb=Ext.ComponentQuery.query('#eorListCmbId')[0];
		if(eorCmb){
			store.getProxy().setExtraParams({'ideor' : eorCmb.getValue()});
			store.load();
		}
		
	},
	
	onSaveBtnClick : function(btn) {
		var signatorymaintenanceform = this.lookupReference('signatorymaintenanceform').getForm();
		var eorCmb=Ext.ComponentQuery.query('#eorListCmbId')[0];
		var formValues = signatorymaintenanceform.getValues();
		formValues.ideor = eorCmb.getValue();
		signatorymaintenanceform.setValues(formValues);
		//Mixin - function to save the form
		 this.saveForm(btn);
		 //this.submitFormDetails(btn,Helper.CREATE_OPERATION,Helper.SAVING_MSG,Helper.SAVED_MSG,formValues);
	}
});
