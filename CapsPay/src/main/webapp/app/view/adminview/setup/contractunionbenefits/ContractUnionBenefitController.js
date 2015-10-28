/**
 * view controller of setup's contract-union-benefitgroup detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.contractunionbenefits.ContractUnionBenefitController',
{
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh
	 * functionality on respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.setup-contractunionbenefit-viewctrl',
	
	onBenefitGroupSelect : function(field, newValue, oldValue) {
		if (field.getSelectedRecord()) {
			this.lookupReference('descriptionDisplayField').setValue(field.getSelectedRecord().get('description'));
		}
	},

	onContractSelect : function(cmb, rec, eOpts) {
		debugger;
		var contractNameCmb = this.lookupReference('contractNameCombo');
		var unionLocalStore = this.getStore('contractUnionComboListByContractId');
		
		if (contractNameCmb.getValue()) {
			// To populate Union Local Combo based on contractID
			unionLocalStore.getProxy().setExtraParams({
				'contractId' : contractNameCmb.getValue()
			});
			unionLocalStore.load();
		}
	},
	

	onUnionLocalSelect : function(cmb, rec, eOpts) {
	debugger;
	var contractUnionCmb = this.lookupReference('unionLocalCombo');
	var contractUnionBenefitStore = this.getStore('setupContractUnionBenefitList');
	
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

	//saving/updating the form
	onSaveBtnClick : function(btn) {
		this.currentForm = this.lookupReference('contractUnionBenefitForm');
		this.currentGrid = this.lookupReference('contractUnionBenefitGrid');
		var contractUnionCmb = this.lookupReference('unionLocalCombo');
		var formFieldValues = this.currentForm.getValues();
		formFieldValues.contractUnionId = contractUnionCmb.getValue();
		// update the record
		if (formFieldValues.contractUnionBenefitId != null && formFieldValues.contractUnionBenefitId != '') { 
			this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
		} else { // new record saving
			this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
		}
	
	},

	// used this viewmodel initialization function to disable the save
	// button when viewmodel is initializing
	initViewModel : function(viewModel) {
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', this.getView())[0];
		if (saveBtn != undefined)
			saveBtn.setDisabled(true);
	}
});
