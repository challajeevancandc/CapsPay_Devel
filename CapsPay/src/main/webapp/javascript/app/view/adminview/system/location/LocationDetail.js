/**
 * Admin's system - location detail view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.location.LocationDetail', {
	extend : 'Ext.container.Container',
	xtype : 'system-locationdetail',
	title : 'Locations',
	requires : [ 'Ext.container.Container',
			'CapsPay.view.adminview.system.location.LocationDetailModel',
			'CapsPay.view.adminview.system.location.LocationDetailController',
			'CapsPay.view.adminview.system.location.LocationForm' ],
	controller : 'system-location-viewctrl',
	viewModel : {
		type : 'system-location-viewmodel'
	},
	// added property to get the grid object and form dynamically
	gridReference : 'locationGrid',
	formReference : 'locationForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		xtype : 'customgrid',
		//this model  name property is used to add  column level filter based upon model data type
		modelName : 'CapsPay.model.system.Location',
		region : 'center',
		reference : 'locationGrid',
		columns : [ {
			xtype : 'rownumberer',
			minWidth : 40
		}, {
			text : 'idlocation',
			dataIndex : 'id',
			minWidth : 100,
			flex : 1,
			hidden : true
		}, {
			text : 'Update Count',
			dataIndex : 'updateCount',
			minWidth : 100,
			flex : 1,
			hidden : true
		}, {
			text : 'Loc Code',
			dataIndex : 'locCode',
			minWidth : 200,
			flex : 1
		}, {
			text : 'Loc Name',
			dataIndex : 'locName',
			minWidth : 400,
			flex : 1
		}, {
			text : 'Loc State',
			dataIndex : 'locState',
			minWidth : 100,
			flex : 1
		}, {
			text : 'Loc Local Tax Code',
			dataIndex : 'locLocalTaxCode',
			minWidth : 180,
			flex : 1
		}, {
			text : 'Address1',
			dataIndex : 'address1',
			hidden : true,
			minWidth : 200,
			flex : 1
		}, {
			text : 'City',
			dataIndex : 'city',
			hidden : true,
			minWidth : 100,
			flex : 1
		}, {
			text : 'State',
			dataIndex : 'state',
			hidden : true,
			minWidth : 100,
			flex : 1
		}, {
			text : 'Zip',
			dataIndex : 'zip',
			hidden : true,
			minWidth : 100,
			flex : 1
		}, {
			text : 'Country',
			dataIndex : 'country',
			hidden : true,
			minWidth : 100,
			flex : 1
		}, {
			text : 'Geocode',
			dataIndex : 'geocode',
			hidden : true,
			minWidth : 100,
			flex : 1
		}, {
			text : 'Municipality Code',
			dataIndex : 'municipalityCode',
			hidden : true,
			minWidth : 150,
			flex : 1
		}, {
			text : 'School District Code',
			dataIndex : 'schoolDistrictCode',
			hidden : true,
			minWidth : 150,
			flex : 1
		}, {
			text : 'Transit District Code',
			dataIndex : 'transitDistrictCode',
			hidden : true,
			minWidth : 150,
			flex : 1
		}, {
			text : 'IsHideOnExternal',
			dataIndex : 'isHideOnExternal',
			hidden : true,
			minWidth : 150,
			flex : 1
		}, {
			text : 'Update User',
			dataIndex : 'updateUser',
			hidden : true,
			minWidth : 100,
			flex : 1
		}, {
			text : 'Update DateTime',
			dataIndex : 'updateDatetime',
			flex : 1,
			hidden : true,
			minWidth : 150
		}

		],
		bind : {
			store : '{systemLocations}'
		},
		flex : 1,
		split : true
	}, {
		xtype : 'system-locationform',
		url : 'locationController/saveOrUpdateLocation',
		region : 'south',
		flex : 1.7,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		reference : 'locationForm'
	}

	]
});