/**
 * system's ExpenseDefinition details
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.expensedefinitions.ExpenseDefinition', {
	extend : 'Ext.form.Panel',
	xtype : 'system-expensedefinition',
	title : 'Expense Definition',

	requires : ['Ext.container.Container', 'Ext.form.Panel', 'CapsPay.view.adminview.system.expensedefinitions.ExpenseDefinitionModel', 'CapsPay.view.adminview.system.expensedefinitions.ExpenseDefinitionController', 'CapsPay.view.adminview.system.expensedefinitions.ExpenseDefinitionForm'],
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
	items : [{
		xtype : 'customgrid',
		enableGridFilter : true,
		// this model name property is used to add column level filter based upon model data type
		modelName : 'CapsPay.model.system.ExpenseDefinition',
		// titleText : 'Expense Definition',
		reference : 'expenseDefinitionGrid',
		region : 'center',
		columns : [{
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
			flex : 1,
			filterField : true
		}, {
			text : 'Expense Name',
			dataIndex : 'expenseName',
			minWidth : 250,
			flex : 1,
			filterField : true
		}, {
			text : 'Expense Description',
			dataIndex : 'expenseDescription',
			minWidth : 250,
			flex : 1,
			filterField : true
		}, {
			text : 'Am Pay Code',
			dataIndex : 'amPayCode',
			minWidth : 120,
			flex : 1,
			filterField : true
		}, {
			text : 'Scale Rate',
			dataIndex : 'scaleRate',
			minWidth : 100,
			renderer : function(value) {
				if (value != null && value != undefined) {
					value = parseFloat(value).toFixed(6);
				} else {
					value = parseFloat('0.000000').toFixed(6);
				}
				return value;
			},
			flex : 1,
			filterField : true
		}, {
			text : 'Taxable',
			dataIndex : 'isTaxable',
			minWidth : 100,
			filterField : {
				xtype : 'combobox',
				store : [['=0', '0'], ['=1', '1']]
			},
			flex : 1
		}, {
			text : 'Fringeable',
			dataIndex : 'isFringeable',
			minWidth : 100,
			filterField : {
				xtype : 'combobox',
				store : [['=0', '0'], ['=1', '1']]
			},
			flex : 1
		}, {
			text : 'PaySepCheck',
			dataIndex : 'isAllowPaySepCheck',
			minWidth : 100,
			flex : 1,
			hidden : true
		},{
			text : 'Is Active',
			dataIndex : 'isActive',
			minWidth : 100,
			hidden : true
		}],
		bind : {
			store : '{systemExpenseDefinitionList}'
		},
		flex : 1,
		split : true
	}, {
		xtype : 'system-expensedefinitionform',
		url : 'expenseDefinitionController/saveOrUpdateExpenseDefinition',
		region : 'south',
		flex : 2,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		permissionType : 'AsExpenseDefinition',
		reference : 'expenseDefinitionForm'
	}

	]
});