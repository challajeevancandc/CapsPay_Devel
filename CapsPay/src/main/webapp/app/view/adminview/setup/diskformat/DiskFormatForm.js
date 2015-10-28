/**
 * Admin's setup - Disk format form
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.diskformat.DiskFormatForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'setup-diskformatform',
	bodyPadding : '5 0 5 10',
	autoScroll : true,
	layout : {
		type : 'anchor',
		align : 'stretch',
		pack : 'start'
	},
	fieldDefaults :{
		labelSeparator : ''
	},
	items : [
	/* hidden field is used to save the form */
	{
		xtype : 'customtextfield',
		fieldLabel : 'Disk Format Id',
		hidden : true,
		labelWidth : 180,
		name : 'diskFormatId',
		anchor : '70%'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'UpdateCount',
		hidden : true,
		labelWidth : 180,
		name : 'updateCount',
		anchor : '70%'
	},{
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