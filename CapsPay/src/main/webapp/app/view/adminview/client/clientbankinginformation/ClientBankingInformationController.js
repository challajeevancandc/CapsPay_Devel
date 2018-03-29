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
		var restrictedBankProjectStore = this.getStore('restrictedBankProjectComboList');
		var consolidateACHDebit = me.lookupReference('consolidateACHDebit');
		var achDebitProcessing = me.lookupReference('achDebitProcessing');
		var txtACHDebitNotes = me.lookupReference('txtACHDebitNotes');
		consolidateACHDebit.setValue(Helper.getCurrentClientData().isACHDebitConsolidateToOneTransaction);
		achDebitProcessing.setValue(Helper.getCurrentClientData().isACHDebitSpecialRequirements);
		txtACHDebitNotes.setValue(Helper.getCurrentClientData().achDebitNotes);

		// Populate client list in grid
		clientBankingInformationListStore.getProxy().setExtraParams({
			'clientId' : Helper.getClientId()
		});
		clientBankingInformationListStore.load();

		restrictedBankProjectStore.getProxy().setExtraParams({
			'clientId' : Helper.getClientId(),
			'isClientUser' : Helper.isClientUser() == true ? 1 : 0
		});
		restrictedBankProjectStore.load();

		if (!Permission.isUserAuthorized("ClientBanking_ACHDebit_Update", null)) {
			me.lookupReference('achSavebtn').disable();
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
			formFieldValues.projectName = me.lookupReference('restrictBankProjectField').getRawValue();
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
			Helper.showMessage('Payment Alert', "An existing Payment with the same Bank Name, Bank Route, Bank Account and Project exists and cannot be duplicated.<br/>Please use a different Bank Account.", null, Ext.MessageBox.INFO);
			me.lookupReference('bankNameField').focus();
			return false;
		}
		return true;
	},

	checkDuplicate : function(formFieldValues) {
		var me = this;
		var gridListStore = me.lookupReference('clientBankingInformationGrid').getStore();
		var recordCount = gridListStore.getCount();
		if (recordCount > 0) {
			for (var i = 0; i < recordCount; i++ ) {
				var record = gridListStore.data.items[i];
				if ((record.get('restrictBankProjectId') > 0 && formFieldValues.restrictBankProjectId != "" && formFieldValues.restrictBankProjectId == record.get('restrictBankProjectId')) 
						&& (formFieldValues.bankName == record.get('bankName')) && (formFieldValues.bankRoute == record.get('bankRoute')) && (formFieldValues.bankAccount == record.get('bankAccount')) 
						&& (record.get('clientBankingInformationId') != formFieldValues.clientBankingInformationId)) {
					return true;
				}
			}
		}
		return false;
	},

	checkForGreatestLimit : function() {
		var me = this;
		var gridListStore = me.lookupReference('clientBankingInformationGrid').getStore();
		var recordCount = gridListStore.getCount();
		if (recordCount > 0) {
			for (var i = 0; i < recordCount; i++ ) {
				var record = gridListStore.data.items[i];
				if (record.get('sequence') == me.lookupReference('sequence').getValue() && record.get('clientBankingInformationId') != me.lookupReference('clientBankingInformationId').getValue()) {
					Helper.showMessage('Payment Error', "All Payments must have unique sequence numbers", null, Ext.MessageBox.INFO);
					return false;
				}
			}
		}
		return true;
	},

	onACHSaveBtnClick : function() {
		var me = this;
		var paramsObject = {
			clientId : Helper.getClientId(),
			isACHDebitConsolidateToOneTransaction : me.lookupReference('consolidateACHDebit').getValue() == true ? 1 : 0,
			isACHDebitSpecialRequirements : me.lookupReference('achDebitProcessing').getValue() == true ? 1 : 0,
			achDebitNotes : me.lookupReference('txtACHDebitNotes').getValue()
		};
		Ext.Ajax.request({
			url : 'clientBankingInformationController/clientACHDebitUpdate',
			timeout : 6000000,
			method : 'POST',
			params : paramsObject,
			success : function(response) {
				try {
					me.onRefreshBtnClick();
					var headerController = Ext.ComponentQuery.query('app-header')[0].getController();
					headerController.getCurrentClientDetail(Helper.getClientId());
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
