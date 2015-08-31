/**
 * system's ExpDefinition details
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.expdefinitions.ExpDefinitionDetail', {
	extend : 'Ext.container.Container',
	xtype : 'system-expdefinitiondetail',
	title : 'Expense Definition',

	requires : [ 'Ext.container.Container',
			'CapsPay.view.adminview.system.expdefinitions.ExpDefinitionDetailModel',
			'CapsPay.view.adminview.system.expdefinitions.ExpDefinitionDetailController',
			'CapsPay.view.adminview.system.expdefinitions.ExpDefinitionForm' ],
	controller : 'system-expdefinition-viewctrl',
	viewModel : {
		type : 'system-expdefinition-viewmodel'
	},
	// added property to get the grid object and form xtype dynamically
	gridReference : 'expDefinitionGrid',
	formReference : 'expDefinitionForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		xtype : 'customgrid',
		//this model  name property is used to add  column level filter based upon model data type
		modelName : 'CapsPay.model.system.ExpDefinition',
		//titleText : 'Expense Definition',
		reference : 'expDefinitionGrid',
		region : 'center',
		columns : [ {
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'Idexpense Definition',
			dataIndex : 'id',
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
			store : '{systemExpDefinition}'
		},
		flex : 1,
		split : true,
		listeners : {
			itemclick : 'onExpDefinitionSelect'
		}
	}, {
		xtype : 'system-expdefinitionform',
		url : '',// CapsPay.util.Helper.getServicePath()+'Employees.json',
		region : 'south',
		flex : 2,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		reference : 'expDefinitionForm'
	}

	]
});