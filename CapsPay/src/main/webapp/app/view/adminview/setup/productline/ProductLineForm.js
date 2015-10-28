/**
 * Admin's setup - Product Line form
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.productline.ProductLineForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'setup-productlineform',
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
		fieldLabel : 'Product Line Id',
		hidden : true,
		labelWidth : 180,
		name : 'productLineId',
		anchor : '70%'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'UpdateCount',
		hidden : true,
		labelWidth : 180,
		name : 'updateCount',
		anchor : '70%'
	},
	/* eof the hidden field */
	{
		xtype : 'customtextfield',
		fieldLabel : 'Product Line',
		allowBlank : false,
		labelWidth : 100,
		anchor : '70%',
		maxWidth : 200,
		maxLength : 10,
		name : 'productLine'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'Description',
		maxLength : 40,
		maxWidth : 500,
		labelWidth : 100,
		anchor : '70%',
		name : 'description'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'Status',
		maxWidth : 150,
		labelWidth : 100,
		maxLength : 1,
		anchor : '70%',
		name : 'status'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'Acct Mask',
		maxWidth : 300,
		labelWidth : 100,
		maxLength : 30,
		anchor : '70%',
		name : 'accountMask'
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