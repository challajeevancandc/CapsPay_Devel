/**
 * Admin's setup - Contract Union Schedule Occupation scale detail viewcontroller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.contractunionscheduleoccupationscale.ContractUnionScheduleOccupationScaleController',
{
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh
	 * functionality on respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.setup-contractunionscheduleoccupationscale-viewctrl',

	onContractSelect : function(cmb, rec, eOpts) {
		this.resetViewFields();
		var contractNameCmb = this.lookupReference('gridContractNameCmb');
		var unionLocalStore = this.getStore('contractUnionComboListByContractId');
		
		if (contractNameCmb.getValue()) {
			// To populate Union Local Combo based on contractID
			unionLocalStore.getProxy().setExtraParams({
				'contractId' : contractNameCmb.getValue()
			});
			unionLocalStore.load();
		}
	},
	resetViewFields : function (){
		var unionLocalStore = this.getStore('contractUnionComboListByContractId');
		unionLocalStore.removeAll();
		this.lookupReference('gridContractUnoinLocalCmb').clearValue();
		this.lookupReference('gridContractUnoinLocalCmb').setValue('');
		var contractUnionScheduleStore = this.getStore('contractUnionScheduleComboListByUnionId');
		contractUnionScheduleStore.removeAll();
		this.lookupReference('gridContractUnoinScheduleCmb').clearValue();
		this.lookupReference('gridContractUnoinScheduleCmb').setValue('');
		var contractUnionScheduleOccupationStore = this.getStore('contractUnionScheduleOccupationComboListByScheduleId');
		contractUnionScheduleOccupationStore.removeAll();
		this.lookupReference('gridContractUnoinScheduleOccCmb').clearValue();
		this.lookupReference('gridContractUnoinScheduleOccCmb').setValue('');
		var contractUnionScheduleOccupationScaleStore = this.getStore('setupContractUnionScheduleOccupationScaleList');
		contractUnionScheduleOccupationScaleStore.removeAll();
		this.lookupReference('contractUnionScheduleOccupationScaleForm').reset();
		// Searching the save button
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', this.getView())[0];
		if (saveBtn) {
			//enabling save button
			saveBtn.setDisabled(true);
		}
		
	},
	onContractUnionLocalSelect : function(cmb, rec, eOpts) {
		var contractUnionCmb = this.lookupReference('gridContractUnoinLocalCmb');
		var contractUnionScheduleStore = this.getStore('contractUnionScheduleComboListByUnionId');
		contractUnionScheduleStore.removeAll();
		if (contractUnionCmb.getValue()) {
			// To populate Contract Union Schedule List based on UnionLocalId
			contractUnionScheduleStore.getProxy().setExtraParams({
				'contractUnionId' : contractUnionCmb.getValue()
			});
			contractUnionScheduleStore.load();
		}
	},
	onContractUnionLocalScheduleSelect : function(cmb, rec,eOpts) {
		var contractUnionScheduleCmb = this.lookupReference('gridContractUnoinScheduleCmb');
		var contractUnionScheduleOccStore = this.getStore('contractUnionScheduleOccupationComboListByScheduleId');
		var isUseScaleOTRate = rec.get('isUseScaleOTRate');
		var isPayProdFee = rec.get('isPayProdFee');
		if (contractUnionScheduleCmb.getValue()) {
			// To populate Contract Union Schedule Occupation List based on scheduleId
			contractUnionScheduleOccStore.getProxy().setExtraParams({
				'contractUnionScheduleId' : contractUnionScheduleCmb.getValue()
			});
			contractUnionScheduleOccStore.load();
		}
		if ((isUseScaleOTRate != null) && (isUseScaleOTRate == 1)) {
			this.lookupReference('nfHourlyScaleOtRate').enable();
			this.lookupReference('nfDistantHourlyScaleOtRate').enable();
		} else {
			this.lookupReference('nfHourlyScaleOtRate').disable();
			this.lookupReference('nfDistantHourlyScaleOtRate').disable();
		}
		if ((isPayProdFee != null) && (isPayProdFee == 1)) {
			this.lookupReference('nfDistantScaleProdFee').enable();
			this.lookupReference('nfScaleProdFee').enable();
			this.lookupReference('cmbScaleProdFeeUnits').enable();
		} else {
			this.lookupReference('nfDistantScaleProdFee').disable();
			this.lookupReference('nfScaleProdFee').disable();
			this.lookupReference('cmbScaleProdFeeUnits').disable();
		}
	},
	
	onContractUnionLocalScheduleOccCodeSelect : function(cmb, rec,eOpts) {
		var contractUnionScheduleOccCmb = this.lookupReference('gridContractUnoinScheduleOccCmb');
		var store = this.getStore('setupContractUnionScheduleOccupationScaleList');
		// populate Contract Union Schedule Occupation Scale list based upon Occ Code
		if (contractUnionScheduleOccCmb.getValue()) {
			// To populate Contract Union Schedule Occupation List based on scheduleId
			store.getProxy().setExtraParams({
				'contractUnionScheduleOccupationId' : contractUnionScheduleOccCmb.getValue()
			});
			store.load();
		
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
		this.currentForm = this.lookupReference('contractUnionScheduleOccupationScaleForm');
		this.currentGrid = this.lookupReference('contractUnionScheduleOccupationScaleGrid');
		var contractUnionScheduleOccCmb = this.lookupReference('gridContractUnoinScheduleOccCmb');
		var formFieldValues = this.currentForm.getValues();
		formFieldValues.contractUnionScheduleOccupationId = contractUnionScheduleOccCmb.getValue();
		// update the record
		if (formFieldValues.contractUnionScheduleOccupationScaleId != null && formFieldValues.contractUnionScheduleOccupationScaleId != '') { 
			this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
		} else { // new record saving
			this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
		}
	
	},
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			//Getting the current form object
			this.currentForm = this.lookupReference(this.getView().formReference);
			// load record in form
			this.currentForm.loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			this.enableButtonsOnRecordSelection(this.currentForm);
		}
	},
	enableButtonsOnRecordSelection : function(currentForm) {
		if (currentForm) {
			//Searching the delete button
			var deleteBtn = Ext.ComponentQuery.query('button[text="Delete"]', currentForm)[0];
			if (deleteBtn) {
				//enabling delete button
				deleteBtn.setDisabled(true);
			}
		}

	},
	// used this viewmodel initialization function to disable
	// the save
	// button when
	// viewmodel is
	// initializing
	initViewModel : function(viewModel) {
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', this.getView())[0];
		
		if (saveBtn != undefined) {
			saveBtn.setDisabled(true);
		}
	}
});
