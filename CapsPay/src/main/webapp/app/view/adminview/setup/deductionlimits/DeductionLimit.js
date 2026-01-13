/**
 * Admin's setup - Deduction Limit detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.deductionlimits.DeductionLimit', {
	extend : 'Ext.form.Panel',
	xtype : 'setup-deductionlimit',
	title : 'Deduction Limits',
	requires : ['Ext.container.Container', 'Ext.grid.filters.Filters', 'CapsPay.view.adminview.setup.deductionlimits.DeductionLimitController', 'CapsPay.view.adminview.setup.deductionlimits.DeductionLimitModel', 'CapsPay.view.adminview.setup.deductionlimits.DeductionLimitForm'],
	controller : 'setup-deductionlimit-viewctrl',
	viewModel : {
		type : 'setup-deductionlimit-viewmodel'
	},
	// added property to get the grid object and form xtype
	// dynamically
	gridReference : 'deductionLimitGrid',
	formReference : 'deductionLimitForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [{
		region : 'center',
		xtype : 'customgrid',
		enableGridFilter : true,
		// this model name property is used to add column level filter based
		// upon model data type
		modelName : 'CapsPay.model.setup.DeductionLimit',
		reference : 'deductionLimitGrid',
		columns : [{
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'DeductionLimitId',
			hidden : true,
			minWidth : 120,
			flex : 1,
			dataIndex : 'deductionLimitId'
		}, {
			text : 'Symmetry Tax Id',
			minWidth : 200,
			hidden : true,
			dataIndex : 'symmetryTaxId'
		}, {
			text : 'Class',
			minWidth : 400,
			flex : 1,
			dataIndex : 'description',
			filterField : true
		}, {
			text : 'Year',
			minWidth : 100,
			dataIndex : 'year',
			filterField : true
		}, {
			text : 'Ytd Limit',
			minWidth : 200,
			renderer : Ext.util.Format.numberRenderer('0.00'),
			dataIndex : 'ytdLimit',
			filterField : true
		}, {
			text : 'Min Age For Catch Up',
			minWidth : 200,
			dataIndex : 'minimumAgeForCatchUp',
			filterField : true
		}, {
            text : 'Min Age For Super Catch Up',
            minWidth : 180,
            dataIndex : 'minimumAgeForSuperCatchUp',
            filterField : true
        }, {
            text : 'Max Age For Super Catch Up',
            minWidth : 180,
            dataIndex : 'maximumAgeForSuperCatchUp',
            filterField : true
        }, {
			text : 'Catch Up Limit',
			minWidth : 200,
			renderer : Ext.util.Format.numberRenderer('0.00'),
			dataIndex : 'catchUpLimit',
			filterField : true
		}, {
			text : 'Super Catch Up Limit',
			minWidth : 200,
			renderer : Ext.util.Format.numberRenderer('0.00'),
			dataIndex : 'superCatchUpLimit',
			filterField : true
		}, {
			text : 'Update User',
			minWidth : 130,
			hidden : true,
			dataIndex : 'updateUser'
		}, {
			text : 'updateDateTime',
			minWidth : 130,
			hidden : true,
			dataIndex : 'updateDatetime'
		}, {
			text : 'Update Count',
			minWidth : 130,
			hidden : true,
			dataIndex : 'updateCount'
		}],
		bind : {
			store : '{setupDeductionLimitList}'
		},
		flex : 1
	}, {
		xtype : 'setup-deductionlimitform',
		region : 'south',
		url : 'deductionLimitController/saveOrUpdateDeductionLimit',
		flex : 2,
		maxHeight : 230,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		isCopyBtn : false,
		permissionType : 'PrDeductionLimit',
		reference : 'deductionLimitForm'
	}]
});