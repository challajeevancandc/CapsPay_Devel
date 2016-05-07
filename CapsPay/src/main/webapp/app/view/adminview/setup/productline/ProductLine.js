/**
 * Admin's setup - product line detail view
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.productline.ProductLine', {
	extend : 'Ext.container.Container',
	xtype : 'setup-productline',
	title : 'Product Line',
	requires : [ 'Ext.container.Container', 'Ext.grid.filters.Filters',
			'CapsPay.view.adminview.setup.productline.ProductLineController',
			'CapsPay.view.adminview.setup.productline.ProductLineModel',
			'CapsPay.view.adminview.setup.productline.ProductLineForm' ],
	controller : 'setup-productline-viewctrl',
	viewModel : {
		type : 'setup-productline-viewmodel'
	},
	//added property to get the grid object and form xtype dynamically
	gridReference : 'productLineGrid',
	formReference : 'productLineForm',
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
		modelName : 'CapsPay.model.setup.ProductLine',
		reference : 'productLineGrid',
		titleText : 'Product Line',
		columns : [ {
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'Product Line Id',
			flex : 1,
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'productLineId'
		}, {
			text : 'Product Line',
			minWidth : 200,
			flex : 1,
			dataIndex : 'productLine',
			filterField : true 
		}, {
			text : 'Description',
			minWidth : 350,
			flex : 1,
			dataIndex : 'description',
			filterField : true 
		}, {
			text : 'Status',
			minWidth : 100,
			flex : 1,
			dataIndex : 'status',
			filterField : true 
		}, {
			text : 'Acct Mask',
			minWidth : 100,
			flex : 1,
			dataIndex : 'accountMask',
			filterField : true 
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
//			renderer : Ext.util.Format.dateRenderer('Y-m-d'),
			dataIndex : 'updateDatetime'
		}, {
			text : 'Update Count',
			minWidth : 130,
			hidden : true,
			flex : 1,
			dataIndex : 'updateCount'
		} ],
		bind : {
			store : '{setupProductLineList}'
		},
		flex : 1
	}, {
		xtype : 'setup-productlineform',
		region : 'south',
		url : 'productLineController/saveOrUpdateProductLine',
		flex : 2,
		maxHeight : 210,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		isCopyBtn : false,
		permissionType : 'AxProductLine',
		reference : 'productLineForm'
	}

	]
});