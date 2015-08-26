/**
 * This is ProjectBenefitGroup form view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.projectbenefitgroup.ProjectBenefitGroupForm',
		{
			extend : 'CapsPay.view.common.CustomForm',
			requires : [ 'CapsPay.view.common.CustomForm',
					'CapsPay.view.common.CustomCombo' ],
			xtype : 'project-projectbenefitgroupform',
			isDuplicateBtn : false,
			autoScroll : true,
			bodyPadding : 10,
			defaults : {
				xtype : 'customtextfield',
				layout : 'anchor',// ,
				labelWidth : 130
			},
			items : [
			/* hidden field is used to save/update/delete the form */
			{
				fieldLabel : 'Idproject Benefit Grp',
				// anchor : '30%',
				hidden : true,
				name : 'id'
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
					selectOnFocus : true,
					fieldLabel : 'Benefit Group',
					valueField : 'id',
					displayField : 'benefitGroup',
					bind : {
						store : '{benefitGroupComboList}'
					},
					listConfig : {
						minWidth : 200
					},
					width : '35%',
					maxWidth : 350,
					labelWidth : 130,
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
				xtype : 'customtextfield',
				fieldLabel : 'Benefit Group Id',
				maxWidth : 250,
				width : '25%',
				name : 'benefitGrpId'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'Picture Length',
				maxWidth : 200,
				width : '20%',
				name : 'pictureLength'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'Other Rate',
				maxWidth : 200,
				width : '20%',
				name : 'otherRate'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Benefit Project',
				maxWidth : 250,
				width : '25%',
				name : 'benefitProject'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Benefit Sub Project',
				maxWidth : 250,
				width : '25%',
				name : 'benefitSubProject'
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