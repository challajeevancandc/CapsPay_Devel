/**
 * view controller of setup's office detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.offices.OfficeController', {
	extend : 'Ext.app.ViewController',
	/* this mixin provides the save/delete/update/clear/refresh functionality on respective button click */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	alias : 'controller.setup-office-viewctrl',

	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			var me = this;
			// Getting the current form object
			me.currentForm = me.lookupReference('officeForm');
			me.getStore('stateComboList').filter('iso', selectedRecord.get('country'));
			// load record in form
			me.currentForm.loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			me.enableButtonsOnRecordSelection(me.currentForm);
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
		me.currentForm = me.lookupReference('officeForm');
		var formFieldValues = me.currentForm.getValues();
		if (this.currentForm.isValid() && Validation.isValidZipCode(me.lookupReference('countryCombo'), me.lookupReference('stateCombo'), me.lookupReference('txtZip'))) {
			if (formFieldValues.officeId != null && formFieldValues.officeId != '') { // update the record
				me.saveFormDetails(me.lookupReference('officeGrid'), me.currentForm, formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.lookupReference('officeGrid'), me.currentForm, formFieldValues, false);
			}
		}
	},
	onClearBtnClick : function(btn) {
		var me = this;
		me.resetFormFields(me.lookupReference('officeForm'));
		me.getStore('stateComboList').filter('iso', 'US');
	},

	// Refreshing the grid data
	onRefreshBtnClick : function(btn) {
		var me = this;
		me.reloadGrid(me.lookupReference('officeGrid'), me.lookupReference('officeForm'));
		me.getStore('stateComboList').filter('iso', 'US');
	}
});
