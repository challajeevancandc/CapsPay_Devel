/**
 * Admin's setup - FeeType detail view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.feetype.FeeTypeController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.setup-feetype-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh
	 * functionality on respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	
	// For Overhead type combo store
	onOverheadTypeViewRender : function() {
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		var store = this.getStore('overheadTypeList');
		// load cost group combo based on eor selection header combo
		Helper.getStoreRecordsBasedUponId(store, eorCmb);
	},
	// Saving/Updating the form
	onSaveBtnClick : function(btn) {
		debugger;
		this.currentForm = this.lookupReference('feeTypeForm');
		this.currentGrid = this.lookupReference('feeTypeGrid');
		var formFieldValues = this.currentForm.getValues();
		
		var feeWorkersCompensation = this.lookupReference('feeTypeWCompForm').getValues();
		
		var itemSelectorField = this.lookupReference('itemSelectorField').getValue();
		Ext.apply(itemSelectorField,feeWorkersCompensation);
		
		var feeWorkersCompensationDtoList = [];
		feeWorkersCompensationDtoList.push(itemSelectorField);
		
		formFieldValues.feeWorkersCompensationDtoList = feeWorkersCompensationDtoList;
		
		if(this.currentForm.isValid()) {
//		if(this.currentForm.isValid() && this.isFeeTypeValid(this.lookupReference('cbBasedOnWcomp'),this.lookupReference('cmbWCompType1'))){
			// update the record
			if (formFieldValues.feeTypeId != null && formFieldValues.feeTypeId != '') { 
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
			} else { // new record saving
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
			}
		}
	},
	
	isFeeTypeValid : function(cbBasedOnWcomp, cmbWCompType1) {
		if(cbBasedOnWcomp.getValue() && cmbWCompType1.getValue() == null) {
			Helper.showMessage('Error','You must select at least one WComp code',null,Ext.MessageBox.ERROR);
			cmbWCompType1.focus();
			return false;
		}
		return true;
	}
});
