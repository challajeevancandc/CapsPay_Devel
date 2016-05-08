/**
 * ConsecDayRules detail view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.consecdayrules.ConsecDayRules', {
	extend : 'Ext.container.Container',
	xtype : 'rules-consecdayrules',
	title : 'OT Long Day Rules',
	requires : [ 'Ext.container.Container',
	        'CapsPay.store.PayCode',
	 	    'CapsPay.store.PayRate',
			'CapsPay.view.adminview.rules.consecdayrules.ConsecDayRulesController',
			'CapsPay.view.adminview.rules.consecdayrules.ConsecDayRulesModel',
			'CapsPay.view.adminview.rules.consecdayrules.ConsecDayRulesForm',
			'Ext.grid.Panel' ],
	controller : 'rules-consecdayrules-viewctrl',
	viewModel : {
		type : 'rules-consecdayrules-viewmodel'
	},
	// added property to get the grid object and form xtype dynamically
	gridReference : 'consecDayRulesGrid',
	formReference : 'consecDayRulesForm',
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
		modelName : 'CapsPay.model.rules.ConsecDayRules',
		reference : 'consecDayRulesGrid',
		autoScroll : true,
//		titleText : 'Consecutive Day Rules',
		columns : [ {
			xtype : 'rownumberer',
			width : 45,
			resizable : true
		}, {
			text : 'Consec Day Rule Id',
			width : 130,
			hidden : true,
			dataIndex : 'consecutiveDayRuleId'
		}, {
			text : 'Update Count',
			width : 100,
			hidden : true,
			dataIndex : 'updateCount'
		}, {
			text : 'Rule Name',
			flex : 1,
			dataIndex : 'consecutiveDayRuleName',
			filterField:true
		}, {
			text : 'Description',
			flex : 1,
			dataIndex : 'description',
			filterField:true
		}, {
			text : 'Is Active',
			width : 100,
			hidden : true,
			align : 'center',
			dataIndex : 'isActive'
		}, {
			text : 'Is Work',
			width : 100,
			hidden : true,
			align : 'center',
			dataIndex : 'isWork'
		}, {
			text : 'Any 2 Idle Days Break Wk',
			width : 150,
			hidden : true,
			dataIndex : 'any2IdleDaysBreakWk'
		}, {
			text : 'Must Work Before',
			width : 120,
			hidden : true,
			dataIndex : 'mustWorkBefore'
		}, {
			text : 'Must Work After',
			width : 120,
			hidden : true,
			dataIndex : 'mustWorkAfter'
		}, {
			text : 'Idle Before After Ok',
			width : 140,
			hidden : true,
			dataIndex : 'idleBeforeAfterOk'
		}, {
			text : 'Must Be Day 1-5',
			width : 120,
			hidden : true,
			align : 'center',
			dataIndex : 'mustBeDay15'
		}, {
			text : 'Rounding Mins',
			width : 120,
			hidden : true,
			align : 'center',
			dataIndex : 'roundingMins'
		}, {
			text : 'DetailIndex',
			width : 100,
			align : 'center',
			hidden:true,
			dataIndex : 'detailIndex'
		} ],
		bind : {
			store : '{consecDayRuleList}'
		},
		flex : 1
	}, {
		xtype : 'rules-consecdayrulesform',
		region : 'south',
		url : 'consecDayRulesController/saveOrUpdateConsecDayRule',
		flex : 2,
		maxHeight : 500,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		permissionType : 'HgConsecDayRule',
		reference : 'consecDayRulesForm'
	}

	]
});