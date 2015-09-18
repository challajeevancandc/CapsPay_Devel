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
				// Getting the form Object
				var contractForm = this.lookupReference('setupContractsForm').getForm();
				var formValues = contractForm.getValues();
				formValues.contractName = copyContractName;
				formValues.description = copyContractDescription;
				// setting id field null to insert new record in table
				formValues.contractId = null;
				// code to copy record
				this.showConfirmation('Confirm that you want to copy this row to "'+ copyContractName + '"?', 'Confirm?',Helper.COPY_OPERATION,
						this.lookupReference('setupContractsGrid'),contractForm, formValues);
			}
//,
						
			/*// Deleting the Contract
			onDeleteBtnClick : function(btn) {
				var me =  this;
				this.currentForm = this.lookupReference('setupContractsForm');
				if (!this.currentForm.isValid()) {
					return;
				}
				this.currentGrid = this.lookupReference('setupContractsGrid');
				var formFieldValues  = this.currentGrid.getSelectionModel().getSelection()[0].data;
				formFieldValues.updateDatetime = null;
				formFieldValues.deleted = 1;
				// add login user id
				formValues.updateUser = Helper.getLoginUserId();
				Ext.Msg.show({
					title : 'Confirm?',
					msg : 'Are you sure you want to delete this row?',
					buttons : Ext.Msg.YESNO,
					icon : Ext.Msg.QUESTION,
					fn : function(btn) {
						if (btn === 'yes') {
							//Showing the progress bar
							me.showProgressWindow('Updating, please wait...', 'Updating...');
							//submiting the record
							me.saveFormData( Helper.DELETE_OPERATION, me.currentGrid, me.currentForm, formFieldValues,true);
						} else {
							return;
						}
					}

				});
			},*/
		
/*			saveFormData : function(operation, currentGrid, currentForm, formValues,isUpdate) {
				var me =  this;
			    Ext.Ajax.request({
					url : this.currentForm.url,
					method : 'POST',
					jsonData : formValues,
					success : function(response) {
						try {
							var record = Ext.decode(response.responseText);
							if (record != undefined) {
								if(record.updateCount == -1){
									Helper.showMessage("Error","Can not delete contract- it is assigned to some employee",null,Ext.MessageBox.ERROR);
									return ;
								} else {
									if(currentGrid.modelName != undefined){
										var modelObj = Ext.create(currentGrid.modelName);
										// copy all record data to model object
										Ext.apply(modelObj.data,record);
										var uniqueFieldNameToSearch = modelObj.getIdProperty();
										var uniqueValueToSearch = modelObj.get(uniqueFieldNameToSearch);
										me.updateStoreRecord(operation, record, currentGrid, currentForm,uniqueFieldNameToSearch,uniqueValueToSearch);
									}
									else{
										//Hide the progress bar upon success of operation
										Ext.MessageBox.hide();
									}
									
								}
								
							}
						} catch (ex) {
							//Hide the progress bar upon success of operation
							Ext.MessageBox.hide();
							Ext.Msg.alert('Status', 'Exception: ' + ex.Message);

						}
					},
					failure : function(response) {
						Ext.Msg.alert('Whoops', 'Something wrong happened!');
					}
				});
			}*/

		});
