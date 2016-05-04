/**
 * salesperson detail view
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.setup.salesperson.Salesperson', {
	extend : 'Ext.container.Container',
	xtype : 'setup-salesperson',
	title : 'Salesperson',
	requires : [ 'Ext.container.Container',
			'CapsPay.view.adminview.setup.salesperson.SalespersonModel',
			'CapsPay.view.adminview.setup.salesperson.SalespersonController',
			'CapsPay.view.adminview.setup.salesperson.SalespersonForm',
			'CapsPay.util.grid.MultiSearch'],
	controller : 'setup-salesperson-viewctrl',
	viewModel : {
		type : 'setup-salesperson-viewmodel'
	},
	//added property to get the grid object and form xtype dynamically
	gridReference : 'salesPersonGrid',
	formReference : 'salesPersonForm',
	//End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		xtype : 'customgrid',
		enableGridFilter : true,
		// this model name property is used to add column level filter based
		// upon model data type
		modelName : 'CapsPay.model.setup.Salesperson',
		reference : 'salesPersonGrid',
//		titleText : 'Salesperson',
		//gridSearchEnabled : false,
		columns : [ 
		        {
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'Idsalesperson',
			dataIndex : 'salespersonId',
			hidden : true
		}, {
			text : 'UpdateDateTime',
			dataIndex : 'updateDatetime',
			hidden : true
		}, {
			text : 'Update User',
			dataIndex : 'updateUser',
			hidden : true
		}, {
			text : 'UpdateCount',
			dataIndex : 'updateCount',
			hidden : true
		}, {
			text : 'Salesperson Code',
			dataIndex : 'salespersonCode',
			width : 200,
			filterField:{
				xtype:'textfield'
			}
		}, {
			text : 'Name',
			dataIndex : 'name',
			flex : 1,
			filterField:{
				xtype:'textfield'
			}
		}, {
			text : 'Is Active',
			dataIndex : 'isActive',
			filterField:{
				xtype:'combobox',
				store : [
					['=0', '0'],
					['=1', '1']
				]
			}
		}
		],
		region : 'center',
		bind : {
			store : '{setupSalesperson}'
		},
		flex : 1,
		split : true
	}, {
		xtype : 'setup-salespersonform',
		url : 'salespersonController/saveOrUpdateSalesperson',
		region : 'south',
		flex : 2,
		maxHeight : 200,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		permissionType : 'AxSalesperson',
		reference : 'salesPersonForm'
	}
	]
});