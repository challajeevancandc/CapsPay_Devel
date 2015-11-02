/**
 * Admin's rules - Change Of Day Assignment view
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.changeofdayassignment.ChangeOfDayAssignment', {
	extend : 'Ext.container.Container',
	xtype : 'rules-changeofdayassignment',
	title : 'Changel Of Day Assignment',
	requires : [ 'Ext.container.Container', 'Ext.grid.filters.Filters',
			'CapsPay.view.adminview.rules.changeofdayassignment.ChangeOfDayAssignmentController',
			'CapsPay.view.adminview.rules.changeofdayassignment.ChangeOfDayAssignmentModel',
			'CapsPay.view.adminview.rules.changeofdayassignment.ChangeOfDayAssignmentForm' ],
	controller : 'rules-changeofdayassignment-viewctrl',
	viewModel : {
		type : 'rules-changeofdayassignment-viewmodel'
	},
	//added property to get the grid object and form xtype dynamically
	gridReference : 'changeOfDayAssignmentGrid',
	formReference : 'changeOfDayAssignmentForm',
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
		modelName : 'CapsPay.model.rules.ChangeOfDayAssignment',
		reference : 'changeOfDayAssignmentGrid',
		tbar : [ {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Contract Name',
			cls : 'tbLblCls',
			valueField : 'id',
			displayField : 'contractName',
			emptyText : 'Select Contract...',
			labelSeparator : '',
			reference : 'gridChangeOfDayAssignmentContractCmb',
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
			text : 'Idhg Change Of Day Rule Assignment',
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'id'
		}, {
			text : 'Idhg Change Of Day Rule',
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'idhgChangeOfDay'
		}, {
			text : 'Idcontract',
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'idcontract'
		}, {
			text : 'Idunioncontract',
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'idunioncontract'
		}, {
			text : 'Idschedule',
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'idschedule'
		}, {
			text : 'Idscheduleoccupation',
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'idscheduleoccupation'
		}, {
			text : 'idUnionjurisdiction',
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'idUnionjurisdiction'
		}, {
			text : 'Update Count',
			minWidth : 130,
			hidden : true,
			flex : 1,
			dataIndex : 'updateCount'
		}, {
			text : 'Union Id',
			minWidth : 90,
			width: 90,
			//flex : 1,
			dataIndex : 'unionId'
		}, {
			text : 'Schedule',
			minWidth : 90,
			width: 90,
			//flex : 1,
			dataIndex : 'scheduleName'
		}, {
			text : 'Occ Code',
			minWidth : 90,
			width: 90,
			//flex : 1,
			dataIndex : 'occCode'
		}, {
			text : 'Budget',
			minWidth : 70,
			width: 70,
			//flex : 1,
			dataIndex : 'budget'
		}, {
			text : 'Special Rule',
			minWidth : 110,
			width: 110,
			//flex : 1,
			dataIndex : 'projectSpecialRule'
		}, {
			text : 'Category',
			minWidth : 90,
			width: 90,
			//flex : 1,
			dataIndex : 'projectCategory'
		}, {
			text : 'Work Zone',
			minWidth : 100,
			width: 100,
			//flex : 1,
			dataIndex : 'workZone'
		}, {
			text : 'Prod',
			minWidth : 60,
			width: 60,
			//flex : 1,
			dataIndex : 'prod'
		}, {
			text : 'Day Type',
			minWidth : 80,
			width: 80,
			//flex : 1,
			dataIndex : 'dayType'
		}, {
			text : 'Work Status',
			minWidth : 90,
			width: 90,
			//flex : 1,
			dataIndex : 'workStatusDesc'
		}, {
			text : 'Day Number',
			minWidth : 90,
			width: 90,
			//flex : 1,
			dataIndex : 'dayNumber'
		}, {
			text : 'Day Of Week',
			minWidth : 90,
			width: 90,
			//flex : 1,
			dataIndex : 'dayOfWeek'
		}, {
			text : 'Rule Name',
			minWidth : 150,
			width: 150,
			//flex : 1,
			dataIndex : 'ruleName'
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
		}],
		bind : {
			store : '{changeOfDayAssignmentList}'
		},
		flex : 1
	}, {
		xtype : 'rules-changeofdayassignmentform',
		region : 'south',
		url : 'changeOfDayAssignmentController/saveOrUpdateChangeOfDayAssignment',
		flex : 2,
		maxHeight : 430,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		isCopyBtn : false,
		permissionType : 'HgChangeOfDayAssignment',
		reference : 'changeOfDayAssignmentForm'
	} ]
});