/**
 * Admin's setup - cost code search view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.eor.invoicing.RegenerateReportWindowController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.eor-invoicing-regeneratereportwindow-viewctrl',
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	
	parentViewController : null,

	
	onSubmitBtnClick : function(btn){
		var me = this;
		var currentForm = me.lookupReference('regenerateReportWindowForm').getValues();
		var selectedRecord  = me.parentViewController.lookupReference('invoiceGroupListGrid');

		
//		var invioceDataDtoList = [];
		currentForm.updateUser = Helper.getLoginUserId();
		/*for (var i=0;i<selectedRecord.getSelection().length; i++) {
			var invoiceGroupId = selectedRecord.getSelection()[i].get('invoiceGroupId');
			currentForm.invoiceGroupId = invoiceGroupId;
//			invioceDataDtoList.push(invoiceGroupId);			
		}*/
//		currentForm.invioceDataDtoList = invioceDataDtoList;
		var paramsObject = {
	   		reportGroupId : currentForm.reportGroupId,
	   		invoiceGroupId : selectedRecord.getSelection()[0].get('invoiceGroupId'),
	   		invoiceGroupStatus : selectedRecord.getSelection()[0].get('invoiceGroupStatus'),
	   		projectId : selectedRecord.getSelection()[0].get('projectId'),
	   		isCheckReissue : selectedRecord.getSelection()[0].get('isCheckReissue'),
	   		userId : Helper.getLoginUserId()
	   		/*, isConsolidate : 0*/
		};
		
		var selectionIndex = me.parentViewController.lookupReference('invoiceGroupListGrid').getSelectionModel().selectionStartIdx;
		var invoiceStore = me.parentViewController.getStore('invoiceList').getAt(selectionIndex); 
		me.parentViewController.getStore('invoiceList').getAt(selectionIndex).set('invoiceGroupStatus', 'RUNNING');
		me.parentViewController.getStore('invoiceList').getAt(selectionIndex).commit();
		
		me.getView().destroy();
		me.parentViewController.enableDisablebuttons(null);
		// write Ajay request 
		me.sendAjaxRequest('submitReportController/generateReports', paramsObject, invoiceStore);
		
		var selectedId = "";
		for (var i=0;i<selectedRecord.getSelection().length; i++) {
			if (selectedRecord.getSelection()[i].get('invoiceGroupId')) {
                if (selectedId.length > 0) selectedId += ',';
                selectedId += selectedRecord.getSelection()[i].get('invoiceGroupId');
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
	sendAjaxRequest : function(serviceUrl, paramsObject, invoiceStore) {
		var me = this;
		Ext.Ajax.setTimeout(360000);
		Ext.Ajax.request({
			url : serviceUrl,
			timeout: 360000, //120 seconds
			method : 'POST',
			jsonData : paramsObject,
			//jsonData : formValues,
			success : function(response) {
				try {
					var result = Ext.decode(response.responseText);
					if (result) {
						me.parentViewController.onRefreshBtnClick();
					}
				} catch (ex) {
					//Hide the progress bar upon success of operation
					Ext.MessageBox.hide();
					Ext.Msg.alert('Status', 'Exception: ' + ex.Message);

				}
			},
			failure : function(response) {
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				} else {
					Ext.Msg.alert('Whoops', 'Something wrong happened!');
				}
			}
		});
	}
				
});
