/**
 * Admin's setup - Product Line form
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.productline.ProductLineForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'setupproductlineform',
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
		fieldLabel : 'IdProduct Line',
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
		name : 'acctMask'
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