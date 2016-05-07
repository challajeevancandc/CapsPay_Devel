/**
 * Admin's setup - Category Type detail view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.setup.categorytype.CategoryType', {
	extend : 'Ext.container.Container',
	xtype : 'setup-categorytype',
	title : 'Category Type',
	requires : [ 'Ext.container.Container', 'Ext.grid.filters.Filters',
			'CapsPay.view.adminview.setup.categorytype.CategoryTypeController',
			'CapsPay.view.adminview.setup.categorytype.CategoryTypeModel',
			'CapsPay.view.adminview.setup.categorytype.CategoryTypeForm' ],
	controller : 'setup-categorytype-viewctrl',
	viewModel : {
		type : 'setup-categorytype-viewmodel'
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
		enableGridFilter : true,
		// this model name property is used to add column level filter based
		// upon model data type
		modelName : 'CapsPay.model.setup.CategoryType',
		reference : 'categoryTypeGrid',
		columns : [ {
			xtype : 'rownumberer',
			resizable : true,
			width : 45
		}, {
			text : 'CategoryTypeId',
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'categoryTypeId'
		}, {
			text : 'EorId',
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'eorId'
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
			dataIndex : 'categoryType',
			filterField:true 
		}, {
			text : 'Description',
			minWidth : 400,
			flex : 1,
			dataIndex : 'description',
			filterField:true 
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
		permissionType : 'CcCatType',
		reference : 'categoryTypeForm'
	} ]
});