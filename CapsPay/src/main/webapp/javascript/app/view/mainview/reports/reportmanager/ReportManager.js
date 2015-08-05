/**
 * Main's reports - ReportManager view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.reports.reportmanager.ReportManager', {
	extend : 'Ext.container.Container',
	xtype : 'reports-reportmanager',
	title : 'Project Accrued',
	requires : [ 'Ext.container.Container',
			'CapsPay.view.mainview.reports.reportmanager.ReportManagerModel',
			'CapsPay.view.mainview.reports.reportmanager.ReportManagerController' ],
	controller : 'reports-reportmanager-viewctrl',
	viewModel : {
		type : 'reports-reportmanager-viewmodel'
	},
	// added property to get the grid object and form dynamically
	gridReference : 'reportManagerGrid',
	formReference : 'reportManagerForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		xtype : 'customgrid',
		region : 'center',
		reference : 'reportManagerGrid',
		tbar : [ {
			xtype : 'combo',
			fieldLabel : 'Report interval',
			labelWidth : 100,
			labelAlign : 'top',
			maxWidth : 250,
			emptyText : 'Select Report Interval...',
			reference : 'gridReportIntervalCmb',
			valueField : 'interval',
			displayField : 'intervalDescription',
			value : 'DAY_5',
			queryMode : 'local',
			forceSelection : true,
//			listConfig : {
//				minWidth : 200
//			},
			bind : {
				store : '{reportIntervalComboList}'
			},
			name : 'reportInterval'
		// listeners : {
		// select : 'onFringeTypeSelect'
		// }
		}, {
			xtype : 'fieldcontainer',
			fieldLabel : 'Search options',
			labelWidth : 100,
			labelAlign : 'top',
			layout : 'hbox',
			defaults : {
			// padding : '0 0 0 10'
			},
			items : [ {
				xtype : 'combo',
				maxWidth : 100,
//				emptyText : 'Select Report Interval...',
				reference : 'gridSearchOptionCmb',
				valueField : 'option',
				displayField : 'optionDescription',
				queryMode : 'local',
				forceSelection : true,
//				listConfig : {
//					minWidth : 200
//				},
				bind : {
					store : '{reportSearchComboList}'
				},
				name : ''
			}, {
				xtype : 'textfield',
				maxWidth : 100,
				// anchor : '15%',
				 padding:'0 0 0 5',
				name : ''
			} ]
		}, {
			xtype : 'button',
			text : 'Refresh List',
			margin : '10 10 0 10',
			reference : 'searchReportManagerbtn',
			// hidden : true,
			listeners : {
				click : 'onRefreshBtnClick'
			}
		}, {
			xtype : 'combo',
			fieldLabel : 'Report types',
			labelWidth : 90,
			labelAlign : 'top',
			maxWidth : 200,
			// emptyText : 'Select Report Interval...',
			reference : 'gridReportTypesCmb',
			valueField : 'reportTypes',
			displayField : 'reportTypesDescription',
			value : 'All',
			queryMode : 'local',
			forceSelection : true,
//			listConfig : {
//				minWidth : 200
//			},
			bind : {
				store : '{reportTypesComboList}'
			},
			name : 'reportTypes'
		// listeners : {
		// select : 'onFringeTypeSelect'
		// }
		}, {
			xtype : 'combo',
			fieldLabel : 'Program types',
			labelWidth : 100,
			labelAlign : 'top',
			maxWidth : 200,
			// emptyText : 'Select Report Interval...',
			reference : 'gridProgramTypesCmb',
			valueField : 'programTypes',
			displayField : 'programTypesDescription',
			value : ' ',
			queryMode : 'local',
			forceSelection : true,
//			listConfig : {
//				minWidth : 200
//			},
			bind : {
				store : '{programTypesComboList}'
			},
			name : 'programTypes'
		// listeners : {
		// select : 'onFringeTypeSelect'
		// }
		}, '-' ],

		columns : [ {
			xtype : 'rownumberer',
			minWidth : 40
		}, {
			text : 'IdReportAudit',
			dataIndex : 'id',
			minWidth : 100,
			// flex : 1,
			hidden : true
		}, {
			text : 'Report Name',
			dataIndex : 'idReportName',
			minWidth : 200,
			flex : 1,
		}, {
			text : 'Type',
			dataIndex : 'fileExt',
			minWidth : 100,
		}, {
			text : 'Date',
			dataIndex : 'createDatetime',
			minWidth : 100,
		}, {
			text : 'File Name',
			dataIndex : 'fileName',
			minWidth : 100,
		}, {
			text : 'Report Type',
			dataIndex : 'reportSubmitType',
			minWidth : 100,
		}, {
			text : 'Program',
			dataIndex : 'isCrystal',
			minWidth : 100,
		}, {
			text : 'Parameters',
			dataIndex : 'params',
			renderer: function(value,metaTd){
				return "<span onmouseover='javascript:showParams(this);' onmouseout='javascript:hideParams(this)'>"+value+"</span>";
			},
			minWidth : 100,
		}, {
			text : '',
			dataIndex : 'isError',
			minWidth : 100,
		}, {
			text : '',
			dataIndex : '',
			renderer: function(value,metaTd){
				return "<img id='trash' src='images/trash.jpg' width=16 height=16 />";
			},
			minWidth : 100,
		}, ],
		bind : {
			store : '{reportManagerList}'
		},
		flex : 1,
		split : true
	},
	// {
	// xtype : 'reports-reportmanagerform',
	// url : '',
	// region : 'south',
	// flex : 1,
	// split : true,
	// collapsible : true,
	// hideCollapseTool : true,
	// header : false,
	// reference : 'reportManagerForm'
	// }
	]
});