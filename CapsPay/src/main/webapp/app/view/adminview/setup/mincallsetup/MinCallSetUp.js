/**
 * Min Call SetUp detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.mincallsetup.MinCallSetUp', {
	extend : 'Ext.form.Panel',
	xtype : 'setup-mincallsetup',
	title : 'Contract-Unions',
	requires : ['Ext.container.Container', 'CapsPay.view.adminview.setup.mincallsetup.MinCallSetUpModel', 'CapsPay.view.adminview.setup.mincallsetup.MinCallSetUpController', 'CapsPay.view.adminview.setup.mincallsetup.MinCallSetUpForm'],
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
	items : [{
		xtype : 'customgrid',
		enableGridFilter : true,
		// this model name property is used to add column level filter based
		// upon model data type
		modelName : 'CapsPay.model.setup.MinCallSetUp',
		reference : 'minCallSetUpGrid',
		// titleText : 'Contract-Unions',
		tbar : [{
			xtype : 'combo',
			selectOnFocus : true,
			forceSelection : true,
			fieldLabel : 'Contract Name',
			cls : 'tbLblCls',
			labelSeparator : '',
			valueField : 'contractId',
			displayField : 'contractName',
			emptyText : 'Select Contract...',
			reference : 'mincalsetupContractNameCmb',
			queryMode : 'local',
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
		selModel : {
			mode : 'MULTI'
		},
		columns : [{
			xtype : 'rownumberer',
			minWidth : 30,
			width : 40
		}, {
			text : 'RV Rule Assignment Id',
			dataIndex : 'minimumCallSetupId',
			minWidth : 150,
			// flex : 1,
			hidden : true
		}, {
			text : 'UnionId',
			dataIndex : 'unionId',
			// flex : 1,
			minWidth : 100,
			filterField : true
		}, {
			text : 'Schedule',
			dataIndex : 'scheduleCode',
			// flex : 1,
			minWidth : 100,
			filterField : true
		}, {
			text : 'Occ Code',
			dataIndex : 'occupationCode',
			// flex : 1,
			minWidth : 200,
			filterField : true
		}, {
			text : 'Budget',
			dataIndex : 'budget',
			// flex : 1,
			minWidth : 100,
			filterField : true
		}, {
			text : 'Special Rule',
			dataIndex : 'projectSpecialRule',
			// flex : 1,
			minWidth : 120,
			filterField : true
		}, {
			text : 'Project Category',
			dataIndex : 'projectCategory',
			// flex : 1,
			minWidth : 120,
			filterField : true
		}, {
			text : 'Work Zone',
			dataIndex : 'workZone',
			// flex : 1,
			minWidth : 120,
			filterField : true
		}, {
			text : 'Prod',
			dataIndex : 'prod',
			// flex : 1,
			minWidth : 50,
			filterField : true
		}, {
			text : 'Day Type',
			dataIndex : 'dayType',
			// flex : 1,
			minWidth : 50,
			filterField : true
		}, {
			text : 'Day Number',
			dataIndex : 'dayNumber',
			// flex : 1,
			minWidth : 80,
			filterField : true
		}, {
			text : 'Day of Week',
			dataIndex : 'dayOfWeek',
			// flex : 1,
			minWidth : 100,
			filterField : true
		}, {
			text : 'Number of Days Worked',
			dataIndex : 'numberOfDaysWorked',
			// flex : 1,
			minWidth : 150,
			filterField : true
		}, {
			text : 'Min Call Hours',
			dataIndex : 'minimumCallHours',
			// flex : 1,
			renderer : Ext.util.Format.numberRenderer('0.00'),
			minWidth : 150,
			filterField : true
		}, {
			text : 'RPV Min Call Hours',
			renderer : Ext.util.Format.numberRenderer('0.00'),
			dataIndex : 'rpvMinimumCallHours',
			// flex : 1,
			minWidth : 150,
			filterField : true
		}, {
			text : 'RPV Min Call Mult',
			dataIndex : 'rpvMinimumCallMult',
			// flex : 1,
			minWidth : 200,
			filterField : true
		}, {
			text : 'Contract Id',
			dataIndex : 'contractId',
			hidden : true,
			// flex : 1,
			minWidth : 100
		}, {
			text : 'ContractUnion Id',
			dataIndex : 'contractUnionId',
			hidden : true,
			// flex : 1,
			minWidth : 120
		}, {
			text : 'Schedule Id',
			dataIndex : 'contractUnionScheduleId',
			hidden : true,
			// flex : 1,
			minWidth : 120
		}, {
			text : 'ScheduleOccupation Id',
			dataIndex : 'contractUnionScheduleOccupationId',
			hidden : true,
			// flex : 1,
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
			// flex : 1,
			hidden : true
		}, {
			text : 'Update User',
			dataIndex : 'updateUser',
			minWidth : 100,
			hidden : true,
			flex : 1
		}, {
			text : 'UpdateDatetime',
			dataIndex : 'updateDatetime',
			minWidth : 150,
			hidden : true,
			flex : 1
		}, {
            text : '# Work Hours more than',
            minWidth : 170,
            flex : 1,
            align : 'center',
            hidden : true,
            dataIndex : 'workHoursMoreThan'
        },{
            text : 'Min Call',
            minWidth : 80,
            flex : 1,
            align : 'center',
            hidden : true,
            dataIndex : 'minCall'
        }],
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
		permissionType : 'HgMinCallAssignment',
		reference : 'minCallSetUpForm'
	}],
	listeners : {
		afterrender : 'getMinimumCallSetupListByContractId'
	}
});