/**
 * This is contract union benefit form view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.contractunionbenefits.ContractUnionBenefitForm',
		{
			extend : 'CapsPay.view.common.CustomForm',
			requires : [ 'CapsPay.view.common.CustomForm',
					'CapsPay.view.common.CustomCombo' ],
			xtype : 'contractunionbenefitform',
			isDuplicateBtn : false,
			autoScroll : true,
			bodyPadding : 10,
			defaults : {
				xtype : 'customtextfield',
				layout : 'anchor',
				labelWidth : 150
			},
			items : [
			/* hidden field is used to save/update/delete the form */
			{
				fieldLabel : '',
				anchor : '30%',
				hidden : true,
				name : 'id'
			}, {
				fieldLabel : 'IsDeleted',
				hidden : true,
				labelWidth : 180,
				name : 'deleted',
				anchor : '70%'
			}, {
				fieldLabel : 'UpdateCount',
				hidden : true,
				name : 'updateCount'
			},
			/* end hidden field */

			{
				xtype : 'fieldcontainer',
				anchor : '100%',
				layout : 'hbox',
				items : [ {
					xtype : 'combo',
					fieldLabel : 'Benefit Group',
					valueField : 'id',
					displayField : 'value',
					queryMode : 'local',
					name : 'benefitGroup'
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Description',
					name : 'description'
				}

				]
			}, {
				xtype : 'datefield',
				fieldLabel : 'Effective Date',
				name : 'effectiveDate'
			}, {
				xtype : 'fieldcontainer',
				anchor : '100%',
				layout : 'hbox',
				items : [ {
					xtype : 'textfield',
					fieldLabel : 'Union Code',
					name : 'unionCode'
				}, {
					xtype : 'textfield',
					fieldLabel : 'Rate Group',
					name : 'rateGroup'
				}, {
					xtype : 'textfield',
					fieldLabel : 'Production Code',
					name : 'productionCode'
				}

				]
			},

			{
				xtype : 'fieldcontainer',
				layout : 'hbox',
				anchor : '80%',
				items : [ {
					xtype : 'displayfield',
					fieldLabel : 'Last updated By',
					name : 'updateUser'
				}, {
					xtype : 'tbspacer',
					width : '2%'
				}, {
					xtype : 'label',
					text : ' @ '
				}, {
					xtype : 'tbspacer',
					width : '2%'
				}, {
					xtype : 'displayfield',
					fieldLabel : '',
					name : 'updateDatetime'
				} ]
			}

			]
		});