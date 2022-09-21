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
			fileReferenceId : selectedRecord.data.reviewFileReferenceId,
			
		};	
		Ext.Ajax.setTimeout(360000);
			Ext.Ajax.request({
				url : 'timecardController/getTcReviewBatchUrlByFileRefId', 
				timeout : 360000,
				method : 'POST',
				params : paramsObject,
			success : function(response) {
				try {
					var record = Ext.util.JSON.decode(response.responseText);
					if(record[0].url == '' || record[0].url == null){
						Ext.Msg.alert('Error','There is no payroll file linked to batch '+ paramsObject.batchId);	
					}else{
						
						var tcUrlResult = record[0].url;
						if(tcUrlResult){
							Helper.openURLInNewWindow(tcUrlResult);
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
				}
			}
		});
	}
});