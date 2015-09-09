/**
 * system's ExpenseDefinition details
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.expensedefinitions.ExpenseDefinition', {
	extend : 'Ext.container.Container',
	xtype : 'system-expensedefinition',
	title : 'Expense Definition',

	requires : [ 'Ext.container.Container',
			'CapsPay.view.adminview.system.expensedefinitions.ExpenseDefinitionModel',
			'CapsPay.view.adminview.system.expensedefinitions.ExpenseDefinitionController',
			'CapsPay.view.adminview.system.expensedefinitions.ExpenseDefinitionForm' ],
	controller : 'system-expensedefinition-viewctrl',
	viewModel : {
		type : 'system-expensedefinition-viewmodel'
	},
	// added property to get the grid object and form xtype dynamically
	gridReference : 'expenseDefinitionGrid',
	formReference : 'expenseDefinitionForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		xtype : 'customgrid',
		//this model  name property is used to add  column level filter based upon model data type
		modelName : 'CapsPay.model.system.ExpenseDefinition',
		//titleText : 'Expense Definition',
		reference : 'expenseDefinitionGrid',
		region : 'center',
		columns : [ {
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'Expense Definition Id',
			dataIndex : 'expenseDefinitionId',
			minWidth : 200,
			flex : 1,
			hidden : true
		}, {
			text : 'Update Count',
			dataIndex : 'updateCount',
			minWidth : 100,
			flex : 1,
			hidden : true
		}, {
			text : 'Expense Code',
			dataIndex : 'expenseCode',
			minWidth : 150,
			flex : 1
		}, {
			text : 'Expense Name',
			dataIndex : 'expenseName',
			minWidth : 250,
			flex : 1
		}, {
			text : 'Expense Description',
			dataIndex : 'expenseDescription',
			minWidth : 250,
			flex : 1
		}, {
			text : 'Am Pay Code',
			dataIndex : 'amPayCode',
			minWidth : 120,
			flex : 1
		}, {
			text : 'Scale Rate',
			dataIndex : 'scaleRate',
			minWidth : 100,
			flex : 1
		}, {
			text : 'Taxable',
			dataIndex : 'taxable',
			minWidth : 100,
			flex : 1
		}, {
			text : 'Fringeable',
			dataIndex : 'fringeable',
			minWidth : 100,
			flex : 1
		}, {
			text : 'PaySepCheck',
			dataIndex : 'paySepCheck',
			minWidth : 100,
			flex : 1,
			hidden : true
		}

		],
		bind : {
			store : '{systemExpenseDefinition}'
		},
		flex : 1,
		split : true,
		listeners : {
			itemclick : 'onExpenseDefinitionSelect'
		}
	}, {
		xtype : 'system-expensedefinitionform',
		url : '',// CapsPay.util.Helper.getServicePath()+'Employees.json',
		region : 'south',
		flex : 2,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		reference : 'expenseDefinitionForm'
	}

	]
});