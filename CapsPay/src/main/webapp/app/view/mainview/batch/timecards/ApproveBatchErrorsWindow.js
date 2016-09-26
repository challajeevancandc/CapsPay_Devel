Ext.define('CapsPay.view.mainview.batch.timecards.ApproveBatchErrorsWindow', {
	extend : 'Ext.window.Window',
	requires : ['Ext.window.Window'],
	modal : true,
	autoShow : true,
	width : 600,
	height : 150,
	closable : true,
	scrollable : true,
	buttonAlign : 'center',
	title : 'Approve Batch Errors',
	layout : {
		type : 'fit'
	},
	items : [{
		xtype : 'textarea',
		itemId : 'batchErrorWindowId',
		readOnly : true
	}],
	buttons : [{
		text : 'Ok',
		handler : function() {
			var me = this;
			me.up('window').destroy();
		}
	}]
});