/**
 * set up holiday date detail view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.holidaydates.HolidayDateController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.setup-holidaydate-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],

	onHolidaySelect : function(field, newValue, oldValue) {
		if (field.getSelectedRecord()) {
			this.lookupReference('txtHolidayName').setValue(field.getSelectedRecord().get('holidayName'));
		}
	},
	
	onHolidayYearSelect : function(cmb, rec, eOpts) {
		var store = this.getStore('setupHolidayDatesList');
		// reload records based upon id selection
		//Helper.getStoreRecordsBasedUponId(store, cmb);
		var selectedHolidayYear = this.lookupReference('gridHolidayYearCmb').getValue();
		var store = this.getStore('setupHolidayDatesList');
		store.getProxy().setExtraParams({
			'year' : selectedHolidayYear,
			'isCopyPreviousYear' : false
		});
		store.load();
		// this.lookupReference('relatedContractId').setValue(selectedContractId);
		// Searching the save button
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', cmb.up('tabpanel').getActiveTab())[0];
		if (saveBtn) {
			// enabling save button
			saveBtn.setDisabled(false);
		}
	},
	
	onCopyPrevYearBtnClick : function() {
		//copyPreviousYear
		var selectedHolidayYear = this.lookupReference('gridHolidayYearCmb').getValue();
		var store = this.getStore('setupHolidayDatesList');
		store.getProxy().setExtraParams({
			'year' : selectedHolidayYear,
			'isCopyPreviousYear' : true
		});
		store.load();
	},
	// Refreshing the grid data
	onRefreshBtnClick : function(btn) {
		if(this.lookupReference('holidayDefinitionCmb').getRawValue().trim() == "") {
			var gridStore = this.lookupReference('holidayDateGrid').getStore();
			gridStore.getProxy().setExtraParams({});
		}
		this.reloadGrid(this.lookupReference(this.getView().gridReference),	this.lookupReference(this.getView().formReference));
	},
	onSaveBtnClick : function(btn) {
		this.currentForm = this.lookupReference('holidayDateForm');
		this.currentGrid = this.lookupReference('holidayDateGrid');
		var formFieldValues = this.currentForm.getValues();
		formFieldValues.holidayOrder = this.lookupReference('holidayDefinitionCmb').getSelectedRecord().get('holidayOrder');
		// update the record
		if (formFieldValues.holidayDateId != null && formFieldValues.holidayDateId != '') { 
			this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
		} else { // new record saving
			this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
		}
	
	},
	
	// used this viewmodel initialization function to disable the save button
	// when viewmodel is initializing
	initViewModel : function(viewModel) {
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', this.getView())[0];
		if (saveBtn != undefined) {
			saveBtn.setDisabled(true);
		}
	}

});
