/**
 * Admin's setup - W/C Code detail view
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.wccode.WcCodeDetail', {
	extend : 'Ext.container.Container',
	xtype : 'setup-wccodedetail',
	title : 'W/C Code',
	requires : [ 'Ext.container.Container', 'Ext.grid.filters.Filters',
			'CapsPay.view.setup.wccode.WcCodeDetailController',
			'CapsPay.view.setup.wccode.WcCodeDetailModel',
			'CapsPay.view.setup.wccode.WcCodeForm' ],
	controller : 'setupwccodedetailctrl',
	viewModel : {
		type : 'setupwccodedetailviewmodel'
	},
	//added property to get the grid object and form xtype dynamically
	gridObjXtype : 'customgrid',
	formObjXtype : 'setupwccodeform',
	//End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		region : 'center',
		xtype : 'customgrid',
		titleText : 'W/C Code Details',
		columns : [ {
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'IdWc Code',
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'id'
		}, {
			text : 'Wc Code',
			minWidth : 200,
			//flex : 1,
			dataIndex : 'wcCode'
		}, {
			text : 'Description',
			minWidth : 400,
			flex : 1,
			dataIndex : 'description'
		}, {
			text : 'Update User',
			minWidth : 130,
			hidden : true,
			flex : 1,
			dataIndex : 'updateUser'
		}, {
			text : 'updateDateTime',
			minWidth : 130,
			hidden : true,
			flex : 1,
			dataIndex : 'updateDateTime'
		}, {
			text : 'Update Count',
			minWidth : 130,
			hidden : true,
			flex : 1,
			dataIndex : 'updateCount'
		} ],
		bind : {
			store : '{setupWcCodeDetailList}'
		},
		flex : 1,
		listeners : {
			itemclick : 'onWcCodeDetailSelect'
		}
	}, {
		xtype : 'setupwccodeform',
		region : 'south',
		url : 'wcCodeController/saveOrUpdateWcCode',
		flex : 1,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		isCopyBtn : false,
		reference : 'setupwccodeform'
	} ]
});