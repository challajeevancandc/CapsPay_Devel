Ext.define('CapsPay.view.adminview.rules.mpruleassignment.MPRuleAssignment', {
	extend : 'Ext.container.Container',
	xtype : 'rules-mpruleassignment',
	title : 'MP Rule Assignment',
	requires : [ 'Ext.container.Container',
			'CapsPay.view.adminview.rules.mpruleassignment.MPRuleAssignmentController',
			'CapsPay.view.adminview.rules.mpruleassignment.MPRuleAssignmentModel',
			'CapsPay.view.adminview.rules.mpruleassignment.MPRuleAssignmentForm' ],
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
		//this model  name property is used to add  column level filter based upon model data type
		modelName : 'CapsPay.model.rules.MPRuleAssignment',
		autoScroll : true,
		reference : 'mpRuleAssignmentGrid',
		tbar : [ {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Contract Name',
			cls : 'tbLblCls',
			valueField : 'id',
			displayField : 'contractName',
			emptyText : 'Select Contract...',
			reference : 'gridContractMPRuleAssignmentCmb',
			labelSeparator : '',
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
			dataIndex : 'id'
		}, {
			text : 'Idmeal Penalty',
			width : 100,
			hidden : true,
			dataIndex : 'idmealPenalty'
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
			width : 100,
			align : 'center',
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
			width : 100,
			dataIndex : 'projectCategory'
		}, {
			text : 'Work Zone',
			width : 100,
			dataIndex : 'workZone'
		}, {
			text : 'Prod',
			width : 60,
			dataIndex : 'Prod'
		}, {
			text : 'Mp Name',
			width : 100,
			flex : 1,
			dataIndex : 'mpName'
		} ],
		bind : {
			store : '{mpRuleAssignmentList}'
		},
		flex : 1
	}, {
		xtype : 'rules-mpruleassignmentform',
		region : 'south',
		url : 'mpRulesAssignmentController/saveOrUpdateMPRulesAssignment',
		flex : 2,
		maxHeight : 390,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		reference : 'mpRuleAssignmentForm'
	}

	]
});