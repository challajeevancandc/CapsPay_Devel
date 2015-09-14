/**
 * setup - Client Billing Pool form
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.clientbillingpool.ClientBillingPoolForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'setup-clientbillingpoolform',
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
		fieldLabel : 'ClientBillingPool Id',
		hidden : true,
		labelWidth : 180,
		name : 'clientBillingPoolId',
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
		fieldLabel : 'Pool Name',
		allowBlank : false,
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
		checked : true,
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
			reference : 'subscribedClientListGrid',
			columns : [ {
				text : 'Subscribed Clients',
				flex : 1,
				dataIndex : 'subscribedClient'
			} ],
			bind : {
				store : '{subscribedClientList}'
			}
		}, {
			xtype : 'panel',
			height : 200,
			cls : 'buttonVerticalAlign',
			border : false,
			items : [ {
				xtype : 'button',
				width : 30,
				margin : '0 0 0 10',
				iconCls : 'leftarrow-icon',
				handler : 'onSubscribedBtnClick'
			}, {
				xtype : 'button',
				width : 30,
				margin : '0 0 0 10',
				iconCls : 'rightarrow-icon',
				handler : 'onUnsubscribedBtnClick'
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
			reference : 'unsubscribedClientListGrid',
			columns : [ {
				text : 'unsubscribed Clients',
				flex : 1,
				dataIndex : 'unsubscribedClient'
			} ],
			bind : {
				store : '{unsubscribedClientList}'
			}
		} ]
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