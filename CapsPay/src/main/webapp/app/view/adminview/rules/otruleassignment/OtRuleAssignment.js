Ext.define('CapsPay.view.adminview.rules.otruleassignment.OtRuleAssignment', {
	extend : 'Ext.container.Container',
	xtype : 'rules-otruleassignment',
	title : 'OT Rule Assignment',
	requires : ['Ext.container.Container', 'CapsPay.view.adminview.rules.otruleassignment.OtRuleAssignmentController', 'CapsPay.view.adminview.rules.otruleassignment.OtRuleAssignmentModel', 'CapsPay.view.adminview.rules.otruleassignment.OtRuleAssignmentForm'],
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
	items : [{
		region : 'center',
		xtype : 'customgrid',
		// this model name property is used to add column level filter based upon model data type
		modelName : 'CapsPay.model.rules.OtRuleAssignment',
		reference : 'otRuleAssignmentGrid',
		selModel : {
			mode : 'MULTI'
		},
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
			reference : 'contractComboForOtRuleAssignment',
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
		}, {
			xtype : 'textfield',
			hidden : true,
			reference : 'txtContractType',
			name : 'contractType'
		}],
		columns : [{
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'OT Rule Assignment Id',
			width : 150,
			hidden : true,
			dataIndex : 'otRuleAssignmentId'
		}, {
			text : 'OT Rule Id',
			width : 100,
			hidden : true,
			dataIndex : 'otRuleId'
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
			width : 100,
			dataIndex : 'scheduleName'
		}, {
			text : 'Occupation Code',
			width : 100,
			dataIndex : 'occupationCode'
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
			dataIndex : 'workStatusDescription'
		}, {
			text : 'Day Type',
			width : 100,
			dataIndex : 'dayType'
		}, {
			text : 'Rule Name',
			width : 100,
			flex : 1,
			align : 'center',
			dataIndex : 'otRuleName'
		},{
			text : 'Hourly Pay Rate',
			width : 100,
			flex : 1,
			align : 'center',
			dataIndex : 'hourlyPayRate'
		}],
		bind : {
			store : '{otRuleAssignmentList}'
		},
		flex : 1
	}, {
		xtype : 'rules-otruleassignmentform',
		region : 'south',
		url : 'otRuleAssignmentController/saveOrUpdateOTRuleAssignment',
		flex : 3,
		maxHeight : 520,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		permissionType : 'HgRuleAssignment',
		reference : 'otRuleAssignmentForm'
	}]
});