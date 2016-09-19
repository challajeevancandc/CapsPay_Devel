/**
 * Project - Report Group Detail view .
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.reportgroupdetail.ProjectReportGroupDetail', {
	extend : 'Ext.container.Container',
	xtype : 'project-reportgroupdetail',
	title : 'Report Group Detail',
	requires : ['Ext.container.Container', 'CapsPay.model.project.ProjectReportGroupDetail', 'CapsPay.view.mainview.project.reportgroupdetail.ProjectReportGroupDetailModel', 'CapsPay.view.mainview.project.reportgroupdetail.ProjectReportGroupDetailController',
			'CapsPay.view.mainview.project.reportgroupdetail.ProjectReportGroupDetailForm'],
	controller : 'project-reportgroupdetail-viewctrl',
	viewModel : {
		type : 'project-reportgroupdetail-viewmodel'
	},
	// added property to get the grid object and form
	// dynamically
	gridReference : 'projectReportGroupDetailGrid',
	formReference : 'projectReportGroupDetailForm',
	// End

	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [{
		xtype : 'customgrid',
		modelName : 'CapsPay.model.project.ProjectReportGroupDetail',
		region : 'center',
		reference : 'projectReportGroupDetailGrid',
		tbar : [{
			xtype : 'displayfield',
			fieldLabel : 'Report Group',
			reference : 'reportGroupDspField',
			name : 'reportGroupName'
		}],
		columns : [{
			xtype : 'rownumberer'
		}, {
			text : 'Report Group Detail Project Id',
			minWidth : 120,
			hidden : true,
			dataIndex : 'reportGroupDetailProjectId'
		}, {
			text : 'Update Count',
			minWidth : 100,
			hidden : true,
			dataIndex : 'updateCount'
		}, {
			text : 'report Id',
			minWidth : 120,
			hidden : true,
			dataIndex : 'reportId'
		}, {
			text : 'Report Name',
			minWidth : 200,
			flex : 1,
			dataIndex : 'reportName'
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
			minWidth : 100,
			dataIndex : 'invoiceCopies'
		}, {
			text : 'Break Cost Code',
			minWidth : 120,
			dataIndex : 'isBreakOnCostCode'
		}, {
			text : 'Report Order',
			minWidth : 100,
			dataIndex : 'reportOrder'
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
			store : '{reportGroupDetailProjectList}'
		},
		flex : 1,
		split : true
	}, {
		xtype : 'project-reportgroupdetailform',
		url : 'reportGroupDetailProjectController/saveOrUpateReportGroupDetail',
		region : 'south',
		flex : 1,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		permissionType : 'RpReportGroupDetailProject',
		reference : 'projectReportGroupDetailForm'
	}

	],
	listeners : {
		afterrender : 'onReportGroupDetailRender'
	}

});