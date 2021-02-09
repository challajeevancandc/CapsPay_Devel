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
		xtype : 'hiddenfield',
		fieldLabel : 'Client COI Id',
		name : 'clientCoiId'
	}, {
		xtype : 'hiddenfield',
		fieldLabel : 'UpdateCount',
		name : 'updateCount'
	}, {
		xtype : 'container',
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
			layout : {
				type : 'vbox'
			},
			items : [{
				xtype : 'fieldcontainer',
				layout : {
					type : 'hbox'
				},
				defaults : {
					xtype : 'datefield',
					labelSeparator : '',
					margin : '0 0 0 10'
				},
				items : [{
					xtype : 'displayfield',
					labelWidth : 140,
					margin : '25 0 0 10',
					fieldLabel : 'GL Expiration Date'
				}, {
					fieldLabel : 'Start Date',
					labelAlign : 'top',
					reference : 'glExpirationStartDateField',
					width : 100,
					format : Helper.getDefaultDateFormat(),
					name : 'glExpirationStartDate'
				}, {
					fieldLabel : 'End Date',
					labelAlign : 'top',
					reference : 'glExpirationEndDateField',
					width : 100,
					format : Helper.getDefaultDateFormat(),
					name : 'glExpirationEndDate'
				}]
			}, {
				xtype : 'fieldcontainer',
				layout : {
					type : 'hbox'
				},
				defaults : {
					xtype : 'datefield',
					labelSeparator : '',
					margin : '0 0 0 10'
				},
				items : [{
					xtype : 'displayfield',
					labelWidth : 140,
					fieldLabel : 'Auto Expiration Date'
				}, {
					reference : 'autoExpirationStartDateField',
					width : 100,
					format : Helper.getDefaultDateFormat(),
					name : 'autoExpirationStartDate'
				}, {
					reference : 'autoExpirationEndDateField',
					width : 100,
					format : Helper.getDefaultDateFormat(),
					name : 'autoExpirationEndDate'
				}]
			}, {
				xtype : 'fieldcontainer',
				layout : {
					type : 'hbox'
				},
				defaults : {
					xtype : 'datefield',
					labelSeparator : '',
					margin : '0 0 0 10'
				},
				items : [{
					xtype : 'displayfield',
					labelWidth : 140,
					fieldLabel : 'Umbrella Expiration Date'
				}, {
					reference : 'umbrellaExpirationStartDateField',
					width : 100,
					format : Helper.getDefaultDateFormat(),
					name : 'umbrellaExpirationStartDate'
				}, {
					reference : 'umbrellaExpirationEndDateField',
					width : 100,
					format : Helper.getDefaultDateFormat(),
					name : 'umbrellaExpirationEndDate'
				}]
			}, {
				xtype : 'fieldcontainer',
				layout : {
					type : 'hbox'
				},
				defaults : {
					xtype : 'datefield',
					labelSeparator : '',
					margin : '0 0 0 10'
				},
				items : [{
					xtype : 'displayfield',
					labelWidth : 140,
					fieldLabel : 'WComp Expiration Date'
				}, {
					reference : 'wCompExpirationStartDateField',
					width : 100,
					format : Helper.getDefaultDateFormat(),
					name : 'wCompExpirationStartDate'
				}, {
					reference : 'wCompExpirationEndDateField',
					width : 100,
					format : Helper.getDefaultDateFormat(),
					name : 'wCompExpirationEndDate'
				}]
			}]
		}, {
			xtype : 'fieldcontainer',
			margin : '25 0 0 10',
			defaults : {
				xtype : 'checkbox',
				labelWidth : 160,
				inputValue : 1,
				uncheckedValue : 0
			},
			layout : {
				type : 'vbox',
				align : 'stretch',
				pack : 'start'
			},
			items : [{
				fieldLabel : 'Validate GL Expiration',
				width : 200,
				name : 'isGlExpiration'
			}, {
				fieldLabel : 'Validate Auto Expiration',
				margin : '5 0 0 0',
				width : 200,
				name : 'isAutoExpiration'
			}, {
				fieldLabel : 'Validate Umbrella Expiration',
				margin : '5 0 0 0',
				width : 200,
				name : 'isUmbrellaExpiration'
			}, {
				fieldLabel : 'Validate WComp Expiration',
				margin : '10 0 0 0',
				width : 200,
				name : 'isWCompExpiration'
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