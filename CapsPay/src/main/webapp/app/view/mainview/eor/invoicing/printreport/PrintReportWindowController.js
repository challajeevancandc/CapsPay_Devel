/**
 * Admin's setup - cost code search view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.eor.invoicing.printreport.PrintReportWindowController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.eor-invoicing-printreport-printreportwindow-viewctrl',
	mixins : ['CapsPay.util.CommonToolbarFunction'],

	parentViewController : null,
	printJobs : [],
	
	onPrintBtnClick : function() {
		var me = this;
		var copies = me.lookupReference('numberOfCopies').getValue();
		for (var i = 0; i < me.printJobs.length; i++ ) {
			me.printJobs[i].copies = copies;
		}
		me.getView().destroy();
		// write Ajay request
		me.sendAjaxRequestPrintReports('gtnController/printReports', me.printJobs);
	},
	sendAjaxRequestPrintReports : function(serviceUrl, printJobs) {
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
			success : function(response) {
				try {
//					var result = Ext.decode(response.responseText);
					if (response.responseText == 'success') {
						me.parentViewController.onRefreshBtnClick();
					}
				} catch (ex) {
					// Hide the progress bar upon success of operation
					Ext.MessageBox.hide();
					if (ex.message) {
						Ext.Msg.alert('Status', 'Exception: ' + ex.message);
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
