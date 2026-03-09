/**
 * Admin's rules - Fringe Rule Assignment view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.fringeruleassignment.FringeRuleAssignment', {
	extend : 'Ext.form.Panel',
	xtype : 'rules-fringeruleassignment',
	title : 'Fringe Rule Assignment',
	requires : ['Ext.container.Container', 'Ext.grid.filters.Filters', 'CapsPay.view.adminview.rules.fringeruleassignment.FringeRuleAssignmentController', 'CapsPay.view.adminview.rules.fringeruleassignment.FringeRuleAssignmentModel',
			'CapsPay.view.adminview.rules.fringeruleassignment.FringeRuleAssignmentForm'],
	controller : 'rules-fringeruleassignment-viewctrl',
	viewModel : {
		type : 'rules-fringeruleassignment-viewmodel'
	},
	// added property to get the grid object and form xtype dynamically
	gridReference : 'fringeRuleAssignmentGrid',
	formReference : 'fringeRuleAssignmentForm',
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
		modelName : 'CapsPay.model.rules.FringeRuleAssignment',
		reference : 'fringeRuleAssignmentGrid',
		tbar : [{
			xtype : 'combo',
			selectOnFocus : true,
			forceSelection : true,
			fieldLabel : 'Contract Name',
			cls : 'tbLblCls',
			valueField : 'contractId',
			displayField : 'contractName',
			emptyText : 'Select Contract...',
			queryMode : 'local',
			reference : 'contractComboForFringeRuleAssignment',
			width : '50%',
			labelSeparator : '',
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
		/*
		 * xtype : 'combo', selectOnFocus : true, fieldLabel : 'Contract Name', cls : 'tbLblCls', valueField : 'id', displayField : 'contractName', emptyText : 'Select Contract...', labelSeparator : '', reference : 'contractComboForFringeRuleAssignment', width : '50%', maxWidth:450, listConfig : {
		 * minWidth : 300 }, bind : { store : '{contractList}' } , listeners : { select : 'onContractSelect' }
		 */}],
		 selModel : {
			mode : 'MULTI'
		},
		columns : [{
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'FringeRuleAssignment Id',
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'fringeRuleAssignmentId'
		}, {
			text : 'FringeRule Id',
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'fringeRuleId'
		}, {
			text : 'ContractId',
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'contractId'
		}, {
			text : 'ContractUnionId',
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'contractUnionId'
		}, {
			text : 'ContractUnionSchedule Id',
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'contractUnionScheduleId'
		}, {
			text : 'ContractUnionScheduleOccupation Id',
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'contractUnionScheduleOccupationId'
		}, /*
			 * { text : 'idUnionjurisdiction', hidden : true, minWidth : 100, flex : 1, dataIndex : 'idUnionjurisdiction' },
			 */{
			text : 'Update Count',
			minWidth : 130,
			hidden : true,
			flex : 1,
			dataIndex : 'updateCount'
		}, {
			text : 'Union Id',
			minWidth : 90,
			width : 90,
			// flex : 1,
			dataIndex : 'unionId'
		}, {
			text : 'Schedule',
			minWidth : 90,
			width : 90,
			// flex : 1,
			dataIndex : 'scheduleName'
		}, {
			text : 'Occ Code',
			minWidth : 90,
			width : 90,
			// flex : 1,
			dataIndex : 'occupationCode'
		}, {
			text : 'Budget',
			minWidth : 70,
			width : 70,
			// flex : 1,
			dataIndex : 'budget'
		}, {
			text : 'Special Rule',
			minWidth : 110,
			width : 110,
			// flex : 1,
			dataIndex : 'projectSpecialRule'
		}, {
			text : 'Category',
			minWidth : 90,
			width : 90,
			// flex : 1,
			dataIndex : 'projectCategory'
		}, {
			text : 'Work Zone',
			minWidth : 100,
			width : 100,
			// flex : 1,
			dataIndex : 'workZone'
		}, {
			text : 'Prod',
			minWidth : 60,
			width : 60,
			// flex : 1,
			dataIndex : 'prod'
		}, {
			text : 'Day Type',
			minWidth : 80,
			width : 80,
			// flex : 1,
			dataIndex : 'dayType'
		}, {
			text : 'Work Status',
			minWidth : 90,
			width : 90,
			// flex : 1,
			dataIndex : 'workStatusDescription'
		}, {
			text : 'Day Number',
			minWidth : 90,
			width : 90,
			// flex : 1,
			dataIndex : 'dayNumber'
		}, {
			text : 'Day Of Week',
			minWidth : 90,
			width : 90,
			// flex : 1,
			dataIndex : 'dayOfWeek'
		}, {
			text : 'Rule Name',
			minWidth : 150,
			width : 150,
			// flex : 1,
			dataIndex : 'fringeCode'
		}, {
			text : 'Update User',
			minWidth : 130,
			hidden : true,
			flex : 1,
			dataIndex : 'updateUser'
		}, {
			text : 'UpdateDateTime',
			minWidth : 130,
			hidden : true,
			flex : 1,
			dataIndex : 'updateDatetime'
		}, {
			xtype : 'textfield',
			hidden : true,
			reference : 'txtContractType',
			name : 'contractType'
		},
			{
				text : 'Residence State',
				width : 100,
				dataIndex : 'residenceState'
			}],
		bind : {
			store : '{fringeRuleAssignmentList}'
		},
		flex : 1
	}, {
		xtype : 'rules-fringeruleassignmentform',
		region : 'south',
		url : 'fringeRuleAssignmentController/saveOrUpdateFringeRuleAssignment',
		flex : 2,
		maxHeight : 450,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		isCopyBtn : false,
		permissionType : 'FrFringeRuleAssignment',
		reference : 'fringeRuleAssignmentForm'
	}]
});