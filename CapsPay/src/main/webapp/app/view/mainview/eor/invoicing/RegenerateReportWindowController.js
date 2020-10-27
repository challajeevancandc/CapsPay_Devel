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
		var invoiceGroupStatus = selectedRecord[0].get('invoiceGroupStatus');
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
			
			if(invoiceGroupStatus != 'Sent to GL'){
			var selectionIndex = me.parentViewController.lookupReference('invoiceGroupListGrid').getStore().indexOf(selectedRecord[i]);
			var invoiceStore = me.parentViewController.getStore('invoiceList').getAt(selectionIndex);
			invoiceStore.set('invoiceGroupStatus', 'RUNNING');
			invoiceStore.commit();
			}
			
			if (selectedRecord[i].get('invoiceGroupId')) {
				if (selectedId.length > 0)
					selectedId += ',';
				selectedId += selectedRecord[i].get('invoiceGroupId');
			}
		}
		
		me.getView().destroy();
		me.parentViewController.enableDisablebuttons(null);
		// write Ajay request
		if(invoiceGroupStatus = 'Sent to GL'){
			me.sendAjaxRequestForFMSFileRefId('gtnController/getFMSFileRefId', selectedId, preInvoiceAuditList,selectedRecord);
		} else {
			me.sendAjaxRequest(preInvoiceAuditList, selectedId);
			var msg = "Invoice Groups " + selectedId + " have been submitted for processing.  When the status has updated to 'Processed' the report can be viewed from Display Report.";
			Ext.Msg.show({
				title : 'Info',
				msg : msg,
				icon : Ext.Msg.INFO,
				buttons : Ext.Msg.OK
			});
	    }
	},
	
	sendAjaxRequestForFMSFileRefId : function(serviceUrl, selectedId, preInvoiceAuditList,selectedRecord) {
	var me = this;
	Ext.Ajax.setTimeout(6000000);
	Ext.Ajax.request({
		url : serviceUrl,
		timeout : 6000000, // 120 seconds
		method : 'POST',
		headers : {
			"Accept" : "application/json"
		},
		jsonData : selectedId,
		success : function(response) {
			try {
				Ext.MessageBox.hide();
				var IsFMSFileRefidExist = Ext.decode(response.responseText);

					if (IsFMSFileRefidExist == true && !Permission.getIsMasterAdmin()) {
						var msg = "Invoice Reports already uploaded to FMS, Reports can not be regenerated. Please use Invoice Packet Report in Submit Report screen";
						Ext.Msg.show({
							title : 'Info',
							msg : msg,
							icon : Ext.Msg.INFO,
							buttons : Ext.Msg.OK
						});
					}
					
				if (IsFMSFileRefidExist == true && Permission.getIsMasterAdmin()) {
					Ext.Msg.show({
						title : 'Confirm',
						msg : 'Invoice Reports already uploaded to FMS, are you sure you want to regenerate reports? <br><br> Note: Regenerated report will be uploaded to FMS.',
						buttons : Ext.Msg.YESNO,
						icon : Ext.Msg.QUESTION,
						fn : function(btn) {
							if (btn === 'yes') {
								if(preInvoiceAuditList && preInvoiceAuditList.length > 0 ){
									me.getInvoiceStore(selectedRecord);
									me.sendAjaxRequest(preInvoiceAuditList, selectedId);
								}
							
							}else {
								return;
							}
						}
					});
				}
				if(IsFMSFileRefidExist == false){
					if(preInvoiceAuditList && preInvoiceAuditList.length > 0 ){
						me.getInvoiceStore(selectedRecord);
						me.sendAjaxRequest(preInvoiceAuditList, selectedId);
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
getInvoiceStore : function(selectedRecord){
	var me = this;
	for (var i = 0; i < selectedRecord.length; i++ ) {
		var selectionIndex = me.parentViewController.lookupReference('invoiceGroupListGrid').getStore().indexOf(selectedRecord[i]);
		var invoiceStore = me.parentViewController.getStore('invoiceList').getAt(selectionIndex);
		invoiceStore.set('invoiceGroupStatus', 'RUNNING');
		invoiceStore.commit();
	}
},

sendAjaxRequest : function(preInvoiceAuditList,selectedId) {
	var me = this;
	var params= {
		selectedId : selectedId
    };
	Ext.Ajax.setTimeout(6000000);
	Ext.Ajax.request({
		url : 'gtnController/generateInvoiceReports?selectedId=' + selectedId,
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
					if(Helper.getLoginData() && Helper.getLoginData().queueEnabled == false){
						me.parentViewController.fetchInvoiceList();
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
}

});