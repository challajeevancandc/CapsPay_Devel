/**
 * overtime rules detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.rules.otrules.OTRules', {
	extend : 'Ext.container.Container',
	xtype : 'rules-otrules',
	title : 'OT Rules',
	requires : [ 'Ext.container.Container',
			'CapsPay.view.adminview.rules.otrules.OTRulesController',
			'CapsPay.view.adminview.rules.otrules.OTRulesModel',
			'CapsPay.view.adminview.rules.otrules.OTRulesForm', 'Ext.grid.Panel',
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
//		titleText : 'Overtime Rule',
		reference : 'otRulesGrid',
		columns : [ {
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'Idhg Rule',
			flex : 1,
			hidden : true,
			dataIndex : 'IdhgRule'
		}, {
			text : 'Update Count',
			flex : 1,
			hidden : true,
			dataIndex : 'updateCount'
		}, {
			text : 'Rule Name',
			flex : 1,
			dataIndex : 'ruleName'
		}, {
			text : 'Description',
			flex : 1,
			dataIndex : 'description'
		}, {
			text : 'Standard',
			width : 100,
			align : 'center',
			hidden : true,
			dataIndex : 'isStandardRule'
		}, {
			text : 'Active',
			width : 100,
			align : 'center',
			dataIndex : 'isActive'
		} ],
		bind : {
			store : '{otRulesList}'
		},
		flex : 1
	}, {
		xtype : 'rules-otrulesform',
		region : 'south',
		 plugins: 'responsive',
		 responsiveConfig: {
             'height < 768': {
            	 maxHeight : 500
             },

             'height >= 800': {
            	 maxHeight : 600
             }
         },
		url : '',
//		flex : 4,
		//maxHeight : 500,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		reference : 'otRulesForm'
	}

	]
});