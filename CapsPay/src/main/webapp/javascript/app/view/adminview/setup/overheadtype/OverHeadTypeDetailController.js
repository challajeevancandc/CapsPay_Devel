/**
 * Admin's setup - Over Head Type detail view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.overheadtype.OverHeadTypeDetailController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.setup-overheadtypedetail-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh
	 * functionality on respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],

	initViewModel : function(viewModel) {
		var store = viewModel.getStore('setupOverheadTypeList');
		var eorCmb = Ext.ComponentQuery.query('#cmbHeaderEorListId')[0];
		if (eorCmb) {
			store.getProxy().setExtraParams({
				'ideor' : eorCmb.getValue()
			});
			store.load();
		}

	},
	onSaveBtnClick : function(btn) {
		this.currentForm = this.lookupReference(this.getView().formReference);
		var eorCmb = Ext.ComponentQuery.query('#cmbHeaderEorListId')[0];
		var formFieldValues = this.currentForm.getValues();
		formFieldValues.ideor = eorCmb.getValue();
		//Mixin - function to save the form
		if (formFieldValues.id != null && formFieldValues.id != '') { // update the record
			this.saveFormDetails(this
					.lookupReference(this.getView().gridReference),
					this.currentForm, formFieldValues, true);
		} else { // new record saving
			this.saveFormDetails(this
					.lookupReference(this.getView().gridReference),
					this.currentForm, formFieldValues, false);
		}
	}
});
