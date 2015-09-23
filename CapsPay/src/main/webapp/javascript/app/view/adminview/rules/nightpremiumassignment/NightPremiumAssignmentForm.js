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
				fieldLabel : 'id NightPremiumAssignment',
				hidden : true,
				name : 'id',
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
						anchor:'40%',
						valueField : 'unionId',
						displayField : 'unionId',
						reference : 'UnionLocalCmb',
						queryMode : 'local',
						listConfig : {
							minWidth : 300
						},
						/*bind : {
							store : '{}'
						},*/
						maxWidth : 170,
						name : 'unionId'
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'Schedule',
						anchor:'40%',
						maxWidth : 170,
						valueField : 'idschedule',
						displayField : 'idschedule',
						reference : 'scheduleCmb',
						queryMode : 'local',
						listConfig : {
							minWidth : 300
						},
						/*bind : {
							store : '{}'
						},*/
						name : 'idschedule'
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'Occ Code',
						anchor:'40%',
						maxWidth : 170,
						valueField : 'idscheduleoccupation',
						displayField : 'idscheduleoccupation',
						reference : 'occCodeCmb',
						queryMode : 'local',
						listConfig : {
							minWidth : 300
						},
						/*bind : {
							store : '{}'
						},*/
						name : 'idscheduleoccupation'
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'Budget',
						anchor:'40%',
						maxWidth : 170,
						valueField : 'value',
						displayField : 'value',
						queryMode : 'local',
						forceSelection : true,
						bind : {
							store : '{budgetList}'
						},
//						listConfig : {
//							minWidth : 200
//						},
						name : 'budget'
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'Special Rule',
						anchor:'40%',
						maxWidth : 170,
						valueField : 'value',
						displayField : 'value',
						queryMode : 'local',
						forceSelection : true,
						listConfig : {
							minWidth : 250
						},
						bind : {
							store : '{specialRuleList}'
						},
						name : 'projectSpecialRule'
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'Project Category',
						anchor:'40%',
						maxWidth : 170,
						valueField : 'value',
						displayField : 'value',
						queryMode : 'local',
						forceSelection : true,
//						listConfig : {
//							minWidth : 250
//						},
						bind : {
							store : '{projectCategoryList}'
						},
						name : 'projectCategory'
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'Work Zone',
						anchor:'40%',
						maxWidth : 170,
						valueField : 'workZone',
						displayField : 'workZone',
						reference : 'workZoneCmb',
						queryMode : 'local',
						listConfig : {
							minWidth : 300
						},
						/*bind : {
							store : '{}'
						},*/
						name : 'workZone'
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'Prod',
						anchor:'40%',
						width : 200,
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
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'Night Premium Rule',
						anchor:'40%',
						maxWidth : 170,
						valueField : 'id',
						displayField : 'npName',
						queryMode : 'local',
						forceSelection : true,
						bind : {
							store : '{nightPremiumComboList}'
						},
						listConfig : {
							minWidth : 300
						},
						name : 'idhgNightPremium'
					}
					]
				}, {
					xtype : 'customtextarea',
//					fieldLabel : 'Max Hourly Rate',
					width : '65%',
					maxWidth : 350,
					height:100,
					margin : '0 0 0 20px',
					name : ''
				}

				]
			},  {
				xtype : 'container',
				layout : 'hbox',
				padding : '5 5 0 0',
				items : [ {
					xtype : 'displayfield',
					labelWidth : 130,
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
				} ]
			} ]
		});