/**
 * Main -> Eor - Error/Warning window view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.batch.timecards.ErrorWin', {
	extend : 'Ext.window.Window',
	layout : 'border',
	modal : true,
	autoShow : true,
	width : 800,
	height : 500,
	title : 'Calc Billing Messages',
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	dynamicStore : null,
	items : [{
		xtype : 'grid',
		flex : 1,
		autoScroll : true,
		columns : [{
			xtype : 'rownumberer'
		},{
			text : 'Messages',
			dataIndex : 'computeMessage',
			minWidth : 100,
			flex : 1,
			hidden : false
		} ],
		store : {
			fields : [{
				name : 'computeMessage'
			} ]
		}
	
	}]
});