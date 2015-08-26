/**
 * OT rule assignment form view
 * 
 * @author kshahu
 */

Ext.define(
		'CapsPay.view.adminview.rules.otruleassignment.OTRuleAssignmentForm', {
			extend : 'CapsPay.view.common.CustomForm',
			requires : [ 'CapsPay.view.common.CustomForm' ],
			xtype : 'rules-otruleassignmentform',
			bodyPadding : '10 10 10 10',
			autoScroll : true,
			isDuplicateBtn : false,
			fieldDefaults : {
				labelWidth : 150,
				labelSeparator : ''
			},
			items : [ {
				xtype : 'combo',
				selectOnFocus : true,
				queryMode : 'local',
				displayField : 'value',
				valueField : 'id',
				fieldLabel : 'Union Local',
				width : '40%',
				maxWidth : 300,
				// bind : {
				// store : '{unionLocalList}'
				// },
				name : 'unionId'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				queryMode : 'local',
				displayField : 'value',
				valueField : 'id',
				fieldLabel : 'Schedule',
				width : '40%',
				maxWidth : 300,
				// bind : {
				// store : '{scheduleList}'
				// },
				name : 'idschedule'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				queryMode : 'local',
				displayField : 'value',
				valueField : 'id',
				fieldLabel : 'Occ Code',
				anchor : '100%',
				maxWidth : 300,
				// bind : {
				// store : '{occCodeList}'
				// },
				name : 'idscheduleoccupation'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				queryMode : 'local',
				displayField : 'value',
				valueField : 'value',
				fieldLabel : 'Budget',
				anchor : '100%',
				maxWidth : 300,
				forceSelection : true,
				bind : {
					store : '{budgetList}'
				},
				// listConfig : {
				// minWidth : 200
				// },
				name : 'budget'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				queryMode : 'local',
				displayField : 'value',
				valueField : 'value',
				fieldLabel : 'Special Rule',
				anchor : '100%',
				maxWidth : 300,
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
				queryMode : 'local',
				displayField : 'name',
				valueField : 'state',
				fieldLabel : 'Work State',
				anchor : '30%',
				maxWidth : 300,
				bind : {
					store : '{stateList}'
				},
				listConfig : {
					minWidth : 200
				},
				name : 'workState'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Project Category',
				anchor : '30%',
				valueField : 'value',
				displayField : 'value',
				queryMode : 'local',
				forceSelection : true,
				maxWidth : 300,
				// listConfig : {
				// minWidth : 250
				// },
				bind : {
					store : '{projectCategoryList}'
				},
				name : 'projectCategory'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				valueField : 'workZone',
				displayField : 'value',
				queryMode : 'local',
				fieldLabel : 'Work Zone',
				anchor : '30%',
				maxWidth : 300,
				// bind : {
				// store : '{workZoneList}'
				// },
				name : 'workZone'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Prod',
				anchor : '30%',
				valueField : 'prodValue',
				displayField : 'prodValue',
				queryMode : 'local',
				maxWidth : 300,
				// listConfig : {
				// minWidth : 200
				// },
				bind : {
					store : '{prodList}'
				},
				name : 'prod'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Holiday',
				anchor : '100%',
				maxWidth : 300,
				bind : {
					store : '{holidayList}'
				},
				listConfig : {
					minWidth : 300
				},
				queryMode : 'local',
				forceSelection : true,
				valueField : 'holidayCode',
				displayField : 'holidayCode',
				reference : 'holidayNameCmb',
				name : 'holidayCode',
			}, {
				xtype : 'numberfield',
				fieldLabel : 'Number of Days Worked',
				allowDecimals : false,
				hideTrigger : true,
				anchor : '30%',
				minValue : 0,
				maxWidth : 200,
				maxLength : 1,
				name : 'numberOfDaysWorked'
			}, {
				xtype : 'fieldcontainer',
				//fieldLabel : 'Day Type',
				width : '100%',
				layout : {
					type : 'hbox'
				},
				items : [ {
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Day Type',
					queryMode : 'local',
					displayField : 'value',
					valueField : 'id',
					maxWidth : 300,
					// bind : {
					// store : '{dayTypeList}'
					// },
					width : '30%',
					name : 'dayType'
				}, {
					xtype : 'combo',
					selectOnFocus : true,
					queryMode : 'local',
					displayField : 'value',
					valueField : 'dayType',
					padding : '0 0 0 20',
					// bind : {
					// store : '{dayNumberList}'
					// },
					//width : '30%',
					width : 150,
					name : 'dayType'
				} ]
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				queryMode : 'local',
				displayField : 'description',
				valueField : 'dayNumber',
				fieldLabel : 'Day Number',
				anchor : '100%',
				maxWidth : 300,
				forceSelection : true,
				// listConfig : {
				// minWidth : 300
				// },
				bind : {
					store : '{dayNumberList}'
				},
				name : 'dayNumber'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				queryMode : 'local',
				displayField : 'dayOfWeekDescription',
				valueField : 'dayOfWeek',
				fieldLabel : 'Day of Week',
				anchor : '100%',
				maxWidth : 300,
				forceSelection : true,
				// listConfig : {
				// minWidth : 200
				// },
				bind : {
					store : '{dayOfWeekComboList}'
				},
				name : 'dayOfWeek'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				queryMode : 'local',
				displayField : 'ruleName',
				valueField : 'id',
				fieldLabel : 'Rule Name',
				anchor : '100%',
				maxWidth : 300,
				forceSelection : true,
				bind : {
					store : '{otRulesComboList}'
				},
				listConfig : {
					minWidth : 400
				},
				name : 'ruleName'
			}, {
				xtype : 'container',
				layout : 'hbox',
				padding : '5 5 0 0',
				items : [ {
					xtype : 'displayfield',
					labelWidth : 150,
					fieldLabel : 'Last updated By'
				}, {
					xtype : 'displayfield',
					name : 'updateUser'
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