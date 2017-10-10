/**
 * Timecard details window view
 * 
 * @author kamal
 */

Ext.define('CapsPay.view.timecard.total.TimecardTotal', {
	extend : 'Ext.window.Window',
	requires : ['Ext.grid.Panel', 'Ext.window.Window'],
	// controller : 'timecard-detail-viewctrl',
	modal : true,
	floating: true,
	autoShow : true,
	width : 600,
	height : 350,
	closable : true,
	title : 'Totals',
	layout : {
		type : 'fit'
	},
	initComponent : function() {
		var me = this;
		me.callParent(arguments);
		/*me.mon(Ext.getBody(), 'click', function(el, e) {
			me.close(me.closeAction);
		}, me, {
			delegate : '.x-mask'
		});*/
	},
	buttonAlign : 'left',
	items : [{
		xtype : 'grid',
		itemId : 'totalsGrid',
		flex : 1,
		scrollable : true,
		columns : [{
			text : 'Total',
			dataIndex : 'keyField',
			minWidth : 80,
			hideable : false,
			sortable : false,
			flex : 1
		}, {
			text : 'Amount',
			dataIndex : 'valueField',
			minWidth : 70,
			align : 'right',
			hideable : false,
			sortable : false,
			flex : 1
		}],
		store : {
			fields : ['keyField', 'valueField'],
			data : []
		}
	}]
});