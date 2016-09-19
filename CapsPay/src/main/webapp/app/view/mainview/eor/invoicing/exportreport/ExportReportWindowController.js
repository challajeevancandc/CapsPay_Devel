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
		var paramsObject = {
			invoiceGroupId : me.invoiceGroupId,
			userId : Helper.getLoginUserId()
		};
		me.getView().destroy();
		me.sendAjaxRequestExportToDirectory('gtnController/exportToDirectory', paramsObject);
	},
	
	sendAjaxRequestExportToDirectory : function(serviceUrl, paramsObject) {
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
					Helper.showMessage('INFO', 'The following reports have been exported to user directory "'+ Helper.getLoginData().userId +'" in CAPS', null, Ext.MessageBox.ALERT);
					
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
