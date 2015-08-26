/**
 * Project - ProjectContract form view .
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.projectcontract.ProjectContractForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'project-projectcontractform',
	bodyPadding : '20 10 20 10',
	autoScroll : true,
	layout : {
		type : 'anchor',
		align : 'stretch',
		pack : 'start'
	},
	defaults : {
		labelWidth : 120,
		anchor : '100%',
		maxWidth : 700
	},
	items : [
	/* hidden field is used to save the form */
	{
		xtype : 'customtextfield',
		fieldLabel : 'Idproject Contract',
		hidden : true,
		name : 'id'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount'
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
			minWidth : 350
		},
		maxWidth : 400,
		allowBlank : false,
		forceSelection : true,
		valueField : 'id',
		displayField : 'contractName',
		queryMode : 'local',
		name : 'contractName'
	}, {
		xtype : 'fieldcontainer',
		reference : 'copyContractsFieldContainer',
		hidden : true,
		layout : 'hbox',
		items : [ {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Copy these Contracts to this Project ==>',
			reference : 'clientCmb',
//			bind : {
//				store : '{clientList}'
//			},
			listConfig : {
				minWidth : 350
			},
			maxWidth : 600,
			labelWidth : 250,
			labelSeparator : '',
			width : '80%',
			allowBlank : false,
			forceSelection : true,
			valueField : 'id',
			displayField : 'clientName',
			queryMode : 'local',
			name : 'clientName'
		}, {
			xtype : 'button',
			margin : '0 0 0 20',
			text : 'Copy Contracts',
			handler : 'onCopyContractsBtnClick'
		}

		]
	}, {
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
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