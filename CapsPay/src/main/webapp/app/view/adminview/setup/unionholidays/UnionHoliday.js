/**
 * Setup-Union holiday detail view
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.unionholidays.UnionHoliday', {
	extend : 'Ext.container.Container',
	xtype : 'setup-unionholidays',
	title : 'Union Holidays',
	requires : [ 'Ext.container.Container', 'Ext.grid.filters.Filters',
			'CapsPay.view.adminview.setup.unionholidays.UnionHolidayController',
			'CapsPay.view.adminview.setup.unionholidays.UnionHolidayModel',
			'CapsPay.view.adminview.setup.unionholidays.UnionHolidayForm' ],
	controller : 'setup-unionholiday-viewctrl',
	viewModel : {
		type : 'setup-unionholiday-viewmodel'
	},
	//added property to get the grid object and form xtype dynamically
	gridReference : 'unionHolidayGrid',
	formReference : 'unionHolidayForm',
	//End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		region : 'center',
		xtype : 'customgrid',
		enableGridFilter : true,
		// this model name property is used to add column level filter based
		// upon model data type
		modelName : 'CapsPay.model.setup.UnionHoliday',
		reference : 'unionHolidayGrid',
		//titleText : 'Union Holidays',

		tbar : [ {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Contract Name',
			cls : 'tbLblCls',
			labelSeparator : '',
			maxWidth : 450,
			valueField : 'contractId',
			displayField : 'contractName',
			emptyText : 'Select Contract...',
			name : 'contractId',
			reference : 'gridContractNameCmb',
			queryMode : 'local',
			forceSelection : true,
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
		}, {
			xtype : 'combo',
			selectOnFocus : true,
			cls : 'tbLblCls',
			fieldLabel : 'Union Local',
			labelSeparator : '',
			maxWidth : 250,
			bind : {
				store : '{contractUnionComboListByContractId}'
			},
			valueField : 'unionLocalId',
			displayField : 'unionId',
			queryMode : 'local',
//			forceSelection : true,
			name : 'unionLocalId',
			reference : 'gridContractUnoinLocalCmb',
			listeners : {
				select : 'onContractUnionLocalSelect'
			},
			width : '25%'
		} ],

		columns : [ {
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'UnionHoliday Id',
			flex : 1,
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'unionHolidayId'
		}, {
			text : 'Holiday Code',
			minWidth : 300,
			flex : 1,
			dataIndex : 'holidayCode',
			filterField : true 
		}, {
			text : 'Holiday Name',
			minWidth : 300,
			flex : 1,
			dataIndex : 'holidayName',
			filterField : true 
		}, {
			text : 'Contract Id',
			minWidth : 100,
			hidden : true,
			flex : 1,
			dataIndex : 'contractId'
		}, {
			text : 'UnionLocal Id',
			minWidth : 100,
			hidden : true,
			flex : 1,
			dataIndex : 'unionLocalId'
		}, {
			text : 'HolidayDefinition Id',
			minWidth : 100,
			hidden : true,
			flex : 1,
			dataIndex : 'holidayDefinitionId'
		}, {
			text : 'updateDateTime',
			minWidth : 130,
			hidden : true,
			flex : 1,
			dataIndex : 'updateDatetime'
		}, {
			text : 'Update User',
			minWidth : 130,
			hidden : true,
			flex : 1,
			dataIndex : 'updateUser'
		}, {
			text : 'Update Count',
			minWidth : 130,
			hidden : true,
			flex : 1,
			dataIndex : 'updateCount'
		} ],
		bind : {
			store : '{setupUnionHolidaysList}'
		},
		flex : 1
	}, {
		xtype : 'setup-unionholidayform',
		region : 'south',
		url : 'unionHolidayController/saveOrUpdateUnionHoliday',
		flex : 1,
		maxHeight : 140,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		isCopyBtn : false,
		isAddGrp1 : true,
		isAddGrp2 : true,
		isAddGrp3 : true,
		permissionType : 'AxUnionHoliday',
		reference : 'unionHolidayForm'
	}

	]
});