/**
 * unions detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.unions.Union', {
	extend : 'Ext.container.Container',
	xtype : 'setup-union',
	title : 'Unions',
	requires : ['Ext.container.Container', 'CapsPay.view.adminview.setup.unions.UnionModel', 'CapsPay.view.adminview.setup.unions.UnionController', 'CapsPay.view.adminview.setup.unions.UnionForm'],
	controller : 'setup-union-viewctrl',
	viewModel : {
		type : 'setup-union-viewmodel'
	},
	// added property to get the grid object and form xtype dynamically
	gridReference : 'unionGrid',
	formReference : 'unionForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [{
		xtype : 'customgrid',
		enableGridFilter : true,
		// this model name property is used to add column level filter based
		// upon model data type
		modelName : 'CapsPay.model.setup.Union',
		reference : 'unionGrid',
		// gridSearchEnabled : false,
		columns : [{
			xtype : 'rownumberer',
			minWidth : 50,
			width : 40
		}, {
			text : 'UnionLocalId',
			dataIndex : 'unionLocalId',
			minWidth : 150,
			hidden : true,
			flex : 1
		}, {
			text : 'Update Count',
			dataIndex : 'updateCount',
			minWidth : 100,
			hidden : true,
			flex : 1
		}, {
			text : 'Union Id',
			dataIndex : 'unionId',
			minWidth : 100,
			flex : 1,
			filterField : true
		}, {
			text : 'Description',
			dataIndex : 'description',
			minWidth : 350,
			flex : 1,
			filterField : true
		}, {
			text : 'Parent Union',
			dataIndex : 'parentUnion',
			minWidth : 150,
			flex : 1,
			filterField : true
		}, {
			text : 'Non-Union',
			dataIndex : 'nonUnion',
			minWidth : 100,
			flex : 1,
			filterField : true
		}, {
			text : 'Allow Premium OT',
			dataIndex : 'allowOtPremium',
			minWidth : 150,
			flex : 1,
			filterField : true
		}, {
			text : 'Address 1',
			dataIndex : 'address1',
			minWidth : 100,
			hidden : true,
			flex : 1
		}, {
			text : 'Address 2',
			dataIndex : 'address2',
			minWidth : 100,
			hidden : true,
			flex : 1
		},

		{
			text : 'City',
			dataIndex : 'city',
			minWidth : 100,
			hidden : true,
			flex : 1
		}, {
			text : 'State',
			dataIndex : 'state',
			minWidth : 100,
			hidden : true,
			flex : 1
		}, {
			text : 'Zip',
			dataIndex : 'zip',
			minWidth : 100,
			hidden : true,
			flex : 1
		}, {
			text : 'Country',
			dataIndex : 'country',
			minWidth : 100,
			hidden : true,
			flex : 1
		}, {
			text : 'Phone 1',
			dataIndex : 'phone1',
			minWidth : 80,
			hidden : true,
			flex : 1
		}, {
			text : 'Phone 2',
			dataIndex : 'phone2',
			minWidth : 80,
			hidden : true,
			flex : 1
		}, {
			text : 'Fax',
			dataIndex : 'fax',
			minWidth : 80,
			hidden : true,
			flex : 1
		}, {
			text : 'Email',
			dataIndex : 'email',
			minWidth : 100,
			hidden : true,
			flex : 1
		}, {
			text : 'Update User',
			dataIndex : 'updateUser',
			minWidth : 100,
			hidden : true,
			flex : 1
		}, {
			text : 'Update Date Time',
			dataIndex : 'updateDatetime',
			minWidth : 100,
			hidden : true,
			flex : 1
		}, {
			text : 'Use nondiscretionary paycodes for MP and OT rules',
			dataIndex : 'isUseNondiscretionaryPaycodes',
			minWidth : 100,
			hidden : true,
			flex : 1,
			filterField : true
		}],
		region : 'center',
		bind : {
			store : '{setupUnionList}'
		},
		flex : 1,
		split : true
	}, {
		xtype : 'setup-unionform',
		url : 'unionController/saveOrUpdateUnion',
		region : 'south',
		flex : 3,
		maxHeight : 480,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		permissionType : 'UnionMaint',
		reference : 'unionForm'
	}

	],
	listeners : {
		afterrender : 'afterViewRender'
	}
});