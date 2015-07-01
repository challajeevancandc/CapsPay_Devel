/**
 * This is salesperson form
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.setup.salesperson.SalespersonForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm',
			'CapsPay.view.common.CustomCombo' ],
	xtype : 'salespersonform',
	isDuplicateBtn : false,
	autoScroll : true,
	bodyPadding : 10,
	defaults : {
		xtype : 'customtextfield',
		layout : 'anchor',
		labelWidth : 130
	},
	items : [
	/* hidden field is used to save/update/delete the form */
	{
		fieldLabel : 'idsalesperson',
		anchor : '30%',
		maxLength : 15,
		hidden : true,
		name : 'id'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'IsDeleted',
		hidden : true,
		labelWidth : 180,
		name : 'deleted',
		anchor : '70%'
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
	}

	]
});