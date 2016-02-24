/**
 * Total window view
 * 
 * @author kamal
 */

Ext.define('CapsPay.view.mainview.batch.timecards.hourtimecard.TotalWindow', {
	extend : 'Ext.window.Window',
	requires : ['Ext.grid.Panel',
	             'Ext.window.Window'],
	modal : true,
	autoShow : true,
	width : 700,
	height : 500,
	closable : true,
	title : 'Totals',
	layout : {
		type : 'fit'
	},
	items : [{
		xtype : 'grid',
		itemId : 'totalsGrid',
		flex : 1,
		scrollable : true,
		hideHeaders : true,
		columns : [ {
			text : 'Type',
			dataIndex : 'type',
			minWidth : 150,
			sortable : false,
			flex : 1
		}, {
			text : 'Total',
			dataIndex : 'total',
			align : 'right',
			flex : 1,
			sortable : false,
			minWidth : 150
		}],
		store : {
			fields : ['type', 'total'],
			data : []
		}
	}
	]
});