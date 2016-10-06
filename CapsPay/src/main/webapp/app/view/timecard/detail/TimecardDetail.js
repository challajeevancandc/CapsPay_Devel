/**
 * Timecard details window view
 * 
 * @author kamal
 */

Ext.define('CapsPay.view.timecard.detail.TimecardDetail', {
	extend : 'Ext.window.Window',
	requires : ['Ext.grid.Panel', 'CapsPay.view.timecard.detail.TimecardDetailController', 'Ext.window.Window'],
	controller : 'timecard-detail-viewctrl',
	modal : true,
	autoShow : true,
	width : 900,
	height : 500,
	closable : true,
	title : 'Details',
	initComponent : function() {
		var me = this;
		me.callParent(arguments);
		me.mon(Ext.getBody(), 'click', function(el, e) {
			me.close(me.closeAction);
		}, me, {
			delegate : '.x-mask'
		});
	},
	layout : {
		type : 'fit'
	},
	buttonAlign : 'left',
	items : [{
		xtype : 'grid',
		itemId : 'detailsGrid',
		viewConfig : {
			// based upon different dates in the row
			// color of grid row
			getRowClass : function(record, rowIndex, rowParams, store) {
				if (record.get('isColor') == 0) {
					return 'bw-grid-timecard-details';
				}
			}
		},
		flex : 1,
		scrollable : true,
		columns : [{
			xtype : 'rownumberer',
			resizable : true
		}, {
			text : 'Date',
			dataIndex : 'date',
			minWidth : 80,
			hideable : false,
			sortable : false,
			flex : 1
		}, {
			text : 'Units',
			dataIndex : 'hours',
			minWidth : 70,
			align : 'right',
			hideable : false,
			sortable : false,
			flex : 1
		}, {
			text : 'Mult',
			dataIndex : 'multiplier',
			align : 'left',
			minWidth : 70,
			sortable : false,
			flex : 1
		}, {
			text : 'Rate',
			dataIndex : 'hourlyPayRate',
			renderer : Ext.util.Format.numberRenderer('0.000000'),
			minWidth : 100,
			align : 'right',
			hideable : false,
			sortable : false,
			flex : 1
		}, {
			text : 'Type',
			dataIndex : 'payTypeCode',
			minWidth : 70,
			align : 'left',
			hideable : false,
			sortable : false,
			flex : 1
		}, {
			text : 'CostCode',
			dataIndex : 'costCode',
			align : 'left',
			minWidth : 70,
			hideable : false,
			sortable : false,
			flex : 1
		}, {
			text : 'Gross $',
			dataIndex : 'gross',
			align : 'right',
			renderer : Ext.util.Format.numberRenderer('0.00'),
			minWidth : 100,
			hideable : false,
			sortable : false,
			flex : 1
		}, {
			text : 'Job Title',
			dataIndex : 'jobTitle',
			align : 'left',
			minWidth : 200,
			hideable : false,
			sortable : false,
			flex : 1
		}, {
			text : 'Work State',
			dataIndex : 'workState',
			minWidth : 100,
			hidden : true,
			hideable : false,
			sortable : false,
			flex : 1
		}],
		store : {
			fields : ['date', 'hours', 'multiplier', 'hourlyPayRate', 'payTypeCode', 'costCode', 'gross', 'jobTitle', 'workState'],
			data : []
		}
	}],
	buttons : [{
		text : 'Close',
		handler : 'onDetailsCloseBtnClick'
	}, {
		text : 'Refresh List',
		handler : 'onDetailsRefreshBtnClick'
	}]
});