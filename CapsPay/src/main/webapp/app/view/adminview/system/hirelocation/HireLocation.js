/**
 * Hire location detail view
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.system.hirelocation.HireLocation', {
	extend : 'Ext.form.Panel',
	xtype : 'system-hirelocation',
	title : 'Hire Locations',
	requires : [ 'Ext.container.Container',
	             'Ext.form.Panel',
				'CapsPay.view.adminview.system.hirelocation.HireLocationModel',
				'CapsPay.view.adminview.system.hirelocation.HireLocationController',
				'CapsPay.view.adminview.system.hirelocation.HireLocationForm' ],
	controller : 'system-hirelocation-viewctrl',
	viewModel : {
		type : 'system-hirelocation-viewmodel'
	},
	//added property to get the grid object and form xtype dynamically
	gridReference : 'hireLocationGrid',
	formReference : 'hireLocationForm',
	//End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		xtype : 'customgrid',
		enableGridFilter : true,
		//this model  name property is used to add  column level filter based upon model data type
		modelName : 'CapsPay.model.system.HireLocation',
		region : 'center',
		reference : 'hireLocationGrid',
		columns : [ {
			xtype : 'rownumberer',
			minWidth : 40
		}, {
			text : 'Hire Location Id',
			dataIndex : 'hireLocationId',
			minWidth : 200,
			flex : 1,
			hidden : true
		}, {
			text : 'UpdateCount',
			dataIndex : 'updateCount',
			minWidth : 100,
			flex : 1,
			hidden : true
		}, {
			text : 'Code',
			dataIndex : 'hireLocationCode',
			minWidth : 300,
			flex : 1,
			filterField : true
		}, {
			text : 'Name',
			dataIndex : 'hireLocationName',
			minWidth : 500,
			flex : 1,
			filterField : true
		} ],
		bind : {
			store : '{systemHireLocations}'
		},
		flex : 2,
		split : true
	}, {
		xtype : 'system-hirelocationform',
		url : 'hireLocationController/saveOrUpdateHireLocation',
		region : 'south',
		flex : 1,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		permissionType : 'SuUnionJurisdiction',
		reference : 'hireLocationForm'
	}

	]
});