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

	onSortingDDGridColumn : function() {
		var me = this;
		me.lookupReference('refTotalAmount').setValue();
	},
	
	onRefreshBtnClick: function() {
		var me = this;
		var refreshBtn = me.lookupReference('refreshBtn');
		var currentGrid = me.lookupReference('directDepositAutomationGrid');
		me.lookupReference('refTotalAmount').setValue();
		// clearing the store of grid
		currentGrid.getStore().removeAll();
		// To remove the all filters from grid columns
		if (currentGrid.down('pagingtoolbar') != undefined && (currentGrid.getStore().remoteFilter)) {
			if (currentGrid.getStore().remoteFilter && currentGrid.getStore().getFilters().length > 0) {
				currentGrid.getStore().clearFilter();
				if (refreshBtn != undefined) {
					refreshBtn.enable();
				}
			} else {
				// reload the store of grid
				currentGrid.getStore().load(function(records, operation, success) {
					// Hide the progress bar upon success of operation
					if (success) {
						// enable refresh button
						if (refreshBtn != undefined) {
							refreshBtn.enable();
						}
					}
				});
			}
		}
    },
	
	onBankSelect : function() {
		var me = this;
		var bankId = me.lookupReference('gridBankCmb').getValue();
		var eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0].getValue();
		if (bankId) {
			var directDepositStore = me.getStore('directDepositAutomationList');
			directDepositStore.removeAll();
			directDepositStore.getProxy().setExtraParams({
				'bankId' : bankId,
				'eorId' : eorId
			});
			directDepositStore.loadPage(1);
			directDepositStore.clearFilter();
			me.lookupReference('refTotalAmount').setValue();
		}
	},

	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
	},

	onGridCheckBoxSelect : function(model, record, index, eOpts) {
		var me = this;
		var selectedRecords = me.lookupReference('directDepositAutomationGrid').getSelection();
		var totalAmount = 0;
		for (var i = 0; i < selectedRecords.length; i++ ) {
			totalAmount += parseFloat(selectedRecords[i].get('checkAmount'));
		}
		me.lookupReference('refTotalAmount').setValue(totalAmount);
	},

	onGenerateDDFileBtnClick : function() {
		var me = this;
		var selectedRecords = me.lookupReference('directDepositAutomationGrid').getSelection();
		var directDepositList = [];
		//var effectiveDate = me.lookupReference('effectiveDate');
		var selctedBank = me.lookupReference('gridBankCmb').getSelectedRecord();
		var corpName = Ext.ComponentQuery.query('#headerEorComboItemId')[0].getSelectedRecord().get('corpName');

/*		if (effectiveDate.getValue() == null) {
			Helper.showMessage('Error', 'Effective Date must be selected.', null, Ext.MessageBox.ERROR);
			return;
		}*/
		if (selectedRecords.length == 0) {
			Helper.showMessage('Error', 'No Checks have been selected.', null, Ext.MessageBox.ERROR);
			return;
		} else {
			var grandTotalAmount = 0;
			var ddEffectiveDateList = [];
			for (var i = 0; i < selectedRecords.length; i++ ) {
				var directDepositData = {};
				directDepositData.batchId = selectedRecords[i].get('batchId');
				directDepositData.bankId = me.lookupReference('gridBankCmb').getValue();
				directDepositData.checkNumber = selectedRecords[i].get('checkNumber');
				directDepositData.psPaymentId = selectedRecords[i].get('psPaymentId');
				directDepositData.invoiceId = selectedRecords[i].get('invoiceId');
				directDepositData.ssn = selectedRecords[i].get('ssn');
				directDepositData.employeeName = selectedRecords[i].get('employeeName');
				directDepositData.checkAmount = selectedRecords[i].get('checkAmount');
				directDepositData.employeeBankRouteNumber = selectedRecords[i].get('employeeBankRouteNumber');
				directDepositData.employeeBankAccountNumber = selectedRecords[i].get('employeeBankAccountNumber');
				directDepositData.employerBankRouteNumber = selctedBank.get('bankRouteNumber');
				directDepositData.employerBankAccountNumber = selectedRecords[i].get('employerBankAccountNumber');
				directDepositData.bankName = selctedBank.get('bankNumber');
				directDepositData.eorId = Helper.getEorId();

				directDepositData.achFileHeaderRecordType = selectedRecords[i].get('achFileHeaderRecordType');
				directDepositData.achFileHeaderImmediateDestination = selectedRecords[i].get('achFileHeaderImmediateDestination');
				directDepositData.achFileHeaderImmediateOrigin = selectedRecords[i].get('achFileHeaderImmediateOrigin');
				directDepositData.achFileHeaderImmediateOriginName = selectedRecords[i].get('achFileHeaderImmediateOriginName');
				directDepositData.achFileHeaderImmediateDestinationName = selectedRecords[i].get('achFileHeaderImmediateDestinationName');
				directDepositData.achBatchHeaderRecordType = selectedRecords[i].get('achBatchHeaderRecordType');
				directDepositData.achBatchHeaderServiceClassCode = selectedRecords[i].get('achBatchHeaderServiceClassCode');
				directDepositData.achBatchHeaderCompanyName = selectedRecords[i].get('achBatchHeaderCompanyName');
				directDepositData.achBatchHeaderDiscretionaryData = selectedRecords[i].get('achBatchHeaderDiscretionaryData');
				directDepositData.achBatchHeaderCompanyId = selectedRecords[i].get('achBatchHeaderCompanyId');
				directDepositData.achBatchHeaderCompanyEntryDescription = selectedRecords[i].get('achBatchHeaderCompanyEntryDescription');
				directDepositData.achBatchHeaderImmediateOriginDfi = selectedRecords[i].get('achBatchHeaderImmediateOriginDfi');
				directDepositData.employeeTransactionCode = selectedRecords[i].get('employeeTransactionCode');
				directDepositData.achEntryDetailRecordType = selectedRecords[i].get('achEntryDetailRecordType');
				directDepositData.achBatchHeaderStandardEntryClassCode = selectedRecords[i].get('achBatchHeaderStandardEntryClassCode');
				directDepositData.achFileHeaderPriorityCode = selectedRecords[i].get('achFileHeaderPriorityCode');
				directDepositData.achBatchControlRecordType = selectedRecords[i].get('achBatchControlRecordType');
				directDepositData.achBatchControlServiceClassCode = selectedRecords[i].get('achBatchControlServiceClassCode');
				directDepositData.achFileControlRecordType = selectedRecords[i].get('achFileControlRecordType');
				directDepositData.employerTransactionCode = selectedRecords[i].get('employerTransactionCode');
				
				directDepositData.corpName = corpName;
				
				directDepositData.ddEffectiveDate = Ext.util.Format.date(new Date(selectedRecords[i].get('ddEffectiveDate')), Helper.getDefaultDateFormat());
				
				grandTotalAmount += parseFloat(directDepositData.checkAmount);
				ddEffectiveDateList.push(directDepositData.ddEffectiveDate);
				totalAmount += parseFloat(directDepositData.checkAmount);
				directDepositList.push(directDepositData);
			}
			var ddEffectiveDateSortList = me.sortToRemoveDuplicateEffectiveDate(ddEffectiveDateList);
			
			var message = "";
			for (var i = 0; i < ddEffectiveDateSortList.length; i++ ) {
				var totalAmount = 0;
				for (var j = 0; j < directDepositList.length; j++ ) {
					if (directDepositList[j].ddEffectiveDate == ddEffectiveDateSortList[i]) {
						totalAmount += parseFloat(directDepositList[j].checkAmount);
					}
				}
				if(message.length > 0) {
					message += '<br/>';
				}
				message += "You are going to create a DD file for Effective Date " + ddEffectiveDateSortList[i] + " with Total Amount $" + parseFloat(totalAmount).toFixed(2);
			}
			message += "<br/>Total Amount for all selected checks $" + parseFloat(grandTotalAmount).toFixed(2);
			Ext.Msg.show({
				title : 'Please Confirm?',
				msg : message,
				buttons : Ext.Msg.YESNO,
				icon : Ext.Msg.QUESTION,
				fn : function(btn) {
					if (btn === 'yes') {
						me.generateDDFile(directDepositList);
					} else {
						return;
					}
				}
			});
		}
	},
	
	sortToRemoveDuplicateEffectiveDate : function(arr) {
		var me = this;
		var c, len = arr.length, result = [], obj = {};
        for (c = 0; c < len; c++)  {
           obj[arr[c]] = 0;
        }
        for (c in obj) {
           result.push(c);
        }
        return result;
	},

	generateDDFile : function(directDepositList) {
		var me = this;
		// Showing the progress bar
		me.showProgressWindow('Generating, please wait...', 'Generating...');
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
					var message = '';
					var title = 'Info';
					for (var i = 0; i < result.length; i++ ) {
						if (result[i].errorMessage != null) {
							message += result[i].errorMessage + '<br/>';
						} else {
							message += 'File ' + result[i].generatedFileName + ' is generated successfully with ' + result[i].checkCount + ' no. of Checks and total amount of $' + result[i].totalChecksAmount + ' <br/>';
						}
					}
					Ext.Msg.show({
						title : title,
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
				}
			}
		});
	}
});
