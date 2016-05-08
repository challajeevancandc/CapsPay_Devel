/**
 * Admin's rules - Fringe Rule view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.fringerule.FringeRule', {
	extend : 'Ext.container.Container',
	xtype : 'rules-fringerule',
	title : 'Fringe Rule',
	requires : [ 'Ext.container.Container', 'Ext.grid.filters.Filters',
			'CapsPay.view.adminview.rules.fringerule.FringeRuleController',
			'CapsPay.view.adminview.rules.fringerule.FringeRuleModel',
			'CapsPay.view.adminview.rules.fringerule.FringeRuleForm' ],
	controller : 'rules-fringerule-viewctrl',
	viewModel : {
		type : 'rules-fringerule-viewmodel'
	},
	// added property to get the grid object and form xtype dynamically
	gridReference : 'fringeRuleGrid',
	formReference : 'fringeRuleForm',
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
		modelName : 'CapsPay.model.rules.FringeRule',
		reference : 'fringeRuleGrid',
		//titleText : 'Fringe Rule',
		columns : [ {
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'FringeRule Id',
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'fringeRuleId'
		}, {
			text : 'Update Count',
			minWidth : 130,
			hidden : true,
			flex : 1,
			dataIndex : 'updateCount'
		}, {
			text : 'Fringe Code',
			minWidth : 200,
			// flex : 1,
			dataIndex : 'fringeCode',
			filterField : true
		}, {
			text : 'Fringe Description',
			minWidth : 400,
			flex : 1,
			dataIndex : 'fringeDescription',
			filterField : true
		}, {
			text : 'Update User',
			minWidth : 130,
			hidden : true,
			flex : 1,
			dataIndex : 'updateUser'
		}, {
			text : 'UpdateDatetime',
			minWidth : 130,
			hidden : true,
			flex : 1,
			dataIndex : 'updateDatetime'
		} ],
		bind : {
			store : '{fringeRuleList}'
		},
		flex : 1
	}, {
		xtype : 'rules-fringeruleform',
		region : 'south',
		url : 'fringeRuleController/saveOrUpdateFringeRule',
		flex : 1,
		maxHeight : 250,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		isCopyBtn : false,
		permissionType : 'FrFringeRule',
		reference : 'fringeRuleForm'
	} ]
});