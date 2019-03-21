/**
 * This is Client Rebates
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.client.clientprotocols.ClientProtocolsForm',{
	extend : 'Ext.form.Panel',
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
		fieldLabel : 'Client Protocol ',
		margin : '20 0 0 0',
		maxWidth : 1000,
		maxLength : 1000,
		height:150,
		vtype : 'alphaNemericWithSpecialChar', 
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