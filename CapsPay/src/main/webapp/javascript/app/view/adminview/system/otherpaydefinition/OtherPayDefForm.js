/**
 * This is OtherPayDefinition form
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.otherpaydefinition.OtherPayDefForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm',
			'CapsPay.view.common.CustomCombo' ],
	xtype : 'system-otherpaydefform',
	isDuplicateBtn : false,
	autoScroll : true,
	bodyPadding : 10,
	defaults : {
		xtype : 'customtextfield',
		layout : 'anchor',
		labelWidth : 150
	},
	fieldDefaults : {
		msgTarget : 'side',
		anchor : '100%'
	// labelStyle: 'font-weight:bold'
	},
	items : [ {
		fieldLabel : 'Idother Pay Definition',
		anchor : '40%',
		maxLength : 15,
		hidden : true,
		name : 'id'
	}, {
		fieldLabel : 'Other Pay Code',
		anchor : '50%',
		maxLength : 45,
		name : 'otherPayCode'
	}, {
		xtype : 'customtextarea',
		fieldLabel : 'Description',
		anchor : '60%',
		name : 'description'
	}, {
		fieldLabel : 'Am Pay Code',
		anchor : '25%',
		maxLength : 40,
		name : 'amPayCode'
	}, {
		xtype : 'numberfield',
		fieldLabel : 'Scale Rate',
		anchor : '30%',
		hideTrigger : true,
		maxLength : 9,
		name : 'scaleRate'
	}, {
		xtype : 'checkbox',
		fieldLabel : 'Affects Ot Rate',
		// anchor:'40%',
		name : 'affectsOtRate'
	}, {
		xtype : 'checkbox',
		fieldLabel : 'Pay x Daily Rate',
		// anchor:'40%',
		name : 'payUsingOccScaleRate'
	}, {
		xtype : 'checkbox',
		labelWidth : 150,
		fieldLabel : 'Is Supplemental Pay',
		// anchor:'40%',
		name : 'suplPay'
	}, {
		xtype : 'fieldcontainer',
		anchor : '80%',
		layout : 'hbox',
		items : [ {
			xtype : 'combo',
			fieldLabel : 'Contract',
			valueField : 'id',
			displayField : 'contractName',
			// reference : 'gridComboItemId',
			width : '40%',
			labelWidth : 150,
			listConfig : {
				minWidth : 350
			},
			bind : {
				store : '{contractList}'
			}
		}, {
			xtype : 'numberfield',
			width : '30%',
			labelWidth : 150,
			margin : '0 0 0 20px',
			hideTrigger : true,
			// labelAlign:'top',
			fieldLabel : 'Contract Scale Rate',
			maxLength : 9,
			name : 'contractScaleRate'
		}, {
			xtype : 'checkbox',
			// labelAlign:'top',
			fieldLabel : 'Affects Ot Rule',
			margin : '0 0 0 20px',
			name : 'contractAffectsOtRate'
		}

		]
	},
	{
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
//		anchor : '80%',
		items : [ {
			xtype : 'displayfield',
			fieldLabel : 'Last updated By'
		},
		{
			xtype : 'tbspacer',
			width : 5
		}, 
		{
			xtype : 'displayfield',
			name : 'updateUser'
		},
		{
			xtype : 'tbspacer',
			width : 50
		}, 
		{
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
	}
	]
});