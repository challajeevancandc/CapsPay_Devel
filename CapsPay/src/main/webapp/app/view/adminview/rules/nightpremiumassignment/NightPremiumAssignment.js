/**
 * Admin's rules - Night Premium Assignment view
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.nightpremiumassignment.NightPremiumAssignment', {
	extend : 'Ext.container.Container',
	xtype : 'rules-nightpremiumassignment',
	title : 'Night Premium Assignment',
	requires : [ 'Ext.container.Container', 'Ext.grid.filters.Filters',
			'CapsPay.view.adminview.rules.nightpremiumassignment.NightPremiumAssignmentController',
			'CapsPay.view.adminview.rules.nightpremiumassignment.NightPremiumAssignmentModel',
			'CapsPay.view.adminview.rules.nightpremiumassignment.NightPremiumAssignmentForm' ],
	controller : 'rules-nightpremiumassignment-viewctrl',
	viewModel : {
		type : 'rules-nightpremiumassignment-viewmodel'
	},
	//added property to get the grid object and form xtype dynamically
	gridReference : 'nightPremiumAssignmentGrid',
	formReference : 'nightPremiumAssignmentForm',
	//End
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
		modelName : 'CapsPay.model.rules.NightPremiumAssignment',
		reference : 'nightPremiumAssignmentGrid',
		tbar : [ {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Contract Name',
			cls : 'tbLblCls',
			valueField : 'contractId',
			displayField : 'contractName',
			emptyText : 'Select Contract...',
			queryMode : 'local',
			reference : 'gridNightPremiumContractCmb',
			labelSeparator : '',
			width : '50%',
			maxWidth:450,
			listConfig : {
				minWidth : 300
			},
			bind : {
				store : '{contractList}'
			}
			,
			listeners : {
				select : 'onContractSelect'
			}
		} ],
		columns : [ {
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'Id NightPremiumAssignment',
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'nightPremiumAssignmentId'
		}, {
			text : 'IdhgNightPremium',
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'nightPremiumId'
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
			minWidth : 100,
			width: 100,
			//flex : 1,
			dataIndex : 'unionId'
		}, {
			text : 'Schedule',
			minWidth : 90,
			width: 90,
			//flex : 1,
			dataIndex : 'sheduleName'
		}, {
			text : 'Occ Code',
			minWidth : 90,
			width: 90,
			//flex : 1,
			dataIndex : 'occupationCode'
		}, {
			text : 'Budget',
			minWidth : 110,
			width: 110,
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
			minWidth : 100,
			width: 100,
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
			minWidth : 90,
			width: 90,
			//flex : 1,
			dataIndex : 'prod'
		}, 
		{
			text : 'Day Type',
			minWidth : 90,
			//flex : 1,
			dataIndex : 'dayType'
		},{
			text : 'Rule Name',
			minWidth : 200,
			width: 200,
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
		},{
			xtype : 'textfield',
			hidden : true,
			reference : 'txtContractType',
			name : 'contractType'
		}
		
		],
		bind : {
			store : '{nightPremiumAssignmentList}'
		},
		flex : 1
	}, {
		xtype : 'rules-nightpremiumassignmentform',
		region : 'south',
		url : 'nightPremiumAssignmentController/saveOrUpdateNightPremiumAssignment',
		flex : 1,
		maxHeight : 350,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		isCopyBtn : false,
		permissionType : 'HgNightPremiumAssignment',
		reference : 'nightPremiumAssignmentForm'
	} ]
});