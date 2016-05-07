/**
 * Admin's setup - disk format detail view
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.diskformat.DiskFormat', {
	extend : 'Ext.container.Container',
	xtype : 'setup-diskformat',
	title : 'Disk Format',
	requires : [ 'Ext.container.Container', 'Ext.grid.filters.Filters',
			'CapsPay.view.adminview.setup.diskformat.DiskFormatController',
			'CapsPay.view.adminview.setup.diskformat.DiskFormatModel',
			'CapsPay.view.adminview.setup.diskformat.DiskFormatForm' ],
	controller : 'setup-diskformat-viewctrl',
	viewModel : {
		type : 'setup-diskformat-viewmodel'
	},
	//added property to get the grid object and form xtype dynamically
	gridReference : 'diskFormatGrid',
	formReference : 'diskFormatForm',
	//End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		region : 'center',
		xtype : 'customgrid',
		enableGridFilter : true,
		
		// this model name property is used to add column level filter based
		// upon model data type
		modelName : 'CapsPay.model.setup.DiskFormat',
		reference : 'diskFormatGrid',
		titleText : 'Disk Format',
		columns : [ {
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'Disk Format Id',
			flex : 1,
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'diskFormatId'
		}, {
			text : 'Disk Format',
			minWidth : 400,
			flex : 1,
			dataIndex : 'diskFormat',
			filterField : true 
		}, {
			text : 'AM Customer Num',
			minWidth : 200,
			hidden : true,
			flex : 1,
			dataIndex : 'amCustomerNumber'
		},{
			text : 'Update User',
			minWidth : 130,
			hidden : true,
			flex : 1,
			dataIndex : 'updateUser'
		}, {
			text : 'updateDateTime',
			minWidth : 130,
			hidden : true,
			flex : 1,
			dataIndex : 'updateDatetime'
		}, {
			text : 'Update Count',
			minWidth : 130,
			hidden : true,
			flex : 1,
			dataIndex : 'updateCount'
		} ],
		bind : {
			store : '{setupDiskFormatList}'
		},
		flex : 1
	}, {
		xtype : 'setup-diskformatform',
		region : 'south',
		url : 'diskFormatController/saveOrUpdateDiskFormat',
		flex : 1,
		maxHeight : 130,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		isCopyBtn : false,
		permissionType : 'AxDiskFormat',
		reference : 'diskFormatForm'
	}

	]
});