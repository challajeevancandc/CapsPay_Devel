/**
 * This is ClientCOI
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.client.clientcoi.ClientCOIForm',{
	extend : 'CapsPay.view.common.CustomForm',
	requires : ['CapsPay.view.common.CustomForm'],
	xtype : 'client-clientcoiform',
	bodyPadding : '5 10 5 10',
	autoScroll : true,
	layout : {
		type : 'anchor',
		align : 'stretch',
		pack : 'start'
	},
	fieldDefaults : {
		labelWidth : 150,
		anchor : '100%',
		labelSeparator : ''
	},
	defaults : {
		xtype : 'datefield'
	},
	items : [{
		xtype : 'customtextfield',
		fieldLabel : 'Client COI Id',
		hidden : true,
		name : 'clientCoiId'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'Policy Holder/Broker',
		maxWidth : 260,
		maxLength : 300,
		allowBlank : false,
		name : 'policyHolderBroker'
	}, {
		fieldLabel : 'GL Expiration Date',
		maxWidth : 260,
		format : Helper.getDefaultDateFormat(),
		name : 'glExpirationDate'
	}, {
		fieldLabel : 'Auto Expiration Date',
		maxWidth : 260,
		format : Helper.getDefaultDateFormat(),
		name : 'autoExpirationDate'
	}, {
		fieldLabel : 'Umbrella Expiration Date',
		maxWidth : 260,
		format : Helper.getDefaultDateFormat(),
		name : 'umbrellaExpirationDate'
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