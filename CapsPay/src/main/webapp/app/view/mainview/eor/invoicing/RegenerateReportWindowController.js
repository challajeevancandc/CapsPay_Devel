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
		me.sendAjaxRequest('gtnController/generateInvoiceReports', preInvoiceAuditList);

		var msg = "Invoice Groups " + selectedId + " have been submitted for processing.  When the status has updated to 'Processed' the report can be viewed from Display Report.";

		Ext.Msg.show({
			title : 'Info',
			msg : msg,
			icon : Ext.Msg.INFO,
			buttons : Ext.Msg.OK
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
//					var result = Ext.decode(response.responseText);
					if (response.responseText == 'success') {
						me.parentViewController.fetchInvoiceList();
					}
					for(var i=0;i < preInvoiceAuditList.length; i++){
						me.checkInvoiceProcessed(preInvoiceAuditList[i].invoiceGroupId);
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
	checkInvoiceProcessed : function(invoicGrpId){
		var me = this;
		var status = Helper.getInvoiceStatus(invoicGrpId);
		if(status.toUpperCase() != 'RUNNING' && status.toUpperCase() != 'QUEUE') {
			me.parentViewController.onRefreshBtnClick();
			message = 'Regenerate report has processed for Invoice #'+invoicGrpId;
			/*Ext.Msg.show({
				title : 'Status',
				msg : message,
				buttons : Ext.Msg.OK,
				icon : Ext.Msg.INFO,
				fn : function(btn) {
					if (btn == 'ok') {
						console.log("trigger processed");							
					}
				}
			});*/
			return;
		} else {
			setTimeout(function() {
				me.checkInvoiceProcessed(invoicGrpId);
			}, 10000);
		}
	}

});
