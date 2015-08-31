/**
 * NonSymTax detail view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.nonsymmetrytax.NonSymmetryTaxDetail', {
	extend : 'Ext.container.Container',
	xtype : 'system-nonsymmetrytaxdetail',
	title : 'Non-Symmetry Tax',
	requires : [ 'Ext.container.Container',
			'CapsPay.view.adminview.system.nonsymmetrytax.NonSymmetryTaxDetailModel',
			'CapsPay.view.adminview.system.nonsymmetrytax.NonSymmetryTaxDetailController',
			'CapsPay.view.adminview.system.nonsymmetrytax.NonSymmetryTaxForm' 
			],
	controller : 'system-nonsymmetrytax-viewctrl',
	viewModel : {
		type : 'system-nonsymmetrytax-viewmodel'
	},
	// added property to get the grid object and form xtype dynamically
	gridReference : 'nonSymmetryTaxGrid',
	formReference : 'nonSymmetryTaxForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		xtype : 'customgrid',
		reference  : 'nonSymmetryTaxGrid',
		columns : [ {
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'Effective Date',
			dataIndex : 'effectiveDate',
			width : 150
		}, {
			text : 'Is Active',
			dataIndex : 'isActive',
			width : 80
		}, {
			text : 'Tax Type',
			dataIndex : 'taxType',
			hidden : true,
			width : 80
		}, {
			text : 'Description',
			dataIndex : 'description',
			width : 250
		}, {
			text : 'EOR',
			dataIndex : 'corpCode',
			width : 70
		}, {
			text : 'Client',
			dataIndex : 'clientName',
			width : 200
		}, {
			text : 'Except Corp',
			dataIndex : 'isAllEmployeeTypesExceptCorps'
		}, {
			text : 'Employee Type',
			dataIndex : 'employeeType',
			width : 200
		}, {
			text : 'Is Flat',
			dataIndex : 'isFlat',
			hidden : true,
			width : 80
		}, {
			text : 'Is EOR',
			dataIndex : 'isEorTax',
			hidden : true,
			width : 80
		}, {
			text : 'Is Billing',
			dataIndex : 'isBillingTax',
			hidden : true,
			width : 120
		}, {
			text : 'Tax Rate',
			dataIndex : 'taxRate',
			width : 80
		}, {
			text : 'Calc By',
			dataIndex : 'calcBy',
			width : 80
		}, {
			text : 'Calc On',
			dataIndex : 'calcOn',
			width : 80
		},

		{
			text : 'Base D',
			dataIndex : 'wageBaseD',
			hidden : true,
			width : 80
		}, {
			text : 'Base W',
			dataIndex : 'wageBaseW',
			hidden : true,
			width : 80
		}, {
			text : 'Base BW',
			dataIndex : 'wageBaseBw',
			hidden : true,
			width : 80
		}, {
			text : 'Base SM',
			dataIndex : 'wageBaseSm',
			hidden : true,
			width : 80
		}, {
			text : 'Base M',
			dataIndex : 'wageBaseM',
			hidden : true,
			width : 80
		}, {
			text : 'Base Q',
			dataIndex : 'wageBaseQ',
			hidden : true,
			width : 80
		}, {
			text : 'Base SA',
			dataIndex : 'wageBaseSa',
			hidden : true,
			width : 80
		}, {
			text : 'Base A',
			dataIndex : 'wageBaseA',
			hidden : true,
			width : 80
		},

		{
			text : 'Location Based',
			dataIndex : 'isBasedOnLocation',
			width : 120
		}, {
			text : 'Credit FWT',
			dataIndex : 'isCreditFWT',
			hidden : true,
			width : 80
		}, {
			text : 'Country',
			dataIndex : 'country',
			width : 80
		}, {
			text : 'State',
			dataIndex : 'state',
			width : 80
		},

		{
			text : 'Worker Comp',
			dataIndex : 'wcompTypeCode',
			width : 120
		}, {
			text : 'Exclude Worker Comp',
			dataIndex : 'excludeWcompTypeCode',
			width : 180
		},

		{
			text : 'deleted',
			dataIndex : 'deleted',
			hidden : true,
			width : 80
		}, {
			text : 'updateCount',
			dataIndex : 'updateCount',
			hidden : true,
			width : 80
		}, {
			text : 'updateDatetime',
			dataIndex : 'updateDatetime',
			hidden : true,
			width : 80
		}, {
			text : 'updateUser',
			dataIndex : 'updateUser',
			hidden : true,
			width : 80
		} ],
		region : 'center',
		bind : {
			store : '{systemNonSymmetryTaxList}'
		},
		flex : 1,
		split : true,
		listeners : {
			selectionchange : 'onNonSymTaxSelect'
		}
	}, {
		xtype : 'system-nonsymmetrytaxform',
		url : '',// CapsPay.util.Helper.getServicePath()+'Employees.json',
		region : 'south',
		maxHeight : 540,
		flex : 3.5,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		reference : 'nonSymmetryTaxForm'
	}

	]
});