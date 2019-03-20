/**
 * This is Client Rebates
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.client.clientprotocols.ClientProtocolsForm',{
	extend : 'CapsPay.view.common.CustomForm',
	requires : ['CapsPay.view.common.CustomForm'],
	xtype : 'client-clientprotocolsform',
	bodyPadding : '5 10 5 10',
	autoScroll : true,
	layout : {
		type : 'anchor',
		align : 'stretch',
		pack : 'start'
	},
	fieldDefaults : {
		labelWidth : 90,
		anchor : '100%',
		labelSeparator : ''
	},
	items : [{
		xtype : 'hiddenfield',
		fieldLabel : 'Client Protocol Id',
		name : 'clientProtocolId'
	},  {
		xtype : 'hiddenfield',
		fieldLabel : 'UpdateCount',
		name : 'updateCount'
	},
	{
		xtype : 'textarea',
		fieldLabel : 'Client Protocol Description',
		maxWidth : 500,
		maxLength : 1000,
		name : 'clientProtocolDescription'
	}, {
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