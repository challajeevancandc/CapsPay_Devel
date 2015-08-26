/**
 * Eor - Billing SUI detail view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.eor.billingsui.BillingSuiDetail', {
	extend : 'Ext.container.Container',
	xtype : 'eor-billingsuidetail',
	title : 'EOR SUI',
	requires : [ 'Ext.container.Container',
			'CapsPay.view.adminview.eor.billingsui.BillingSuiDetailModel',
			'CapsPay.view.adminview.eor.billingsui.BillingSuiDetailController',
			'CapsPay.view.adminview.eor.billingsui.BillingSuiForm' ],
	controller : 'eor-billingsuidetail-viewctrl',
	viewModel : {
		type : 'eor-billingsuidetail-viewmodel'
	},
	// added property to get the grid object and form xtype dynamically
	gridReference : 'billingSuiGrid',
	formReference : 'billingSuiForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},

	items : [ {
		xtype : 'customgrid',
		//this model  name property is used to add  column level filter based upon model data type
		modelName : 'CapsPay.model.eor.BillingSui',
		reference : 'billingSuiGrid',
		tbar : [ {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Year',
			cls : 'tbLblCls',
			valueField : 'year',
			displayField : 'year',
			emptyText : 'Select year...',
			reference : 'gridBillingSuiYearCmb',
			queryMode : 'local',
			width : '60%',
			labelSeparator : '',
			labelWidth : 50,
			maxWidth : 200,
			editable : true,
			maxLength : 4,
			bind : {
				store : '{yearList}'
			},
			listeners : {
				select : 'onYearSelect'
			}

		} ],
		columns : [ {
			xtype : 'rownumberer'
		}, {
			text : 'Ideor Sui',
			minWidth : 100,
			hidden : true,
			dataIndex : 'id'
		}, {
			text : 'State',
			minWidth : 100,
			dataIndex : 'state'
		}, {
			text : 'Rate',
			minWidth : 150,
			dataIndex : 'rate'
		}, {
			text : 'Year',
			minWidth : 100,
			dataIndex : 'year'
		}, {
			text : 'Effective Date',
			minWidth : 120,
			flex : 1,
			dataIndex : 'effectiveDate'
		}, {
			text : 'Include Other States',
			minWidth : 150,
			flex : 1,
			dataIndex : 'includeOtherStateSuiWagesInYtd'
		}, {
			text : 'Update Count',
			minWidth : 100,
			hidden : true,
			dataIndex : 'updateCount'
		}, {
			text : 'Update User',
			minWidth : 100,
			hidden : true,
			dataIndex : 'updateUser'
		}, {
			text : 'Update DateTime',
			minWidth : 150,
			hidden : true,
			dataIndex : 'updateDatetime',
			flex : 1
		}

		],
		region : 'center',
		bind : {
			store : '{billingSuiList}'
		},
		flex : 2,
		split : true
	}, {
		xtype : 'eor-billingsuiform',
		url : 'billingSuiController/saveOrUpdateBillingSui',
		region : 'south',
		flex : 1,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		isExportBtn : true,
		isImportBtn : true,
		reference : 'billingSuiForm'
	}

	],
	listeners:{
		afterrender : 'onYearViewRender'
	}
});