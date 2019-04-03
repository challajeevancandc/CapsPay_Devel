/**
 * This is contract union benefit form view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.contractunionbenefits.ContractUnionBenefitForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : ['CapsPay.view.common.CustomForm', 'CapsPay.view.common.CustomCombo'],
	xtype : 'setup-contractunionbenefitform',
	isDuplicateBtn : false,
	autoScroll : true,
	bodyPadding : '5 0 5 10',
	fieldDefaults : {
		labelSeparator : ''
	},
	defaults : {
		xtype : 'customtextfield',
		layout : 'anchor'// ,
			// labelWidth : 150
	},
	items : [
		/* hidden field is used to save/update/delete the form */
		{
			fieldLabel : 'ContractUnionBenefit Id',
			// anchor : '30%',
			hidden : true,
			name : 'contractUnionBenefitId'
		}, {
			fieldLabel : 'UpdateCount',
			hidden : true,
			name : 'updateCount'
		},
		/* end hidden field */

		{
			xtype : 'container',
			anchor : '100%',
			// maxWidth:500,
			layout : 'hbox',
			items : [{
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Benefit Group',
				valueField : 'benefitGroupId',
				displayField : 'benefitGroup',
				bind : {
					store : '{benefitGroupComboList}'
				},
				listConfig : {
					minWidth : 200
				},
				width : '25%',
				maxWidth : 210,
				queryMode : 'local',
				reference : 'benefitGroupCombo',
				forceSelection : true,
				allowBlank : false,
				name : 'benefitGroupId',
				listeners : {
					change : 'onBenefitGroupSelect'
				}
			}, {
				xtype : 'displayfield',
				margin : '0 0 0 20',
				fieldLabel : 'Description',
				labelWidth : 80,
				allowBlank : false,
				width : '55%',
				name : 'description',
				reference : 'descriptionDisplayField'
			}

			]
		},

		{
			xtype : 'datefield',
			fieldLabel : 'Effective Date',
			maxWidth : 210,
			width : '25%',
			allowBlank : false,
			value : new Date(),
			format : Helper.getDefaultDateFormat(),
			name : 'effectiveDate'
		}, {
			xtype : 'container',
			anchor : '100%',
			layout : 'hbox',
			items : [{
				xtype : 'textfield',
				fieldLabel : 'Union Code',
				width : '25%',
				maxWidth : 210,
				name : 'unionCode'
			}, {
				xtype : 'textfield',
				fieldLabel : 'Rate Group',
				labelWidth : 80,
				margin : '0 0 0 20',
				width : '25%',
				maxWidth : 250,
				name : 'rateGroup'
			}, {
				xtype : 'textfield',
				fieldLabel : 'Production Code',
				width : '25%',
				maxWidth : 250,
				margin : '0 0 0 20px;',
				name : 'productionCode'
			}]
		},{
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'XML Contract Type',
			bind : {
				store : '{xmlContractTypeList}'
			},
			listConfig : {
				minWidth : 200
			},
			maxWidth : 250,
			valueField : 'xmlContractTypeId',
			displayField : 'xmlContractTypeName',
			width : '25%',
			queryMode : 'local',
			name : 'xmlContractTypeId',
			disabled : false,
			reference : 'xmlContractTypeCmb'
		}, 
		{
			xtype : 'container',
			layout : 'hbox',
			padding : '5 5 0 0',
			items : [{
				xtype : 'displayfield',
				fieldLabel : 'Last updated By'
			}, {
				xtype : 'displayfield',
				name : 'updateUser'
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
		}
		]
});