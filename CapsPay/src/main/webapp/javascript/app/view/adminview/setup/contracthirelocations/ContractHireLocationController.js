/**
 * set up contract hire locations detail view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.contracthirelocations.ContractHireLocationController',
{
	extend : 'Ext.app.ViewController',
	alias : 'controller.setup-contracthirelocations-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh
	 * functionality on respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	onHireLocationNameSelect : function(field, newValue,oldValue) {
		this.lookupReference('hireLocationCode').setValue(field.getValue());
	},
	onContractSelect : function(cmb, rec, eOpts){
		var store = this.getStore('setupContractHireLocationsList');
		// reload records based upon id selection
		Helper.getStoreRecordsBasedUponId(store, cmb);
		// Searching the save button
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', this.getView())[0];
		if (saveBtn) {
			// enabling save button
			saveBtn.setDisabled(false);
		}
	
	},
	// used this viewmodel initialization function to disable
	// the save
	// button when
	// viewmodel is
	// initializing
	initViewModel : function(viewModel) {
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', this.getView())[0];
		if (saveBtn != undefined){
			saveBtn.setDisabled(true);
		}
	},
	
	onContractHireLocationSelect : function (){
		
	}
	

});
