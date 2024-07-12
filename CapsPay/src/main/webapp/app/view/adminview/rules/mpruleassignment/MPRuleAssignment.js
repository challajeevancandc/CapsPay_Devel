Ext.define('CapsPay.view.adminview.rules.mpruleassignment.MPRuleAssignment', {
	extend : 'Ext.container.Container',
	xtype : 'rules-mpruleassignment',
	title : 'MP Rule Assignment',
	requires : ['Ext.container.Container', 'CapsPay.view.adminview.rules.mpruleassignment.MPRuleAssignmentController', 'CapsPay.view.adminview.rules.mpruleassignment.MPRuleAssignmentModel', 'CapsPay.view.adminview.rules.mpruleassignment.MPRuleAssignmentForm'],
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
	items : [{
		region : 'center',
		xtype : 'customgrid',
		// this model name property is used to add column level filter based upon model data type
		modelName : 'CapsPay.model.rules.MPRuleAssignment',
		autoScroll : true,
		reference : 'mpRuleAssignmentGrid',
		tbar : [{
			xtype : 'combo',
			selectOnFocus : true,
			forceSelection : true,
			fieldLabel : 'Contract Name',
			cls : 'tbLblCls',
			valueField : 'contractId',
			displayField : 'contractName',
			queryMode : 'local',
			emptyText : 'Select Contract...',
			reference : 'contractComboForMPRuleAssignment',
			labelSeparator : '',
			width : '50%',
			maxWidth : 450,
			listConfig : {
				minWidth : 300
			},
			bind : {
				store : '{contractList}'
			},
			listeners : {
				select : 'onContractNameSelect'
			}
		}],
		selModel : {
			mode : 'MULTI'
		},
		columns : [{
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'Meal Penalty Assignment Id',
			width : 150,
			hidden : true,
			dataIndex : 'mealPenaltyAssignmentId'
		}, {
			text : 'Meal Penalty Id',
			width : 100,
			hidden : true,
			dataIndex : 'mpRuleId'
		}, {
			text : 'ContractId',
			width : 100,
			hidden : true,
			dataIndex : 'contractId'
		}, {
			text : 'Contract UnionId',
			width : 100,
			hidden : true,
			dataIndex : 'contractUnionId'
		}, {
			text : 'Contract Union ScheduleId',
			width : 100,
			hidden : true,
			align : 'center',
			dataIndex : 'contractUnionScheduleId'
		}, {
			text : 'Schedule Occupation Id',
			width : 100,
			hidden : true,
			dataIndex : 'contractUnionScheduleOccupationId'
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
			dataIndex : 'occupationCode'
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
			dataIndex : 'prod'
		}, {
			text : 'Mp Name',
			width : 100,
			flex : 1,
			dataIndex : 'mpName'
		},{
			text : 'Day Type',
			minWidth : 90,
			dataIndex : 'dayType'
		}, {
			text : 'Work Status',
			minWidth : 120,
			dataIndex : 'workStatusDescription'
		}, {
			text : 'Day Number',
			minWidth : 120,
			dataIndex : 'dayNumber'
		}, {
			text : 'Day Of Week',
			minWidth : 120,
			dataIndex : 'dayOfWeek'
		}],
		bind : {
			store : '{assignedMPRulesList}'
		},
		flex : 1
	}, {
		xtype : 'rules-mpruleassignmentform',
		region : 'south',
		url : 'mpRulesAssignmentController/saveOrUpdateMPRuleAssignment',
		flex : 2,
		maxHeight : 390,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		permissionType : 'HgMealPenaltyAssignment',
		reference : 'mpRuleAssignmentForm'
	}

	]
});