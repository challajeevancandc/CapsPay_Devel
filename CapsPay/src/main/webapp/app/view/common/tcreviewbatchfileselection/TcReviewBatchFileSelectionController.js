/**
 * TimeCard Batch File Selection Controller
 * 
 * @author
 */

Ext.define('CapsPay.view.common.tcreviewbatchfileselection.TcReviewBatchFileSelectionController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.tcreviewbatchfileselection-viewctrl',
	
	
	onBeforeGridRecordSelect : function() {
	},
	
	onGridRecordSelect : function(view, selectedRecord, item, index, events){
		var me = this;
		var batchId = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getValue();
		var paramsObject = {
			fileRefId : selectedRecord.data.fileRefId,
			
		};	
		Ext.Ajax.setTimeout(360000);
			Ext.Ajax.request({
				url : 'timecardController/getTcReviewBatchUrlByFileRefId', 
				timeout : 360000,
				method : 'POST',
				params : paramsObject,
			success : function(response) {
				try {
					var url = response.responseText;
					if(url == '' || url == null){
						Ext.Msg.alert('Error','File not avaliable in IPCP for batch '+ batchId);	
					}else{					
						Helper.openURLInNewWindow(url);						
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
				}
			}
		});
	},
	
	onDownloadAllBtnClicked : function() {
		var me = this, view = me.getView();	
		var batchId = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getValue();
		Ext.Msg.alert('Info', 'Downloading is in progress and zip file will be downloaded in sometime');
		var paramsObject = {
			batchId : batchId,
			userId : Helper.getLoginData().userId,
			securityUserId : Helper.getLoginData().securityUserId	
		};	
		Ext.Ajax.setTimeout(600000);
			Ext.Ajax.request({
				url : 'timecardController/tcReviewBatchFilesToZip', 
				timeout : 600000,
				method : 'POST',
				params : paramsObject,
			success : function(response) {
				try {
					if(!Ext.isEmpty(response.responseText)) {
						Ext.MessageBox.hide();
						view.destroy();
						window.open("gtnController/downloadReportToDrive" + "?fileName=" + response.responseText+"&requestFrom=" + null+"&eorId="+null);
					} else {
						Ext.Msg.ERROR('Status', 'File not found to download');
					}
					return;
				} catch (ex) {
					if (ex.Message) {
						Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
					}
				}
			},
			failure : function(response) {
				if (response.responseText) {
					view.destroy();
					Ext.Msg.alert('Error', response.responseText);					
				}
			}
		});
	}
});