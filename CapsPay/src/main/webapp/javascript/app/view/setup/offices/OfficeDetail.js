/**
 * Office detail view
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.offices.OfficeDetail', {
	extend : 'Ext.container.Container',
	xtype : 'setup-officedetail',
	title : 'Offices',
	requires : [ 'Ext.container.Container',
			'CapsPay.view.setup.offices.OfficeDetailModel',
			'CapsPay.view.setup.offices.OfficeDetailController',
			'CapsPay.view.setup.offices.OfficeForm',
			'CapsPay.view.setup.offices.OfficeGrid' ],
	controller : 'setupofficeviewctrl',
	viewModel : {
		type : 'setupofficeviewmodel'
	},
	//added property to get the grid object and form xtype dynamically
	gridObjXtype : 'customgrid',
	formObjXtype : 'officeform',
	//End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		xtype : 'customgrid',
		titleText : 'Offices',
		//gridSearchEnabled : false,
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
		split : true,
		listeners : {
			itemclick : 'onOfficeSelect'
		}
	}, {
		xtype : 'officeform',
		url : 'officeController/saveOrUpdateOffice',//CapsPay.util.Helper.getServicePath()+'Employees.json',
		region : 'south',
		flex : 1,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		reference : 'officeform'
	}

	]
});