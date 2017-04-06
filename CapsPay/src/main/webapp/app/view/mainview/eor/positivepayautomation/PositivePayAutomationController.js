/**
 * view controller of PositivePayAutomation view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.positivepayautomation.PositivePayAutomationController', {
	extend : 'Ext.app.ViewController',
	/* this mixin provides the save/delete/update/clear/refresh functionality on respective button click */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	alias : 'controller.eor-positivepayautomation-viewctrl',

	positivePayAfterViewRender : function() {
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
		var eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0].getValue();
		if (bankId) {
			var positivePayStore = me.getStore('positivePayAutomationList');
			positivePayStore.removeAll();
			positivePayStore.getProxy().setExtraParams({
				'bankId' : bankId,
				'eorId' : eorId
			});
			positivePayStore.loadPage(1);
			positivePayStore.clearFilter();
		}
	},

	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
	},

	onGridCheckBoxSelect : function(model, record, index, eOpts) {
		var me = this;
		var selectedRecords = me.lookupReference('positivePayAutomationGrid').getSelection();
		var totalAmount = 0;
		for (var i = 0; i < selectedRecords.length; i++ ) {			
			totalAmount += parseFloat(selectedRecords[i].get('checkAmount'));
		}
		me.lookupReference('posTotalAmount').setValue(totalAmount);
	},
	
	onGeneratePositivePayFileBtnClick : function() {
		var me = this;
		var selectedRecords = me.lookupReference('positivePayAutomationGrid').getSelection();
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
				
				positivePayFileData.employeeBankAccountNumber =  selectedRecords[i].get('employeeBankAccountNumber');
				positivePayFileData.checkNumber = selectedRecords[i].get('checkNumber');
				positivePayFileData.psPaymentId = selectedRecords[i].get('psPaymentId'); 
				positivePayFileData.checkAmount = selectedRecords[i].get('checkAmount');
				positivePayFileData.checkDate = selectedRecords[i].get('checkDate');
				positivePayFileData.paymentTypeIndication = selectedRecords[i].get('paymentTypeIndication');
				positivePayFileData.payee = selectedRecords[i].get('payee');
				positivePayFileData.bankName = me.lookupReference('gridBankCmb').getSelectedRecord().get('bankNumber');
				positivePayFileData.eorId = Helper.getEorId();
				positivePayFileData.employerBankAccountNumber = selectedRecords[i].get('employerBankAccountNumber');
				positivePayFileList.push(positivePayFileData);
			}
			me.generatePositivePayFile(positivePayFileList);
		}
	},

	generatePositivePayFile : function(positivePayFileList) {
		var me = this;
		Ext.Ajax.setTimeout(6000000);
		me.showProgressWindow('Generating, please wait...', 'Generating...');
		Ext.Ajax.request({
			url : 'positivePayAutomationController/generatePositivePayFile',
			timeout : 6000000,
			method : 'POST',
			headers : {
				"Accept" : "application/json"
			},
			jsonData : positivePayFileList,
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
								me.lookupReference('effectiveDate').setValue('');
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
