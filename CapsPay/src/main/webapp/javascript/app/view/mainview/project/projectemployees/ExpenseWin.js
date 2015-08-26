/**
 * Lookup Employee window view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.projectemployees.ExpenseWin', {
	extend : 'Ext.window.Window',
	layout : 'border',
	modal : true,
	autoShow : true,
	width : 800,
	height : 500,
	title : 'Employee Search',
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		xtype : 'grid',
		flex : 1,
		autoScroll : true,
		title : 'Employee Recurring Expenses',
		columns : [ {
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'Id Project Employee Expense',
			hidden : true,
			minWidth : 100,
			dataIndex : 'id'
		}, {
			text : 'Id Project Employee',
			hidden : true,
			minWidth : 100,
			dataIndex : 'idProjectEmployee'
		}, {
			text : 'Expense Name',
			minWidth : 200,
			dataIndex : 'expenseName'
		}, {
			text : 'Idexpense Definition',
			hidden : true,
			minWidth : 200,
			dataIndex : 'idexpenseDefinition'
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
			dataIndex : 'tk1Val'
		}, {
			text : 'TK2 Val',
			minWidth : 100,
			hidden : true,
			dataIndex : 'tk2Val'
		}, {
			text : 'TK3 Val',
			minWidth : 100,
			hidden : true,
			dataIndex : 'tk3Val'
		}, {
			text : 'TK4 Val',
			minWidth : 100,
			hidden : true,
			dataIndex : 'tk4Val'
		}, {
			text : 'TK5 Val',
			minWidth : 100,
			hidden : true,
			dataIndex : 'tk5Val'
		}, {
			text : 'Update Count',
			minWidth : 130,
			hidden : true,
			flex : 1,
			dataIndex : 'updateCount'
		} ],
		bind : {
			store : '{expenseWinList}'
		},
		flex : 1
	/*
	 * , bind : { store : '{taxTypeResultList}' }
	 */
	}, {
		xtype : 'customform',
		region : 'south',
		url : '',
		flex : 1,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		isCopyBtn : false,
		reference : 'expensewinForm',
		layout : 'anchor',
		bodyPadding : 10,
		items : [ {
			xtype : 'label',
			anchor : '100%',
			text : 'You can enter Quantity and Rate, Quantity and Amount, or all three.'
		}, {
			xtype : 'fieldcontainer',
			anchor : '100%',
			layout : 'hbox',
			defaults : {
				labelSeparator : '',
				// labelAlign : 'top',
				margin : '0 0 0 0',
			},
			items : [ {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Expense',
				width : '25%',
				maxWidth : 200,
				name : ''
			}, {
				xtype : 'customnumberfield',
				fieldLabel : 'Quantity',
				margin : '0 0 0 10',
				width : '35%',
				maxWidth : 150,
				name : ''
			}, {
				xtype : 'customnumberfield',
				fieldLabel : 'Rate',
				margin : '0 0 0 10',
				width : '35%',
				maxWidth : 150,
				name : ''
			}, {
				xtype : 'customnumberfield',
				fieldLabel : 'Amount',
				margin : '0 0 0 10',
				width : '35%',
				maxWidth : 150,
				name : ''
			} ]
		}, {
			xtype : 'customtextfield',
			anchor : '100%',
			labelAlign : 'top',
			maxWidth : 200,
			fieldLabel : 'AICP#',
			name : ''
		}
		// {
		// xtype : 'container',
		// layout : 'hbox',
		// padding : '5 5 0 0',
		// anchor : '100%',
		// maxWidth : 500,
		// items : [ {
		// xtype : 'displayfield',
		// fieldLabel : 'Last updated By'
		// }, {
		// xtype : 'tbspacer',
		// width : 5
		// }, {
		// xtype : 'displayfield',
		// name : 'updateUser'
		// }, {
		// xtype : 'tbspacer',
		// width : 50
		// }, {
		// xtype : 'label',
		// text : ' @ '
		// }, {
		// xtype : 'tbspacer',
		// width : 5
		// }, {
		// xtype : 'displayfield',
		// fieldLabel : '',
		// name : 'updateDatetime'
		// } ]
		// }
		]
	}

	]
});