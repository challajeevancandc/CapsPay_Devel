/**
 * NonSymTax detail view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.nonsymmetrytax.NonSymmetryTax', {
	extend : 'Ext.container.Container',
	xtype : 'system-nonsymmetrytax',
	title : 'Non-Symmetry Tax',
	requires : [ 'Ext.container.Container',
			'CapsPay.view.adminview.system.nonsymmetrytax.NonSymmetryTaxModel',
			'CapsPay.view.adminview.system.nonsymmetrytax.NonSymmetryTaxController',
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
		// this model name property is used to add column level
		// filter based upon model data type
		modelName : 'CapsPay.model.system.NonSymmetryTax',
		reference  : 'nonSymmetryTaxGrid',
		columns : [ {
			xtype : 'rownumberer', 
			minWidth : 30
		}, {
			text : 'NonSymmetryTax Id',
			dataIndex : 'nonSymmetryTaxId',
			hidden : true,
			width : 80
		},{
			text : 'Effective Date',
			dataIndex : 'effectiveDate',
//			renderer : Ext.util.Format.dateRenderer('Y-m-d'),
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
			dataIndex : 'taxTypeDescription',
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
			dataIndex : 'isAllEmployeeTypesExceptCorporation'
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
			dataIndex : 'calculateBy',
			width : 80
		}, {
			text : 'Calc On',
			dataIndex : 'calculateOn',
			width : 80
		},

		{
			text : 'Base D',
			dataIndex : 'wageBaseDay',
			hidden : true,
			width : 80
		}, {
			text : 'Base W',
			dataIndex : 'wageBaseWeek',
			hidden : true,
			width : 80
		}, {
			text : 'Base BW',
			dataIndex : 'wageBaseByWeekly',
			hidden : true,
			width : 80
		}, {
			text : 'Base SM',
			dataIndex : 'wageBaseSemiMonthly',
			hidden : true,
			width : 80
		}, {
			text : 'Base M',
			dataIndex : 'wageBaseMonthly',
			hidden : true,
			width : 80
		}, {
			text : 'Base Q',
			dataIndex : 'wageBaseQuarterly',
			hidden : true,
			width : 80
		}, {
			text : 'Base SA',
			dataIndex : 'wageBaseSemiAnnual',
			hidden : true,
			width : 80
		}, {
			text : 'Base A',
			dataIndex : 'wageBaseAnnual',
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
			dataIndex : 'workersCompensationTypeCode',
			width : 120
		}, {
			text : 'Exclude Worker Comp',
			dataIndex : 'excludeWorkersCompensationTypeCode',
			width : 180
		},

		{
			text : 'deleted',
			dataIndex : 'deleted',
			hidden : true,
			width : 80
		}, {
			text : 'UpdateCount',
			dataIndex : 'updateCount',
			hidden : true,
			width : 80
		}, {
			text : 'UpdateDatetime',
			dataIndex : 'updateDatetime',
			hidden : true,
			width : 80
		}, {
			text : 'UpdateUser',
			dataIndex : 'updateUser',
			hidden : true,
			width : 80
		} ],
		region : 'center',
		bind : {
			store : '{systemNonSymmetryTaxList}'
		},
		flex : 1,
		split : true
	}, {
		xtype : 'system-nonsymmetrytaxform',
		url : 'nonSymmetryTaxController/saveOrUpdateNonSymmetryTax',
		region : 'south',
		maxHeight : 540,
		flex : 3.5,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		permissionType : 'NonSymmetryTax',
		reference : 'nonSymmetryTaxForm'
	}

	],
	listeners : {
		afterrender : 'afterViewRender'
	}
});