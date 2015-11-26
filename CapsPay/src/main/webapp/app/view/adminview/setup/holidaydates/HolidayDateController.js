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
		var me = this;
		if (field.getSelectedRecord()) {
			me.lookupReference('txtHolidayName').setValue(field.getSelectedRecord().get('holidayName'));
		}
	},
	
	onHolidayYearSelect : function(cmb, rec, eOpts) {
		var me = this;
		// reload records based upon id selection
		//Helper.getStoreRecordsBasedUponId(store, cmb);
		me.resetFormFields(me.lookupReference('holidayDateForm'));
		var selectedHolidayYear = me.lookupReference('gridHolidayYearCmb').getValue();
		var store = me.getStore('setupHolidayDatesList');
		store.getProxy().setExtraParams({
			'year' : selectedHolidayYear,
			'isCopyPreviousYear' : false
		});
		store.load();
		// me.lookupReference('relatedContractId').setValue(selectedContractId);
		// Searching the save button
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', cmb.up('tabpanel').getActiveTab())[0];
		if (saveBtn) {
			// enabling save button
			saveBtn.setDisabled(false);
		}
	},
	
	onCopyPrevYearBtnClick : function() {
		var me = this;
		//copyPreviousYear
		var selectedHolidayYear = me.lookupReference('gridHolidayYearCmb').getValue();
		var store = me.getStore('setupHolidayDatesList');
		store.getProxy().setExtraParams({
			'year' : selectedHolidayYear,
			'isCopyPreviousYear' : true
		});
		store.load();
	},
	// Refreshing the grid data
	onRefreshBtnClick : function(btn) {
		var me = this;
		var selectedHolidayYear = me.lookupReference('gridHolidayYearCmb').getValue();
		if (me.lookupReference('gridHolidayYearCmb').getRawValue().trim() == "") {
			var gridStore = me.lookupReference('holidayDateGrid').getStore();
			gridStore.getProxy().setExtraParams({
				'isCopyPreviousYear' : false
			});
			gridStore.load();
		} else {
			var gridStore = me.lookupReference('holidayDateGrid').getStore();
			gridStore.getProxy().setExtraParams({
				'year' : selectedHolidayYear,
				'isCopyPreviousYear' : false
			});
			gridStore.load();
		}
	},
	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('holidayDateForm');
		me.currentGrid = me.lookupReference('holidayDateGrid');
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.holidayOrder = me.lookupReference('holidayDefinitionCmb').getSelectedRecord().get('holidayOrder');
		// update the record
		if (formFieldValues.holidayDateId != null && formFieldValues.holidayDateId != '') { 
			me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
		} else { // new record saving
			me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
		}
	},
	// used this viewmodel initialization function to disable the save button
	// when viewmodel is initializing
	initViewModel : function(viewModel) {
		var me = this;
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', me.getView())[0];
		if (saveBtn != undefined) {
			saveBtn.setDisabled(true);
		}
	}

});
