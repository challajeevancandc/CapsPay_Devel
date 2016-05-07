/**
 * Setup- client billing pool detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.clientbillingpool.ClientBillingPool',
{
	extend : 'Ext.container.Container',
	xtype : 'setup-clientbillingpool',
	title : 'Client Billing Pool',
	requires : [
			'Ext.container.Container',
			'Ext.grid.filters.Filters',
			'CapsPay.view.adminview.setup.clientbillingpool.ClientBillingPoolController',
			'CapsPay.view.adminview.setup.clientbillingpool.ClientBillingPoolModel',
			'CapsPay.view.adminview.setup.clientbillingpool.ClientBillingPoolForm' ],
	controller : 'setup-clientbillingpool-viewctrl',
	viewModel : {
		type : 'setup-clientbillingpool-viewmodel'
	},
	// added property to get the grid object and form xtype
	// dynamically
	gridReference : 'clientBillingPoolGrid',
	formReference : 'clientBillingPoolForm',
	// End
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
		modelName : 'CapsPay.model.setup.ClientBillingPool',
		reference : 'clientBillingPoolGrid',
		columns : [ {
			xtype : 'rownumberer',
			resizable : true,
			minWidth : 45
		}, {
			text : 'Client Billing Pool Id',
			flex : 1,
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'clientBillingPoolId'
		}, {
			text : 'Update Count',
			minWidth : 130,
			hidden : true,
			flex : 1,
			dataIndex : 'updateCount'
		}, {
			text : 'Pool Name',
			minWidth : 300,
			flex : 1,
			dataIndex : 'poolName',
			filterField : true 
		}, {
			text : 'Description',
			minWidth : 400,
			flex : 1,
			dataIndex : 'description',
			filterField : true 
		}, {
			text : 'Is Active',
			minWidth : 100,
			flex : 1,
			dataIndex : 'isActive',
			filterField:{
				xtype:'combobox',
				store : [
					['=0', '0'],
					['=1', '1']
				]
			}
		}, {
			text : 'Eor Id',
			minWidth : 100,
			hidden : true,
			flex : 1,
			dataIndex : 'eorId'
		}, {
			text : 'updateDateTime',
			minWidth : 130,
			hidden : true,
			flex : 1,
			dataIndex : 'updateDatetime'
		}, {
			text : 'Update User',
			minWidth : 130,
			hidden : true,
			flex : 1,
			dataIndex : 'updateUser'
		} ],
		bind : {
			store : '{setupClientBillingPoolList}'
		},
		flex : 1
	}, {
		xtype : 'setup-clientbillingpoolform',
		region : 'south',
		url : 'clientBillingPoolController/saveOrUpdateClientBillingPool',
		flex : 3,
		maxHeight : 410,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		isCopyBtn : false,
		permissionType : 'ClClientBillingPool',
		reference : 'clientBillingPoolForm'
	}

	]
});