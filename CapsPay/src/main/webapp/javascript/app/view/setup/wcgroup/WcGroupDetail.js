/**
 * Admin's setup - W/C Group detail view
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.wcgroup.WcGroupDetail', {
	extend : 'Ext.container.Container',
	xtype : 'setup-wcgroupdetail',
	title : 'W/C Group',
	requires : [ 'Ext.container.Container', 'Ext.grid.filters.Filters',
			'CapsPay.view.setup.wcgroup.WcGroupDetailController',
			'CapsPay.view.setup.wcgroup.WcGroupDetailModel',
			'CapsPay.view.setup.wcgroup.WcGroupForm' ],
	controller : 'setupwcgroupdetailctrl',
	viewModel : {
		type : 'setupwcgroupdetailviewmodel'
	},
	//added property to get the grid object and form xtype dynamically
	gridObjXtype : 'customgrid',
	formObjXtype : 'setupwcgroupform',
	//End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		region : 'center',
		xtype : 'customgrid',
		titleText : 'W/C Group',
		columns : [ {
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'IdWC Group',
			flex : 1,
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'id'
		}, {
			text : 'Wc Group',
			minWidth : 200,
			flex : 1,
			dataIndex : 'wCGroup'
		}, {
			text : 'Description',
			minWidth : 350,
			flex : 1,
			dataIndex : 'description'
		}, {
			text : 'Rev Gl Acct',
			minWidth : 200,
			flex : 1,
			dataIndex : 'revenueGlAcct'
		}, {
			text : 'Exp Ratio',
			minWidth : 200,
			flex : 1,
			dataIndex : 'expenseRatio'
		}, {
			text : 'Is Ot Premium',
			minWidth : 130,
			flex : 1,
			dataIndex : 'isOtPremium'
		}, {
			text : 'Is Exclude Corp',
			minWidth : 130,
			hidden : true,
			flex : 1,
			dataIndex : 'isExcludeCorp'
		}, {
			text : 'Is Active',
			minWidth : 100,
			hidden : true,
			flex : 1,
			dataIndex : 'isActive'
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
			renderer : Ext.util.Format.dateRenderer('Y-m-d'),
			dataIndex : 'updateDateTime'
		}, {
			text : 'Update Count',
			minWidth : 130,
			hidden : true,
			flex : 1,
			dataIndex : 'updateCount'
		} ],
		bind : {
			store : '{setupWcGroupList}'
		},
		flex : 1,
		listeners : {
			itemclick : 'onWcGroupSelect'
		}
	}, {
		xtype : 'setupwcgroupform',
		region : 'south',
		url : '',
		flex : 1,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		isCopyBtn : false,
		reference : 'setupwcgroupform'
	}

	]
});