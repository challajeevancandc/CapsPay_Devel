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
	items : [ {
		xtype : 'customgrid',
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
		tbar : [ {
			xtype : 'datefield',
			fieldLabel : 'From Date',
			width : '20%',
			labelWidth : 70,
			maxwidth : 200,
		}, {
			xtype : 'datefield',
			fieldLabel : 'To Date',
			labelWidth : 55,
			width : '20%',
			maxwidth : 150,
		}, {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Fringe Type',
			labelWidth : 80,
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
			fieldLabel : 'Show Pending',
			inputValue : 1,
			uncheckedValue : 0
		}, {
			xtype : 'button',
			text : 'Search',
			// margin : '25 0 0 10',
			reference : 'searchProjectAccruedbtn',
			// hidden : true,
			listeners : {
				click : 'onProjectAccruedBtnClick'
			}
		}, '-' ],
		
		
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
		flex : 1,
		split : true
	},
	// {
	// xtype : 'project-projectaccruedform',
	// url : '',
	// region : 'south',
	// flex : 1,
	// split : true,
	// collapsible : true,
	// hideCollapseTool : true,
	// header : false,
	// reference : 'projectAccruedForm'
	// }
	]
});