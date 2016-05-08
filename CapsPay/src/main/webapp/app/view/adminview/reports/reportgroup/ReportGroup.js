/**
 * Reports - Report Group  view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.reports.reportgroup.ReportGroup', {
	extend : 'Ext.container.Container',
	xtype : 'reports-reportgroup',
	title : 'Report Group',
	requires : [ 'Ext.container.Container',
			'CapsPay.view.adminview.reports.reportgroup.ReportGroupModel',
			'CapsPay.view.adminview.reports.reportgroup.ReportGroupController',
			'CapsPay.view.adminview.reports.reportgroup.ReportGroupForm' ],
	controller : 'reports-reportgroup-viewctrl',
	viewModel : {
		type : 'reports-reportgroup-viewmodel'
	},
	// added property to get the grid object and form dynamically
	gridReference : 'reportGroupGrid',
	formReference : 'reportGroupForm',
	// End

	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		xtype : 'customgrid',
		enableGridFilter : true,
		//this model  name property is used to add  column level filter based upon model data type
		modelName : 'CapsPay.model.reports.ReportGroup',
		region : 'center',
		reference : 'reportGroupGrid',
		columns : [ {
			xtype : 'rownumberer'
		}, {
			text : 'Report Group Id',
			minWidth : 100,
			hidden : true,
			dataIndex : 'reportGroupId'
		}, {
			text : 'Report Group Code',
			minWidth : 200,
			dataIndex : 'reportGroupCode',
			filterField:true
		}, {
			text : 'Description',
			minWidth : 300,
			flex : 1,
			dataIndex : 'description',
			filterField:true
		}, {
			text : 'Edit Copies',
			minWidth : 100,
			dataIndex : 'editCopies',
			filterField:{
				xtype:'combobox',
				store : [
					['=0', '0'],
					['=1', '1']
				]
			}
		}, {
			text : 'Invoice Copies',
			minWidth : 120,
			dataIndex : 'invoiceCopies',
			filterField:{
				xtype:'combobox',
				store : [
					['=0', '0'],
					['=1', '1']
				]
			}
		}, {
			text : 'Break On CPJN',
			minWidth : 150,
			dataIndex : 'isBreakOnCpjn',
			filterField:{
				xtype:'combobox',
				store : [
					['=0', '0'],
					['=1', '1']
				]
			}
		}, {
			text : 'Update Count',
			minWidth : 100,
			hidden : true,
			dataIndex : 'updateCount'
		}, {
			text : 'Update User',
			minWidth : 100,
			hidden : true,
			dataIndex : 'updateUser'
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
			store : '{reportGroupList}'
		},
		flex : 1,
		split : true
	}, {
		xtype : 'reports-reportgroupform',
		url : 'reportGroupController/saveOrUpdateReportGroup',
		region : 'south',
		maxHeight : 250,
		flex : 1,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		isCopyBtn : true,
		header : false,
		permissionType : 'RpReportGroup',
		reference : 'reportGroupForm'
	}

	]

});