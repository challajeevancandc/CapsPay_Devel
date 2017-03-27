/**
 * Client - Client Banking Information detail ViewController.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientbankinginformation.ClientBankingInformationController', {
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on respective button click
	 */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	alias : 'controller.client-clientbankinginformation-viewctrl',

	initViewModel : function(viewModel) {
		var me = this;
		var clientBankingInformationListStore = this.getStore('clientBankingInformationList');
		var consolidateACHDebit = me.lookupReference('consolidateACHDebit');
		var achDebitProcessing = me.lookupReference('achDebitProcessing');
		consolidateACHDebit.setValue(Helper.getCurrentClientData().isACHDebitConsolidateToOneTransaction);
		achDebitProcessing.setValue(Helper.getCurrentClientData().isACHDebitSpecialRequirements);
		// Populate client list in grid
		clientBankingInformationListStore.getProxy().setExtraParams({
			'clientId' : Helper.getClientId()
		});
		clientBankingInformationListStore.load();
		
		if (!Permission.isUserAuthorized("ClientBanking_ACHDebit_Update",null)) {
			consolidateACHDebit.disable();
			achDebitProcessing.disable();
			me.isClientBankingACHDebit = 0;
		} else {
			me.isClientBankingACHDebit = 1;
		}
	},
	
	// On Grid Data selection populate detail form
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		var me = this;
		if (selectedRecord != undefined) {
			// Getting the current form object
			me.currentForm = me.lookupReference('clientBankingInformationForm');
			// calling this mixin function to enable the toolbar
			me.currentForm.loadRecord(selectedRecord);
			// buttons like save/delete/duplicate
			me.enableButtonsOnRecordSelection(me.currentForm);
		}
	},

	// Reseting the form
	onClearBtnClick : function(btn) {
		var me = this;
		me.resetFormFields(me.lookupReference('clientBankingInformationForm'));
	},
	
	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('clientBankingInformationForm');
		me.currentGrid = me.lookupReference('clientBankingInformationGrid');
		if (me.currentForm.isValid() && me.isClientBankingValid()) {
			var formFieldValues = me.currentForm.getValues();
			formFieldValues.clientId = Helper.getClientId();
			formFieldValues.userId = Helper.getLoginData().userId;
			formFieldValues.isACHDebitConsolidateToOneTransaction = me.lookupReference('consolidateACHDebit').getValue() == true ? 1 : 0;
			formFieldValues.isACHDebitSpecialRequirements = me.lookupReference('achDebitProcessing').getValue() == true ? 1 : 0;
			formFieldValues.isClientBankingACHDebit = me.isClientBankingACHDebit;
			if (me.isClientBankingValidContent(formFieldValues)) {
				// update the record
				if (formFieldValues.clientBankingInformationId != null && formFieldValues.clientBankingInformationId != '') {
					me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true, false);
				} else { // new record saving
					me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false, true);
				}
			}
		}
	},
	
	onDeleteBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('clientBankingInformationForm');
		me.currentGrid = me.lookupReference('clientBankingInformationGrid');
		var selectedRecord = me.currentGrid.getSelectionModel().getSelection()[0].data;
		selectedRecord.updateDatetime = null;
		selectedRecord.createDatetime = null;
		me.deleteFormDetails(me.currentGrid, me.currentForm, selectedRecord);
	},
	
	// common function to save/update the form
	saveFormDetails : function(currentGrid, currentForm, formFieldValues, isUpdate, isGridListRefresh) {
		formFieldValues.deleted = 0;
		if (!currentForm.isValid()) {
			return;
		}
		if (isUpdate) {
			// Showing the progress bar
			this.showProgressWindow('Updating, please wait...', 'Updating...');
		} else {
			// Showing the progress bar
			this.showProgressWindow('Saving, please wait...', 'Saving...');
		}
		// code to save record(create/update operation)
		this.submitFormDetails(Helper.CREATE_OPERATION, currentGrid, currentForm, formFieldValues, isGridListRefresh);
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
						// me.showPageSpecificMessageBasedUponUpdateCount(record);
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
									// reload grid data if isGridListRefresh = true
									me.reloadGrid(currentGrid, currentForm);
									// me.lookupReference(me.getView().gridReference).reload();
								}
								var headerController = Ext.ComponentQuery.query('app-header')[0].getController();
								headerController.getCurrentClientDetail(Helper.getClientId());
							} else {
								// Hide the progress bar upon success of operation
								Ext.MessageBox.hide();
							}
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
				} else {
					// Ext.Msg.alert('Whoops', 'Something wrong happened!');
				}
			}
		});
	},

	isClientBankingValid : function() {
		var me = this;
		var bankRouteField = me.lookupReference('bankRouteField');
		var strBankRoute = bankRouteField.getValue();
		if (strBankRoute.startsWith("4") || strBankRoute.startsWith("5") || strBankRoute.startsWith("9")) {
			Helper.showMessage('Payment Alert', "Invalid bank routing number. Please verify.", null, Ext.MessageBox.INFO);
			bankRouteField.focus();
			return false;
		}
		var bankRouting2Digit = parseInt(strBankRoute.substring(0, 2));

		var bankRouteCheckSum = 3 * (parseInt("" + strBankRoute.charAt(0)) + parseInt("" + strBankRoute.charAt(3)) + parseInt("" + strBankRoute.charAt(6))) + 7 * (parseInt("" + strBankRoute.charAt(1)) + parseInt("" + strBankRoute.charAt(4)) + parseInt("" + strBankRoute.charAt(7)))
				+ ((parseInt("" + strBankRoute.charAt(2)) + parseInt("" + strBankRoute.charAt(5)) + parseInt("" + strBankRoute.charAt(8))));

		if (bankRouteCheckSum % 10 != 0 || !((bankRouting2Digit >= 0 && bankRouting2Digit <= 12) || (bankRouting2Digit >= 21 && bankRouting2Digit <= 32) || (bankRouting2Digit >= 61 && bankRouting2Digit <= 72) || bankRouting2Digit == 80)) {
			Helper.showMessage('Payment Alert', "Invalid bank routing number. Please verify.", null, Ext.MessageBox.INFO);
			bankRouteField.focus();
			return false;
		}
		var recordCount = me.lookupReference('clientBankingInformationGrid').getStore().getCount();
		if (recordCount >= 0) {
			if (!me.checkForGreatestLimit()) {
				return false;
			}
		}
		return true;
	},
	
	isClientBankingValidContent : function(formFieldValues) {
		var me = this;
		if (me.checkDuplicate(formFieldValues)) {
			Helper.showMessage('Payment Alert', "An existing Payment with the same Bank Name, Bank Route and Bank Account exists and cannot be duplicated.<br/>Please use a different Bank Account.", null, Ext.MessageBox.INFO);
			me.lookupReference('bankNameField').focus();
			return false;
		}
		return true;
	},

	checkDuplicate : function(formFieldValues) {
		var me = this;
		var gridListStore = me.lookupReference('clientBankingInformationGrid').getStore();
		var recordCount = gridListStore.getCount();
		if (recordCount > 1) {
			for (var i = 0; i < recordCount; i++ ) {
				var record = gridListStore.data.items[i];
				if ((formFieldValues.bankName == record.get('bankName')) && (formFieldValues.bankRoute == record.get('bankRoute')) && (formFieldValues.bankAccount == record.get('bankAccount'))) {
					return true;
				}
			}
		}
		return false;
	},
	
	checkForGreatestLimit : function() {
		var me = this;
		var seq = 0;
		var rows = new Ext.util.HashMap();
		var gridListStore = me.lookupReference('clientBankingInformationGrid').getStore();
		var recordCount = gridListStore.getCount();
		for (var i = 0; i < recordCount; i++ ) {
			var record = gridListStore.data.items[i];
			if (record.get('clientBankingInformationId') == me.lookupReference('clientBankingInformationId').getValue()) {
				continue;
			}
			rows.add(record.get('sequence'), record.get('limitAmount'));
			seq++;
		}
		var currentSeq = me.lookupReference('sequence').getValue();
		if (me.lookupReference('limitAmount').getValue() == '0.00') {
			me.lookupReference('sequence').setValue(10);
		}
		rows.add(me.lookupReference('sequence').getValue(), me.lookupReference('limitAmount').getValue());
		seq++;
		if (seq != rows.length) {
			Helper.showMessage('Payment Error', "All Payments must have unique sequence numbers and only one may be a value of 0.00.", null, Ext.MessageBox.INFO);
//			me.lookupReference('sequence').setValue(currentSeq);
			return false;
		}
		return true;
	}
});
