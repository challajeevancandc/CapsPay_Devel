/**
 * set up contracts detail view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.contracts.ContractsDetailController',
		{
			extend : 'Ext.app.ViewController',
			alias : 'controller.setup-contractsdetail-viewctrl',
			/*
			 * this mixin provides the save/delete/update/clear/refresh
			 * functionality on respective button click
			 */
			mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
			/* function to provide the copy functionality */
			onCopyBtnClick : function(btn) {
				// getting value
				var copyContractName = this.lookupReference('contractName')
						.getValue()
						+ " - Copy";
				var copyContractDescription = this.lookupReference(
						'description').getValue()
						+ " - Copy";
				// Getting the form Object
				var contractForm = this.lookupReference('setupContractsForm')
						.getForm();
				var formValues = contractForm.getValues();
				formValues.contractName = copyContractName;
				formValues.description = copyContractDescription;
				// setting id field null to insert new record in table
				formValues.id = null;
				// code to copy record
				this.showConfirmation(
						'Confirm that you want to copy this row to "'
								+ copyContractName + '"?', 'Confirm?',
						Helper.COPY_OPERATION, this
								.lookupReference('setupContractsGrid'),
						contractForm, formValues);
			}

		});
