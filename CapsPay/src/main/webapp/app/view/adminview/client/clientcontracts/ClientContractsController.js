/**
 * Client - Client Contract detail ViewController.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientcontracts.ClientContractsController', {
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on respective button click
	 */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	alias : 'controller.client-clientcontracts-viewctrl',

	populateClientContractListBasedUponClient : function() {
		var me = this;
		var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var clientContractListStore = me.getStore('clientContractList');

		if (clientCmb.getValue()) {
			// To populate Union Local Combo based on contractID
			clientContractListStore.getProxy().setExtraParams({
				'clientId' : clientCmb.getValue()
			});
			clientContractListStore.load();
		}

		// load copy to client combo list
		me.fetchClientList(Helper.getClientId(), '');

	},

	onStoreDataChange : function(store, eOpts) {
		var me = this;
		var copyContractBtn = Ext.ComponentQuery.query('button[text="Copy Contracts"]', me.getView())[0];
		if (store.getCount() > 0) {
			if (copyContractBtn) {
				copyContractBtn.setDisabled(false);
			}
		} else {
			if (copyContractBtn) {
				copyContractBtn.setDisabled(true);
			}
		}
	},

	initViewModel : function(viewModel) {
		var me = this;
		var copyContractBtn = Ext.ComponentQuery.query('button[text="Copy Contracts"]', me.getView())[0];
		if (copyContractBtn != undefined) {
			copyContractBtn.setDisabled(true);
		}
	},
	onKeyEnter : function(clientCombo, e) {
		var me = this;
		if (e.getKey() == e.ENTER) {
			me.fetchClientList(Helper.getClientId(), clientCombo.getRawValue());
		}
	},

	fetchClientList : function(clientId, clientName) {
		var me = this;
		var eorHeaderCombo = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		var copyToClientListStore = me.getStore('clientComboList');
		copyToClientListStore.getProxy().setExtraParams({
			'eorId' : eorHeaderCombo.getValue(),
			'clientId' : clientId,
			'clientName' : clientName
		});
		copyToClientListStore.load();
	},

	onContractSelect : function(field, newValue, oldValue) {
		var me = this;
		if (field.getSelectedRecord()) {
			me.lookupReference('txtContractType').setValue(field.getSelectedRecord().get('contractType'));
		}
	},

	// overriding save functionality
	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('clientContractsForm');
		me.currentGrid = me.lookupReference('clientContractsGrid');
		var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var cmbContract = me.lookupReference('contractCmb').getRawValue();
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.clientId = clientCmb.getValue();
		formFieldValues.contractName = cmbContract;
		// Mixin - function to save the form
		if (formFieldValues.clientContractId != null && formFieldValues.clientContractId != '') { // update the record
			me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
		} else { // new record saving
			me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
		}
	},

	onClearBtnClick : function() {
		var me = this;
		me.resetFormFields(me.lookupReference('clientContractsForm'));
		me.lookupReference('contractCmb').show();
		me.lookupReference('copyContractsFieldContainer').hide();
	},
	onRefreshBtnClick : function(btn) {
		var me = this;
		me.lookupReference('contractCmb').getStore().load();
		me.lookupReference('contractCmb').show();
		me.lookupReference('copyContractsFieldContainer').hide();
		me.reloadGrid(me.lookupReference('clientContractsGrid'), me.lookupReference('clientContractsForm'));
	},
	onToolBarCopyContractBtnClick : function(btn) {
		var me = this;
		me.lookupReference('contractCmb').hide();
		me.lookupReference('copyContractsFieldContainer').show();
	},
	onCopyContractsBtnClick : function(btn) {
		var me = this;
		// add code here to copy the contract to targeted client
		var clientHeaderCombo = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var clientCombo = me.lookupReference('clientCombo');
		if (!clientCombo.isValid() || clientCombo.getValue() == '') {
			Helper.showMessage('Error', 'You must select a client to copy to', btn, Ext.MessageBox.ERROR);
			return;
		}

		if (clientCombo.isValid() && clientCombo.getValue() == clientHeaderCombo.getValue()) {
			Helper.showMessage('Error', 'You must select a different client to copy to', btn, Ext.MessageBox.ERROR);
			return;
		}
		var copyToClientId = clientCombo.getValue();
		if (copyToClientId != null && clientHeaderCombo.getValue() != null) {
			var formFieldValues = me.lookupReference('clientContractsForm').getValues();
			formFieldValues.copyToClientId = copyToClientId;
			formFieldValues.clientId = clientHeaderCombo.getValue();
			formFieldValues.clientContractId = null;
			formFieldValues.copyTargetOverwrite = false;
			formFieldValues.copyTargetHasContracts = false;
			formFieldValues.updateUser = Helper.getLoginUserId();
			Helper.showProgressWin('Copying...', 'Please wait...');
			me.submitAjaxRequest(formFieldValues);
		}
	},

	submitAjaxRequest : function(formValues) {
		var me = this;
		Ext.Ajax.setTimeout(600000);
		Ext.Ajax.request({
			url : 'clientContractsController/copyClientContracts',
			timeout : 600000, // 120 seconds
			method : 'POST',
			jsonData : formValues,
			success : function(response) {
				try {
					Ext.MessageBox.hide();
					var record = Ext.decode(response.responseText);
					if (record != undefined) {
						if (record.copyTargetHasContracts == true) {
							Ext.Msg.show({
								title : 'Overwrite client contracts?',
								message : 'The target client already has contracts. If you click OK, they will be deleted and these will be copied.',
								buttons : Ext.Msg.YESNO,
								icon : Ext.Msg.QUESTION,
								fn : function(btn) {
									if (btn === 'yes') {
										Helper.showProgressWin('Copying...', 'Please wait...');
										record.copyTargetOverwrite = true;
										me.submitAjaxRequest(record);
									}
								}
							});
						}
						if (record.copyTargetHasContracts == false) {
							Helper.showMessage('Information', 'The contracts were copied to the selected client', null, Ext.MessageBox.INFO);
						}
					}
				} catch (ex) {
					Ext.MessageBox.hide();
					Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
				}
			},
			failure : function(response) {
				Ext.MessageBox.hide();
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				} else {
					//Ext.Msg.alert('Whoops', 'Something wrong happened!');
				}
			}
		});
	},
	onDeleteBtnClick: function(btn){
				var me = this;
					me.currentForm = me.lookupReference('clientContractsForm');
					me.currentGrid = me.lookupReference('clientContractsGrid');
		var formFieldValues = me.currentGrid.getSelectionModel().getSelection();
		var deleteList = [];
		for (var i = 0; i < formFieldValues.length; i++ ) {
			var dltList = {};
			dltList.clientContractId=formFieldValues[i].get('clientContractId');
			dltList.deleted=1;
			deleteList.push(dltList);
		}

			try {Ext.Msg.show({
								title : 'Delete Record',
								message : 'Are you sure want to delete selected Records?',
								buttons : Ext.Msg.YESNO,
								fn : function(btn) {
									if (btn === 'yes') {
										Helper.showProgressWin('Deleting Records...', 'Please wait...');
											me.deleteClientContracts(deleteList);
									}
								}
							});
				} catch (ex) {
					Ext.MessageBox.hide();
					Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
				}
	},
	deleteClientContracts :  function(formFieldValues) {
					var me = this;
					me.currentForm = me.lookupReference('clientContractsForm');
					me.currentGrid = me.lookupReference('clientContractsGrid');
		Ext.Ajax.setTimeout(600000);
		Ext.Ajax.request({
			url : 'clientContractsController/deleteclientContracts',//service
			timeout : 600000, // 120 seconds
			method : 'POST',
			jsonData : formFieldValues,
			success : function(response) {
				Ext.Msg.alert('Success', response.responseText);
				me.onRefreshBtnClick();
			},
			failure : function(response) {
				Ext.MessageBox.hide();
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				}
			}
		});
	},
	

});
