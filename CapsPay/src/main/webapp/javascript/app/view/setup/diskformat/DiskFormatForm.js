/**
 * Admin's setup - Disk format form
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.diskformat.DiskFormatForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'setupdiskformatform',
	bodyPadding : '20 10 20 10',
	autoScroll : true,
	layout : {
		type : 'anchor',
		align : 'stretch',
		pack : 'start'
	},

	items : [
	/* hidden field is used to save the form */
	{
		xtype : 'customtextfield',
		fieldLabel : 'IdDiskFormat',
		hidden : true,
		labelWidth : 180,
		name : 'id',
		anchor : '70%'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'UpdateCount',
		hidden : true,
		labelWidth : 180,
		name : 'updateCount',
		anchor : '70%'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'IsDeleted',
		hidden : true,
		labelWidth : 180,
		name : 'deleted',
		anchor : '70%'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'amCustomerNumber',
		hidden : true,
		labelWidth : 180,
		name : 'amCustomerNumber',
		anchor : '70%'
	},
	/* eof the hidden field */
	{
		xtype : 'customtextfield',
		fieldLabel : 'Disk Format',
		allowBlank : false,
		labelWidth : 100,
		anchor : '70%',
		maxLength : 20,
		maxWidth : 300,
		name : 'diskFormat'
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