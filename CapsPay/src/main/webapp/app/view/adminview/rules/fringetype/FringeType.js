/**
 * Admin's rules - Fringe Type view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.fringetype.FringeType', {
	extend : 'Ext.container.Container',
	xtype : 'rules-fringetype',
	title : 'Fringe Type',
	requires : [ 'Ext.container.Container', 'Ext.grid.filters.Filters',
			'CapsPay.view.adminview.rules.fringetype.FringeTypeController',
			'CapsPay.view.adminview.rules.fringetype.FringeTypeModel',
			'CapsPay.view.adminview.rules.fringetype.FringeTypeForm' ],
	controller : 'rules-fringetype-viewctrl',
	viewModel : {
		type : 'rules-fringetype-viewmodel'
	},
	// added property to get the grid object and form xtype dynamically
	gridReference : 'fringeTypeGrid',
	formReference : 'fringeTypeForm',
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
		modelName : 'CapsPay.model.rules.FringeType',
		reference : 'fringeTypeGrid',
		//titleText : 'Fringe Type',
		columns : [ {
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'FringeType Id',
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'fringeTypeId'
		}, {
			text : 'Update Count',
			minWidth : 130,
			hidden : true,
			flex : 1,
			dataIndex : 'updateCount'
		}, {
			text : 'Fringe Type',
			minWidth : 120,
			// flex : 1,
			dataIndex : 'fringeType'
		}, {
			text : 'Fringe Sub Type',
			minWidth : 150,
			// flex : 1,
			dataIndex : 'fringeSubType'
		}, {
			text : 'Description',
			minWidth : 200,
			flex : 1,
			dataIndex : 'description'
		}, {
			text : 'LiaGLAcct',
			minWidth : 100,
			// flex : 1,
			dataIndex : 'liableGLAccount'
		}, {
			text : 'Print Order',
			hidden : true,
			minWidth : 100,
			// flex : 1,
			dataIndex : 'printOrder'
		}, {
			text : 'Calc Order',
			minWidth : 100,
			hidden : true,
			// flex : 1,
			dataIndex : 'calcOrder'
		}, {
			text : 'Hol',
			minWidth : 50,
			width : 50,
			// flex : 1,
			dataIndex : 'isHoliday'
		}, {
			text : 'Vac',
			minWidth : 50,
			width : 50,
			// flex : 1,
			dataIndex : 'isVacation'
		}, {
			text : 'Pen',
			minWidth : 50,
			width : 50,
			// flex : 1,
			dataIndex : 'isPension'
		}, {
			text : 'Wel',
			minWidth : 50,
			width : 50,
			// flex : 1,
			dataIndex : 'isWelfare'
		}, {
			text : 'Ann',
			minWidth : 50,
			width : 50,
			// flex : 1,
			dataIndex : 'isAnnuity'
		}, {
			text : '401',
			minWidth : 50,
			width : 50,
			// flex : 1,
			dataIndex : 'is401k'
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
		} ],
		bind : {
			store : '{fringeTypeList}'
		},
		flex : 1
	}, {
		xtype : 'rules-fringetypeform',
		region : 'south',
		url : 'fringeTypeController/saveOrUpdateFringeType',
		flex : 2,
		maxHeight : 450,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		isCopyBtn : false,
		permissionType : 'FrFringeType',
		reference : 'fringeTypeForm'
	} ]
});