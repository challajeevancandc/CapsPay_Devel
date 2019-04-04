/**
 * view controller of setup's contract-union-benefitgroup detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.contractunionbenefits.ContractUnionBenefitController', {
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on respective button click
	 */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	alias : 'controller.setup-contractunionbenefit-viewctrl',

	onBenefitGroupSelect : function(field, newValue, oldValue) {
		if (field.getSelectedRecord()) {
			this.lookupReference('descriptionDisplayField').setValue(field.getSelectedRecord().get('description'));
		}
	},

	onContractSelect : function(cmb, rec, eOpts) {
		var me = this;
		var contractNameCmb = me.lookupReference('contractNameCombo');
		var unionLocalStore = me.getStore('contractUnionComboListByContractId');

		if (contractNameCmb.getValue()) {
			// To populate Union Local Combo based on contractID
			unionLocalStore.getProxy().setExtraParams({
				'contractId' : contractNameCmb.getValue()
			});
			unionLocalStore.load(function(records, operation, success) {
				if (success) {
					// clear store of grid
					me.getStore('setupContractUnionBenefitList').removeAll();
					// reset form value
					me.lookupReference('contractUnionBenefitForm').reset();
					if (records.length > 0) {
						me.lookupReference('unionLocalCombo').select(unionLocalStore.first().data.contractUnionId);
						me.lookupReference('unionLocalCombo').fireEvent('select');
					}
				}
			});
		}
	},

	onRefreshBtnClick : function(btn) {
		var me = this;
		me.reloadGrid(me.lookupReference('contractUnionBenefitGrid'), me.lookupReference('contractUnionBenefitForm'));
	},

	onUnionLocalSelect : function(cmb, rec, eOpts) {
		var contractUnionCmb = this.lookupReference('unionLocalCombo');
		var contractUnionBenefitStore = this.getStore('setupContractUnionBenefitList');
		// clear store of grid
		contractUnionBenefitStore.removeAll();
		// reset form value
		this.lookupReference('contractUnionBenefitForm').reset();
		if (contractUnionCmb.getValue()) {
			// To populate Contract Union Benefit List based on UnionLocalId
			contractUnionBenefitStore.getProxy().setExtraParams({
				'contractUnionId' : contractUnionCmb.getValue()
			});
			contractUnionBenefitStore.load();

			// Searching the save button
			var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', cmb.up('tabpanel').getActiveTab())[0];
			if (saveBtn) {
				// enabling save button
				saveBtn.setDisabled(false);
			}
		}
	},

	// saving/updating the form
	onSaveBtnClick : function(btn) {
		this.currentForm = this.lookupReference('contractUnionBenefitForm');
		this.currentGrid = this.lookupReference('contractUnionBenefitGrid');
		var contractUnionCmb = this.lookupReference('unionLocalCombo');
		var formFieldValues = this.currentForm.getValues();
		formFieldValues.contractUnionId = contractUnionCmb.getValue();
		formFieldValues.xmlContractTypeId = this.lookupReference('xmlContractTypeCmb').getValue();
		formFieldValues.xmlContractTypeName = this.lookupReference('xmlContractTypeCmb').getRawValue();
		var benefitGroupCmb = this.lookupReference('benefitGroupCombo').getRawValue();
		console.log(benefitGroupCmb);
		if ((benefitGroupCmb == "SAGPPHP" || benefitGroupCmb == "AFTRA")) {
			if (Ext.isEmpty(this.lookupReference('xmlContractTypeCmb').getValue())) {
				console.log("Inside validation");
				Helper.showMessage("Error", "'XML CONTRACT TYPE' must be chosen for SAGPPHP or AFTRA benefit group", null, Ext.MessageBox.ERROR);
				return false;
			}
		}
		
		//if(this.isValidContent) {
			// update the record
			if (formFieldValues.contractUnionBenefitId != null && formFieldValues.contractUnionBenefitId != '') {
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
			} else { // new record saving
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
			}
		//}


	},
	isValidContent : function() {
		var me = this;
		var benefitGroupCmb = me.lookupReference('benefitGroupCombo').getRawValue();
		if ((benefitGroupCmb == "SAGPPHP" || benefitGroupCmb == "AFTRA")) {
			console.log("DDDD : " + me.lookupReference('xmlContractTypeCmb').getValue());
			if (Ext.isEmpty(me.lookupReference('xmlContractTypeCmb').getValue())) {
				Helper.showMessage("Error", "'XML CONTRACT TYPE' must be chosen for SAGPPHP or AFTRA benefit group", null, Ext.MessageBox.ERROR);
				return false;
			}
		}
		return true;
	},
	// used this viewmodel initialization function to disable the save
	// button when viewmodel is initializing
	initViewModel : function(viewModel) {
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', this.getView())[0];
		if (saveBtn != undefined)
			saveBtn.setDisabled(true);
	}
});
