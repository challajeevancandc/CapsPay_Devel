/**
* view controller of system's location view
* @author kshahu
*/

Ext.define('CapsPay.view.adminview.system.location.LocationController', {
    extend: 'Ext.app.ViewController',
    /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
    mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
    alias: 'controller.system-location-viewctrl',
    onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			var me = this;
			//Getting the current form object
			me.currentForm = me.lookupReference('locationForm');
			me.getStore('stateComboList').filter('iso' , selectedRecord.get('country'));
			// load record in form
			me.currentForm.loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			me.enableButtonsOnRecordSelection(me.currentForm);
		}
	},
    afterViewRender : function(){
		var me = this;
		var stateStore = me.getStore('stateComboList');
		stateStore.filter('iso' , 'US');
	},
	
	onCountrySelect : function(cmb, rec, eOpts) {
		var me = this;
		var countryCombo = me.lookupReference('countryCombo');
		me.lookupReference('countryCombo').clearValue();
		var stateStore = me.getStore('stateComboList');
		if (countryCombo.getValue()) {
			stateStore.filter('iso' , countryCombo.getValue());
		}
	},
	//saving/updating the form
	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('locationForm');
		me.currentGrid = me.lookupReference('locationGrid');
		var formFieldValues = me.currentForm.getValues();
		if(me.currentForm.isValid() && Validation.isValidZipCode(me.lookupReference('countryCombo'), me.lookupReference('stateCombo'), me.lookupReference('txtZip'))){
			// update the record
			if (formFieldValues.locationId != 0) { 
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
			}
		}
	},
	onClearBtnClick : function(btn) {
		var me = this;
		me.resetFormFields(me.lookupReference('locationForm'));
		me.getStore('stateComboList').filter('iso' , 'US');
	},
	
	// Refreshing the grid data
	onRefreshBtnClick : function(btn) {
		var me = this;
		me.reloadGrid(me.lookupReference('locationGrid'), me.lookupReference('locationForm'));
		me.getStore('stateComboList').filter('iso' , 'US');
	}
});
