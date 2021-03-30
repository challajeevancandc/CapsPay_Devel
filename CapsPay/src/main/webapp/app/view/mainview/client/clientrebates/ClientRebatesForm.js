/**
 * This is Client Rebates
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.client.clientrebates.ClientRebatesForm',{
	extend : 'CapsPay.view.common.CustomForm',
	requires : ['CapsPay.view.common.CustomForm'],
	xtype : 'client-clientrebatesform',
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
		fieldLabel : 'Client Rebates Id',
		name : 'clientRebatesId'
	}, {
		xtype : 'hiddenfield',
		fieldLabel : 'UpdateCount',
		name : 'updateCount'
	}, {
		xtype : 'container',
		layout : 'hbox',
		items : [{
				xtype : 'container',
				layout : 'vbox',
				padding : '0 5 0 0',
				items : [{
					xtype : 'customnumberfield',
					fieldLabel : 'Rate',
					maxWidth : 200,
					maxLength : 5,
					name : 'rate'
				}, {
					xtype : 'datefield',
					fieldLabel : 'Effective Date',
					maxWidth : 200,
					format: 'm-d-Y',
				    submitFormat: 'Y-m-d',
				    allowBlank : false,
				    reference : 'effectiveDateField',
					name : 'effectiveDate'
				}, {
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'GL Debit Account',
					width : 500,
					bind : {
						store : '{revenueGlDebitAccountList}'
					},
					valueField : 'glAccount',
					displayField : 'glAccountName',
					queryMode : 'local',
					name : 'glDebitAccount'
				}, {
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'GL Credit Account',
					width : 500,
					bind : {
						store : '{revenueGlCreditAccountList}'
					},
					valueField : 'glAccount',
					displayField : 'glAccountName',
					queryMode : 'local',
					name : 'glCreditAccount'
				}]
			}, {
				xtype : 'combobox',
				fieldLabel: 'Rebate Type',
				margin : '0 0 0 10',
				selectOnFocus : true,
				forceSelection : true,
				allowBlank : false,
				valueField : 'rebateType',
				displayField : 'rebateType',
				queryMode : 'local',
				bind : {
					store : '{rebateTypeList}'
				},
				width : 250,
				name : 'rebateType',
				reference : 'rebateType'
			}
		]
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