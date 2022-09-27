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
		var me = this, view = me.getView();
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
						Ext.Msg.alert('Error','There is no Timecard Review file linked to batch '+ batchId);	
					}else{						
						Helper.openURLInNewWindow(url);
						view.destroy();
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