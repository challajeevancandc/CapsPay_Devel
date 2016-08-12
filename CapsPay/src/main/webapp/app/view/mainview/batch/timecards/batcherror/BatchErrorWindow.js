/**
 * Vendor Search window view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.batch.timecards.batcherror.BatchErrorWindow', {
	extend : 'Ext.window.Window',
	requires : ['CapsPay.view.mainview.batch.timecards.batcherror.BatchErrorWindowController',
	 			'CapsPay.view.mainview.batch.timecards.batcherror.BatchErrorWindowModel' ],
	controller : 'batch-timecards-batcherror-batcherror-viewctrl',
	viewModel : {
		type : 'batch-timecards-batcherror-batcherror-viewmodel'
	},
	xtype : 'batchErrorWindow',
	gridReference : 'batchErrorGrid',
	layout : 'border',
	modal : true,
	autoShow : true,
	width : 600,
	height : 300,
	title : 'Batch Processing Errors',
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		xtype : 'grid',
		reference : 'batchErrorGrid',
		modelName : 'CapsPay.model.timecard.FringeError',
		flex : 1,
		autoScroll : true,
//		 title : 'Fringe Errors',
		columns : [ {
			text : 'Message',
			dataIndex : 'computeMessage',
			flex : 1,
			minWidth : 150
		}],
		bind : {
			store : '{batchErrorList}'
		}
	}

	],
	buttons : [ {
		text : 'Ok',
		handler : function() {
			var me = this;
			me.up('window').destroy();
		}
	} ]
});