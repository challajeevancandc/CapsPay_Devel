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
		var preInvoiceAudit = [];
		for (var i = 0; i < selectedRecord.length; i++ ) {
			var paramsObject = {
				reportGroupId : currentForm.reportGroupId,
				invoiceGroupId : selectedRecord[i].get('invoiceGroupId'),
				invoiceGroupStatus : selectedRecord[i].get('invoiceGroupStatus'),
				projectId : selectedRecord[i].get('projectId'),
				isCheckReissue : selectedRecord[i].get('isCheckReissue'),
				userId : Helper.getLoginUserId()
			};
			preInvoiceAudit.push(paramsObject);
		}
		
		for (var i = 0; i < selectedRecord.length; i++ ) {
			var selectionIndex = me.parentViewController.lookupReference('invoiceGroupListGrid').getStore().indexOf(selectedRecord[i]);
			var invoiceStore = me.parentViewController.getStore('invoiceList').getAt(selectionIndex);
			invoiceStore.set('invoiceGroupStatus', 'RUNNING');
			invoiceStore.commit();
		}
//		var selectionIndex = me.parentViewController.lookupReference('invoiceGroupListGrid').getSelectionModel().selectionStartIdx;
//		var invoiceStore = me.parentViewController.getStore('invoiceList').getAt(selectionIndex);
//		me.parentViewController.getStore('invoiceList').getAt(selectionIndex).set('invoiceGroupStatus', 'RUNNING');
//		me.parentViewController.getStore('invoiceList').getAt(selectionIndex).commit();

		me.getView().destroy();
		me.parentViewController.enableDisablebuttons(null);
		// write Ajay request
		me.sendAjaxRequest('gtnController/generateReports', preInvoiceAudit);

		var selectedId = "";
		for (var i = 0; i < selectedRecord.length; i++ ) {
			if (selectedRecord[i].get('invoiceGroupId')) {
				if (selectedId.length > 0)
					selectedId += ',';
				selectedId += selectedRecord[i].get('invoiceGroupId');
			}
		}
		var msg = "Invoice Groups " + selectedId + " have been submitted for processing.  When the status has updated to 'Processed' the report can be viewed from Display Report.";

		Ext.Msg.show({
			title : 'Info',
			msg : msg,
			icon : Ext.Msg.INFO,
			buttons : Ext.Msg.OK
		});

	},
	sendAjaxRequest : function(serviceUrl, preInvoiceAudit) {
		var me = this;
		Ext.Ajax.setTimeout(6000000);
		Ext.Ajax.request({
			url : serviceUrl,
			timeout : 6000000, // 120 seconds
			method : 'POST',
			headers : {
				"Accept" : "application/json"
			},
			jsonData : preInvoiceAudit,
			success : function(response) {
				try {
					var result = Ext.decode(response.responseText);
					if (result) {
						me.parentViewController.onRefreshBtnClick();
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
