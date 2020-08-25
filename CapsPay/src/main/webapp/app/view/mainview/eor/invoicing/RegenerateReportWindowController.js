/**
 * Admin's setup - cost code search view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.eor.invoicing.RegenerateReportWindowController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.eor-invoicing-regeneratereportwindow-viewctrl',
	mixins : ['CapsPay.util.CommonToolbarFunction'],

	parentViewController : null,

	onSubmitBtnClick : function(btn) {
		var me = this;
		var currentForm = me.lookupReference('regenerateReportWindowForm').getValues();
		var selectedRecord = me.parentViewController.lookupReference('invoiceGroupListGrid').getSelectionModel().getSelection();
		var preInvoiceAuditList = [];
		var selectedId = "";
		for (var i = 0; i < selectedRecord.length; i++ ) {
			var paramsObject = {
				reportGroupId : currentForm.reportGroupId,
				invoiceGroupId : selectedRecord[i].get('invoiceGroupId'),
				invoiceGroupStatus : selectedRecord[i].get('invoiceGroupStatus'),
				projectId : selectedRecord[i].get('projectId'),
				isCheckReissue : selectedRecord[i].get('isCheckReissue'),
				userId : Helper.getLoginUserId()
			};
			preInvoiceAuditList.push(paramsObject);
			
			var selectionIndex = me.parentViewController.lookupReference('invoiceGroupListGrid').getStore().indexOf(selectedRecord[i]);
			var invoiceStore = me.parentViewController.getStore('invoiceList').getAt(selectionIndex);
			invoiceStore.set('invoiceGroupStatus', 'RUNNING');
			invoiceStore.commit();
			
			if (selectedRecord[i].get('invoiceGroupId')) {
				if (selectedId.length > 0)
					selectedId += ',';
				selectedId += selectedRecord[i].get('invoiceGroupId');
			}
		}
		
		me.getView().destroy();
		me.parentViewController.enableDisablebuttons(null);
		// write Ajay request
		me.sendAjaxRequestForFMSFileRefId('gtnController/getFMSFileRefId', preInvoiceAuditList);
		var msg = "Invoice Groups " + selectedId + " have been submitted for processing.  When the status has updated to 'Processed' the report can be viewed from Display Report.";

		Ext.Msg.show({
			title : 'Info',
			msg : msg,
			icon : Ext.Msg.INFO,
			buttons : Ext.Msg.OK
		});

	},

	sendAjaxRequestForFMSFileRefId : function(serviceUrl, preInvoiceAuditList) {
	var me = this;
	var preInvoiceAuditList1 = [];
	Ext.Ajax.setTimeout(6000000);
	Ext.Ajax.request({
		url : serviceUrl,
		timeout : 6000000, // 120 seconds
		method : 'POST',
		headers : {
			"Accept" : "application/json"
		},
		jsonData : preInvoiceAuditList,
		success : function(response) {
			try {
				Ext.MessageBox.hide();
				var record = Ext.decode(response.responseText);
				if (record != undefined) {
					if (record.isFMSFileRefidExist == 1 && !Permission.getIsMasterAdmin()) {
					var msg = "Invoice Reports already uploaded to FMS, Reports can not be regenerated. Please use Invoice Packet Report in Submit Report screen";
	
					Ext.Msg.show({
						title : 'Info',
						msg : msg,
						icon : Ext.Msg.INFO,
						buttons : Ext.Msg.OK
					});
				}
					
				if (record.isFMSFileRefidExist == 1 && Permission.getIsMasterAdmin()) {
					Ext.Msg.show({
						title : 'Confirm',
						msg : 'Invoice Reports already uploaded to FMS, are you sure you want to regenerate reports? \n Note: Regenerated report will be uploaded to FMS.',
						buttons : Ext.Msg.YESNO,
						icon : Ext.Msg.QUESTION,
						fn : function(btn) {
							if (btn === 'yes') {
								var preInvoiceAuditList1 = [];
								var paramsObject = {
									reportGroupId : record.reportGroupId,
									invoiceGroupId : record.invoiceGroupId,
									invoiceGroupStatus : record.invoiceGroupStatus,
									projectId : record.projectId,
									isCheckReissue : record.isCheckReissue,
									userId : Helper.getLoginUserId(),
									isFMSFileRefidExist : record.isFMSFileRefidExist
								};
								preInvoiceAuditList1.push(paramsObject);
								if(preInvoiceAuditList1 && preInvoiceAuditList1.length > 0 ){
									me.sendAjaxRequest('gtnController/generateInvoiceReports', preInvoiceAuditList1);
								}
							
							}else {
								return;
							}
						}

					});
					
					
				}
				if(record.isFMSFileRefidExist == 0){
					var preInvoiceAuditList1 = [];
					var paramsObject = {
						reportGroupId : record.reportGroupId,
						invoiceGroupId : record.invoiceGroupId,
						invoiceGroupStatus : record.invoiceGroupStatus,
						projectId : record.projectId,
						isCheckReissue : record.isCheckReissue,
						userId : Helper.getLoginUserId(),
						isFMSFileRefidExist : record.isFMSFileRefidExist
					};
					preInvoiceAuditList1.push(paramsObject);
					if(preInvoiceAuditList1 && preInvoiceAuditList1.length > 0 ){
						me.sendAjaxRequest('gtnController/generateInvoiceReports', preInvoiceAuditList1);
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
				//Ext.Msg.alert('Whoops', 'Something wrong happened!');
			}
		}
	});
},

sendAjaxRequest : function(serviceUrl, preInvoiceAuditList) {
	var me = this;
	Ext.Ajax.setTimeout(6000000);
	Ext.Ajax.request({
		url : serviceUrl,
		timeout : 6000000, // 120 seconds
		method : 'POST',
		headers : {
			"Accept" : "application/json"
		},
		jsonData : preInvoiceAuditList,
		success : function(response) {
			try {
//				var result = Ext.decode(response.responseText);
				if (response.responseText == 'success') {
					//As per the discussion with team and as part of message queue changes commented fetchInvoiceList 
					//me.parentViewController.fetchInvoiceList();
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
}
});