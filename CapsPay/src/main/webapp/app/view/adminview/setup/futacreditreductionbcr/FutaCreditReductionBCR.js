/**
 * Admin's setup - Futa Credit Reduction BCR detail view
 * 
 * @author Shaun
 */

Ext.define('CapsPay.view.adminview.setup.futacreditreductionbcr.FutaCreditReductionBCR', {
	extend : 'Ext.form.Panel',
	xtype : 'setup-futacreditreductionbcr',
	title : 'FUTA Credit Reduction BCR',
	requires : ['Ext.container.Container', 'Ext.grid.filters.Filters', 'CapsPay.view.adminview.setup.futacreditreductionbcr.FutaCreditReductionBCRController', 'CapsPay.view.adminview.setup.futacreditreductionbcr.FutaCreditReductionBCRModel',
			'CapsPay.view.adminview.setup.futacreditreductionbcr.FutaCreditReductionBCRForm'],
	controller : 'setup-futacreditreductionbcr-viewctrl',
	viewModel : {
		type : 'setup-futacreditreductionbcr-viewmodel'
	},
	// added property to get the grid object and form xtype
	// dynamically
	gridReference : 'futaCreditReductionBCRGrid',
	formReference : 'futaCreditReductionBCRForm',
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
		modelName : 'CapsPay.model.setup.FutaCreditReductionBCR',
		reference : 'futaCreditReductionBCRGrid',
		columns : [{
			xtype : 'rownumberer',
			resizable : true,
			minWidth : 45
		}, {
			text : 'Futa Credit Reduction BCR Billing Id',
			hidden : true,
			minWidth : 300,
			// flex : 1,
			dataIndex : 'futaCreditReductionBCRBillingId'
		}, {
			text : 'State',
			minWidth : 100,
			// flex : 1,
			dataIndex : 'state',
			filterField : true
		}, {
			text : 'Year',
			minWidth : 100,
			// flex : 1,
			dataIndex : 'year',
			filterField : true
		}, {
			text : 'Effective Date',
			dataIndex : 'effectiveDate',
			minWidth : 200,
			flex : 1,
			filterField : true
		}, {
			text : 'Rate',
			minWidth : 200,
			align : 'right',
			flex : 1,
			dataIndex : 'rate',
			renderer : Ext.util.Format.numberRenderer('0.000000'),
			filterField : true
		/*
		 * renderer : function(value){ if(value != undefined && value != null){ return parseFloat(value).toFixed(4); } }
		 */
		}, {
			text : 'Update User',
			minWidth : 130,
			hidden : true,
			// flex : 1,
			dataIndex : 'updateUser'
		}, {
			text : 'updateDateTime',
			minWidth : 130,
			hidden : true,
			// flex : 1,
			dataIndex : 'updateDatetime'
		}, {
			text : 'Update Count',
			minWidth : 130,
			hidden : true,
			// flex : 1,
			dataIndex : 'updateCount'
		}],
		bind : {
			store : '{setupFutaCreditReductionBCRList}'
		},
		flex : 1
	}, {
		xtype : 'setup-futacreditreductionbcrform',
		region : 'south',
		url : 'futaCreditReductionController/saveOrUpdateFutaCreditReductionBCR',
		flex : 2,
		maxHeight : 210,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		isCopyBtn : false,
		permissionType : 'PrFutaCreditReductionBcrBilling',
		reference : 'futaCreditReductionBCRForm'
	}]
});