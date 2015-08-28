/**
 * Admin's setup - disk format detail view
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.diskformat.DiskFormatDetail', {
	extend : 'Ext.container.Container',
	xtype : 'setup-diskformatdetail',
	title : 'Disk Format',
	requires : [ 'Ext.container.Container', 'Ext.grid.filters.Filters',
			'CapsPay.view.adminview.setup.diskformat.DiskFormatDetailController',
			'CapsPay.view.adminview.setup.diskformat.DiskFormatDetailModel',
			'CapsPay.view.adminview.setup.diskformat.DiskFormatForm' ],
	controller : 'setup-diskformatdetail-viewctrl',
	viewModel : {
		type : 'setup-diskformatdetail-viewmodel'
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
		// this model name property is used to add column level filter based
		// upon model data type
		modelName : 'CapsPay.model.setup.DiskFormat',
		reference : 'diskFormatGrid',
		titleText : 'Disk Format',
		columns : [ {
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'IdDisk Format',
			flex : 1,
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'id'
		}, {
			text : 'Disk Format',
			minWidth : 400,
			flex : 1,
			dataIndex : 'diskFormat'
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
		reference : 'diskFormatForm'
	}

	]
});