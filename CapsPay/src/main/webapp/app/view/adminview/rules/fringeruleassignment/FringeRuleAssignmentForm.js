/**
 * Admin's rules - Fringe Rule Assignment form
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.fringeruleassignment.FringeRuleAssignmentForm',
		{
			extend : 'CapsPay.view.common.CustomForm',
			requires : [ 'CapsPay.view.common.CustomForm' ],
			xtype : 'rules-fringeruleassignmentform',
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
				fieldLabel : 'FringeRuleAssignment Id',
				hidden : true,
				name : 'fringeRuleAssignmentId',
				anchor : '70%'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'UpdateCount',
				hidden : true,
				name : 'updateCount',
				anchor : '70%'
			},
			/* eof the hidden field */
			{
				xtype : 'fieldcontainer',
				margin : '0 0 0 0',
				anchor : '100%',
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
						valueField : 'contractUnionId',
						displayField : 'unionId',
						queryMode : 'local',
						name : 'contractUnionId',
						reference : 'contractUnoinLocalCmb',
						listeners : {
							select : 'onContractUnionLocalSelect',
							blur : 'onContractUnionLocalBlur'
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
						name : 'contractUnionScheduleId',
						reference : 'contractUnoinScheduleCmb',
						listeners : {
							select : 'onContractUnionLocalScheduleSelect',
							blur : 'onContractUnionLocalScheduleBlur'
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
						listConfig : {
							minWidth : 400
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
						reference : 'scheduleOccupationCmb',
						name : 'contractUnionScheduleOccupationId'
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'Budget',
						valueField : 'lookupId',
						displayField : 'value',
						queryMode : 'local',
						maxWidth : 300,
						bind : {
							store : '{budgetList}'
						},
						reference : 'budgetCombo',
						name : 'budgetTypeId'
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						queryMode : 'local',
						displayField : 'value',
						valueField : 'lookupId',
						fieldLabel : 'Special Rule',
						anchor : '100%',
						maxWidth : 300,
						listConfig : {
							minWidth : 250
						},
						bind : {
							store : '{specialRuleComboList}'
						},
						reference : 'projectSpecialRuleCombo',
						name : 'projectSpecialRuleId'
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'Project Category',
						anchor : '30%',
						valueField : 'lookupId',
						displayField : 'value',
						queryMode : 'local',
						maxWidth : 300,
						bind : {
							store : '{projectCategoryComboList}'
						},
						reference : 'projectCategoryCombo',
						name : 'projectCategoryId'
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'Work Zone',
						maxWidth : 400,
						bind : {
							store : '{workZoneComboList}'
						},
						listConfig : {
							minWidth : 150
						},
						valueField : 'workZone',
						displayField : 'workZone',
						queryMode : 'local',
						name : 'workZone',
						reference : 'workZoneCmb'
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'Prod',
						anchor : '30%',
						maxWidth : 200,
						valueField : 'prodValue',
						displayField : 'prodValue',
						queryMode : 'local',
						bind : {
							store : '{prodComboList}'
						},
						name : 'prod'
					} ]
				}, {
					xtype : 'customtextarea',
					// fieldLabel : 'Max Hourly Rate',
					width : '65%',
					maxWidth : 350,
					height : 100,
					reference : 'dspDescription',
					margin : '0 0 0 10px',
					editable : false,
					submitValue : false,
					name : 'description'			
				}

				]
			}, {
				xtype : 'fieldcontainer',
				layout : 'hbox',
				anchor : '100%',
				defaults : {
					labelWidth : 130
				},
				items : [ {
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Day Type',
					valueField : 'workStatus',
					displayField : 'workStatusDescription',
					queryMode : 'local',
					maxWidth : 305,
					reference : 'dayTypeCmb',
					bind : {
						store : '{dayTypeComboList}'
					},
					listConfig : {
						minWidth : 250
					},
					name : 'dayType',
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
					name : 'workStatusDescription'
				} ]
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				queryMode : 'local',
				displayField : 'description',
				valueField : 'dayNumber',
				fieldLabel : 'Day Number',
				width : '40%',
				maxWidth : 305,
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
				width : '40%',
				maxWidth : 305,
				bind : {
					store : '{dayOfWeekComboList}'
				},
				name : 'dayOfWeek'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Fringe Rule',
				width : '40%',
				maxWidth : 305,
				valueField : 'fringeRuleId',
				displayField : 'fringeCode',
				queryMode : 'local',
				forceSelection : true,
				allowBlank : false,
				listConfig : {
					minWidth : 250
				},
				bind : {
					store : '{fringeRuleList}'
				},
				name : 'fringeRuleId',
				reference : 'fringeRuleField',
				listeners : {
					change : 'onFringeRuleSelect'
				}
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