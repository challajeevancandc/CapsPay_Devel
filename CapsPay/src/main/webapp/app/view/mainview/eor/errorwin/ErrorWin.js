/**
 * Main -> Eor - Error/Warning window view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.eor.errorwin.ErrorWin', {
	extend : 'Ext.window.Window',
	modal : true,
	autoShow : true,
	width : 700,
	height : 400,
	title : 'GTN Messages',
	layout : {
		type : 'fit'
	},
	// this property will be used to assigned the different type of store based upon condition
	dynamicStore : null,
	items : [ {
		xtype : 'grid',
		hideHeaders : true,
		autoScroll : true,
		viewConfig : {
			emptyText : 'No Errors/Warnings'
		},
		columns : [ {
			xtype : 'rownumberer'
		}, {
			text : 'IdMessage',
			dataIndex : 'idMessage',
			minWidth : 100,
			hidden : true
		}, {
			text : 'Process Type',
			dataIndex : 'processType',
			minWidth : 100,
			hidden : true
		}, {
			text : 'Severity',
			dataIndex : 'severity',
			minWidth : 100,
			hidden : true
		}, {
			text : 'IdBatch',
			dataIndex : 'idBatch',
			minWidth : 100,
			hidden : true
		}, {
			text : 'IdTimecard Header',
			dataIndex : 'idTimecardHeader',
			minWidth : 100,
			hidden : true
		}, {
			text : 'Messages',
			dataIndex : 'messages',
			minWidth : 100,
			flex : 1,
			hidden : false
		} ],
		store : this.dynamicStore
	} ]
});