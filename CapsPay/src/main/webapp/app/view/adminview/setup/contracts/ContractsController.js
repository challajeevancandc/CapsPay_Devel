/**
 * set up contracts detail view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.contracts.ContractsController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.setup-contracts-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on respective button click
	 */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	/* function to provide the copy functionality */
	onCopyBtnClick : function(btn) {
		var me = this;
		var copyContractName = me.lookupReference('contractName').getValue() + " - Copy";
		var copyContractDescription = me.lookupReference('description').getValue() + " - Copy";
		var fromContractId = me.lookupReference('txtContractId').getValue();
		// Getting the form Object
		var contractForm = me.lookupReference('setupContractsForm').getForm();
		var formValues = contractForm.getValues();
		formValues.contractName = copyContractName;
		formValues.description = copyContractDescription;
		formValues.fromContractId = fromContractId;
		formValues.contractType = me.lookupReference('contractTypeCmb').getRawValue();
		formValues.isCopyContract = 1;
		formValues.deleted = 0;
		// setting id field null to insert new record in table
		formValues.contractId = null;
		formValues.userId = Helper.getLoginData().userId;
		// code to copy record
		me.showConfirmation('Confirm that you want to copy me row to "' + copyContractName + '"?', 'Confirm', Helper.COPY_OPERATION, me.lookupReference('setupContractsGrid'), contractForm, formValues);
	},

	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('setupContractsForm');
		me.currentGrid = me.lookupReference('setupContractsGrid');
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.fromContractId = null;
		formFieldValues.isCopyContract = 0;
		formFieldValues.contractType = me.lookupReference('contractTypeCmb').getRawValue();
		formFieldValues.userId = Helper.getLoginData().userId;

		if (me.currentForm.isValid()) {
			if (formFieldValues.contractId != null && formFieldValues.contractId != '') { // update the record
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
			}
		}
	}
});
