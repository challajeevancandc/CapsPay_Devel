/**
 * Admin's setup - disk format detail view
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.diskformat.DiskFormatDetail', {
	extend : 'Ext.container.Container',
	xtype : 'setup-diskformatdetail',
	title : 'Disk Format',
	requires : [ 'Ext.container.Container', 'Ext.grid.filters.Filters',
			'CapsPay.view.setup.diskformat.DiskFormatDetailController',
			'CapsPay.view.setup.diskformat.DiskFormatDetailModel',
			'CapsPay.view.setup.diskformat.DiskFormatForm' ],
	controller : 'setupdiskformatdetailctrl',
	viewModel : {
		type : 'setupdiskformatdetailviewmodel'
	},
	//added property to get the grid object and form xtype dynamically
	gridObjXtype : 'customgrid',
	formObjXtype : 'setupdiskformatform',
	//End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		region : 'center',
		xtype : 'customgrid',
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
			dataIndex : 'updateDateTime'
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
		flex : 1,
		listeners : {
			itemclick : 'onDiskFormatSelect'
		}
	}, {
		xtype : 'setupdiskformatform',
		region : 'south',
		url : 'diskFormatController/saveOrUpdateDiskFormat',
		flex : 1,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		isCopyBtn : false,
		reference : 'setupdiskformatform'
	}

	]
});