/**
 * Main's project - Project Locations view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.projectlocations.ProjectLocations', {
	extend : 'Ext.container.Container',
	xtype : 'project-projectlocations',
	title : 'Project Locations',
	requires : ['Ext.container.Container', 'CapsPay.view.mainview.project.projectlocations.ProjectLocationsModel', 'CapsPay.view.mainview.project.projectlocations.ProjectLocationsController', 'CapsPay.view.mainview.project.projectlocations.ProjectLocationsForm'],
	controller : 'project-projectlocations-viewctrl',
	viewModel : {
		type : 'project-projectlocations-viewmodel'
	},
	// added property to get the grid object and form dynamically
	gridReference : 'projectLocationsGrid',
	formReference : 'projectLocationsForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [{
		xtype : 'customgrid',
		enableGridFilter : true,
		modelName : 'CapsPay.model.project.ProjectLocations',
		/* titleText : 'ProjectLocations', */
		reference : 'projectLocationsGrid',
		region : 'center',
		columns : [{
			xtype : 'rownumberer',
			minWidth : 40
		}, {
			text : 'ProjectLocationId',
			dataIndex : 'projectLocationId',
			minWidth : 100,
			// flex : 1,
			hidden : true
		}, {
			text : 'LocationId',
			dataIndex : 'locationId',
			minWidth : 100,
			// flex : 1,
			hidden : true
		}, {
			text : 'Update Count',
			dataIndex : 'updateCount',
			minWidth : 100,
			flex : 1,
			hidden : true
		}, {
			text : 'Loc Code',
			dataIndex : 'locationCode',
			minWidth : 200,
			flex : 1,
			filterField : true
		}, {
			text : 'Loc Name',
			dataIndex : 'locationName',
			minWidth : 400,
			flex : 1,
			filterField : true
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
			flex : 1,
			filterField : true
		}, {
			text : 'Zip',
			dataIndex : 'zip',
			// hidden : true,
			minWidth : 100,
			flex : 1,
			filterField : true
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
			text : 'UpdateDatetime',
			dataIndex : 'updateDatetime',
			hidden : true,
			minWidth : 100,
			flex : 1
		},{
			text : 'source',
			dataIndex : 'source',
			hidden : true,
			minWidth : 100,
			flex : 1
		}
		],
		bind : {
			store : '{projectLocationsList}'
		},
		flex : 1,
		split : true
	}, {
		xtype : 'project-projectlocationsform',
		url : 'projectLocationController/saveOrUpdateProjectLocation',
		region : 'south',
		flex : 1,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		permissionType : 'ClProjectLocation',
		permissionTypeForButtons : 'ClProjectLocation_AddAllLocation',
		reference : 'projectLocationsForm'
	}],
	listeners : {
		afterrender : 'onProjectLocationViewRender'
	}
});