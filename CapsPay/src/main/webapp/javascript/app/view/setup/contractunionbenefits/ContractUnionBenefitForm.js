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
			xtype : 'setup-contractunionbenefitform',
			isDuplicateBtn : false,
			autoScroll : true,
			bodyPadding : 10,
			defaults : {
				xtype : 'customtextfield',
				layout : 'anchor'// ,
			// labelWidth : 150
			},
			items : [
			/* hidden field is used to save/update/delete the form */
			{
				fieldLabel : '',
				// anchor : '30%',
				hidden : true,
				name : 'id'
			}, {
				fieldLabel : 'IsDeleted',
				hidden : true,
				labelWidth : 180,
				name : 'deleted'// ,
			// anchor : '70%'
			}, {
				fieldLabel : 'UpdateCount',
				hidden : true,
				name : 'updateCount'
			},
			/* end hidden field */

			{
				xtype : 'fieldcontainer',
				anchor : '100%',
				// maxWidth:500,
				layout : 'hbox',
				items : [ {
					xtype : 'combo',
					fieldLabel : 'Benefit Group',
					valueField : 'id',
					displayField : 'benefitGroup',
					bind : {
						store : '{benefitGroupList}'
					},
					listConfig : {
						minWidth : 200
					},
					width : '25%',
					maxWidth : 250,
					queryMode : 'local',
					reference : 'benefitGroupCmb',
					forceSelection : true,
					allowBlank : false,
					name : 'benefitGroup',
					listeners : {
						change : 'onBenefitGroupSelect'
					}
				}, {
					xtype : 'displayfield',
					margin : '0 0 0 20',
					fieldLabel : 'Description',
					allowBlank : false,
					width : '55%',
					name : 'description',
					reference : 'refDescription'
				}

				]
			},

			{
				xtype : 'datefield',
				fieldLabel : 'Effective Date',
				maxWidth : 250,
				width : '25%',
				value : new Date(),
				name : 'effectiveDate'
			}, {
				xtype : 'fieldcontainer',
				anchor : '100%',
				layout : 'hbox',
				items : [ {
					xtype : 'textfield',
					fieldLabel : 'Union Code',
					width : '25%',
					maxWidth : 250,
					name : 'unionCode'
				}, {
					xtype : 'textfield',
					fieldLabel : 'Rate Group',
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
				}

				]
			},

			{
				xtype : 'container',
				layout : 'hbox',
				padding : '5 5 0 0',
				// anchor : '80%',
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
			}

			]
		});