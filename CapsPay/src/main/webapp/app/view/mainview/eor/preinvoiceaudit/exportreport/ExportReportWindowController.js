/**
 * Admin's setup - cost code search view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.eor.preinvoiceaudit.exportreport.ExportReportWindowController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.eor-preinvoiceaudit-exportreport-exportreportwindow-viewctrl',
	mixins : ['CapsPay.util.CommonToolbarFunction'],

	parentViewController : null,
	invoiceGroupId : null,
	
	onExportToDirectoryBtnClick : function() {
		var me = this;
		var printJobs = me.preparePrintJobs(false);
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
				"isPreInvoice" : true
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
		var printJobs = me.preparePrintJobs(true);
		me.getView().destroy();
		me.sendAjaxRequestExportToEmail('gtnController/exportToEmail', printJobs);
	},
	
	preparePrintJobs : function(isEmailRequest){
		var me = this;
		var printJobs = [];
		var selectedRecord = me.parentViewController.lookupReference('preInvoiceAuditListGrid').getSelectionModel().getSelection();
		var officeId = me.parentViewController.lookupReference('cmbPreInvoiceOffice').getValue();
		
		
		
		for (var i = 0; i < selectedRecord.length; i++ ) {
			
			var currentForm = me.parentViewController.lookupReference('preInvoiceAuditForm').getValues();
			currentForm.userId = Helper.getLoginUserId();
			currentForm.officeId = officeId;
			delete currentForm.invoiceDate;
			
			var jobs = {};
			jobs = currentForm;
			jobs.eorId = Helper.getEorId();
			jobs.clientId = selectedRecord[i].get('clientId');
			jobs.projectId = selectedRecord[i].get('projectId');
			jobs.invoiceGroupId = selectedRecord[i].get('invoiceGroupId');
			jobs.batchType = selectedRecord[i].get('batchType');
			if(isEmailRequest && isEmailRequest == true) {
				jobs.userName = Helper.getLoginData().email;
			} else {
				jobs.userName = Helper.getLoginData().userId;
			}
			jobs.batchList = selectedRecord[i].get('batchList');
			jobs.invoiceList = selectedRecord[i].get('invoiceList');
			if(selectedRecord[i].get('invoiceRptName') != null){
				jobs.invoiceRptName = selectedRecord[i].get('invoiceRptName');
			}else{
				jobs.invoiceRptName = "Pre Invoice Audit";
			}
			
			printJobs.push(jobs);
		}
		return printJobs;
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
				"isPreInvoice" : true
			},
			jsonData : printJobs,
			success : function(response) {
				try {
					Helper.showMessage('INFO', 'The following reports have been emailed to '+ Helper.getLoginData().email , null, Ext.MessageBox.ALERT);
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
	},
	
	onExportToDriveBtnClick : function() {
		var me = this;
		var printJobs = me.preparePrintJobs(false);
		me.getView().destroy();
		if (printJobs.length > 10) {
			Helper.showMessage('Warning', "Please select only 10 invoices for Export reports to Drive", null, Ext.Msg.ALERT);
			return;
		} else {
			me.sendAjaxRequestExportToDrive('gtnController/exportReportsToDrive', printJobs);
		}
	},
	
	sendAjaxRequestExportToDrive : function(serviceUrl, printJobs) {
		var me = this;
		Ext.Ajax.setTimeout(600000);
		Ext.Ajax.request({
			url : serviceUrl,
			timeout : 6000000,
			method : 'POST',
			headers : {
				"Accept" : "application/json",
				"isPreInvoice" : true,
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
				}
			}
		});
	}
});
