/**
 * Rules window view
 * 
 * @author kamal
 */

Ext.define('CapsPay.view.timecard.RulesWindow', {
	extend : 'Ext.window.Window',
	requires : ['Ext.grid.Panel', 'Ext.window.Window'],
	modal : true,
	autoShow : true,
	width : 700,
	height : 500,
	closable : true,
	title : 'Rules used in Calculation',
	layout : {
		type : 'fit'
	},
	initComponent : function() {
		var me = this;
		me.callParent(arguments);
		me.mon(Ext.getBody(), 'click', function(el, e) {
			me.close(me.closeAction);
		}, me, {
			delegate : '.x-mask'
		});
	},
	items : [{
		xtype : 'grid',
		viewConfig : {
			enableTextSelection : true,
		},
		itemId : 'rulesGrid',
		flex : 1,
		scrollable : true,
		hideHeaders : true,
		columns : [{
			text : 'ruleName',
			dataIndex : 'ruleName',
			minWidth : 150,
			sortable : false,
			flex : 1
		}],
		store : {
			fields : ['ruleName'],
			data : []
		}
	}]
});