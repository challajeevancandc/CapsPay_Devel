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
		xtype : 'container',
		defaults : {
			width : '100%'
		},
		layout : {
			type : 'hbox',
			align : 'stretch'
		},
		items : [{
			xtype : 'customtextarea',
			fieldLabel : 'Policy Holder/Broker',
			labelWidth : 120,
			maxWidth : 420,
			width : '100%',
			maxLength : 300,
			allowBlank : false,
			reference : 'txtPolicyHolderBroker',
			name : 'policyHolderBroker'
		}, {
			xtype : 'fieldcontainer',
			margin : '0 0 0 20',
			defaults : {
				xtype : 'datefield',
				labelWidth : 140,
				width : '100%'
			},
			layout : {
				type : 'vbox',
				align : 'stretch',
				pack : 'start'
			},
			items : [{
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
			}]
		}]
	}, {
		xtype : 'container',
		layout : 'hbox',
		padding : '10 5 0 0',
		items : [{
			xtype : 'displayfield',
			labelWidth : 120,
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