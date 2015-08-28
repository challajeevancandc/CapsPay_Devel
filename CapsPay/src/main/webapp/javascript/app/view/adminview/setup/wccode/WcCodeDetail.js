/**
 * Admin's setup - W/C Code detail view
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.wccode.WcCodeDetail', {
	extend : 'Ext.container.Container',
	xtype : 'setup-wccodedetail',
	title : 'W/C Code',
	requires : [ 'Ext.container.Container', 'Ext.grid.filters.Filters',
			'CapsPay.view.adminview.setup.wccode.WcCodeDetailController',
			'CapsPay.view.adminview.setup.wccode.WcCodeDetailModel',
			'CapsPay.view.adminview.setup.wccode.WcCodeForm' ],
	controller : 'setup-wccodedetail-viewctrl',
	viewModel : {
		type : 'setup-wccodedetail-viewmodel'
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
		// this model name property is used to add column level filter based
		// upon model data type
		modelName : 'CapsPay.model.setup.WcCode',
		reference : 'wcCodeGrid',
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
		reference : 'wcCodeForm'
	} ]
});