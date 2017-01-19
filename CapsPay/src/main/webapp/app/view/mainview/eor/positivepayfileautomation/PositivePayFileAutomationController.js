/**
 * view controller of DirectDepositAutomation view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.positivepayfileautomation.PositivePayFileAutomationController', {
	extend : 'Ext.app.ViewController',
	/* this mixin provides the save/delete/update/clear/refresh functionality on respective button click */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	alias : 'controller.eor-positivepayfileautomation-viewctrl',

	positivePayFileAfterViewRender : function() {
		var me = this;
		me.populateBankAccount();
	},

	populateBankAccount : function() {
		var me = this;
		var eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0].getValue();
		var bankAccountStore = me.getStore('bankAccountList');
		bankAccountStore.getProxy().setExtraParams({
			'eorId' : eorId
		});
		bankAccountStore.load();
	},

	onBankSelect : function() {
		var me = this;
		var bankId = me.lookupReference('gridBankCmb').getValue();
		if (bankId) {
			var positivePayFileStore = me.getStore('positivePayFileAutomationList');
			positivePayFileStore.removeAll();
			positivePayFileStore.getProxy().setExtraParams({
				'bankId' : bankId,
				'paymentType' : 'C'
			});
			positivePayFileStore.loadPage(1);
			positivePayFileStore.clearFilter();
		}
	},

	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
	},

	onGeneratePositivePayFileBtnClick : function() {
		var me = this;
		var selectedRecords = me.lookupReference('positivePayFileAutomationGrid').getSelection();
		var positivePayFileList = [];

		if (me.lookupReference('effectiveDate').getValue() == null) {
			Helper.showMessage('Error', 'Effective Date must be selected.', null, Ext.MessageBox.ERROR);
			return;
		}

		if (selectedRecords.length == 0) {
			Helper.showMessage('Error', 'No Checks have been selected.', null, Ext.MessageBox.ERROR);
			return;
		} else {
			for (var i = 0; i < selectedRecords.length; i++ ) {
				var positivePayFileData = {};
				positivePayFileData.batchId = selectedRecords[i].get('batchId');
				positivePayFileData.bankId = me.lookupReference('gridBankCmb').getValue();
				positivePayFileData.checkNumber = selectedRecords[i].get('checkNumber');
				positivePayFileData.invoiceId = selectedRecords[i].get('invoiceId');
				positivePayFileData.ssn = selectedRecords[i].get('ssn');
				positivePayFileData.employeeName = selectedRecords[i].get('employeeName');
				positivePayFileData.checkAmount = selectedRecords[i].get('checkAmount');
				positivePayFileList.push(positivePayFileData);
			}
			me.generatePositivePayFile(positivePayFileList);
		}
	},

	generatePositivePayFile : function(positivePayFileList) {
		var me = this;
		Ext.Ajax.setTimeout(6000000);
		Ext.Ajax.request({
			url : 'positivePayFileAutomationController/generatePositivePayFile',
			timeout : 6000000,
			method : 'POST',
			headers : {
				"Accept" : "application/json"
			},
			jsonData : directDepositList,
			success : function(response) {
				try {
					var result = Ext.decode(response.responseText);
					var message = 'File ' + result.generatedFileName + ' is generated successfully with ' + result.checkCount + ' no. of Checks and total amount of $' + result.totalChecksAmount;
					Ext.Msg.show({
						title : 'Info',
						msg : message,
						buttons : Ext.Msg.OK,
						fn : function(btn) {
							if (btn === 'ok') {
								me.onBankSelect();
							} else {
								return;
							}
						}
					});
				} catch (ex) {
					// success of operation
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
	}
});
