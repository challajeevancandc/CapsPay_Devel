/**
 * Main's eor - Eor Employee -> Clients view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.eoremployee.EorEmployeeClients', {
	extend : 'Ext.container.Container',
	requires : [ 'Ext.container.Container', 'Ext.grid.filters.Filters' ],
	xtype : 'eoremployee-clients',
	// added property to get the grid object and form dynamically
	gridReference : 'clientsGrid',
	formReference : 'clientsForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		region : 'center',
		xtype : 'grid',
		reference : 'clientsGrid',
		columns : [ {
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'Employee Num',
			minWidth : 350,
			flex : 1,
			dataIndex : 'employeeNum'
		}, {
			text : 'Client Name',
			minWidth : 350,
			flex : 1,
			dataIndex : 'clientName'
		} ],
		bind : {
			store : '{clientsList}'
		},
		flex : 1
	}

	]
/*
 * listeners:{ afterrender : 'onCategoryTypeViewRender' }
 */
});