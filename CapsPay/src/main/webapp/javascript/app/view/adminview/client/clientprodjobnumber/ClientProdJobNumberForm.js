/**
 * Client - Client Prod Job Number form view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientprodjobnumber.ClientProdJobNumberForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'client-clientprodjobnumberform',
	bodyPadding : '20 10 20 10',
	autoScroll : true,
	layout : {
		type : 'anchor',
		align : 'stretch',
		pack : 'start'
	},
	defaults : {
		labelWidth : 120,
		anchor : '100%',
		maxWidth : 700
	},
	items : [
	/* hidden field is used to save the form */
	{
		xtype : 'customtextfield',
		fieldLabel : 'Id Client Prod Job Num',
		hidden : true,
		name : 'id'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount'
	},
	/* eof the hidden field */
	{
		xtype:'customtextfield',
		fieldLabel:'Prod Job Num',
		maxWidth:250,
		maxLength:'15',
		allowBlank:false,
		name:'prodJobNum'
	},
	{
		xtype:'customtextfield',
		fieldLabel:'Description',
		maxWidth:500,
		maxLength:'60',
		allowBlank:false,
		name:'description'
	},
  {
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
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