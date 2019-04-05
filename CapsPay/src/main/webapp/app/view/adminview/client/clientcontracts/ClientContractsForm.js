/**
 * Client - Client Contract form view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientcontracts.ClientContractsForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : ['CapsPay.view.common.CustomForm'],
	xtype : 'client-clientcontractsform',
	bodyPadding : '5 10 5 10',
	autoScroll : true,
	layout : {
		type : 'anchor',
		align : 'stretch',
		pack : 'start'
	},
	fieldDefaults : {
		labelWidth : 100,
		anchor : '100%',
		labelSeparator : ''
	},
	defaults : {
		maxWidth : 700
	},
	items : [
	/* hidden field is used to save the form */
	{
		xtype : 'customtextfield',
		fieldLabel : 'Client Contract Id',
		hidden : true,
		name : 'clientContractId'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'contractType',
		hidden : true,
		reference : 'txtContractType',
		name : 'contractType'
	},
	/* eof the hidden field */
	{
		xtype : 'combo',
		selectOnFocus : true,
		fieldLabel : 'Contract',
		hidden : false,
		reference : 'contractCmb',
		bind : {
			store : '{contractList}'
		},
		listConfig : {
			minWidth : 300
		},
		maxWidth : 400,
		allowBlank : false,
		forceSelection : true,
		valueField : 'contractId',
		displayField : 'contractName',
		queryMode : 'local',
		name : 'contractId',
		listeners : {
			change : 'onContractSelect'
		}
	}, {
		xtype : 'fieldcontainer',
		reference : 'copyContractsFieldContainer',
		hidden : true,
		layout : 'hbox',
		items : [{
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Copy these Contracts to this Client ==>',
			reference : 'clientCombo',
			bind : {
				store : '{clientComboList}'
			},
			listConfig : {
				minWidth : 300
			},
			maxWidth : 600,
			labelWidth : 240,
			labelSeparator : '',
			width : '80%',
			// allowBlank : false,
			forceSelection : true,
			valueField : 'clientId',
			displayField : 'clientName',
			queryMode : 'local',
			name : 'clientId',
			enableKeyEvents : true,
			listeners : {
				specialkey : 'onKeyEnter'
			}
		}, {
			xtype : 'button',
			margin : '0 0 0 20',
			text : 'Copy Contracts',
			handler : 'onCopyContractsBtnClick'
		}

		]
	}, {
		xtype : 'checkbox',
		labelWidth : 100,
		fieldLabel : 'Non-AICP',
		inputValue : 1,
		uncheckedValue : 0,
		name : 'isNonAICP'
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