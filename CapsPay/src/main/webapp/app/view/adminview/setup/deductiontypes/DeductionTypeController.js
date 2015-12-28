/**
 * Admin's setup - DeductionType detail view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.deductiontypes.DeductionTypeController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.setup-deductiontype-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh
	 * functionality on respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ] ,
	
	onDeductionClassSelect : function(cmb, rec, eOpts){
		var me = this;
		me.resetFormFields(me.lookupReference('deductionTypeForm'));
		var store = this.getStore('setupDeductionTypeList');
		// load contract hire location list based upon contract id
		Helper.getStoreRecordsBasedUponId(store, cmb);
	},
	
	onUnionDeductionChecked : function(checkbox, newValue, oldValue, eOpts) {
		if (newValue) {
			this.lookupReference('cbIsAllowForBatch').setValue(false);
			this.lookupReference('cbIsAllowForTc').setValue(false);
		}

	},
	
	// Refreshing the grid data
	onRefreshBtnClick : function(btn) {
		if(this.lookupReference('gridDeductionClassCmb').getRawValue().trim() == "") {
			var gridStore = this.lookupReference('deductionTypeGrid').getStore();
			gridStore.getProxy().setExtraParams({});
		}
		this.reloadGrid(this.lookupReference(this.getView().gridReference),	this.lookupReference(this.getView().formReference));
	},
	
	//saving/updating the form
	onSaveBtnClick : function(btn) {
		this.currentForm = this.lookupReference('deductionTypeForm');
		this.currentGrid = this.lookupReference('deductionTypeGrid');
		var formFieldValues = this.currentForm.getValues();
		formFieldValues.deductionClass = this.lookupReference('deductionClassCmb').getRawValue();
		// update the record
		if (formFieldValues.deductionTypeId != null && formFieldValues.deductionTypeId != '') { 
			this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
		} else { // new record saving
			this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
		}
	
	}
});
