/**
 * view controller of system's W/c Type view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.system.wctypes.WcTypeDetailController', {
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	// mixins : [ 'CapsPay.util.CommonToolbarFn' ],
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.wctypeviewctrl',

	// On Selecting contract type
	onWcTypeContractTypeSelect : function(cmb, rec, eOpts) {
		var store = this.getStore('systemWcTypeList');
		// reload records based upon id selection
		Helper.getStoreRecordsBasedUponId(store, cmb);
	},

	// overriding save functionality
	onSaveBtnClick : function(btn) {
		debugger;
		this.currentForm = this.lookupReference(this.getView().formReference);
		var formFieldValues = this.currentForm.getValues();
		formFieldValues.contractType = this.lookupReference(
				'wcTypeContractType').getValue();
		// Mixin - function to save the form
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
