/**
 * Client - Client Contract detail ViewController.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientcontracts.ClientContractsController', {
			extend : 'Ext.app.ViewController',
			/*
			 * this mixin provides the save/delete/update/clear/refresh
			 * functionality on respective button click
			 */
			mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
			alias : 'controller.client-clientcontracts-viewctrl',
			populateClientContractListBasedUponClient : function() {
				var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
				var clientContractListStore = this.getStore('clientContractList');
				// load cost group combo based on eor selection header combo
				Helper.getStoreRecordsBasedUponId(clientContractListStore, clientCmb);
				
				// load copy to client combo list
				var eorHeaderCombo = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
				var copyToClientListStore = this.getStore('clientComboList');
				copyToClientListStore.getProxy().setExtraParams({
					'eorId' : eorHeaderCombo.getValue(),
					'clientId' : Helper.getClientId(),
					'clientName' : ''
				});
				
				copyToClientListStore.load();
			},
			
			//overriding save functionality
			onSaveBtnClick : function(btn) {
				this.currentForm = this.lookupReference('clientContractsForm');
				this.currentGrid = this.lookupReference('clientContractsGrid');
				var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
				var formFieldValues = this.currentForm.getValues();
				formFieldValues.clientId = clientCmb.getValue();
				//Mixin - function to save the form
				if (formFieldValues.clientContractId != null && formFieldValues.clientContractId != '') { // update the record
					this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
				} else { // new record saving
					this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
				}
			},
			
			onClearBtnClick : function() {
				this.resetFormFields(this.lookupReference('clientContractsForm'));
				this.lookupReference('contractCmb').show();
				this.lookupReference('copyContractsFieldContainer').hide();
			},
			onToolBarCopyContractBtnClick : function(btn) {
				this.lookupReference('contractCmb').hide();
				this.lookupReference('copyContractsFieldContainer').show();
			},
			onCopyContractsBtnClick : function(btn) {
				var me = this;
				// add code here to copy the contract to targeted client
				var clientHeaderCombo = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
				var clientCombo = this.lookupReference('clientCombo');
				if(!clientCombo.isValid() || clientCombo.getValue() == ''){
					Helper.showMessage('Error', 'You must select a client to copy to', btn, Ext.MessageBox.ERROR);
					return ;
				}
				
				if(clientCombo.isValid() && clientCombo.getValue() == clientHeaderCombo.getValue()){
					Helper.showMessage('Error', 'You must select a different client to copy to', btn, Ext.MessageBox.ERROR);
					return ;
				}
				var copyToClientId = clientCombo.getValue();
				if(copyToClientId != null && clientHeaderCombo.getValue() != null){
					var formFieldValues = this.lookupReference('clientContractsForm').getValues();
					formFieldValues.copyToClientId = copyToClientId;
					formFieldValues.clientContractId = null;
					formFieldValues.copyTargetOverwrite = false ;
					formFieldValues.copyTargetHasContracts = false;
					formFieldValues.updateUser = Helper.getLoginUserId();
					this.submitAjaxRequest(formFieldValues);
					
					/*var paramsObject = {
							'clientId' : clientHeaderCombo.getValue(),
							'copyToClientId' : copyToClientId
					};
					// copy contract to targeted client
					Helper.sendAjaxRequest(me, '', paramsObject, this.lookupReference('clientContractsForm'), this.lookupReference('clientContractsGrid'), false,'The contracts were copied to the selected client.');*/
				}
			},
			
			submitAjaxRequest : function(formValues){
				var me = this;
				Ext.Ajax.setTimeout(120000);
				Ext.Ajax.request({
					url : 'clientContractsController/checkTargetClientContracts',
					timeout: 120000, //120 seconds
					method : 'POST',
					jsonData : formValues,
					success : function(response) {
						try {
							var record = Ext.decode(response.responseText);
							if (record != undefined) {
								if(record.copyTargetHasContracts == true){
									Ext.Msg.show({
									    title:'Overwrite client contracts?',
									    message: 'The target client already has contracts. If you click OK, they will be deleted and these will be copied.',
									    buttons: Ext.Msg.YESNO,
									    icon: Ext.Msg.QUESTION,
									    fn: function(btn) {
									        if (btn === 'yes') {
									        	record.copyTargetOverwrite = true;
									        	me.submitAjaxRequest(record);
									        }
									    }
									});
								}
								 if(record.copyTargetHasContracts == false){
									 Helper.showMessage('Information', 'The contracts were copied to the selected client', null, Ext.MessageBox.INFO);
								 }
							}
						} catch (ex) {
							Ext.Msg.alert('Status', 'Exception: ' + ex.Message);

						}
					},
					failure : function(response) {
						if (response.responseText) {
							Ext.Msg.alert('Error', response.responseText);
						} else {
							Ext.Msg.alert('Whoops', 'Something wrong happened!');
						}
					}
				});
			}
			
		});
