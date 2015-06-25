/**
 * salesperson detail view
 * @author svangara
 */

Ext.define('CapsPay.view.setup.salesperson.SalespersonDetail', {
	extend : 'Ext.container.Container',
	xtype : 'setup-salespersondetail',
	title : 'Salesperson',
	requires : [ 'Ext.container.Container',
			'CapsPay.view.setup.salesperson.SalespersonDetailModel',
			'CapsPay.view.setup.salesperson.SalespersonDetailController',
			'CapsPay.view.setup.salesperson.SalespersonForm' ],
	controller : 'setupsalespersonviewctrl',
	viewModel : {
		type : 'setupsalespersonviewmodel'
	},
	//added property to get the grid object and form xtype dynamically
	gridObjXtype : 'customgrid',
	formObjXtype : 'salespersonform',
	//End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		xtype : 'customgrid',
		titleText : 'Salesperson',
		//gridSearchEnabled : false,
		columns : [ 
		        {xtype: 'rownumberer',width:40},
				{text:'Idsalesperson',dataIndex:'id',hidden:true},
				{text:'UpdateDateTime',dataIndex:'updateDatetime',hidden:true},
				{text:'Update User',dataIndex:'updateUser',hidden:true},
				{text:'UpdateCount',dataIndex:'updateCount',hidden:true},
				{text:'Salesperson Code',dataIndex:'salespersonCode',width:200},
				{text:'Name',dataIndex:'name',flex:1},
				{text:'Is Active',dataIndex:'isActive'}
		],
		region : 'center',
		bind : {
			store : '{setupSalesperson}'
		},
		flex : 1,
		split : true,
		listeners : {
			itemclick : 'onSalespersonSelect'
		}
	}, {
		xtype : 'salespersonform',
		url : 'salespersonController/saveOrUpdateSalesperson',
		region : 'south',
		flex : 1,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		reference : 'salespersonform'
	}

	]
});