/**
 * Min Call SetUp detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.mincallsetup.MinCallSetUp', {
	extend : 'Ext.container.Container',
	xtype : 'setup-mincallsetup',
	title : 'Contract-Unions',
	requires : [ 'Ext.container.Container',
			'CapsPay.view.adminview.setup.mincallsetup.MinCallSetUpModel',
			'CapsPay.view.adminview.setup.mincallsetup.MinCallSetUpController',
			'CapsPay.view.adminview.setup.mincallsetup.MinCallSetUpForm' ],
	controller : 'setup-mincallsetup-viewctrl',
	viewModel : {
		type : 'setup-mincallsetup-viewmodel'
	},
	// added property to get the grid object and form xtype dynamically
	gridReference : 'minCallSetUpGrid',
	formReference : 'minCallSetUpForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		xtype : 'customgrid',
		// this model name property is used to add column level filter based
		// upon model data type
		modelName : 'CapsPay.model.setup.MinCallSetUp',
		reference : 'minCallSetUpGrid',
		//titleText : 'Contract-Unions',
		tbar : [ {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Contract Name',
			cls : 'tbLblCls',
			labelSeparator : '',
			valueField : 'contractId',
			displayField : 'contractName',
			emptyText : 'Select Contract...',
			reference : 'gridContractNameCmb',
			queryMode : 'local',
			forceSelection : true,
			maxWidth : 300,
			width : '50%',
			listConfig : {
				minWidth : 350
			},
			bind : {
				store : '{contractList}'
			},
			listeners : {
				select : 'onContractSelect'
			},
			name : 'contractId'
		}],

		// gridSearchEnabled : false,
		columns : [ {
			xtype : 'rownumberer', minWidth : 30,
			width : 40
		}, {
			text : 'RV Rule Assignment Id',
			dataIndex : 'hgMinCallAssignmentId',
			minWidth : 150,
			//flex : 1,
			hidden : true
		}, {
			text : 'UnionId',
			dataIndex : 'unionId',
			//flex : 1,
			minWidth : 100
		}, {
			text : 'Schedule',
			dataIndex : 'scheduleCode',
			//flex : 1,
			minWidth : 100
		}, {
			text : 'Occ Code',
			dataIndex : 'occupationCode',
			//flex : 1,
			minWidth : 200
		}, {
			text : 'Budget',
			dataIndex : 'budget',
			//flex : 1,
			minWidth : 100
		}, {
			text : 'Special Rule',
			dataIndex : 'projectSpecialRule',
			//flex : 1,
			minWidth : 120
		}, {
			text : 'Project Category',
			dataIndex : 'projectCategory',
			//flex : 1,
			minWidth : 120
		}, {
			text : 'Work Zone',
			dataIndex : 'workZone',
			//flex : 1,
			minWidth : 120
		}, {
			text : 'Prod',
			dataIndex : 'prod',
			//flex : 1,
			minWidth : 50
		}, {
			text : 'Day Type',
			dataIndex : 'dayType',
			//flex : 1,
			minWidth : 50
		}, {
			text : 'Day Number',
			dataIndex : 'dayNumber',
			//flex : 1,
			minWidth : 80
		}, {
			text : 'Day of Week',
			dataIndex : 'dayOfWeek',
			//flex : 1,
			minWidth : 100
		}, {
			text : 'Number of Days Worked',
			dataIndex : 'numberOfDaysWorked',
			//flex : 1,
			minWidth : 150
		}, {
			text : 'Min Call Hours',
			renderer:  Ext.util.Format.numberRenderer('0.00'),
			dataIndex : 'minimumCallHours',
			//flex : 1,
			renderer:  Ext.util.Format.numberRenderer('0.00'),
			minWidth : 150
		}, {
			text : 'RPV Min Call Hours',
			renderer:  Ext.util.Format.numberRenderer('0.00'),
			dataIndex : 'rpvMinimumCallHours',
			//flex : 1,
			minWidth : 150
		}, {
			text : 'RPV Min Call Mult',
			dataIndex : 'rpvMinimumCallMult',
			//flex : 1,
			minWidth : 200
		},
		{
			text : 'Contract Id',
			dataIndex : 'contractId',
			hidden : true,
			//flex : 1,
			minWidth : 100
		}, {
			text : 'UnionContract Id',
			dataIndex : 'unionContractId',
			hidden : true,
			//flex : 1,
			minWidth : 120
		}, {
			text : 'Schedule Id',
			dataIndex : 'contractUnionScheduleId',
			hidden : true,
			//flex : 1,
			minWidth : 120
		}, {
			text : 'ScheduleOccupation Id',
			dataIndex : 'contractUnionScheduleOccupationId',
			hidden : true,
			//flex : 1,
			minWidth : 120
		}, {
			text : 'SortOrder',
			dataIndex : 'sortOrder',
			minWidth : 100,
			hidden : true,
			flex : 1
		}, {
			text : 'Update Count',
			dataIndex : 'updateCount',
			minWidth : 100,
			//flex : 1,
			hidden : true
		}, {
			text : 'Update User',
			dataIndex : 'updateUser',
			minWidth : 100,
			hidden : true,
			flex : 1
		}, {
			text : 'UpdateDatetime',
			dataIndex : 'UpdateDatetime',
			minWidth : 150,
			hidden : true,
			flex : 1
		} ],
		region : 'center',
		bind : {
			store : '{minCallSetUpList}'
		},
		flex : 1,
		split : true
	}, {
		xtype : 'setup-mincallsetupform',
		url : 'minimumCallSetupController/saveOrUpdateMinimumCallSetup',
		region : 'south',
		flex : 3,
		maxHeight : 490,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		reference : 'minCallSetUpForm'
	}

	]
	,
	listeners:{
		afterrender : 'getMinimumCallSetupListByContractId'
	}
});