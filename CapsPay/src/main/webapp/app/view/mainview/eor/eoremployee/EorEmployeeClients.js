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
	gridReference : 'eorEmployeeClientGrid',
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
		reference : 'eorEmployeeClientGrid',
		columns : [ {
			xtype : 'rownumberer',
			width : 40
		}, /*{
			text : 'Employee Num',
			minWidth : 200,
			flex : 1,
			dataIndex : 'ssn'
		}, */{
			text : 'Client Name',
			minWidth : 200,
			flex : 1,
			dataIndex : 'clientName'
		} ],
		bind : {
			store : '{eorEmployeeClientListTab}'
		},
		flex : 1
	}
	]
});