/**
 * view controller of setup's contract-union-deduction detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.contractuniondeductions.ContractUnionDeductionController', {
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	requires:['CapsPay.view.adminview.setup.contractuniondeductions.DeductionVendorSearchWindow'],
	alias : 'controller.setup-contractuniondeduction-viewctrl',
	
	onDeductionTypeSelect : function(field, record, eOpts) {
		if (field.getSelectedRecord()) {
			this.lookupReference('descriptionDisplayField').setValue(field.getSelectedRecord().get('description'));
			this.lookupReference('hiddenBilling').setValue(field.getSelectedRecord().get('isBillableDeduction'));
			if (this.lookupReference('hiddenBilling').getValue() == 1) {
				this.lookupReference('dsfBillingDeduction').show();
				this.lookupReference('dsfEmpty').hide();
			} else {
				this.lookupReference('dsfBillingDeduction').hide();
				this.lookupReference('dsfEmpty').show();
			}
		}
		this.setDefaultValue(record);
	},
	setDefaultValue :  function(record){
		if(record.get('calculateBy') != undefined && record.get('calculateBy').toString().length > 0){
			this.lookupReference('calculateByField').setValue(record.get('calculateBy'));
		}
		if(record.get('calculateOn') != undefined && record.get('calculateOn').toString().length > 0){
			this.lookupReference('calculateOnField').setValue(record.get('calculateOn'));
		}
		if(record.get('calculateRate') != undefined && record.get('calculateRate').toString().length > 0){
			this.lookupReference('calculateRateField').setValue(record.get('calculateRate'));
		}
	},
	isActiveChecked : function(checkbox, newValue, oldValue, eOpts) {
		var me = this;
		if (newValue) {
			me.lookupReference('cmbInActiveReason').setDisabled(true);
			me.lookupReference('cmbInActiveReason').setValue("");
		} else {
			me.lookupReference('cmbInActiveReason').setDisabled(false);
			me.lookupReference('cmbInActiveReason').setValue("");
		}
	},
	onContractSelect : function(cmb, rec, eOpts) {
		var me = this;
		var contractNameCmb = me.lookupReference('gridContractNameCmb');
		var unionLocalStore = me.getStore('contractUnionComboListByContractId');
		unionLocalStore.removeAll();
		if (contractNameCmb.getValue()) {
			// To populate Union Local Combo based on contractID
			unionLocalStore.getProxy().setExtraParams({
				'contractId' : contractNameCmb.getValue()
			});
			unionLocalStore.load(function(records, operation, success){
				if(success) {
					//clear store of grid
					me.getStore('contractUnionDeductionList').removeAll();
					// reset form value
					me.lookupReference('contractUnionDeductionForm').reset();
					if(records.length > 0) {
						me.lookupReference('gridContractUnoinLocalCmb').select(unionLocalStore.first().data.contractUnionId);
						me.lookupReference('gridContractUnoinLocalCmb').fireEvent('select');
					}
				}
			});
		}
	},
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			selectedRecord.set('effectiveDate', selectedRecord.get('effectiveDate').substring(0, 10));
			//Getting the current form object
			this.currentForm = this.lookupReference(this.getView().formReference);
			// load record in form
			this.currentForm.loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			this.enableButtonsOnRecordSelection(this.currentForm);
		}
	},
	onContractUnionLocalSelect : function(cmb, rec, eOpts) {
		var contractUnionCmb = this.lookupReference('gridContractUnoinLocalCmb');
		var contractUnionDeductionStore = this.getStore('contractUnionDeductionList');
		//clear store of grid
		contractUnionDeductionStore.removeAll();
		// reset form value
		this.lookupReference('contractUnionDeductionForm').reset();
		if (contractUnionCmb.getValue()) {
			// To populate Contract Union Deduction List based on UnionLocalId
			contractUnionDeductionStore.getProxy().setExtraParams({
				'contractUnionId' : contractUnionCmb.getValue()
			});
			contractUnionDeductionStore.load();
		}
		// Searching the save button
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', cmb.up('tabpanel').getActiveTab())[0];
		if (saveBtn) {
			// enabling save button
			saveBtn.setDisabled(false);
		}
	},
	onFindVendorBtnClick : function(btn){
		//To Open the vendor search window
		var me = this ;
		var vendorSearchWindow = Ext.create('CapsPay.view.adminview.setup.contractuniondeductions.DeductionVendorSearchWindow');
		var vendorSearchViewController = vendorSearchWindow.getController();
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		if(me.lookupReference('txtVendorNumber').getValue()){
			if(me.lookupReference('txtVendorNumber').getValue().trim() != '') {
				vendorSearchViewController.lookupReference('txtVendorNumber').setValue(me.lookupReference('txtVendorNumber').getValue());
				var vendorSearchStore = vendorSearchViewController.getStore('vendorSearchList');
				vendorSearchStore.getProxy().setExtraParams({
					'eorId' : eorCmb.getValue(),
					'vendorNumber' : me.lookupReference('txtVendorNumber').getValue().trim()
				});
				vendorSearchStore.load(function(records,operation,success){
					if(success){
						if(vendorSearchStore.getCount() == 0){
							Helper.showMessage('Error','No Vendors found for this criteria.',null,Ext.MessageBox.ERROR);
						}
					}
				});
			}
		}
    	// pass parent controller to pop up window
		vendorSearchViewController.parentViewController = me;
	},	
	
	// Saving/Updating the form
	onSaveBtnClick : function(btn) {
		this.currentForm = this.lookupReference('contractUnionDeductionForm');
		this.currentGrid = this.lookupReference('contractUnionDeductionGrid');
		var formFieldValues = this.currentForm.getValues();
		formFieldValues.contractUnionId = this.lookupReference('gridContractUnoinLocalCmb').getValue();
		formFieldValues.deductionType = this.lookupReference('deductionTypeCmb').getRawValue();
		formFieldValues.description = this.lookupReference('deductionTypeCmb').getSelectedRecord().get('description');
		
		if(this.currentForm.isValid() && this.isContractUnionDeductionValid(this.lookupReference('cbIsActive'), this.lookupReference('cmbInActiveReason'),this.lookupReference('cbZeroNetCheck'),
				this.lookupReference('nfNetCheckMinimum'),this.lookupReference('txtBankRoute'),this.lookupReference('txtBankAccount'))){
			if (formFieldValues.contractUnionDeductionId != null && formFieldValues.contractUnionDeductionId != '') { // update the record
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
			} else { // new record saving
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
			}
		}
	},
	
	isContractUnionDeductionValid : function(cbIsActive, cmbInActiveReason,	cbZeroNetCheck, nfNetCheckMinimum, txtBankRoute, txtBankAccount) {
		if(!cbIsActive.getValue()) {
			if(cmbInActiveReason.getValue() == null) {
				Helper.showMessage('Deduction Error','An Inactive Reason needs to be selected if Is Active is not checked!',null,Ext.MessageBox.ERROR);
				cmbInActiveReason.focus();
				return false;
			}
		}
		if(cbZeroNetCheck.getValue() && (nfNetCheckMinimum.getValue() == null || nfNetCheckMinimum.getValue() != 0)) {
			Helper.showMessage('Deduction Error','Net Check Minimum must be 0.00 if Zero Net Check is checked.',null,Ext.MessageBox.ERROR);
			nfNetCheckMinimum.focus();
			return false;
		}
		if(txtBankAccount.getValue() != "" && txtBankRoute.getValue() == "") {
			Helper.showMessage('Deduction Error','Bank Route cannot be blank if Bank Account is not blank.',null,Ext.MessageBox.ERROR);
			txtBankRoute.focus();
			return false;
		}
		if(txtBankRoute.getValue() != "" && txtBankAccount.getValue() == "") {
			Helper.showMessage('Deduction Error','Bank Account cannot be blank if Bank Route is not blank.',null,Ext.MessageBox.ERROR);
			txtBankAccount.focus();
			return false;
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
