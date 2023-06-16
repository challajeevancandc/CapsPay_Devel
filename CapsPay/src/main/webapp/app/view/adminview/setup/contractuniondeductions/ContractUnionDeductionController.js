/**
 * view controller of setup's contract-union-deduction detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.contractuniondeductions.ContractUnionDeductionController', {
	extend : 'Ext.app.ViewController',
	/*
	 * me mixin provides the save/delete/update/clear/refresh functionality on respective button click
	 */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	requires : ['CapsPay.view.adminview.setup.contractuniondeductions.DeductionVendorSearchWindow'],
	alias : 'controller.setup-contractuniondeduction-viewctrl',

	onDeductionTypeSelect : function(field, record, eOpts) {
		var me = this;
		if (field.getSelectedRecord()) {
			me.lookupReference('descriptionDisplayField').setValue(field.getSelectedRecord().get('description'));
			me.lookupReference('hiddenBilling').setValue(field.getSelectedRecord().get('isBillableDeduction'));
			if (me.lookupReference('hiddenBilling').getValue() == 1) {
				me.lookupReference('dsfBillingDeduction').show();
				me.lookupReference('dsfEmpty').hide();
			} else {
				me.lookupReference('dsfBillingDeduction').hide();
				me.lookupReference('dsfEmpty').show();
			}
		}
		me.setDefaultValue(record);
	},
    calculateOnSelect : function(record) {
	var me = this;
		if(record.getValue() != undefined && (record.getValue() == 'STH' || record.getValue() == 'H' || record.getValue() == 'D' || record.getValue() == 'F')){
			me.lookupReference('isCalcOnPresumedSalary').disable();			
		}else{
			me.lookupReference('isCalcOnPresumedSalary').enable();			
		}
	},
	setDefaultValue : function(record) {
		var me = this;
		if (record.get('calculateBy') != undefined && record.get('calculateBy').toString().length > 0) {
			me.lookupReference('calculateByField').setValue(record.get('calculateBy'));
		}
		if (record.get('calculateOn') != undefined && record.get('calculateOn').toString().length > 0) {
			me.lookupReference('calculateOnField').setValue(record.get('calculateOn'));
		}
		if (record.get('calculateRate') != undefined && record.get('calculateRate').toString().length > 0) {
			me.lookupReference('calculateRateField').setValue(record.get('calculateRate'));
		}
		me.lookupReference('capWorkPeriodAmount').setValue(record.get('capWorkPeriodAmount'));
		me.lookupReference('capCheckAmount').setValue(record.get('capCheckAmount'));
		me.lookupReference('capYtdAmount').setValue(record.get('capYtdAmount'));
		me.lookupReference('capMonthAmount').setValue(record.get('capMonthAmount'));
		me.lookupReference('capLifetimeAmount').setValue(record.get('capLifeTimeAmount'));
	},

	onVendorNumberChange : function(field, newValue, oldValue) {
		var me = this;
		if (newValue.length <= 0) {
			me.lookupReference('txtVendorName').setValue('');
			me.lookupReference('txtVendorId').setValue('');
			me.lookupReference('txtVendorNumber').setValue('');
		}
	},

	isActiveChecked : function(checkbox, newValue, oldValue, eOpts) {
		var me = this;
		if (newValue) {
			me.lookupReference('cmbInActiveReason').setDisabled(true);
			me.lookupReference('cmbInActiveReason').setValue("");
		} else {
			me.lookupReference('cmbInActiveReason').setDisabled(false);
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
			unionLocalStore.load(function(records, operation, success) {
				if (success) {
					// clear store of grid
					me.getStore('contractUnionDeductionList').removeAll();
					// reset form value
					me.lookupReference('contractUnionDeductionForm').reset();
					if (records.length > 0) {
						me.lookupReference('gridContractUnoinLocalCmb').select(unionLocalStore.first().data.contractUnionId);
						me.lookupReference('gridContractUnoinLocalCmb').fireEvent('select');
					}
				}
			});
		}
	},

	onRefreshBtnClick : function(btn) {
		var me = this;
		me.reloadGrid(me.lookupReference('contractUnionDeductionGrid'), me.lookupReference('contractUnionDeductionForm'));
	},

	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		var me = this;
		if (selectedRecord != undefined) {
			if(selectedRecord.data.calculateOn == "STH" || selectedRecord.data.calculateOn == "H" || selectedRecord.data.calculateOn == "D" ||selectedRecord.data.calculateOn == "F"){
				me.lookupReference('isCalcOnPresumedSalary').disable();
			}
			selectedRecord.set('effectiveDate', selectedRecord.get('effectiveDate').substring(0, 10));
			// Getting the current form object
			me.currentForm = me.lookupReference(me.getView().formReference);
			// load record in form
			me.currentForm.loadRecord(selectedRecord);
			// calling me mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			me.enableButtonsOnRecordSelection(me.currentForm);
		}
	},

	onContractUnionLocalSelect : function(cmb, rec, eOpts) {
		var me = this;
		var contractUnionCmb = me.lookupReference('gridContractUnoinLocalCmb');
		var contractUnionDeductionStore = me.getStore('contractUnionDeductionList');
		// clear store of grid
		contractUnionDeductionStore.removeAll();
		// reset form value
		me.lookupReference('contractUnionDeductionForm').reset();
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

	onFindVendorBtnClick : function(btn) {
		// To Open the vendor search window and populate vendor list
		var me = this;
		me.fetchVendorList();
	},

	onVendorNumberEnterClick : function(button, e, options) {
		var me = this;
		if (e.getKey() == e.ENTER) {
			me.fetchVendorList();
		}
	},

	fetchVendorList : function() {
		// To Open the vendor search window
		var me = this;
		var vendorSearchWindow = Ext.create('CapsPay.view.adminview.setup.contractuniondeductions.DeductionVendorSearchWindow');
		var vendorSearchViewController = vendorSearchWindow.getController();
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		if (me.lookupReference('txtVendorNumber').getValue().trim() != '') {
			vendorSearchViewController.lookupReference('txtVendorNumber').setValue(me.lookupReference('txtVendorNumber').getValue());
			var vendorSearchStore = vendorSearchViewController.getStore('vendorSearchList');
			vendorSearchStore.getProxy().setExtraParams({
				'eorId' : eorCmb.getValue(),
				'vendorNumber' : me.lookupReference('txtVendorNumber').getValue().trim()
			});
			vendorSearchStore.load(function(records, operation, success) {
				if (success) {
					if (vendorSearchStore.getCount() == 0) {
						Helper.showMessage('Error', 'No Vendors found for me criteria.', null, Ext.MessageBox.ERROR);
					} else if (vendorSearchStore.getCount() == 1) {
						var selectedRecord = vendorSearchStore.getAt(0);
						me.lookupReference('txtVendorNumber').setValue(selectedRecord.get('vendorNumber'));
						me.lookupReference('txtVendorName').setValue(selectedRecord.get('vendorName'));
						me.lookupReference('txtVendorId').setValue(selectedRecord.get('vendorId'));
						// close the window
						vendorSearchWindow.destroy();
					}
				}
			});
		}
		// pass parent controller to pop up window
		vendorSearchViewController.parentViewController = me;
	},

	// Saving/Updating the form
	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('contractUnionDeductionForm');
		me.currentGrid = me.lookupReference('contractUnionDeductionGrid');
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.contractUnionId = me.lookupReference('gridContractUnoinLocalCmb').getValue();
		formFieldValues.deductionType = me.lookupReference('deductionTypeCmb').getRawValue();
		if (me.lookupReference('deductionTypeCmb').getSelectedRecord() != null) {
			formFieldValues.description = me.lookupReference('deductionTypeCmb').getSelectedRecord().get('description');
		}
        if(me.lookupReference('calculateOnField').getValue()!=undefined && (me.lookupReference('calculateOnField').getValue()=='STH' || me.lookupReference('calculateOnField').getValue()=='H' || me.lookupReference('calculateOnField').getValue()=='D' || me.lookupReference('calculateOnField').getValue()=='F')){
           me.lookupReference('isCalcOnPresumedSalary').setValue(0);
           formFieldValues.isCalcOnPresumedSalary =  me.lookupReference('isCalcOnPresumedSalary').value;
        }
		if (me.currentForm.isValid() && me.isContractUnionDeductionValid(me.lookupReference('cbIsActive'), me.lookupReference('cmbInActiveReason'), me.lookupReference('cbZeroNetCheck'), me.lookupReference('nfNetCheckMinimum'))) {
			if (formFieldValues.contractUnionDeductionId != null && formFieldValues.contractUnionDeductionId != '') { // update the record
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
			}
		}
	},

	isContractUnionDeductionValid : function(cbIsActive, cmbInActiveReason, cbZeroNetCheck, nfNetCheckMinimum, txtBankRoute, txtBankAccount) {
		if (!cbIsActive.getValue()) {
			if (cmbInActiveReason.getValue() == null) {
				Helper.showMessage('Deduction Error', 'An Inactive Reason needs to be selected if Is Active is not checked!', null, Ext.MessageBox.ERROR);
				cmbInActiveReason.focus();
				return false;
			}
		}
		if (cbZeroNetCheck.getValue() && (nfNetCheckMinimum.getValue() == null || nfNetCheckMinimum.getValue() != 0)) {
			Helper.showMessage('Deduction Error', 'Net Check Minimum must be 0.00 if Zero Net Check is checked.', null, Ext.MessageBox.ERROR);
			nfNetCheckMinimum.focus();
			return false;
		}
		/*
		 * if (txtBankAccount.getValue() != "" && txtBankRoute.getValue() == "") { Helper.showMessage('Deduction Error','Bank Route cannot be blank if Bank Account is not blank.',null,Ext.MessageBox.ERROR); txtBankRoute.focus(); return false; } if (txtBankRoute.getValue() != "" &&
		 * txtBankAccount.getValue() == "") { Helper.showMessage('Deduction Error','Bank Account cannot be blank if Bank Route is not blank.',null,Ext.MessageBox.ERROR); txtBankAccount.focus(); return false; }
		 */
		return true;
	},

	// used me viewmodel initialization function to disable the save
	// button when viewmodel is initializing
	initViewModel : function(viewModel) {
		var me = this;
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', me.getView())[0];
		if (saveBtn != undefined)
			saveBtn.setDisabled(true);
	}
});
