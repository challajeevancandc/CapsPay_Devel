/**
 * Lookup Employee window view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.projectemployee.ExpenseWindow', {
	extend : 'Ext.window.Window',
	requires : [ 'Ext.window.Window', 'Ext.container.Container', 'Ext.grid.filters.Filters','CapsPay.view.common.CustomForm',
	            'CapsPay.view.mainview.project.projectemployee.ExpenseWindowController',
		 		'CapsPay.view.mainview.project.projectemployee.ExpenseWindowModel' ],
	controller : 'project-projectemployee-expensewindow-viewctrl',
	viewModel : {
		type : 'project-projectemployee-expensewindow-viewmodel'
	},
	gridReference : 'expenseWindowGrid',
	formReference : 'expenseWindowForm',
	layout : 'border',
	modal : true,
	autoShow : true,
	width : 800,
	height : 500,
	title : 'Expenses',
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		xtype : 'customgrid',
		// this model name property is used to add column level filter based
		// upon model data type
		modelName : 'CapsPay.model.project.ProjectEmployeeExpense',
		reference : 'expenseWindowGrid',
		flex : 1,
		autoScroll : true,
		title : 'Employee Recurring Expenses',
		columns : [ {
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'Project Employee Expense Id',
			hidden : true,
			minWidth : 100,
			dataIndex : 'projectEmployeeExpenseId'
		}, {
			text : 'Project Employee Id',
			hidden : true,
			minWidth : 100,
			dataIndex : 'projectEmployeeId'
		}, {
			text : 'Expense Name',
			minWidth : 200,
			dataIndex : 'expenseName'
		}, {
			text : 'Expense Definition Id',
			hidden : true,
			minWidth : 200,
			dataIndex : 'expenseDefinitionId'
		}, {
			text : 'Amount',
			minWidth : 200,
			dataIndex : 'expenseTaxable'
		}, {
			text : 'Quantity',
			minWidth : 200,
			dataIndex : 'expenseQuantity'
		}, {
			text : 'Rate',
			minWidth : 200,
			dataIndex : 'expenseRate'
		}, {
			text : 'TK1 Val',
			minWidth : 100,
			hidden : true,
			dataIndex : 'tk1Value'
		}, {
			text : 'TK2 Val',
			minWidth : 100,
			hidden : true,
			dataIndex : 'tk2Value'
		}, {
			text : 'TK3 Val',
			minWidth : 100,
			hidden : true,
			dataIndex : 'tk3Value'
		}, {
			text : 'TK4 Val',
			minWidth : 100,
			hidden : true,
			dataIndex : 'tk4Value'
		}, {
			text : 'TK5 Val',
			minWidth : 100,
			hidden : true,
			dataIndex : 'tk5Value'
		}, {
			text : 'Update Count',
			minWidth : 130,
			hidden : true,
			flex : 1,
			dataIndex : 'updateCount'
		} ],
		bind : {
			store : '{expenseWindowList}'
		},
		flex : 1
	}, {
		xtype : 'customform',
		id : 'projectexpenseCSS',
		region : 'south',
		url : 'projectEmployeeController/saveOrUpdateProjectEmployeeExpense',
		flex : 2,
		maxHeight : 210,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		isCopyBtn : false,
//		permissionType : 'CcCostCode',
		reference : 'expenseWindowForm',
		layout : 'anchor',
		bodyPadding : 10,
		items : [ {
			xtype : 'hiddenfield',
			fieldLabel : 'Project Employee Expense Id',
			name : 'projectEmployeeExpenseId'
		}, {
			xtype : 'hiddenfield',
			fieldLabel : 'Project Employee Id',
			reference : 'txtProjectEmployeeId',
			name : 'projectEmployeeId'
		},{
			xtype : 'hiddenfield',
			fieldLabel : 'UpdateCount',
			name : 'updateCount'
		},{
			xtype : 'label',
			html : 'You can enter Quantity and Rate, Quantity and Amount, or all three.'
		}, {
			xtype : 'fieldcontainer',
			anchor : '100%',
			layout : 'hbox',
			defaults : {
				labelSeparator : '',
				labelAlign : 'top',
				margin : '0 0 0 0'
			},
			items : [ {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Expense',
				width : '35%',
				maxWidth : 250,
				bind : {
					store : '{expenseDefinitionComboList}'
				},
				listConfig : {
					minWidth : 300
				},
				valueField : 'expenseDefinitionId',
				displayField : 'expenseDescription',
				queryMode : 'local',
				forceSelection : true,
				allowBlank:false,
				reference : 'expenseDefinitionCmb',
				name : 'expenseDefinitionId'
			}, {
				xtype : 'customnumberfield',
				fieldLabel : 'Quantity',
				margin : '0 0 0 10',
				width : '15%',
				maxWidth : 100,
				reference : 'txtQuantity',
				name : 'expenseQuantity',
				listeners : {
					blur : 'onCalculateAmount'
				}
			}, {
				xtype : 'customnumberfield',
				fieldLabel : 'Rate',
				margin : '0 0 0 10',
				width : '15%',
				maxWidth : 100,
				reference : 'txtRate',
				name : 'expenseRate',
				listeners : {
					blur : 'onCalculateAmount'
				}
			}, {
				xtype : 'customnumberfield',
				fieldLabel : 'Amount',
				margin : '0 0 0 10',
				width : '15%',
				maxWidth : 100,
				reference : 'txtAmount',
				name : 'expenseTaxable'
			} ]
		}, {
			xtype : 'customtextfield',
			anchor : '100%',
			labelAlign : 'top',
			maxWidth : 200,
			fieldLabel : 'AICP#',
			name : 'tk1Value'
		},
		{
			xtype : 'container',
			layout : 'hbox',
			padding : '5 5 0 0',
			items : [ {
				xtype : 'displayfield',
				fieldLabel : 'Last updated By'
			}, {
				xtype : 'displayfield',
				name : 'updateUser'
			}, {
				xtype : 'displayfield',
				labelSeparator : '',
				margin : '0 0 0 10',
				labelWidth : 15,
				fieldLabel : ' @ '
			}, {
				xtype : 'displayfield',
				margin : '0 0 0 10',
				name : 'updateDatetime'
			} ]
		} 
		]
	}

	]
});