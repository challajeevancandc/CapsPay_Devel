/**
 * view controller of DirectDepositAutomation view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.directdepositautomation.DirectDepositAutomationController', {
	extend : 'Ext.app.ViewController',
	/* this mixin provides the save/delete/update/clear/refresh functionality on respective button click */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	alias : 'controller.eor-directdepositautomation-viewctrl',

	directDepositAfterViewRender : function() {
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
			var directDepositStore = me.getStore('directDepositAutomationList');
			directDepositStore.removeAll();
			directDepositStore.getProxy().setExtraParams({
				'bankId' : bankId
			});
			directDepositStore.loadPage(1);
			directDepositStore.clearFilter();
		}
	},

	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
	},

	onGenerateDDFileBtnClick : function() {
		var me = this;
		var selectedRecords = me.lookupReference('directDepositAutomationGrid').getSelection();
		var directDepositList = [];

		if (me.lookupReference('effectiveDate').getValue() == null) {
			Helper.showMessage('Error', 'Effective Date must be selected.', null, Ext.MessageBox.ERROR);
			return;
		}

		if (selectedRecords.length == 0) {
			Helper.showMessage('Error', 'No Checks have been selected.', null, Ext.MessageBox.ERROR);
			return;
		} else {
			for (var i = 0; i < selectedRecords.length; i++ ) {
				var directDepositData = {};
				directDepositData.batchId = selectedRecords[i].get('batchId');
				directDepositData.bankId = me.lookupReference('gridBankCmb').getValue();
				directDepositData.checkNumber = selectedRecords[i].get('checkNumber');
				directDepositData.invoiceId = selectedRecords[i].get('invoiceId');
				directDepositData.ssn = selectedRecords[i].get('ssn');
				directDepositData.employeeName = selectedRecords[i].get('employeeName');
				directDepositData.checkAmount = selectedRecords[i].get('checkAmount');
				directDepositData.employeeBankRouteNumber = selectedRecords[i].get('employeeBankRouteNumber');
				directDepositData.employeeBankAccountNumber = selectedRecords[i].get('employeeBankAccountNumber');
				directDepositData.employerBankRouteNumber = me.lookupReference('gridBankCmb').getSelectedRecord().get('bankRouteNumber');
				directDepositData.bankName = me.lookupReference('gridBankCmb').getSelectedRecord().get('bankNumber');
				
				directDepositList.push(directDepositData);
			}
			me.generateDDFile(directDepositList);
		}
	},

	generateDDFile : function(directDepositList) {
		var me = this;
		Ext.Ajax.setTimeout(6000000);
		Ext.Ajax.request({
			url : 'directDepositAutomationController/generateDDFile',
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
