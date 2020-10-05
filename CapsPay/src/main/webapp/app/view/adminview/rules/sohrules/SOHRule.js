/**
 * ConsecDayRules detail view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.sohrules.SOHRule', {
	extend : 'Ext.container.Container',
	xtype : 'rules-sohrules',
	title : 'SOH Rules',
	requires : ['Ext.container.Container', 'CapsPay.view.adminview.rules.sohrules.SOHRuleController', 'CapsPay.view.adminview.rules.sohrules.SOHRuleModel', 'CapsPay.view.adminview.rules.sohrules.SOHRuleForm',
			'Ext.grid.Panel'],
	controller : 'rules-sohrules-viewctrl',
	viewModel : {
		type : 'rules-sohrules-viewmodel'
	},
	// added property to get the grid object and form xtype dynamically
	gridReference : 'sohRulesGrid',
	formReference : 'sohRulesForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [{
		region : 'center',
		xtype : 'customgrid',
		enableGridFilter : true,
		// this model name property is used to add column level filter based upon model data type
		modelName : 'CapsPay.model.rules.SOHRule',
		reference : 'sohRulesGrid',
		autoScroll : true,
		columns : [{
			xtype : 'rownumberer',
			width : 45,
			resizable : true
		}, {
			text : 'SOH Rule Id',
			width : 130,
			hidden : true,
			dataIndex : 'sohRuleId'
		}, {
			text : 'Update Count',
			width : 100,
			hidden : true,
			dataIndex : 'updateCount'
		}, {
			text : 'Rule Name',
			flex : 1,
			dataIndex : 'ruleName',
			filterField : true
		}, {
			text : 'Description',
			flex : 1,
			dataIndex : 'description',
			filterField : true
		}, {
			text : 'Is Active',
			width : 100,
			hidden : true,
			align : 'center',
			dataIndex : 'isActive'
		}, {
			text : 'Location',
			width : 100,
			flex : 1,
			align : 'center',
			dataIndex : 'workState'
		}, {
			text : 'Location Id',
			width : 100,
			hidden : true,
			flex : 1,
			align : 'center',
			dataIndex : 'locationId'
		}],
		bind : {
			store : '{sohRuleList}'
		},
		flex : 1
	}, {
		xtype : 'rules-sohrulesform',
		region : 'south',
		url : 'sohRulesController/saveOrUpdateSOHRule',
		flex : 1,
		maxHeight : 300,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		permissionType : 'HgRuleSpreadOfHours',
		reference : 'sohRulesForm'
	}]
});