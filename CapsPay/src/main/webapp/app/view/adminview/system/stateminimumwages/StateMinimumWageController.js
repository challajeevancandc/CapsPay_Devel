/**
 * This is State Min Wage view controller
 * 
 * @author svangara
 */
Ext.define('CapsPay.view.adminview.system.stateminimumwages.StateMinimumWageController', {
	extend : 'Ext.app.ViewController',
	/* this mixin provides the save/delete/update/clear/refresh functionality on respective button click */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	alias : 'controller.system-stateminimumwage-viewctrl',

	// Saving/Updating the form
	onSaveBtnClick : function(btn) {
		this.currentForm = this.lookupReference('stateMinimumWageForm');
		this.currentGrid = this.lookupReference('stateMinimumWageGrid');
		var formFieldValues = this.currentForm.getValues();
		formFieldValues.locationCode = this.lookupReference('locationCmb').getRawValue();
		if (this.currentForm.isValid()) {
			if (formFieldValues.stateMinimumWageId != null && formFieldValues.stateMinimumWageId != '') { // update the record
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
			} else { // new record saving
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
			}
		}
	},
	onShowMostRecent : function() {
		var store = this.getStore('systemStateMinimumWage');
		var recentStore = this.getStore('systemStateMinimumWage');
		var isShowMostRecent = this.lookupReference('showMostRecent').text;
		this.lookupReference('showMostRecent').setText(isShowMostRecent == 'Show Most Recent' ? 'Show All' : 'Show Most Recent');
		if(isShowMostRecent == 'Show Most Recent'){
			recentStore.getProxy().setExtraParams({
				'isShowAll' : 0
			});
			recentStore.load();
		}else if(isShowMostRecent == 'Show All') {
			store.getProxy().setExtraParams({
				'isShowAll' : 1
			});
			store.load();
		}
	}
});
