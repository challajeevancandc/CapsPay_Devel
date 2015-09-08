/**
 * Admin's setup - W/C Group form
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.wcgroup.WcGroupForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'setup-wcgroupform',
	bodyPadding : '5 0 5 10',
	autoScroll : true,
	layout : {
		type : 'anchor',
		align : 'stretch',
		pack : 'start'
	},
	fieldDefaults :{
		labelWidth : 150,
		labelSeparator : ''
	},
	items : [
	/* hidden field is used to save the form */
	{
		xtype : 'customtextfield',
		fieldLabel : 'Wc Group Id',
		hidden : true,
		name : 'wcGroupId',
		anchor : '70%'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount',
		anchor : '70%'
	},
	/* eof the hidden field */
	{
		xtype : 'customtextfield',
		fieldLabel : 'Wc Group',
		allowBlank : false,
		maxLength : 10,
		anchor : '70%',
		maxWidth : 300,
		name : 'wcGroup'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'Description',
		maxLength : 40,
		maxWidth : 500,
		allowBlank : false,
		anchor : '70%',
		name : 'description'
	}, {
		xtype : 'combo',
		selectOnFocus : true,
		fieldLabel : 'Revenue GL Account',
		maxWidth : 400,
		anchor : '70%',
		valueField : 'glAccount',
		displayField : 'glAccountName',
		queryMode : 'local',
		bind : {
			store : '{revenueGlAccountList}'
		},
		listConfig : {
			minWidth : 350
		},
		name : 'revenueGlAccount'
	}, {
		xtype : 'customnumberfield',
		fieldLabel : 'Expense Ratio',
		maxLength : 16,
		decimalPrecision : 2,
		maxWidth : 300,
		anchor : '70%',
		name : 'expenseRatio'
	}, {
		xtype : 'container',
		layout : 'hbox',
		anchor : '100%',
		defaults : {
			labelWidth : 150,
			maxWidth : 200
		},
		items : [ {
			xtype : 'checkbox',
			fieldLabel : 'Exclude Ot Premium',
			inputValue : 1,
			uncheckedValue : 0,
			name : 'isOtPremium'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Exclude Corps',
			labelWidth : 100,
			inputValue : 1,
			uncheckedValue : 0,
			margin : '0 0 0 25',
			name : 'isExcludeCorp'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Active',
			labelWidth : 75,
			inputValue : 1,
			uncheckedValue : 0,
			margin : '0 0 0 20',
			name : 'isActive'
		} ]
	}, {
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		items : [ {
			xtype : 'displayfield',
			fieldLabel : 'Last updated By'
		}, {
			xtype : 'displayfield',
			name : 'updateUser'
		}, {
			xtype : 'displayfield',
			labelSeparator : '',
			margin : '0 0 0 10',
			labelWidth : 15,
			fieldLabel : ' @ '
		}, {
			xtype : 'displayfield',
			margin : '0 0 0 10',
			name : 'updateDatetime'
		} ]
	} ]
});