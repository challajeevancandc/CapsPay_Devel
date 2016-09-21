/**
 * Admin's setup - cost code search view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.eor.invoicing.exportreport.ExportReportWindowController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.eor-invoicing-exportreport-exportreportwindow-viewctrl',
	mixins : ['CapsPay.util.CommonToolbarFunction'],

	parentViewController : null,
	invoiceGroupId : null,
	
	onExportToDirectoryBtnClick : function() {
		var me = this;

		var selectedRecord = me.parentViewController.lookupReference('invoiceGroupListGrid').getSelectionModel().getSelection();
		var eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0].getValue();
		var clientId = Ext.ComponentQuery.query('#headerClientComboItemId')[0].getValue();
		var projectId = Ext.ComponentQuery.query('#headerProjectComboItemId')[0].getValue();
		var officeId = me.lookupReference('cmbInvoiceOffice').getValue();
		var printJobs = [];
		
		for (var i = 0; i < selectedRecord.length; i++ ) {
			var currentForm = me.parentViewController.lookupReference('invoiceGroupForm').getValues();
			currentForm.eorId = eorId;
			currentForm.userId = Helper.getLoginUserId();
			currentForm.officeId = officeId;
			currentForm.clientId = clientId;
			currentForm.projectId = projectId;
			var printer = {
				printerId : currentForm.printerId,
				printerName : me.parentViewController.lookupReference('cmbCheckPrinter').getRawValue()
			};
			delete currentForm.reportPrinterId;
			delete currentForm.printerId;

			currentForm.printer = printer;

			var jobs = {};
			jobs = currentForm;
			jobs.invoiceGroupId = selectedRecord[i].get('invoiceGroupId');
			jobs.batchType = selectedRecord[i].get('batchType');
			printJobs.push(jobs);
		}
		
		me.getView().destroy();
		me.sendAjaxRequestExportToDirectory('gtnController/exportToDirectory', printJobs);
	},
	
	sendAjaxRequestExportToDirectory : function(serviceUrl, printJobs) {
		var me = this;
		Ext.Ajax.setTimeout(600000);
		Ext.Ajax.request({
			url : serviceUrl,
			timeout : 6000000,
			method : 'POST',
			headers : {
				"Accept" : "application/json"
			},
			jsonData : printJobs,
			headers : {
				"Accept" : "application/json"
			},
			success : function(response) {
				try {
//					var result = Ext.decode(response.responseText);
					if (response.responseText == 'success') {
						Helper.showMessage('INFO', 'The following reports have been exported to user directory "'+ Helper.getLoginData().userId +'" in CAPS', null, Ext.MessageBox.ALERT);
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
					//Ext.Msg.alert('Whoops', 'Something wrong happened!');
				}
			}
		});
	},
	
	onExportToEmailBtnClick : function() {
		var me = this;
		var paramsObject = {
				invoiceGroupId : me.invoiceGroupId,
				userId : Helper.getLoginUserId()
			};
			me.getView().destroy();
			me.sendAjaxRequestExportToEmail('gtnController/exportToEmail', paramsObject);
	},
	
	sendAjaxRequestExportToEmail : function(serviceUrl, paramsObject) {
		var me = this;
		Ext.Ajax.setTimeout(600000);
		Ext.Ajax.request({
			url : serviceUrl,
			timeout : 6000000,
			method : 'POST',
			params : paramsObject,
			success : function(response) {
				try {
//					var result = Ext.decode(response.responseText);
					Helper.showMessage('INFO', 'The following reports have been emailed to '+ Helper.getLoginData().email +': ', null, Ext.MessageBox.ALERT);
					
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
					//Ext.Msg.alert('Whoops', 'Something wrong happened!');
				}
			}
		});
	}

});
