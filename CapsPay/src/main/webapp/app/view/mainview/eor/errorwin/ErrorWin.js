/**
 * Main -> Eor - Error/Warning window view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.eor.errorwin.ErrorWin', {
	extend : 'Ext.window.Window',
	layout : 'border',
	modal : true,
	autoShow : true,
	width : 800,
	height : 500,
	title : 'GTN Messages',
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
		//store : this.dynamicStore
		/*store : Ext.create('Ext.data.Store',{
			fields : [{
				name : 'computeMessage'
			} ]
		})*/
		store : {
			fields : [{
				name : 'computeMessage'
			} ]
		}
	
	}/* {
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
			dataIndex : 'batchId',
			minWidth : 100,
			hidden : true
		}, {
			text : 'IdTimecard Header',
			dataIndex : 'timecardHeaderId',
			minWidth : 100,
			hidden : true
		}, {
			text : 'Messages',
			dataIndex : 'computeMessage',
			minWidth : 100,
			flex : 1,
			hidden : false
		} ],
		store : this.dynamicStore
	} */]
});