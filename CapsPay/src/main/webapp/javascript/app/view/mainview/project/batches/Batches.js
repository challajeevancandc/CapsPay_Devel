/**
 * Main's project - Batches view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.batches.Batches', {
	extend : 'Ext.container.Container',
	xtype : 'project-batches',
	title : 'Locations',
	requires : [ 'Ext.container.Container',
			'CapsPay.view.mainview.project.batches.BatchesModel',
			'CapsPay.view.mainview.project.batches.BatchesController',
			'CapsPay.view.mainview.project.batches.BatchesForm' ],
	controller : 'project-batches-viewctrl',
	viewModel : {
		type : 'project-batches-viewmodel'
	},
	// added property to get the grid object and form dynamically
	gridReference : 'batchesGrid',
	formReference : 'batchesForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		xtype : 'customgrid',
		region : 'center',
		reference : 'batchesGrid',

		tbar : [ {
			xtype : 'combo',
			selectOnFocus : true,
			cls : 'tbLblCls',
			fieldLabel : 'Status',
			labelWidth : 80,
			emptyText : 'Select Status...',
			reference : 'gridStatusCmb',
			valueField : 'id',
			displayField : 'value',
			queryMode : 'local',
			forceSelection : true,
			labelSeparator : '',
			listConfig : {
				minWidth : 350
			},
			bind : {
				store : '{batchStatusList}'
			},
			name : 'status'
		// listeners : {
		// select : 'onFringeTypeSelect'
		// }
		}, {
			xtype : 'checkbox',
			cls : 'tbLblCls',
			fieldLabel : 'Show Batches from all projects',
			labelWidth:190,
			labelSeparator : '',
			margin : '0 0 0 10',
			inputValue : 1,
			uncheckedValue : 0,
			name : 'showBatches'
		} ],

		columns : [ {
			xtype : 'rownumberer',
			minWidth : 40
		}, {
			text : 'Pay Date',
			dataIndex : 'payDate',
			minWidth : 100,
			// flex : 1,
			hidden : true
		}, {
			text : 'Update Count',
			dataIndex : 'updateCount',
			minWidth : 100,
			flex : 1,
			hidden : true
		}, {
			text : 'Batch Num',
			dataIndex : 'id',//idbatch
			minWidth : 100
		// flex : 1,
		}, {
			text : 'Batch Type',
			dataIndex : 'batchType',
			minWidth : 100,
		}, {
			text : 'Batch Description',
			dataIndex : 'batchDescription',
			minWidth : 200,
		}, {
			text : 'Batch Status',
			dataIndex : 'batchStatus',
			minWidth : 100,
		}, {
			text : 'Work Start Date',
			dataIndex : 'workStartDate',
			minWidth : 130,
		}, {
			text : 'Timecards',
			dataIndex : 'numCards',
			minWidth : 100,
		}, {
			text : 'Notes',
			dataIndex : 'notes',
			minWidth : 40,
		}, {
			text : 'Due Date',
			dataIndex : 'dueDate',
			minWidth : 80,
		}, {
			text : 'Office',
			dataIndex : 'officeAbrev',
			minWidth : 70
		}, {
			text : 'Idlocation',
			dataIndex : 'idlocation',
			minWidth : 70,
			hidden : true
		}, {
			text : 'IdProjectLocation',
			dataIndex : 'idProjectLocation',
			minWidth : 100,
			hidden : true
		}, {
			text : 'Idoffice',
			dataIndex : 'idoffice',
			minWidth : 50,
			hidden : true
		}, {
			text : 'IdofficeInvoice',
			dataIndex : 'idofficeInvoice',
			minWidth : 80,
			hidden : true
		}, {
			text : 'Waive Mp',
			dataIndex : 'waiveMp',
			minWidth : 100,
			hidden : true
		}, {
			text : 'Use French Hours',
			dataIndex : 'useFrenchHours',
			minWidth : 100,
			hidden : true
		}, {
			text : 'French Hours Day 1',
			dataIndex : 'frenchHoursDay1',
			minWidth : 130,
			hidden : true
		}, {
			text : 'French Hours Day 2',
			dataIndex : 'frenchHoursDay2',
			minWidth : 130,
			hidden : true
		}, {
			text : 'French Hours Day 3',
			dataIndex : 'frenchHoursDay3',
			minWidth : 130,
			hidden : true
		}, {
			text : 'French Hours Day 4',
			dataIndex : 'frenchHoursDay4',
			minWidth : 130,
			hidden : true
		}, {
			text : 'French Hours Day 5',
			dataIndex : 'frenchHoursDay5',
			minWidth : 130,
			hidden : true
		}, {
			text : 'French Hours Day 6',
			dataIndex : 'frenchHoursDay6',
			minWidth : 130,
			hidden : true
		}, {
			text : 'French Hours Day 7',
			dataIndex : 'frenchHoursDay7',
			minWidth : 130,
			hidden : true
		}, {
			text : 'Pay Premium Ot',
			dataIndex : 'payPremiumOt',
			minWidth : 100,
			hidden : true
		}, {
			text : 'Ignore Premium Ot',
			dataIndex : 'ignorePremiumOt',
			minWidth : 100,
			hidden : true
		}, {
			text : 'Allow Walking Meals',
			dataIndex : 'allowWalkingMeals',
			minWidth : 120,
			hidden : true
		}, {
			text : 'Project Special Rule',
			dataIndex : 'projectSpecialRule',
			minWidth : 120,
			hidden : true
		}, {
			text : 'Travel at OT PremRate',
			dataIndex : 'travelAtOtPremRate',
			minWidth : 120,
			hidden : true
		}, {
			text : 'Ignore Producers Week',
			dataIndex : 'ignoreProducersWeek',
			minWidth : 120,
			hidden : true
		}, {
			text : 'Project',
			dataIndex : 'projName',
			minWidth : 60,
			hidden : true
		}, {
			text : 'Idproject',
			dataIndex : 'idproject',
			minWidth : 60,
			hidden : true
		}, {
			text : 'Default Work Zone',
			dataIndex : 'workZone',
			minWidth : 100,
			hidden : true
		}, {
			text : 'Suppress Reg Pay',
			dataIndex : 'suppressRegPay',
			minWidth : 80,
			hidden : true
		}, {
			text : 'Check Memo',
			dataIndex : 'checkMemo',
			minWidth : 80,
			hidden : true
		}, {
			text : 'Client/Production Job Number',
			dataIndex : 'idclientProdJobNum',
			minWidth : 150,
			hidden : true
		}, {
			text : 'Signatory Number',
			dataIndex : 'signatoryNumber',
			minWidth : 100,
			hidden : true
		}, {
			text : 'Signatory Account',
			dataIndex : 'signatoryAccount',
			minWidth : 100,
			hidden : true
		}, {
			text : 'Created Date',
			dataIndex : 'createDatetime',
			minWidth : 80,
			hidden : true
		}, {
			text : 'Check Numbers Assigned',
			dataIndex : 'checkNumbersAssigned',
			minWidth : 100,
			hidden : true
		}, {
			text : 'Checks Printed',
			dataIndex : 'checksPrinted',
			minWidth : 100,
			hidden : true
		}, {
			text : 'Sent To Accounting',
			dataIndex : 'sentToAccounting',
			minWidth : 100,
			hidden : true
		}, {
			text : 'Adjustment',
			dataIndex : 'isAdjustment',
			minWidth : 80,
			hidden : true
		}, {
			text : 'InternalUse',
			dataIndex : 'isInternalUse',
			minWidth : 80,
			hidden : true
		}, {
			text : 'Check Pay Period Override',
			dataIndex : 'checkPayPeriodOverride',
			minWidth : 100,
			hidden : true
		}, {
			text : 'Last Updated By',
			dataIndex : 'updateUser',
			minWidth : 100,
			hidden : true
		}, {
			text : 'Last Updated Date',
			dataIndex : 'updateDatetime',
			minWidth : 100,
			hidden : true
		}, {
			text : 'isCfwtExempt',
			dataIndex : 'isCfwtExempt',
			minWidth : 100,
			hidden : true
		}, {
			text : '',
			dataIndex : '',
			minWidth : 70,
		} ],
		bind : {
			store : '{batchesList}'
		},
		flex : 1,
		split : true
	}, {
		xtype : 'project-batchesform',
		url : '',
		region : 'south',
		flex : 1,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		reference : 'batchesForm'
	} ]
});