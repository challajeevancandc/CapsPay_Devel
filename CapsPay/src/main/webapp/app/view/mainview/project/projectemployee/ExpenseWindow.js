/**
 * Lookup Employee window view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.projectemployee.ExpenseWindow', {
	extend : 'Ext.window.Window',
	requires : ['Ext.window.Window', 'Ext.container.Container', 'Ext.grid.filters.Filters', 'CapsPay.view.common.CustomForm', 'CapsPay.view.mainview.project.projectemployee.ExpenseWindowController', 'CapsPay.view.mainview.project.projectemployee.ExpenseWindowModel'],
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
	items : [{
		xtype : 'hiddenfield',
		fieldLabel : 'Project Employee Id',
		reference : 'txtProjectEmployeeId',
		name : 'projectEmployeeId'
	}, {
		xtype : 'customgrid',
		// this model name property is used to add column level filter based
		// upon model data type
		modelName : 'CapsPay.model.project.ProjectEmployeeExpense',
		reference : 'expenseWindowGrid',
		flex : 1,
		autoScroll : true,
		title : 'Employee Recurring Expenses',
		columns : [{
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
			dataIndex : 'expenseTaxable',
			renderer : Ext.util.Format.numberRenderer('0.00')
		}, {
			text : 'Quantity',
			minWidth : 200,
			dataIndex : 'expenseQuantity',
			renderer : Ext.util.Format.numberRenderer('0.00')
		}, {
			text : 'Rate',
			minWidth : 200,
			dataIndex : 'expenseRate',
			renderer : Ext.util.Format.numberRenderer('0.00')
		}, {
			text : 'TK1 Val',
			minWidth : 100,
			hidden : true,
			reference : 'expWinTk1Column',
			dataIndex : 'tk1Value'
		}, {
			text : 'TK2 Val',
			minWidth : 100,
			hidden : true,
			reference : 'expWinTk2Column',
			dataIndex : 'tk2Value'
		}, {
			text : 'TK3 Val',
			minWidth : 100,
			hidden : true,
			reference : 'expWinTk3Column',
			dataIndex : 'tk3Value'
		}, {
			text : 'TK4 Val',
			minWidth : 100,
			hidden : true,
			reference : 'expWinTk4Column',
			dataIndex : 'tk4Value'
		}, {
			text : 'TK5 Val',
			minWidth : 100,
			hidden : true,
			reference : 'expWinTk5Column',
			dataIndex : 'tk5Value'
		}, {
			text : 'Update Count',
			minWidth : 130,
			hidden : true,
			flex : 1,
			dataIndex : 'updateCount'
		},{
			text : 'isActive',
			hidden : true,
			minWidth : 100,
			dataIndex : 'isActive'
		}],
		bind : {
			store : '{expenseWindowList}'
		},
		flex : 1
	}, {
		xtype : 'customform',
		region : 'south',
		url : 'projectEmployeeController/saveOrUpdateProjectEmployeeExpense',
		flex : 2,
		maxHeight : 210,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		isCopyBtn : false,
		permissionType : 'EmProjectEmployee',
		reference : 'expenseWindowForm',
		layout : 'anchor',
		bodyPadding : 10,
		items : [{
			xtype : 'hiddenfield',
			fieldLabel : 'Project Employee Expense Id',
			name : 'projectEmployeeExpenseId'
		}, {
			xtype : 'hiddenfield',
			fieldLabel : 'UpdateCount',
			name : 'updateCount'
		}, {
			xtype : 'label',
			html : '<b>You can enter Quantity and Rate, Quantity and Amount, or all three.</b>'
		}, {
			xtype : 'fieldcontainer',
			anchor : '100%',
			layout : 'hbox',
			defaults : {
				labelSeparator : '',
				labelAlign : 'top',
				margin : '0 0 0 0'
			},
			items : [{
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Expense',
				width : '35%',
				maxWidth : 210,
				bind : {
					store : '{expenseDefinitionComboList}'
				},
				listConfig : {
					minWidth : 300
				},
				valueField : 'expenseDefinitionId',
				displayField : 'expenseDescription',
				queryMode : 'local',
				allowBlank : false,
				reference : 'expenseDefinitionCmb',
				name : 'expenseDefinitionId'
			},{
				xtype : 'displayfield',
				fieldLabel : 'Expense',
				hidden : true,
				width : '35%',
				maxWidth : 210,
				reference : 'expenseReadOnlyCombo'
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
				readOnly : true,
				reference : 'txtAmount',
				name : 'expenseTaxable'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Occupation',
				width : '35%',
				maxWidth : 210,
				margin : '0 0 0 10',
				bind : {
					store : '{expenseOccupationComboList}'
				},
				valueField : 'occupationId',
				displayField : 'description',
				tpl : Ext.create('Ext.XTemplate', '<tpl for=".">', '<div class="x-boundlist-item">', '{occupationCode} - {description}', '</div>', '</tpl>'),
				queryMode : 'local',
				forceSelection : true,
				reference : 'expenseOccupationCmb',
				name : 'expenseOccupationId'
			}]
		}, {
			xtype : 'fieldcontainer',
			anchor : '100%',
			layout : 'hbox',
			defaults : {
				labelSeparator : '',
				labelAlign : 'top',
				margin : '0 0 0 0'
			},
			items : [{
				xtype : 'customtextfield',
				maxWidth : 100,
				fieldLabel : 'Tk1 Val',
				reference : 'expWinTk1Value',
				hidden : true,
				name : 'tk1Value'
			}, {
				xtype : 'customtextfield',
				maxWidth : 100,
				margin : '0 0 0 10',
				fieldLabel : 'Tk2 Val',
				reference : 'expWinTk2Value',
				hidden : true,
				name : 'tk2Value'
			}, {
				xtype : 'customtextfield',
				maxWidth : 100,
				margin : '0 0 0 10',
				fieldLabel : 'Tk3 Val',
				reference : 'expWinTk3Value',
				hidden : true,
				name : 'tk3Value'
			}, {
				xtype : 'customtextfield',
				maxWidth : 100,
				margin : '0 0 0 10',
				fieldLabel : 'Tk4 Val',
				reference : 'expWinTk4Value',
				hidden : true,
				name : 'tk4Value'
			}, {
				xtype : 'customtextfield',
				maxWidth : 100,
				margin : '0 0 0 10',
				fieldLabel : 'Tk5 Val',
				reference : 'expWinTk5Value',
				hidden : true,
				name : 'tk5Value'
			},{
				xtype :  'hiddenfield',
				margin : '0 0 0 10',
				name : 'isActive'
			}]
		}, {
			xtype : 'container',
			layout : 'hbox',
			padding : '5 5 0 0',
			items : [{
				xtype : 'displayfield',
				fieldLabel : 'Last updated By'
			}, {
				xtype : 'displayfield',
				name : 'userId'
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
			}]
		}]
	}]
});