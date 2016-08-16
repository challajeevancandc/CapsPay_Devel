/**
 * Eor - Eor maintenance detail ViewController.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.eor.eormaintenance.EorMaintenanceController', {
	extend : 'Ext.app.ViewController',
	/* this mixin provides the save/delete/update/clear/refresh functionality on respective button click */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	alias : 'controller.eor-maintenance-viewctrl',
	// Overiding the mixin function to provide diferent functionality

	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			var me = this;
			// Getting the current form object
			me.currentForm = me.lookupReference('eorMaintenanceForm');
			me.getStore('stateComboList').filter('iso', selectedRecord.get('country'));
			// load record in form
			me.currentForm.loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			me.enableButtonsOnRecordSelection(me.currentForm);

			// Load effective dated rows combo store
			var eorStatusList = me.getStore('eorStatusList');
			eorStatusList.getProxy().setExtraParams({
				eorId : selectedRecord.get('eorId')
			});
			eorStatusList.load();
			var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', me.getView())[0];
			if (saveBtn) {
				// enabling save button
				saveBtn.setDisabled(false);
			}
		}
	},

	afterViewRender : function() {
		var me = this;
		var stateStore = me.getStore('stateComboList');
		stateStore.filter('iso', 'US');
	},

	onCountrySelect : function(cmb, rec, eOpts) {
		var me = this;
		var countryCombo = me.lookupReference('countryCombo');
		me.lookupReference('stateCombo').clearValue();
		var stateStore = me.getStore('stateComboList');
		if (countryCombo.getValue()) {
			stateStore.filter('iso', countryCombo.getValue());
		}
	},
	// Saving/Updating the form
	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('eorMaintenanceForm');
		me.currentGrid = me.lookupReference('eorMaintenanceGrid');
		var formFieldValues = me.currentForm.getValues();
		if (me.currentForm.isValid() && Validation.isValidZipCode(me.lookupReference('countryCombo'), me.lookupReference('stateCombo'), me.lookupReference('txtZip'))) {
			// update the record
			if (formFieldValues.eorId != null && formFieldValues.eorId != '') {
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
			} /*
				 * else { // new record saving me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false); }
				 */
		}
	},

	onClearBtnClick : function(btn) {
		var me = this;
		me.getStore('eorStatusList').removeAll();
		me.resetFormFields(me.lookupReference('eorMaintenanceForm'));
		me.getStore('stateComboList').filter('iso', 'US');
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', me.getView())[0];
		if (saveBtn) {
			// enabling save button
			saveBtn.setDisabled(true);
		}
	},

	// Refreshing the grid data
	onRefreshBtnClick : function(btn) {
		var me = this;
		me.getStore('eorStatusList').removeAll();
		me.reloadGrid(me.lookupReference('eorMaintenanceGrid'), me.lookupReference('eorMaintenanceForm'));
		me.getStore('stateComboList').filter('iso', 'US');
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', me.getView())[0];
		if (saveBtn) {
			// enabling save button
			saveBtn.setDisabled(true);
		}
	},

	initViewModel : function(viewModel) {
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', this.getView())[0];
		if (saveBtn != undefined)
			saveBtn.setDisabled(true);
	}

});
