/**
 * Rule - client sick time pool detail view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.clientsicktimepool.ClientSickTimePool', {
	extend : 'Ext.form.Panel',
	xtype : 'rules-clientsicktimepool',
	title : 'Client Sick Time Pool',
	requires : ['Ext.container.Container', 'Ext.grid.filters.Filters', 'CapsPay.view.adminview.rules.clientsicktimepool.ClientSickTimePoolController', 'CapsPay.view.adminview.rules.clientsicktimepool.ClientSickTimePoolModel', 'CapsPay.view.adminview.rules.clientsicktimepool.ClientSickTimePoolForm'],
	controller : 'rules-clientsicktimepool-viewctrl',
	viewModel : {
		type : 'rules-clientsicktimepool-viewmodel'
	},
	// added property to get the grid object and form xtype
	// dynamically
	gridReference : 'clientSickTimePoolGrid',
	formReference : 'clientSickTimePoolForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [{
		region : 'center',
		xtype : 'customgrid',
		enableGridFilter : true,
		// this model name property is used to add column level filter based
		// upon model data type
		modelName : 'CapsPay.model.rules.ClientSickTimePool',
		reference : 'clientSickTimePoolGrid',
		columns : [{
			xtype : 'rownumberer',
			resizable : true,
			minWidth : 45
		}, {
			text : 'Client SickTime Pool Id',
			flex : 1,
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'clientSickTimePoolId'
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
			filterField : {
				xtype : 'combobox',
				store : [['=0', '0'], ['=1', '1']]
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
		}],
		bind : {
			store : '{setupClientSickTimePoolList}'
		},
		flex : 1
	}, {
		xtype : 'setup-clientsicktimepoolform',
		region : 'south',
		url : 'clientSickTimePoolController/saveOrUpdateClientSickTimePool',
		flex : 3,
		maxHeight : 410,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		isCopyBtn : false,
		permissionType : 'ClClientSickTimePool',
		reference : 'clientSickTimePoolForm'
	}]
});