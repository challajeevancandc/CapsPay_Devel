/**
 * Main's reports - ReportManager view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.reports.reportmanager.ReportManager', {
	extend : 'Ext.container.Container',
	xtype : 'reports-reportmanager',
	title : 'Report Manager',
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
			selectOnFocus : true,
			fieldLabel : 'Report interval',
			labelWidth : 100,
			labelAlign : 'top',
			cls : 'tbLblCls',
			maxWidth : 120,
			emptyText : 'Select Report Interval...',
			reference : 'gridReportIntervalCmb',
			valueField : 'interval',
			displayField : 'intervalDescription',
			/*value : 'DAY_5',*/
			queryMode : 'local',
			forceSelection : true,
			labelSeparator : '',
			bind : {
				store : '{reportIntervalComboList}'
			},
			name : 'reportInterval',
			listeners : {
				specialkey : 'onFieldValueEnter'
			}
		}, {
			xtype : 'fieldcontainer',
			fieldLabel : 'Search options',
			cls : 'tbLblCls',
			labelSeparator : '',
			labelWidth : 100,
			labelAlign : 'top',
			layout : 'hbox',
			items : [ {
				xtype : 'combo',
				selectOnFocus : true,
				maxWidth : 120,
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
				name : 'option',
				listeners : {
					specialkey : 'onFieldValueEnter'
				}
			}, {
				xtype : 'textfield',
				maxWidth : 100,
				 padding:'0 0 0 5',
				 reference : 'searchrfeild',
				name : 'searchid',
				listeners : {
					specialkey : 'onFieldValueEnter'
				}
			} ]
		}, {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Report types',
			labelSeparator : '',
			cls : 'tbLblCls',
			labelWidth : 90,
			labelAlign : 'top',
			maxWidth : 120,
			reference : 'gridReportTypesCmb',
			valueField : 'reportTypes',
			displayField : 'reportTypesDescription',
			value : 'All',
			queryMode : 'local',
			forceSelection : true,
			bind : {
				store : '{reportTypesComboList}'
			},
			name : 'reportTypes',
			listeners : {
				specialkey : 'onFieldValueEnter'
			}
		}, {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Program types',
			cls : 'tbLblCls',
			labelSeparator : '',
			labelWidth : 100,
			labelAlign : 'top',
			maxWidth : 100,
			reference : 'gridProgramTypesCmb',
			valueField : 'programTypes',
			displayField : 'programTypesDescription',
			value : ' ',
			queryMode : 'local',
			forceSelection : true,
			bind : {
				store : '{programTypesComboList}'
			},
			name : 'isCrystal',
			listeners : {
				specialkey : 'onFieldValueEnter'
			}
		},
		{
			xtype : 'fieldcontainer',
			layout : 'vbox',
			fieldLabel : 'dummy',
			labelAlign : 'top',
			labelStyle : 'visibility:hidden;',
			items : [ {
				xtype : 'button',
				text : 'Refresh List',
				iconCls : 'refresh-icon',
				margin : '0 0 0 10',
				reference : 'searchReportManagerbtn',
				listeners : {
					click : 'onRefreshBtnClick'
				}
			} ]
		} ],

		columns : [ {
			xtype : 'rownumberer',
			minWidth : 40
		}, {
			text : 'reportManagerId',
			dataIndex : 'reportManagerId',
			minWidth : 100,
			hidden : true
		},{
			text : 'ReportAuditId',
			dataIndex : 'reportAuditId',
			hidden : true,
			minWidth : 100
		}, {
			text : 'Report Name',
			dataIndex : 'reportNameId',
			minWidth : 200,
			flex : 1
		}, {
			text : 'Type',
			dataIndex : 'fileType',
			minWidth : 100
		}, {
			text : 'Date',
			dataIndex : 'createDatetime',
			minWidth : 200
		}, {
			text : 'File Name',
			dataIndex : 'fileName',
			minWidth : 100
		}, {
			text : 'Report Type',
			dataIndex : 'reportSubmitType',
			minWidth : 100
		}, {
			text : 'Program',
			dataIndex : 'program',
			minWidth : 100
		}, {
			text : 'Parameters',
			dataIndex : 'params',
			/*renderer: function(value,metaTd){
				return "<span onmouseover='javascript:showParams(this);' onmouseout='javascript:hideParams(this)'>"+value+"</span>";
			},*/
			minWidth : 100
		}, {
			text : '',
			dataIndex : '',
			renderer: function(value,metaTd){
				return "<img id='trash' alt = 'Delete' src='resources/images/trash.jpg' width=16 height=16 />";
			},
			width : 40
		}],
		bind : {
			store : '{reportManagerList}'
		},
		listeners : {
			itemdblclick : 'reportDetails'
		},
		flex : 1,
		split : true
	}
	],
	listeners : {
		afterrender : 'populateDefaultValuesRender'
	}
});