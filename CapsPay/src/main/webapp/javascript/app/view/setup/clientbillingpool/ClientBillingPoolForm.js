/**
 * setup - Client Billing Pool form
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.clientbillingpool.ClientBillingPoolForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'setupclientbillingpoolform',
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
		fieldLabel : 'IdClientBillingPool',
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
		fieldLabel : 'Pool Name',
		labelWidth : 100,
		maxWidth : 300,
		name : 'poolName'
	}, {
		xtype : 'customtextarea',
		fieldLabel : 'Description',
		maxWidth : 400,
		labelWidth : 100,
		anchor : '70%',
		name : 'description'
	}, {
		xtype : 'checkbox',
		fieldLabel : 'Is Active',
		maxWidth : 400,
		labelWidth : 100,
		anchor : '70%',
		inputValue : 1,
		uncheckedValue : 0,
		name : 'isActive'
	}, {
		xtype : 'container',
		anchor : '100%',
		maxHeight : 200,
		layout : {
			type : 'hbox',
			pack : 'start'
		},
		items : [ {
			xtype : 'grid',
			hideHeaders : true,
			enableColumnResize : false,
			title : 'Subscribed Clients',
			iconCls : 'app-icon',
			maxWidth : 350,
			height : 200,
			autoScroll : true,
			width : '40%',
			columns : [ {
				text : 'Subscribed Clients',
				flex : 1,
				dataIndex : 'subscribedClient'
			} ]
		}, {
			xtype : 'panel',
			height : 200,
			cls : 'buttonVerticalAlign',
			border : false,
			items : [ {
				xtype : 'button',
				width : 30,
				margin : '0 0 0 10',
				iconCls : 'leftarrow-icon'
			}, {
				xtype : 'button',
				width : 30,
				margin : '0 0 0 10',
				iconCls : 'rightarrow-icon'
			} ]
		},

		{
			xtype : 'grid',
			hideHeaders : true,
			enableColumnResize : false,
			title : 'Unsubscribed Clients',
			iconCls : 'app-icon',
			maxWidth : 350,
			height : 200,
			autoScroll : true,
			margin : '0 0 0 10',
			width : '40%',
			columns : [ {
				text : 'Subscribed Clients',
				flex : 1,
				dataIndex : 'subscribedClient'
			} ]
		} ]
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