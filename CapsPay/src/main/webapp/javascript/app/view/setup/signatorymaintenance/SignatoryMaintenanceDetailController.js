/**
 * view controller of setup's SignatoryMaintenance detail view
 * @author svangara
 */

Ext.define('CapsPay.view.setup.signatorymaintenance.SignatoryMaintenanceDetailController', {
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh
	 * functionality on respective button click in current view
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.setupsignatorymaintenanceviewctrl',
	
	initViewModel:function(viewModel){
		var store=viewModel.getStore('setupSignatoryMaintenance');
		var eorCmb=Ext.ComponentQuery.query('#eorListCmbId')[0];
		if(eorCmb){
			store.getProxy().setExtraParams({'ideor' : eorCmb.getValue()});
			store.load();
		}
		
	},
	
	onSaveBtnClick : function(btn) {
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
	/*,
	// Deleting the form
	onDeleteBtnClick : function(btn) {
		debugger;
		this.currentGrid=this.lookupReference(this.getView().gridReference);
		this.currentForm = this.lookupReference(this.getView().formReference);
		var eorCmb = Ext.ComponentQuery.query('#eorListCmbId')[0];
		var formFieldValues = this.currentForm.getValues();
		formFieldValues.ideor = eorCmb.getValue();
		this.deleteFormDetails(this.lookupReference(this.getView().gridReference),
				this.currentForm, formFieldValues);
	}*/
});
