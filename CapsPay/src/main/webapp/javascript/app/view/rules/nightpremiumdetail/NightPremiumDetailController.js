/**
 * Admin's rules - Night Premium detail view controller
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.rules.nightpremiumdetail.NightPremiumDetailController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.rules-nightpremiumdetail-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	
	onNightPremiumSelect : function(cmb, rec, eOpts) {
		// reload Night Premium Detail list based upon idNightPremium
		var store = this.getStore('nightPremiumDetailList');
		if (cmb) {
			store.getProxy().setExtraParams({
				'idnightPremium' : cmb.getValue()
			});
			store.load();
		}
		
		// Searching the save button
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]',
				this.getView())[0];
		if (saveBtn) {
			// enabling save button
			saveBtn.setDisabled(false);
		}
	},

//	// overriding save functionality
//	onSaveBtnClick : function(btn) {
//		this.currentForm = this.lookupReference('eorSuiForm');
//		var eorCmb = Ext.ComponentQuery.query('#eorListCmbId')[0];
//		var formFieldValues = this.currentForm.getValues();
//		formFieldValues.year = this
//				.lookupReference('gridEorSuiYearCmb').getValue();
//		formFieldValues.ideor = eorCmb.getValue();
//		// Mixin - function to save the form
//		if (formFieldValues.id != null && formFieldValues.id != '') { // update the record
//			this.saveFormDetails(this.lookupReference('eorSuiGrid'),
//					this.currentForm, formFieldValues, true);
//		} else { // new record saving
//			this.saveFormDetails(this.lookupReference('eorSuiGrid'),
//					this.currentForm, formFieldValues, false);
//		}
//	},
	/*
	 * used this viewmodel initialization function to disable the save
	 * button when viewmodel is initializing
	 */
	initViewModel : function(viewModel) {
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]',
				this.getView())[0];
		if (saveBtn != undefined)
			saveBtn.setDisabled(true);
	},

});
