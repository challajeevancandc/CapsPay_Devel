Ext.define('CapsPay.view.rules.mpruleassignment.MPRuleAssignment', {
	extend : 'Ext.container.Container',
	xtype : 'rules-mpruleassignment',
	title : 'MP Rule Assignment',
	requires : [ 'Ext.container.Container',
			'CapsPay.view.rules.mpruleassignment.MPRuleAssignmentController',
			'CapsPay.view.rules.mpruleassignment.MPRuleAssignmentModel',
			'CapsPay.view.rules.mpruleassignment.MPRuleAssignmentForm',
			'CapsPay.view.common.CustomComboGrid' ],
	controller : 'rules-mpruleassignment-viewctrl',
	viewModel : {
		type : 'rules-mpruleassignment-viewmodel'
	},
	// added property to get the grid object and form xtype dynamically
	gridReference : 'mpRuleAssignmentGrid',
	formReference : 'mpRuleAssignmentForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		region : 'center',
		xtype : 'customgrid',
		autoScroll : true,
		reference : 'mpRuleAssignmentGrid',
		tbar : [ {
			xtype : 'combo',
			fieldLabel : 'Contract Name',
			valueField : 'id',
			displayField : 'contractName',
			emptyText : 'Select Contract...',
			reference : 'gridContractMPRuleAssignmentCmb',
			queryMode : 'local',
			width : '50%',
			listConfig : {
				minWidth : 300
			},
			bind : {
				store : '{contractList}'
			},
			listeners : {
				select : 'onContractSelect'
			}

		} ],
		columns : [ {
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'Idmeal Penalty Assignment',
			width : 150,
			hidden : true,
			dataIndex : 'IdmealPenaltyAssignment'
		}, {
			text : 'Idmeal Penalty',
			width : 100,
			hidden : true,
			dataIndex : 'IdMealPenalty'
		}, {
			text : 'IdContract',
			width : 100,
			hidden : true,
			dataIndex : 'IdContract'
		}, {
			text : 'IdUnionContract',
			width : 100,
			hidden : true,
			dataIndex : 'IdUnionContract'
		}, {
			text : 'Id Schedule',
			width : 100,
			hidden : true,
			align : 'center',
			dataIndex : 'IdSchedule'
		}, {
			text : 'Id Schedule Occupation',
			width : 100,
			hidden : true,
			dataIndex : 'IdScheduleOccupation'
		}, {
			text : 'Update Count',
			width : 100,
			hidden : true,
			dataIndex : 'UpdateCount'
		}, {
			text : 'Union Id',
			width : 100,
			hidden : true,
			dataIndex : 'UnionId'
		}, {
			text : 'Schedule',
			width : 100,
			hidden : true,
			dataIndex : 'Schedule'
		}, {
			text : 'Occ Code',
			width : 100,
			hidden : true,
			dataIndex : 'OccCode'
		}, {
			text : 'Budget',
			width : 100,
			align : 'center',
			dataIndex : 'Budget'
		}, {
			text : 'Special Rule',
			width : 100,
			align : 'center',
			dataIndex : 'SpecialRule'
		}, {
			text : 'Work State',
			width : 100,
			dataIndex : 'WorkState'
		}, {
			text : 'Category',
			width : 100,
			hidden : true,
			dataIndex : 'Category'
		}, {
			text : 'Work Zone',
			width : 100,
			hidden : true,
			dataIndex : 'WorkZone'
		}, {
			text : 'Prod',
			width : 100,
			align : 'center',
			dataIndex : 'Prod'
		}, {
			text : 'Mp Name',
			width : 100,
			flex : 1,
			align : 'center',
			dataIndex : 'MpName'
		} ],
		bind : {
			store : '{mpRuleAssignmentList}'
		},
		flex : 1
	}, {
		xtype : 'rules-mpruleassignmentform',
		region : 'south',
		url : '',
		flex : 1,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		reference : 'mpRuleAssignmentForm'
	}

	]
});