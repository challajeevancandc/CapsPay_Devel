/**
 * Client - Client Billing Sui detail view .
 * 
 * @author kshahu
 */ 

Ext.define('CapsPay.view.adminview.client.clientbillingsui.ClientBillingSui', {
	extend : 'Ext.container.Container',
	xtype : 'client-clientbillingsui',
	title : 'Client Billing Sui',
	requires : [ 'Ext.container.Container',
			'CapsPay.view.adminview.client.clientbillingsui.ClientBillingSuiModel',
			'CapsPay.view.adminview.client.clientbillingsui.ClientBillingSuiController',
			'CapsPay.view.adminview.client.clientbillingsui.ClientBillingSuiForm' ],
	controller : 'client-clientbillingsui-viewctrl',
	viewModel : {
		type : 'client-clientbillingsui-viewmodel'
	},
	// added property to get the grid object and form xtype dynamically
	gridReference : 'clientBillingSuiGrid',
	formReference : 'clientBillingSuiForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},

	items : [ {
		xtype : 'customgrid',
		// this model name property is used to add column level filter based
		// upon model data type
		modelName : 'CapsPay.model.client.ClientBillingSui',
		reference : 'clientBillingSuiGrid',
		tbar : [ {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Year',
			cls : 'tbLblCls',
			valueField : 'year',
			displayField : 'year',
			emptyText : 'Enter year...',
			reference : 'clientBillingSuiYearCmb',
			queryMode : 'local',
			width : '60%',
			labelSeparator : '',
			labelWidth : 50,
			maxWidth : 200,
			editable : true,
			minLength : 4,
			maxLength : 4,
			hideTrigger : true,
			enableKeyEvents : true,
			vtype : 'numberOnly',
			vtypeText : 'Number only',
			bind : {
				store : '{clientBillingSuiYearComboList}'
			},
			listeners : {
				select : 'onYearSelect',
				specialkey : 'onYearEnter',
				keyup : 'onKeyUp'
			},
			name : 'year'
		}],
		columns : [ {
			xtype : 'rownumberer', minWidth : 30
		}, {
			text : 'Client Billing Sui Id',
			minWidth : 100,
			hidden : true,
			dataIndex : 'clientBillingSuiId'
		}, {
			text : 'State',
			minWidth : 100,
			dataIndex : 'state'
		}, {
			text : 'Rate',
			minWidth : 150,
			dataIndex : 'rate',
			renderer:  Ext.util.Format.numberRenderer('0.000000')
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
			dataIndex : 'isIncludeOtherStateSuiWagesInYtd'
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
			store : '{clientBillingSuiList}'
		},
		flex : 1,
		split : true
	}, {
		xtype : 'client-clientbillingsuiform',
		url : 'clientBillingSuiController/saveOrUpdateClientBillingSui',
		region : 'south',
		flex : 1,
		maxHeight : 190,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		isExportBtn : true,
		isImportBtn : true,
		permissionType : 'ClClientSui',
//		permissionType : 'ClientSui',
		reference : 'clientBillingSuiForm'
	}

	],
	listeners:{
		afterrender : 'populateClientBillingSuiYearCombo'
	}
});