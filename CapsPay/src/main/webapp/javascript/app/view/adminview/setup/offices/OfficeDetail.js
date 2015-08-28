/**
 * Office detail view
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.offices.OfficeDetail', {
	extend : 'Ext.container.Container',
	xtype : 'setup-officedetail',
	title : 'Offices',
	requires : [ 'Ext.container.Container',
			'CapsPay.view.adminview.setup.offices.OfficeDetailModel',
			'CapsPay.view.adminview.setup.offices.OfficeDetailController',
			'CapsPay.view.adminview.setup.offices.OfficeForm'],
	controller : 'setup-office-viewctrl',
	viewModel : {
		type : 'setup-office-viewmodel'
	},
	//added property to get the grid object and form xtype dynamically
	gridReference : 'officeGrid',
	formReference : 'officeForm',
	//End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		xtype : 'customgrid',
		// this model name property is used to add column level filter based
		// upon model data type
		modelName : 'CapsPay.model.setup.Office',
		titleText : 'Offices',
		reference : 'officeGrid',
		columns : [ {
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'IdOffice',
			dataIndex : 'id',
			hidden : true
		}, {
			text : 'UpdateCount',
			dataIndex : 'updateCount',
			hidden : true
		}, {
			text : 'Abrev',
			dataIndex : 'officeAbrev'
		}, {
			text : 'Name',
			dataIndex : 'officeName',
			flex : 1
		}, {
			text : 'Line 1',
			dataIndex : 'line1',
			hidden : true
		}, {
			text : 'Line 2',
			dataIndex : 'line2',
			flex : 1
		}, {
			text : 'Check Memo',
			dataIndex : 'checkMemo',
			hidden : true
		}, {
			text : 'Virtual',
			dataIndex : 'virtualOffice'
		}, {
			text : 'City',
			dataIndex : 'city'
		}, {
			text : 'State',
			dataIndex : 'state'
		}, {
			text : 'Zip',
			dataIndex : 'zip'
		}, {
			text : 'Country',
			dataIndex : 'country',
			hidden : true
		}

		],
		region : 'center',
		bind : {
			store : '{setupOffices}'
		},
		flex : 1,
		split : true
	}, {
		xtype : 'setup-officeform',
		url : 'officeController/saveOrUpdateOffice',
		region : 'south',
		flex : 2,
		maxHeight : 380,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		reference : 'officeForm'
	}

	]
});