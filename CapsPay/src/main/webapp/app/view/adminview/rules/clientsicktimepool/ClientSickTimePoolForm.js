/**
 * Rules - Client Sick Time Pool form
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.clientsicktimepool.ClientSickTimePoolForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : ['CapsPay.view.common.CustomForm', 'Ext.ux.form.ItemSelector'],
	xtype : 'setup-clientsicktimepoolform',
	bodyPadding : '5 0 5 10',
	autoScroll : true,
	layout : {
		type : 'anchor',
		align : 'stretch',
		pack : 'start'
	},
	fieldDefaults : {
		labelWidth : 100,
		labelSeparator : ''
	},
	items : [{
		xtype : 'form',
		border : false,
		reference : 'clientSickTimePoolsForm',
		items : [
		/* hidden field is used to save the form */
		{
			xtype : 'customtextfield',
			fieldLabel : 'ClientSickTimePool Id',
			hidden : true,
			labelWidth : 180,
			reference : 'clientSickTimePoolId',
			name : 'clientSickTimePoolId',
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
		}]
	},
	// /item selector implementation
	{
		xtype : 'form',
		border : false,
		reference : 'sickTimePoolClientForm',
		items : [{
			xtype : 'customtextfield',
			fieldLabel : 'ClientSickTimePool Id',
			name : 'clientSickTimePoolId',
			hidden : true
		}, {
			xtype : 'customtextfield',
			fieldLabel : 'UpdateCount',
			hidden : true,
			name : 'updateCount'
		}, {
			xtype : 'container',
			border : false,
			maxWidth : 930,
			height : 180,
			layout : 'fit',
			items : [{
				xtype : 'itemselector',
				submitValue : false,
				id : 'sickTimePoolClient-itemSelector',
				reference : 'sickTimePoolClientItemSelectorField',
				border : false,
				anchor : '100%',
				buttons : ['add', 'remove'],
				store : {
					model : 'CapsPay.model.client.Clients',
					autoLoad : false,
					autoDestroy : true,
					proxy : {
						type : 'ajax',
						url : 'clientSickTimePoolController/getUnSubscribedClientList',
						reader : {
							type : 'json',
							rootProperty : ''
						}
					}
				},
				displayField : 'clientName',
				valueField : 'clientId',
				name : 'clientId',
				msgTarget : 'side',
				fromTitle : 'Unsubscribed Clients',
				toTitle : 'Subscribed Clients'
			}]
		}]
	},
	// end item selector implementation
	{
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		items : [{
			xtype : 'displayfield',
			fieldLabel : 'Last updated By'
		}, {
			xtype : 'displayfield',
			name : 'userId'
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
		}]
	}]
});