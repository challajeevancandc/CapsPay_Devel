/**
 * overtime rules detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.rules.otrules.OTRules', {
	extend : 'Ext.container.Container',
	xtype : 'rules-otrules',
	title : 'OT Rules',
	requires : [ 'Ext.container.Container',
			'CapsPay.view.rules.otrules.OTRulesController',
			'CapsPay.view.rules.otrules.OTRulesModel',
			'CapsPay.view.rules.otrules.OTRulesForm', 'Ext.grid.Panel',
			'Ext.grid.filters.Filters', 'CapsPay.view.common.CustomGrid' ],
	controller : 'rules-otrules-viewctrl',
	viewModel : {
		type : 'rules-otrules-viewmodel'
	},
	// added property to get the grid object and form xtype dynamically
	gridReference : 'otRulesGrid',
	formReference : 'otRulesForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		region : 'center',
		xtype : 'customgrid',
		titleText : 'Overtime Rule',
		reference : 'otRulesGrid',
		columns : [ {
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'Rule Name',
			flex : 1,
			dataIndex : 'RuleName'
		}, {
			text : 'Description',
			flex : 1,
			dataIndex : 'Description'
		}, {
			text : 'Idhg Rule',
			flex : 1,
			hidden : true,
			dataIndex : 'IdhgRule'
		}, {
			text : 'Update Count',
			flex : 1,
			hidden : true,
			dataIndex : 'UpdateCount'
		}, {
			text : 'Standard',
			width : 100,
			align : 'center',
			dataIndex : 'Standard'
		}, {
			text : 'Active',
			width : 100,
			align : 'center',
			dataIndex : 'Active'
		} ],
		bind : {
			store : '{otRulesList}'
		},
		flex : 1
	}, {
		xtype : 'rules-otrulesform',
		region : 'south',
		url : '',
		flex : 1,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		reference : 'otRulesForm'
	}

	]
});