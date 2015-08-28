/**
 * OT rule assignment detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.rules.otruleassignment.OTRuleAssignment', {
	extend : 'Ext.container.Container',
	xtype : 'rules-otruleassignment',
	title : 'OT Rule Assignment',
	requires : [ 'Ext.container.Container',
			'CapsPay.view.adminview.rules.otruleassignment.OTRuleAssignmentController',
			'CapsPay.view.adminview.rules.otruleassignment.OTRuleAssignmentModel',
			'CapsPay.view.adminview.rules.otruleassignment.OTRuleAssignmentForm' ],
	controller : 'rules-otruleassignment-viewctrl',
	viewModel : {
		type : 'rules-otruleassignment-viewmodel'
	},
	// added property to get the grid object and form dynamically
	gridReference : 'otRuleAssignmentGrid',
	formReference : 'otRuleAssignmentForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		region : 'center',
		xtype : 'customgrid',
		// this model name property is used to add column level filter based
		// upon model data type
		modelName : 'CapsPay.model.rules.OTRuleAssignment',
		reference : 'otRuleAssignmentGrid',
		autoScroll : true,
		tbar : [ {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Contract Name',
			cls : 'tbLblCls',
			valueField : 'id',
			displayField : 'contractName',
			emptyText : 'Select Contract...',
			reference : 'gridOTRuleAssignmentContractCmb',
			labelSeparator : '',
			width : '50%',
			maxWidth:450,
			listConfig : {
				minWidth : 300
			},
			bind : {
				store : '{contractList}'
			}
//			,
//			listeners : {
//				select : 'onContractSelect'
//			}

		} ],
		columns : [ {
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'Idhg Rule Assignment',
			width : 150,
			hidden : true,
			dataIndex : 'id'
		}, {
			text : 'IdhgRule',
			width : 100,
			hidden : true,
			dataIndex : 'idhgRule'
		}, {
			text : 'IdContract',
			width : 100,
			hidden : true,
			dataIndex : 'idcontract'
		}, {
			text : 'IdUnionContract',
			width : 100,
			hidden : true,
			dataIndex : 'idunioncontract'
		}, {
			text : 'Id Schedule',
			width : 100,
			hidden : true,
			align : 'center',
			dataIndex : 'idschedule'
		}, {
			text : 'Id Schedule Occupation',
			width : 100,
			hidden : true,
			dataIndex : 'idscheduleoccupation'
		}, {
			text : 'Update Count',
			width : 100,
			hidden : true,
			dataIndex : 'updateCount'
		}, {
			text : 'Union Id',
			width : 100,
			dataIndex : 'unionId'
		}, {
			text : 'Schedule',
			width : 100,
			dataIndex : 'scheduleName'
		}, {
			text : 'Occ Code',
			width : 100,
			dataIndex : 'occCode'
		}, {
			text : 'Budget',
			width : 80,
			dataIndex : 'budget'
		}, {
			text : 'Special Rule',
			width : 100,
			dataIndex : 'projectSpecialRule'
		}, {
			text : 'Work State',
			width : 100,
			dataIndex : 'workState'
		}, {
			text : 'Category',
			width : 90,
			dataIndex : 'projectCategory'
		}, {
			text : 'Work Zone',
			width : 100,
			dataIndex : 'workZone'
		}, {
			text : 'Prod',
			width : 60,
			dataIndex : 'prod'
		}, {
			text : 'Holiday Code',
			width : 100,
			dataIndex : 'holidayCode'
		}, {
			text : 'Number Of Days Worked',
			width : 100,
			align : 'center',
			dataIndex : 'numberOfDaysWorked'
		}, {
			text : 'Day Number',
			width : 100,
			dataIndex : 'dayNumber'
		}, {
			text : 'Day of Week',
			width : 100,
			dataIndex : 'dayOfWeek'
		}, {
			text : 'Work Status',
			width : 100,
			dataIndex : 'workStatusDesc'
		}, {
			text : 'Day Type',
			width : 100,
			dataIndex : 'dayType'
		}, {
			text : 'Rule Name',
			width : 100,
			flex : 1,
			align : 'center',
			dataIndex : 'ruleName'
		} ],
		bind : {
			store : '{otRuleAssignmentList}'
		},
		flex : 1
	}, {
		xtype : 'rules-otruleassignmentform',
		region : 'south',
		url : '',
		flex : 3,
		maxHeight : 520,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		reference : 'otRuleAssignmentForm'
	}

	]
});