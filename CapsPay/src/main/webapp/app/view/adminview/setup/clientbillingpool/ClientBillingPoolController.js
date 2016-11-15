/**
 * set up Client Billing Pool detail view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.clientbillingpool.ClientBillingPoolController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.setup-clientbillingpool-viewctrl',
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	subscribedClients : [],
	unsubscribedClients : [],

	initViewModel : function(viewModel) {
		var store = viewModel.getStore('setupClientBillingPoolList');
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		if (eorCmb) {
			store.getProxy().setExtraParams({
				'eorId' : eorCmb.getValue()
			});
			store.load();
		}
	},

	onClearBtnClick : function(btn) {
		var me = this;
		var billingPoolClientItemSelectorField = me.lookupReference('billingPoolClientItemSelectorField');
		me.resetFormFields(me.lookupReference('clientBillingPoolForm'));
		billingPoolClientItemSelectorField.getStore().removeAll();
		billingPoolClientItemSelectorField.clearValue();
	},

	onRefreshBtnClick : function(btn) {
		var me = this;
		var billingPoolClientItemSelectorField = me.lookupReference('billingPoolClientItemSelectorField');
		me.reloadGrid(me.lookupReference('clientBillingPoolGrid'), me.lookupReference('clientBillingPoolForm'));
		billingPoolClientItemSelectorField.getStore().removeAll();
		billingPoolClientItemSelectorField.clearValue();
	},

	// On Grid Data selection populate detail form
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		Helper.showProgressWin('Loading...', 'Please wait...');
		var me = this;
		if (selectedRecord != undefined) {
			// Getting the current form object
			me.clientBillingPoolId = selectedRecord.get('clientBillingPoolId');
			me.currentForm = me.lookupReference('clientBillingPoolForm');
			var billingPoolClientItemSelectorField = me.lookupReference('billingPoolClientItemSelectorField');
			// load record in form
			me.currentForm.loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			me.enableButtonsOnRecordSelection(me.currentForm);
			// clear itemselector client list
			billingPoolClientItemSelectorField.getStore().removeAll();
			billingPoolClientItemSelectorField.clearValue();

			// Load client unsubscribed list
			var itemSelectorField = me.lookupReference('billingPoolClientItemSelectorField');
			var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
			if (eorCmb) {
				itemSelectorField.getStore().getProxy().setExtraParams({
					'clientBillingPoolId' : selectedRecord.get('clientBillingPoolId'),
					'eorId' : eorCmb.getValue()
				});
				itemSelectorField.getStore().load(function(records, operation, success) {
					if (success) {
						// Load client Subscribed list
						var subscribedClientListStore = me.getStore('subscribedClientList');
						subscribedClientListStore.getProxy().setExtraParams({
							'clientBillingPoolId' : selectedRecord.get('clientBillingPoolId'),
							'eorId' : eorCmb.getValue()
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
										var itemSelectorField = me.lookupReference('billingPoolClientItemSelectorField');
										itemSelectorField.setValue(json);
									}
								}
							}
						});
					}

				});
			}

		}
	},

	onSaveBtnClick : function() {
		var me = this;
		me.currentForm = me.lookupReference('clientBillingPoolForm');
		me.currentGrid = me.lookupReference('clientBillingPoolGrid');
		var billingPoolClientItemSelectorField = me.lookupReference('billingPoolClientItemSelectorField');
		var clientBillingPoolForm = me.lookupReference('clientBillingPoolsForm').getValues();
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		clientBillingPoolForm.eorId = eorCmb.getValue();
		clientBillingPoolForm.userId = Helper.getLoginData().userId;

		var billingPoolClientDtoList = [];
		var itemSelectorFieldList = billingPoolClientItemSelectorField.getValue();
		for (var i = 0; i < itemSelectorFieldList.length; i++ ) {
			billingPoolClientForm = me.lookupReference('billingPoolClientForm').getValues();
			billingPoolClientForm.clientBillingPoolId = me.lookupReference('clientBillingPoolId').getValue();
			billingPoolClientForm.clientId = itemSelectorFieldList[i];
			billingPoolClientDtoList.push(billingPoolClientForm);
		}
		clientBillingPoolForm.billingPoolClientDtoList = billingPoolClientDtoList;

		var formFieldValues = clientBillingPoolForm;

		// update the record
		if (formFieldValues.clientBillingPoolId != null && formFieldValues.clientBillingPoolId != '') {
			me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
		} else { // new record saving
			me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
		}
		billingPoolClientItemSelectorField.getStore().removeAll();
		billingPoolClientItemSelectorField.clearValue();

	}

});
