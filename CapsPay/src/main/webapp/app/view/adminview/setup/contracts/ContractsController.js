/**
 * set up contracts detail view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.contracts.ContractsController',
		{
			extend : 'Ext.app.ViewController',
			alias : 'controller.setup-contracts-viewctrl',
			/*
			 * this mixin provides the save/delete/update/clear/refresh
			 * functionality on respective button click
			 */
			mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
			/* function to provide the copy functionality */
			onCopyBtnClick : function(btn) {
				// getting value
				var copyContractName = this.lookupReference('contractName').getValue()+ " - Copy";
				var copyContractDescription = this.lookupReference('description').getValue()+ " - Copy";
				var fromContractId = this.lookupReference('txtContractId').getValue();
				// Getting the form Object
				var contractForm = this.lookupReference('setupContractsForm').getForm();
				var formValues = contractForm.getValues();
				formValues.contractName = copyContractName;
				formValues.description = copyContractDescription;
				formValues.fromContractId = fromContractId;
				formValues.isCopyContract = 1;
				// setting id field null to insert new record in table
				formValues.contractId = null;
				// code to copy record
				this.showConfirmation('Confirm that you want to copy this row to "'+ copyContractName + '"?', 'Confirm?',Helper.COPY_OPERATION,
						this.lookupReference('setupContractsGrid'),contractForm, formValues);
			},
			
			onSaveBtnClick : function(btn) {
				this.currentForm = this.lookupReference('setupContractsForm');
				this.currentGrid = this.lookupReference('setupContractsGrid');
				var formFieldValues = this.currentForm.getValues();
				formFieldValues.fromContractId = null;
				formFieldValues.isCopyContract = 0;
				
				if(this.currentForm.isValid()){
					if (formFieldValues.contractId != null && formFieldValues.contractId != '') { // update the record
						this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
					} else { // new record saving
						this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
					}
				}
			}

		});
