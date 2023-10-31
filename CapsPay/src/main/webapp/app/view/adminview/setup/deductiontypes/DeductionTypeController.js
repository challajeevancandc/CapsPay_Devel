/**
 * Admin's setup - DeductionType detail view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.deductiontypes.DeductionTypeController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.setup-deductiontype-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on respective button click
	 */
	mixins : ['CapsPay.util.CommonToolbarFunction'],

	
	initViewModel : function() {
		var me = this;
		if (!Permission.isUserAuthorized("PrDeductionType_W2_Code", null)) {
			me.lookupReference('deductionTypeClassCmb').disable();
		}
	},
	onDeductionClassSelect : function(cmb, rec, eOpts) {
		var me = this;
		me.resetFormFields(me.lookupReference('deductionTypeForm'));
		var store = me.getStore('setupDeductionTypeList');
		// load contract hire location list based upon contract id
		Helper.getStoreRecordsBasedUponId(store, cmb);
	},

	onUnionDeductionChecked : function(checkbox, newValue, oldValue, eOpts) {
		var me = this;
		if (newValue) {
			me.lookupReference('cbIsAllowForBatch').setValue(false);
			me.lookupReference('cbIsAllowForTc').setValue(false);
		}

	},

	// Refreshing the grid data
	onRefreshBtnClick : function(btn) {
		var me = this;
		if (me.lookupReference('gridDeductionClassCmb').getRawValue().trim() == "") {
			var gridStore = me.lookupReference('deductionTypeGrid').getStore();
			gridStore.getProxy().setExtraParams({});
		}
		
		me.reloadGrid(me.lookupReference('deductionTypeGrid'), me.lookupReference('deductionTypeForm'));
	},
	onFocus: function(field) {
        // Get the initial value when the field receives focus
        this.initialValue = field.getValue();
    },

 		onBlur : function(field) {
		// Get the updated value when the field loses focus
		var updatedValue = field.getValue();
 	if (this.initialValue !== updatedValue) {
		if (updatedValue >0 ) {
			Helper.showMessage('Warning', 'Important Note: This will override previously stored values for Cap amounts for every employee with this deduction type.', null, Ext.MessageBox.WARNING);
		}else{
			Helper.showMessage('Warning', 'Important Note: This will enable the Cap amount fields for editing and revert to previously stored amounts if applicable.', null, Ext.MessageBox.WARNING);
		}
		}
	},

	// saving/updating the form
	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('deductionTypeForm');
		me.currentGrid = me.lookupReference('deductionTypeGrid');
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.deductionClass = me.lookupReference('deductionClassCmb').getRawValue();
		formFieldValues.w2Code = me.lookupReference('deductionTypeClassCmb').getRawValue();
		// update the record
		if (formFieldValues.deductionTypeId != null && formFieldValues.deductionTypeId != '') {
			me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
		} else { // new record saving
			me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
		}

	}
});
