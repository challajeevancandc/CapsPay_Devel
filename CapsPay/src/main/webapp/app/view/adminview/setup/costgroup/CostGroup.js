/**
 * Admin's setup - cost group detail view
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.costgroup.CostGroup', {
	extend : 'Ext.container.Container',
	xtype : 'setup-costgroup',
	title : 'Cost Group',
	requires : [ 'Ext.container.Container', 'Ext.grid.filters.Filters',
			'CapsPay.view.adminview.setup.costgroup.CostGroupController',
			'CapsPay.view.adminview.setup.costgroup.CostGroupModel',
			'CapsPay.view.adminview.setup.costgroup.CostGroupForm' ],
	controller : 'setup-costgroup-viewctrl',
	viewModel : {
		type : 'setup-costgroup-viewmodel'
	},
	//added property to get the grid object and form xtype dynamically
	gridReference : 'costGroupGrid',
	formReference : 'costGroupForm',
	//End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		region : 'center',
		xtype : 'customgrid',
		enableGridFilter : true,
		// this model name property is used to add column level filter based
		// upon model data type
		modelName : 'CapsPay.model.setup.CostGroup',
		reference : 'costGroupGrid',
//		titleText : 'Cost Group',
	    enablePaging:{storeName : '{setupCostGroupList}'},
		columns : [ {
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'Cost Group Id',
			flex : 1,
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'costGroupId'
		}, {
			text : 'Cost Group',
			minWidth : 200,
			flex : 1,
			dataIndex : 'costGroup',
			filterField:{
				xtype:'textfield'
			}
		}, {
			text : 'Description',
			minWidth : 350,
			flex : 1,
			dataIndex : 'description',
			filterField:{
				xtype:'textfield'
			}
		}, {
			text : 'Acct Type',
			minWidth : 200,
			flex : 1,
			dataIndex : 'accountType',
			filterField:{
				xtype:'textfield'
			}
		}, {
			text : 'Update User',
			minWidth : 130,
			hidden : true,
			flex : 1,
			dataIndex : 'updateUser'
		}, {
			text : 'UpdateDateTime',
			minWidth : 130,
			hidden : true,
			flex : 1,
			dataIndex : 'updateDatetime'
		}, {
			text : 'Update Count',
			minWidth : 130,
			hidden : true,
			flex : 1,
			dataIndex : 'updateCount'
		} ],
		bind : {
			store : '{setupCostGroupList}'
		},
		flex : 1
	}, {
		xtype : 'setup-costgroupform',
		region : 'south',
		url : 'costGroupController/saveOrUpdateCostGroup',
		flex : 2,
		maxHeight : 190,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		isCopyBtn : true,
		permissionType : 'CcCostGroup',
		reference : 'costGroupForm'
	}

	]
});