/**
 * Rules - Client Sick Time Pool detail view controller
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.clientsicktimepool.ClientSickTimePoolController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.rules-clientsicktimepool-viewctrl',
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	subscribedClients : [],
	unsubscribedClients : [],

	initViewModel : function(viewModel) {
		var store = viewModel.getStore('setupClientSickTimePoolList');
		store.getProxy().setExtraParams({
			'eorId' : Helper.getEorId()
		});
		store.load();
	},

	onClearBtnClick : function(btn) {
		var me = this;
		var sickTimePoolClientItemSelectorField = me.lookupReference('sickTimePoolClientItemSelectorField');
		me.resetFormFields(me.lookupReference('clientSickTimePoolForm'));
		sickTimePoolClientItemSelectorField.getStore().removeAll();
		sickTimePoolClientItemSelectorField.clearValue();
	},

	onRefreshBtnClick : function(btn) {
		var me = this;
		var sickTimePoolClientItemSelectorField = me.lookupReference('sickTimePoolClientItemSelectorField');
		me.reloadGrid(me.lookupReference('clientSickTimePoolGrid'), me.lookupReference('clientSickTimePoolForm'));
		sickTimePoolClientItemSelectorField.getStore().removeAll();
		sickTimePoolClientItemSelectorField.clearValue();
	},

	// On Grid Data selection populate detail form
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		Helper.showProgressWin('Loading...', 'Please wait...');
		var me = this;
		if (selectedRecord != undefined) {
			// Getting the current form object
			me.clientSickTimePoolId = selectedRecord.get('clientSickTimePoolId');
			me.currentForm = me.lookupReference('clientSickTimePoolForm');
			var sickTimePoolClientItemSelectorField = me.lookupReference('sickTimePoolClientItemSelectorField');
			// load record in form
			me.currentForm.loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			me.enableButtonsOnRecordSelection(me.currentForm);
			// clear itemselector client list
			sickTimePoolClientItemSelectorField.getStore().removeAll();
			sickTimePoolClientItemSelectorField.clearValue();

			// Load client unsubscribed list
			var itemSelectorField = me.lookupReference('sickTimePoolClientItemSelectorField');
			itemSelectorField.getStore().getProxy().setExtraParams({
				'clientSickTimePoolId' : selectedRecord.get('clientSickTimePoolId'),
				'eorId' : Helper.getEorId()
			});
			itemSelectorField.getStore().load(function(records, operation, success) {
				if (success) {
					// Load client Subscribed list
					var subscribedClientListStore = me.getStore('subscribedClientList');
					subscribedClientListStore.getProxy().setExtraParams({
						'clientSickTimePoolId' : selectedRecord.get('clientSickTimePoolId'),
						'eorId' : Helper.getEorId()
					});
					// subscribedClientListStore.load();

					subscribedClientListStore.load(function(records, operation, success) {
						if (success) {
							Ext.MessageBox.hide();
							if (records.length > 0) {
								if (subscribedClientListStore) {
									var json = [];
									var selectedClients = "";
									for (var i = 0; i < subscribedClientListStore.getCount(); i++ ) {
										if (subscribedClientListStore.getAt(i).data.clientId) {
											if (selectedClients.length > 0)
												selectedClients += '","';
											selectedClients += subscribedClientListStore.getAt(i).data.clientId;
											json[i] = subscribedClientListStore.getAt(i).data.clientId;
										}
									}
									var itemSelectorField = me.lookupReference('sickTimePoolClientItemSelectorField');
									itemSelectorField.setValue(json);
								}
							}
						}
					});
				}
			});
		}
	},

	onSaveBtnClick : function() {
		var me = this;
		me.currentForm = me.lookupReference('clientSickTimePoolForm');
		me.currentGrid = me.lookupReference('clientSickTimePoolGrid');
		var sickTimePoolClientItemSelectorField = me.lookupReference('sickTimePoolClientItemSelectorField');
		var clientSickTimePoolForm = me.lookupReference('clientSickTimePoolsForm').getValues();
		clientSickTimePoolForm.eorId = Helper.getEorId();
		clientSickTimePoolForm.userId = Helper.getLoginData().userId;

		var sickTimePoolClientDtoList = [];
		var itemSelectorFieldList = sickTimePoolClientItemSelectorField.getValue();
		for (var i = 0; i < itemSelectorFieldList.length; i++ ) {
			sickTimePoolClientForm = me.lookupReference('sickTimePoolClientForm').getValues();
			sickTimePoolClientForm.clientSickTimePoolId = me.lookupReference('clientSickTimePoolId').getValue();
			sickTimePoolClientForm.clientId = itemSelectorFieldList[i];
			sickTimePoolClientDtoList.push(sickTimePoolClientForm);
		}
		clientSickTimePoolForm.sickTimePoolClientDtoList = sickTimePoolClientDtoList;

		var formFieldValues = clientSickTimePoolForm;

		// update the record
		if (formFieldValues.clientSickTimePoolId != null && formFieldValues.clientSickTimePoolId != '') {
			me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
		} else { // new record saving
			me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
		}
	},
	
	submitFormDetails : function(operation, currentGrid, currentForm, formValues, isGridListRefresh) {
		// add login user id
		formValues.updateUser = Helper.getLoginUserId();
		var me = this;
		// Validating form data
		if (!currentForm.isValid()) {
			return;
		}
		Ext.Ajax.setTimeout(6000000);
		Ext.Ajax.request({
			url : currentForm.url,
			timeout : 6000000, // 120 seconds
			method : 'POST',
			jsonData : formValues,
			success : function(response) {
				try {
					var record = Ext.decode(response.responseText);
					if (record != undefined) {
						if (me.showPageSpecificMessageBasedUponUpdateCount(record)) {
							if (currentGrid.modelName != undefined) {
								if (isGridListRefresh == null || !isGridListRefresh) {
									var modelObj = Ext.create(currentGrid.modelName);
									// copy all record data to model object
									Ext.apply(modelObj.data, record);
									var uniqueFieldNameToSearch = modelObj.getIdProperty();
									var uniqueValueToSearch = modelObj.get(uniqueFieldNameToSearch);
									if (record.updateCount != undefined && record.updateCount >= 0) {
										me.updateStoreRecord(operation, record, currentGrid, currentForm, uniqueFieldNameToSearch, uniqueValueToSearch);
									}
								} else {
									me.reloadGrid(currentGrid, currentForm);
								}
							} else {
								// Hide the progress bar upon success of operation
								Ext.MessageBox.hide();
							}
							var sickTimePoolClientItemSelectorField = me.lookupReference('sickTimePoolClientItemSelectorField');
							sickTimePoolClientItemSelectorField.getStore().removeAll();
							sickTimePoolClientItemSelectorField.clearValue();
						}
					}
				} catch (ex) {
					// Hide the progress bar upon success of operation
					Ext.MessageBox.hide();
					if (ex.Message) {
						Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
					}
				}
			},
			failure : function(response) {
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				}
			}
		});
	}
});