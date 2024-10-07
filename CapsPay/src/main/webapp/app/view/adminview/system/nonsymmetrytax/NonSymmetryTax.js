/**
 * NonSymTax detail view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.nonsymmetrytax.NonSymmetryTax', {
	extend : 'Ext.form.Panel',
	xtype : 'system-nonsymmetrytax',
	title : 'Non-Symmetry Tax',
	requires : ['Ext.container.Container', 'Ext.form.Panel', 'CapsPay.view.adminview.system.nonsymmetrytax.NonSymmetryTaxModel', 'CapsPay.view.adminview.system.nonsymmetrytax.NonSymmetryTaxController', 'CapsPay.view.adminview.system.nonsymmetrytax.NonSymmetryTaxForm'],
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
	items : [{
		xtype : 'customgrid',
		viewConfig : {
			enableTextSelection:true,
			// based upon adjustment change the row color of grid row
			getRowClass : function(record, rowIndex, rowParams, store) {
				if (record.get('isTaxRelief') === 1) {
					return 'bw-grid-adjustment-cp';
				}
			}
		},
		enableGridFilter : true,
		// this model name property is used to add column level
		// filter based upon model data type
		modelName : 'CapsPay.model.system.NonSymmetryTax',
		reference : 'nonSymmetryTaxGrid',
		columns : [{
			xtype : 'rownumberer',
			minWidth : 30
		}, {
			text : 'NonSymmetryTax Id',
			dataIndex : 'nonSymmetryTaxId',
			hidden : true,
			width : 80
		}, {
			text : 'Effective Date',
			dataIndex : 'effectiveDate',
			width : 150,
			filterField : true
		}, {
			text : 'Is Active',
			dataIndex : 'isActive',
			width : 80,
			filterField : {
				xtype : 'combobox',
				store : [['=0', '0'], ['=1', '1']]
			}
		}, {
			text : 'Tax Type',
			dataIndex : 'taxType',
			hidden : true,
			width : 80,
			filterField : true
		}, {
			text : 'Description',
			dataIndex : 'taxTypeDescription',
			width : 250,
			filterField : true
		}, {
			text : 'EOR',
			dataIndex : 'corpCode',
			width : 70,
			filterField : true
		}, {
			text : 'Client',
			dataIndex : 'clientName',
			width : 200,
			filterField : true
		}, {
			text : 'Employee Type',
			dataIndex : 'employeeType',
			width : 200,
			filterField : true
		}, {
			text : 'Head Tax',
			dataIndex : 'isHeadTax',
			hidden : true,
			width : 80,
			filterField : true
		}, {
			text : 'Allow EOR Opt Out',
			dataIndex : 'isAllowEOROptOut',
			hidden : true,
			width : 120,
			filterField : true
		}, {
			text : 'Is Flat',
			dataIndex : 'isFlat',
			hidden : true,
			width : 80,
			filterField : true
		}, {
			text : 'Is EOR',
			dataIndex : 'isEorTax',
			hidden : true,
			width : 80,
			filterField : true
		}, {
			text : 'Is Billing',
			dataIndex : 'isBillingTax',
			hidden : true,
			width : 120,
			filterField : true
		}, {
			text : 'Tax Rate',
			dataIndex : 'taxRate',
			width : 80,
			filterField : true
		}, {
			text : 'Calc By',
			dataIndex : 'calculateBy',
			width : 80,
			filterField : true
		}, {
			text : 'Calc On',
			dataIndex : 'calculateOn',
			width : 80,
			filterField : true
		}, {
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
		}, {
			text : 'Location Based',
			dataIndex : 'isBasedOnLocation',
			width : 120,
			filterField : true
		}, {
			text : 'Credit FWT',
			dataIndex : 'isCreditFWT',
			hidden : true,
			width : 80,
			filterField : true
		}, {
			text : 'Country',
			dataIndex : 'country',
			width : 80,
			filterField : true
		}, {
			text : 'State',
			dataIndex : 'state',
			width : 80,
			filterField : true
		}, {
			text : 'Worker Comp',
			dataIndex : 'workersCompensationTypeCode',
			width : 120
		}, {
			text : 'Exclude Worker Comp',
			dataIndex : 'excludeWorkersCompensationTypeCode',
			width : 180
		}, {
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
		}, {
			text : 'Calc On Handling Fee',
			dataIndex : 'isCalcOnHandlingFee',
			hidden : true,  
			width : 150,
			filterField : true
		}, {
			text : 'Calc On Expense',
			dataIndex : 'isCalcOnExpense',
			hidden : true,  
			width : 150,
			filterField : true
		},{
			text : 'Citizen Status',
			dataIndex : 'citizenStatusDescList',
			hidden : true,
			width : 200,
			filterField : true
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
	}],
	listeners : {
		afterrender : 'afterViewRender'
	}
});