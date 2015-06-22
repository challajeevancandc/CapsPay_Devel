/**
 * view controller of setup's contract-union detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.contractunions.ContractUnionDetailController', {
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFn' ],
	alias : 'controller.setupcontractunionviewctrl',
	onUnionSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			// Getting the form Object
			var contractUnionForm = this.lookupReference('contractunionform');
			contractUnionForm.loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar buttons like
			// save/delete/duplicate
			this.enableButtonsOnRecordSelection(contractUnionForm);
		}
	},
	onContractSelect : function(cmb, rec, eOpts) {
		var store = this.getStore('setupContractUnions');
		//reload records based upon id selection
		Helper.getStoreRecordsBasedUponId(store, cmb);
		var selectedContractId = this.lookupReference('gridContractUnionCmb')
				.getValue();
		//this.lookupReference('relatedContractId').setValue(selectedContractId);
		//Searching the save button
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', cmb.up(
				'tabpanel').getActiveTab())[0];
		if (saveBtn) {
			//enabling save button
			saveBtn.setDisabled(false);
		}
	},
	initViewModel : function(viewModel) { //used this viewmodel initialization function to disable the save button when viewmodel is initializing
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', this
				.getView())[0];
		if (saveBtn != undefined)
			saveBtn.setDisabled(true);
	}
});
