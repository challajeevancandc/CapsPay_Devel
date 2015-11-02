/**
 * SignatoryMaintenance detail view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.setup.signatorymaintenance.SignatoryMaintenance',
{
	extend : 'Ext.container.Container',
	xtype : 'setup-signatorymaintenance',
	title : 'Signatory Maintenance',
	requires : [
			'Ext.container.Container',
			'CapsPay.view.adminview.setup.signatorymaintenance.SignatoryMaintenanceModel',
			'CapsPay.view.adminview.setup.signatorymaintenance.SignatoryMaintenanceController',
			'CapsPay.view.adminview.setup.signatorymaintenance.SignatoryMaintenanceForm'],
	controller : 'setup-signatorymaintenance-viewctrl',
	viewModel : {
		type : 'setup-signatorymaintenance-viewmodel'
	},
	// added property to get the grid object and form xtype
	// dynamically
	gridReference : 'signatoryMaintenanceGrid',
	formReference : 'signatoryMaintenanceForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		xtype : 'customgrid',
		// this model name property is used to add column level filter based
		// upon model data type
		modelName : 'CapsPay.model.setup.SignatoryMaintenance',
		//	titleText : 'Signatory Maintenance',
		// gridSearchEnabled : false,
		reference:'signatoryMaintenanceGrid',
		columns : [ {
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'SignatoryId',
			dataIndex : 'signatoryId',
			hidden : true
		}, {
			text : 'EorId',
			dataIndex : 'eorId',
			hidden : true
		}, {
			text : 'Signatory Number',
			dataIndex : 'signatoryNumber',
			width : 130
		}, {
			text : 'Signatory Name',
			dataIndex : 'signatoryName',
			width : 120
		}, {
			text : 'Address 1',
			dataIndex : 'address1',
			width : 200
		}, {
			text : 'Address 2',
			dataIndex : 'address2',
			width : 200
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
			dataIndex : 'country'
		}, {
			text : 'Phone1',
			dataIndex : 'phone1'
		}, {
			text : 'Phone2',
			dataIndex : 'phone2'
		}, {
			text : 'Fax',
			dataIndex : 'fax'
		}, {
			text : 'Email',
			dataIndex : 'email'
		}, {
			text : 'UpdateCount',
			dataIndex : 'updateCount',
			hidden : true
		} ],
		region : 'center',
		bind : {
			store : '{setupSignatoryMaintenanceList}'
		},
		flex : 1,
		split : true
	}, {
		xtype : 'setup-signatorymaintenanceform',
		url : 'signatoryMaintenanceController/saveOrUpdateSignatoryMaintenance',
		region : 'south',
		flex : 2,
		maxHeight : 320,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		permissionType : 'AaSignatory',
		reference : 'signatoryMaintenanceForm'
	}
	]
});