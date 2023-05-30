/**
 * Timecard Batch File Selection
 * 
 * @author
 */

Ext.define('CapsPay.view.common.tcreviewbatchfileselection.TcReviewBatchFileSelection', {
	extend : 'Ext.window.Window',
	requires : ['CapsPay.view.common.tcreviewbatchfileselection.TcReviewBatchFileSelectionController', 'CapsPay.view.common.CustomGrid', 'CapsPay.view.common.tcreviewbatchfileselection.TcReviewBatchFileSelectionStore'],
	controller : 'tcreviewbatchfileselection-viewctrl',
	
	xtype : 'tcreviewBatchFileSelectionWindow',
	gridReference : 'tcreviewBatchFileGrid',
	modal : true,
	autoShow : true,
	closable : true, 
	width : 770,
	height : 500,
	title : 'Please click on below filename to open the file',
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	items : [{
		xtype : 'customgrid',
		itemId : 'tcReviewBatchFileGrid',
		reference : 'tcReviewBatchFileGrid', 
		flex : 1,
		autoScroll : true,
		//selType : 'checkboxmodel',
		store : Ext.create('CapsPay.view.common.tcreviewbatchfileselection.TcReviewBatchFileSelectionStore'),
		listener :{
			itemclick : 'onGridRecordSelect'
		},
		columns : [{
			text : 'File Name',
			width : 770,
			dataIndex : 'uploadFileName',
			renderer: function (value) {
    			return '<a href="#">'+value+'</a>';
			}
		}],
		  		
	}],
	bbar : ['->', {
		xtype : 'button',
		text : 'Download All',
		iconCls: 'x-fa fa-download',
		//disabled : true,
		reference : 'downloadAllBtn',
		handler : 'onDownloadAllBtnClicked'
	}]
});