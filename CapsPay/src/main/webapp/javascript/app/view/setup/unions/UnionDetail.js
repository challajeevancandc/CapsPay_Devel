/**
 * unions detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.unions.UnionDetail', {
	extend : 'Ext.container.Container',
	xtype : 'setup-uniondetail',
	title : 'Unions',
	requires : [ 'Ext.container.Container',
			'CapsPay.view.setup.unions.UnionDetailModel',
			'CapsPay.view.setup.unions.UnionDetailController',
			'CapsPay.view.setup.unions.UnionForm' ],
	controller : 'setupunionviewctrl',
	viewModel : {
		type : 'setupunionviewmodel'
	},
	// added property to get the grid object and form xtype dynamically
	gridObjXtype : 'customgrid',
	formObjXtype : 'unionform',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		xtype : 'customgrid',
		titleText : 'Unions',
		// gridSearchEnabled : false,
		columns : [ {
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'Idunionlocal',
			dataIndex : 'id',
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
			flex : 1
		}, {
			text : 'Description',
			dataIndex : 'description',
			minWidth : 350,
			flex : 1
		}, {
			text : 'Parent Union',
			dataIndex : 'parentUnion',
			minWidth : 150,
			flex : 1
		}, {
			text : 'Non-Union',
			dataIndex : 'nonUnion',
			minWidth : 100,
			flex : 1
		}, {
			text : 'Allow Premium OT',
			dataIndex : 'allowPremiumOT',
			minWidth : 150,
			hidden : true,
			flex : 1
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
			dataIndex : 'updateDateTime',
			minWidth : 100,
			hidden : true,
			flex : 1
		} ],
		region : 'center',
		bind : {
			store : '{setupUnions}'
		},
		flex : 1,
		split : true,
		listeners : {
			itemclick : 'onUnionSelect'
		}
	}, {
		xtype : 'unionform',
		url : 'unionController/saveOrUpdateUnion',// CapsPay.util.Helper.getServicePath()+'Employees.json',
		region : 'south',
		flex : 1,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		reference : 'unionform'
	}

	]
});