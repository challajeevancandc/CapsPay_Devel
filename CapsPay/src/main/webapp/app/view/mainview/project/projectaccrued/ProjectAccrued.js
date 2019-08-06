/**
 * Main's project - Project Accrued view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.projectaccrued.ProjectAccrued', {
	extend : 'Ext.container.Container',
	xtype : 'project-projectaccrued',
	title : 'Project Accrued',
	requires : ['Ext.container.Container', 'CapsPay.view.mainview.project.projectaccrued.ProjectAccruedModel', 'CapsPay.view.mainview.project.projectaccrued.ProjectAccruedController'],
	controller : 'project-projectaccrued-viewctrl',
	viewModel : {
		type : 'project-projectaccrued-viewmodel'
	},
	// added property to get the grid object and form dynamically
	gridReference : 'projectAccruedGrid',
	formReference : 'projectAccruedForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [{
		region : 'north',
		xtype : 'form',
		reference : 'projectAccruedForm',
		modelName : 'CapsPay.model.project.ProjectAccrued',
		margin : '5 5 5 5',
		layout : 'hbox',
		items : [{
			xtype : 'datefield',
			cls : 'tbLblCls',
			labelSeparator : '',
			margin : '0 0 0 3',
			reference : 'startOfWeekFrom',
			fieldLabel : 'From Date',
			name : 'fromDate',
			width : '20%',
			labelWidth : 70,
			maxWidth : 180
		}, {
			xtype : 'datefield',
			cls : 'tbLblCls',
			margin : '0 0 0 10',
			labelSeparator : '',
			reference : 'startOfWeekTo',
			fieldLabel : 'To Date',
			name : 'toDate',
			labelWidth : 55,
			width : '20%',
			maxWidth : 160
		}, {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Fringe Type',
			cls : 'tbLblCls',
			labelWidth : 80,
			margin : '0 0 0 10',
			emptyText : 'Select Fringe Type...',
			reference : 'fringeTypeCmb',
			valueField : 'fringeTypeId',
			displayField : 'fringeTypes',
			queryMode : 'local',
			width : '30%',
			maxWidth : 380,
			labelSeparator : '',
			listConfig : {
				minWidth : 310
			},
			bind : {
				store : '{fringeTypeList}'
			},
			name : 'fringeTypeId',
			listeners : {
				select : 'onFringeTypeSelect'
			}
		}, {
			xtype : 'checkbox',
			cls : 'tbLblCls',
			margin : '0 0 0 10',
			labelWidth : 90,
			labelSeparator : '',
			reference : 'cbIsShowPending',
			fieldLabel : 'Show Pending',
			width : '20%',
			maxWidth : 120,
			inputValue : 1,
			uncheckedValue : 0,
			listeners : {
				change : 'onShowPendingChecked'
			}
		}, {
			xtype : 'button',
			margin : '0 0 0 10',
			text : 'Search',
			// margin : '25 0 0 10',
			reference : 'btnSearchProjectAccrued',
			// hidden : true,
			listeners : {
				click : 'onProjectAccruedBtnClick'
			}
		}]
	}, {
		xtype : 'customgrid',
		titleText : 'Unpaid Accrued Fringes for Project',
		region : 'center',
		reference : 'projectAccruedGrid',
		enablePaging : {
			storeName : '{projectAccruedList}',
			buttons : [{
				xtype : 'button',
				text : 'Report',
				iconCls : '',
				handler : 'onReportBtnClick'
			}, {
				xtype : 'tbseparator'
			}, {
				xtype : 'button',
				text : 'Payout',
				iconCls : '',
				reference : 'tbPayoutBtn',
				handler : 'onPayoutBtnClick'
			}, {
				xtype : 'tbseparator'
			}, {
				xtype : 'button',
				text : 'Refresh List',
				iconCls : '',
				handler : 'onRefreshBtnClick'
			}]
		},
		columns : [{
			xtype : 'rownumberer',
			minWidth : 40
		}, {
			text : 'ProjectId',
			dataIndex : 'projectId',
			minWidth : 100,
			hidden : true
		}, {
			text : 'Pay Type Code',
			dataIndex : 'payTypeCode',
			minWidth : 100,
			hidden : true
		}, {
			text : 'Update Count',
			dataIndex : 'updateCount',
			minWidth : 100,
			hidden : true
		}, {
			text : 'Name',
			dataIndex : 'employeeName',
			minWidth : 350
		}, {
			text : 'SSN',
			dataIndex : 'ssn',
			minWidth : 100
		}, {
			text : 'Fringe Type',
			dataIndex : 'fringeType',
			minWidth : 130
		}, {
			text : 'Batch',
			dataIndex : 'batchNumber',
			minWidth : 500
		}, {
			text : 'From',
			dataIndex : 'fromDate',
			minWidth : 100
		}, {
			text : 'To',
			dataIndex : 'toDate',
			minWidth : 100
		}, {
			text : 'Amount',
			dataIndex : 'amount',
			renderer : Ext.util.Format.numberRenderer('0.00'),
			minWidth : 100
		}, {
			text : 'HNW',
			dataIndex : 'paidHnw',
			renderer : Ext.util.Format.numberRenderer('0.000000'),
			minWidth : 100
		}, {
			text : 'Payout Balance',
			dataIndex : 'payoutBalance',
			renderer : Ext.util.Format.numberRenderer('0.00'),
			minWidth : 110
		}],
		bind : {
			store : '{projectAccruedList}'
		},
		split : true
	}],
	listeners : {
		afterrender : 'populateDefaultValuesAfterViewRender'
	}
});