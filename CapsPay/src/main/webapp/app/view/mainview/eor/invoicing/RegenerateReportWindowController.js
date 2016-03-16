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
		var paramsObject = {
 		   		reportGroupId : currentForm.reportGroupId,
 		   		//invoiceGroupId : selectedRecord.getSelection()[i].get('invoiceGroupId'),
 		   		userId : Helper.getLoginUserId()
        };
		
		
		var invioceDataDtoList = [];
		for (var i=0;i<selectedRecord.getSelection().length; i++) {
			currentForm.invoiceGroupId = selectedRecord.getSelection()[i].get('invoiceGroupId');
			currentForm.updateUser = Helper.getLoginUserId();
			invioceDataDtoList.push(currentForm);			
		}
		
		me.getView().destroy();
		
		// write Ajay request 
		me.sendAjaxRequest('invoiceController/reGenerateReports', invioceDataDtoList);
		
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
	sendAjaxRequest : function(serviceUrl, invioceDataDtoList){
		Ext.Ajax.setTimeout(120000);
		Ext.Ajax.request({
			url : serviceUrl,
			timeout: 120000, //120 seconds
			method : 'POST',
			jsonData : invioceDataDtoList,
			//jsonData : formValues,
			success : function(response) {
				try {
					var result = response.responseText;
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
