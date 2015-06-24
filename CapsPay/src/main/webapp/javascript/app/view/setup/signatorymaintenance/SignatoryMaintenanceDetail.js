/**
 * SignatoryMaintenance detail view
 * @author svangara
 */

Ext.define('CapsPay.view.setup.signatorymaintenance.SignatoryMaintenanceDetail', {
	extend : 'Ext.container.Container',
	xtype : 'setup-signatorymaintenancedetail',
	title : 'Signatory Maintenance',
	requires : [ 'Ext.container.Container',
			'CapsPay.view.setup.signatorymaintenance.SignatoryMaintenanceDetailModel',
			'CapsPay.view.setup.signatorymaintenance.SignatoryMaintenanceDetailController',
			'CapsPay.view.setup.signatorymaintenance.SignatoryMaintenanceForm',
			'CapsPay.view.setup.signatorymaintenance.SignatoryMaintenanceGrid' ],
	controller : 'setupsignatorymaintenanceviewctrl',
	viewModel : {
		type : 'setupsignatorymaintenanceviewmodel'
	},
	//added property to get the grid object and form xtype dynamically
	gridObjXtype : 'customgrid',
	formObjXtype : 'signatorymaintenanceform',
	//End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		xtype : 'customgrid',
		titleText : 'Signatory Maintenance',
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
			store : '{setupSignatoryMaintenance}'
		},
		flex : 1,
		split : true,
		listeners : {
			itemclick : 'onSignatoryMaintenanceSelect'
		}
	}, {
		xtype : 'signatorymaintenanceform',
		url : '',
		region : 'south',
		flex : 1,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		reference : 'signatorymaintenanceform'
	}

	]
});