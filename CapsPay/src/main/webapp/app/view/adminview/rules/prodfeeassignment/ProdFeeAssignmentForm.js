/**
 * Admin's rules - Prod Fee Assignment form
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.prodfeeassignment.ProdFeeAssignmentForm',
		{
			extend : 'CapsPay.view.common.CustomForm',
			requires : [ 'CapsPay.view.common.CustomForm' ],
			xtype : 'rules-prodfeeassignmentform',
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
				fieldLabel : 'Prod Fee Rule Assignment Id',
				hidden : true,
				name : 'productionFeeAssignemntId',
				anchor : '70%'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'UpdateCount',
				hidden : true,
				name : 'updateCount',
				anchor : '70%'
			},
			{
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
				forceSelection : true,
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
				bind : {
					store : '{contractUnionScheduleComboListByUnionId}'
				},
				valueField : 'contractUnionScheduleId',
				displayField : 'scheduleCode',
				queryMode : 'local',
				forceSelection : true,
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
				reference : 'contractUnoinScheduleOccupationCmb',
				listConfig : {
					minWidth : 250
				},
				bind : {
					store : '{contractUnionScheduleOccupationComboListByScheduleId}'
				},
				valueField : 'contractUnionScheduleOccupationId',
				displayField : 'occupationCode',
				tpl: Ext.create('Ext.XTemplate',
		                  '<tpl for=".">',
		                   '<div class="x-boundlist-item">',
		                     '{occupationCode} - {description}',
		                   '</div>',
		                  '</tpl>'
				),
				queryMode : 'local',
				forceSelection : true,
				name : 'contractUnionScheduleOccupationId'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Budget',
				bind : {
					store : '{budgetList}'
				},
				listConfig : {
					minWidth : 300
				},
				maxWidth : 400,
				valueField : 'lookupId',
				displayField : 'value',
				queryMode : 'local',
				name : 'budgetTypeId',
				reference : 'budgetCmb'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				queryMode : 'local',
				displayField : 'value',
				valueField : 'lookupId',
				fieldLabel : 'Special Rule',
//				anchor : '100%',
				maxWidth : 400,
				reference : 'specialRuleCmb',
				forceSelection : true,
				listConfig : {
					minWidth : 250
				},
				bind : {
					store : '{specialRuleComboList}'
				},
				name : 'projectSpecialRuleId'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Project Category',
//				anchor : '30%',
				valueField : 'lookupId',
				displayField : 'value',
				queryMode : 'local',
				forceSelection : true,
				reference : 'projectCategoryCmb',
				maxWidth : 400,
				bind : {
					store : '{projectCategoryComboList}'
				},
				name : 'projectCategoryId'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Work Zone',
				maxWidth : 400,
				bind : {
					store : '{workZoneComboList}'
				},
				/*listConfig : {
					minWidth : 300
				},*/
				valueField : 'workZone',
				displayField : 'workZone',
				queryMode : 'local',
				forceSelection : true,
				name : 'workZone',
				reference : 'workZoneCmb'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Prod',
//				anchor : '30%',
				valueField : 'prodValue',
				displayField : 'prodValue',
				queryMode : 'local',
				maxWidth : 400,
				bind : {
					store : '{prodComboList}'
				},
				forceSelection : true,
				name : 'prod'
			},  {
				xtype : 'fieldcontainer',
				width : '100%',
				layout : {
					type : 'hbox'
				},
				items : [ {
					xtype : 'combo',
					selectOnFocus : true,
					labelWidth : 130,
					fieldLabel : 'Day Type',
					valueField : 'workStatus',
					displayField : 'workStatusDescription',
					queryMode : 'local',
					maxWidth : 400,
					allowBlank : false,
					reference : 'dayTypeCmb',
					bind : {
						store : '{dayTypeComboList}'
					},
					listConfig : {
						minWidth : 250
					},
					name : 'workStatus',
					forceSelection : true,
					listeners : {
						change : 'onDayTypeSelect'
					}
				}, {
					xtype : 'combo',
					selectOnFocus : true,
					queryMode : 'local',
					displayField : 'workStatusDescription',
					valueField : 'workStatusDescription',
					reference : 'workStatusDescriptionCmb',
					padding : '0 0 0 20',
					 bind : {
					 store : '{dayTypeStatusComboList}'
					 },
					width : '30%',
					width : 150,
					forceSelection : true,
					name : 'workStatusDescription'
				} ]
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				queryMode : 'local',
				displayField : 'description',
				valueField : 'dayNumber',
				fieldLabel : 'Day Number',
//				anchor : '100%',
				maxWidth : 400,
				forceSelection : true,
				bind : {
					store : '{dayNumberComboList}'
				},
				name : 'dayNumber'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				queryMode : 'local',
				displayField : 'dayOfWeekDescription',
				valueField : 'dayOfWeek',
				fieldLabel : 'Day of Week',
//				anchor : '100%',
				maxWidth : 400,
				forceSelection : true,
				bind : {
					store : '{dayOfWeekComboList}'
				},
				name : 'dayOfWeek'
			},{
				xtype : 'checkbox',
				fieldLabel : 'Pay Prod Fee',
				inputValue : 1,
				uncheckedValue : 0,
				name : 'payProductionFee'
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
					margin : '0 0 0 0',
					labelWidth : 15,
					fieldLabel : ' @ '
				}, {
					xtype : 'displayfield',
					margin : '0 0 0 10',
					name : 'updateDatetime'
				} ]
			} ]
		});