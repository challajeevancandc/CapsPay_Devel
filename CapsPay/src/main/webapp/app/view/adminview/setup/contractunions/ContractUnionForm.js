/**
 * This is contract union form view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.contractunions.ContractUnionForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm',
			'CapsPay.view.common.CustomCombo' ],
	xtype : 'setup-contractunionform',
	isDuplicateBtn : false,
	autoScroll : true,
	bodyPadding : '5 0 5 10',
	layout : 'anchor',
	fieldDefaults :{
		labelWidth : 100,
		labelSeparator : ''
	},
	defaults : {
		xtype : 'customtextfield',
		anchor : '100%'
	},
	items : [
	/* hidden field is used to save/update/delete the form */
	{
		fieldLabel : 'contractUnionId',
		hidden : true,
		name : 'contractUnionId'
	}, {
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount'
	},
	/* end hidden field */

	{
		xtype : 'container',
		layout : 'column',
		defaults : {
			maxWidth : 400
		},
		items : [ {
			columnWidth : .5,
			xtype : 'container',
			maxWidth : 300,
			defaults : {
				labelWidth : 100,
				maxWidth : 300
			},
			layout : {
				type : 'vbox',
				align : 'stretch',
				pack : 'start'
			},
			items : [ {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Union Local',
				bind : {
					store : '{unionLocalComboList}'
				},
				valueField : 'unionLocalId',
				displayField : 'description',
				queryMode : 'local',
				listConfig : {
					minWidth : 400
				},
				allowBlank : false,
				reference : 'unionLocalCombo',
				name : 'unionLocalId',
				listeners : {
					select : 'onFormUnionLocalSelect'
				}
			} ]
		}, {
			columnWidth : .5,
			xtype : 'container',
			layout : {
				type : 'anchor',
				// align:'stretch',
				pack : 'start'
			},
			margin : '0 0 0 20',
			defaults : {
				labelWidth : 200,
				maxWidth : 400,
				anchor : '100%'
			},
			items : [ {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Contract Name',
				listConfig : {
					minWidth : 400
				},
				bind : {
					store : '{contractList}'
				},
				valueField : 'contractId',
				displayField : 'contractName',
				queryMode : 'local',
				reference : 'formContractNameCombo',
				name : 'contractId',
				listeners : {
					select : 'onFormContractNameSelect'
				}
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'For copy Only,union to copy to:',
				bind : { store : '{missingContractUnionComboListByContractId}' },
				valueField : 'unionLocalId',
				displayField : 'description',
				queryMode : 'local',
				submitValue : false,
				listConfig : {
					minWidth : 400
				},
				reference : 'unionToCopyCombo',
				name : 'unionLocalId',
				listeners : {
					select : 'onUnionLocalSelect'
				}
			} ]
		} ]
	}, {
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		items : [ {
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
		} ]
	}

	]
});