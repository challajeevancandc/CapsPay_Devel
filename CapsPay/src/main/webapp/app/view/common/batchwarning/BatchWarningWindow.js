/**
 * Timecard Batch File Selection
 * 
 * @author
 */

Ext.define('CapsPay.view.common.batchwarning.BatchWarningWindow', {
	extend : 'Ext.window.Window',
	requires : [ 'CapsPay.view.common.batchwarning.BatchWarningController', 'CapsPay.view.common.tcreviewbatchfileselection.TcReviewBatchFileSelectionStore'],
	controller : 'batch-batchwarning-viewctrl',
	
	xtype : 'batchWarningWindow',
	gridReference : 'batchWarningWindow',
	layout : 'border',
	modal : true,
	autoShow : true,
	closable : true, 
	width : 770,
	height : 500,
	title : 'Batch Processing Warnings',
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	
	items : [{
		xtype : 'grid',
		itemId : 'batchWarningWindow',
		reference : 'batchWarningWindow', 
		flex : 1,
		autoScroll : true,
		store : Ext.create('CapsPay.view.common.batchwarning.BatchWarningStore'),

		columns : [{
			text : 'Message',
			minWidth : 250,
			flex : 1,
			dataIndex : 'computeMessage'
		}],
		buttons : [{
		text : 'Ok',
		handler : function() {
			var me = this;
			me.up('window').destroy();
		}
	}]
		  		
	}]
});