/**
 * set up holiday date detail view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.holidaydates.HolidayDateDetailController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.setup-holidaydatedetail-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],

	onHolidaySelect : function(field, newValue, oldValue) {
		this.lookupReference('holidayDescriptionCmb').setValue(
				field.getSelectedRecord().get('holidayName'));
	},
	
	onHolidayYearSelect : function(cmb, rec, eOpts) {
		var store = this.getStore('setupHolidayDatesList');
		// reload records based upon id selection
		Helper.getStoreRecordsBasedUponId(store, cmb);
		var selectedHolidayYear = this.lookupReference('gridHolidayYearCmb')
				.getValue();
		// this.lookupReference('relatedContractId').setValue(selectedContractId);
		// Searching the save button
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', cmb.up(
				'tabpanel').getActiveTab())[0];
		if (saveBtn) {
			// enabling save button
			saveBtn.setDisabled(false);
		}
	},
	// used this viewmodel initialization function to disable the save button
	// when viewmodel is initializing
	initViewModel : function(viewModel) {
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', this
				.getView())[0];
		if (saveBtn != undefined)
			saveBtn.setDisabled(true);
	}

});
