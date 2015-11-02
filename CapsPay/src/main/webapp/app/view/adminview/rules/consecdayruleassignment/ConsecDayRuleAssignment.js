/**
 * Admin's rules - Consec Day Rule Assignment view
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.consecdayruleassignment.ConsecDayRuleAssignment', {
	extend : 'Ext.container.Container',
	xtype : 'rules-consecdayruleassignment',
	title : 'Consec Day Rule Assignment',
	requires : [ 'Ext.container.Container', 'Ext.grid.filters.Filters',
			'CapsPay.view.adminview.rules.consecdayruleassignment.ConsecDayRuleAssignmentController',
			'CapsPay.view.adminview.rules.consecdayruleassignment.ConsecDayRuleAssignmentModel',
			'CapsPay.view.adminview.rules.consecdayruleassignment.ConsecDayRuleAssignmentForm' ],
	controller : 'rules-consecdayruleassignment-viewctrl',
	viewModel : {
		type : 'rules-consecdayruleassignment-viewmodel'
	},
	//added property to get the grid object and form xtype dynamically
	gridReference : 'consecDayRuleAssignmentGrid',
	formReference : 'consecDayRuleAssignmentForm',
	//End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		region : 'center',
		xtype : 'customgrid',
		//this model  name property is used to add  column level filter based upon model data type
		modelName : 'CapsPay.model.rules.ConsecDayRuleAssignment',
		reference : 'consecDayRuleAssignmentGrid',
		tbar : [ {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Contract Name',
			cls : 'tbLblCls',
			valueField : 'contractId',
			displayField : 'contractName',
			emptyText : 'Select Contract...',
			reference : 'contractComboForConsecDayRuleAssignment',
			width : '50%',
			labelSeparator : '',
			maxWidth:450,
			listConfig : {
				minWidth : 300
			},
			bind : {
				store : '{contractList}'
			}
			,
			listeners : {
				select : 'onContractNameSelect'
			}
		} ],
		columns : [ {
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'Idhg Consec Day Rule Assignment',
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'consecutiveDayRuleAssignmentId'
		}, {
			text : 'Idhg Consec Day Rule',
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'consecutiveDayRuleId'
		}, {
			text : 'Idcontract',
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'contractId'
		}, {
			text : 'Idunioncontract',
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'contractUnionId'
		}, {
			text : 'Idschedule',
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'contractUnionScheduleId'
		}, {
			text : 'Idscheduleoccupation',
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'contractUnionScheduleOccupationId'
		}, {
			text : 'Update Count',
			minWidth : 130,
			hidden : true,
			flex : 1,
			dataIndex : 'updateCount'
		}, {
			text : 'Union Id',
			minWidth : 90,
			//flex : 1,
			dataIndex : 'unionId'
		}, {
			text : 'Schedule',
			minWidth : 90,
			//flex : 1,
			dataIndex : 'scheduleName'
		}, {
			text : 'Occ Code',
			minWidth : 90,
			//flex : 1,
			dataIndex : 'occupationCode'
		}, {
			text : 'Budget',
			minWidth : 70,
			//flex : 1,
			dataIndex : 'budget'
		}, {
			text : 'Special Rule',
			minWidth : 110,
			//flex : 1,
			dataIndex : 'projectSpecialRule'
		}, {
			text : 'Category',
			minWidth : 90,
			//flex : 1,
			dataIndex : 'projectCategory'
		}, {
			text : 'Work Zone',
			minWidth : 100,
			//flex : 1,
			dataIndex : 'workZone'
		}, {
			text : 'Prod',
			minWidth : 60,
			//flex : 1,
			dataIndex : 'prod'
		}, {
			text : 'Day Type',
			minWidth : 90,
			//flex : 1,
			dataIndex : 'dayType'// ???????????????????????????????????????????????????????????????????????????????????????????????
		}, {
			text : 'Work Status',
			minWidth : 120,
			//flex : 1,
			dataIndex : 'workStatusDescription'
		}, {
			text : 'Day Number',
			minWidth : 120,
			//flex : 1,
			dataIndex : 'dayNumber'
		}, {
			text : 'Day Of Week',
			minWidth : 120,
			//flex : 1,
			dataIndex : 'dayOfWeek'
		}, {
			text : 'Rule Name',
			minWidth : 150,
			//flex : 1,
			dataIndex : 'consecutiveDayRuleName'
		}, {
			text : 'Update User',
			minWidth : 130,
			hidden : true,
			flex : 1,
			dataIndex : 'updateUser'
		}, {
			text : 'updateDateTime',
			minWidth : 130,
			hidden : true,
			flex : 1,
			dataIndex : 'updateDatetime'
		},{
			xtype : 'textfield',
			hidden : true,
			reference : 'txtContractType',
			name : 'contractType'
		}],
		bind : {
			store : '{consecDayRuleAssignmentList}'
		},
		flex : 1
	}, {
		xtype : 'rules-consecdayruleassignmentform',
		region : 'south',
		url : 'consecDayRuleAssignmentController/saveOrUpdateConsecDayRuleAssignment',
		flex : 2,
		maxHeight : 440,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		isCopyBtn : false,
		permissionType : 'HgConsecDayRuleAssignment',
		reference : 'consecDayRuleAssignmentForm'
	} ]
});