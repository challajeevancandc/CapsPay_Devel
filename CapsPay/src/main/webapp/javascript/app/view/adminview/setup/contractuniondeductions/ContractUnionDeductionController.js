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
	requires:['CapsPay.view.adminview.setup.contractuniondeductions.VendorSearchWindow'],
	alias : 'controller.setup-contractuniondeduction-viewctrl',
	onContractSelect : function(cmb, rec, eOpts) {
		var store = this.getStore('setupContractUnionLocals');
		//reload records based upon id selection
		Helper.getStoreRecordsBasedUponId(store, cmb);
		var selectedContractId = this.lookupReference('gridContractUnionDeductionCmb')
				.getValue();
		//this.lookupReference('relatedContractId').setValue(selectedContractId);
		//Searching the save button
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', cmb.up(
				'tabpanel').getActiveTab())[0];
		if (saveBtn) {
			//enabling save button
			saveBtn.setDisabled(false);
		}
	},
	openVendorSearchWin:function(btn){
		//To Open the vendor search window
		Ext.create('CapsPay.view.adminview.setup.contractuniondeductions.VendorSearchWindow');
	},
	
	initViewModel : function(viewModel) { //used this viewmodel initialization function to disable the save button when viewmodel is initializing
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', this
				.getView())[0];
		if (saveBtn != undefined)
			saveBtn.setDisabled(true);
	},
	

	// Saving/Updating the form
	onSaveBtnClick : function(btn) {
		this.currentForm = this.lookupReference('contractUnionDeductionForm');
		var formFieldValues = this.currentForm.getValues();
		if(this.currentForm.isValid() && this.isContractUnionDeductionValid(this.lookupReference('cbIsActive'),
				this.lookupReference('cmbInActiveReason'),this.lookupReference('cbZeroNetCheck'),
				this.lookupReference('nfNetCheckMinimum'),this.lookupReference('txtBankRoute'),this.lookupReference('txtBankAccount'))){
			if (formFieldValues.contractUnionDeductionId != null && formFieldValues.contractUnionDeductionId != '') { // update the record
				this.saveFormDetails(this
						.lookupReference('contractUnionDeductionGrid'),
						this.currentForm, formFieldValues, true);
			} else { // new record saving
				this.saveFormDetails(this
						.lookupReference('contractUnionDeductionGrid'),
						this.currentForm, formFieldValues, false);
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
});
