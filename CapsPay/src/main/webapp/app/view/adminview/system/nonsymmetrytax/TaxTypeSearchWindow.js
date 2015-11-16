/**
 * Tax Type Search window view
 * 
 * @author kamal
 */

Ext.define('CapsPay.view.adminview.system.nonsymmetrytax.TaxTypeSearchWindow', {
	extend : 'Ext.window.Window',
	requires : ['CapsPay.view.adminview.system.nonsymmetrytax.TaxTypeSearchWindowController',
	 			'CapsPay.view.adminview.system.nonsymmetrytax.TaxTypeSearchWindowModel' ],
	controller : 'system-nonsymmetrytax-taxtypesearch-viewctrl',
	viewModel : {
		type : 'system-nonsymmetrytax-taxtypesearch-viewmodel'
	},
	//parentViewController : null,
	xtype : 'taxTypeSearchWindow',
	gridReference : 'taxTypeSearchGrid',
	layout : 'border',
	modal : true,
	autoShow : true,
	width : 800,
	height : 500,
	title : 'Tax Type Search',
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		xtype : 'fieldcontainer',
		layout : 'hbox',
		margin : 10,
		items : [ {
			xtype : 'combo',
			selectOnFocus : true,
			valueField : 'id',
			displayField : 'value',
			queryMode : 'local',
			bind : { 
				store : '{taxtypeComboList}' 
			},
			value : 'tax_type',
			forceSelection : true,
			width : '30%',
			maxWidth : 150,
			name : 'paramType',
			reference : 'taxTypeSearchableFieldCmb'
		}, {
			xtype : 'textfield',
			margin : '0 0 0 10',
			width : '30%',
			maxWidth : 150,
			name : 'paramValue',
			reference : 'txtTaxTypeSearch',
			listeners : {
				specialkey : 'onEnterClick'
			}
		},{
			xtype : 'hiddenfield',
			name : 'currentTaxType',
			reference : 'txtcurrentTaxType'
		},  {
			xtype : 'button',
			margin : '0 0 0 10',
			text : 'Submit',
			handler : 'onTaxTypeSearchBtnClick'
		} ]
	}, {
		xtype : 'fieldcontainer',
		layout : 'hbox',
		margin : 10,
		defaults : {
			labelSeparator : '',
			labelAlign : 'top',
			margin:'0 0 0 20'
		},
		items : [ {
			xtype : 'checkbox',
			margin:'0 0 0 0',
			reference : 'isFederalCmb',
			name : 'isFederal',
			inputValue : 1,
			uncheckedValue : 0,			
			fieldLabel : 'Federal Taxes'
		}, {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'State',
			labelStyle:'visibility:hidden',
			valueField : 'state',
			displayField : 'name',
			queryMode : 'local',
			bind : {
				store : '{stateList}'
			},
			forceSelection : true,
			width : '30%',
			maxWidth : 150,
			name : 'state',
			reference : 'stateTaxFieldCmb'
		}, {
			xtype : 'checkbox',
			name : 'isState',
			reference : 'isStateCmb',
			inputValue : 1,
			uncheckedValue : 0,
			fieldLabel : 'State Taxes'
		}, {
			xtype : 'checkbox',
			name : 'isLocal',
			reference : 'isLocalCmb',
			inputValue : 1,
			uncheckedValue : 0,
			fieldLabel : 'Local Taxes'
		}, {
			xtype : 'checkbox',
			reference : 'isEmployerCmb',
			name : 'isEmployer',
			inputValue : 1,
			uncheckedValue : 0,
			fieldLabel : 'Employer Taxes'
		}, {
			xtype : 'checkbox',
			name : 'excludeBilling',
			reference : 'excludeBillingCmb',
			inputValue : 1,
			uncheckedValue : 0,
			fieldLabel : 'Exclude Billing'
		}, {
			xtype : 'checkbox',
			name : 'excludeEor',
			reference : 'excludeEorCmb',
			inputValue : 1,
			uncheckedValue : 0,
			fieldLabel : 'Exclude EOR'
		} ]
	}, {
		xtype : 'grid',
		reference : 'taxTypeSearchGrid',
		modelName : 'CapsPay.model.common.TaxTypeSearch',
		flex : 1,
		autoScroll : true,
		// title : 'Tax Type Search',
		columns : [ {
			text : 'Tax Type Id',
			dataIndex : 'taxTypeId',
			hidden : true,
			minWidth : 150
		}, {
			text : 'Tax Type',
			dataIndex : 'taxType',
			minWidth : 150
		}, {
			text : 'Description',
			dataIndex : 'description',
			flex : 1,
			minWidth : 200
		} ],
		bind : {
			store : '{taxTypeSearchList}'
		},
		listeners : {
			itemdblclick : 'onGridRecordSelect'
		}
	}

	]
});