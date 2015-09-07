/**
 * Main's project - Project Accrued view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.projectaccrued.ProjectAccrued', {
	extend : 'Ext.container.Container',
	xtype : 'project-projectaccrued',
	title : 'Project Accrued',
	requires : [ 'Ext.container.Container',
			'CapsPay.view.mainview.project.projectaccrued.ProjectAccruedModel',
			'CapsPay.view.mainview.project.projectaccrued.ProjectAccruedController' ],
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
		xtype : 'container',
		margin : '5 5 5 5',
		layout : 'hbox',
		
		items : [{
			xtype : 'datefield',
			cls : 'tbLblCls',
			labelSeparator : '',
			fieldLabel : 'From Date',
			width : '20%',
			labelWidth : 70,
			maxWidth : 180,
		}, {
			xtype : 'datefield',
			cls : 'tbLblCls',
			margin : '0 0 0 10',
			labelSeparator : '',
			fieldLabel : 'To Date',
			labelWidth : 55,
			width : '20%',
			maxWidth : 160,
		}, {
			xtype : 'combo',
			cls : 'tbLblCls',
			margin : '0 0 0 10',
			labelSeparator : '',
			selectOnFocus : true,
			fieldLabel : 'Fringe Type',
			labelWidth : 80,
			width : '20%',
			maxWidth : 250,
			emptyText : 'Select Fringe Type...',
			reference : 'gridFringeTypeCmb',
			valueField : 'id',
			displayField : 'fringeTypes',
			queryMode : 'local',
			forceSelection : true,
			// listConfig : {
			// minWidth : 350
			// },
			// bind : {
			// store : '{fringeTypeList}'
			// },
			name : 'idfrFringeType'
		// listeners : {
		// select : 'onFringeTypeSelect'
		// }
		}, {
			xtype : 'checkbox',
			cls : 'tbLblCls',
			margin : '0 0 0 10',
			labelSeparator : '',
			fieldLabel : 'Show Pending',
			width : '20%',
			maxWidth : 120,
			inputValue : 1,
			uncheckedValue : 0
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
				xtype:'button',
				text:'Report',
				iconCls:'',
				handler:'onReportBtnClick'
			},
			{
				xtype:'tbseparator'
			},
			{
				xtype:'button',
				text:'Payout',
				iconCls:'',
				handler:'onPayoutBtnClick'
			}
			]
		},
				
		columns : [ {
			xtype : 'rownumberer',
			minWidth : 40
		}, {
			text : 'IdProject',
			dataIndex : 'idproject',
			minWidth : 100,
			// flex : 1,
			hidden : true
		}, {
			text : 'Pay Type Code',
			dataIndex : 'payTypeCode',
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
			text : 'Name',
			dataIndex : 'employeeName',
			minWidth : 200,
			flex : 1,
		}, {
			text : 'SSN',
			dataIndex : 'ssn',
			minWidth : 100,
		}, {
			text : 'Fringe Type',
			dataIndex : 'fringeType',
			minWidth : 100,
		}, {
			text : 'Batch',
			dataIndex : 'batchnumber',
			minWidth : 100,
		}, {
			text : 'From',
			dataIndex : 'fromDate',
			minWidth : 100,
		}, {
			text : 'To',
			dataIndex : 'toDate',
			minWidth : 100,
		}, {
			text : 'Amount',
			dataIndex : 'amount',
			minWidth : 100,
		}, {
			text : 'HNW',
			dataIndex : 'paidHnw',
			minWidth : 100,
		} ],
		bind : {
			store : '{projectAccruedList}'
		},
		//flex : 1,
		split : true
	}
	]
});