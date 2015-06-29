/**
 * Admin's setup - Over Head Type form
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.overheadtype.OverHeadTypeForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'setupoverheadtypeform',
	bodyPadding : '20 10 20 10',
	autoScroll : true,
	layout : {
		type : 'anchor',
		align : 'stretch',
		pack : 'start'
	},
	defaults : {
		labelWidth : 100,
		allowBlank : false,
	},
	items : [
	/* hidden field is used to save the form */
	{
		xtype : 'customtextfield',
		fieldLabel : 'IdOverHead Type',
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
		fieldLabel : 'Overhead Type',
		anchor : '70%',
		maxWidth : 300,
		maxLength:10,
		name : 'overheadType'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'Description',
		anchor : '70%',
		maxLength : 40,
		maxWidth : 500,
		name : 'description'
	}, {
		xtype : 'fieldcontainer',
		layout : 'hbox',
		anchor : '80%',
		items : [ {
			xtype : 'displayfield',
			fieldLabel : 'Last updated By',
			name : 'updateUser'
		}, {
			xtype : 'tbspacer',
			width : '2%'
		}, {
			xtype : 'label',
			text : ' @ '
		}, {
			xtype : 'tbspacer',
			width : '2%'
		}, {
			xtype : 'displayfield',
			fieldLabel : '',
			name : 'updateDatetime'
		} ]
	} ]
});