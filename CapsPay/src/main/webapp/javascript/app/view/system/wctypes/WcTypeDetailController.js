/**
 * view controller of system's W/c Type view
 * @author svangara
 */

Ext.define('CapsPay.view.system.wctypes.WcTypeDetailController', {
	extend : 'Ext.app.ViewController',
	/*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
	mixins : [ 'CapsPay.util.CommonToolbarFn' ],
	alias : 'controller.wctypeviewctrl',
	onWcTypeSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			//Getting the form Object
			var wctypeForm = this.lookupReference('wctypeform');
			wctypeForm.loadRecord(selectedRecord);
			//calling this mixin function to enable the toolbar buttons like save/delete/duplicate
			this.enableButtonsOnRecordSelection(wctypeForm);
		}
	},

	onWcTypeContractTypeSelect : function(cmb, rec, eOpts) {
		var store = this.getStore('systemWcTypeList');
		//reload records based upon id selection
		Helper.getStoreRecordsBasedUponId(store, cmb);
	},

	onSaveBtnClick : function(btn) {
		var wctypeForm = this.lookupReference('wctypeform').getForm();
		var formValues = wctypeForm.getValues();
		formValues.contractType = this.lookupReference('wcTypeContractType').getValue();
		wctypeForm.setValues(formValues);
		//Mixin - function to save the form
		this.saveForm(btn);
	}
	
});
