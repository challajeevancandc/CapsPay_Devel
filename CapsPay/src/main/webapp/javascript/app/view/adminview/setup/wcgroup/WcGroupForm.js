/**
 * Admin's setup - W/C Group form
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.wcgroup.WcGroupForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'setup-wcgroupform',
	bodyPadding : '20 10 20 10',
	autoScroll : true,
	layout : {
		type : 'anchor',
		align : 'stretch',
		pack : 'start'
	},
	defaults : {
		labelWidth : 150
	},

	items : [
	/* hidden field is used to save the form */
	{
		xtype : 'customtextfield',
		fieldLabel : 'IdWc Group',
		hidden : true,
		name : 'id',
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
		fieldLabel : 'Revenue GL Account',
		maxWidth : 400,
		anchor : '70%',
		valueField : 'glAcct',
		displayField : 'glAcctName',
		queryMode : 'local',
		bind : {
			store : '{revenueGlAccountList}'
		},
		listConfig : {
			minWidth : 350
		},
		name : 'revGlAcct'
	}, {
		xtype : 'customnumberfield',
		fieldLabel : 'Expense Ratio',
		maxLength : 16,
		decimalPrecision : 2,
		maxWidth : 300,
		anchor : '70%',
		name : 'expRatio'
	}, {
		xtype : 'fieldcontainer',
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
			name : 'isExcludeCorp'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Active',
			labelWidth : 80,
			inputValue : 1,
			uncheckedValue : 0,
			name : 'isActive'
		} ]
	}, {
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		// anchor : '80%',
		items : [ {
			xtype : 'displayfield',
			fieldLabel : 'Last updated By'
		}, {
			xtype : 'tbspacer',
			width : 5
		}, {
			xtype : 'displayfield',
			name : 'updateUser'
		}, {
			xtype : 'tbspacer',
			width : 50
		}, {
			xtype : 'label',
			text : ' @ '
		}, {
			xtype : 'tbspacer',
			width : 5
		}, {
			xtype : 'displayfield',
			fieldLabel : '',
			name : 'updateDatetime'
		} ]
	} ]
});