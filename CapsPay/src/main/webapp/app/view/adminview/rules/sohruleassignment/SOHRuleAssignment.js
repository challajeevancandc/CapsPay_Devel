Ext.define('CapsPay.view.adminview.rules.sohruleassignment.SOHRuleAssignment', {
	extend : 'Ext.container.Container',
	xtype : 'rules-sohruleassignment',
	title : 'SOH Rule Assignment',
	requires : ['Ext.container.Container', 'CapsPay.view.adminview.rules.sohruleassignment.SOHRuleAssignmentController', 'CapsPay.view.adminview.rules.sohruleassignment.SOHRuleAssignmentModel', 'CapsPay.view.adminview.rules.sohruleassignment.SOHRuleAssignmentForm'],
	controller : 'rules-sohruleassignment-viewctrl',
	viewModel : {
		type : 'rules-sohruleassignment-viewmodel'
	},
	// added property to get the grid object and form dynamically
	gridReference : 'sohRuleAssignmentGrid',
	formReference : 'sohRuleAssignmentForm',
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
		modelName : 'CapsPay.model.rules.SOHRuleAssignment',
		reference : 'sohRuleAssignmentGrid',
		autoScroll : true,
		tbar : [{
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Contract Name',
			cls : 'tbLblCls',
			valueField : 'contractId',
			displayField : 'contractName',
			queryMode : 'local',
			emptyText : 'Select Contract...',
			reference : 'contractComboForSOHRuleAssignment',
			forceSelection : true,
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
		columns : [{
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'SOH Rule Assignment Id',
			width : 150,
			hidden : true,
			dataIndex : 'sohRuleAssignmentId'
		}, {
			text : 'SOH Rule Id',
			width : 100,
			hidden : true,
			dataIndex : 'sohRuleId'
		}, {
			text : 'ContractId',
			width : 100,
			hidden : true,
			dataIndex : 'contractId'
		}, {
			text : 'ContractUnion Id',
			width : 100,
			hidden : true,
			dataIndex : 'contractUnionId'
		}, {
			text : 'Schedule Id',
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
			text : 'Schedule Name',
			width : 200,
			dataIndex : 'scheduleName'
		}, {
			text : 'Occupation Code',
			width : 300,
			dataIndex : 'occupationCode'
		}, {
			text : 'Rule Name',
			width : 100,
			flex : 1,
			align : 'center',
			dataIndex : 'ruleName'
		}, {
			text : 'Location',
			width : 100,
			flex : 1,
			align : 'center',
			dataIndex : 'workState'
		}],
		bind : {
			store : '{sohRuleAssignmentList}'
		},
		flex : 1
	}, {
		xtype : 'rules-sohruleassignmentform',
		region : 'south',
		url : 'sohRulesAssignmentController/saveOrUpdateSOHRuleAssignment',
		flex : 1,
		maxHeight : 300,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		permissionType : 'HgRuleSpreadOfHoursAssignment',
		reference : 'sohRuleAssignmentForm'
	}]
});