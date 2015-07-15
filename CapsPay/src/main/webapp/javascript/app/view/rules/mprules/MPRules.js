/*
 * Meal Penalty rules detail view 
 * @author kshahu
 * */

Ext.define('CapsPay.view.rules.mprules.MPRules', {
	extend : 'Ext.container.Container',
	xtype : 'rules-mprules',
	title : 'Meal Penalty Rules',
	requires : [ 'Ext.container.Container',
			'CapsPay.view.rules.mprules.MPRulesController',
			'CapsPay.view.rules.mprules.MPRulesModel',
			'CapsPay.view.rules.mprules.MPRulesForm',
			'Ext.grid.Panel', 'Ext.grid.filters.Filters',
			'CapsPay.view.common.CustomGrid' ],
	controller : 'rules-mprules-viewctrl',
	viewModel : {
		type : 'rules-mprules-viewmodel'
	},
	//added property to get the grid object and form dynamically
	gridReference : 'mpRulesGrid',
	formReference : 'mpRulesForm',
	//End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		region : 'center',
		xtype : 'customgrid',
		reference : 'mpRulesGrid',
		titleText : 'Meal Penalties',
		columns : [ {
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'Mp Name',
			flex : 1,
			dataIndex : 'MpName'
		}, {
			text : 'Description',
			flex : 1,
			dataIndex : 'Description'
		}, {
			text : 'IdMeal Penalty',
			width : 100,
			hidden : true,
			dataIndex : 'IdMealPenalty'
		}, {
			text : 'Update Count',
			width : 100,
			hidden : true,
			dataIndex : 'UpdateCount'
		}, {
			text : 'MP Rule Num',
			width : 100,
			hidden : true,
			align : 'center',
			dataIndex : 'MPRuleNum'
		} ],
		bind : {
			store : '{mpRulesList}'
		},
		flex : 1
	}, {
		xtype : 'rules-mprulesform',
		region : 'south',
		url : '',
		flex : 1,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		reference : 'mpRulesForm'
	}

	]
});