/**
 * Reports - Report Group Detail view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.reports.reportgroupdetail.ReportGroupDetail',
{
	//extend : 'Ext.container.Container',
	extend : 'Ext.form.Panel',
	xtype : 'reports-reportgroupdetail',
	title : 'Report Group',
	requires : [
			'Ext.container.Container',
			'CapsPay.view.adminview.reports.reportgroupdetail.ReportGroupDetailModel',
			'CapsPay.view.adminview.reports.reportgroupdetail.ReportGroupDetailController',
			'CapsPay.view.adminview.reports.reportgroupdetail.ReportGroupDetailForm' ],
	controller : 'reports-reportgroupdetail-viewctrl',
	viewModel : {
		type : 'reports-reportgroupdetail-viewmodel'
	},
	// added property to get the grid object and form
	// dynamically
	gridReference : 'reportGroupDetailGrid',
	formReference : 'reportGroupDetailForm',
	// End

	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		xtype : 'customgrid',
		//this model  name property is used to add  column level filter based upon model data type
		modelName : 'CapsPay.model.reports.ReportGroupDetail',
		region : 'center',
		reference : 'reportGroupDetailGrid',
		tbar : [ {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Report Group',
			cls : 'tbLblCls',
			valueField : 'reportGroupId',
			forceSelection : true,
			displayField : 'reportGroupCode',
			emptyText : 'Select report group...',
			reference : 'gridReportGroupCmb',
			queryMode : 'local',
			labelSeparator : '',
			width : '60%',
			labelWidth : 80,
			maxWidth : 300,
			bind : {
				store : '{reportGroupComboWithDetailList}'
			},
			listeners : {
				select : 'onReportGroupSelect'
			},
			name : 'reportGroupId'

		} ],
		columns : [ {
			xtype : 'rownumberer'
		}, {
			text : 'Report Group Detail Id',
			minWidth : 120,
			hidden : true,
			dataIndex : 'reportGroupDetailId'
		}, {
			text : 'Report Group Id',
			minWidth : 120,
			hidden : true,
			dataIndex : 'reportGroupId'
		}, {
			text : 'Report Id',
			minWidth : 120,
			hidden : true,
			dataIndex : 'reportId'
		}, {
			text : 'Report Name',
			minWidth : 200,
			flex : 1,
			dataIndex : 'reportName'
		}, {
			text : 'Report Code',
			minWidth : 300,
			flex : 1,
			dataIndex : 'reportCode'
		}, {
			text : 'Is Break On Cost Code',
			minWidth : 200,
			hidden : true,
			dataIndex : 'isBreakOnCostCode'
		}, {
			text : 'Report Order',
			minWidth : 100,
			dataIndex : 'reportOrder'
		}, {
			text : 'Batch Copies',
			minWidth : 100,
			dataIndex : 'batchCopies'
		}, {
			text : 'Edit Copies',
			minWidth : 100,
			dataIndex : 'editCopies'
		}, {
			text : 'Invoice Copies',
			minWidth : 120,
			dataIndex : 'invoiceCopies'
		}, {
			text : 'Update Count',
			minWidth : 100,
			hidden : true,
			dataIndex : 'updateCount'
		}, {
			text : 'Update User',
			minWidth : 100,
			hidden : true,
			dataIndex : 'userId'
		}, {
			text : 'Update DateTime',
			minWidth : 150,
			hidden : true,
			dataIndex : 'updateDatetime',
			flex : 1
		}

		],
		region : 'center',
		bind : {
			store : '{reportListBasedUponReportGroup}'
		},
		flex : 1,
		split : true
	}, {
		xtype : 'reports-reportgroupdetailform',
		url : 'reportGroupDetailController/saveOrUpateReportGroupDetail',
		region : 'south',
		maxHeight : 250,
		flex : 1,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		permissionType : 'RpReportGroupDetail',
		reference : 'reportGroupDetailForm'
	}

	]

});