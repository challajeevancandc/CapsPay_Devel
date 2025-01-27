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
	requestFrom : null,

	onExportToDirectoryBtnClick : function() {
		var me = this;

		var selectedRecord = me.parentViewController.lookupReference('invoiceGroupListGrid').getSelectionModel().getSelection();
		var officeId = me.parentViewController.lookupReference('cmbInvoiceOffice').getValue();
		var printJobs = [];
		
		for (var i = 0; i < selectedRecord.length; i++ ) {
			var currentForm = me.parentViewController.lookupReference('invoiceGroupForm').getValues();
			currentForm.userId = Helper.getLoginUserId();
			currentForm.officeId = officeId;
			var printer = {
				printerId : currentForm.printerId,
				printerName : me.parentViewController.lookupReference('cmbCheckPrinter').getRawValue()
			};
			delete currentForm.reportPrinterId;
			delete currentForm.printerId;

			currentForm.printer = printer;

			var jobs = {};
			jobs = currentForm;
			jobs.eorId = Helper.getEorId();
			jobs.clientId = selectedRecord[i].get('clientId');
			jobs.projectId = selectedRecord[i].get('projectId');
			jobs.invoiceGroupId = selectedRecord[i].get('invoiceGroupId');
			jobs.batchType = selectedRecord[i].get('batchType');
			jobs.userName = Helper.getLoginData().userId;
			jobs.batchList = selectedRecord[i].get('batchList');
			jobs.invoiceList = selectedRecord[i].get('invoiceList');
			if(selectedRecord[i].get('invoiceRptName') != null){
				jobs.invoiceRptName = selectedRecord[i].get('invoiceRptName');
			}else{
				jobs.invoiceRptName = "Invoice Report";
			}
			jobs.invoiceNumber = selectedRecord[i].get('invoiceNumber');
			jobs.requestFrom = me.requestFrom;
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
				"Accept" : "application/json",
				"isPreInvoice" : false
			},
			jsonData : printJobs,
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

		var selectedRecord = me.parentViewController.lookupReference('invoiceGroupListGrid').getSelectionModel().getSelection();
		var officeId = me.parentViewController.lookupReference('cmbInvoiceOffice').getValue();
		var printJobs = [];
		
		for (var i = 0; i < selectedRecord.length; i++ ) {
			var currentForm = me.parentViewController.lookupReference('invoiceGroupForm').getValues();
			currentForm.userId = Helper.getLoginUserId();
			currentForm.officeId = officeId;
			var printer = {
				printerId : currentForm.printerId,
				printerName : me.parentViewController.lookupReference('cmbCheckPrinter').getRawValue()
			};
			delete currentForm.reportPrinterId;
			delete currentForm.printerId;

			currentForm.printer = printer;

			var jobs = {};
			jobs = currentForm;
			jobs.eorId = Helper.getEorId();
			jobs.clientId = selectedRecord[i].get('clientId');
			jobs.projectId = selectedRecord[i].get('projectId');
			jobs.invoiceGroupId = selectedRecord[i].get('invoiceGroupId');
			jobs.batchType = selectedRecord[i].get('batchType');
			jobs.userName = Helper.getLoginData().email;
			jobs.batchList = selectedRecord[i].get('batchList');
			jobs.invoiceList = selectedRecord[i].get('invoiceList');
			if(selectedRecord[i].get('invoiceRptName') != null){
				jobs.invoiceRptName = selectedRecord[i].get('invoiceRptName');
			}else{
				jobs.invoiceRptName = "Invoice Report";
			}
			jobs.invoiceNumber = selectedRecord[i].get('invoiceNumber');
			jobs.requestFrom = me.requestFrom;
			printJobs.push(jobs);
		}
		me.getView().destroy();
		me.sendAjaxRequestExportToEmail('gtnController/exportToEmail', printJobs);
	},
	
	sendAjaxRequestExportToEmail : function(serviceUrl, printJobs) {
		var me = this;
		Ext.Ajax.setTimeout(600000);
		Ext.Ajax.request({
			url : serviceUrl,
			timeout : 6000000,
			method : 'POST',
			headers : {
				"Accept" : "application/json",
				"isPreInvoice" : false
			},
			jsonData : printJobs,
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
	},
	
	onExportToDriveBtnClick : function(btn) {
		var me = this;

		var selectedRecord = me.parentViewController.lookupReference('invoiceGroupListGrid').getSelectionModel().getSelection();
		var officeId = me.parentViewController.lookupReference('cmbInvoiceOffice').getValue();
		var printJobs = [];
		
		for (var i = 0; i < selectedRecord.length; i++ ) {
			var currentForm = me.parentViewController.lookupReference('invoiceGroupForm').getValues();
			currentForm.userId = Helper.getLoginUserId();
			currentForm.officeId = officeId;
			var printer = {
				printerId : currentForm.printerId,
				printerName : me.parentViewController.lookupReference('cmbCheckPrinter').getRawValue()
			};
			delete currentForm.reportPrinterId;
			delete currentForm.printerId;

			currentForm.printer = printer;

			var jobs = {};
			jobs = currentForm;
			jobs.eorId = Helper.getEorId();
			jobs.clientId = selectedRecord[i].get('clientId');
			jobs.projectId = selectedRecord[i].get('projectId');
			jobs.invoiceGroupId = selectedRecord[i].get('invoiceGroupId');
			jobs.batchType = selectedRecord[i].get('batchType');
			jobs.userName = Helper.getLoginData().email;
			jobs.batchList = selectedRecord[i].get('batchList');
			jobs.invoiceList = selectedRecord[i].get('invoiceList');
			if(selectedRecord[i].get('invoiceRptName') != null){
				jobs.invoiceRptName = selectedRecord[i].get('invoiceRptName');
			}else{
				jobs.invoiceRptName = "Invoice Report";
			}
			jobs.invoiceNumber = selectedRecord[i].get('invoiceNumber');
			jobs.requestFrom = me.requestFrom;
			printJobs.push(jobs);
		}
		me.getView().destroy();
		if (printJobs.length > 10) {
			Helper.showMessage('Warning', "Please select only 10 invoices for Export reports to Drive", null, Ext.Msg.ALERT);
			return;
		} else {
			me.sendAjaxRequestExportToDisk('gtnController/exportReportsToDrive', printJobs);
		}
	},
	
	sendAjaxRequestExportToDisk : function(serviceUrl, printJobs) {
		var me = this;
		Ext.Ajax.setTimeout(600000);
		Ext.Ajax.request({
			url : serviceUrl,
			timeout : 6000000,
			method : 'POST',
			headers : {
				"Accept" : "application/json",
				"isPreInvoice" : false,
				"userId" : Helper.getLoginData().userId
			},
			jsonData : printJobs,
			success : function(response) {
				try {
					if(!Ext.isEmpty(response.responseText)) {
						var result=response.responseText.split(",");
						if(result!=null && result.length>0 && !Ext.isEmpty(result[0])){
							window.open("gtnController/downloadReportToDrive" + "?fileName=" + result[0]+"&requestFrom=" + me.requestFrom+"&eorId="+printJobs[0].eorId);
						}
						if(result!=null && result.length >1 && !Ext.isEmpty(result[1]) && result[1].includes('The report for the following invoices is not available in the ClientDisk folder Please regenerate')){
							Ext.Msg.alert('Error', result[1]);
						}

					} else {
						Ext.Msg.ERROR('Status', 'File not found to download');
					}
					return;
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
	onAfterRender : function() {
		var me = this;
		me.getView().setTitle(me.requestFrom==='btnExportPayrollUploads'?'Export Payroll Reports':'Export Reports');
	}
});
