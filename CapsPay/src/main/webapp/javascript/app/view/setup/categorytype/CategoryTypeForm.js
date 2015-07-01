/**
 * Admin's setup - Category Type form
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.setup.categorytype.CategoryTypeForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'setupcategorytypeform',
	bodyPadding : '20 10 20 10',
	autoScroll : true,
	layout : {
		type : 'anchor',
		align : 'stretch',
		pack : 'start'
	},
	defaults : {
		labelWidth : 100
	},
	items : [
	/* hidden field is used to save the form */
	{
		xtype : 'customtextfield',
		fieldLabel : 'Idcat Type',
		hidden : true,
		name : 'id',
		anchor : '70%'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount',
		anchor : '70%'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'IsDeleted',
		hidden : true,
		name : 'deleted',
		anchor : '70%'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'ideor',
		hidden : true,
		name : 'ideor',
		anchor : '70%'
	},
	/* eof the hidden field */
	{
		xtype : 'customtextfield',
		fieldLabel : 'Category Type',
		allowBlank : false,
		anchor : '70%',
		maxLength : 10,
		maxWidth : 200,
		name : 'catType'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'Description',
		allowBlank : false,
		anchor : '70%',
		maxWidth : 400,
		maxLength : 40,
		name : 'description'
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