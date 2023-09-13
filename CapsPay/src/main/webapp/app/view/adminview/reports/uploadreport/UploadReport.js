/**
 * Reports - Upload Report view .
 * 
 * @author Khusab
 */

Ext.define('CapsPay.view.adminview.reports.uploadreport.UploadReport', {
	// extend : 'Ext.container.Container',
	extend: 'Ext.form.Panel',
	xtype: 'reports-uploadreport',
	title: 'Upload Report',
	requires: ['Ext.container.Container', 'CapsPay.view.adminview.reports.uploadreport.UploadReportModel', 'CapsPay.view.adminview.reports.uploadreport.UploadReportController', 'CapsPay.view.adminview.reports.uploadreport.UploadReportForm'],
	controller: 'reports-uploadreport-viewctrl',
	viewModel: {
		type: 'reports-uploadreport-viewmodel'
	},
	// added property to get the grid object and form
	// dynamically
	gridReference: 'uploadReportGrid',
	formReference: 'uploadReportForm',
	// End

	layout: {
		type: 'border',
		align: 'stretch',
		pack: 'start'
	},
	items: [{
		xtype: 'customgrid',
		// this model name property is used to add column level filter based upon model data type
		modelName: 'CapsPay.model.reports.UploadReport',
		region: 'center',
		reference: 'uploadReportGrid',
		itemId : 'uploadReportGrid',
		columns: [{
			xtype: 'rownumberer'
		},{
			text : 'Upload Report Id',
			minWidth : 120,
			hidden : true,
			dataIndex : 'uploadReportsId'
		}, {
			text: 'Report Id',
			minWidth: 120,
			hidden: true,
			dataIndex: 'reportId'
		}, {
			text: 'Report Name',
			minWidth: 200,
			flex: 1,
			dataIndex: 'reportName'
		}, {
			text: 'Is Upload to Fms',
			minWidth: 300,
			flex: 1,
			dataIndex: 'isUploadToFMS'
		}, {
			text: 'Created By',
			minWidth: 100,
			hidden: true,
			dataIndex: 'createdBy'
		},{
			text: 'Updated By',
			minWidth: 100,
			hidden: true,
			dataIndex: 'userId'
		}, {
			text: 'Update DateTime',
			minWidth: 150,
			hidden: true,
			dataIndex: 'updateDatetime',
			flex: 1
		}

		],
		region: 'center',
		bind: {
			store: '{reportListUploadToFmsOrNot}'
		},
		flex: 1,
		split: true
	}, {
		xtype: 'reports-uploadreportform',
		url: 'uploadReportController/saveOrUpateUploadReport',
		region: 'south',
		maxHeight: 250,
		flex: 1,
		split: true,
		collapsible: true,
		hideCollapseTool: true,
		header: false,
		permissionType: 'RpUploadReport',
		reference: 'uploadReportForm'
	}

	]

});