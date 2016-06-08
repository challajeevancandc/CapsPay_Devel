/**
 * Admin's rules - Night Premium detail view controller
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.nightpremiumdetail.NightPremiumDetailController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.rules-nightpremiumdetail-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	
	// On Selecting Night Premium
	onNightPremiumSelect : function(combo, rec, eOpts) {
		var me = this;
		me.resetFormFields(me.lookupReference('nightPremiumDetailForm'));
		var store = me.getStore('nightPremiumDetailList');
		store.getProxy().setExtraParams({
			nightPremiumId : combo.getValue()
		});
		store.load();
		// Searching the save button
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', me.getView())[0];
		if (saveBtn) {
			// enabling save button
			saveBtn.setDisabled(false);
		}
	},

	// overriding save functionality
	onSaveBtnClick : function(btn) {
		this.currentForm = this.lookupReference('nightPremiumDetailForm');
		this.currentGrid = this.lookupReference('nightPremiumDetailGrid');
		var formFieldValues = this.currentForm.getValues();
		formFieldValues.nightPremiumId = this.lookupReference('cmbNightPremiumGrid').getValue();
		// Mixin - function to save the form
		if(this.isValidContent() && this.currentForm.isValid()) {
			if (formFieldValues.nightPremiumDetailId != null && formFieldValues.nightPremiumDetailId != '') { // update the record
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
			} else { // new record saving
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
			}
		}
	},
	/* function to provide the duplicate functionality */
	onDuplicateBtnClick : function(btn) {
		var me = this;
		var contractForm = me.lookupReference('nightPremiumDetailForm').getForm();
		var formValues = contractForm.getValues();
		formValues.nightPremiumId = me.lookupReference('cmbNightPremiumGrid').getValue();
		formValues.nightPremiumDetailId = null;
		// code to copy record
		me.showConfirmation('Confirm that you want to duplicate this row?', 'Confirm',Helper.DUPLICATE_OPERATION,
				this.lookupReference('nightPremiumDetailGrid'),contractForm, formValues);
	},
	
	// Refreshing the grid data
	onRefreshBtnClick : function(btn) {
		var me = this;
		me.lookupReference('cmbNightPremiumGrid').getStore().load();
		me.reloadGrid(me.lookupReference('nightPremiumDetailGrid'), me.lookupReference('nightPremiumDetailForm'));
	},
	
	isValidContent : function() {
		var premiumPercentageField = this.lookupReference('premiumPercentageField');
		var workDayStartBeginField = this.lookupReference('workDayStartBeginField');
		var workDayStartEndField = this.lookupReference('workDayStartEndField');
		var calledToWorkBeginField = this.lookupReference('calledToWorkBeginField');
		var calledToWorkEndField = this.lookupReference('calledToWorkEndField');
		var payOn1xOnlyCheckBox = this.lookupReference('payOn1xOnlyCheckBox');
		var payAt1xOnlyCheckBox = this.lookupReference('payAt1xOnlyCheckBox');
		
		if((payOn1xOnlyCheckBox.getValue() == 1) && (payAt1xOnlyCheckBox.getValue() == 1)) {
			Helper.showMessage('Error','You can only check either Pay on 1X or Pay at 1X.',null,Ext.MessageBox.ERROR);
			payOn1xOnlyCheckBox.focus();
			return false;
		}
		
		if((parseFloat(calledToWorkBeginField.getValue() == 0)) && 
				(parseFloat(calledToWorkEndField.getValue() == 0)) &&
				(parseFloat(workDayStartBeginField.getValue() == 0))&&
				(parseFloat(workDayStartEndField.getValue() == 0))) {
			Helper.showMessage('Error','You must enter a least one Non-Zero value in either the Called To or Work Day Bands.',null,Ext.MessageBox.ERROR);
			calledToWorkEndField.focus();
			return false;
		}
		
		if((parseFloat(calledToWorkEndField.getValue()) != 0) && (parseFloat(calledToWorkBeginField.getValue()) >= parseFloat(calledToWorkEndField.getValue()))) {
			Helper.showMessage('Error','If entered Called To Work End must be greater than Called To Work Begin',null,Ext.MessageBox.ERROR);
			calledToWorkEndField.focus();
			return false;
		}
		
		if(parseFloat(workDayStartBeginField.getValue()) >= parseFloat(workDayStartEndField.getValue())) {
			Helper.showMessage('Error','Work Day Start End must be greater than Work Day Start Begin',null,Ext.MessageBox.ERROR);
			workDayStartEndField.focus();
			return false;
		}
		
		if(parseFloat(premiumPercentageField.getValue()) < 1) {
			Helper.showMessage('Error','You must enter a Premium Percentage > 0 percent',null,Ext.MessageBox.ERROR);
			premiumPercentageField.focus();
			return false;
		}
		return true;
	},
	
	/*
	 * used this viewmodel initialization function to disable the save
	 * button when viewmodel is initializing
	 */
	initViewModel : function(viewModel) {
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]',this.getView())[0];
		if (saveBtn != undefined)
			saveBtn.setDisabled(true);
	}
});
