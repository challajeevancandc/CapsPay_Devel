/**
 * Admin's setup - W/C Code detail view
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.wccode.WcCode', {
	extend : 'Ext.container.Container',
	xtype : 'setup-wccode',
	title : 'W/C Code',
	requires : [ 'Ext.container.Container', 'Ext.grid.filters.Filters',
			'CapsPay.view.adminview.setup.wccode.WcCodeController',
			'CapsPay.view.adminview.setup.wccode.WcCodeModel',
			'CapsPay.view.adminview.setup.wccode.WcCodeForm' ],
	controller : 'setup-wccode-viewctrl',
	viewModel : {
		type : 'setup-wccode-viewmodel'
	},
	//added property to get the grid object and form xtype dynamically
	gridReference : 'wcCodeGrid',
	formReference : 'wcCodeForm',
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
		modelName : 'CapsPay.model.setup.WcCode',
		reference : 'wcCodeGrid',
		columns : [ {
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'WcCode Id',
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'wcCodeId'
		}, {
			text : 'Wc Code',
			minWidth : 200,
			dataIndex : 'wcCode',
			filterField : true 
		}, {
			text : 'Description',
			minWidth : 400,
			flex : 1,
			dataIndex : 'description',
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
			dataIndex : 'updateDatetime'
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
		flex : 1
	}, {
		xtype : 'setup-wccodeform',
		region : 'south',
		url : 'wcCodeController/saveOrUpdateWcCode',
		flex : 1,
		maxHeight : 160,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		isCopyBtn : false,
		permissionType : 'CfWcCode',
		reference : 'wcCodeForm'
	} ]
});