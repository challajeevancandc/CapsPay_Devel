/**
 * Office detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.offices.Office', {
	extend : 'Ext.container.Container',
	xtype : 'setup-office',
	title : 'Offices',
	requires : ['Ext.container.Container', 'CapsPay.view.adminview.setup.offices.OfficeModel', 'CapsPay.view.adminview.setup.offices.OfficeController', 'CapsPay.view.adminview.setup.offices.OfficeForm'],
	controller : 'setup-office-viewctrl',
	viewModel : {
		type : 'setup-office-viewmodel'
	},
	// added property to get the grid object and form xtype dynamically
	gridReference : 'officeGrid',
	formReference : 'officeForm',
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
		modelName : 'CapsPay.model.setup.Office',
		titleText : 'Offices',
		reference : 'officeGrid',
		columns : [{
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'Office Id',
			dataIndex : 'officeId',
			hidden : true
		}, {
			text : 'UpdateCount',
			dataIndex : 'updateCount',
			hidden : true
		}, {
			text : 'Abbreviation',
			dataIndex : 'officeAbbreviation',
			filterField : true
		}, {
			text : 'Name',
			dataIndex : 'officeName',
			flex : 1,
			filterField : true
		}, {
			text : 'Virtual',
			dataIndex : 'isVirtualOffice',
			filterField : {
				xtype : 'combobox',
				store : [['=0', '0'], ['=1', '1']]
			}
		}, {
			text : 'Bank Account',
			dataIndex : 'bankId',
			hidden : true,
			filterField : true
		}, {
			text : 'Line 1',
			dataIndex : 'addressLine1',
			filterField : true
		/* hidden : true */
		}, {
			text : 'Line 2',
			dataIndex : 'addressLine2',
			filterField : true,
			flex : 1
		}, {
			text : 'Check Memo',
			dataIndex : 'checkMemo',
			hidden : true,
			filterField : true
		}, {
			text : 'City',
			dataIndex : 'city',
			filterField : true
		}, {
			text : 'State',
			dataIndex : 'state',
			filterField : true
		}, {
			text : 'Zip',
			dataIndex : 'zip',
			filterField : true
		}, {
			text : 'Country',
			dataIndex : 'country',
			hidden : true
		}

		],
		region : 'center',
		bind : {
			store : '{setupOfficesList}'
		},
		flex : 1,
		split : true
	}, {
		xtype : 'setup-officeform',
		url : 'officeController/saveOrUpdateOffice',
		region : 'south',
		flex : 2,
		maxHeight : 380,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		permissionType : 'OfficeMaint',
		reference : 'officeForm'
	}

	],
	listeners : {
		afterrender : 'afterViewRender'
	}
});