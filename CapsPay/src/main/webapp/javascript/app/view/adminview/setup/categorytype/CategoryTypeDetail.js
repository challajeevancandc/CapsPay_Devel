/**
 * Admin's setup - Category Type detail view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.setup.categorytype.CategoryTypeDetail', {
	extend : 'Ext.container.Container',
	xtype : 'setup-categorytypedetail',
	title : 'Category Type',
	requires : [ 'Ext.container.Container', 'Ext.grid.filters.Filters',
			'CapsPay.view.adminview.setup.categorytype.CategoryTypeDetailController',
			'CapsPay.view.adminview.setup.categorytype.CategoryTypeDetailModel',
			'CapsPay.view.adminview.setup.categorytype.CategoryTypeForm' ],
	controller : 'setup-categorytypedetail-viewctrl',
	viewModel : {
		type : 'setup-categorytypedetail-viewmodel'
	},
	// added property to get the grid object and form xtype dynamically
	// gridObjXtype : 'customgrid',
	// formObjXtype : 'setupcategorytypeform',
	gridReference : 'categoryTypeGrid',
	formReference : 'categoryTypeForm',
	// End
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
		modelName : 'CapsPay.model.setup.CategoryType',
		reference : 'categoryTypeGrid',
		titleText : 'Category Type',
		columns : [ {
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'Idcat Type',
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'id'
		}, {
			text : 'Ideor',
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'id'
		}, {
			text : 'updateDateTime',
			minWidth : 130,
			hidden : true,
			flex : 1,
			dataIndex : 'updateDatetime'
		}, {
			text : 'Update User',
			minWidth : 130,
			hidden : true,
			flex : 1,
			dataIndex : 'updateUser'
		}, {
			text : 'UpdateCount',
			minWidth : 130,
			hidden : true,
			flex : 1,
			dataIndex : 'updateCount'
		}, {
			text : 'Category Type',
			minWidth : 200,
			// flex : 1,
			dataIndex : 'catType'
		}, {
			text : 'Description',
			minWidth : 400,
			flex : 1,
			dataIndex : 'description'
		} ],
		bind : {
			store : '{setupCategoryTypeList}'
		},
		flex : 1
	}, {
		xtype : 'setup-categorytypeform',
		region : 'south',
		url : 'categoryTypeController/saveOrUpdateCategoryType',
		flex : 1,
		maxHeight : 170,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		isCopyBtn : false,
		reference : 'categoryTypeForm'
	} ]
});