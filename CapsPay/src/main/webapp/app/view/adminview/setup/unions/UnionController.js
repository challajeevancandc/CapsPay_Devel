/**
 * view controller of setup's union detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.unions.UnionController', {
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.setup-union-viewctrl',
	
	afterViewRender : function(){
		var me = this;
		var countryCombo = me.lookupReference('countryCombo');
		var stateStore = me.getStore('stateComboList');
		if (countryCombo.getValue()) {
			stateStore.filter('iso' , countryCombo.getValue());
		}
	},
	
	onCountrySelect : function(cmb, rec, eOpts) {
		var me = this;
		var countryCombo = me.lookupReference('countryCombo');
		var stateStore = me.getStore('stateComboList');
		if (countryCombo.getValue()) {
			stateStore.filter('iso' , countryCombo.getValue());
		}
	},
	 // Saving/Updating the form
	onSaveBtnClick : function(btn) {
		this.currentForm = this.lookupReference('unionForm');
		this.currentGrid = this.lookupReference('unionGrid');
		var formFieldValues = this.currentForm.getValues();
		if(this.currentForm.isValid() && Validation.isValidZipCode(this.lookupReference('countryCombo'),this.lookupReference('stateCombo'),this.lookupReference('zipField'))){
			if (formFieldValues.unionLocalId != null && formFieldValues.unionLocalId != '') { // update the record
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
			} else { // new record saving
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
			}
		}
	}
});
