/**
 * This is salesperson form
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.setup.salesperson.SalespersonForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm',
			'CapsPay.view.common.CustomCombo' ],
	xtype : 'setup-salespersonform',
	isDuplicateBtn : false,
	autoScroll : true,
	bodyPadding : '5 0 5 10',
	fieldDefaults :{
		labelWidth : 130,
		labelSeparator : ''
	},
	defaults : {
		xtype : 'customtextfield',
		layout : 'anchor'		
	},
	items : [
	/* hidden field is used to save/update/delete the form */
	{
		fieldLabel : 'SalesPerson Id',
		anchor : '30%',
		maxLength : 15,
		hidden : true,
		name : 'salespersonId'
	}, {
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount'
	},
	/* end hidden field */
	{
		fieldLabel : 'Salesperson Code',
		anchor : '25%',
		allowBlank : false,
		minWidth : 100,
		// maxWidth:300,
		maxLength : 10,
		name : 'salespersonCode'
	}, {
		fieldLabel : 'Name',
		anchor : '45%',
		maxLength : 30,
		allowBlank : false,
		name : 'name'
	}, {
		xtype : 'checkbox',
		fieldLabel : 'Active',
		inputValue : 1,
		uncheckedValue : 0,
		name : 'isActive'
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
	}

	]
});