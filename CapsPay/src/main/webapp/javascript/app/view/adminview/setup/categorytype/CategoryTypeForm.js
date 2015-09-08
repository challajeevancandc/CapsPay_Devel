/**
 * Admin's setup - Category Type form
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.setup.categorytype.CategoryTypeForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'setup-categorytypeform',
	bodyPadding : '5 0 5 10',
	autoScroll : true,
	layout : {
		type : 'anchor',
		align : 'stretch',
		pack : 'start'
	},
	fieldDefaults :{
		labelWidth : 100,
		labelSeparator : ''
	},
	items : [
	/* hidden field is used to save the form */
	{
		xtype : 'customtextfield',
		fieldLabel : 'CategoryTypeId',
		hidden : true,
		name : 'categoryTypeId',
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
		fieldLabel : 'Category Type',
		allowBlank : false,
		anchor : '70%',
		maxLength : 10,
		maxWidth : 200,
		name : 'categoryType'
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
			name : 'updateDateTime'
		} ]
	} ]
});