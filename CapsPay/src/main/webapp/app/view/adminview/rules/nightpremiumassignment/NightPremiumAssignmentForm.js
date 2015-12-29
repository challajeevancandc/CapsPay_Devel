/**
 * Admin's rules - Night Premium Assignment form
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.nightpremiumassignment.NightPremiumAssignmentForm',
		{
			extend : 'CapsPay.view.common.CustomForm',
			requires : [ 'CapsPay.view.common.CustomForm' ],
			xtype : 'rules-nightpremiumassignmentform',
			bodyPadding : '5 0 5 10',
			autoScroll : true,
			layout : {
				type : 'anchor',
				align : 'stretch',
				pack : 'start'
			},
			defaults : {
				labelWidth : 130
			},
			fieldDefaults : {
				labelSeparator : ''
			},
			items : [
			/* hidden field is used to save the form */
			{
				xtype : 'customtextfield',
				fieldLabel : 'NightPremiumAssignmentId',
				hidden : true,
				name : 'nightPremiumAssignmentId'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'UpdateCount',
				hidden : true,
				name : 'updateCount'
			},
			/* eof the hidden field */
			{
				xtype : 'fieldcontainer',
				anchor : '100%',
				margin : '0 0 0 0',
				layout : 'hbox',
				items : [ {
					xtype : 'container',
					anchor : '100%',
					layout : 'anchor',
					defaults : {
						labelWidth : 130
					},
					items : [ {
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'Union Local',
						bind : {
							store : '{contractUnionComboListByContractId}'
						},
						listConfig : {
							minWidth : 300
						},
						maxWidth : 400,
						//allowBlank : false,
						//forceSelection : true,
						valueField : 'contractUnionId',
						displayField : 'unionId',
						queryMode : 'local',
						name : 'contractUnionId',
						reference : 'contractUnoinLocalCmb',
						listeners : {
							select : 'onContractUnionLocalSelect'
						}
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'Schedule',
						maxWidth : 400,
						//allowBlank : false,
						bind : {
							store : '{contractUnionScheduleComboListByUnionId}'
						},
						valueField : 'contractUnionScheduleId',
						displayField : 'scheduleCode',
						queryMode : 'local',
						//forceSelection : true,
						name : 'contractUnionScheduleId',
						reference : 'contractUnoinScheduleCmb',
						listeners : {
							select : 'onContractUnionLocalScheduleSelect'
						}
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'Occ Code',
						maxWidth : 400,
						reference : 'scheduleOccupationCmb', 
						bind : {
							store : '{contractUnionScheduleOccupationComboListByScheduleId}'
						},
						tpl: Ext.create('Ext.XTemplate',
				                  '<tpl for=".">',
				                   '<div class="x-boundlist-item">',
				                     '{occupationCode} - {description}',
				                   '</div>',
				                  '</tpl>'
						),
						listConfig : {
							minWidth : 400
						},
						valueField : 'contractUnionScheduleOccupationId',
						displayField : 'occupationCode',
						queryMode : 'local',
						name : 'contractUnionScheduleOccupationId'
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'Budget',
						valueField : 'lookupId',
						displayField : 'value',
						queryMode : 'local',
						//forceSelection : true,
						maxWidth : 300,
						bind : {
							store : '{budgetList}'
						},
//						listConfig : {
//							minWidth : 200
//						},
						name : 'budgetTypeId',
						reference : 'budgetCmb'
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						queryMode : 'local',
						displayField : 'value',
						valueField : 'lookupId',
						fieldLabel : 'Special Rule',
						anchor : '100%',
						maxWidth : 300,
						//forceSelection : true,
						listConfig : {
							minWidth : 250
						},
						bind : {
							store : '{specialRuleComboList}'
						},
						name : 'projectSpecialRuleId',
						reference : 'projectSpecialRuleCmb'
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'Project Category',
						anchor : '30%',
						valueField : 'lookupId',
						displayField : 'value',
						queryMode : 'local',
						//forceSelection : true,
						maxWidth : 300,
						bind : {
							store : '{projectCategoryComboList}'
						},
						name : 'projectCategoryId',
						reference : 'projectCategoryCmb'
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'Work Zone',
						maxWidth : 400,
						bind : {
							store : '{workZoneComboList}'
						},
						listConfig : {
							minWidth : 300
						},
						valueField : 'workZone',
						displayField : 'workZone',
						queryMode : 'local',
						//forceSelection : true,
						name : 'workZone',
						reference : 'workZoneCmb'
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						//forceSelection : true,
						fieldLabel : 'Prod',
						anchor : '30%',
						maxWidth : 200,
						valueField : 'prodValue',
						displayField : 'prodValue',
						queryMode : 'local',
//						listConfig : {
//							minWidth : 200
//						},
						bind : {
							store : '{prodComboList}'
						},
						name : 'prod'
					},{
						xtype : 'combo',
						selectOnFocus : true,
						allowBlank : false,
						fieldLabel : 'Night Premium Rule',
						anchor:'40%',
						maxWidth : 300,
						valueField : 'nightPremiumId',
						displayField : 'ruleName',
						queryMode : 'local',
						forceSelection : true,
						reference : 'nightPremiumRuleCmb',
						bind : {
							store : '{nightPremiumComboList}'
						},
						name : 'nightPremiumId',
							listeners : {
								change : 'onNightPremiumRuleSelect'
							}
				
				} ]
				}, {
					xtype : 'customtextarea',
					width : '65%',
					maxWidth : 350,
					height : 100,
					reference : 'nightPremiumRuleDescription',
					margin : '0 0 0 10px',
					name : 'ruleName',
					editable : false
				}
				]
			}, {
				xtype : 'container',
				layout : 'hbox',
				padding : '5 5 0 0',
				items : [ {
					xtype : 'displayfield',
					labelWidth : 130,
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
			} ]
		});